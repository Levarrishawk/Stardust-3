# Easy credits in Bilbousa

These three independent jobs share counterfeit K-18 chips and a claim paid by the adjuster at Desk Six. Each can be played first, alone or alongside the others. A completed case can unlock extra ways to read another case's evidence. All credits on the player's character are rewards. The bills, tips, claims and stolen money exist only in the story.

| Title | Start | Route and outcomes |
| --- | --- | --- |
| A Hole in His Pocket | Drenn Pavo, west of the bank at (-819, 1552) | Follow the red thread from the bench to the fruit basket and repair box. Question the Bazaar Pickpocket, check the lost property chest, then clear Drenn, protect the thief or frame him. Rewards are 1,700 / 1,900 / 2,300 credits. |
| The Smell of Money | Mava Noll, bazaar at (-801, 1494) | Compare serials at the chip reader, talk to the Gran Lookout and trace the dry shipment to the press. Recall the chips, reimburse the little stalls or sell the stock. Rewards are 1,600 / 2,000 / 2,400 credits. |
| The Gunner's Tab | Skye, inside the cantina at (-695, 1575) | Ask about her own bill. Read the till, follow the bottle return rack to Bilo, count the blue caps and challenge the penalty back at the till. Have Skye pay, charge Taro or dock the tips. Rewards are 1,800 / 2,000 / 2,400 credits. |

After all three settlements, speak to Mava again. Comparing the 08:00 insurance payment with Drenn's 09:00 withdrawal proves foreknowledge. The public reward is 1,200 credits plus 300 for each of Drenn's testimony, a public chip recall and Skye's signed receipt. The adjuster offers 1,800 for silence. The proof and verdict are saved under `BilbousaSmell`. No additional journal slot is required.

## Integration

The city stories screenplay loads `quests/bilbousa_easy_credits.lua`. Street life still owns Skye, the pickpocket and the lookout. The city stories scripts add three contacts and nine evidence objects. The order till serves both Who's Buying? and The Gunner's Tab, with different actions and independent progress. No building or snapshot changes are needed.

Use the _07 list, task and ground strings for `quest/bilbousa_a_hole_in_his_pocket`, `quest/bilbousa_the_smell_of_money` and `quest/bilbousa_the_gunners_tab`. These have 9, 8 and 9 rows respectively, including three alternative endings each. All share `@quest/ground/bilbousa_tin_finch:category`. Load the matching _05 client and _s server CRC catalogs. Keep the filtered server snapshot ahead of the full city snapshot and enable Hutta. Restart Core3 after deploying the scripts and packed resources. No C++ rebuild is required.

## Test route

Run `lua5.3 MMOCoreORB/bin/scripts/screenplays/tests/bilbousa_city_stories_test.lua` from the Stardust-3 root, followed by the other Bilbousa tests. The simulation checks six quest orders, 27 sets of decisions and both final verdicts.

On a test server, verify actor prompts and ground clearance. Start both tab cases, keep the Tin Finch booth interview available, inspect both groups of till actions and abandon one case. Check that the other case and its marker survive. Verify two players can inspect the same prop. Relog after comparing the timestamps and after collecting the last reward. Verify only one payment and a single Bilbousa City journal category.
