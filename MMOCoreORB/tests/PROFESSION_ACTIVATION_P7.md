# Profession activation P7: controlled rollout preparation

Date: December 21, 2026. Status: rollout preparation implemented locally; deployment and enablement are held. Core3's literal `return false` enforcement latch and both `disabled` settings files are unchanged. No server, database, client process, connection or player state was touched.

P6's seven external qualification gates remain blocked. This phase adds a pinned release packet, operator evidence checks, bounded offline State monitoring and this rollout/rollback procedure. It does not certify an untested deployment or supply an enable command. The operational rollout JSON is not a runtime feature flag.

## Prepared packet and tools

The current packet is `C:\SWG-DEV\SRC-Client-Dev\profession-activation\p7-candidate-20261221-122550`:

- `candidate.json` identifies the exact P6 source pins, client executable, renderer, offline profile, matching runtime/`_07` Skills UI, policy/catalog digests and tested P7 tooling. Its candidate ID is `555a0edcee2c05bf8a484c5b1ae5f4d2f72c31979d67bdfad18909f37b662907`.
- `preflight.json` records a **hold**: seven P6 gates plus release freeze, disabled canary and production planning await evidence.
- `evidence-template.json` lists every required scenario with false/blocked defaults. Fill a separate private copy with the reviewing operator, assessment time, summary and hashed evidence artifacts. Do not convert a model-test receipt into a runtime attestation automatically.
- The portable `profession_activation_rollout.py` and operational plan JSON are copied into the packet. No executable, proprietary asset, database or TRE archive is packaged there.

Public source entry points:

| Client checkout | Core3 counterpart |
|---|---|
| `config/profession-activation-rollout.json` | `MMOCoreORB/bin/conf/profession_activation_rollout.json` |
| `tools/python/profession_activation_rollout.py` | `MMOCoreORB/tools/profession_activation_rollout.py` |
| `tools/python/prepare_profession_activation_rollout.py` | Run on the Windows client development checkout. |
| `tools/python/run_profession_activation_rollout_tests.py` | Offline tooling tests on the client development checkout. |

Python 3.10+ and the standard library are sufficient. The packet builder verifies the 17 successful P6 local gates, unchanged qualification logs, source/binary/UI hashes and the exact P7 test receipt. It rejects missing gates, altered production sources, unknown new sources (including extensionless build inputs), different revisions, changed runtime files and ignored authored handoff files. Unchanged pre-existing research remains preserved and pinned. A new candidate ID is required after a change to its inputs.

P6's migration helper and migration-policy JSON were excluded by broad existing ignore rules. P7 adds exact exceptions for those files and the rollout files. Other private tools, nested tool folders, local configuration, proprietary assets and binary outputs remain ignored. Nothing is staged, committed or pushed.

## Required qualification and release evidence

| Gate | Evidence required before proceeding |
|---|---|
| Copied database | Consistent complete copy; all learned ownership retained; explicit initial selection; independent grants resolved; zero unresolved migration cases; idempotent import and actual save/load/restart. |
| Debian/Core3 | Actual GCC/dependency/build receipt, regenerated interfaces, normal unit tests including the migration serialization gtest and isolated startup. The server binary is still marked `pending_debian_build`. |
| ObjectDB/crash recovery | Real failures/restarts around sync decision, remote cleanup, CH storage, mirror/projection and Complete; uncertain sync outcomes, queued old snapshots, pet barriers and lost replies. |
| Effective deployment data | Real server policy and effective skills digests, actual TRE load order and matched client/UI distribution. The client catalog hash alone is insufficient. |
| Legacy effects | Online/offline inventory, indefinite states, periodic effects and slicing work; zero unverified live effects before enforcement; verified Doctor strength/expiration preserved. |
| Matched lifecycle | Actual Apply/reject/no-op, initial revocation, combat/request races, every execution route, Doctor and pet behavior, certification transitions, unrestricted skills, real Skills/browser/toolbar interaction and relog/zone/restart. |
| Cross-version/rollback | Old/mismatched clients and compatible disable; zero-cost training, timers, generations and journals retained; no resurrected effects; Doctor exception retained; any binary downgrade separately qualified. |
| Release freeze | Reviewed source provenance, exact server/client binaries and UI, compiler/dependency receipts, consistent backup and recovery locations. The current working trees are dirty and publication is not performed. |
| Disabled canary | Isolated instance, verified DB/ports, disabled wire mode, Hello/Query/FeatureDisabled Apply, unchanged benefits and reviewed monitoring coverage. |
| Production plan | Explicit whole-instance scope, operator and rollback owner, maintenance/observation window, verified client distribution and stop conditions. No arbitrary elapsed time substitutes for scenario coverage. |

