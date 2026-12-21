# Profession activation P3 — local source receipt

P3 prepares durable effect provenance, cleanup and Creature Handler storage. The existing three-slot policy and 60-second/15-minute switching rules are unchanged. Enforcement remains hard-disabled in SkillManager and disabled in configuration. No client Apply endpoint is installed.

## Implementation

- `ProfessionEffectProvenance.h` provides the bounded PE1 record: source actor/ghost IDs, required contributor masks, alternative authorizers, captured generations and a verified pharmaceutical item ID. Shared ability sources remain alternatives; reactivation never restores a departed generation. The modifier contributor index avoids a full skill-catalog scan per query.
- `ProfessionEffectContext` captures synchronous command/direct-combat authority. Buffs, raw states/delays, DoTs, group contributions and delayed work preserve that authority. Weak recipient tracking supports cleanup across loaded groups/zones; persistent source metadata rejects stale offline effects before timers/observers resume.
- Buff removal uses existing exact-instance APIs. Squad Leader and SingleUse observers cannot recreate removed effects. Power Boost removal stops ticking and reverses its accumulated HAM changes. DoT callback copies share cancellation; cure/replacement/revocation cancels work, while natural expiry preserves an accepted final tick. P2 hostile leases still close normally.
- `HealEnhanceCommand` passes the actual EnhancePack to `PlayerManager::healEnhance`. Only that verified path assigns the Doctor exception, requiring a crafted pack with uses, possession, matching attribute and medicine eligibility. Existing exempt strength/duration remains unchanged, including source unload/deletion. Buff type or CRC alone grants no exception; new applications still need authorization.
- CH storage preflights mounts, combat, ownership/control and the active pet list. It preserves independent droids/faction pets and one non-vicious adult-level-10-or-less creature, choosing the lowest object ID when necessary. Forced storage must remove the pet from the world and active list, clear its creature link and leave stored device status. Silent failure/rescheduling does not count as success.
- CH calls/orders/taming and owned-pet effects retain generations. Invalid advanced orders clear queued/training work and return an independently permitted basic pet to following its owner. Learned pet commands remain owned. Bounty, slicing/security completion, meditation and scripted Commando charge work also reject stale generations.

## Transaction contract

`prepareProfessionDeactivation` checks the proposed revision/generations and snapshots recipients/pets. P4 must acquire and recheck the complete source/recipient/pet/device lock set and eligibility. `cleanupProfessionDeactivation` rechecks the plan, verifies pet storage, reconciles effects against the proposed state and checks buff removal postconditions. Mutating cleanup entry points remain disabled.

P4 owns the durable pending transaction, lock ordering, state/contribution commit, result publication and crash/retry recovery. Retain the locks through cleanup and commit. Cleanup may already have removed some effects/pets before a later failure; never report success, respawn/recreate them or charge another switching cooldown as an automatic rollback. These helpers do not prove database flush atomicity.

## Persistence and interfaces

Ten named fields are appended across CreatureObject (raw-state tokens/source references), Buff (token/source), PetControlDevice (call/order tokens/sources) and SlicingSession (token/source). Existing named field IDs are unchanged. DoTs add named token/source metadata; transient cancellation/index state is reconstructed. Empty legacy records are not guessed.

The internal PlayerManager healEnhance signature adds an optional EnhancePack argument. Perform a clean IDL regeneration and Debian/GCC build of matching server sources. No CREO/PLAY or activation wire layout changed. Engine3 is read-only and unchanged.

## Verification

The existing gtest target includes `ProfessionActivation.EffectProvenanceAndPetCleanup`; the standalone fixture is `tests/ProfessionActivationEffectTest.cpp`. Local Windows x64 model builds passed 74,084 checks per copy with /W4 /WX, cross-process/cross-copy effect restore and independent Python golden encoding. All 470 selections over the mounted 1,105-row catalog matched independent effect-source calculations for 944 abilities and 285 modifiers (577,630 comparisons per copy). P1 projection and P2 authorization/combat regressions passed.

Generated-interface review verified eleven P3 native signatures, eight write-access paths and unchanged existing field identifiers. Generated files and native products are kept outside this checkout. The client research checkout carries reproducible runners: run_profession_activation_effect_tests.py, verify_profession_activation_idl.py --phase p3, and audit_profession_activation_effects.py.

These checks do not compile/link the full Core3 server or run ObjectDB/gameplay. Debian compilation, persistence/unload/restart, cross-zone/offline cleanup, failed pet storage, observer/callback races, crash recovery and combat-load performance remain integration gates. Legacy buffs/states require verified provenance backfill or an explicit migration/expiration procedure before enforcement; do not infer Doctor exceptions or remove unrestricted Jedi states by name. The P0 shared-TRE load-order issue also remains a deployment gate.

No commit, push, remote change, deployment, Engine3 modification or staged asset change was performed. P4 transactional protocol integration is next.
