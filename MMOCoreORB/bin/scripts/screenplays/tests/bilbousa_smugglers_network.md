# The Smuggler's Network

Tessik Ro stands by the seal press south of Bilbousa starport on Nal Hutta at **-754, 1623**. Vessa Renn points players there when they finish Nothing to Declare and when they return. Tessik accepts all three deals and greets each differently. He checks the saved ending and current Master Smuggler skill at every visit. The same restrictions apply to field actions and payment. Changing professions preserves the player's work. If Lio is on foot, loss of mastery returns the clerk to the call box.

## Buyer's books

Players carry one Network contract at a time. Other Bilbousa quests can stay active. Paid jobs reopen independently after 30 real minutes. The tally lists paid runs and time left. Contracts use staged cargo and tools in the world. They never remove items or credits from the player's inventory.

| Book | Contract | Inspection | Full pay | Reduced pay |
| --- | --- | ---: | ---: | ---: |
| Cargo | A Song for Lok | 45% | 5,600 | 4,200 |
| Cargo | Dozen to a Pair | 15% | 2,200 | 1,650 |
| Cargo | The Blue Plate Special | 35% | 3,400 | 2,550 |
| Cargo | Property of the Empire | 60% | 5,200 | 3,900 |
| Field | Lost and Found | 30% | 3,100 | 2,325 |
| Field | A Safe Bet | 40% | 3,900 | 2,925 |
| Field | One More Mouth | 50% | 4,700 | 3,525 |

Use the marked objects' radial menus. A customs hail replaces the final handoff with a cover question. Read the papers again at the drop if necessary. A matching answer delivers the order at full price. A bad answer or a request for Tessik to pay customs delivers it for three quarters. Only Tessik pays. Leaving before handoff forfeits progress, retains the inspection draw, and restores any previous paid receipt. Core3 can keep a cleared row visible until relog. The next paid run replaces its receipt.

## Verification

From the Stardust-3 root, run `lua5.3 MMOCoreORB/bin/scripts/screenplays/tests/bilbousa_smugglers_network_test.lua`. This uses the real conversation, screenplay, Nothing to Declare case lookup and journal helper in a simulated world. Run the existing Bilbousa regressions alongside it.

For a live smoke test, load the updated scripts and staged journal data. Check Hutta and Lok availability and confirm Core3 reads the filtered Hutta snapshot and matching quest catalog first. All new spawns are dynamic.

1. Check Tessik as a novice, a Master still working for Vessa, and a Master with each completed deal. Only the last group should see the books. Verify Vessa still retrieves evidence for The Hutt Behind the Curtain.
2. Take the cutters' order. Try the wrong packing choice, then complete it. Reopen the journal and confirm the correct yellow waypoint and exactly one active task. Lose mastery before collection, regain it and collect once. Check the tally and take another job immediately.
3. Try the Lok job with the zone disabled. Six local runs remain. With Lok enabled, fly to the road case at 378, 4780. Check the Lok waypoint and return to Tessik on Hutta. For a customs hold, read the papers at the case before answering.
4. Signal Lio on foot at -1071, 1810. Stay within 36 meters for the walk west. Use the beacon at -1190, 1810 with Lio within 12 meters of you. Repeat with two players and test disconnect, separation, timeout and mounting. Each player's clerk should be independent. Retry from the call box after a failed crossing.
5. After 30 minutes repeat a paid contract, cancel it, then retake it. Check the previous journal receipt returns on cancellation and the new run begins at row zero. Verify independent waypoints and receipts across other quests.

The seven journal keys begin with `quest/bilbousa_network_`. Each list uses `@quest/ground/bilbousa_tin_finch:category` and `ALLOW_REPEATS=1`. Rows are zero-based in step order, followed by mutually exclusive `done_clear`, `done_bluff`, and `done_cut` receipts. Keep all rows stable across content updates.
