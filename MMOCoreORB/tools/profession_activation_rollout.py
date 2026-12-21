"""Portable, offline rollout evidence and State-capture checks. Never enables rules.

Python 3.10+, standard library only. Inputs/reports are private operational data;
no sockets, database imports, deployment, game input, Git writes or config writes.
"""
import argparse
from collections import Counter
from datetime import datetime, timezone
import hashlib
import json
from pathlib import Path
import re
import struct

POLICY_SHA = '44b276e1a8ef7f60a8d7f989a78b2b000201f5b4622f44a2131125f440102c60'
REASONS = ('None', 'UnsupportedVersion', 'PolicyMismatch', 'CatalogMismatch', 'InvalidSelection',
           'Untrained', 'InCombat', 'CombatClearInterval', 'SwitchingCooldown', 'StaleRevision',
           'NeedsInitialSelection', 'CleanupBusy', 'PetStorageFailed', 'SessionMismatch',
           'RateLimited', 'InternalFailure', 'FeatureDisabled')
OUTCOMES = ('Snapshot', 'QueryResult', 'Applied', 'Rejected', 'Unchanged')
MODES = ('disabled', 'observe', 'enforced')
REQUIREMENTS = {
    'copied-database-audit': ('consistent_complete_copy', 'learned_ownership_preserved', 'explicit_initial_selection',
        'independent_grants_reviewed', 'zero_unresolved_migration_cases', 'idempotent_import', 'save_load_restart'),
    'debian-core3-build-and-gtests': ('gcc_build', 'regenerated_idl', 'core3_unit_tests', 'migration_serialization_gtest', 'isolated_startup'),
    'objectdb-restart-crash-recovery': ('before_sync_decision', 'after_sync_decision', 'during_remote_cleanup',
        'during_pet_storage', 'after_mirror_projection', 'before_after_complete', 'uncertain_sync_result',
        'stale_queued_snapshots', 'durable_pet_barriers', 'lost_reply_recovery'),
    'effective-server-catalog': ('server_policy_digest', 'server_effective_skills_digest', 'actual_tre_load_order',
        'matched_client_build', 'matched_skills_ui'),
    'legacy-effect-migration': ('online_and_offline_inventory', 'indefinite_states', 'periodic_effects', 'slicing_callbacks',
        'zero_unverified_live_effects', 'verified_doctor_strength_and_expiration'),
    'matched-client-server-lifecycle': ('apply_reject_noop', 'first_selection_revocation', 'combat_and_request_races',
        'queue_macro_slash_item_direct_service', 'doctor_inactive_and_remote_buff', 'ch_storage_and_failure',
        'shared_grants_and_certification_loss', 'unrestricted_starter_ranger_force_fixtures',
        'skills_browser_drag', 'toolbar_banks_empty_slots_bindings_defaults', 'relog_zone_restart'),
    'cross-version-and-rollback': ('older_and_mismatched_clients', 'compatible_disable', 'zero_cost_training_retained',
        'timers_epochs_journals_retained', 'ended_effects_not_resurrected', 'doctor_exception_preserved',
        'binary_downgrade_not_used_or_separately_qualified'),
    'release-freeze': ('reviewed_source_revision', 'exact_server_binary', 'exact_client_binary', 'exact_ui_asset',
        'build_dependency_receipts', 'consistent_backup_and_recovery_location'),
    'disabled-canary': ('isolated_instance_confirmed', 'correct_database_and_ports', 'disabled_wire_mode',
        'hello_query_and_disabled_apply', 'unchanged_player_benefits', 'monitor_coverage_reviewed'),
    'production-plan': ('whole_instance_scope_approved', 'maintenance_and_observation_window_selected',
        'operator_and_rollback_owner_assigned', 'matched_client_distribution_verified', 'stop_conditions_acknowledged')
}
EXTERNAL = tuple(list(REQUIREMENTS)[:7])
STAGES = ['local_preparation', 'isolated_disabled_canary', 'isolated_qualification',
          'production_disabled', 'production_enforcement_review']
