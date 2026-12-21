# Profession activation P6: migration and qualification

Date: December 21, 2026. Status: local migration tooling and qualification fixtures implemented; integrated P6 exit remains blocked. Enforcement is still a literal `return false` in Core3, and both settings files remain `disabled`. No database, live server, profession selection, or gameplay effect was changed.

The approved migration policies are recorded in `config/profession-activation-migration.json` and its Core3 counterpart, `MMOCoreORB/bin/conf/profession_activation_migration.json`:

- Keep equipped weapons equipped when their only certification becomes inactive. Use the existing uncertified behavior: damage-range fallback and no weapon DoTs. Do not move, destroy, replace, or automatically unequip items.
- Keep enforcement disabled until legacy effects have expired or have verified provenance. A buff name, icon, CRC, or apparent Doctor origin is not pharmaceutical proof. Verified crafted Doctor buffs retain their exact strength and existing expiration.
- Every existing character explicitly chooses zero to three professions. New restricted Novice boxes stay inactive. Learned boxes, independent grants, ability timers, progression, Jedi/Force rules and permadeath remain intact.

These policies do not change the frozen v1 policy/catalog digests or wire layouts. The migration policy is a rehearsal/rollout contract, not a new runtime enforcement switch.

## Migration tool

`tools/python/profession_activation_migration.py` is mirrored byte-for-byte to `Stardust-3/MMOCoreORB/tools/profession_activation_migration.py`. It uses Python 3.10 or newer and the standard library. It reads pinned, single-table `db_dump` VERSION=3 bytevalue exports from a consistent disposable database copy; it never opens Berkeley DB or connects to Core3/SQL. Raw versus zlib storage must be declared explicitly.

Audit produces private character counts and issues, grouped learned restricted counts, explicit-initial-selection counts, legacy grant ambiguities, buff-token inventory, and journal identities. It never copies account fields into the report. Buff tokens are inventoried without treating their presence as verified provenance. State/DoT/slicing effects and cross-record references still require the actual server lifecycle inventory.

`--prepare` writes candidate exports into a **new output directory**. It requires an attested complete object-table inventory and an explicit journal export, including a verified empty journal for a genuinely pre-journal database. Inputs are pinned by SHA-256 and never overwritten. Preparation does not import anything. Unchanged records retain their original dump bytes; changed records retain every unrelated member payload and update only the named PA1/independent-grant fields.

Missing/empty PA1 becomes the P1 default: uninitialized selection, mask zero, revision one, generation one, no invented cooldown. Known abilities that cannot come from learned skills become retained independent grants. Overlapping learned/possibly independent grants set `LegacyGrantReview`; they are never guessed. A separate explicit review must classify every ambiguity exactly once, pin the raw PlayerObject record, the owning creature's skill-list bytes and the effective catalog export. Clearing a review on an existing state advances its revision without changing selection, epochs or deadlines.

Existing explicit empty selections are preserved exactly. Malformed states, unknown learned boxes, missing owners and selections without a learned Novice are reported and left unchanged. Duplicate fields/IDs, truncation, unsupported dump formats, storage mismatch, stale/partial reviews and input-pin mismatches fail closed. Any journal-owned record requires native authority reconciliation; the converter cannot reset its mirror, complete its decision, erase barriers or resolve it through a grant review.

No effects, pets, toolbar fields, XP, credits, equipment, Force skills or death state are rewritten. No expiry date is fabricated and no wait of an arbitrary number of hours counts as proof: offline saved effects, indefinite states, and callbacks must be accounted for too.

## First-selection qualification fixes

P6 also closes two cutover cases in the P1/P3 production models and Core3 cleanup planning. The first explicit selection retires the revocation epochs of **every unselected restricted profession**, including an explicit empty choice. Disabled mode may previously have supplied those professions despite an uninitialized mask of zero. An offline effect created then cannot become valid later merely because its profession is activated for the first time. Existing initialized choices retain the ordinary outgoing-only rule; repeat/no-op selection does not advance epochs or cooldowns. PA1 serialization and the frozen protocol/policy hashes are unchanged.

