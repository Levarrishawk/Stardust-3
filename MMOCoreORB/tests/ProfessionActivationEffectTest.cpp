#define STARDUST_ACTIVATION_MODEL_LIBRARY
#ifndef STARDUST_ACTIVATION_MODEL_TEST
#define STARDUST_ACTIVATION_MODEL_TEST "ProfessionActivationModelTests.cpp"
#endif
#include STARDUST_ACTIVATION_MODEL_TEST
#ifndef STARDUST_EFFECT_PROVENANCE_HEADER
#define STARDUST_EFFECT_PROVENANCE_HEADER "../../src/engine/shared/library/sharedSkillSystem/src/shared/ProfessionEffectProvenance.h"
#endif
#include STARDUST_EFFECT_PROVENANCE_HEADER
#include <algorithm>

namespace {
ProfessionEffects::Record goldenEffect() {
    ProfessionEffects::Record effect;
    effect.kind = ProfessionEffects::Skill; effect.actor = 123; effect.ghost = 456;
    effect.required = 4; effect.alternatives.push_back(3);
    for (unsigned i = 0; i < 14; ++i) effect.generations[i] = 1;
    return effect;
}
void effectTests() {
    using ProfessionEffects::Record;
    ProfessionEffects::Lifetime original, queued = original, replacement;
    check(!queued.revoked(), "accepted queued tick may finish after natural expiry");
    original.revoke();
    check(queued.revoked() && !replacement.revoked(), "cure/replacement/revocation cancels only the original effect instance");
    State state; state.flags = Initialized; state.selected = 7;
    Record effect = goldenEffect();
    check(effect.permits(&state), "shared ability and actual modifier contributor authorize original effect");
    State after = state;
    check(after.select(6, 0x3fff, 1000, 1) && effect.permits(&after), "shared ability retains its surviving captured source");
    check(after.select(5, 0x3fff, 1001, 1) && !effect.permits(&after), "newly reactivated source cannot revive an old effect");
    check(after.select(7, 0x3fff, 1002, 1) && !effect.permits(&after), "reactivating all professions still cannot revive old generation");
    after = state;
    check(after.select(3, 0x3fff, 1000, 1) && !effect.permits(&after), "departed strength/duration contributor invalidates effect even with valid shared ability");
    check(!effect.permits(nullptr) && !effect.permits(&state, false), "missing/deleted source fails closed");
    state.flags |= LegacyGrantReview;
    check(!effect.permits(&state), "unresolved source migration is not authority");
    state.flags = Initialized;
    Record pharmaceutical = effect;
    pharmaceutical.kind = ProfessionEffects::Pharmaceutical; pharmaceutical.pharmaceutical = 789;
    check(pharmaceutical.permits(nullptr, false) && pharmaceutical.permits(&after), "verified pharmaceutical survives source deactivation, unload and deletion");
    pharmaceutical.pharmaceutical = 0;
    check(!pharmaceutical.valid() && !pharmaceutical.permits(&state), "exception requires verified item identity");
    Record independent; independent.kind = ProfessionEffects::Independent;
    check(independent.permits(nullptr, false), "starter, Ranger, Jedi and independent effect remains unrestricted");
    independent.required = 1;
    check(!independent.valid(), "independent marker cannot hide a restricted dependency");
    Record unrestricted; unrestricted.kind = ProfessionEffects::Skill;
    unrestricted.actor = 123; unrestricted.ghost = 456;
    State initial;
    check(unrestricted.permits(&initial), "unrestricted skill effect works before initial restricted selection");
    initial.flags = LegacyGrantReview;
    check(unrestricted.permits(&initial), "unrestricted skill effect survives unrelated restricted grant review");
    unrestricted.required = 1; unrestricted.generations[0] = 1;
    check(!unrestricted.permits(&initial), "actual restricted dependency cannot use the unrestricted exception");
    Catalog catalog; std::string error; std::vector<Skill> rows = testRows();
    check(catalog.reset(rows, testPolicy(), error), "effect-source catalog");
    Names owned = ownedRows(rows), known = catalog.allLearnedAbilities(owned), grants;
    uint16_t mask = 99;
    check(catalog.effectAuthorizers("shared", owned, grants, known, state, true, mask) && mask == 3, "capture all effective shared authorizers");
    grants.insert("shared");
    check(catalog.effectAuthorizers("shared", owned, grants, known, state, true, mask) && mask == 0, "explicit independent grant needs no profession epoch");
    known.erase("shared");
    check(!catalog.effectAuthorizers("shared", owned, grants, known, state, true, mask), "revoked raw command cannot create an independent effect");
    check(catalog.effectModifierDependencies("aim", owned, state, true) == 7, "capture only contributing active restricted modifiers");
    check(catalog.effectModifierDependencies("base", owned, state, true) == 0, "unrestricted modifier does not acquire restricted dependency");
    for (unsigned selection = 0; selection < 0x4000; ++selection) {
        if (!validSelection(static_cast<uint16_t>(selection))) continue;
        state.selected = static_cast<uint16_t>(selection);
        bool expected = (selection & 4) && (selection & 3);
        check(effect.permits(&state) == expected, "all 470 selections honor AND contributors and OR authorizers");
        for (unsigned epoch = 0; epoch < 14; ++epoch) {
            State changed = state; ++changed.generations[epoch];
            bool remaining = (selection & 4) && epoch != 2 &&
                ((selection & 1 && epoch != 0) || (selection & 2 && epoch != 1));
            check(effect.permits(&changed) == remaining, "all selected and unrelated generation changes");
        }
    }
    std::string saved = ProfessionEffects::encode(effect);
    Record restored;
    check(saved.size() == 288 && ProfessionEffects::decode(saved, restored) && ProfessionEffects::encode(restored) == saved, "canonical named effect record round trip");
    for (size_t i = 0; i < saved.size(); ++i) {
        restored.actor = 999;
        check(!ProfessionEffects::decode(saved.substr(0, i), restored) && restored.actor == 999, "truncated provenance preserves destination");
        if (i >= 4) {
            std::string corrupt = saved; corrupt[i] = 'X';
            check(!ProfessionEffects::decode(corrupt, restored), "noncanonical provenance rejected");
        }
    }
    check(!ProfessionEffects::decode("", restored) && !ProfessionEffects::decode(saved + "00", restored), "legacy empty and trailing record are not guessed");
    for (unsigned kind = 0; kind < 256; ++kind) {
        Record invalid = effect; invalid.kind = kind;
        check(invalid.valid() == (kind == ProfessionEffects::Skill), "unknown classification cannot grant exception");
    }
    Record invalid = effect; invalid.required = 0x8000;
    check(!invalid.valid(), "unknown restricted bit");
    invalid = effect; invalid.generations[2] = 0;
    check(!invalid.valid(), "missing contributor generation");
    invalid = effect; invalid.alternatives.assign(17, 3);
    check(ProfessionEffects::encode(invalid).empty(), "bounded dependency clauses");
    std::vector<ProfessionEffects::Pet> pets;
    pets.push_back(ProfessionEffects::Pet(100, true, false, 10));
    pets.push_back(ProfessionEffects::Pet(80, true, false, 5));
    pets.push_back(ProfessionEffects::Pet(50, true, true, 5));
    pets.push_back(ProfessionEffects::Pet(10, true, false, 11));
    pets.push_back(ProfessionEffects::Pet(1, false, false, 90));
    std::set<uint64_t> store = ProfessionEffects::petsToStore(pets);
    check(store.size() == 3 && store.count(100) && store.count(50) && store.count(10) && !store.count(80) && !store.count(1), "stow CH-dependent pets; preserve one basic creature and independent droid/faction pets");
    std::reverse(pets.begin(), pets.end());
    check(ProfessionEffects::petsToStore(pets) == store, "pet selection is deterministic across active-list order");
}
int effectUnitTests() {
    int previous = unitTests(); effectTests();
    std::cout << "P3 checks=" << checks << " failures=" << failures << '\n';
    return previous || failures ? 1 : 0;
}
#ifndef STARDUST_ACTIVATION_GTEST
std::vector<std::string> effectSplit(std::string const &text, char delimiter) {
    std::vector<std::string> out; size_t from = 0, to;
    do { to = text.find(delimiter, from); out.push_back(text.substr(from, to - from)); from = to + 1; } while (to != std::string::npos);
    return out;
}
int effectCorpus(char const *path, char const *outputPath) {
    std::ifstream input(path); Policy policy; std::vector<Skill> rows; std::string line, error;
    Names modifiers;
    while (std::getline(input, line)) {
        std::vector<std::string> fields = effectSplit(line, '\t');
        if (fields.size() == 4 && fields[0] == "P") {
            if (!policy.add(fields[1], static_cast<unsigned>(std::atoi(fields[2].c_str())), fields[3])) return 2;
        } else if (fields.size() == 2 && fields[0] == "N") policy.nonProfessionRoots.insert(fields[1]);
        else if (fields.size() == 10 && fields[0] == "S") {
            Skill skill; skill.name = fields[1]; skill.parent = fields[2]; skill.profession = fields[3] == "1";
            skill.godOnly = fields[4] == "1"; skill.hidden = fields[5] == "1";
            std::vector<std::string> abilities = effectSplit(fields[6], ',');
            for (size_t i = 0; i < abilities.size(); ++i) if (!abilities[i].empty()) skill.abilities.insert(abilities[i]);
            std::vector<std::string> mods = effectSplit(fields[7], ',');
            for (size_t i = 0; i < mods.size(); ++i) if (!mods[i].empty()) {
                size_t equal = mods[i].find('='); if (equal == std::string::npos) return 3;
                std::string key = mods[i].substr(0, equal);
                skill.modifiers[key] = std::atoi(mods[i].substr(equal + 1).c_str()); modifiers.insert(key);
            }
            rows.push_back(skill);
        } else return 4;
    }
    Catalog catalog;
    if (rows.empty() || !catalog.reset(rows, policy, error) || !catalog.complete()) return 5;
    Names owned = ownedRows(rows), known = catalog.allLearnedAbilities(owned), independent;
    std::ofstream output(outputPath);
    for (unsigned mask = 0; mask < 0x4000; ++mask) if (validSelection(static_cast<uint16_t>(mask))) {
        State state; state.flags = Initialized; state.selected = static_cast<uint16_t>(mask);
        output << "MASK:" << mask << '\n';
        for (Names::const_iterator a = known.begin(); a != known.end(); ++a) {
            uint16_t sources = 0;
            bool allowed = catalog.effectAuthorizers(*a, owned, independent, known, state, true, sources);
            output << "A:" << *a << ':' << allowed << ':' << sources << '\n';
        }
        for (Names::const_iterator m = modifiers.begin(); m != modifiers.end(); ++m)
            output << "M:" << *m << ':' << catalog.effectModifierDependencies(*m, owned, state, true) << '\n';
    }
    return output ? 0 : 6;
}
#endif
}
#ifdef STARDUST_ACTIVATION_GTEST
#include "gtest/gtest.h"
TEST(ProfessionActivation, EffectProvenanceAndPetCleanup) { EXPECT_EQ(0, effectUnitTests()); }
#else
int main(int argc, char **argv) {
    if (argc == 4 && std::string(argv[1]) == "--effects-corpus") return effectCorpus(argv[2], argv[3]);
    if (argc == 3 && std::string(argv[1]) == "--save-effect") {
        std::ofstream out(argv[2]); out << ProfessionEffects::encode(goldenEffect()); return out ? 0 : 2;
    }
    if (argc == 3 && std::string(argv[1]) == "--load-effect") {
        std::ifstream in(argv[2]); std::string text; in >> text; ProfessionEffects::Record effect;
        State state; state.flags = Initialized; state.selected = 7;
        if (!ProfessionEffects::decode(text, effect) || effect.actor != 123 || effect.ghost != 456 || !effect.permits(&state)) return 2;
        if (!state.select(3, 0x3fff, 1000, 1) || !state.select(7, 0x3fff, 1001, 1) || effect.permits(&state)) return 3;
        std::cout << "fresh_process_effect_restore=passed stale_reactivation=denied\n"; return 0;
    }
    if (argc != 1) return 2;
    return effectUnitTests();
}
#endif