STATE = struct.Struct('<HIHH32s32sQQQQIBHBBHHQQQII')


def sha(data):
    return hashlib.sha256(data).hexdigest()


def canonical(value):
    return json.dumps(value, sort_keys=True, separators=(',', ':'), ensure_ascii=True).encode('ascii')


def valid_sha(value):
    return isinstance(value, str) and re.fullmatch(r'[0-9a-f]{64}', value) is not None


def read_json(path):
    return json.loads(Path(path).read_text(encoding='utf-8'))


def validate_plan(plan):
    if not isinstance(plan, dict):
        raise ValueError('Invalid rollout plan')
    if (plan.get('schema_version') != 1 or plan.get('enforcement_mode') != 'disabled' or
            plan.get('automatic_enforcement') is not False or plan.get('enforcement_scope') != 'whole_instance' or
            plan.get('first_canary_scope') != 'isolated_test_instance' or plan.get('required_external_gates') != list(EXTERNAL) or
            plan.get('stages') != STAGES):
        raise ValueError('Rollout plan must retain the disabled latch, isolated first canary and every qualification gate')
    monitor = plan['monitor']
    for key, low, high in [('maximum_capture_records', 1, 1000000), ('maximum_sessions', 1, 4096),
                            ('maximum_requests_per_session', 1, 256), ('cleanup_stall_ms', 1, 3600000)]:
        if type(monitor.get(key)) is not int or not low <= monitor[key] <= high:
            raise ValueError('Invalid monitor bound: ' + key)
    if monitor.get('halt_reasons') != ['UnsupportedVersion', 'PolicyMismatch', 'CatalogMismatch', 'PetStorageFailed', 'InternalFailure']:
        raise ValueError('Critical rollout stop reasons changed')
    return plan


def candidate_id(candidate):
    body = dict(candidate)
    body.pop('candidate_id', None)
    return sha(canonical(body))


def validate_candidate(candidate):
    if not isinstance(candidate, dict):
        raise ValueError('Invalid release candidate')
    if (candidate.get('schema_version') != 1 or candidate.get('enforcement_enabled') is not False or
            candidate.get('local_checks_passed') is not True or candidate.get('policy_sha256') != POLICY_SHA or
            not valid_sha(candidate.get('skills_sha256')) or not valid_sha(candidate.get('candidate_id')) or
            candidate['candidate_id'] != candidate_id(candidate)):
        raise ValueError('Invalid or altered disabled release candidate')
    if set(candidate.get('source_pins', {})) != {'client', 'core3'}:
        raise ValueError('Missing client/Core3 source provenance')
    for repo in candidate['source_pins'].values():
        if (not isinstance(repo, dict) or not isinstance(repo.get('qualified_files'), dict) or not repo['qualified_files'] or
                any(not valid_sha(h) and h != 'deleted' for h in repo['qualified_files'].values())):
            raise ValueError('Invalid qualified source pins')
    for name in ('client_executable', 'renderer', 'offline_profile', 'skills_ui'):
        if not valid_sha(candidate.get('runtime_files', {}).get(name, {}).get('sha256')):
            raise ValueError('Missing qualified runtime artifact: ' + name)
    if (not valid_sha(candidate.get('staged_ui', {}).get('sha256')) or
            candidate['staged_ui']['sha256'] != candidate['runtime_files']['skills_ui']['sha256']):
        raise ValueError('Staged/runtime UI pins differ')
    for name in ('p6_delivery', 'p6_qualification', 'p7_tests', 'p6_source_fingerprint'):
        value = candidate.get(name)
        if not valid_sha(value if name == 'p6_source_fingerprint' else (value or {}).get('sha256')):
            raise ValueError('Missing P6 evidence pin')
    validate_plan(candidate['rollout_plan'])
    if set(candidate['pending_external_gates']) != set(EXTERNAL):
        raise ValueError('Candidate omitted a P6 external gate')
    return candidate


