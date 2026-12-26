# Aldera City civilian quests

All ten stories are faction-neutral, independent and available once per character. Speak directly to a resident to begin. No ambient line or faction quest is a prerequisite.

| Quest | Start on Alderaan | Reward |
| --- | --- | --- |
| The Old Ways | Berren Vos, West Association Hall meeting room at 791, -1294 | Berren's framed trail map |
| A Star Out of Place | Professor Nira Vey, Scholar's Orrery at 1235, -1416 | Vey's annotated star chart |
| The Empty Encore | Nilo Brek, Grand Theater foyer at 960, -1520 | Signed Grand Theater poster |
| Still Waters | Tessa Vael, Crown Springs at 1257, -1274 | Framed reproduction of the memorial mosaic |
| Off the Record | Lena Senn, East Association Hall foyer at 1513, -1258 | Framed Aldera Gazette edition reflecting the publication decision |
| The Machine That Said No | Pell Runo, south garage at 868, -1601 | B4-N's workshop tool chest |
| A Matter of Seating | Orin Pel, Crown Springs at 1245, -1278 | Palace dining table |
| The Spirit of Appenza | Pava Renn, First Snow at 1115, -1345 | Pilgrim's Wind Crystal |
| The Photograph That Never Was | Den Varo, First Snow at 1119, -1346 | Den's Framed Lake Study |
| The Wind Riders | Sela Tor, southwest corner of the starport at 1118, -1160 | Sela's Flight Harness Pack |

## Installation

Deploy the client journal assets and the Lua changes under `MMOCoreORB/bin/scripts` together. Restart Core3 and relaunch the client. No C++ build, database migration or world snapshot change is needed.

- The client loads ten `datatables/questlist/quest/aldera_*.iff` files, ten matching `datatables/questtask/quest/aldera_*.iff` files and both `string/en/quest/ground/aldera_city.stf` and `string/en/quest/ground/aldera_wilderness.stf` from the rebuilt `stardust_3_07` archive. Rebuild `stardust_3_05` with the updated shared `misc/quest_crc_string_table.iff`. All ten share the Aldera City category in `aldera_city.stf`. The three new keys end in `aldera_spirit_of_appenza`, `aldera_photograph_that_never_was` and `aldera_wind_riders`. Keep both catalogs synchronized with the latest Bilbousa, Chandrila and Moraband entries.
- Core3 uses the matching `misc/quest_crc_string_table.iff` staged in `stardust_3_s`. Include it in the normal server archive. No separate journal TRE is required. Core3 keeps the first matching path in `Core3.TreFiles`, so check the deployed configuration and any `config-local.lua` for `stardust_3_s.tre` ahead of older catalogs. The checked-in `config.lua` omits this archive. Keep the filtered server snapshots in their existing order.
- Include the login hook in `screenplays/playerTriggers.lua` and the module `screenplays/quests/aldera_journal.lua`. The zero-based row order in that module and `screenplays/quests/aldera_wilds.lua` is part of saved character data. Keep indices stable when editing task tables.

The roster in `screenplays/cities/aldera_civilians.lua` owns the 34 speaking contacts, including three theater staff and B4-N. Pell and Orin offer a topic choice when a character also needs them for the flight recorder or flood charter. The conversations are in `mobile/conversations/alderaan/aldera_stories.lua`. Quest stages, interaction points and rewards are in `screenplays/quests/aldera_stories.lua`. The banquet place cards use `screenplays/quests/aldera_reception.lua`. The nerf escort uses `screenplays/quests/aldera_trail.lua`. The new objectives, task order and radial choices are in `screenplays/quests/aldera_wilds.lua`. `screenplays/quests/aldera_field.lua` handles the pilgrim apparitions, shelter, poachers and great thranta. Both escorts use separate templates in `mobile/alderaan/aldera_story_animals.lua`.

Character screenplay data under `AlderaStories` stores the stages for `old`, `star`, `encore`, `waters`, `record`, `machine`, `seating`, `spirit`, `photo` and `wind`. The final stage records the outcome and determines how residents respond. The `places` value holds a personal seating draft until submission, reset or withdrawal. Each quest has its own persistent datapad waypoint and system messages. Ask the giver to replace a waypoint or withdraw during an active assignment. A full inventory leaves the reward available for another attempt. The keepsakes reuse existing items. The lake study uses the waterfall painting and the harness is a wearable backpack. Honorifics are dialogue only.

Ctrl+J shows the current objective. Include Completed reveals completed tasks and the character's ending. During login, the screenplay mirrors existing progress into the journal without repeating rewards. Characters already past B4-N's repair before this update have no saved record of who fixed the lead, so the optional technician task is left uncredited. Quest counters track tigers, place cards, matched photographic plates and poachers. Timers follow the two escorts and the Appenza shelter. Interrupted field events reset to the last safe objective on login if the live actors or shelter event have gone away.