Core3 uses the same revocation mask for cleanup preparation, so omitting Creature Handler from the first selection also plans its dependent pet storage. Verified pharmaceutical effects remain exempt. Skill effects with no restricted ability/modifier dependencies remain usable before initial selection and during unrelated legacy-grant review; effects with an actual restricted dependency still require valid reviewed activation. This preserves starter, Ranger and Jedi/Force effects without treating restricted strength contributors as unrestricted.

The model/effect regression fixtures are mirrored into Core3's normal gtest path. P6 composes all 470 first selections with the journal and captured offline effects, including later reactivation. A pending record from an experimental build using different first-selection epochs must be reconciled against its actual producer before use; this phase never rewrites journal decisions. Prior P0-P5 production enforcement was unavailable, so no normal committed switching journal is expected from those builds.

## Running a copied-database rehearsal

1. Use the operator's established consistent-backup procedure for a disposable copy of the full Berkeley DB environment and related SQL state. Do not export actively changing production tables or copy individual live database files without their required logs. Record the source revision, backup identity and matching database-tool version privately.
2. On the isolated copy, export every ObjectDatabase table with the matching `db_dump`, without `-p`. Export `profession_activation.db` separately if present. The directory/index/other LocalDatabase tables are not serialized scene objects and do not belong in `object_dumps`. A verified absent journal can be represented by an empty VERSION=3 bytevalue export; document that absence.
3. Obtain `migration-catalog.json` from the native P6 fixture receipt. It is exported from the actual mounted client skill data, contains proprietary catalog data and belongs in DEV/private qualification storage. Verify the effective server skills resource has the same digest; the local client's digest alone does not pass the server load-order gate.
4. Create a manifest using the structure below, including every object dump, its exact hash and storage mode. `inventory_complete` is an operator attestation, not proof supplied by this converter. Keep manifests, reviews, exports and receipts outside Git and the asset staging tree.
5. Audit, resolve grant reviews with verified records, then prepare a separate candidate. Native serialization tests must pass before importing candidates into **another disposable environment**. Verify imported counts, original learned ownership and independent grants; save/load/restart and audit again. Never import these candidates into a live environment as part of P6 local work.

```json
{
  "schema_version": 1,
  "snapshot_kind": "copied_database",
  "byte_order": "little",
  "inventory_complete": true,
  "catalog": {"path": "migration-catalog.json", "sha256": "<exact file hash>"},
  "object_dumps": [
    {"name": "sceneobjects", "path": "sceneobjects.dump", "compression": "zlib", "sha256": "<exact file hash>"},
    {"name": "buffs", "path": "buffs.dump", "compression": "zlib", "sha256": "<exact file hash>"}
  ],
  "journal_dump": {"path": "profession_activation.dump", "compression": "raw", "sha256": "<exact file hash>"}
}
```

The table list above illustrates the format; it is not a complete galaxy inventory. Relative input paths resolve against the manifest directory. The matching Core3/Engine3 source determines the actual compression setting; do not infer it from a filename.

```text
python3 -B tools/profession_activation_migration.py --manifest /private/copy/manifest.json --output /private/audit-new
python3 -B tools/profession_activation_migration.py --manifest /private/copy/manifest.json --output /private/candidates-new --prepare --grant-reviews /private/reviews.json
```

An optional review has `schema_version: 1`, the catalog file's `catalog_sha256`, and a `characters` object keyed by decimal PlayerObject ID. Each decision contains `record_sha256`, `skill_list_sha256`, and disjoint `independent`/`skill_only` ability arrays covering that character's entire reported ambiguity. Do not convert an audit report into a review automatically.

Audit exit code **2** means qualification is blocked, even if safe candidate files were produced. An invalid request/input exits nonzero without approving migration. `qualified_for_enforcement` and `enforcement_enabled` remain false: this export converter cannot certify a running galaxy.

## Qualification

Run the complete local gate runner from SD-Src-Client:

```powershell
python -B tools/python/run_profession_activation_qualification.py
```