def evidence_template(candidate):
    validate_candidate(candidate)
    return dict(schema_version=1, candidate_id=candidate['candidate_id'], operator=None,
        gates={name: dict(status='blocked', summary='', checked_utc=None,
                         checks={key: False for key in checks}, artifacts=[])
               for name, checks in REQUIREMENTS.items()})


def evaluate(candidate, evidence=None, evidence_base=None):
    validate_candidate(candidate)
    if evidence is not None and not isinstance(evidence, dict):
        raise ValueError('Invalid qualification evidence')
    if evidence is not None and (evidence.get('schema_version') != 1 or
            evidence.get('candidate_id') != candidate['candidate_id'] or
            not isinstance(evidence.get('operator'), str) or not evidence['operator'].strip()):
        raise ValueError('Evidence must identify this exact candidate and its reviewing operator')
    supplied = evidence.get('gates', {}) if evidence else {}
    if not isinstance(supplied, dict):
        raise ValueError('Evidence gates must be named')
    if set(supplied) - REQUIREMENTS.keys():
        raise ValueError('Unknown evidence gate')
    results = []
    for name, checks in REQUIREMENTS.items():
        entry = supplied.get(name, {})
        if not isinstance(entry, dict):
            raise ValueError('Invalid evidence gate')
        status = entry.get('status', 'blocked')
        if status not in ('pass', 'fail', 'blocked'):
            raise ValueError('Invalid evidence status')
        issues = []
        if status == 'pass':
            if (not isinstance(entry.get('checks'), dict) or set(entry['checks']) != set(checks) or
                    any(entry['checks'][key] is not True for key in checks)):
                issues.append('Every named scenario must be checked explicitly')
            try:
                checked = datetime.fromisoformat(entry['checked_utc'].replace('Z', '+00:00'))
                created = datetime.fromisoformat(candidate['created_utc'])
                if checked.tzinfo is None or checked < created or checked > datetime.now(timezone.utc):
                    raise ValueError('Evidence predates candidate or is in the future')
            except (ValueError, TypeError, KeyError, AttributeError):
                issues.append('Use a valid assessment time after candidate preparation')
            if not isinstance(entry.get('summary'), str) or not entry['summary'].strip():
                issues.append('Missing operator assessment')
            if not isinstance(entry.get('artifacts'), list) or not entry['artifacts']:
                issues.append('Missing pinned artifacts')
            for artifact in entry.get('artifacts', []) if isinstance(entry.get('artifacts'), list) else []:
                try:
                    p = Path(artifact['path'])
                    if not p.is_absolute():
                        p = Path(evidence_base or '.') / p
                    if not valid_sha(artifact['sha256']) or sha(p.read_bytes()) != artifact['sha256']:
                        raise ValueError('Evidence hash differs')
                except (ValueError, KeyError, OSError, TypeError):
                    issues.append('Missing or changed evidence artifact')
            if issues:
                status = 'fail'
        results.append(dict(name=name, status=status, issues=issues))
    attested = all(g['status'] == 'pass' for g in results)
    return dict(schema_version=1, candidate_id=candidate['candidate_id'], gates=results,
                all_required_evidence_attested=attested, enforcement_enabled=False,
                rollout_executed=False, enablement_requires_separate_review=True,
                decision='awaiting_enablement_review' if attested else 'hold',
                evidence_scope='Operator attestations and file integrity, not independent execution of runtime tests')


