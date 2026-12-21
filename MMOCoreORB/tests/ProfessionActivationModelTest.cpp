// Builds standalone on Windows and through Core3's existing gtest target.
#ifndef STARDUST_ACTIVATION_MODEL_HEADER
#define STARDUST_ACTIVATION_MODEL_HEADER "../../src/engine/shared/library/sharedSkillSystem/src/shared/ProfessionActivationModel.h"
#endif
#include STARDUST_ACTIVATION_MODEL_HEADER
#include <fstream>
#include <iostream>
#include <sstream>
#include <cstdlib>

namespace {
using namespace ProfessionActivation;
unsigned checks = 0, failures = 0;
void check(bool good, char const *what) {
    ++checks;
    if (!good) { ++failures; std::cerr << "FAIL: " << what << '\n'; }
}
std::string number(unsigned n) { std::ostringstream out; out << n; return out.str(); }
Policy testPolicy() {
    Policy policy;
    for (unsigned i = 1; i <= 14; ++i) policy.add("p" + number(i), i, "p" + number(i) + "_novice");
    policy.add("medic", 0); policy.add("ranger", 0); policy.add("jedi", 0);
    policy.add("defense", 0); policy.add("artisan", 0);
    return policy;
}
std::vector<Skill> testRows() {
    std::vector<Skill> rows;
    for (unsigned i = 1; i <= 14; ++i) {
        Skill root; root.name = "p" + number(i); root.profession = true; rows.push_back(root);
        Skill novice; novice.name = root.name + "_novice"; novice.parent = root.name;
        novice.abilities.insert("Cmd" + number(i)); novice.modifiers["aim"] = int(i * 10);
        novice.schematics.insert("group" + number(i));
        if (i <= 2) { novice.abilities.insert("SHARED"); novice.schematics.insert("shared_group"); }
        rows.push_back(novice);
    }
    char const *roots[] = { "medic", "ranger", "jedi", "defense", "artisan" };
    char const *abilities[] = { "stimpakD", "track", "ForceShield", "defend", "craft" };
    for (unsigned i = 0; i < 5; ++i) {
        Skill root; root.name = roots[i]; root.profession = true; rows.push_back(root);
        Skill novice; novice.name = root.name + "_novice"; novice.parent = root.name;
        novice.abilities.insert(abilities[i]); novice.modifiers["base"] = 7;
        novice.schematics.insert("unrestricted_group"); rows.push_back(novice);
    }
    Skill admin; admin.name = "admin_base"; admin.godOnly = admin.hidden = true;
    admin.abilities.insert("admin"); rows.push_back(admin);
    return rows;
}
Names ownedRows(std::vector<Skill> const &rows) {
    Names owned;
    for (size_t i = 0; i < rows.size(); ++i) owned.insert(rows[i].name);
    return owned;
}
std::string projectionText(Projection const &p) {
    std::ostringstream out;
    out << "E:" << p.effectiveSkills << '\n';
    for (Names::const_iterator i = p.abilities.begin(); i != p.abilities.end(); ++i) out << "A:" << *i << '\n';
    for (Modifiers::const_iterator i = p.modifiers.begin(); i != p.modifiers.end(); ++i) out << "M:" << i->first << '=' << i->second << '\n';
    for (Names::const_iterator i = p.schematicGroups.begin(); i != p.schematicGroups.end(); ++i) out << "S:" << *i << '\n';
    for (Names::const_iterator i = p.revokedGroups.begin(); i != p.revokedGroups.end(); ++i) out << "R:" << *i << '\n';
    return out.str();
}
void stateTests() {
    State state;
    check(state.valid() && !state.flags && !state.selected, "legacy/default requires explicit selection");
    std::string encoded = encodeState(state);
    check(encoded.size() == 292 && encoded.substr(0, 20) == "PA1:0100010000000000", "fixed state representation");
    State decoded;
    check(decodeState(encoded, decoded) && encodeState(decoded) == encoded, "state round trip");
    for (size_t n = 0; n < encoded.size(); ++n) {
        State sentinel; sentinel.revision = 99;
        check(!decodeState(encoded.substr(0, n), sentinel) && sentinel.revision == 99, "truncated state is transactional");
    }
    check(!decodeState(encoded + "00", decoded), "trailing state bytes");
    for (size_t n = 4; n < encoded.size(); ++n) {
        std::string bad = encoded; bad[n] = 'G';
        check(!decodeState(bad, decoded), "noncanonical hex rejected");
    }
    State bad;
    bad.version = 2; check(encodeState(bad).empty(), "unknown state version");
    bad = State(); bad.policyVersion = 2; check(!bad.valid(), "unknown policy version");
    bad = State(); bad.flags = 4; check(!bad.valid(), "unknown flags");
    bad = State(); bad.revision = 0; check(!bad.valid(), "zero revision");
    bad = State(); bad.generations[13] = 0; check(!bad.valid(), "zero generation");
    bad = State(); bad.selected = 1; check(!bad.valid(), "uninitialized selection");
    State legacy, reset;
    legacy.flags = LegacyGrantReview;
    legacy.nextSwitchAt = 75000;
    legacy.lastCombatAt = 9000;
    legacy.generations[2] = 7;
    check(prepareLoginLoadout(encodeState(legacy), reset) && !reset.selected && !reset.flags &&
        reset.revision == 2 && reset.generations[2] == 7 && reset.nextSwitchAt == 75000 &&
        reset.lastCombatAt == 9000, "login requires a choice without changing timers or generations");
    check(!prepareLoginLoadout(encodeState(reset), reset) && reset.revision == 2, "relogin does not repeat recovery");
    check(!reset.select(1, 1, 74999, 900000) && !reset.select(8, 7, 75000, 900000) &&
        reset.select(3, 7, 75000, 900000) && reset.generations[2] == 8 && reset.nextSwitchAt == 975000,
        "recovery keeps cooldown, ownership, and first-selection cleanup");
    check(!prepareLoginLoadout(encodeState(reset), reset) && reset.selected == 3, "valid saved loadout retained");
    legacy.flags = Initialized;
    std::string original = encodeState(legacy);
    check(!prepareLoginLoadout(original, reset), "confirmed empty loadout retained");
    std::string excess = original;
    excess.replace(16, 4, "0f00");
    check(!decodeState(excess, reset) && prepareLoginLoadout(excess, reset) && !reset.flags && !reset.selected &&
        reset.revision == 2 && reset.nextSwitchAt == 75000 && reset.generations[2] == 7, "only login can recover excess slots");
    check(!prepareLoginLoadout(excess.substr(0, 291), reset) &&
        !prepareLoginLoadout(std::string(excess).replace(16, 4, "0fc0"), reset) &&
        !prepareLoginLoadout(std::string(excess).replace(12, 4, "0500"), reset) &&
        !prepareLoginLoadout(std::string(excess).replace(20, 16, "ffffffffffffffff"), reset) &&
        !prepareLoginLoadout(std::string(excess).replace(68, 16, "0000000000000000"), reset) &&
        reset.revision == 2, "unknown slots, corruption and exhausted revisions stay blocked");
    for (unsigned mask = 0; mask < 65536; ++mask) {
        unsigned bits = 0; for (unsigned v = mask; v; v >>= 1) bits += v & 1;
        check(validSelection(static_cast<uint16_t>(mask)) == (!(mask & 0xc000) && bits <= 3), "all selection bit masks");
    }
    check(!state.select(1, 0, 1000, 900000) && encodeState(state) == encoded, "untrained Novice rejected");
    check(state.select(0, 0x3fff, 1000, 900000), "explicit empty initial selection");
    check(state.flags == Initialized && state.revision == 2 && state.nextSwitchAt == 901000, "initial cooldown charged");
    for (unsigned i = 0; i < 14; ++i) check(state.generations[i] == 2, "empty initial choice retires every pre-enforcement epoch");
    check(state.select(0, 0x3fff, 1001, 900000) && state.nextSwitchAt == 901000 && state.revision == 2, "no-op preserves deadline/revision");
    check(!state.select(1, 0x3fff, 900999, 900000), "addition into empty slot obeys cooldown");
    check(state.select(7, 0x3fff, 901000, 900000), "three active selection");
    check(!state.select(15, 0x3fff, 1801000, 900000), "four active rejected");
    check(state.select(6, 0x3fff, 1801000, 900000) && state.generations[0] == 3 && state.generations[1] == 2, "only departed generation invalidated");
    check(state.select(7, 0x3fff, 2701000, 900000) && state.generations[0] == 3, "reactivation never revives old generation");
    state.lastCombatAt = 123456;
    encoded = encodeState(state);
    check(decodeState(encoded, decoded) && encodeState(decoded) == encoded && decoded.lastCombatAt == 123456, "all deadlines and epochs persist");
    bad = state; bad.revision = UINT64_MAX; check(!bad.select(0, 0x3fff, UINT64_MAX - 100, 10), "revision overflow");
    bad = state; bad.generations[0] = UINT64_MAX;
    check(!bad.select(0, 0x3fff, 3601000, 900000) && bad.selected == 7, "epoch overflow is transactional");
    bad = state; check(!bad.select(0, 0x3fff, UINT64_MAX - 9, 10), "deadline overflow");
    bad = state; check(!bad.select(0, 0x3fff, 0, 900000), "missing authoritative clock");
    bad = State(); bad.generations[13] = UINT64_MAX; encoded = encodeState(bad);
    check(!bad.select(1, 0x3fff, 1000, 900000) && encodeState(bad) == encoded, "first-selection epoch overflow is transactional");
    encoded = encodeState(State());
    unsigned const offsets[] = { 4, 8, 12, 16, 20, 68 };
    char const *invalid[] = { "0200", "0200", "0400", "0100", "0000000000000000", "0000000000000000" };
    for (unsigned i = 0; i < 6; ++i) {
        std::string corrupt = encoded; corrupt.replace(offsets[i], std::string(invalid[i]).size(), invalid[i]);
        check(!decodeState(corrupt, decoded), "semantic corruption rejected during decode");
    }
    Names known, learned, independent;
    State migrated = migrateLegacyAbilities(known, learned, independent);
    check(!migrated.flags && independent.empty(), "fresh character stays uninitialized without ambiguous grants");
    known.insert("QuestCommand"); known.insert("SHARED"); learned.insert("shared");
    migrated = migrateLegacyAbilities(known, learned, independent);
    check(migrated.flags == LegacyGrantReview && independent.count("questcommand") && !independent.count("shared"), "legacy overlap requires review while disjoint grants are retained");
    independent.insert("shared");
    migrated = migrateLegacyAbilities(known, learned, independent);
    check(!migrated.flags && independent.count("shared"), "explicit independent overlap is unambiguous");
}
void projectionTests() {
    Policy policy = testPolicy(); std::vector<Skill> rows = testRows();
    Names owned = ownedRows(rows), independent; independent.insert("QuestCommand"); independent.insert("Cmd2");
    std::string error; Catalog catalog;
    check(catalog.reset(rows, policy, error) && catalog.complete(), "complete synthetic catalog");
    check(catalog.learnedNovices(owned) == 0x3fff && catalog.professionId("jedi_novice") == 0, "Novice eligibility and Jedi exemption");
    State state; Projection projection;
    check(catalog.project(owned, independent, state, false, projection, error) && projection.modifiers["aim"] == 1050, "disabled mode retains all trained professions");
    check(catalog.project(owned, independent, state, true, projection, error) && !projection.modifiers.count("aim") && projection.modifiers["base"] == 35, "initial selection grants unrestricted sources only");
    check(projection.abilities.count("stimpakd") && projection.abilities.count("track") && projection.abilities.count("forceshield") && projection.abilities.count("defend") && projection.abilities.count("craft"), "all exemption classes effective");
    check(projection.abilities.count("cmd2") && projection.abilities.count("questcommand") && !projection.abilities.count("shared"), "independent restricted overlap survives");
    check(state.select(0x2005, 0x3fff, 1000, 900000), "choose professions 1, 3, 14");
    Names known = catalog.allLearnedAbilities(owned); known.insert("questcommand"); known.erase("admin");
    check(catalog.project(owned, independent, state, true, projection, error, &known), "selected projection");
    check(projection.modifiers["aim"] == 180 && projection.modifiers["base"] == 35, "restricted and unrestricted modifier sums");
    check(projection.abilities.count("cmd1") && projection.abilities.count("cmd3") && projection.abilities.count("cmd14") && !projection.abilities.count("cmd4"), "only active profession commands effective");
    check(projection.abilities.count("shared") && !projection.abilities.count("admin"), "shared command survives and admin revocation stays revoked");
    check(projection.schematicGroups.size() == 5 && projection.schematicGroups.count("shared_group") && !projection.schematicGroups.count("group2"), "schematic group union uses effective sources");
    std::string before = projectionText(projection);
    check(catalog.project(owned, independent, state, true, projection, error, &known) && projectionText(projection) == before, "rebuild is idempotent");
    check(owned == ownedRows(rows), "projection never changes ownership");
    State legacy = state; legacy.flags |= LegacyGrantReview;
    check(!catalog.project(owned, independent, legacy, true, projection, error) && projectionText(projection) == before, "ambiguous migration blocks enforcement without partial output");
    check(catalog.project(owned, independent, legacy, false, projection, error), "legacy provenance does not interrupt disabled mode");
    Names missing = owned; missing.erase("p1_novice");
    check(!catalog.project(missing, independent, state, true, projection, error), "selected untrained profession rejected");
    missing = owned; missing.insert("future_unclassified");
    check(!catalog.project(missing, independent, state, false, projection, error), "unknown owned skill is explicit error");
    std::vector<Skill> broken = rows; broken.push_back(rows[0]);
    check(!catalog.reset(broken, policy, error) && catalog.complete(), "duplicate catalog row leaves prior catalog intact");
    broken = rows; broken[1].parent = "missing"; check(!catalog.reset(broken, policy, error), "missing parent");
    broken = rows; broken[0].parent = broken[1].name; check(!catalog.reset(broken, policy, error), "cycle including profession root");
    broken = rows; broken[0].name = "unknown_profession"; broken[1].parent = broken[0].name;
    check(!catalog.reset(broken, policy, error), "new profession never silently exempted");
    broken = rows; broken.back().godOnly = false; check(!catalog.reset(broken, policy, error), "unclassified nonprofession root");
    Policy duplicate = policy; check(!duplicate.add("new_root", 1, "novice"), "duplicate profession ID");
    duplicate = Policy(); check(duplicate.add("a", 1, "same") && !duplicate.add("b", 2, "same"), "duplicate Novice");
    broken = rows; broken[1].parent = "p1_intermediate";
    Skill intermediate; intermediate.name = "p1_intermediate"; intermediate.parent = "p1"; broken.push_back(intermediate);
    check(!catalog.reset(broken, policy, error), "Novice must directly belong to configured root");
    broken = rows; broken.erase(broken.begin(), broken.begin() + 2);
    check(catalog.reset(broken, policy, error) && !catalog.complete(), "older catalog is available only for disabled projection");
    check(!catalog.project(ownedRows(broken), independent, State(), true, projection, error), "incomplete catalog cannot enforce");
    broken = rows; broken[1].modifiers["overflow"] = INT_MAX; broken[3].modifiers["overflow"] = 1;
    check(catalog.reset(broken, policy, error) && !catalog.project(owned, independent, State(), false, projection, error), "modifier sum overflow rejected");
    broken[1].modifiers["overflow"] = INT_MIN; broken[3].modifiers["overflow"] = -1;
    check(catalog.reset(broken, policy, error) && !catalog.project(owned, independent, State(), false, projection, error), "modifier sum underflow rejected");
    broken[1].modifiers["overflow"] = 17; broken[3].modifiers["overflow"] = -17;
    check(catalog.reset(broken, policy, error) && catalog.project(owned, independent, State(), false, projection, error) && !projection.modifiers.count("overflow"), "cancelled modifier removed");
}
int unitTests() {
    checks = failures = 0; stateTests(); projectionTests();
    std::cout << "checks=" << checks << " failures=" << failures << '\n';
    return failures ? 1 : 0;
}

#if !defined(STARDUST_ACTIVATION_GTEST) && !defined(STARDUST_ACTIVATION_MODEL_LIBRARY)
std::vector<std::string> split(std::string const &text, char delimiter) {
    std::vector<std::string> out; size_t from = 0, to;
    do { to = text.find(delimiter, from); out.push_back(text.substr(from, to - from)); from = to + 1; } while (to != std::string::npos);
    return out;
}
Names names(std::string const &text) {
    Names out; std::vector<std::string> values = split(text, ',');
    for (size_t i = 0; i < values.size(); ++i) if (!values[i].empty()) out.insert(values[i]);
    return out;
}
int corpus(char const *path, char const *outputPath) {
    std::ifstream input(path); Policy policy; std::vector<Skill> rows; std::string line, error;
    while (std::getline(input, line)) {
        std::vector<std::string> f = split(line, '\t');
        if (f.size() == 4 && f[0] == "P") {
            if (!policy.add(f[1], static_cast<unsigned>(std::atoi(f[2].c_str())), f[3])) return 2;
        } else if (f.size() == 2 && f[0] == "N") policy.nonProfessionRoots.insert(f[1]);
        else if (f.size() == 10 && f[0] == "S") {
            Skill skill; skill.name = f[1]; skill.parent = f[2]; skill.profession = f[3] == "1";
            skill.godOnly = f[4] == "1"; skill.hidden = f[5] == "1";
            skill.abilities = names(f[6]); skill.schematics = names(f[8]); skill.revokedSchematics = names(f[9]);
            std::vector<std::string> mods = split(f[7], ',');
            for (size_t i = 0; i < mods.size(); ++i) if (!mods[i].empty()) {
                size_t equal = mods[i].find('='); if (equal == std::string::npos) return 3;
                skill.modifiers[mods[i].substr(0, equal)] = std::atoi(mods[i].substr(equal + 1).c_str());
            }
            rows.push_back(skill);
        } else return 4;
    }
    Catalog catalog;
    if (rows.empty() || !catalog.reset(rows, policy, error) || !catalog.complete()) { std::cerr << error << '\n'; return 5; }
    std::ofstream output(outputPath); Names owned = ownedRows(rows), independent;
    independent.insert("quest_grant"); independent.insert("pistolAccuracy1");
    for (unsigned mask = 0; mask < 0x4000; ++mask) if (validSelection(static_cast<uint16_t>(mask))) {
        State state; state.flags = Initialized; state.selected = static_cast<uint16_t>(mask); Projection projection;
        if (!catalog.project(owned, independent, state, true, projection, error)) { std::cerr << error << '\n'; return 6; }
        Names known = catalog.allLearnedAbilities(owned);
        known.insert("quest_grant"); known.insert("pistolaccuracy1");
        Names external; external.insert("quest_grant"); external.insert("pistolaccuracy1");
        for (Names::const_iterator a = known.begin(); a != known.end(); ++a)
            if (catalog.abilityEffective(*a, owned, external, known, state) != (projection.abilities.count(*a) != 0)) return 8;
        output << "MASK:" << mask << '\n' << projectionText(projection) << "END\n";
    }
    return output ? 0 : 7;
}
int save(char const *path) {
    State state; state.lastCombatAt = 987654;
    if (!state.select(7, 0x3fff, 1000000, 900000) || !state.select(0x2004, 0x3fff, 1900000, 900000)) return 2;
    std::ofstream out(path); out << encodeState(state); return out ? 0 : 3;
}
int load(char const *path) {
    std::ifstream input(path); std::string encoded; input >> encoded; State state;
    if (!decodeState(encoded, state) || state.selected != 0x2004 || state.flags != Initialized ||
        state.revision != 3 || state.nextSwitchAt != 2800000 || state.lastCombatAt != 987654 ||
        state.generations[0] != 2 || state.generations[1] != 2 || state.generations[2] != 1) return 2;
    std::string error; Catalog catalog; Projection projection; std::vector<Skill> rows = testRows();
    if (!catalog.reset(rows, testPolicy(), error) || !catalog.project(ownedRows(rows), Names(), state, true, projection, error)) return 3;
    if (projection.modifiers["aim"] != 170 || projection.abilities.count("cmd1") || projection.abilities.count("cmd2")) return 4;
    std::cout << "fresh_process_restore=passed revision=3 deadline=2800000 aim=170\n"; return 0;
}
#endif
}

#if defined(STARDUST_ACTIVATION_GTEST) && !defined(STARDUST_ACTIVATION_MODEL_LIBRARY)
#include "gtest/gtest.h"
TEST(ProfessionActivation, PersistentStateAndEffectiveContributions) { EXPECT_EQ(0, unitTests()); }
#elif !defined(STARDUST_ACTIVATION_MODEL_LIBRARY)
int main(int argc, char **argv) {
    if (argc == 3 && std::string(argv[1]) == "--save") return save(argv[2]);
    if (argc == 3 && std::string(argv[1]) == "--load") return load(argv[2]);
    if (argc == 4 && std::string(argv[1]) == "--corpus") return corpus(argv[2], argv[3]);
    if (argc != 1) return 2;
    return unitTests();
}
#endif
