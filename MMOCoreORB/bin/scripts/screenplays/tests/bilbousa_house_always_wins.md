# The House Always Wins

A solo investigation in Bilbousa. Start with Sskan by the food cart at **-802, 1560** on Hutta. No profession, prior case, wager or record time is required. Bring a vehicle you can drive. This is an independent side story. It leaves the five prerequisites for The Hutt Behind the Curtain intact.

## Route for a live check

| Chapter | What to check |
| --- | --- |
| Easy Money | Take Sskan's job. Get the two slips from the Track Shill and keep a rubbing or leave them sealed. Select the Sskan topic with the House Bookmaker inside the hotel. |
| The Red Skiff | Return to the shill. Find Niri Palk at -879, 1443. She heard a western split announced while her skiff was sinking at the first buoy. |
| A Mechanical Failure | Inspect the chest at -869, 1429 and ask the Bay Six Scrapper about the second wire. Check the original Tin Finch topic is still available. |
| The Western Turn | Dismount east of gate three at -538, 1012. Read the relay and use it again to copy the payee roll or tag the dealer key. An existing entry must be finished or withdrawn before sealing the recorder. |
| Long Odds | Start a fresh Bilbousa Circuit entry at 380, 627. Follow the four markers in order. Watch for the second ping at gate three. Finish on the same vehicle within the hour. Dismount at the timing printer at 354, 624. Your split should match Red Six. |
| The Silent Partner | Return to the bookmaker. Select the Sskan topic with Morru beside him, even if his other case is locked. His dialogue reflects the Tin Finch sale or any prior Curtain ending. |
| Double or Nothing | Sign the release with Niri to return the wreck and reveal her name, or leave it blank to protect her identity and forfeit the skiff. File it at -875, 1702. Review Sskan's prices. Reopen the terms or reconsider before confirming. |

## Settlement and persistence

| Ending | Credits | Result |
| --- | --- | --- |
| Open Book | 7,500 plus 1,000 for a rubbing and 1,500 for the roll | Return the stakes and publish the cutoff frequency. |
| Inside Money | 12,000 plus 1,000 for a sealed fold | Leave the second clock running for a share. |
| House Account | 9,500 plus 1,000 for a rubbing and 1,500 for the key | Take over the dealers and end the sabotage. |

Each result awards one named pair of racing goggles. Check Niri, the scrapper, the bookmaker and Morru after settlement. The bookmaker also recalls the result during the Curtain inquiry. Consequences belong to the individual character. Official results, record deeds, the champion badge and shared street behaviour remain independent.

The screenplay saves the slip, relay, claim, evidence split, finish, chosen terms and result in `BilbousaHouseAlwaysWins`. The recorder and betting slips are story flags. The journal mirrors 16 objectives. Reconnect after gate three and begin another lap. The incomplete lap is cancelled by the existing race login hook. Sskan can replace the investigation waypoint or abandon an investigation in progress. The client may retain a cleared journal row until relog. Full inventory or failed item creation leaves settlement pending.

After settlement ask Sskan to enter the optional after-hours series at any time. Use the same race droid for each fresh run. The first sets your pace. Match or beat the last two legs from the west turn in heat two, then match or beat the whole first lap in heat three. Retry a missed target at the droid or reset with Sskan. Check the one-time night goggles with a full bag and again with space. This challenge uses the completed case and has no additional journal rows.

## Source and verification

The quest, dialogue, pilot and Lua fixture use the `bilbousa_house_always_wins` and `bilbousa_racers` scripts. Registration touches the Hutta roster, resident conversations, screenplay list, login hook and street-life fixture. Tin Finch and Curtain forward the Sskan topic. The optional callback in `mounted_circuit.lua` sends validated times to the Bilbousa track, which forwards the northeast and south turns for ambushes and the western turn and finish for timing. The normal record checks run first at the finish.

From the Stardust-3 root with Lua 5.3 run

```sh
lua MMOCoreORB/bin/scripts/screenplays/tests/bilbousa_house_always_wins_test.lua
lua MMOCoreORB/bin/scripts/screenplays/tests/bilbousa_street_life_test.lua
lua MMOCoreORB/bin/scripts/screenplays/tests/bilbousa_hutt_behind_the_curtain_test.lua
cd MMOCoreORB
lua bin/scripts/screenplays/tests/coruscant_circuit_test.lua
```

Use the current Hutta-enabled server with the existing circuit and BDG_RACING_HUTTA (148). Restart Core3 for the Lua changes. No C++ rebuild or snapshot edits are required. The client needs the list, tasks and English strings in stardust_3_07. The journal key is `quest/bilbousa_house_always_wins` (0xD530635B). Use the updated stardust_3_05 client and stardust_3_s server CRC catalogs ahead of older copies. Preserve priority of the filtered server Hutta snapshot over the full client version.

In game verify the four radials, hotel approach, mounted start and finish, relog recovery, independent driver times, a non-record finish, both goggles and all 16 journal rows. Verify a character with both storylines and an active Aldera quest keeps each separate.

## Ambushes and Dirty Racing

The first run of heat two draws two hired gunners on the northeast turn, before the measured stretch. After that the southern turn has a one-in-three chance per eligible run in heat two or three. The first successful ambush is remembered across retries and series resets. A rider has at most one wave per lap and at least 90 seconds between waves. The warning depends on the outcome of the betting case.

Drive through the crossfire. Dismounting still cancels the lap. Each pair targets its own driver, has no ambient aggression, pack assistance, XP or loot, and withdraws once the vehicle gets away. The cleanup check runs every second and ends the encounter after at most 12 seconds, or sooner if the player leaves the race. The course remains a shared space. Pause with Sskan between entries to run public laps without advancing the series or triggering a wave. Resume with him to keep both targets.

Finishing the last heat awards **Dirty Racing** at the finish line. The badge is independent of a record, kills, random encounters and bag space. Sskan still holds the night goggles until collected. Login or a visit to Sskan checks previous finishers in both the prize and paid states. If the badge map is missing the key, their saved results allow a later award.

### Deployment and live checks

- Package the matching badge maps in `stardust_3_07` and `stardust_3_s` at `datatables/badge/badge_map.iff`. Check that Core3 loads all 157 rows, including exploration IDs 149 through 155 and `BDG_DIRTY_RACING` at 158. Historical Lothal slots 156 and 157 stay free. Either updated badge map can take priority. Keep the filtered server Hutta snapshot ahead of the full client snapshot.
- Include the updated `string/en/badge_n.stf` and `string/en/badge_d.stf` in their existing `stardust_3_05` location. Restart Core3 after updating the scripts and data. The existing journal and CRC are unchanged.
- Verify two drivers can share the course. Use a fresh heat two for the northeast encounter. Check that bystanders receive no initial hostility, that the attackers fire, and that they leave after escape, dismount, logout and withdrawal. Try one paused lap and resume.
- Complete the final heat without winning the daily record. Check the badge name and description, relog, and collect the goggles once. Try a previously paid character and confirm the award does not duplicate the goggles or change badge 148.