def decode_state(packet):
    if len(packet) != STATE.size:
        raise ValueError('State must have the exact 151-byte v1 envelope')
    v = STATE.unpack(packet)
    keys = ('operands', 'crc', 'version', 'policy_version', 'policy', 'catalog', 'actor', 'nonce', 'session',
            'revision', 'request', 'outcome', 'reason', 'mode', 'initialized', 'gates', 'selected',
            'server_now', 'switch_at', 'combat_at', 'combat_ms', 'cooldown_ms')
    s = dict(zip(keys, v))
    if (s['operands'] != 20 or s['crc'] != 0x0642c4e6 or s['version'] != 1 or not s['policy_version'] or
            any(not s[k] for k in ('actor', 'nonce', 'session', 'revision', 'server_now')) or
            s['outcome'] > 4 or s['reason'] > 16 or s['mode'] > 2 or s['initialized'] > 1 or s['gates'] & ~63 or
            s['selected'] & ~0x3fff or s['selected'].bit_count() > 3 or (not s['initialized'] and s['selected']) or
            (s['mode'] == 2 and (not s['combat_ms'] or not s['cooldown_ms']))):
        raise ValueError('Invalid State envelope or fields')
    if s['outcome'] == 3:
        if not s['reason'] or (not s['request'] and s['reason'] not in (1, 2, 3, 16)):
            raise ValueError('Invalid rejection correlation')
    elif s['reason'] or ((s['outcome'] == 0) != (s['request'] == 0)):
        raise ValueError('Invalid result correlation')
    return s


def monitor_capture(lines, plan, skills_sha, expected_mode='disabled', horizon_ms=None):
    validate_plan(plan)
    if not valid_sha(skills_sha) or expected_mode not in MODES:
        raise ValueError('Invalid expected capture identity/mode')
    bounds = plan['monitor']
    counts, reasons, outcomes, issues = Counter(), Counter(), Counter(), Counter()
    sessions, actors, pending = {}, {}, {}
    first_at, last_at = None, 0
    for index, line in enumerate(lines):
        if index >= bounds['maximum_capture_records']:
            issues['capture_record_limit'] += 1
            break
        counts['records'] += 1
        try:
            if len(line) > 2048:
                raise ValueError('Oversized capture row')
            row = json.loads(line)
            at, connection = row['at_ms'], row['connection']
            if type(at) is not int or not 0 <= at <= (1 << 63) - 1 or at < last_at:
                raise ValueError('Capture times must be monotonic')
            if not isinstance(connection, str) or not re.fullmatch(r'[A-Za-z0-9_.-]{1,64}', connection):
                raise ValueError('Use an opaque connection label')
            text = row['packet_hex']
            if not isinstance(text, str) or not re.fullmatch(r'[0-9a-fA-F]{302}', text):
                raise ValueError('Invalid State hex')
            packet = bytes.fromhex(text)
            s = decode_state(packet)
        except (ValueError, KeyError, TypeError, struct.error):
            issues['invalid_capture_or_state'] += 1
            continue
        first_at = at if first_at is None else first_at
        last_at = at
        counts['valid_states'] += 1
        reasons[REASONS[s['reason']]] += 1
        outcomes[OUTCOMES[s['outcome']]] += 1
        if s['policy_version'] != 1 or s['policy'].hex() != POLICY_SHA or s['catalog'].hex() != skills_sha:
            issues['policy_or_catalog_mismatch'] += 1
        if MODES[s['mode']] != expected_mode:
            issues['unexpected_mode'] += 1
        if (s['combat_ms'], s['cooldown_ms']) != (60000, 900000):
            issues['unexpected_switching_timings'] += 1
        if REASONS[s['reason']] in bounds['halt_reasons']:
            issues['critical_' + REASONS[s['reason']]] += 1
        if s['gates'] & 32:
            issues['policy_gate_open'] += 1
        key = (connection, s['actor'], s['nonce'], s['session'])
        if key not in sessions:
            if len(sessions) >= bounds['maximum_sessions']:
                issues['session_limit'] += 1
                break
            sessions[key] = {}
        requests = sessions[key]
        if s['request']:
            if s['request'] in requests:
                if requests[s['request']] == packet:
                    counts['duplicate_results'] += 1
                    continue
                issues['conflicting_request_result'] += 1
                continue
            if len(requests) >= bounds['maximum_requests_per_session']:
                issues['session_request_limit'] += 1
                break
            requests[s['request']] = packet
        prior = actors.get(s['actor'])
        if prior:
            if s['revision'] < prior['revision'] or (s['revision'] == prior['revision'] and s['server_now'] < prior['server_now']):
                counts['stale_states'] += 1
                continue
            if s['revision'] == prior['revision'] and any(s[k] != prior[k] for k in ('selected', 'initialized', 'switch_at')):
                issues['authority_changed_without_revision'] += 1
                continue
        actors[s['actor']] = s
        if s['gates'] & 16:
            current = pending.get(s['actor'])
            if not current or current[0] != s['revision']:
                pending[s['actor']] = (s['revision'], at)
        else:
            pending.pop(s['actor'], None)
    horizon = last_at if horizon_ms is None else horizon_ms
    if type(horizon) is not int or horizon < last_at:
        raise ValueError('Capture horizon must be at or after its last valid row')
    for revision, since in pending.values():
        if horizon - since >= bounds['cleanup_stall_ms']:
            issues['cleanup_stall'] += 1
    if not counts['valid_states']:
        issues['no_valid_states'] += 1
    return dict(schema_version=1, enforcement_enabled=False, capture_only=True,
        expected_mode=expected_mode, counts=dict(counts), reasons=dict(reasons), outcomes=dict(outcomes),
        issues=dict(issues), halt_recommended=bool(issues), open_cleanup=len(pending),
        tracked_sessions=len(sessions), observation_span_ms=0 if first_at is None else horizon - first_at,
        coverage_limitations=['State messages do not prove buff strength/expiration, pet-world storage, projection correctness or ObjectDB durability',
            'No live telemetry hook is installed; operator-supplied application State captures are required',
            'No warning in a finite capture is not a promotion or qualification decision'])


