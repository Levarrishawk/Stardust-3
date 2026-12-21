// P0 wire contract only. No message registration or gameplay authorization.
#ifndef INCLUDED_StardustProfessionActivationProtocol_H
#define INCLUDED_StardustProfessionActivationProtocol_H

#include <stddef.h>
#include <stdint.h>
#include <algorithm>
#include <vector>

namespace StardustProfessionActivation
{
    typedef std::vector<unsigned char> Bytes;
    enum { Version = 1, PolicyVersion = 1, MaximumActive = 3, RestrictedCount = 14 };
    enum Mode { Disabled = 0, Observe = 1, Enforced = 2 };
    enum Outcome { Snapshot = 0, QueryResult = 1, Applied = 2, Rejected = 3, Unchanged = 4 };
    enum Reason {
        None = 0, UnsupportedVersion = 1, PolicyMismatch = 2, CatalogMismatch = 3,
        InvalidSelection = 4, Untrained = 5, InCombat = 6, CombatClearInterval = 7,
        SwitchingCooldown = 8, StaleRevision = 9, NeedsInitialSelection = 10,
        CleanupBusy = 11, PetStorageFailed = 12, SessionMismatch = 13,
        RateLimited = 14, InternalFailure = 15, FeatureDisabled = 16
    };
    enum Gate {
        CombatGate = 1, CombatClearGate = 2, CooldownGate = 4,
        InitialSelectionGate = 8, CleanupGate = 16, PolicyGate = 32
    };
    enum { HelloSize = 90, QuerySize = 36, ApplySize = 40, StateSize = 151 };

    struct Digest {
        unsigned char data[32];
        Digest() { std::fill(data, data + 32, static_cast<unsigned char>(0)); }
    };
    inline bool operator==(Digest const &a, Digest const &b) {
        return std::equal(a.data, a.data + 32, b.data);
    }

    struct Hello {
        uint16_t version, policyVersion;
        Digest policy, catalog;
        uint64_t actor, clientNonce;
        Hello() : version(Version), policyVersion(PolicyVersion), actor(0), clientNonce(0) {}
    };
    struct Query {
        uint16_t version;
        uint32_t request;
        uint64_t actor, session, knownRevision;
        Query() : version(Version), request(0), actor(0), session(0), knownRevision(0) {}
    };
    struct Apply {
        uint16_t version, policyVersion;
        uint32_t request;
        uint64_t actor, session, expectedRevision;
        uint16_t selected;
        Apply() : version(Version), policyVersion(PolicyVersion), request(0), actor(0),
                  session(0), expectedRevision(0), selected(0) {}
    };
    struct State {
        uint16_t version, policyVersion;
        Digest policy, catalog;
        uint64_t actor, clientNonce, session, revision;
        uint32_t request;
        uint8_t outcome;
        uint16_t reason;
        uint8_t mode, initialized;
        uint16_t gates, selected;
        uint64_t serverNow, switchAllowedAt, combatClearAt;
        uint32_t combatClearMs, switchingCooldownMs;
        State() : version(Version), policyVersion(PolicyVersion), actor(0), clientNonce(0),
                  session(0), revision(0), request(0), outcome(Snapshot), reason(None),
                  mode(Disabled), initialized(0), gates(0), selected(0), serverNow(0),
                  switchAllowedAt(0), combatClearAt(0), combatClearMs(0), switchingCooldownMs(0) {}
    };

