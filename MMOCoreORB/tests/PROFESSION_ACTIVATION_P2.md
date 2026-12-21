# Profession activation P2 local preparation

December 21, 2026. Server-side authorization and durable combat tracking are implemented locally. Enforcement remains unavailable; settings remain disabled. No switching endpoint, client interface, live-server action, commit or push is included.

Effective skill/ability queries preserve learned ownership for progression. Queue admission, execution, direct/common command checks, combat targets, certifications, templates, slicing, bounty work, medical/group support and creature-pet execution now use the effective policy. The review covers 129 restricted registered command paths and all 23 pet command handlers. Legitimate independent grants and the existing independent droid/faction/basic non-CH pet rules are retained. Droid hardware grants are limited to the existing droid-program catalog.

PlayerObject adds one named `professionCombatState` field. It records open player/pet sources, relevant event/end times and individual hostile-effect leases. DOT metadata retains participating player references through delayed/offline work; cure, replacement, expiry and clearing release the relevant lease. The eligibility helper requires 60 continuous seconds clear and the separate 15-minute switching cooldown. An already-closed record preserves its deadline; an open record at restore conservatively starts a new clear interval. Ownership changes invalidate stale revisions; surrender cannot remove a selected Novice under enforcement.

P2 also corrects P1's mutator annotations: `@dirty` generated read access without reliable save marking. Eight mutators now use normal write access; record writers mark the object updated under its lock after mutation. The generated-interface verifier checks this explicitly.

## Local evidence

Evidence under `C:\SWG-DEV\SRC-Client-Dev\profession-activation`:

- `authorization-20261221-075907`: 77,188 checks per copy, zero failures; fresh-process/cross-copy combat save restoration and independent Python encoding passed.
- `model-20261221-075951`: all 470 selections over the 1,105-row mounted catalog matched independent projection expectations and indexed ability authorization.
- `idl-20261221-082552`: PlayerObject/CreatureObject/SquadLeaderBuff generated; 12 PlayerObject signatures and eight write paths verified; all 102 original named field IDs unchanged.
- `contract-20261221-081424`: 67,671 wire checks per copy, zero failures.
- `p2-audit-20261221-083256`: command/pet/service source paths, mounted sysgroup forwarding and droid hardware boundary reviewed.

The full implementation receipt and remaining qualification are in SD-Src-Client `docs/design/PROFESSION_ACTIVATION_P2.md`. No full Core3 application or ObjectDB runtime was built/tested locally. Debian compilation, actual persistence, locking/race, cross-zone/offline lifecycle and combat-load qualification remain pending.

## Debian follow-up

Regenerate IDL in the normal Core3 build and run the existing test target, including `ProfessionActivation.AuthorizationAndCombatTracking`. Keep Engine3 unchanged and enforcement disabled. With `task_dev_dir` pointing to an existing development output directory, run the engine-independent fixture from MMOCoreORB:

```bash
g++ -std=c++11 -Wall -Wextra -Werror \
  '-DSTARDUST_ACTIVATION_MODEL_HEADER="../src/server/zone/managers/skill/ProfessionActivationModel.h"' \
  '-DSTARDUST_COMBAT_STATE_HEADER="../src/server/zone/managers/skill/ProfessionCombatState.h"' \
  '-DSTARDUST_ACTIVATION_MODEL_TEST="ProfessionActivationModelTest.cpp"' \
  tests/ProfessionActivationAuthorizationTest.cpp -o "$task_dev_dir/profession_activation_authorization_test"
"$task_dev_dir/profession_activation_authorization_test"
"$task_dev_dir/profession_activation_authorization_test" --save-combat "$task_dev_dir/profession_combat_state.txt"
"$task_dev_dir/profession_activation_authorization_test" --load-combat "$task_dev_dir/profession_combat_state.txt"
```

Qualify actual server invocation paths and database persistence on a copy. P3 still owns general effect provenance, revocation generations, immediate recipient cleanup, CH-dependent pet storage and the Doctor pharmaceutical exception. P4 must serialize/recheck the switching transaction and publish state/revision changes. P5/P6 supply the client interface and integrated qualification. Align the shared TRE load order and resolve legacy provenance before enabling anything.