The evidence checker validates identity, completeness, assessment times and attachment hashes. It does not independently execute the claimed runtime tests. Even complete attestations produce `awaiting_enablement_review`, with enforcement and deployment false. Actual enablement remains a separately reviewed change after qualification.

## Staged rollout procedure

1. **Freeze the local candidate.** Preserve its receipts, source pins and existing compatible disabled build. When publication is separately authorized, review the intended client/Core3 source changes and staged file list; exclude binaries, symbols, proprietary assets, databases and private evidence. Record the published revisions and demonstrate their source bytes match the candidate. Changed product bytes require affected qualification and a new packet.
2. **Build and rehearse on a disposable isolated instance.** The operator supplies the Debian build and consistent database copy. Confirm the test instance's database connections, ports and deployment paths before startup. Use suitable non-Jedi test characters. Keep production and this candidate disabled. Run the P6 migration and persistence procedures first.
3. **Run a disabled canary.** Deploy matched capability-aware builds only within the approved isolated instance after its build/startup gates pass. Verify Hello/Query, correct digests, Disabled State and FeatureDisabled for new Apply requests. Confirm that disabled mode retains learned benefits and zero-cost training. Record actual client UI/browser/toolbar behavior and monitor capture coverage.
4. **Complete isolated qualification.** Enforced-path tests need an explicitly reviewed isolated harness/build and test population; this packet does not turn on that path. Record that build's provenance separately. Pass every remaining P6 scenario, including crash recovery and rollback, before considering production enforcement. Verify Jedi/Force exemptions through fixtures first; no live Jedi death test is authorized here. Pause automated movement and ask the operator to position the character as soon as navigation becomes unreliable.
5. **Deploy the qualified production capability disabled.** Verify the exact source/build/resource revisions and server load order again. The user packages TREs; `_07/ui/ui_skill.inc` is the existing staged resource. Avoid duplicate overrides in `_s`. Confirm the approved matched-client distribution and the actual compiled admission path. Core3's non-SWGRealms `ClientIdMessageCallback` checks `getLoginRequiredVersion`; the SWGRealms build delegates session approval differently. A version string alone does not establish activation capability or policy/catalog agreement.
6. **Review enforcement separately.** Require all evidence, target scope, monitoring coverage and rollback rehearsal before any enforcement-capable production change. The current latch is global: the first canary is a separate test instance, and a later production change affects the whole approved instance. A same-galaxy player allowlist would require a separate actor-scoped implementation and qualification. No such allowlist is claimed or configured here.

Do not invent character IDs, target hosts, cohort sizes, credentials or observation durations. The current packet leaves those operational approvals unresolved rather than choosing them for the operator.

## Monitoring and stop conditions

The portable monitor reads **existing application State captures**, not network traffic or a running game. No telemetry hook is installed. Supply JSONL rows containing a monotonic receive timestamp, an opaque connection label and the complete 151-byte v1 State message:

```json
{"at_ms": 0, "connection": "pilot-connection", "packet_hex": "<302 hexadecimal characters from the State message>"}
```

Keep captures/evidence private and outside Git, asset staging and runtime directories. Output contains aggregate counts and issue categories, without raw actor/session IDs. Normal combat/cooldown/stale/rate-limit rejections and FeatureDisabled are counted; exact duplicate final replies are counted without treating retransmission as another change. Older states cannot clear a newer cleanup barrier. Reconnect does not restart the cleanup-age clock.

