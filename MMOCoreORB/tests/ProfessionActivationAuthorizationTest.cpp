#define STARDUST_ACTIVATION_MODEL_LIBRARY
#ifndef STARDUST_ACTIVATION_MODEL_TEST
#define STARDUST_ACTIVATION_MODEL_TEST "ProfessionActivationModelTests.cpp"
#endif
#include STARDUST_ACTIVATION_MODEL_TEST
#ifndef STARDUST_COMBAT_STATE_HEADER
#define STARDUST_COMBAT_STATE_HEADER "../../src/engine/shared/library/sharedSkillSystem/src/shared/ProfessionCombatState.h"
#endif
#include STARDUST_COMBAT_STATE_HEADER

namespace {
void authorizationTests() {
    Catalog catalog; std::string error; std::vector<Skill> rows = testRows();
    Names owned = ownedRows(rows), known, independent;
    check(catalog.reset(rows, testPolicy(), error), "authorization catalog");
    known = catalog.allLearnedAbilities(owned); known.erase("admin");
    known.insert("questcommand"); independent.insert("questcommand"); independent.insert("cmd2");
    check(catalog.knowsAbility("CmD1") && !catalog.knowsAbility("unregistered"), "missing characterAbility uses catalog command sources");
    for (unsigned mask = 0; mask < 0x4000; ++mask) if (validSelection(static_cast<uint16_t>(mask))) {
        State state; state.flags = Initialized; state.selected = static_cast<uint16_t>(mask); Projection expected;
        check(catalog.project(owned, independent, state, true, expected, error, &known), "authorization expected projection");
        for (Names::const_iterator a = known.begin(); a != known.end(); ++a)
            check(catalog.abilityEffective(*a, owned, independent, known, state) == (expected.abilities.count(*a) != 0), "execution matches effective source union for every selection");
        check(!catalog.abilityEffective("admin", owned, independent, known, state), "staff revocation survives a still-owned admin skill");
    }
    State state; state.flags = Initialized; state.selected = 1;
    check(catalog.abilityEffective("cmd1", owned, independent, known, state), "queued command initially authorized");
    check(state.select(4, 0x3fff, 1000, 900000), "switch before queued execution");
    check(!catalog.abilityEffective("cmd1", owned, independent, known, state), "queued/direct command denied after its source is inactive");
    check(catalog.abilityEffective("CMD2", owned, independent, known, state), "explicit independent overlap remains authorized");
    state.flags |= LegacyGrantReview;
    check(!catalog.abilityEffective("cmd3", owned, independent, known, state), "unresolved provenance cannot authorize restricted skills");
    check(catalog.abilityEffective("forceshield", owned, independent, known, state) && catalog.abilityEffective("stimpakd", owned, independent, known, state), "Jedi and starter grants stay unrestricted");
    state.version = 99;
    check(!catalog.abilityEffective("cmd3", owned, independent, known, state) && catalog.abilityEffective("track", owned, independent, known, state), "malformed state denies restricted sources without suppressing Ranger");
    known.erase("cmd2");
    check(!catalog.abilityEffective("cmd2", owned, independent, known, state), "explicit revocation overrides an independent grant record");
    state = State(); state.flags = Initialized; state.selected = 1;
    Names after = owned; after.erase("p1_novice");
    check((state.selected & ~catalog.learnedNovices(after)) != 0, "selected Novice surrender is rejected before ownership changes");
    check(!catalog.skillEffective("p1_novice", after, state), "ownership remains required for runtime skill permission");
}
void combatTests() {
    typedef ProfessionCombat::State Combat;
    Combat combat; uint64_t deadline = 99;
    check(combat.ready(1, deadline) && deadline == 0, "never-combat player has no invented waiting period");
    combat.source(10, true, 1000); combat.source(20, true, 2000);
    combat.source(10, false, 3000);
    check(!combat.ready(1000000, deadline), "pet fighting blocks switching after player leaves combat");
    combat.source(20, false, 1000000);
    check(!combat.ready(1059999, deadline) && deadline == 1060000 && combat.ready(1060000, deadline), "continuous 60 seconds starts at the last source exit");
    combat.source(20, false, 1100000);
    check(combat.lastAt == 1000000, "duplicate exit cannot keep extending the gate");
    combat.source(0, false, 1010000); combat.source(0, false, 1000000);
    check(combat.lastAt == 1010000 && !combat.ready(1000000, deadline), "late events and clock rollback cannot shorten combat history");
    combat = Combat(); combat.lease("dot:source:target", 500000, 1000);
    check(!combat.ready(499999, deadline), "outgoing hostile work blocks an otherwise idle source");
    std::string encoded = ProfessionCombat::encode(combat); Combat restored;
    check(ProfessionCombat::decode(encoded, restored), "hostile lease persists");
    restored.restore(2000);
    check(!restored.ready(499999, deadline), "relog retains hostile lease");
    restored.release("dot:source:target", 3000);
    check(!restored.ready(62999, deadline) && restored.ready(63000, deadline), "early cure starts clear interval at cure time");
    restored.release("dot:source:target", 200000);
    check(restored.lastAt == 3000, "duplicate lease cleanup is idempotent");
    check(!combat.ready(559999, deadline) && deadline == 560000 && combat.ready(560000, deadline), "expired leases retain their actual end timestamp");
    combat.expire(900000);
    check(combat.lastAt == 500000 && combat.ready(900000, deadline), "late query does not restart an already elapsed clear interval");
    combat = Combat(); combat.source(44, true, 1000); combat.restore(900000);
    check(combat.sources.empty() && !combat.ready(959999, deadline) && combat.ready(960000, deadline), "restart with open combat requires a fresh continuous interval");
    combat.restore(950000);
    check(combat.lastAt == 900000, "idle relog preserves deadline");
    combat = Combat(); combat.lease("one", 500000, 1000); combat.lease("two", 600000, 2000); combat.release("one", 3000);
    check(!combat.ready(599999, deadline), "curing one effect does not erase another source");
    combat.lease("two", 4000, 3500);
    check(!combat.ready(63999, deadline) && combat.ready(64000, deadline), "duration changes update the real hostile end time");
    combat.lease("two", 5000, 5000);
    check(combat.leases.empty() && combat.lastAt == 5000, "expired duration update cannot leave an old future lease");
    combat = Combat(); combat.lastAt = UINT64_MAX - 5;
    check(!combat.ready(UINT64_MAX, deadline) && deadline == UINT64_MAX, "deadline arithmetic cannot wrap into eligibility");
    combat = Combat(); combat.source(11, true, 1000); combat.lease("dot:12:34", 500000, 2000);
    encoded = ProfessionCombat::encode(combat);
    check(ProfessionCombat::decode(encoded, restored) && ProfessionCombat::encode(restored) == encoded, "canonical full combat record round trip");
    for (size_t n = 0; n < encoded.size(); ++n) {
        restored.lastAt = 77;
        check(!ProfessionCombat::decode(encoded.substr(0, n), restored) && restored.lastAt == 77, "truncated combat record is transactional");
    }
    check(!ProfessionCombat::decode(encoded + "00", restored), "combat record trailing bytes");
    for (size_t n = 4; n < encoded.size(); ++n) {
        std::string bad = encoded; bad[n] = 'X';
        check(!ProfessionCombat::decode(bad, restored), "noncanonical combat hex rejected");
    }
    std::string bad = encoded; bad.replace(20, 4, "0101");
    check(!ProfessionCombat::decode(bad, restored), "excessive source count rejected");
    bad = encoded; bad.replace(0, 4, "PC2:"); check(!ProfessionCombat::decode(bad, restored), "unknown combat schema rejected");
    combat = Combat(); combat.sources.insert(0); check(ProfessionCombat::encode(combat).empty(), "zero combat source ID rejected");
    combat = Combat(); combat.leases[""] = 1; check(ProfessionCombat::encode(combat).empty(), "empty lease identity rejected");
    combat = Combat(); combat.leases[std::string(129, 'a')] = 1; check(ProfessionCombat::encode(combat).empty(), "lease identity bounded");
    combat = Combat(); for (unsigned i = 0; i <= ProfessionCombat::MaxLeases; ++i) combat.leases[number(i)] = 1;
    check(!combat.valid() && ProfessionCombat::encode(combat).empty() && !combat.ready(100000, deadline), "record capacity fails closed");
}
int authorizationUnitTests() {
    int previous = unitTests(); authorizationTests(); combatTests();
    std::cout << "P2 checks=" << checks << " failures=" << failures << '\n';
    return previous || failures ? 1 : 0;
}
}
#ifdef STARDUST_ACTIVATION_GTEST
#include "gtest/gtest.h"
TEST(ProfessionActivation, AuthorizationAndCombatTracking) { EXPECT_EQ(0, authorizationUnitTests()); }
#else
int main(int argc, char **argv) {
    if (argc == 3 && std::string(argv[1]) == "--save-combat") {
        ProfessionCombat::State state; state.source(22, true, 1000); state.lease("dot:12:34", 500000, 2000);
        std::ofstream out(argv[2]); out << ProfessionCombat::encode(state); return out ? 0 : 2;
    }
    if (argc == 3 && std::string(argv[1]) == "--load-combat") {
        std::ifstream in(argv[2]); std::string saved; in >> saved; ProfessionCombat::State state; uint64_t deadline;
        if (!ProfessionCombat::decode(saved, state) || state.sources.count(22) != 1 || state.lastAt != 2000 || state.leases["dot:12:34"] != 500000) return 2;
        state.restore(3000);
        if (state.ready(499999, deadline) || state.ready(559999, deadline) || !state.ready(560000, deadline)) return 3;
        std::cout << "fresh_process_combat_restore=passed clear_at=560000\n"; return 0;
    }
    if (argc != 1) return 2;
    return authorizationUnitTests();
}
#endif
