// Switching decision/recovery format and bounded per-connection request ledger.
#ifndef INCLUDED_ProfessionActivationTransaction_H
#define INCLUDED_ProfessionActivationTransaction_H
#include "ProfessionEffectProvenance.h"

namespace ProfessionTransactions {
enum { Pending = 1, Complete = 2, MaximumRecipients = 4096, MaximumPets = 256,
       MaximumBarriers = 4096, MaximumRecord = 240000, MaximumRequests = 256 };
typedef std::vector<unsigned char> Bytes;
inline bool sameAuthority(ProfessionActivation::State const& a, ProfessionActivation::State const& b) {
    if (a.version != b.version || a.policyVersion != b.policyVersion || a.flags != b.flags ||
        a.selected != b.selected || a.nextSwitchAt != b.nextSwitchAt) return false;
    for (unsigned i = 0; i < 14; ++i) if (a.generations[i] != b.generations[i]) return false;
    return true;
}
struct Journal {
    unsigned phase;
    uint64_t actor, ghost, nonce, session, committedAt;
    uint32_t request;
    ProfessionActivation::State before, after;
    std::set<uint64_t> recipients, pets;
    std::map<uint64_t, uint64_t> petBarriers;
    Journal() : phase(Pending), actor(0), ghost(0), nonce(0), session(0), committedAt(0), request(0) {}
    bool valid() const {
        if ((phase != Pending && phase != Complete) || !actor || !ghost || !nonce || !session || !request ||
            !committedAt || !before.valid() || !after.valid() ||
            (before.flags & ProfessionActivation::LegacyGrantReview) ||
            (after.flags & ProfessionActivation::LegacyGrantReview) ||
            recipients.size() > MaximumRecipients || pets.size() > MaximumPets || petBarriers.size() > MaximumBarriers ||
            recipients.count(0) || pets.count(0)) return false;
        ProfessionActivation::State proposed = before;
        if (!proposed.select(after.selected, 0x3fff, committedAt, 900000) ||
            proposed.revision != before.revision + 1 ||
            ProfessionActivation::encodeState(proposed) != ProfessionActivation::encodeState(after)) return false;
        for (std::map<uint64_t, uint64_t>::const_iterator p = petBarriers.begin(); p != petBarriers.end(); ++p)
            if (!p->first) return false;
        for (std::set<uint64_t>::const_iterator p = pets.begin(); p != pets.end(); ++p)
            if (!petBarriers.count(*p)) return false;
        return true;
    }
    // The journal survives older queued ObjectDB snapshots. Only ownership-only
    // revisions may legitimately be newer than a completed switching decision.
    bool reconcile(ProfessionActivation::State const& mirror, ProfessionActivation::State& result) const {
        if (!valid() || !mirror.valid()) return false;
        if (mirror.revision <= after.revision) { result = after; return true; }
        if (phase != Complete || !sameAuthority(mirror, after)) return false;
        result = mirror; return true;
    }
};
inline void string(std::string& out, std::string const& value) {
    ProfessionEffects::append(out, value.size(), 2);
    for (size_t i = 0; i < value.size(); ++i) ProfessionEffects::append(out, static_cast<unsigned char>(value[i]), 1);
}
inline bool string(std::string const& in, size_t& at, std::string& value) {
    uint64_t count;
    if (!ProfessionEffects::take(in, at, 2, count) || count != 292) return false;
    std::string next;
    for (unsigned i = 0; i < count; ++i) {
        uint64_t c;
        if (!ProfessionEffects::take(in, at, 1, c)) return false;
        next += static_cast<char>(c);
    }
    value.swap(next); return true;
}
inline std::string encode(Journal const& j) {
    if (!j.valid()) return std::string();
    std::string out("PJ1:");
    ProfessionEffects::append(out, j.phase, 1);
    uint64_t ids[] = { j.actor, j.ghost, j.nonce, j.session, j.committedAt };
    for (unsigned i = 0; i < 5; ++i) ProfessionEffects::append(out, ids[i], 8);
    ProfessionEffects::append(out, j.request, 4);
    string(out, ProfessionActivation::encodeState(j.before)); string(out, ProfessionActivation::encodeState(j.after));
    ProfessionEffects::append(out, j.recipients.size(), 2);
    ProfessionEffects::append(out, j.pets.size(), 2);
    ProfessionEffects::append(out, j.petBarriers.size(), 2);
    for (std::set<uint64_t>::const_iterator p = j.recipients.begin(); p != j.recipients.end(); ++p) ProfessionEffects::append(out, *p, 8);
    for (std::set<uint64_t>::const_iterator p = j.pets.begin(); p != j.pets.end(); ++p) ProfessionEffects::append(out, *p, 8);
    for (std::map<uint64_t, uint64_t>::const_iterator p = j.petBarriers.begin(); p != j.petBarriers.end(); ++p) {
        ProfessionEffects::append(out, p->first, 8); ProfessionEffects::append(out, p->second, 8);
    }
    return out.size() <= MaximumRecord ? out : std::string();
}
// The dedicated backend accepts only one pending decision and its exact completion.
inline bool canReplace(Journal const* prior, Journal const& next) {
    if (!next.valid()) return false;
    if (!prior) return next.phase == Pending;
    if (!prior->valid() || prior->actor != next.actor || prior->ghost != next.ghost) return false;
    if (prior->phase == Pending) {
        Journal completed = *prior; completed.phase = Complete;
        return next.phase == Complete && encode(completed) == encode(next);
    }
    if (next.phase != Pending || next.before.revision < prior->after.revision || !sameAuthority(next.before, prior->after)) return false;
    for (std::map<uint64_t, uint64_t>::const_iterator p = prior->petBarriers.begin(); p != prior->petBarriers.end(); ++p) {
        std::map<uint64_t, uint64_t>::const_iterator found = next.petBarriers.find(p->first);
        if (found == next.petBarriers.end() || found->second < p->second) return false;
    }
    return true;
}
inline bool decode(std::string const& text, Journal& result) {
    if (text.size() < 1282 || text.size() > MaximumRecord || text.compare(0, 4, "PJ1:")) return false;
    Journal j; size_t at = 4; uint64_t phase, request, recipients, pets, barriers;
    if (!ProfessionEffects::take(text, at, 1, phase) || !ProfessionEffects::take(text, at, 8, j.actor) ||
        !ProfessionEffects::take(text, at, 8, j.ghost) || !ProfessionEffects::take(text, at, 8, j.nonce) ||
        !ProfessionEffects::take(text, at, 8, j.session) || !ProfessionEffects::take(text, at, 8, j.committedAt) ||
        !ProfessionEffects::take(text, at, 4, request)) return false;
    j.phase = static_cast<unsigned>(phase); j.request = static_cast<uint32_t>(request);
    std::string before, after;
    if (!string(text, at, before) || !string(text, at, after) ||
        !ProfessionActivation::decodeState(before, j.before) || !ProfessionActivation::decodeState(after, j.after) ||
        !ProfessionEffects::take(text, at, 2, recipients) || !ProfessionEffects::take(text, at, 2, pets) ||
        !ProfessionEffects::take(text, at, 2, barriers) || recipients > MaximumRecipients || pets > MaximumPets || barriers > MaximumBarriers) return false;
    for (unsigned kind = 0; kind < 3; ++kind) {
        uint64_t count = kind == 0 ? recipients : kind == 1 ? pets : barriers;
        for (unsigned i = 0; i < count; ++i) {
            uint64_t id, generation = 0;
            if (!ProfessionEffects::take(text, at, 8, id) || !id) return false;
            if (!kind) { if (!j.recipients.insert(id).second) return false; }
            else if (kind == 1) { if (!j.pets.insert(id).second) return false; }
            else if (!ProfessionEffects::take(text, at, 8, generation) || !j.petBarriers.insert(std::make_pair(id, generation)).second) return false;
        }
    }
    if (at != text.size() || !j.valid()) return false;
    result = j; return true;
}
struct Request {
    unsigned kind;
    uint32_t id;
    uint64_t expectedRevision;
    uint16_t selected, policy;
    Request() : kind(0), id(0), expectedRevision(0), selected(0), policy(0) {}
    bool operator==(Request const& r) const {
        return kind == r.kind && id == r.id && expectedRevision == r.expectedRevision && selected == r.selected && policy == r.policy;
    }
};
struct Cached { Request key; Bytes reply; };
enum Admission { Fresh, Duplicate, Conflict, Old, Capacity, Limited };
class Session {
public:
    uint64_t actor, nonce, token;
    bool compatible;
    uint32_t highest;
    uint64_t helloAt, queryAt, applyAt;
    std::map<uint32_t, Cached> requests;
    Session() : actor(0), nonce(0), token(0), compatible(false), highest(0), helloAt(0), queryAt(0), applyAt(0) {}
    void reset() { *this = Session(); }
    bool allow(uint64_t now, unsigned kind) {
        uint64_t& previous = kind == 0 ? helloAt : kind == 1 ? queryAt : applyAt;
        unsigned interval = kind == 0 ? 1000 : kind == 1 ? 250 : 1000;
        if (!now || (previous && (now < previous || now - previous < interval))) return false;
        previous = now; return true;
    }
    Admission admit(Request const& request, uint64_t now, Bytes& reply) {
        if (request.kind != 1 && request.kind != 2) return Conflict;
        std::map<uint32_t, Cached>::const_iterator existing = requests.find(request.id);
        if (existing != requests.end()) {
            if (!(existing->second.key == request)) return Conflict;
            reply = existing->second.reply; return Duplicate;
        }
        if (!request.id || request.id <= highest) return Old;
        if (requests.size() >= MaximumRequests) return Capacity;
        Cached cached; cached.key = request; requests.insert(std::make_pair(request.id, cached)); highest = request.id;
        if (!allow(now, request.kind)) return Limited;
        return Fresh;
    }
    void finish(uint32_t id, Bytes const& reply) {
        std::map<uint32_t, Cached>::iterator request = requests.find(id);
        if (request != requests.end() && reply.size() <= 151) request->second.reply = reply;
    }
};
}
#endif
