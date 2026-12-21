# Profession activation P1 local preparation

December 21, 2026. P1 persistence/projection source is prepared locally. Enforcement remains unavailable and `bin/conf/profession_activation_settings.json` remains disabled. No network handler, switching command or client interface is installed in P1.

`src/server/zone/managers/skill/ProfessionActivationModel.h` is byte-identical to the SD-Src-Client shared model. `tests/ProfessionActivationModelTest.cpp` is its mirrored standalone fixture, also included by `src/tests/ProfessionActivationTest.cpp` in the normal Core3 gtest build.

PlayerObject adds named persistent `professionActivationState` and `professionIndependentAbilities` fields. The first stores the versioned explicit selection, revision, durable timestamps and revocation generations; the second records independent command grants. Learned skill ownership is retained. Existing baseline/delta layouts are unchanged.

SkillManager rebuilds effective command unions, SKILLBOX modifiers and schematic groups on training, surrender and database load. Shared and independent abilities, transient droid sources and rewarded schematic quantities are preserved. Explicit staff/admin revocations remain revoked. Legacy overlap without source provenance is flagged for P6 review; no enforcement may be enabled while such provenance is unresolved. Disabled mode preserves legacy grants when a catalog or saved record is unavailable.

Training uses `Skill::getTrainingPointCost()` (zero), including trainer Lua and budget reconciliation. Raw point metadata remains available for Jedi Force Power and the existing destructive surrender-all selector. XP and other acquisition requirements retain their existing behavior.

## Local evidence

Both native x64 model copies passed 66,180 checks and all 470 valid selections matched an independent Python calculation over the mounted 1,105-row catalog. Fresh writer/reader processes and cross-copy save-format restoration passed. The existing IDL compiler generated PlayerObject successfully; all six new native signatures match, and all 102 existing named ObjectDB field identifiers are unchanged. P0 protocol regression passed 67,671 checks per copy with zero failures.

Evidence under `C:\SWG-DEV\SRC-Client-Dev\profession-activation`:

- `model-20261221-072635/receipt.json`
- `idl-20261221-072247/receipt.json`
- `contract-20261221-072649/receipt.json`

These checks do not replace a complete Debian Core3 build or actual ObjectDB save/relog/restart testing. The integrated P1 exit criterion remains pending that qualification. The full receipt, save format, migration caveats and source handoff are in SD-Src-Client `docs/design/PROFESSION_ACTIVATION_P1.md`.

## Debian follow-up

Regenerate IDL in a clean normal Core3 build and run the existing test target, including `ProfessionActivation.PersistentStateAndEffectiveContributions`. Do not modify Engine3. With `task_dev_dir` set to an existing development output directory, the engine-independent model fixture can also be run from MMOCoreORB:

```bash
g++ -std=c++11 -Wall -Wextra -Werror \
  '-DSTARDUST_ACTIVATION_MODEL_HEADER="../src/server/zone/managers/skill/ProfessionActivationModel.h"' \
  tests/ProfessionActivationModelTest.cpp -o "$task_dev_dir/profession_activation_model_test"
"$task_dev_dir/profession_activation_model_test"
"$task_dev_dir/profession_activation_model_test" --save "$task_dev_dir/profession_activation_state.txt"
"$task_dev_dir/profession_activation_model_test" --load "$task_dev_dir/profession_activation_state.txt"
```

On a database copy, qualify old records, explicit empty and three-profession selections, independent grants, staff revocations, rewarded schematics, repeated relog/restart, deadline preservation and separate non-skill modifier groups. Keep enforcement disabled. P2 must add runtime authorization/combat tracking and selected-Novice surrender/ownership-change rules; P3-P5 supply cleanup, transactional protocol and client integration. P6/P7 must align the shared catalog TRE load order before enablement. No live-server inspection, commit, push or deployment was performed.

December 21 P2 update: see [authorization and combat tracking](PROFESSION_ACTIVATION_P2.md), including the correction to P1 mutator save marking. The P1 receipts above were model/interface evidence and did not establish actual ObjectDB persistence.
