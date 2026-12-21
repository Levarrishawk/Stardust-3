// Production decision/session models, crash-point simulations and persistence vectors.
#ifndef STARDUST_TRANSACTION_HEADER
#define STARDUST_TRANSACTION_HEADER "../../src/engine/shared/library/sharedSkillSystem/src/shared/ProfessionActivationTransaction.h"
#endif
#include STARDUST_TRANSACTION_HEADER
#include <algorithm>
#include <iostream>
#include <fstream>
#include <cstdlib>
namespace {
namespace Tx = ProfessionTransactions;
using ProfessionActivation::State;
unsigned checks = 0, failures = 0;
void check(bool ok, const char* label) { ++checks; if (!ok) { ++failures; std::cerr << label << '\n'; } }
Tx::Journal golden() {
    Tx::Journal j;
    j.actor = 123; j.ghost = 456; j.nonce = 789; j.session = 987; j.request = 9; j.committedAt = 1000000;
    j.before.flags = ProfessionActivation::Initialized; j.before.selected = 0x203;
    // Three active professions: carbine, pistol and Creature Handler.
    j.after = j.before;
    j.after.select(0x1004, 0x3fff, j.committedAt, 900000);
    j.recipients.insert(123); j.recipients.insert(321); j.pets.insert(444); j.petBarriers[444] = 7;
    return j;
}
void sessionTests() {
    Tx::Session s; Tx::Bytes reply, success(151, 7);
    Tx::Request r; r.kind = 2; r.id = 1; r.expectedRevision = 1; r.policy = 1; r.selected = 7;
    check(s.admit(r, 1000, reply) == Tx::Fresh, "first request");
    check(s.admit(r, 1001, reply) == Tx::Duplicate && reply.empty(), "pending duplicate never reapplies");
    s.finish(1, success);
    check(s.admit(r, 1002, reply) == Tx::Duplicate && reply == success, "lost reply returns exact cached bytes");
    Tx::Request changed = r; ++changed.expectedRevision;
    check(s.admit(changed, 2000, reply) == Tx::Conflict, "same ID different revision conflicts");
    changed = r; changed.selected = 3;
    check(s.admit(changed, 2000, reply) == Tx::Conflict, "same ID different selection conflicts");
    changed = r; changed.kind = 1;
    check(s.admit(changed, 2000, reply) == Tx::Conflict, "query cannot reuse Apply identity");
    changed = r; ++changed.policy;
    check(s.admit(changed, 2000, reply) == Tx::Conflict, "same ID different policy conflicts");
    r.id = 2; check(s.admit(r, 1001, reply) == Tx::Limited, "rate limited request has final identity");
    s.finish(2, Tx::Bytes(151, 14));
    check(s.admit(r, 9000, reply) == Tx::Duplicate && reply[0] == 14, "retry of throttled request cannot become a switch");
    r.id = 4; check(s.admit(r, 2000, reply) == Tx::Fresh, "monotonic IDs may skip");
    r.id = 3; check(s.admit(r, 3000, reply) == Tx::Old, "late ID cannot mutate");
    r.id = 0; check(s.admit(r, 3000, reply) == Tx::Old, "zero ID rejected");
    s.reset();
    check(!s.actor && !s.token && !s.nonce && !s.compatible && s.requests.empty(), "new scene/nonce clears connection ledger");
    for (unsigned i = 1; i <= Tx::MaximumRequests; ++i) {
        r.id = i; check(s.admit(r, uint64_t(i) * 1000, reply) == Tx::Fresh, "bounded ledger admission");
    }
    r.id = Tx::MaximumRequests + 1;
    check(s.admit(r, 900000, reply) == Tx::Capacity, "ledger never evicts old mutations within a nonce");
    s.reset(); r.id = UINT32_MAX;
    check(s.admit(r, 1000, reply) == Tx::Fresh, "last request ID admitted");
    r.id = 1; check(s.admit(r, 2000, reply) == Tx::Old, "request wrap requires fresh nonce");
    s.reset(); check(s.allow(1000, 0) && !s.allow(1999, 0) && s.allow(2000, 0), "Hello throttle");
    check(s.allow(1000, 1) && !s.allow(1249, 1) && s.allow(1250, 1), "query throttle");
    check(!s.allow(100, 1), "monotonic clock reversal fails closed");
}
void journalTests() {
    Tx::Journal j = golden(), decoded;
    std::string saved = Tx::encode(j);
    check(j.valid() && !saved.empty() && Tx::decode(saved, decoded) && Tx::encode(decoded) == saved, "journal round trip");
    for (size_t i = 0; i < saved.size(); ++i) {
        decoded.actor = 999;
        check(!Tx::decode(saved.substr(0, i), decoded) && decoded.actor == 999, "truncated journal leaves destination untouched");
        if (i >= 4) { std::string bad = saved; bad[i] = 'X'; check(!Tx::decode(bad, decoded), "nonhex rejected"); }
    }
    check(!Tx::decode(saved + "00", decoded), "trailing data rejected");
    Tx::Journal bad = j; bad.after.nextSwitchAt++;
    check(!bad.valid(), "deadline must equal original commit plus cooldown");
    bad = j; ++bad.after.revision; check(!bad.valid(), "cannot skip revision");
    bad = j; ++bad.after.generations[3]; check(!bad.valid(), "unrelated epochs cannot change");
    bad = j; bad.petBarriers.clear(); check(!bad.valid(), "every forced stored pet needs durable barrier");
    bad = j; bad.recipients.insert(0); check(!bad.valid(), "zero recipient rejected");
    bad = j; bad.phase = 0; check(!bad.valid(), "unknown journal phase");
    bad = j; bad.before.flags |= ProfessionActivation::LegacyGrantReview; check(!bad.valid(), "migration ambiguity never committed");
    bad = j; bad.before.nextSwitchAt = j.committedAt + 1; check(!bad.valid(), "cooldown cannot be bypassed");
    bad = j; bad.after.selected = bad.before.selected; check(!bad.valid(), "no-op cannot create new journal/cooldown");
    bad = j; bad.recipients.clear();
    for (unsigned i = 1; i <= Tx::MaximumRecipients + 1; ++i) bad.recipients.insert(i);
    check(!bad.valid(), "bounded recipient fanout");
    Tx::Journal large = j;
    for (unsigned i = 1; i <= Tx::MaximumRecipients; ++i) large.recipients.insert(i);
    for (unsigned i = 1; i <= Tx::MaximumBarriers; ++i) large.petBarriers[i] = i;
    check(large.valid() && Tx::encode(large).size() > 65535 && Tx::decode(Tx::encode(large), decoded), "bounded fanout exceeds Engine String safely in the U32-framed backend");
    std::string duplicate = saved;
    const size_t recipientStart = 4 + 2 * (45 + 2 * 294 + 6);
    duplicate.replace(recipientStart + 16, 16, duplicate.substr(recipientStart, 16));
    check(!Tx::decode(duplicate, decoded), "duplicate recipient rejected");
    for (unsigned mask = 0; mask < 0x4000; ++mask) if (ProfessionActivation::validSelection(static_cast<uint16_t>(mask))) {
        Tx::Journal next = j; next.after = next.before;
        bool selected = next.after.select(static_cast<uint16_t>(mask), 0x3fff, next.committedAt, 900000);
        check(selected && next.valid() == (mask != next.before.selected), "all 470 valid next selections");
    }
    check(Tx::canReplace(nullptr, j), "first durable decision may be pending");
    Tx::Journal completed = j; completed.phase = Tx::Complete;
    check(!Tx::canReplace(nullptr, completed), "completion cannot precede its decision");
    check(Tx::canReplace(&j, completed) && !Tx::canReplace(&j, j), "pending accepts only exact forward completion");
    bad = completed; ++bad.petBarriers[444]; check(!Tx::canReplace(&j, bad), "completion cannot replace its original cleanup plan");
    Tx::Journal later = j; later.before = j.after; later.committedAt = j.after.nextSwitchAt; ++later.request;
    later.after = later.before; later.after.select(3, 0x3fff, later.committedAt, 900000);
    check(Tx::canReplace(&completed, later), "next eligible transaction follows completed authority");
    later.petBarriers.clear(); check(!Tx::canReplace(&completed, later), "future switch cannot drop old pet barriers");
    later = j; check(!Tx::canReplace(&completed, later), "old decision cannot roll back a completed revision");
    State initial;
    check(initial.select(0, 0x3fff, 1000, 900000) && initial.revision == 2 && initial.selected == 0, "explicit empty initial selection is a real commit");
    State unchanged = initial;
    check(initial.select(0, 0x3fff, 1001, 900000) && ProfessionActivation::encodeState(initial) == ProfessionActivation::encodeState(unchanged), "same selection preserves deadline/revision");
    check(!initial.select(1, 0, 901000, 900000), "untrained profession rejected");
}
// A fake durable store is intentional: these are crash-model tests, not a Berkeley DB test.
// Replay uses the exact Journal/reconcile/effect primitives used by Core3.
void crashTests() {
    Tx::Journal decision = golden();
    for (unsigned crash = 0; crash < 7; ++crash) {
        State mirror = decision.before, authority;
        std::string disk;
        bool skillEffect = true, petCalled = true, doctorBuff = true;
        ProfessionEffects::Record effect; effect.kind = ProfessionEffects::Skill; effect.actor = 123; effect.ghost = 456; effect.required = 1;
        for (unsigned i = 0; i < 14; ++i) effect.generations[i] = 1;
        ProfessionEffects::Record pharmaceutical; pharmaceutical.kind = ProfessionEffects::Pharmaceutical; pharmaceutical.actor = 123; pharmaceutical.ghost = 456; pharmaceutical.pharmaceutical = 888;
        ProfessionEffects::Lifetime tick, queued = tick;
        if (crash > 0) disk = Tx::encode(decision); // synchronous decision persisted
        if (crash > 1) { skillEffect = false; tick.revoke(); }
        if (crash > 2) petCalled = false;
        if (crash > 3) mirror = decision.after;
        if (crash > 4) { Tx::Journal complete = decision; complete.phase = Tx::Complete; disk = Tx::encode(complete); }
        if (crash > 5) mirror = decision.before; // delayed older ObjectDB snapshot after completion
        if (disk.empty()) {
            check(skillEffect && petCalled && doctorBuff && mirror.revision == 1, "failure before decision leaves gameplay unchanged"); continue;
        }
        Tx::Journal recovered;
        check(Tx::decode(disk, recovered) && recovered.reconcile(mirror, authority), "restart restores committed authority");
        for (unsigned retry = 0; retry < 4; ++retry) {
            if (!effect.permits(&authority)) { skillEffect = false; tick.revoke(); }
            if (uint64_t(7) <= recovered.petBarriers[444]) petCalled = false;
            doctorBuff = pharmaceutical.permits(nullptr, false);
            mirror = authority; recovered.phase = Tx::Complete;
            check(recovered.reconcile(mirror, authority), "idempotent cleanup/recovery");
            check(!skillEffect && !petCalled && doctorBuff && queued.revoked(), "cleanup cancels old callbacks/pets and preserves Doctor item buff");
            check(authority.revision == 2 && authority.nextSwitchAt == 1900000 && authority.generations[0] == 2 && authority.generations[9] == 2, "retries never extend cooldown or increment epochs/revision");
        }
        uint64_t nextCall = std::max(uint64_t(1), recovered.petBarriers[444]) + 1;
        check(nextCall == 8 && nextCall > recovered.petBarriers[444], "fresh explicit pet call survives old barrier; restored old call does not");
        State ownership = authority; ++ownership.revision;
        check(recovered.reconcile(ownership, authority) && authority.revision == 3, "completed decision preserves later ownership revision");
        ownership.selected = 1;
        check(!recovered.reconcile(ownership, authority), "inconsistent newer authority quarantined");
        recovered.phase = Tx::Pending; ownership = recovered.after; ++ownership.revision;
        check(!recovered.reconcile(ownership, authority), "pending decision forbids concurrent ownership mutation");
        State rollback = recovered.after; rollback.selected = 0;
        check(!effect.permits(&rollback, true, false), "feature disable cannot revive revoked epoch");
    }
}
int units() { sessionTests(); journalTests(); crashTests(); std::cout << "checks=" << checks << " failures=" << failures << '\n'; return failures ? 1 : 0; }
}
#ifdef STARDUST_ACTIVATION_GTEST
#include "gtest/gtest.h"
TEST(ProfessionActivation, TransactionDecisionsRecoveryAndRetry) { EXPECT_EQ(0, units()); }
#else
int main(int argc, char** argv) {
    if (argc == 3 && std::string(argv[1]) == "--save") { std::ofstream out(argv[2]); out << Tx::encode(golden()); return out ? 0 : 2; }
    if (argc == 3 && std::string(argv[1]) == "--load") {
        std::ifstream in(argv[2]); std::string record; in >> record; Tx::Journal j; State authority;
        if (!Tx::decode(record, j) || !j.reconcile(j.before, authority) || authority.revision != 2 || authority.nextSwitchAt != 1900000 || authority.selected != 0x1004) return 2;
        std::cout << "fresh_process_journal_restore=passed revision=2 deadline=1900000\n"; return 0;
    }
    return argc == 1 ? units() : 2;
}
#endif
