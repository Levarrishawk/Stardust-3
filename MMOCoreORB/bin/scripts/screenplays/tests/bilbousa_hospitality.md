# Bilbousa hotel and palace

Vurgo has kept Sava's kitchen by winning the same blind tasting for twenty years. These three solo cases are available in any order with no profession gate.

| Case | Start | Investigate |
| --- | --- | --- |
| Room Service | Ossu in the hotel cafe, left off the lantern atrium | Collect an unsalted bowl, search the register, knock twice in the Garden Suite, speak to Sava and return her tray. |
| Do Not Disturb | Teni at hotel reception | Read the lease, request a pillow exchange in the suite gallery, open the linen chest, listen to the service channel and trace it at the lock. |
| A Hutt's Appetite | Chef Tesk in the palace steam kitchen | Gather purple bulbs, smoked eel and a curled mirecap. Cook the cap last and test two bowls at the stand. |

Hotel entrance (-865, 1682). Turn right at the atrium for the garden lounge. The Garden Suite is on the reception side of the lounge. The gallery and Crescent Suite are on the far side. The lock and tray are per-player quest interactions. Neither closes a public portal or adds an inventory item.

Palace entrance (-767, 1410). Go south and take the stairs on the east. Exit the petition office to the southeast. Head west from the visitors' gallery through the court approach and household junction into the steam kitchen. The route avoids the detention wing. Check the gathering sites west of town at (-1020, 1620), (-1092, 1650) and (-1122, 1752). The server samples terrain height at spawn.

Each case pays once and records one of three endings. After all three, talk to Teni again. Identify the double chime, then switch the bowls or sell your silence. Switching pays 1,400 credits plus 300 each for protecting Sava, preserving the recordings and inviting the kitchen hands. Silence pays 2,000. The deduction and outcome persist in `BilbousaDoNotDisturb` under `signal` and `tasting`. The epilogue uses the existing conversation and needs no fourth journal.

## Integration and checks

The existing city stories screenplay loads `quests/bilbousa_hospitality.lua`. Its mobile and Hutta conversation files supply four stationary contacts and dialogue. Eleven shared objects use the existing city stories menu. No new snapshot entries, login hooks or C++ changes are required.

Use the _07 list, task and ground text for `quest/bilbousa_room_service`, `quest/bilbousa_do_not_disturb` and `quest/bilbousa_a_hutts_appetite`. Each uses rows 0 through 5 for objectives and rows 6 through 8 for alternative endings under `@quest/ground/bilbousa_tin_finch:category`. Package the updated _05 client and _s server catalogs. Enable Hutta, keep the filtered server snapshot ahead of the full one and restart Core3 after deploying the scripts and resources.

Run `lua5.3 MMOCoreORB/bin/scripts/screenplays/tests/bilbousa_city_stories_test.lua` from the Stardust-3 root. For live acceptance, have two players accept both hotel jobs. With a tray in hand, check both actions at the register. Withdraw one job and verify the other remains. Check the private key, exterior waypoints, terrain, kitchen access, relog recovery, correct ending row and single payout after returning to Teni.
