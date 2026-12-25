# The Black List

Start at Zirta Besadii in the rear of the Bounty Hunter's Guild, Bilbousa, Hutta. The entrance is near -925, 1571. The hunter must have active Master Bounty Hunter (`combat_bountyhunter_master`). The offer, conversations, field menus, encounter checks and handoff use `hasEffectiveSkill`. Mastery can be restored to resume a suspended case. The other Bilbousa investigations are optional and can be completed in any order.

## Playthrough

1. **A Seat at the Table**. Examine the three returned pucks with Zirta. Take Pel Norr's damaged puck to the Cloner Records Slicer at -674, 1430. Speak to Venn over the slicer's private channel.
2. **The Hunter Who Died Twice**. Compare the grip print with the disputed death record at -679, 1422. Bring the scar evidence to Iri Daal, the Guild medic in the side room. Her contact identifies three suspects.
3. **Loose Ends**. Use the Arakyd uplink at -713, 1597. Track Drekk Voss southwest of town (-1220, 1364), Syla Vennik on Lok (108, 4876) and Korr Malvek on Tatooine (3956, -4716). Muting the beacon avoids Drekk's tracker. Filtering the repeated pulse isolates Syla. Korr always has two guards.
4. **The Guild's Dirty Laundry**. Follow Korr's receipt to Vaak Tor and Skye at the booth in the Bilbousa cantina. Use the Black List topic with Skye and then Jora Tann outside the Guild. Skye remembers how you handled her name in Tin Finch. Speak to Kessk on Jora's channel. Warn him and Venn for a reversal code or keep them in the dark. Both patrols continue their normal routes.
5. **An Unlicensed Professional**. Use the dispatch relay at -921, 1576. The clerk issued a warrant in your name. A completed Nothing to Declare lets you cross-check Vessa's red orders.
6. **The Most Dangerous Game**. Trigger the interception at the listening post (-1252, 1860). Draw out Ona Vell and her tracker or reverse the trace to fight her alone. A friendly Third Bell outcome also permits a diversion. Recover your own execution order.
7. **No One Collects on Me**. Open the perimeter at -252, 2056 and defeat the patrol. At -258, 2069 free both captives and leave Sorn's sentry online, or disable it and lose the prisoners. Isolate the pulse missing every seventh beat at the trophy rack (-252, 2076). Defeat Sorn and any remaining sentry.
8. **Payment Declined**. Return to Zirta, read Sorn's master authorization, compare your other evidence and decide who receives the file. A kept blank assignment from A Matter of Interest changes the blackmail conversation. Leave one free inventory slot for a personalized Black List bounty puck using the existing data disk model.

| Ending | Bank credits | Consequence |
| --- | ---: | --- |
| guild | 12,000 | Zirta receives the full case and seals dispatch. |
| sealed | 10,000 | The financier's name stays in the player's copy. |
| blackmail | 15,000 | The conspirators pay for silence. |
| hunters | 9,000 | The survivors distribute the list and recall the two hunters. |

## The Hutt Behind the Curtain

`BilbousaBlackList:getCase(pPlayer)` returns no values before successful settlement. It then returns the ending, warning (`warn` or `quiet`), pursuit (`reverse` or `bait`), captive decision (`free` or `cut`) and master authorization (`Varrik Sorn / Seven Suns Trading Consortium / M-77`). Zirta retains a readable copy after loss of the souvenir or a profession change. All four endings retain the case. The dossier reads all four other completed cases when opened. The financier's personal identity remains reserved for the finale.

## Runtime and validation

The case uses ten shared field devices and eight scenery objects. Tracking and the captive dilemma run through the devices and personal screenplay data. The hunter uses quest equipment. The three Guild terminals, ordinary informants, inventory droids, mission slots and PvP bounty list are untouched. All six fights are opt-in field encounters. Defeat the whole assigned detail within 65 m on foot in ten minutes. Allies can help. Death, mounting, losing mastery, leaving the area or losing an encounter on restart returns the hunt to the same signal. Visit Zirta during the investigation for a replacement waypoint or to withdraw. Journal clears can take a relog to disappear on the client.

Load the Black List conversation before Tin Finch to attach both shared topics. Install the Lua registration, quest, dialogue, mobiles, player login and city changes together. No C++ build, database migration or snapshot edit is needed. Journal key `quest/bilbousa_black_list` uses CRC `0x3A6F7708`. The 16 zero-based task rows include Lok at 5 and Tatooine at 6. Package the list, tasks and English strings from `stardust_3_07` with the synchronized catalogs in `stardust_3_05` and `stardust_3_s`. Restart Core3 with Hutta, Lok and Tatooine enabled. Verify the current catalog wins and the filtered server snapshot loads ahead of full or stale copies.

Run `lua MMOCoreORB/bin/scripts/screenplays/tests/bilbousa_black_list_test.lua` from the Stardust-3 root with Lua 5.3. Run the earlier city fixtures alongside it. On the live host check room access, the field devices, terrain and pathing, concurrent fights, solo difficulty, master skill changes, rewards, respec readback and journal isolation with Aldera and all four earlier Bilbousa stories.
