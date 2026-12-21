#include "SkillManager.h"
#include "SkillModManager.h"
#include "engine/util/json_utils.h"
#include "server/zone/objects/player/PlayerObject.h"
#include "server/zone/objects/creature/variables/SkillModList.h"
#include "ProfessionSwitchJournal.h"
#include "server/zone/ZoneClientSession.h"
#include "server/zone/ZoneServer.h"
#include "server/zone/objects/creature/CreatureObject.h"
#include "server/zone/objects/creature/ai/AiAgent.h"
#include "server/zone/objects/intangible/PetControlDevice.h"
#include "server/zone/objects/group/GroupObject.h"
#include "server/chat/room/ChatRoom.h"
#include "templates/manager/DataArchiveStore.h"
#include <openssl/sha.h>
#include <openssl/rand.h>
#include <fstream>
#include <algorithm>
#include <climits>

namespace Wire = StardustProfessionActivation;
namespace Tx = ProfessionTransactions;
namespace {
class SwitchLocks {
    std::vector<ReadWriteLock*> acquired;
    Vector<ManagedReference<SceneObject*>> retained;
    Vector<ManagedReference<ChatRoom*>> rooms;
public:
    ~SwitchLocks() { for (auto i = acquired.rbegin(); i != acquired.rend(); ++i) (*i)->unlock(); }
    bool lock(ReadWriteLock* object) {
        if (object == nullptr) return false;
        if (object->isLockedByCurrentThread()) return true;
        if (!object->tryWLock()) return false;
        acquired.push_back(object); return true;
    }
    bool scene(SceneObject* object) {
        if (object == nullptr) return true;
        if (!retained.contains(object)) retained.add(object);
        return lock(object);
    }
    bool group(GroupObject* group) {
        if (group == nullptr) return true;
        if (!scene(group) || group->getGroupSize() > 256) return false;
        auto room = group->getChatRoom();
        if (room != nullptr) {
            rooms.add(room);
            if (!lock(room)) return false;
            auto parent = room->getParent();
            if (parent != nullptr) { rooms.add(parent); if (!lock(parent)) return false; }
        }
        for (int i = 0; i < group->getGroupSize(); ++i) {
            auto member = group->getGroupMember(i);
            if (member != nullptr && (!scene(member) || !scene(member->getPlayerObject()))) return false;
        }
        return true;
    }
    bool recipients(Vector<ManagedReference<CreatureObject*>>& recipients) {
        if (recipients.size() > Tx::MaximumRecipients) return false;
        for (int i = 0; i < recipients.size(); ++i) {
            auto recipient = recipients.get(i);
            if (!scene(recipient) || !scene(recipient->getPlayerObject()) || !group(recipient->getGroup())) return false;
        }
        return true;
    }
    bool pets(Vector<ManagedReference<PetControlDevice*>>& devices) {
        if (devices.size() > Tx::MaximumPets) return false;
        for (int i = 0; i < devices.size(); ++i) {
            auto device = devices.get(i);
            if (!scene(device)) return false;
            ManagedReference<AiAgent*> pet = dynamic_cast<AiAgent*>(device->getControlledObject());
            if (pet == nullptr || !scene(pet) || !group(pet->getGroup())) return false;
        }
        return true;
    }
};
void sendBytes(ZoneClientSession* client, const Wire::Bytes& bytes) {
    if (bytes.size() != Wire::StateSize) return;
    auto message = new BaseMessage(Wire::StateSize + 4);
    message->insertStream(reinterpret_cast<const char*>(bytes.data()), bytes.size());
    message->setSequencing(true);
    client->sendMessage(message);
}
Wire::Bytes encodeState(const Wire::State& state) {
    Wire::Bytes bytes; Wire::encode(state, bytes); return bytes;
}
unsigned eligibility(SkillManager* manager, CreatureObject* actor, uint64& clearAt, uint64& nextAt) {
    if (actor == nullptr || actor->getZone() == nullptr || actor->getZoneServer() == nullptr || actor->getZoneServer()->isServerLoading()) return Wire::InternalFailure;
    std::string reason;
    if (manager->isProfessionSwitchReady(actor, clearAt, nextAt, reason)) return Wire::None;
    Time now;
    if (actor->isInCombat() || actor->getDefenderList()->size()) return Wire::InCombat;
    auto ghost = actor->getPlayerObject();
    if (ghost != nullptr) for (int i = 0; i < ghost->getActivePetsSize(); ++i) {
        auto pet = ghost->getActivePet(i);
        if (pet != nullptr && (pet->isInCombat() || pet->getDefenderList()->size())) return Wire::InCombat;
    }
    if (clearAt > now.getMiliTime()) return Wire::CombatClearInterval;
    if (reason.find("Combat") != std::string::npos || reason.find("Combat source") != std::string::npos) return Wire::InCombat;
    if (nextAt > now.getMiliTime()) return Wire::SwitchingCooldown;
    return Wire::InternalFailure;
}
bool projectionFits(CreatureObject* actor, const ProfessionActivation::Projection& projection) {
    SkillModGroup current;
    { Locker guard(actor->getSkillModMutex()); current = *actor->getSkillModList()->getSkillModGroup(SkillModManager::SKILLBOX); }
    ProfessionActivation::Names names;
    for (int i = 0; i < current.size(); ++i) names.insert(current.elementAt(i).getKey().toCharArray());
    for (auto const& mod : projection.modifiers) names.insert(mod.first);
    for (auto const& name : names) {
        auto mod = projection.modifiers.find(name);
        int64 delta = int64(mod == projection.modifiers.end() ? 0 : mod->second) - current.get(String(name.c_str()));
        if (delta < INT_MIN || delta > INT_MAX) return false;
    }
    return true;
}
class ProfessionCompletionTask : public Task {
    Reference<ZoneClientSession*> client;
    Tx::Journal journal;
public:
    ProfessionCompletionTask(ZoneClientSession* connection, const Tx::Journal& decision) : client(connection), journal(decision) {}
    void run() override {
        Locker clientLock(client);
        auto actor = client->getPlayer();
        if (actor == nullptr || actor->getObjectID() != journal.actor || actor->getClient() != client.get()) return;
        SwitchLocks locks;
        if (!locks.scene(actor)) { reschedule(250); return; }
        auto ghost = actor->getPlayerObject();
        if (ghost == nullptr || ghost->getObjectID() != journal.ghost) return;
        if (!locks.scene(ghost)) { reschedule(250); return; }
        auto session = client->getProfessionActivationSession();
        if (session->actor != journal.actor || !session->token || !session->nonce || !session->compatible) return;
        bool original = session->token == journal.session && session->nonce == journal.nonce;
        auto response = encodeState(SkillManager::instance()->professionSnapshot(actor, *session,
            original ? journal.request : 0, original ? Wire::Applied : Wire::Snapshot, Wire::None));
        if (original) session->finish(journal.request, response);
        sendBytes(client, response);
    }
};
class ProfessionRecoveryTask : public Task {
    WeakReference<CreatureObject*> weakActor;
    uint64 actorID;
    unsigned attempts = 0;
public:
    ProfessionRecoveryTask(CreatureObject* actor) : weakActor(actor), actorID(actor->getObjectID()) {}
    void run() override {
        auto actor = weakActor.get();
        if (actor == nullptr || actor->_isMarkedForDeletion()) {
            SkillManager::instance()->finishProfessionRecoveryTask(actorID); return;
        }
        bool complete = false;
        try { complete = SkillManager::instance()->resumeProfessionSwitch(actor, true); }
        catch (...) { /* The durable decision remains pending; retry without another cooldown. */ }
        auto ghost = actor->getPlayerObject();
        Tx::Journal journal;
        auto status = ghost == nullptr ? ProfessionSwitchJournal::Missing :
            ProfessionSwitchJournal::instance().read(actorID, ghost->getObjectID(), journal);
        if (complete || status != ProfessionSwitchJournal::Ready) {
            SkillManager::instance()->finishProfessionRecoveryTask(actorID); return;
        }
        unsigned delay = 1000u << std::min(attempts++, 4u);
        reschedule(delay);
    }
};
}