It runs P0 wire, P1 projection, P2 authorization/combat, P3 effects, P4 transactions, P5 client/UI and P6 migration/composed-model fixtures; route audits; read-only IDL generation; native toolbar rendering; the full native x64 compatibility fixture; and the existing guarded four-project x64 client build. Use PowerShell 7 (`pwsh`, or `--powershell` with its path). The build host uses a process-only execution-policy setting; it does not change the machine's policy. The matched UI remains in `_07` and `C:\Stardust-x64`. Source snapshots, private corpus, logs, executables, intermediates and receipts stay in `C:\SWG-DEV\SRC-Client-Dev`.

It verifies the literal disabled enforcement gate, mirrored disabled settings, approved migration decisions, existing uncertified-weapon rules, unchanged Engine3 and source stability. Optional `--migration-manifest`/`--grant-reviews` add a copied-export audit. Exit **1** means a local check failed, **2** means external qualification is blocked, and **0** is reserved for all gates passing. There is no enablement operation.

P6's native fixture composes the actual client, wire, combat, selection, provenance, journal and session models across all 470 legal selections. It covers pending-state command barriers, outgoing revocation across saved tokens and reactivation, the verified pharmaceutical authority exception, CH-dependent pet planning, independent grants, persisted cooldowns, duplicate requests, a lost Applied reply reconciled by Query, and compatible disable restoring learned contributions without reviving revoked epochs. This is model integration, not actual Berkeley DB, pet storage, buff strength/duration or interactive UI evidence.

The new `ProfessionActivationMigrationSerializationTest` is registered through Core3's existing recursive gtest source discovery. It feeds independently encoded old/prepared named-member bytes to the **actual Engine3 reader**, including AbilityList's update counter and String/SortedVector fields. It still requires the authoritative Debian build/run; Windows model tests do not execute it.

## Local verification receipt

Final qualification: `C:\SWG-DEV\SRC-Client-Dev\profession-activation\p6-qualification-20261221-115513\receipt.json`. It records **17 passed, zero failed, seven blocked**, with `local_checks_passed: true`, `qualified_for_enforcement: false` and `enforcement_enabled: false`. The blocked exit is deliberate. Earlier development runs are superseded by this stable-source receipt.

| Local check | Result |
|---|---|
| Migration rehearsal | 119 checks; all 1,105 learned boxes and 944 real abilities, including parameterized social/language names; exact unrelated-field preservation; idempotence; grant review pins; corrupt/duplicate-owner quarantine; journal authority protection and blocked CLI exit. Synthetic exports only. |
| Composed production models | 35,071 checks; all 470 ordinary transitions and all 470 first selections, captured offline effects, CH planning, unrestricted effects, journal/session/codec synchronization and compatible disable. |
| Earlier phase regressions | Wire 67,671 per copy; base model 66,195; authorization 77,203; effects 74,102; transactions 3,598; P5 client/model/UI 14,873. Actual-catalog matrices, route audits and generated interfaces pass. |
| Native UI/compatibility | Toolbar recording canvas 733 checks; full x64 compatibility 34,479 checks, 19,344 malformed-input rejections and five isolated fatal-boundary checks. No game launch or network connection. |
| Native client build | clientUserInterface, clientGame, swgClientUserInterface and SwgClient compile/link with zero errors. Receipt: `x64/diagnostics/client-compile-20261221-115832-618/results.json`. Existing linker/intermediate-directory warnings remain; no warning suppression was added. |
| Enforcement and preservation | Literal false gate and disabled settings verified; approved policies mirrored; Engine3 unchanged; source snapshot stable throughout final qualification; no staged Git files. |

The final executable is delivered only to `C:\Stardust-x64\SwgClient_r.exe`, SHA-256 `6f37b2a3a8e5d5d0ab17edfdd1d552067b5cddd501d2e5c9ab1dcedc0873e342`. The previous executable is retained in `profession-activation/p6-runtime-before-source-fixes` under DEV. Renderer and offline profile remain unchanged. P6 adds no TRE resource: `_07/ui/ui_skill.inc` and the runtime loose UI still match SHA-256 `c674a0028ec43990fd489ecfa7998a47e2cfe747f0c78f1941a550a4be2c3cd8`.

