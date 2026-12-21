// Durable authority captured when an ongoing effect is created.
#ifndef INCLUDED_ProfessionEffectProvenance_H
#define INCLUDED_ProfessionEffectProvenance_H
#include "ProfessionActivationModel.h"
#include <atomic>
#include <memory>

namespace ProfessionEffects {
enum { Invalid = 0, Independent = 1, Skill = 2, Pharmaceutical = 3, MaximumClauses = 16 };
// Copies in an asynchronous callback share cancellation with their originating effect.
// This transient lifetime is recreated on restore; no old callback survives a process restart.
class Lifetime {
    std::shared_ptr<std::atomic<bool> > revoked_;
public:
    Lifetime() : revoked_(std::make_shared<std::atomic<bool> >(false)) {}
    void revoke() { revoked_->store(true); }
    bool revoked() const { return revoked_->load(); }
};
struct Pet {
    uint64_t id;
    bool creature, vicious;
    unsigned adultLevel;
    Pet(uint64_t id, bool creature, bool vicious, unsigned adultLevel)
        : id(id), creature(creature), vicious(vicious), adultLevel(adultLevel) {}
};
inline std::set<uint64_t> petsToStore(std::vector<Pet> const &pets) {
    uint64_t basic = 0;
    for (size_t i = 0; i < pets.size(); ++i)
        if (pets[i].creature && !pets[i].vicious && pets[i].adultLevel <= 10 &&
            (!basic || pets[i].id < basic)) basic = pets[i].id;
    std::set<uint64_t> result;
    for (size_t i = 0; i < pets.size(); ++i)
        if (pets[i].creature && pets[i].id != basic) result.insert(pets[i].id);
    return result;
}
struct Record {
    unsigned kind;
    uint64_t actor, ghost, pharmaceutical;
    uint16_t required;
    std::vector<uint16_t> alternatives;
    uint64_t generations[ProfessionActivation::RestrictedCount];
    Record() : kind(Invalid), actor(0), ghost(0), pharmaceutical(0), required(0) {
        for (unsigned i = 0; i < ProfessionActivation::RestrictedCount; ++i) generations[i] = 0;
    }
    bool valid() const {
        if (kind < Independent || kind > Pharmaceutical || (required & 0xc000) ||
            alternatives.size() > MaximumClauses) return false;
        if (kind == Independent) {
            if (required || !alternatives.empty() || pharmaceutical) return false;
        } else if (!actor || !ghost || (kind == Pharmaceutical) != (pharmaceutical != 0)) return false;
        uint16_t used = required;
        for (size_t i = 0; i < alternatives.size(); ++i) {
            if (!alternatives[i] || (alternatives[i] & 0xc000)) return false;
            used |= alternatives[i];
        }
        for (unsigned i = 0; i < ProfessionActivation::RestrictedCount; ++i)
            if ((used & (1u << i)) && !generations[i]) return false;
        return true;
    }
    bool permits(ProfessionActivation::State const *state, bool sourceExists = true, bool enforceSelection = true) const {
        if (!valid()) return false;
        if (kind == Independent || kind == Pharmaceutical) return true;
        if (!sourceExists || !state || !state->valid()) return false;
        uint16_t used = required;
        for (size_t i = 0; i < alternatives.size(); ++i) used |= alternatives[i];
        if (used && (!(state->flags & ProfessionActivation::Initialized) ||
            (state->flags & ProfessionActivation::LegacyGrantReview))) return false;
        uint16_t live = 0;
        for (unsigned i = 0; i < ProfessionActivation::RestrictedCount; ++i)
            if ((!enforceSelection || (state->selected & (1u << i))) && generations[i] == state->generations[i])
                live |= static_cast<uint16_t>(1u << i);
        if ((live & required) != required) return false;
        for (size_t i = 0; i < alternatives.size(); ++i)
            if (!(live & alternatives[i])) return false;
        return true;
    }
};
inline void append(std::string &text, uint64_t value, unsigned bytes) {
    static char const digits[] = "0123456789abcdef";
    for (unsigned i = 0; i < bytes; ++i) {
        unsigned const byte = static_cast<unsigned>((value >> (i * 8)) & 255);
        text += digits[byte >> 4]; text += digits[byte & 15];
    }
}
inline std::string encode(Record const &record) {
    if (!record.valid()) return std::string();
    std::string text("PE1:");
    append(text, record.kind, 1); append(text, record.actor, 8); append(text, record.ghost, 8);
    append(text, record.pharmaceutical, 8); append(text, record.required, 2);
    append(text, record.alternatives.size(), 1);
    for (unsigned i = 0; i < ProfessionActivation::RestrictedCount; ++i) append(text, record.generations[i], 8);
    for (size_t i = 0; i < record.alternatives.size(); ++i) append(text, record.alternatives[i], 2);
    return text;
}
inline bool take(std::string const &text, size_t &at, unsigned bytes, uint64_t &value) {
    if (at + bytes * 2 > text.size()) return false;
    value = 0;
    for (unsigned i = 0; i < bytes; ++i) {
        unsigned byte = 0;
        for (unsigned j = 0; j < 2; ++j) {
            char const c = text[at++];
            if (!((c >= '0' && c <= '9') || (c >= 'a' && c <= 'f'))) return false;
            byte = byte * 16 + static_cast<unsigned>(c <= '9' ? c - '0' : c - 'a' + 10);
        }
        value |= static_cast<uint64_t>(byte) << (i * 8);
    }
    return true;
}
inline bool decode(std::string const &text, Record &result) {
    if (text.size() < 284 || text.size() > 284 + MaximumClauses * 4 || text.compare(0, 4, "PE1:")) return false;
    Record candidate;
    size_t at = 4;
    uint64_t kind, required, count;
    if (!take(text, at, 1, kind) || !take(text, at, 8, candidate.actor) ||
        !take(text, at, 8, candidate.ghost) || !take(text, at, 8, candidate.pharmaceutical) ||
        !take(text, at, 2, required) || !take(text, at, 1, count) || count > MaximumClauses) return false;
    candidate.kind = static_cast<unsigned>(kind); candidate.required = static_cast<uint16_t>(required);
    for (unsigned i = 0; i < ProfessionActivation::RestrictedCount; ++i)
        if (!take(text, at, 8, candidate.generations[i])) return false;
    for (unsigned i = 0; i < count; ++i) {
        uint64_t mask;
        if (!take(text, at, 2, mask)) return false;
        candidate.alternatives.push_back(static_cast<uint16_t>(mask));
    }
    if (at != text.size() || !candidate.valid()) return false;
    result = candidate; return true;
}
}
#endif
