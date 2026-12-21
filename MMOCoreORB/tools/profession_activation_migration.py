"""Offline PA1 migration rehearsal. Reads db_dump bytevalue exports, never a database.

Outputs are private: IDs and ability names can identify characters. No account data
is copied into the report. Prepared dumps belong only in a disposable database copy.
This tool never enables enforcement, chooses professions, or edits effects/pets.
"""
import argparse
from collections import Counter
import hashlib
import json
from pathlib import Path
import re
import struct
import zlib

MAX_OBJECT = 32 * 1024 * 1024
MAX64 = (1 << 64) - 1
MIGRATION_POLICY = dict(schema_version=1,
    equipment_lost_certification='keep_equipped_existing_uncertified_rules',
    legacy_effects='wait_for_expiration_or_verified_provenance',
    unverified_doctor_exception=False, automatic_initial_selection=False)


def sha(data):
    return hashlib.sha256(data).hexdigest()


def member(name):
    value = 0xffffffff
    for byte in name.encode('ascii'):
        value ^= byte << 24
        for _ in range(8):
            value = ((value << 1) ^ (0x04c11db7 if value & 0x80000000 else 0)) & 0xffffffff
    return value ^ 0xffffffff


PA = member('PlayerObject.professionActivationState')
INDEPENDENT = member('PlayerObject.professionIndependentAbilities')
ABILITIES = member('PlayerObject.abilityList')
SKILLS = member('CreatureObject.skillList')
PARENT = member('TreeEntry.parent')
BUFF = member('Buff.buffCRC')
PROVENANCE = member('Buff.professionEffectProvenance')


class Reader:
    def __init__(self, data):
        self.data, self.at = data, 0

    def take(self, size):
        if size < 0 or size > len(self.data) - self.at:
            raise ValueError('Truncated record')
        result = self.data[self.at:self.at + size]
        self.at += size
        return result

    def number(self, kind):
        return struct.unpack('<' + kind, self.take(struct.calcsize('<' + kind)))[0]

    def string(self):
        return self.take(self.number('H')).decode('ascii')

    def end(self):
        if self.at != len(self.data):
            raise ValueError('Trailing record data')


def string(value):
    data = value.encode('ascii')
    return struct.pack('<H', len(data)) + data


def read_string(data):
    r = Reader(data)
    result = r.string()
    r.end()
    return result


def names(data, delta=False, normalize=True):
    r = Reader(data)
    if delta:
        r.number('I')  # Preserve the existing update counter; never rewrite this list.
    count = r.number('i')
    if count < 0 or count > 65536:
        raise ValueError('Invalid name count')
    result = [r.string() for _ in range(count)]
    r.end()
    # Core3 ability IDs include parameterized names such as language+bothese and
    # startMusic+ballad. Preserve printable legacy/independent IDs as well.
    if any(not re.fullmatch(r'[\x20-\x7e]+', n) for n in result):
        raise ValueError('Unsupported skill/ability name')
    if len(set(n.lower() for n in result)) != count:
        raise ValueError('Duplicate skill/ability')
    return {n.lower() if normalize else n for n in result}


def name_vector(values):
    return struct.pack('<i', len(values)) + b''.join(string(n) for n in sorted(values))


def fields(data):
    r = Reader(data)
    result = []
    for _ in range(r.number('H')):
        key, size = r.number('I'), r.number('I')
        result.append((key, r.take(size)))
    r.end()
    if len(dict(result)) != len(result):
        raise ValueError('Duplicate ObjectDB member')
    return result


def replace(data, updates):
    original = fields(data)
    result = [(key, updates.get(key, value)) for key, value in original]
    result.extend((key, value) for key, value in updates.items() if key not in dict(original))
    return struct.pack('<H', len(result)) + b''.join(struct.pack('<II', key, len(value)) + value for key, value in result)


def decode_pa(text):
    if not re.fullmatch(r'PA1:[0-9a-f]{288}', text):
        raise ValueError('Malformed PA1')
    values = list(struct.unpack('<4H17Q', bytes.fromhex(text[4:])))
    version, policy, flags, mask, revision = values[:5]
    if (version != 1 or policy != 1 or flags & ~3 or mask & ~0x3fff or
            mask.bit_count() > 3 or (not flags & 1 and mask) or not revision or not all(values[7:])):
        raise ValueError('Invalid PA1')
    return values


def encode_pa(values):
    text = 'PA1:' + struct.pack('<4H17Q', *values).hex()
    decode_pa(text)
    return text


def initial_pa(review):
    return [1, 1, 2 if review else 0, 0, 1, 0, 0] + [1] * 14


