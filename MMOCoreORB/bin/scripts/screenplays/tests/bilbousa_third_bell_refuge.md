# Stillwater, the Third Bell refuge

After finishing The Third Bell, talk to **Tev Anlo** beside Marda at **-1155, 1714** west of Bilbousa. No profession requirement. This one-time sequence can be played before or after The Hutt Behind the Curtain. Each player keeps their original two story decisions and earns up to 21,000 credits.

## Route

| Quest | Start | What to check | Credits |
| --- | --- | --- | ---: |
| Two More Bowls | Tev at the landing | Duplicate ledger, paired escort, skiff, Ola at the fire | 3,500 |
| What the Water Carries | Vori at the west clinic | Cloner relief shipment, flush the still, choose where to stock supplies | 2,500 |
| The Night Roster | Ola by the fire | Recruit Dr. Neral and Mek Lann, pick the shift lead | 2,800 |
| The Chain Has Ears | Renno at the north watch | Listen to the collar and sabotage the relay west of camp | 3,200 |
| Freight Without a Fare | Ida at the south winch | Copy the code and open a second passage at the salvage yard | 3,000 |
| Until the Fourth Bell | Renno at the north watch | Call for help, defend the bank or send a decoy, close the sluice and choose who learns the signal | 6,000 |

The home and testimony routes rescue Teya and Kas using different papers. A player who sold the two names must void the lien and bring Siv and Bran out personally. The old sale stays in the conspiracy record. Keep both passengers within 40 meters on foot and board together within 12 meters of the player in five minutes. If the attempt fails, signal again at the lamp. The skiff ride is a same-zone transfer and moves only the character using the winch.

Marda's boatmen answer before the finale. Once the player has a charter, Seli, Rissa, Zirta, Morru or M-77 answers the radio and deprives Vorn of a second crewman. Changes after the call affect news at the settlement. Cutting the collar signal or assigning Mek to the lift removes a first-wave scout. The earlier relay decision determines which sluice action works. Both defense routes support both final choices. Each combat wave has a five-minute limit and 55-meter radius. Helpers in the player's group may finish a kill. The initiating player receives progress.

## Layout and operations

Stillwater is an unmarked shared overworld camp centered at 5318, 5680 in Hutta's northeast. A 145-meter no-build, no-world-spawn region protects the camp and the north bank. Check for existing player structures before rolling out on a populated shard. The region adds no city, travel terminal or public map pin. Anyone can physically find it. Only players with the right story progress get the routes and work. Recruits remain in town for other players and agree to rotating duty. The skiffs, lift and supplies use existing stock models. All new objects spawn in Lua, without snapshot changes.

- Regular winch at -1157, 1725. Stillwater winch at 5317, 5658. Covered hoist at -805, 1661 after Ida's run.
- Get directions from a contact. Use the current giver to refresh the waypoint or abandon the current job. Earlier receipts and unlocked travel persist. A cleared journal entry may remain visible until relog.
- Each list uses the shared Bilbousa City category, one-time flags and zero-based rows. Preserve the six `quest/bilbousa_refuge_` registrations and the existing Third Bell and Curtain rows.
- Restart Core3 with Hutta enabled, the updated scripts and correct TRE order. Use the filtered server Hutta snapshot ahead of the full one. The client needs the matching catalog and journal files.

## Test checklist

Run `lua5.3 MMOCoreORB/bin/scripts/screenplays/tests/bilbousa_third_bell_refuge_test.lua` from Stardust-3 and run the other Bilbousa regressions. The fixture exercises 576 simulated paths and checks isolation, transitions, attempts, receipts, payouts and login recovery.

For a live smoke test, check the winches from both sides, the two boarding distances, terrain and vegetation at the landing, passage through the camp, NPC pathing, loading at the far destination, normal and interrupted crossings, combat balance, and both final choices. Try two simultaneous crews, a logout during each timed event, a server restart and entry by a character who hasn't met Tev. Verify old Marda dialogue, conspiracy evidence, all six new journal titles and the rest of the player's waypoints.
