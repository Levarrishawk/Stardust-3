# Stillwater profession quests

Run `lua5.3 MMOCoreORB/bin/scripts/screenplays/tests/bilbousa_stillwater_trades_test.lua` from the Stardust-3 root. The fixture loads the real resident definitions, conversation templates, player journal helper, Third Bell and Stillwater scripts. It simulates the world, movement and inventories. Also run the original Stillwater regression.

## Access and saved state

Complete The Third Bell, then take Tev Anlo's boat west of Bilbousa and finish Two More Bowls with Ola. Both neighbors and amends unlock the three contacts. All three are independent, solo, once per character. There is no requirement to finish the other camp quests or to master a profession. A missing skill pauses the job. Retrain and ask the contact to mark the next stop. Each field job can be withdrawn at its contact without dropping another job.

| Contact on Hutta | Profession, Novice or above | Journal | Reward |
| --- | --- | --- | --- |
| Tari at 5301, 5689 | Medic or Doctor | The Second Pulse | 4,800 credits and Tari's Quiet Pulse Reader |
| Sav at 5324, 5704 | Ranger | Tracks Against the Tide | 5,200 credits and Sav's Weathered Field Glasses |
| Olee at 5336, 5686 | Tailor | A Map in the Hem | 4,600 credits and Olee's Fourth Bell Tapestry |

The souvenirs use stock objects with custom names. The reader and field glasses are keepsakes. The quests do not use or consume player gear.

The screenplay saves the current step under medic, ranger or tailor and the chosen outcome under the corresponding field ending in `_result`. The only other persistent fields are sign and stitches. Object IDs, including Brindle's, are runtime data. The original Third Bell and refuge receipts are read-only. Each client list uses the Bilbousa City category from Tin Finch. Rows are zero based and each pair of final rows is mutually exclusive.

## Live walkthrough

1. Check that a character without a crossing cannot start a job. Compare a crossing with the original unmarked passenger line, Siv's testimony, and the cancelled lien. Confirm one copy of each resident and usable props in the open air. Check the three job hints at the end of Two More Bowls.
2. At Tari's clinic isolate the regular pulse. Ask Tari to remove the coat. Ride the south winch, check the cloner returns terminal and take Tev's boat back. Test the lining or use evidence from either of the other jobs. Cancel every third beat or use a master inversion. Ask permission to patch the coats. Speak to Tari again and report or erase. Confirm journal mask 255 or 383.
3. At the harness pick the dry burrs. Dismount at the marker and follow Brindle east, staying 5 to 55 m behind. Test stopping, overtaking, losing the dog, and two simultaneous players. On a fresh attempt track by hand instead. Inspect the high bank, then the deep breaks. Relog between signs. Find the deep ruts, cut the blue lead or use Tari's receipt, and radio the original signal or Ida's unlocked lift. Have Sav divert the catchers or clear the trail. Confirm mask 127 or 191.
4. Leave a shoulder fold at Olee's frame. Trace the braid at the bazaar. Use dull thread or Sav's material. The long stitch falls first for home, second for testify, third for sold. All others are short. Break the seam, retry, relog midway and check that only successful stitches persist. Fold inward or use Tari's reader. Give Olee the hidden directions or the decoy and confirm mask 127 or 191.
5. Fill the inventory before a final choice. Verify no payment or lost choice until an item fits. Reopen each completed conversation, reconnect and verify exactly one payment, one souvenir, the correct completed rows and no stale quest waypoint. Check that unrelated waypoints and the refuge story survive.

## Deployment checks

Use a Hutta-enabled server with the Stillwater terrain and working winches. The client requires the new lists, tasks and English strings from stardust_3_07 and the current quest catalog from stardust_3_05. The server requires the matching stardust_3_s catalog ahead of stale copies. Keep the filtered Hutta server snapshot ahead of the client version. All new placements are runtime spawns. Restart Core3 after installing the scripts and resources and relaunch the updated client before live checks.