def unpack_value(data, compression):
    if compression == 'raw':
        if len(data) > MAX_OBJECT:
            raise ValueError('Oversized object')
        return data
    if compression != 'zlib':
        raise ValueError('Explicit raw/zlib storage required')
    inflater = zlib.decompressobj()
    result = inflater.decompress(data, MAX_OBJECT + 1)
    if len(result) > MAX_OBJECT or not inflater.eof or inflater.unused_data or inflater.unconsumed_tail:
        raise ValueError('Invalid/oversized compressed object')
    return result


def dump_read(data):
    lines = data.splitlines(keepends=True)
    try:
        end = next(i for i, line in enumerate(lines) if line.rstrip(b'\r\n') == b'HEADER=END')
    except StopIteration:
        raise ValueError('Missing db_dump header')
    header = b''.join(lines[:end + 1])
    metadata = dict(line.rstrip(b'\r\n').split(b'=', 1) for line in lines[:end])
    if metadata.get(b'VERSION') != b'3' or metadata.get(b'format') != b'bytevalue' or metadata.get(b'type') not in (b'hash', b'btree'):
        raise ValueError('Use a single VERSION=3 hash/btree bytevalue db_dump (without -p)')
    body = lines[end + 1:]
    if not body or body[-1].rstrip(b'\r\n') != b'DATA=END' or (len(body) - 1) % 2:
        raise ValueError('Truncated/concatenated dump')
    records, keys = [], set()
    for i in range(0, len(body) - 1, 2):
        pair = []
        for line in body[i:i + 2]:
            raw = line.rstrip(b'\r\n')
            if not re.fullmatch(rb' (?:[0-9a-fA-F]{2})*', raw):
                raise ValueError('Invalid bytevalue line')
            pair.append(bytes.fromhex(raw[1:].decode('ascii')))
        key, value = pair
        if len(key) != 8 or not any(key) or key in keys:
            raise ValueError('Invalid/duplicate 64-bit object key')
        keys.add(key)
        records.append((key, value, b''.join(body[i:i + 2])))
    return header, records, body[-1]


def read_pinned(base, spec):
    path = Path(spec['path'])
    if not path.is_absolute():
        path = base / path
    data = path.read_bytes()
    if sha(data) != spec['sha256']:
        raise ValueError('Pinned input hash differs: ' + path.name)
    return path.resolve(), data


def journal_ids(data):
    # Audit identity only. Full PJ1 recovery/semantic validation belongs to native
    # production-model tests and actual ObjectDB qualification, not this converter.
    r = Reader(data)
    text = r.take(r.number('I')).decode('ascii')
    r.end()
    if not re.fullmatch(r'PJ1:[0-9a-f]+', text) or len(text) < 1282 or len(text) > 240000:
        raise ValueError('Malformed journal')
    phase, actor, ghost = struct.unpack('<BQQ', bytes.fromhex(text[4:38]))
    if phase not in (1, 2) or not actor or not ghost:
        raise ValueError('Invalid journal identity')
    return phase, actor, ghost


