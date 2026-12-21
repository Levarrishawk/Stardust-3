// Durable combat participation, independent of activation revisions and ability timers.
#ifndef INCLUDED_ProfessionCombatState_H
#define INCLUDED_ProfessionCombatState_H
#include <stdint.h>
#include <map>
#include <set>
#include <string>

namespace ProfessionCombat {
enum { ClearInterval = 60000, MaxSources = 256, MaxLeases = 4096, MaxKey = 128, MaxRecord = 1200000 };
struct State {
    uint64_t lastAt;
    std::set<uint64_t> sources;
    std::map<std::string, uint64_t> leases;
    State() : lastAt(0) {}
    bool valid() const {
        if (sources.size() > MaxSources || leases.size() > MaxLeases || sources.count(0)) return false;
        for (std::map<std::string, uint64_t>::const_iterator i = leases.begin(); i != leases.end(); ++i) {
            if (i->first.empty() || i->first.size() > MaxKey || !i->second) return false;
            for (size_t n = 0; n < i->first.size(); ++n)
                if (i->first[n] < '!' || i->first[n] > '~') return false;
        }
        return true;
    }
    void touch(uint64_t now) { if (now > lastAt) lastAt = now; }
    void source(uint64_t id, bool open, uint64_t now) {
        if (!now) return;
        if (!id) { touch(now); return; }
        if (open) { sources.insert(id); touch(now); }
        else if (sources.erase(id)) touch(now);
    }
    void lease(std::string const &key, uint64_t until, uint64_t now) {
        if (!now) return;
        touch(now);
        if (until > now) leases[key] = until;
        else leases.erase(key);
    }
    void release(std::string const &key, uint64_t now) {
        if (now && leases.erase(key)) touch(now);
    }
    void expire(uint64_t now) {
        std::map<std::string, uint64_t>::iterator i = leases.begin();
        while (i != leases.end()) {
            if (i->second <= now) { touch(i->second); leases.erase(i++); }
            else ++i;
        }
    }
    void restore(uint64_t now) {
        if (!sources.empty()) { touch(now); sources.clear(); }
        expire(now); // Future hostile work survives logout/restart.
    }
    bool ready(uint64_t now, uint64_t &clearAt) const {
        clearAt = 0;
        if (!valid() || !now || !sources.empty()) return false;
        uint64_t last = lastAt;
        for (std::map<std::string, uint64_t>::const_iterator i = leases.begin(); i != leases.end(); ++i) {
            if (i->second > now) return false;
            if (i->second > last) last = i->second;
        }
        if (!last) return true;
        if (last > UINT64_MAX - ClearInterval) { clearAt = UINT64_MAX; return false; }
        clearAt = last + ClearInterval;
        return now >= clearAt;
    }
};
inline void writeHex(std::string &out, uint64_t value, unsigned bytes) {
    char const *digits = "0123456789abcdef";
    for (unsigned n = 0; n < bytes; ++n) {
        unsigned byte = static_cast<unsigned>((value >> (n * 8)) & 255);
        out += digits[byte >> 4]; out += digits[byte & 15];
    }
}
inline bool readHex(std::string const &text, size_t &at, uint64_t &value, unsigned bytes) {
    if (at > text.size() || bytes * 2 > text.size() - at) return false;
    value = 0;
    for (unsigned n = 0; n < bytes * 2; ++n) {
        char c = text[at++];
        if (!((c >= '0' && c <= '9') || (c >= 'a' && c <= 'f'))) return false;
        unsigned digit = static_cast<unsigned>(c <= '9' ? c - '0' : c - 'a' + 10);
        value |= static_cast<uint64_t>(digit) << ((n / 2) * 8 + (n % 2 ? 0 : 4));
    }
    return true;
}
inline std::string encode(State const &state) {
    if (!state.valid()) return std::string();
    std::string out("PC1:"); writeHex(out, state.lastAt, 8);
    writeHex(out, state.sources.size(), 2); writeHex(out, state.leases.size(), 2);
    for (std::set<uint64_t>::const_iterator i = state.sources.begin(); i != state.sources.end(); ++i) writeHex(out, *i, 8);
    for (std::map<std::string, uint64_t>::const_iterator i = state.leases.begin(); i != state.leases.end(); ++i) {
        writeHex(out, i->first.size(), 2);
        for (size_t n = 0; n < i->first.size(); ++n) writeHex(out, static_cast<unsigned char>(i->first[n]), 1);
        writeHex(out, i->second, 8);
    }
    return out;
}
inline bool decode(std::string const &text, State &result) {
    if (text.size() < 28 || text.size() > MaxRecord || text.compare(0, 4, "PC1:") != 0) return false;
    State candidate; size_t at = 4; uint64_t sources, leases;
    if (!readHex(text, at, candidate.lastAt, 8) || !readHex(text, at, sources, 2) ||
        !readHex(text, at, leases, 2) || sources > MaxSources || leases > MaxLeases) return false;
    for (uint64_t n = 0; n < sources; ++n) {
        uint64_t id; if (!readHex(text, at, id, 8) || !id || !candidate.sources.insert(id).second) return false;
    }
    for (uint64_t n = 0; n < leases; ++n) {
        uint64_t length, value; std::string key;
        if (!readHex(text, at, length, 2) || !length || length > MaxKey) return false;
        for (uint64_t c = 0; c < length; ++c) {
            if (!readHex(text, at, value, 1) || value < 33 || value > 126) return false;
            key += static_cast<char>(value);
        }
        if (!readHex(text, at, value, 8) || !value || !candidate.leases.insert(std::make_pair(key, value)).second) return false;
    }
    if (at != text.size() || !candidate.valid()) return false;
    result = candidate; return true;
}
}
#endif