void SkillManager::publishProfessionCompletion(CreatureObject* actor, const Tx::Journal& journal) {
    auto client = actor->getClient();
    if (client != nullptr) {
        Reference<Task*> task = new ProfessionCompletionTask(client, journal);
        client->executeOrderedTask(task);
    }
}
void SkillManager::loadProfessionProtocolIdentity() {
    professionDigestsReady = false;
    try {
        std::ifstream file("conf/profession_activation_policy.json");
        nlohmann::json policy; file >> policy;
        std::string canonical = policy.dump(-1, ' ', true);
        SHA256(reinterpret_cast<const unsigned char*>(canonical.data()), canonical.size(), professionPolicyDigest.data);
        int size = 0;
        std::unique_ptr<byte[]> data(DataArchiveStore::instance()->getData("datatables/skill/skills.iff", size));
        if (data == nullptr || size <= 0) return;
        SHA256(reinterpret_cast<const unsigned char*>(data.get()), size, professionCatalogDigest.data);
        professionDigestsReady = professionCatalogReady && professionCatalog.complete();
    } catch (...) { error("Profession switching identity is unavailable"); }
}
Wire::State SkillManager::professionSnapshot(CreatureObject* actor, const ProfessionActivationSession& session,
        uint32 request, unsigned outcome, unsigned reason) const {
    Wire::State result;
    result.policy = professionPolicyDigest; result.catalog = professionCatalogDigest;
    result.actor = actor->getObjectID(); result.clientNonce = session.nonce; result.session = session.token;
    result.request = request; result.outcome = outcome; result.reason = reason;
    result.mode = isProfessionActivationEnforced() ? Wire::Enforced : professionActivationMode ? Wire::Observe : Wire::Disabled;
    Time now; result.serverNow = now.getMiliTime(); result.combatClearMs = 60000; result.switchingCooldownMs = 900000;
    auto ghost = actor->getPlayerObject();
    ProfessionActivation::State saved;
    bool valid = ghost != nullptr && ProfessionActivation::decodeState(ghost->getProfessionActivationState().toCharArray(), saved);
    result.revision = valid ? saved.revision : 1;
    if (valid) {
        result.selected = saved.selected; result.initialized = (saved.flags & ProfessionActivation::Initialized) != 0;
        result.switchAllowedAt = saved.nextSwitchAt;
    }
    if (!result.initialized) result.gates |= Wire::InitialSelectionGate;
    uint64 clear = 0, next = 0;
    unsigned gate = eligibility(const_cast<SkillManager*>(this), actor, clear, next);
    result.combatClearAt = clear;
    if (gate == Wire::InCombat) result.gates |= Wire::CombatGate;
    if (gate == Wire::CombatClearInterval) result.gates |= Wire::CombatClearGate;
    if (result.serverNow < result.switchAllowedAt) result.gates |= Wire::CooldownGate;
    if (!valid || gate == Wire::InternalFailure || (ghost != nullptr && ghost->hasPendingProfessionSwitch())) result.gates |= Wire::CleanupGate;
    if (!session.compatible) result.gates |= Wire::PolicyGate;
    return result;
}
uint64 SkillManager::nextProfessionPetCallSerial(CreatureObject* owner, uint64 device, uint64 serial) const {
    if (owner == nullptr || owner->getPlayerObject() == nullptr) return 0;
    Tx::Journal journal;
    auto status = ProfessionSwitchJournal::instance().read(owner->getObjectID(), owner->getPlayerObject()->getObjectID(), journal);
    if (status != ProfessionSwitchJournal::Missing && status != ProfessionSwitchJournal::Ready) return 0;
    auto barrier = journal.petBarriers.find(device);
    if (barrier != journal.petBarriers.end()) serial = std::max(serial, static_cast<uint64>(barrier->second));
    return serial == UINT64_MAX ? 0 : serial + 1;
}
bool SkillManager::isProfessionPetCallCurrent(CreatureObject* owner, uint64 device, uint64 serial) const {
    if (owner == nullptr || owner->getPlayerObject() == nullptr) return false;
    Tx::Journal journal;
    auto status = ProfessionSwitchJournal::instance().read(owner->getObjectID(), owner->getPlayerObject()->getObjectID(), journal);
    if (status == ProfessionSwitchJournal::Missing) return true;
    if (status != ProfessionSwitchJournal::Ready) return false;
    auto barrier = journal.petBarriers.find(device);
    return barrier == journal.petBarriers.end() || serial > barrier->second;
}
void SkillManager::finishProfessionRecoveryTask(uint64 actorID) {
    Locker guard(&professionRecoveryMutex); professionRecoveryScheduled.erase(actorID);
}
void SkillManager::scheduleProfessionRecovery(CreatureObject* actor) {
    if (actor == nullptr || actor->getPlayerObject() == nullptr) return;
    Tx::Journal journal;
    if (ProfessionSwitchJournal::instance().read(actor->getObjectID(), actor->getPlayerObject()->getObjectID(), journal) != ProfessionSwitchJournal::Ready) return;
    Locker guard(&professionRecoveryMutex);
    if (professionRecoveryScheduled.insert(actor->getObjectID()).second) {
        Reference<ProfessionRecoveryTask*> task = new ProfessionRecoveryTask(actor); task->schedule(1000);
    }
}
bool SkillManager::resumeProfessionSwitch(CreatureObject* actor, bool notifyClient) {
    if (actor == nullptr) return false;
    SwitchLocks locks;
    if (!locks.scene(actor)) return false;
    auto ghost = actor->getPlayerObject();
    if (ghost == nullptr || !locks.scene(ghost)) return false;
    Tx::Journal journal;
    auto status = ProfessionSwitchJournal::instance().read(actor->getObjectID(), ghost->getObjectID(), journal);
    if (status == ProfessionSwitchJournal::Missing) return true;
    if (status != ProfessionSwitchJournal::Ready || actor->getZoneServer() == nullptr || actor->getZoneServer()->isServerLoading()) return false;
    Vector<ManagedReference<CreatureObject*>> recipients;
    collectProfessionEffectRecipients(ghost, recipients);
    if (!recipients.contains(actor)) recipients.add(actor);
    if (!locks.recipients(recipients)) return false;
    Vector<ManagedReference<PetControlDevice*>> devices;
    for (auto const& barrier : journal.petBarriers) {
        auto device = actor->getZoneServer()->getObject(barrier.first).castTo<PetControlDevice*>();
        if (device == nullptr) {
            if (journal.phase == Tx::Pending && journal.pets.count(barrier.first)) return false;
            continue;
        }
        if (!locks.scene(device)) return false;
        if (!device->isASubChildOf(actor)) {
            if (journal.phase == Tx::Pending && journal.pets.count(barrier.first)) return false;
            continue; // A completed transaction does not recall a subsequently transferred pet.
        }
        ManagedReference<AiAgent*> controlled = dynamic_cast<AiAgent*>(device->getControlledObject());
        if (controlled == nullptr || !locks.scene(controlled)) return false;
        bool active = false;
        for (int i = 0; i < ghost->getActivePetsSize(); ++i) if (ghost->getActivePet(i) == controlled) active = true;
        bool stored = device->getStatus() == 0 && controlled->getZone() == nullptr && controlled->getLinkedCreature().get() == nullptr && !active;
        if (device->getProfessionCallSerial() <= barrier.second && !stored) {
            if (devices.size() == Tx::MaximumPets) return false;
            devices.add(device);
        }
    }
    if (!locks.pets(devices)) return false;
    if (journal.phase == Tx::Complete && devices.isEmpty()) return true;
    String target = ghost->getProfessionActivationState();
    ProfessionActivation::Projection projection; std::string reason;
    if (!buildProfessionProjection(actor, projection, true, reason, &target)) return false;
    if (!cleanupProfessionDeactivation(actor, target, recipients, devices, reason)) return false;
    if (!ghost->storeProfessionActivationState(target) || !rebuildProfessionContributions(actor, notifyClient, true)) return false;
    if (journal.phase == Tx::Pending) {
        journal.phase = Tx::Complete;
        if (ProfessionSwitchJournal::instance().write(journal) != ProfessionSwitchJournal::Saved) return false;
        if (notifyClient) publishProfessionCompletion(actor, journal);
    }
    return true;
}
void SkillManager::handleProfessionActivation(ZoneClientSession* client, const Wire::Bytes& packet) {
    if (client == nullptr || packet.size() < 6) return;
    Locker clientLock(client);
    ManagedReference<CreatureObject*> actor = client->getPlayer();
    if (actor == nullptr || actor->getClient() != client) return;
    SwitchLocks locks;
    if (!locks.scene(actor)) return;
    auto ghost = actor->getPlayerObject();
    if (ghost == nullptr || !locks.scene(ghost)) return;
    auto session = client->getProfessionActivationSession();
    uint64 monotonic = Time::currentNanoTime(Time::MONOTONIC_TIME) / 1000000;
    Wire::Hello hello; Wire::Query query; Wire::Apply apply;
    if (packet.size() == Wire::HelloSize) {
        unsigned version = packet[6] | (unsigned(packet[7]) << 8);
        Wire::Bytes compatible = packet;
        compatible[6] = Wire::Version; compatible[7] = 0;
        if (!Wire::decode(compatible.data(), compatible.size(), hello) || hello.actor != actor->getObjectID() || !session->allow(monotonic, 0)) return;
        if (session->actor != hello.actor || session->nonce != hello.clientNonce || !session->token) {
            uint64 token = 0;
            if (RAND_bytes(reinterpret_cast<unsigned char*>(&token), sizeof(token)) != 1 || !token) return;
            session->reset(); session->helloAt = monotonic;
            session->actor = hello.actor; session->nonce = hello.clientNonce; session->token = token;
        }
        unsigned reason = version != Wire::Version ? Wire::UnsupportedVersion :
            hello.policyVersion != Wire::PolicyVersion || !(hello.policy == professionPolicyDigest) ? Wire::PolicyMismatch :
            !professionDigestsReady || !(hello.catalog == professionCatalogDigest) ? Wire::CatalogMismatch : Wire::None;
        session->compatible = reason == Wire::None;
        if (ghost->hasPendingProfessionSwitch()) scheduleProfessionRecovery(actor);
        sendBytes(client, encodeState(professionSnapshot(actor, *session, 0, reason ? Wire::Rejected : Wire::Snapshot, reason)));
        return;
    }
    Tx::Request key;
    uint64 claimedActor = 0, claimedSession = 0;
    if (Wire::decode(packet.data(), packet.size(), query)) {
        key.kind = 1; key.id = query.request; claimedActor = query.actor; claimedSession = query.session;
        key.expectedRevision = query.knownRevision;
    } else if (Wire::decode(packet.data(), packet.size(), apply)) {
        key.kind = 2; key.id = apply.request; key.expectedRevision = apply.expectedRevision; key.selected = apply.selected; key.policy = apply.policyVersion;
        claimedActor = apply.actor; claimedSession = apply.session;
    } else return;
    if (claimedActor != actor->getObjectID() || !session->nonce || session->actor != claimedActor || claimedSession != session->token) return;
    Wire::Bytes cached;
    auto admission = session->admit(key, monotonic, cached);
    if (admission == Tx::Duplicate) {
        if (!cached.empty()) sendBytes(client, cached);
        else {
            Tx::Journal committed;
            if (ProfessionSwitchJournal::instance().read(actor->getObjectID(), ghost->getObjectID(), committed) == ProfessionSwitchJournal::Ready &&
                committed.phase == Tx::Complete && committed.nonce == session->nonce && committed.session == session->token && committed.request == key.id) {
                auto response = encodeState(professionSnapshot(actor, *session, key.id, Wire::Applied, Wire::None));
                session->finish(key.id, response); sendBytes(client, response);
            } else {
                scheduleProfessionRecovery(actor);
                sendBytes(client, encodeState(professionSnapshot(actor, *session, 0, Wire::Snapshot, Wire::None)));
            }
        }
        return;
    }
    auto reject = [&](unsigned reason) {
        auto response = encodeState(professionSnapshot(actor, *session, key.id, Wire::Rejected, reason));
        if (admission == Tx::Fresh || admission == Tx::Limited) session->finish(key.id, response);
        sendBytes(client, response);
    };
    if (admission != Tx::Fresh) { reject(admission == Tx::Conflict || admission == Tx::Old ? Wire::SessionMismatch : Wire::RateLimited); return; }
    if (!session->compatible) { reject(Wire::PolicyMismatch); return; }
    if (key.kind == 1) {
        if (ghost->hasPendingProfessionSwitch()) scheduleProfessionRecovery(actor);
        auto response = encodeState(professionSnapshot(actor, *session, key.id, Wire::QueryResult, Wire::None));
        session->finish(key.id, response); sendBytes(client, response); return;
    }
    if (apply.policyVersion != Wire::PolicyVersion) { reject(Wire::PolicyMismatch); return; }
    if (!isProfessionActivationEnforced()) { reject(Wire::FeatureDisabled); return; }
    if (ghost->hasPendingProfessionSwitch()) {
        scheduleProfessionRecovery(actor);
        reject(Wire::CleanupBusy);
        return;
    }
    ProfessionActivation::State before;
    if (!ProfessionActivation::decodeState(ghost->getProfessionActivationState().toCharArray(), before) ||
        (before.flags & ProfessionActivation::LegacyGrantReview)) { reject(Wire::InternalFailure); return; }
    if (before.revision != apply.expectedRevision) { reject(Wire::StaleRevision); return; }
    if ((before.flags & ProfessionActivation::Initialized) && before.selected == apply.selected) {
        auto response = encodeState(professionSnapshot(actor, *session, key.id, Wire::Unchanged, Wire::None));
        session->finish(key.id, response); sendBytes(client, response); return;
    }
    ProfessionActivation::Names owned;
    auto skills = actor->getSkillList();
    for (int i = 0; i < skills->size(); ++i) if (skills->get(i) != nullptr) owned.insert(skills->get(i)->getSkillName().toCharArray());
    uint16_t novices = professionCatalog.learnedNovices(owned);
    if (apply.selected & ~novices) { reject(Wire::Untrained); return; }
    uint64 clearAt = 0, nextAt = 0;
    unsigned gate = eligibility(this, actor, clearAt, nextAt);
    if (gate != Wire::None) { reject(gate); return; }
    Time now;
    ProfessionActivation::State after = before;
    if (!after.select(apply.selected, novices, now.getMiliTime(), 900000)) { reject(Wire::InternalFailure); return; }
    String proposed(ProfessionActivation::encodeState(after).c_str());
    ProfessionActivation::Projection projection; std::string reason;
    if (!buildProfessionProjection(actor, projection, true, reason, &proposed) || !projectionFits(actor, projection)) { reject(Wire::InternalFailure); return; }
    Vector<ManagedReference<CreatureObject*>> recipients;
    Vector<ManagedReference<PetControlDevice*>> devices;
    if (!prepareProfessionDeactivation(actor, proposed, recipients, devices, reason)) { reject(Wire::PetStorageFailed); return; }
    // Nonblocking acquisition never drops an already-held actor/recipient lock.
    if (!locks.recipients(recipients) || !locks.pets(devices)) { reject(Wire::CleanupBusy); return; }
    for (int i = 0; i < ghost->getActivePetsSize(); ++i) if (!locks.scene(ghost->getActivePet(i))) { reject(Wire::CleanupBusy); return; }
    gate = eligibility(this, actor, clearAt, nextAt);
    if (gate != Wire::None || client->getPlayer().get() != actor || ghost->getProfessionActivationState() != ProfessionActivation::encodeState(before).c_str()) {
        reject(gate == Wire::None ? static_cast<unsigned>(Wire::StaleRevision) : gate); return;
    }
    Vector<ManagedReference<CreatureObject*>> current;
    collectProfessionEffectRecipients(ghost, current); if (!current.contains(actor)) current.add(actor);
    if (current.size() != recipients.size()) { reject(Wire::CleanupBusy); return; }
    for (int i = 0; i < current.size(); ++i) if (!recipients.contains(current.get(i))) { reject(Wire::CleanupBusy); return; }
    Vector<ManagedReference<CreatureObject*>> verifiedRecipients;
    Vector<ManagedReference<PetControlDevice*>> verifiedDevices;
    if (!prepareProfessionDeactivation(actor, proposed, verifiedRecipients, verifiedDevices, reason) || verifiedDevices.size() != devices.size()) {
        reject(Wire::PetStorageFailed); return;
    }
    for (int i = 0; i < verifiedDevices.size(); ++i) if (!devices.contains(verifiedDevices.get(i))) { reject(Wire::CleanupBusy); return; }
    Tx::Journal previous, journal;
    auto prior = ProfessionSwitchJournal::instance().read(actor->getObjectID(), ghost->getObjectID(), previous);
    if (prior != ProfessionSwitchJournal::Missing && prior != ProfessionSwitchJournal::Ready) { reject(Wire::InternalFailure); return; }
    if (prior == ProfessionSwitchJournal::Ready) journal.petBarriers = previous.petBarriers;
    Time committed;
    after = before;
    if (!after.select(apply.selected, novices, committed.getMiliTime(), 900000)) { reject(Wire::InternalFailure); return; }
    journal.actor = actor->getObjectID(); journal.ghost = ghost->getObjectID(); journal.nonce = session->nonce; journal.session = session->token;
    journal.request = key.id; journal.committedAt = committed.getMiliTime(); journal.before = before; journal.after = after;
    for (int i = 0; i < recipients.size(); ++i) journal.recipients.insert(recipients.get(i)->getObjectID());
    for (int i = 0; i < devices.size(); ++i) {
        auto device = devices.get(i); journal.pets.insert(device->getObjectID());
        journal.petBarriers[device->getObjectID()] = device->getProfessionCallSerial();
    }
    if (!journal.valid()) { reject(Wire::CleanupBusy); return; }
    auto written = ProfessionSwitchJournal::instance().write(journal);
    if (written == ProfessionSwitchJournal::NotWritten) { reject(Wire::InternalFailure); return; }
    // Saved or uncertain: never claim that the old selection/effects survived.
    scheduleProfessionRecovery(actor);
    if (written == ProfessionSwitchJournal::Saved && resumeProfessionSwitch(actor, true)) return;
    sendBytes(client, encodeState(professionSnapshot(actor, *session, 0, Wire::Snapshot, Wire::None)));
}
