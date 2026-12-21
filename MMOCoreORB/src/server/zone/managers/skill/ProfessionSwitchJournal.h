#ifndef PROFESSIONSWITCHJOURNAL_H_
#define PROFESSIONSWITCHJOURNAL_H_
#include "engine/engine.h"
#include "ProfessionActivationTransaction.h"

// Dedicated synchronous table. Ordinary ObjectDB snapshots never write these keys.
class ProfessionSwitchJournal {
public:
    enum Status { Missing, Ready, Failed, Uncertain };
    enum WriteResult { Saved, NotWritten, Unknown };
private:
    struct Entry {
        Status status = Missing;
        ProfessionTransactions::Journal journal;
    };
    Mutex mutex;
    engine::db::LocalDatabase* table = nullptr;
    std::map<uint64, Entry> cache;
    bool open();
public:
    static ProfessionSwitchJournal& instance();
    bool initialize();
    Status read(uint64 actor, uint64 ghost, ProfessionTransactions::Journal& result);
    WriteResult write(const ProfessionTransactions::Journal& journal);
    String authority(uint64 actor, uint64 ghost, const String& mirror);
    bool pending(uint64 actor, uint64 ghost);
};
#endif