Pause promotion and investigate malformed/mismatched messages, unexpected mode/timings, critical errors, conflicting results, same-revision authority changes or stalled cleanup. Defaults bound processing to 100,000 rows, 1,024 sessions and 256 final results per session. The 120-second cleanup-stall alert is an operational threshold, **not** a change to the 60-second combat-clear rule or 15-minute switching cooldown. Reaching a monitor bound is itself an incomplete-coverage alert.

Use `--horizon-ms` to assess a pending operation after the last captured row. `--expected-mode` only sets the analyzer's expectation for an already captured test; it never changes server mode. Default is disabled. A clean finite capture is not promotion approval. State messages cannot prove pet-world storage, buff values/provenance, correct projection or database durability; the corresponding runtime evidence is mandatory.

Independently stop testing/promotion for lost learned skills, altered toolbar layouts, forced equipment movement, incorrect Doctor strength/duration, resurrected effects, dependent CH pets remaining active, source/projection inconsistencies, a new crash or a journal uncertainty/quarantine. Retain diagnostic evidence and let the assigned rollback owner act; the monitor performs no automatic rollback.

## Rollback procedure

- Before promotion, preserve the actual compatible disabled **server** binary and build receipt on Debian, plus the matched client/UI and a consistent recovery backup. The locally pinned client executable is not a server rollback artifact.
- Rehearse compatible feature disable on the eventual enforcement-capable build. Restore contributions from retained learned ownership while preserving selection/migration records, cooldown deadlines, combat history, revocation generations, completed journals and pet-call barriers. Keep zero-cost training. Do not resurrect ended effects or refresh pharmaceutical buffs.
- Allow a durable pending decision to recover forward with the compatible schema/journal implementation. An uncertain or corrupt record requires investigation; do not delete it to unblock a character. P6's first-selection generation semantics must be understood by any replacement server binary.
- Qualify binary downgrades separately. Do not restore an older whole live database over later legitimate player progress as a routine feature rollback. A disaster restore requires its own scoped recovery decision.

## Reproduction and local receipt

From the client checkout:

```powershell
python -B tools/python/run_profession_activation_rollout_tests.py
python -B tools/python/prepare_profession_activation_rollout.py
```

The builder returns **2** for prepared/held. Its `--p6-delivery` and `--tests-receipt` arguments can select exact receipts. The portable tool can run from the packet or `MMOCoreORB/tools` on Debian:

```text
python3 -B profession_activation_rollout.py check --candidate /private/packet/candidate.json --output /private/preflight-new
python3 -B profession_activation_rollout.py check --candidate /private/packet/candidate.json --evidence /private/reviewed-evidence.json --output /private/review-new
python3 -B profession_activation_rollout.py monitor --candidate /private/packet/candidate.json --capture /private/pilot-states.jsonl --output /private/monitor-new
```

`check` returns **1** for failed scenario/attachment validation or **2** for a hold/separate enablement review. Invalid command/input also exits nonzero, normally **2**, without a valid new report; inspect the report and its candidate ID rather than treating an exit code as approval. The tool never returns an enabled state. `monitor` returns **1** for alerts and **0** for a capture with no detected alerts; zero is not qualification approval. Existing output directories are rejected.

Final focused P7 tests: `profession-activation/p7-tests-20261221-122549/receipt.json`: **764 checks passed**. They cover every evidence scenario, incomplete/stale/tampered evidence, altered source pins, unknown build inputs, all 470 legal selections, every truncated State prefix, malformed fields, duplicate/conflicting replies, reconnect/stale-state cleanup barriers, monitor bounds, CLI exit semantics and narrow ignore boundaries. Inputs are synthetic; no server/runtime qualification is claimed.

P6's 17 successful local gates are reused only after checking the recorded source, log, executable, renderer, profile and UI hashes. P7 changes no runtime C++ or TRE asset, so no additional native rebuild is required. The client executable remains `6f37b2a3a8e5d5d0ab17edfdd1d552067b5cddd501d2e5c9ab1dcedc0873e342`; both Skills UI copies remain `c674a0028ec43990fd489ecfa7998a47e2cfe747f0c78f1941a550a4be2c3cd8`. Engine3 and unrelated work remain untouched.

P7 preparation is ready for review. Controlled deployment and enforcement remain incomplete until the recorded gates and subsequent explicit rollout authorization are satisfied.