def rehearse(manifest_path, output, prepare=False, reviews_path=None):
    manifest_path, output = Path(manifest_path).resolve(), Path(output).resolve()
    manifest = json.loads(manifest_path.read_text(encoding='utf-8'))
    if (manifest.get('schema_version') != 1 or manifest.get('byte_order') != 'little' or
            manifest.get('snapshot_kind') not in ('copied_database', 'synthetic_fixture')):
        raise ValueError('Unsupported snapshot manifest')
    if output.exists():
        raise ValueError('Output must be a new directory')
    specs = manifest['object_dumps']
    if not specs or len({s['name'] for s in specs}) != len(specs):
        raise ValueError('Missing/duplicate dump names')
    if prepare and (manifest.get('inventory_complete') is not True or not manifest.get('journal_dump')):
        raise ValueError('Preparation requires an attested copied inventory and explicit journal export')
    if any(not re.fullmatch(r'[a-zA-Z0-9_]+', s['name']) for s in specs):
        raise ValueError('Invalid dump name')
    catalog_path, catalog_bytes = read_pinned(manifest_path.parent, manifest['catalog'])
    catalog = json.loads(catalog_bytes)
    if catalog.get('schema_version') != 1 or not re.fullmatch(r'[0-9a-f]{64}', catalog['skills_sha256']):
        raise ValueError('Invalid catalog export')
    policy = catalog['policy']
    canonical = json.dumps(policy, ensure_ascii=True, sort_keys=True, separators=(',', ':')).encode('ascii')
    if sha(canonical) != '44b276e1a8ef7f60a8d7f989a78b2b000201f5b4622f44a2131125f440102c60':
        raise ValueError('Policy is not the frozen v1 policy')
    skill_rows = {s['name']: s for s in catalog['skills']}
    if len(skill_rows) != len(catalog['skills']):
        raise ValueError('Duplicate catalog skill')
    reviews = json.loads(Path(reviews_path).read_text()) if reviews_path else {}
    if reviews and (reviews.get('schema_version') != 1 or reviews.get('catalog_sha256') != sha(catalog_bytes)):
        raise ValueError('Review catalog pin differs')
    decisions = reviews.get('characters', {})
    inputs, tables, objects, journals = [manifest_path, catalog_path], [], {}, {}
    for spec in specs:
        path, data = read_pinned(manifest_path.parent, spec)
        inputs.append(path)
        header, rows, footer = dump_read(data)
        records = []
        for key, value, original in rows:
            oid = int.from_bytes(key, 'little')
            if oid in objects:
                raise ValueError('Object ID occurs in multiple tables')
            raw = unpack_value(value, spec['compression'])
            obj = dict(fields(raw))
            objects[oid] = obj
            records.append((oid, key, value, original, raw))
        tables.append((spec, header, records, footer))
    if manifest.get('journal_dump'):
        path, data = read_pinned(manifest_path.parent, manifest['journal_dump'])
        inputs.append(path)
        for key, value, _ in dump_read(data)[1]:
            phase, actor, ghost = journal_ids(unpack_value(value, manifest['journal_dump']['compression']))
            if int.from_bytes(key, 'little') != actor or actor in journals:
                raise ValueError('Journal key/identity differs')
            journals[actor] = (phase, ghost)
    if reviews_path:
        inputs.append(Path(reviews_path).resolve())
    if any(p == output or output in p.parents for p in inputs):
        raise ValueError('Output contains an input')
    counts, characters, changes = Counter(), [], {}
    owners = Counter(int.from_bytes(obj[PARENT], 'little') for obj in objects.values()
                     if ABILITIES in obj and PARENT in obj and len(obj[PARENT]) == 8)
    blockers = []
    if manifest.get('inventory_complete') is not True:
        blockers.append('snapshot_inventory_not_attested')
    if not manifest.get('journal_dump'):
        blockers.append('journal_inventory_missing')
    used_reviews = set()
    for spec, header, records, footer in tables:
        for oid, key, value, original, raw in records:
            counts['objects'] += 1
            obj = objects[oid]
            if BUFF in obj:
                token = read_string(obj[PROVENANCE]) if PROVENANCE in obj else ''
                counts['buffs_with_token' if token else 'legacy_buffs_without_token'] += 1
            if ABILITIES not in obj:
                continue
            counts['characters'] += 1
            entry = {'ghost_id': str(oid), 'record_sha256': sha(raw), 'issues': []}
            characters.append(entry)
            try:
                r = Reader(obj[PARENT]); actor = r.number('Q'); r.end()
                if not actor or actor not in objects or SKILLS not in objects[actor]:
                    raise ValueError('Missing owning creature')
                if owners[actor] != 1:
                    raise ValueError('Multiple PlayerObjects claim the same owning creature')
                owned_blob = objects[actor][SKILLS]
                owned = names(owned_blob, True, False)
                if owned - skill_rows.keys():
                    raise ValueError('Unknown learned skills')
                learned = {c.lower() for s in owned for c in skill_rows[s]['commands']}
                known = names(obj[ABILITIES], True)
                independent = names(obj[INDEPENDENT]) if INDEPENDENT in obj else set()
                text = read_string(obj[PA]) if PA in obj else ''
                ambiguous = (known & learned) - independent
                state = decode_pa(text) if text else initial_pa(bool(ambiguous))
                if not text:
                    independent |= known - learned
                novice_mask = sum(1 << (p['id'] - 1) for p in policy['restricted'] if p['novice'] in owned)
                if state[3] & ~novice_mask:
                    raise ValueError('Selection lacks a learned Novice')
                entry.update(actor_id=str(actor), learned_restricted_count=novice_mask.bit_count(),
                             needs_initial_selection=not bool(state[2] & 1),
                             ambiguous_abilities=sorted(ambiguous) if state[2] & 2 else [],
                             skill_list_sha256=sha(owned_blob), selection=state[3], revision=state[4])
                counts['needs_initial_selection'] += not bool(state[2] & 1)
                counts['learned_restricted_' + ('over_three' if novice_mask.bit_count() > 3 else str(novice_mask.bit_count()))] += 1
                decision = decisions.get(str(oid))
                if actor in journals:
                    if journals[actor][1] != oid:
                        raise ValueError('Journal ghost identity differs')
                    entry['issues'].append('journal_authority_requires_native_reconciliation')
                    if decision or not text:
                        raise ValueError('Cannot migrate a journal-owned record offline')
                if decision:
                    used_reviews.add(str(oid))
                    if (decision['record_sha256'] != sha(raw) or decision['skill_list_sha256'] != sha(owned_blob)):
                        raise ValueError('Stale grant review')
                    if not state[2] & 2:
                        raise ValueError('Record does not need grant review')
                    grants, skill_only = set(decision['independent']), set(decision['skill_only'])
                    if (grants & skill_only or grants | skill_only != ambiguous or
                            len(grants) != len(decision['independent']) or len(skill_only) != len(decision['skill_only'])):
                        raise ValueError('Grant review must classify every ambiguous ability exactly once')
                    independent |= grants
                    state[2] &= ~2
                    if text:
                        if state[4] == MAX64:
                            raise ValueError('Revision exhausted')
                        state[4] += 1
                if state[2] & 2:
                    counts['grant_review_required'] += 1
                    entry['issues'].append('legacy_grant_review')
                if not text or decision:
                    updates = {PA: string(encode_pa(state)), INDEPENDENT: name_vector(independent)}
                    changed = replace(raw, updates)
                    # Recheck preservation independently of serialized output order.
                    after = dict(fields(changed))
                    if any(after[k] != v for k, v in obj.items() if k not in updates):
                        raise ValueError('Unrelated field changed')
                    if changed != raw:
                        changes[oid] = changed
                        counts['proposed_records'] += 1
                entry['proposed_state'] = encode_pa(state)
            except (ValueError, KeyError, UnicodeError, struct.error) as exc:
                if str(oid) in decisions:
                    raise ValueError('Grant review rejected for ghost ' + str(oid) + ': ' + str(exc)) from exc
                entry['issues'].append(str(exc))
                counts['invalid_characters'] += 1
                changes.pop(oid, None)
    if set(decisions) != used_reviews:
        raise ValueError('Unused grant review identity')
    for name in ('invalid_characters', 'grant_review_required', 'legacy_buffs_without_token'):
        counts.setdefault(name, 0)
        if counts[name]:
            blockers.append(name)
    if journals:
        blockers.append('native_journal_reconciliation_required')
    # Raw state/DoT/slicing provenance and cross-record references need a real
    # server lifecycle inventory. Absence of a Buff token is never Doctor proof.
    blockers.append('runtime_effect_inventory_and_expiration_rehearsal_pending')
    report = dict(schema_version=1, snapshot_kind=manifest['snapshot_kind'],
                  manifest_sha256=sha(manifest_path.read_bytes()), catalog_sha256=sha(catalog_bytes),
                  skills_sha256=catalog['skills_sha256'], prepared=prepare,
                  enforcement_enabled=False, qualified_for_enforcement=False,
                  migration_policy=MIGRATION_POLICY,
                  blockers=blockers, counts=dict(counts), characters=characters,
                  pending_journals=sum(p == 1 for p, _ in journals.values()))
    output.mkdir(parents=True)
    if prepare:
        next_manifest = dict(manifest)
        next_manifest['catalog'] = dict(manifest['catalog'], path=str(catalog_path))
        next_manifest['object_dumps'] = []
        for spec, header, records, footer in tables:
            data = bytearray(header)
            for oid, key, value, original, raw in records:
                if oid not in changes:
                    data.extend(original)
                    continue
                changed = changes[oid]
                packed = zlib.compress(changed) if spec['compression'] == 'zlib' else changed
                data.extend(b' ' + key.hex().encode('ascii') + b'\n ' + packed.hex().encode('ascii') + b'\n')
            data.extend(footer)
            target = output / (spec['name'] + '.dump')
            target.write_bytes(data)
            next_manifest['object_dumps'].append(dict(spec, path=target.name, sha256=sha(data)))
        if manifest.get('journal_dump'):
            path, _ = read_pinned(manifest_path.parent, manifest['journal_dump'])
            next_manifest['journal_dump'] = dict(manifest['journal_dump'], path=str(path))
        (output / 'prepared-manifest.json').write_text(json.dumps(next_manifest, indent=2) + '\n')
    (output / 'report.json').write_text(json.dumps(report, indent=2) + '\n')
    return report


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--manifest', type=Path, required=True)
    parser.add_argument('--output', type=Path, required=True)
    parser.add_argument('--prepare', action='store_true', help='Write separate migration candidate dumps; never import them')
    parser.add_argument('--grant-reviews', type=Path)
    args = parser.parse_args()
    try:
        result = rehearse(args.manifest, args.output, args.prepare, args.grant_reviews)
    except (ValueError, KeyError, OSError, UnicodeError, struct.error, zlib.error) as exc:
        parser.error(str(exc))
    print(json.dumps({'counts': result['counts'], 'blockers': result['blockers'], 'report': str(args.output / 'report.json')}, indent=2))
    # Blocking population findings are a non-success gate even when safe candidate
    # dumps were produced. This is never a command to turn enforcement on.
    return 2 if result['blockers'] else 0


if __name__ == '__main__':
    raise SystemExit(main())