    inline bool validSelection(uint16_t selected) {
        if (selected & 0xc000) return false;
        unsigned count = 0;
        for (unsigned i = 0; i < RestrictedCount; ++i) count += (selected >> i) & 1;
        return count <= MaximumActive;
    }
    inline bool valid(Hello const &v) {
        return v.version == Version && v.policyVersion && v.actor && v.clientNonce;
    }
    inline bool valid(Query const &v) {
        return v.version == Version && v.request && v.actor && v.session;
    }
    inline bool valid(Apply const &v) {
        return v.version == Version && v.policyVersion && v.request &&
               v.actor && v.session && v.expectedRevision && validSelection(v.selected);
    }
    inline bool valid(State const &v) {
        if (v.version != Version || !v.policyVersion || !v.actor ||
            !v.clientNonce || !v.session || !v.revision || !v.serverNow ||
            v.outcome > Unchanged || v.reason > FeatureDisabled || v.mode > Enforced ||
            v.initialized > 1 || (v.gates & 0xffc0) || !validSelection(v.selected) ||
            (!v.initialized && v.selected) ||
            (v.mode == Enforced && (!v.combatClearMs || !v.switchingCooldownMs))) return false;
        if (v.outcome == Rejected) {
            if (v.reason == None) return false;
            if (!v.request && v.reason != UnsupportedVersion && v.reason != PolicyMismatch &&
                v.reason != CatalogMismatch && v.reason != FeatureDisabled) return false;
        } else {
            if (v.reason != None) return false;
            if ((v.outcome == Snapshot) != (v.request == 0)) return false;
        }
        return true;
    }

    // SWG uses non-reflected CRC-32, polynomial 0x04c11db7, initial/final xor ffffffff.
    inline uint32_t crc(char const *name) {
        uint32_t value = 0xffffffffU;
        while (*name) {
            value ^= static_cast<uint32_t>(static_cast<unsigned char>(*name++)) << 24;
            for (unsigned i = 0; i < 8; ++i)
                value = (value << 1) ^ ((value & 0x80000000U) ? 0x04c11db7U : 0);
        }
        return value ^ 0xffffffffU;
    }
    inline char const *helloName() { return "StardustProfessionActivationHello"; }
    inline char const *queryName() { return "StardustProfessionActivationQuery"; }
    inline char const *applyName() { return "StardustProfessionActivationApply"; }
    inline char const *stateName() { return "StardustProfessionActivationState"; }

    class Writer {
    public:
        Bytes bytes;
        void number(uint64_t value, unsigned width) {
            for (unsigned i = 0; i < width; ++i)
                bytes.push_back(static_cast<unsigned char>(value >> (8 * i)));
        }
        void digest(Digest const &value) { bytes.insert(bytes.end(), value.data, value.data + 32); }
        void header(unsigned fields, char const *name) { number(fields, 2); number(crc(name), 4); }
    };
    class Reader {
    public:
        Reader(void const *data, size_t size) : data_(static_cast<unsigned char const *>(data)),
            size_(size), position_(0), ok_(data != 0 || size == 0) {}
        uint64_t number(unsigned width) {
            if (!ok_ || width > 8 || position_ > size_ || width > size_ - position_) {
                ok_ = false; return 0;
            }
            uint64_t value = 0;
            for (unsigned i = 0; i < width; ++i)
                value |= static_cast<uint64_t>(data_[position_++]) << (8 * i);
            return value;
        }
        Digest digest() {
            Digest value;
            for (unsigned i = 0; i < 32; ++i) value.data[i] = static_cast<unsigned char>(number(1));
            return value;
        }
        bool header(unsigned fields, char const *name) {
            uint64_t const count = number(2), opcode = number(4);
            return ok_ && count == fields && opcode == crc(name);
        }
        bool finish() const { return ok_ && position_ == size_; }
    private:
        unsigned char const *data_;
        size_t size_, position_;
        bool ok_;
    };

