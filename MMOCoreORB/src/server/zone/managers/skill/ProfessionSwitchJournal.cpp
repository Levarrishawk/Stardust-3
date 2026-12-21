#include "ProfessionSwitchJournal.h"
#include "engine/db/ObjectDatabaseManager.h"
#include "engine/db/LocalDatabase.h"

ProfessionSwitchJournal& ProfessionSwitchJournal::instance() {
    static ProfessionSwitchJournal journal;
    return journal;
}
bool ProfessionSwitchJournal::open() {
    if (table != nullptr) return true;
    auto opened = ObjectDatabaseManager::instance()->loadLocalDatabase("profession_activation", true, 0xFFFF, false);
    if (opened == nullptr) return false;
    ObjectDatabaseManager::instance()->commitLocalTransaction();
    table = opened;
    return true;
}
bool ProfessionSwitchJournal::initialize() {
    Locker guard(&mutex);
    try { return open(); } catch (...) { return false; }
}
ProfessionSwitchJournal::Status ProfessionSwitchJournal::read(uint64 actor, uint64 ghost, ProfessionTransactions::Journal& result) {
    if (!actor || !ghost) return Failed;
    Locker guard(&mutex);
    auto found = cache.find(actor);
    if (found != cache.end()) {
        if (found->second.status == Ready || found->second.status == Uncertain) {
            if (found->second.journal.ghost != ghost) return Failed;
            result = found->second.journal;
        }
        return found->second.status;
    }
    Entry entry;
    try {
        if (!open()) return Failed;
        ObjectOutputStream key; key.writeLong(actor);
        ObjectInputStream data;
        int status = table->getData(&key, &data, engine::db::berkeley::LockMode::READ_COMMITED);
        if (status == DB_NOTFOUND) entry.status = Missing;
        else if (status != 0 || data.size() > ProfessionTransactions::MaximumRecord + 4) entry.status = Failed;
        else if (data.size() < 4) entry.status = Failed;
        else {
            uint32 length = data.readInt();
            if (length > ProfessionTransactions::MaximumRecord || data.size() - data.getOffset() != length) entry.status = Failed;
            else {
                std::string text(data.getBuffer() + data.getOffset(), length);
                if (!ProfessionTransactions::decode(text, entry.journal) || entry.journal.actor != actor || entry.journal.ghost != ghost)
                    entry.status = Failed;
                else entry.status = Ready;
            }
        }
    } catch (...) { entry.status = Failed; }
    cache[actor] = entry;
    if (entry.status == Ready) result = entry.journal;
    return entry.status;
}
ProfessionSwitchJournal::WriteResult ProfessionSwitchJournal::write(const ProfessionTransactions::Journal& journal) {
    std::string encoded = ProfessionTransactions::encode(journal);
    if (encoded.empty()) return NotWritten;
    Locker guard(&mutex);
    engine::db::berkeley::Transaction* transaction = nullptr;
    bool committing = false;
    try {
        if (!open()) return NotWritten;
        auto existing = cache.find(journal.actor);
        if (existing == cache.end()) return NotWritten; // Read/bind actor and ghost before writing.
        if (existing->second.status == Failed || existing->second.status == Uncertain) return Unknown;
        const auto* prior = existing->second.status == Ready ? &existing->second.journal : nullptr;
        if (!ProfessionTransactions::canReplace(prior, journal)) return NotWritten;
        ObjectOutputStream key; key.writeLong(journal.actor);
        ObjectOutputStream value;
        // Engine String serializes a U16 length; bounded fanout journals can exceed 65k.
        value.writeInt(encoded.size());
        value.writeStream(encoded.data(), encoded.size());
        transaction = ObjectDatabaseManager::instance()->startTransaction();
        if (transaction == nullptr) return NotWritten;
        int status = table->tryPutData(&key, &value, transaction);
        if (status != 0) { auto aborted = transaction; transaction = nullptr; aborted->abort(); return NotWritten; }
        committing = true;
        auto commit = transaction; transaction = nullptr; // commitSync consumes the transaction, even on failure.
        int result = ObjectDatabaseManager::instance()->commitTransaction(commit);
        Entry& entry = cache[journal.actor]; entry.journal = journal;
        entry.status = result == 0 ? Ready : Uncertain;
        return result == 0 ? Saved : Unknown;
    } catch (...) {
        if (transaction != nullptr) transaction->abort();
        if (committing) {
            Entry& entry = cache[journal.actor]; entry.journal = journal; entry.status = Uncertain;
            return Unknown;
        }
        return NotWritten;
    }
}
String ProfessionSwitchJournal::authority(uint64 actor, uint64 ghost, const String& mirror) {
    if (!actor || !ghost) return mirror;
    ProfessionTransactions::Journal journal;
    auto status = read(actor, ghost, journal);
    if (status == Missing) return mirror;
    if (status == Failed) return "PA1:INVALID";
    ProfessionActivation::State saved, authoritative;
    if (mirror.isEmpty()) saved = journal.before;
    else if (!ProfessionActivation::decodeState(mirror.toCharArray(), saved)) {
        // An older mirror with excess slots cannot supersede a durable decision.
        // Use the journal itself, never a new selection or a fabricated deadline.
        if (status != Ready || !ProfessionActivation::prepareLoginLoadout(mirror.toCharArray(), saved) ||
            saved.revision - 1 > journal.after.revision || saved.nextSwitchAt > journal.after.nextSwitchAt ||
            saved.lastCombatAt > journal.after.lastCombatAt) return "PA1:INVALID";
        for (unsigned i = 0; i < ProfessionActivation::RestrictedCount; ++i)
            if (saved.generations[i] > journal.after.generations[i]) return "PA1:INVALID";
        saved = journal.after;
    }
    if (!journal.reconcile(saved, authoritative)) return "PA1:INVALID";
    return ProfessionActivation::encodeState(authoritative).c_str();
}
bool ProfessionSwitchJournal::pending(uint64 actor, uint64 ghost) {
    if (!actor || !ghost) return false;
    ProfessionTransactions::Journal journal;
    auto status = read(actor, ghost, journal);
    return status == Failed || status == Uncertain || (status == Ready && journal.phase == ProfessionTransactions::Pending);
}
