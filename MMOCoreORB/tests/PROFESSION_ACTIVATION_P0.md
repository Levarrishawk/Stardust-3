# Profession activation P0 local preparation

December 18, 2026. P0 only: no message registration, character migration, active skill projection, or runtime enforcement is implemented here.

December 21 update: see [P1 local source and fixture preparation](PROFESSION_ACTIVATION_P1.md). This P0 receipt records the earlier contract-only stage.

Approved policy: three restricted elite professions; 60 continuous seconds clear of combat; a shared 15-minute switching cooldown; explicit initial selection for every existing character; new restricted Novice professions stay inactive until Apply. Jedi/Force-sensitive skills, Ranger, the two dedicated defense professions, starters, production/social/pilot professions remain unrestricted. Jedi retain the Stardust permadeath rule.

The authored policy and disabled settings live in `bin/conf/profession_activation_policy.json` and `bin/conf/profession_activation_settings.json`. They are exact P0 mirrors of the client repository inputs; neither file is loaded by P0. Exact ignore exceptions make these authored files available for later Git publication without exposing other local runtime configuration.

`src/server/zone/packets/player/ProfessionActivationProtocol.h` is an engine-independent C++ codec shared byte for byte with the client contract. It has no Engine3 dependencies. It defines fixed-size Hello (90 bytes), Query (36), Apply (40), and State (151) messages, including the six-byte SWG operand-count/name-CRC envelope. Protocol version is 1. Selection IDs 1..14 occupy mask bits 0..13; at most three bits may be set. Policy/catalog/session/ownership checks still belong to future authoritative handlers.

The policy canonical SHA-256 is `44b276e1a8ef7f60a8d7f989a78b2b000201f5b4622f44a2131125f440102c60`. Canonicalization uses ASCII JSON, sorted object keys, original array order, separators comma/colon, and no trailing newline. Message CRCs are Hello `89fba65b`, Query `d39cdce5`, Apply `9429b557`, and State `0642c4e6`.

The exact field layouts, static inventory and P0 receipt are documented in the SD-Src-Client repository under `docs/design/PROFESSION_ACTIVATION_PROTOCOL_V1.md` and `docs/design/PROFESSION_ACTIVATION_P0.md`.

## Standalone fixture

`tests/ProfessionActivationProtocolTest.cpp` is deliberately outside the running server. Its frozen synthetic inputs are `tests/profession_activation_v1.json`. The same source and header were compiled as native Windows x64 fixtures with 67,671 checks and 619 truncated-prefix rejections per copy, zero failures. This is not a Debian/GCC build of Core3.

For a later Debian check, use the existing development/build output directory, not the running server's files. From `MMOCoreORB`, after setting `task_dev_dir` to that directory:

```bash
python3 - "$task_dev_dir/profession-activation-vectors.txt" <<'PY'
import json, pathlib, sys
vectors = json.loads(pathlib.Path('tests/profession_activation_v1.json').read_text())['messages']
pathlib.Path(sys.argv[1]).write_text(''.join(name + ' ' + value['hex'] + '\n' for name, value in vectors.items()))
PY
g++ -std=c++11 -Wall -Wextra -Werror \
  '-DSTARDUST_ACTIVATION_PROTOCOL_HEADER="../src/server/zone/packets/player/ProfessionActivationProtocol.h"' \
  tests/ProfessionActivationProtocolTest.cpp \
  -o "$task_dev_dir/profession-activation-contract"
"$task_dev_dir/profession-activation-contract" "$task_dev_dir/profession-activation-vectors.txt"
```

The current default `conf/config.lua` lists older archives than the inspected client's effective `_05` skill catalog. Reconcile the local delivery TRE list before enabling the future negotiated feature. This is a local packaging observation; no live-server inspection or deployment is required for P0.

Next phase: P1 persistent state and effective contribution projections. Preserve learned ownership, all independent ability/modifier sources, and zero-cost training. Keep enforcement disabled until the later authorization, cleanup, protocol, interface and migration gates pass.