    inline bool encode(Hello const &v, Bytes &result) {
        if (!valid(v)) return false;
        Writer w; w.header(6, helloName()); w.number(v.version, 2); w.number(v.policyVersion, 2);
        w.digest(v.policy); w.digest(v.catalog); w.number(v.actor, 8); w.number(v.clientNonce, 8);
        result.swap(w.bytes); return true;
    }
    inline bool decode(void const *data, size_t size, Hello &result) {
        if (size != HelloSize) return false;
        Reader r(data, size); if (!r.header(6, helloName())) return false;
        Hello v; v.version = static_cast<uint16_t>(r.number(2)); v.policyVersion = static_cast<uint16_t>(r.number(2));
        v.policy = r.digest(); v.catalog = r.digest(); v.actor = r.number(8); v.clientNonce = r.number(8);
        if (!r.finish() || !valid(v)) return false;
        result = v; return true;
    }
    inline bool encode(Query const &v, Bytes &result) {
        if (!valid(v)) return false;
        Writer w; w.header(5, queryName()); w.number(v.version, 2); w.number(v.request, 4);
        w.number(v.actor, 8); w.number(v.session, 8); w.number(v.knownRevision, 8);
        result.swap(w.bytes); return true;
    }
    inline bool decode(void const *data, size_t size, Query &result) {
        if (size != QuerySize) return false;
        Reader r(data, size); if (!r.header(5, queryName())) return false;
        Query v; v.version = static_cast<uint16_t>(r.number(2)); v.request = static_cast<uint32_t>(r.number(4));
        v.actor = r.number(8); v.session = r.number(8); v.knownRevision = r.number(8);
        if (!r.finish() || !valid(v)) return false;
        result = v; return true;
    }
    inline bool encode(Apply const &v, Bytes &result) {
        if (!valid(v)) return false;
        Writer w; w.header(7, applyName()); w.number(v.version, 2); w.number(v.policyVersion, 2);
        w.number(v.request, 4); w.number(v.actor, 8); w.number(v.session, 8);
        w.number(v.expectedRevision, 8); w.number(v.selected, 2);
        result.swap(w.bytes); return true;
    }
    inline bool decode(void const *data, size_t size, Apply &result) {
        if (size != ApplySize) return false;
        Reader r(data, size); if (!r.header(7, applyName())) return false;
        Apply v; v.version = static_cast<uint16_t>(r.number(2)); v.policyVersion = static_cast<uint16_t>(r.number(2));
        v.request = static_cast<uint32_t>(r.number(4)); v.actor = r.number(8); v.session = r.number(8);
        v.expectedRevision = r.number(8); v.selected = static_cast<uint16_t>(r.number(2));
        if (!r.finish() || !valid(v)) return false;
        result = v; return true;
    }
    inline bool encode(State const &v, Bytes &result) {
        if (!valid(v)) return false;
        Writer w; w.header(20, stateName()); w.number(v.version, 2); w.number(v.policyVersion, 2);
        w.digest(v.policy); w.digest(v.catalog); w.number(v.actor, 8); w.number(v.clientNonce, 8);
        w.number(v.session, 8); w.number(v.revision, 8); w.number(v.request, 4); w.number(v.outcome, 1);
        w.number(v.reason, 2); w.number(v.mode, 1); w.number(v.initialized, 1); w.number(v.gates, 2);
        w.number(v.selected, 2); w.number(v.serverNow, 8); w.number(v.switchAllowedAt, 8);
        w.number(v.combatClearAt, 8); w.number(v.combatClearMs, 4); w.number(v.switchingCooldownMs, 4);
        result.swap(w.bytes); return true;
    }
    inline bool decode(void const *data, size_t size, State &result) {
        if (size != StateSize) return false;
        Reader r(data, size); if (!r.header(20, stateName())) return false;
        State v; v.version = static_cast<uint16_t>(r.number(2)); v.policyVersion = static_cast<uint16_t>(r.number(2));
        v.policy = r.digest(); v.catalog = r.digest(); v.actor = r.number(8); v.clientNonce = r.number(8);
        v.session = r.number(8); v.revision = r.number(8); v.request = static_cast<uint32_t>(r.number(4));
        v.outcome = static_cast<uint8_t>(r.number(1)); v.reason = static_cast<uint16_t>(r.number(2));
        v.mode = static_cast<uint8_t>(r.number(1)); v.initialized = static_cast<uint8_t>(r.number(1));
        v.gates = static_cast<uint16_t>(r.number(2)); v.selected = static_cast<uint16_t>(r.number(2));
        v.serverNow = r.number(8); v.switchAllowedAt = r.number(8); v.combatClearAt = r.number(8);
        v.combatClearMs = static_cast<uint32_t>(r.number(4)); v.switchingCooldownMs = static_cast<uint32_t>(r.number(4));
        if (!r.finish() || !valid(v)) return false;
        result = v; return true;
    }
}
#endif