def write_new_output(output, name, value):
    output = Path(output).resolve()
    if output.exists():
        raise ValueError('Use a new output directory')
    output.mkdir(parents=True)
    (output / name).write_text(json.dumps(value, indent=2) + '\n', encoding='utf-8')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    sub = parser.add_subparsers(dest='action', required=True)
    check = sub.add_parser('check', help='Validate operator evidence against a pinned release candidate')
    check.add_argument('--candidate', type=Path, required=True)
    check.add_argument('--evidence', type=Path)
    check.add_argument('--output', type=Path, required=True)
    monitor = sub.add_parser('monitor', help='Analyze existing JSONL State captures without connecting to anything')
    monitor.add_argument('--candidate', type=Path, required=True)
    monitor.add_argument('--capture', type=Path, required=True)
    monitor.add_argument('--expected-mode', choices=MODES, default='disabled')
    monitor.add_argument('--horizon-ms', type=int)
    monitor.add_argument('--output', type=Path, required=True)
    args = parser.parse_args()
    try:
        candidate = validate_candidate(read_json(args.candidate))
        if args.action == 'check':
            evidence = read_json(args.evidence) if args.evidence else None
            report = evaluate(candidate, evidence, args.evidence.parent if args.evidence else None)
            write_new_output(args.output, 'preflight.json', report)
            code = 1 if any(g['status'] == 'fail' for g in report['gates']) else 2
            # Even complete attestations leave the hard-disabled runtime and
            # separately reviewed enablement change untouched.
        else:
            with args.capture.open(encoding='utf-8') as stream:
                report = monitor_capture(iter(lambda: stream.readline(2049), ''), candidate['rollout_plan'], candidate['skills_sha256'], args.expected_mode, args.horizon_ms)
            write_new_output(args.output, 'monitor.json', report)
            code = 1 if report['halt_recommended'] else 0
    except (ValueError, OSError, KeyError, TypeError) as exc:
        parser.error(str(exc))
    print(json.dumps(dict(output=str(args.output), enforcement_enabled=False,
                         decision=report.get('decision', 'halt' if report.get('halt_recommended') else 'capture_review_only')), indent=2))
    return code


if __name__ == '__main__':
    raise SystemExit(main())