## Verification

From the Stardust-3 root, run the offline fixtures with Lua 5.3.

```sh
lua5.3 MMOCoreORB/bin/scripts/screenplays/tests/aldera_civilians_test.lua
lua5.3 MMOCoreORB/bin/scripts/screenplays/tests/aldera_stories_test.lua
lua5.3 MMOCoreORB/bin/scripts/screenplays/tests/aldera_traffic_test.lua
```

For a live check, accept all ten on one character, relog and verify ten independent entries under Ctrl+J → Aldera City and ten separate datapad waypoints. Track a quest on the HUD and advance it. Check that its objective changes while the other nine stay put. Withdraw through a giver, verify the entry and waypoint disappear, then reaccept. Use the radial menu at each marked prop.

1. Cross the stream before calling Mallow at the fruit cart (390, -1450). Walk her to the first lamp and then the alarm. Defeat both level 39 vorn tigers, copy the charter and speak with Orin at Crown Springs. Verify Berren remembers the settlement. Test a second player on the same trail. Leaving the valley, mounting or exceeding 15 minutes resets the live escort. Check the countdown and 0/2 to 2/2 progress. Login resets a missing live escort to the orchard. If the escort disappears during play, use a trail post or ask Berren for directions.
2. Read the orrery stand, take the lift to the east receiver in the Grand Tower lounge, then match the signal at Whisper Grove. Check the weather platform (1802, -1094), consult Pell at the south garage and report to Nira. Check that all receivers can be reached from their intended floors.
3. Interview the understudy and salon client. Collect the cloak, consult the pit musician, director and leading actor, then return to the understudy. Try the lighting desk on one character. On an Entertainer, use the stage microphone while dancing or playing music. Verify both endings with Nilo.
4. At Crown Springs open the left filter, then visit the painter, the North University lecturer and the student archivist. At the mosaic table reverse the reflection to cup, reed, bell. Give Tessa the potter's and bellfounder's names.
5. Interview the driver, check the clinic registrar's records and lift the sticker on the rejected cooler. Compare times with the cold storage specialist. Publish the slip or obtain the council's copy of the C-17 test at eight. Check the edition name and the driver's dialogue for both outcomes.
6. Speak with B4-N, then use the damaged test bench in the South University droid lab. Try the technician, Artisan and Droid Engineer routes. Recover the 14:07 fragment. Visit the injured apprentice at hospital triage and let B4-N choose a job. Return to Pell and check the droid's follow-up.
7. Interview Jori, Mara, Tal and Vela, then obtain the place cards from the secretary. Use the stand in the palace banquet hall. Check that the 0/4 to 4/4 counter and a partial draft survive a relog and a waypoint refresh. Picking up the cards resets the counter. From the door, Mara, Tal, Vela, Jori reunites the family. Mara, Jori, Vela, Tal secures the trade agreement. Other arrangements can be reset at the stand.
8. Follow Pava's trail southeast to the basket (1734, -1462). Check that the pale figure fades on approach or after ten seconds. Try a wrong answer at the caller stone and the chimes, then answer echo and wind. At the fire ring (2210, -1400) leave the six-meter radius and retry. Stay on foot for nine seconds. The storm is local to this story. Find Lio above the lantern, use the rescue beacon and test both accounts with Pava on different characters.
9. Use the fixed survey cameras at (1758, -784), (1822, -934) and (1948, -996). Match the shore, waterline and hand using the radial menus. Check the 0/3 to 3/3 counter, including after an incorrect framing and relog. Ask Rell and Vina about the ring. Follow the cable from the tea tin to the projector. Test each decision with Den and check Vina's follow-up.
10. Follow the north shore to the snapped line (702, -836). Gather silverleaf and willow. At the net (298, -894), check the 15-minute countdown. Test the padded loop and the Creature Handler shortcut on separate characters. Only the former should credit the harness task. Defeat the two level 36 poachers and check the 0/2 to 2/2 counter. Wait for the animal at the wind gauge (260, -886) and flight marker (212, -848), then speak to Sela. Repeat with two players. Mounting, timing out, leaving the valley or straying over 64 meters from the animal should return only the affected player to the cache with supplies intact.
11. Try handing in with a full inventory, free a slot, retry and then speak to the giver again. Verify one reward, no remaining waypoint for that story and no repeat reward. Turn on Include Completed. Check that only the chosen route and its final note appear, including after relog. Test a character with older active and completed stories for the same results.