These results do not include the new Engine3 serialization gtest, an actual copied population, real BDB fault injection or an enforced Core3 session. Those remain separate gates below.

## Remaining P6 gates

| Gate | Required evidence |
|---|---|
| Debian/Core3 | Clean regeneration/build with the deployed GCC/dependencies; normal `core3 runUnitTests` including migration serialization, plus startup under the isolated configuration. Engine3 stays read-only. |
| Copied population | Complete consistent copy; account-free counts; explicit selections preserved; ambiguous grants reviewed; no reset of corrupt or journal-owned state; repeat import/audit/save/load/restart is idempotent. No population export is present in the local checkout. |
| Actual journal/ObjectDB | Crash/restart before decision, after sync decision, during remote cleanup and CH storage, after mirror/projection, before/after Complete and lost reply. Include sync-result uncertainty, stale queued snapshots, source/recipient destruction, failed pet storage and durable barriers. |
| Legacy effects | Approved expiration/verified-provenance policy rehearsed against online and offline recipients, indefinite states, periodic effects and slicing work. Verify crafted Doctor strength and expiration without guessing or refreshing them. |
| Effective deployment data | Matched policy/catalog hashes and actual server TRE load order, including distribution of the existing `_07` Skills resource. The P0 server load-order gate is still unresolved. |
| Matched lifecycle/UI | Actual Apply/reject/no-op, concurrent combat/requests, relog/zone/restart, macros/slash/items/direct services, inactive Doctor use, remote Doctor buffs, pet storage and certification loss. Inspect Skills proposal/Cancel, browser ranks/drag and exact toolbar pages/empty slots/bindings/defaults across restart. |
| Cross-version and rollback | Disabled capability negotiation and old/mismatched clients; compatible feature disable restores retained learned contributions while keeping zero-cost training, timers, migrations, barriers and completed revocations. Qualify any binary downgrade separately. Never restore a whole production database over later legitimate progress as routine rollback. |

Production enforcement must remain off. Passing model fixtures does not authorize a live enforcement change. Enforced-path qualification needs an isolated test harness/build and test population reviewed before any such test; this local work does not change the gate to conduct those checks. Verify the Jedi exemption through fixtures first; no live Jedi death test is authorized here.

No server deployment, live DB access, game launch, asset packaging, commit, push or remote change is performed. Full P6 and P7 remain open until the above evidence exists.

## Enforced login loadout (follow-up to the original P6 rehearsal)

For the enforced test build, start Core3 normally. The temporary `CORE3_TEST_LEGACY_SKILL_OVERLAPS` option has been removed. The offline migration tool still reports ambiguous records for review.

1. Log in with an older character who has learned at least four restricted Novice boxes and has unresolved legacy ability overlaps. Look for `Profession loadout selection required for creature` on the first repair. The matching client opens Active Professions when eligible. Restricted professions have no active slots until the player confirms. Recorded independent grants and unrestricted sources remain effective.
2. Choose Carbineer, Bounty Hunter and Doctor. Verify a fourth choice fails. Clear Choices and reconnect before applying. The prompt should return with no automatic selection or new cooldown.
3. Confirm the three choices. Check the commands, modifiers and retained learned boxes, then reconnect and restart. The confirmed loadout must stay in place and the original 15-minute cooldown must continue. On a separate character, confirm an empty loadout and verify it stays empty without another prompt.
4. Test excess slots using isolated fixtures. An otherwise valid record with four known slots and no journal must require a fresh choice while preserving its deadlines. A verified journal controls recovery. Never reset a conflicting or unreadable journal, unknown policy, unknown slot bit or corrupt record.
5. Check an in-memory reconnect with stale command or modifier caches. Core3 rebuilds them before owner baselines. A valid saved loadout stays in place. A player in combat or waiting for the 60-second clear interval can still use the HUD while the prompt is deferred.

An unrecorded duplicate grant follows the learned skill sources. This procedure does not classify legacy effects, change the verified Doctor pharmaceutical exception, or qualify a production rollout.
