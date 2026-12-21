// Persistent state and pure contribution projection. No gameplay or network mutation.
#ifndef INCLUDED_ProfessionActivationModel_H
#define INCLUDED_ProfessionActivationModel_H
#include <stdint.h>
#include <limits.h>
#include <map>
#include <set>
#include <string>
#include <vector>

namespace ProfessionActivation {
enum { StateVersion = 1, PolicyVersion = 1, RestrictedCount = 14, MaximumActive = 3 };
enum { Initialized = 1, LegacyGrantReview = 2 };
typedef std::set<std::string> Names;
typedef std::map<std::string, int> Modifiers;

inline std::string commandKey(std::string name) {
    for (size_t i = 0; i < name.size(); ++i)
        if (name[i] >= 'A' && name[i] <= 'Z') name[i] = static_cast<char>(name[i] + 'a' - 'A');
    return name;
}
inline bool validSelection(uint16_t value) {
    if (value & 0xc000) return false;
    unsigned count = 0;
    for (; value; value >>= 1) count += value & 1;
    return count <= MaximumActive;
}
struct State {
    uint16_t version, policyVersion, flags, selected;
    uint64_t revision, nextSwitchAt, lastCombatAt, generations[RestrictedCount];
    State() : version(StateVersion), policyVersion(PolicyVersion), flags(0), selected(0),
              revision(1), nextSwitchAt(0), lastCombatAt(0) {
        for (unsigned i = 0; i < RestrictedCount; ++i) generations[i] = 1;
    }
    bool valid() const {
        if (version != StateVersion || policyVersion != PolicyVersion || (flags & ~3) ||
            !revision || !validSelection(selected) || (!(flags & Initialized) && selected)) return false;
        for (unsigned i = 0; i < RestrictedCount; ++i) if (!generations[i]) return false;
        return true;
    }
    uint16_t revokedBy(uint16_t next) const {
        // Before first selection, disabled mode may have supplied every learned
        // profession. Retire all unselected epochs, including offline effects.
        return static_cast<uint16_t>(((flags & Initialized) ? selected : 0x3fff) & ~next);
    }
    // Called only after the authoritative transaction has validated combat and effects.
    bool select(uint16_t next, uint16_t learnedNovices, uint64_t now, uint32_t cooldown) {
        if (!valid() || !validSelection(next) || (next & ~learnedNovices) || !now || !cooldown) return false;
        if ((flags & Initialized) && selected == next) return true;
        if (now < nextSwitchAt) return false;
        if (revision == UINT64_MAX || now > UINT64_MAX - cooldown) return false;
        State candidate(*this);
        uint16_t const retired = revokedBy(next);
        for (unsigned i = 0; i < RestrictedCount; ++i) {
            if (retired & (1u << i)) {
                if (generations[i] == UINT64_MAX) return false;
                ++candidate.generations[i];
            }
        }
        candidate.flags |= Initialized;
        candidate.selected = next;
        ++candidate.revision;
        candidate.nextSwitchAt = now + cooldown;
        *this = candidate;
        return true;
    }
};

// A single named ObjectDB string stores PA1: plus 144 bytes encoded as lowercase hex.
// Missing old fields remain empty; invalid nonempty fields are never silently reset.
inline std::string encodeState(State const &state) {
    if (!state.valid()) return std::string();
    std::string text("PA1:");
    char const *digits = "0123456789abcdef";
    uint64_t values[21];
    values[0] = state.version; values[1] = state.policyVersion;
    values[2] = state.flags; values[3] = state.selected;
    values[4] = state.revision; values[5] = state.nextSwitchAt; values[6] = state.lastCombatAt;
    for (unsigned i = 0; i < RestrictedCount; ++i) values[i + 7] = state.generations[i];
    for (unsigned field = 0; field < 21; ++field) {
        unsigned const width = field < 4 ? 2 : 8;
        for (unsigned byte = 0; byte < width; ++byte) {
            unsigned const value = static_cast<unsigned>((values[field] >> (8 * byte)) & 255);
            text += digits[value >> 4]; text += digits[value & 15];
        }
    }
    return text;
}
namespace detail {
inline bool readStateRecord(std::string const &text, State &result, bool prepareLoadout) {
    if (text.size() != 292 || text.compare(0, 4, "PA1:") != 0) return false;
    uint64_t values[21] = {};
    size_t position = 4;
    for (unsigned field = 0; field < 21; ++field) {
        unsigned const width = field < 4 ? 2 : 8;
        for (unsigned byte = 0; byte < width; ++byte) {
            unsigned value = 0;
            for (unsigned nibble = 0; nibble < 2; ++nibble) {
                char const c = text[position++];
                if (!((c >= '0' && c <= '9') || (c >= 'a' && c <= 'f'))) return false;
                value = value * 16 + static_cast<unsigned>(c <= '9' ? c - '0' : c - 'a' + 10);
            }
            values[field] |= static_cast<uint64_t>(value) << (8 * byte);
        }
    }
    State candidate;
    candidate.version = static_cast<uint16_t>(values[0]);
    candidate.policyVersion = static_cast<uint16_t>(values[1]);
    candidate.flags = static_cast<uint16_t>(values[2]); candidate.selected = static_cast<uint16_t>(values[3]);
    candidate.revision = values[4]; candidate.nextSwitchAt = values[5]; candidate.lastCombatAt = values[6];
    for (unsigned i = 0; i < RestrictedCount; ++i) candidate.generations[i] = values[i + 7];
    if (prepareLoadout) {
        // Only a legacy overlap or excess known slots can require a new choice.
        // Validate every other field, including the original flags, before changing it.
        if (candidate.selected & 0xc000) return false;
        if (!validSelection(candidate.selected)) {
            if (!(candidate.flags & Initialized)) return false;
            candidate.selected = 0;
        } else if (!(candidate.flags & LegacyGrantReview)) {
            return false;
        }
        if (!candidate.valid() || candidate.revision >= UINT64_MAX - 1) return false;
        candidate.selected = 0;
        candidate.flags &= ~(Initialized | LegacyGrantReview);
        ++candidate.revision;
    }
    if (!candidate.valid()) return false;
    result = candidate;
    return true;
}
}

inline bool decodeState(std::string const &text, State &result) {
    return detail::readStateRecord(text, result, false);
}

// For an enforced login without a switch journal. A normal Apply retires the
// unselected generations and starts the cooldown only after the player chooses.
inline bool prepareLoginLoadout(std::string const &text, State &result) {
    return detail::readStateRecord(text, result, true);
}

inline State migrateLegacyAbilities(Names const &known, Names const &learned, Names &independent) {
    State state;
    for (Names::const_iterator a = known.begin(); a != known.end(); ++a) {
        std::string const name = commandKey(*a);
        if (!learned.count(name)) independent.insert(name);
        else if (!independent.count(name)) state.flags |= LegacyGrantReview;
    }
    return state;
}

struct Policy {
    std::map<std::string, unsigned> professions;
    std::map<unsigned, std::string> novices;
    Names nonProfessionRoots;
    bool add(std::string const &root, unsigned id, std::string const &novice = std::string()) {
        if (root.empty() || id > RestrictedCount || professions.count(root) ||
            (id && (novice.empty() || novices.count(id)))) return false;
        for (std::map<unsigned, std::string>::const_iterator n = novices.begin(); n != novices.end(); ++n)
            if (id && n->second == novice) return false;
        professions[root] = id;
        if (id) novices[id] = novice;
        return true;
    }
    bool valid() const {
        if (novices.size() != RestrictedCount) return false;
        for (unsigned id = 1; id <= RestrictedCount; ++id) if (!novices.count(id)) return false;
        return true;
    }
};
struct Skill {
    std::string name, parent;
    bool profession, godOnly, hidden;
    Names abilities, schematics, revokedSchematics;
    Modifiers modifiers;
    Skill() : profession(false), godOnly(false), hidden(false) {}
};
struct Projection {
    Names abilities, schematicGroups, revokedGroups;
    Modifiers modifiers;
    unsigned effectiveSkills;
    Projection() : effectiveSkills(0) {}
};
class Catalog {
public:
    bool reset(std::vector<Skill> const &rows, Policy const &policy, std::string &error) {
        if (!policy.valid()) { error = "Invalid profession policy"; return false; }
        std::map<std::string, Skill> skills;
        for (size_t i = 0; i < rows.size(); ++i) {
            if (rows[i].name.empty() || !skills.insert(std::make_pair(rows[i].name, rows[i])).second) {
                error = "Empty or duplicate skill"; return false;
            }
        }
        for (size_t i = 0; i < rows.size(); ++i) {
            Skill const *current = &rows[i];
            Names visited;
            while (current && !current->parent.empty()) {
                if (!visited.insert(current->name).second) { error = "Skill parent cycle"; return false; }
                std::map<std::string, Skill>::const_iterator parent = skills.find(current->parent);
                if (parent == skills.end()) { error = "Missing skill parent: " + current->parent; return false; }
                current = &parent->second;
            }
        }
        std::map<std::string, unsigned> classification;
        Names present;
        for (size_t i = 0; i < rows.size(); ++i) {
            Skill const *current = &rows[i];
            Names visited;
            unsigned id = 0;
            while (current) {
                if (!visited.insert(current->name).second) { error = "Skill parent cycle"; return false; }
                if (current->profession) {
                    std::map<std::string, unsigned>::const_iterator p = policy.professions.find(current->name);
                    if (p == policy.professions.end()) { error = "Unclassified profession: " + current->name; return false; }
                    id = p->second; present.insert(current->name); break;
                }
                if (current->parent.empty()) {
                    if (!policy.nonProfessionRoots.count(current->name) && !(current->godOnly && current->hidden)) {
                        error = "Unclassified skill root: " + current->name; return false;
                    }
                    break;
                }
                std::map<std::string, Skill>::const_iterator parent = skills.find(current->parent);
                if (parent == skills.end()) { error = "Missing skill parent: " + current->parent; return false; }
                current = &parent->second;
            }
            classification[rows[i].name] = id;
        }
        bool complete = present.size() == policy.professions.size();
        for (std::map<unsigned, std::string>::const_iterator n = policy.novices.begin(); n != policy.novices.end(); ++n) {
            std::map<std::string, unsigned>::const_iterator found = classification.find(n->second);
            if (found == classification.end() || found->second != n->first) complete = false;
            else {
                std::map<std::string, unsigned>::const_iterator root = policy.professions.find(skills.find(n->second)->second.parent);
                if (root == policy.professions.end() || root->second != n->first) {
                    error = "Novice is not directly below its profession root"; return false;
                }
            }
        }
        std::map<std::string, Names> sources;
        for (size_t i = 0; i < rows.size(); ++i)
            for (Names::const_iterator a = rows[i].abilities.begin(); a != rows[i].abilities.end(); ++a)
                sources[commandKey(*a)].insert(rows[i].name);
        std::map<std::string, Names> modifierSources;
        for (size_t i = 0; i < rows.size(); ++i)
            for (Modifiers::const_iterator m = rows[i].modifiers.begin(); m != rows[i].modifiers.end(); ++m)
                if (m->second) modifierSources[m->first].insert(rows[i].name);
        skills_.swap(skills); ids_.swap(classification); abilitySources_.swap(sources);
        modifierSources_.swap(modifierSources); policy_ = policy; complete_ = complete;
        error.clear(); return true;
    }
    Catalog() : complete_(false) {}
    bool complete() const { return complete_; }
    bool contains(std::string const &name) const { return skills_.count(name) != 0; }
    unsigned professionId(std::string const &name) const {
        std::map<std::string, unsigned>::const_iterator i = ids_.find(name);
        return i == ids_.end() ? RestrictedCount + 1 : i->second;
    }
    bool knowsAbility(std::string const &ability) const {
        return abilitySources_.count(commandKey(ability)) != 0;
    }
    bool skillEffective(std::string const &name, Names const &owned, State const &state) const {
        if (!owned.count(name) || !contains(name)) return false;
        unsigned const id = professionId(name);
        return !id || (complete_ && state.valid() && !(state.flags & LegacyGrantReview) &&
            (state.flags & Initialized) && (state.selected & (1u << (id - 1))) &&
            (learnedNovices(owned) & (1u << (id - 1))));
    }
    bool abilityEffective(std::string const &ability, Names const &owned, Names const &independent,
                          Names const &known, State const &state) const {
        std::string const key = commandKey(ability);
        if (!known.count(key)) return false; // Preserve explicit revocations.
        if (independent.count(key)) return true;
        std::map<std::string, Names>::const_iterator sources = abilitySources_.find(key);
        if (sources == abilitySources_.end()) return false;
        for (Names::const_iterator s = sources->second.begin(); s != sources->second.end(); ++s)
            if (skillEffective(*s, owned, state)) return true;
        return false;
    }
    bool effectAuthorizers(std::string const &ability, Names const &owned, Names const &independent,
                           Names const &known, State const &state, bool enforced, uint16_t &mask) const {
        mask = 0;
        std::string const key = commandKey(ability);
        if (!known.count(key)) return false;
        if (independent.count(key)) return true;
        std::map<std::string, Names>::const_iterator sources = abilitySources_.find(key);
        if (sources == abilitySources_.end()) return false;
        bool found = false;
        for (Names::const_iterator s = sources->second.begin(); s != sources->second.end(); ++s) {
            if (!owned.count(*s) || (enforced && !skillEffective(*s, owned, state))) continue;
            unsigned const id = professionId(*s);
            if (!id) { mask = 0; return true; }
            mask |= static_cast<uint16_t>(1u << (id - 1)); found = true;
        }
        return found;
    }
    uint16_t effectModifierDependencies(std::string const &modifier, Names const &owned,
                                        State const &state, bool enforced) const {
        uint16_t mask = 0;
        std::map<std::string, Names>::const_iterator sources = modifierSources_.find(modifier);
        if (sources == modifierSources_.end()) return mask;
        for (Names::const_iterator s = sources->second.begin(); s != sources->second.end(); ++s) {
            if (!owned.count(*s) || (enforced && !skillEffective(*s, owned, state))) continue;
            unsigned const id = professionId(*s);
            if (id) mask |= static_cast<uint16_t>(1u << (id - 1));
        }
        return mask;
    }
    uint16_t learnedNovices(Names const &owned) const {
        uint16_t mask = 0;
        for (std::map<unsigned, std::string>::const_iterator i = policy_.novices.begin(); i != policy_.novices.end(); ++i)
            if (owned.count(i->second)) mask |= static_cast<uint16_t>(1u << (i->first - 1));
        return mask;
    }
    bool project(Names const &owned, Names const &independent, State const &state,
                 bool enforced, Projection &result, std::string &error, Names const *knownAbilities = 0) const {
        if (!state.valid()) { error = "Invalid saved activation state"; return false; }
        if (enforced && (!complete_ || (state.flags & LegacyGrantReview) ||
            (state.selected & ~learnedNovices(owned)))) {
            error = "Catalog, legacy provenance, or learned Novice eligibility is unresolved"; return false;
        }
        Projection candidate;
        for (Names::const_iterator a = independent.begin(); a != independent.end(); ++a)
            candidate.abilities.insert(commandKey(*a));
        for (Names::const_iterator name = owned.begin(); name != owned.end(); ++name) {
            std::map<std::string, Skill>::const_iterator found = skills_.find(*name);
            if (found == skills_.end()) { error = "Unknown owned skill: " + *name; return false; }
            unsigned const id = professionId(*name);
            if (enforced && id && (!(state.flags & Initialized) || !(state.selected & (1u << (id - 1))))) continue;
            Skill const &skill = found->second;
            ++candidate.effectiveSkills;
            for (Names::const_iterator a = skill.abilities.begin(); a != skill.abilities.end(); ++a)
                candidate.abilities.insert(commandKey(*a));
            candidate.schematicGroups.insert(skill.schematics.begin(), skill.schematics.end());
            candidate.revokedGroups.insert(skill.revokedSchematics.begin(), skill.revokedSchematics.end());
            for (Modifiers::const_iterator m = skill.modifiers.begin(); m != skill.modifiers.end(); ++m) {
                int64_t const value = static_cast<int64_t>(candidate.modifiers[m->first]) + m->second;
                if (value < INT_MIN || value > INT_MAX) { error = "Skill modifier overflow"; return false; }
                if (value) candidate.modifiers[m->first] = static_cast<int>(value);
                else candidate.modifiers.erase(m->first);
            }
        }
        // Explicit revocations (including admin mode) must not be repaired merely
        // because a still-owned skill once granted the same command.
        if (knownAbilities) {
            Names filtered;
            for (Names::const_iterator a = candidate.abilities.begin(); a != candidate.abilities.end(); ++a)
                if (knownAbilities->count(*a)) filtered.insert(*a);
            candidate.abilities.swap(filtered);
        }
        result = candidate; error.clear(); return true;
    }
    Names allLearnedAbilities(Names const &owned) const {
        Names abilities;
        for (Names::const_iterator i = owned.begin(); i != owned.end(); ++i) {
            std::map<std::string, Skill>::const_iterator skill = skills_.find(*i);
            if (skill == skills_.end()) continue;
            for (Names::const_iterator a = skill->second.abilities.begin(); a != skill->second.abilities.end(); ++a)
                abilities.insert(commandKey(*a));
        }
        return abilities;
    }
private:
    std::map<std::string, Skill> skills_;
    std::map<std::string, unsigned> ids_;
    std::map<std::string, Names> abilitySources_;
    std::map<std::string, Names> modifierSources_;
    Policy policy_;
    bool complete_;
};
}
#endif
