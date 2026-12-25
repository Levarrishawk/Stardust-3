# The Third Bell

A one-time Bilbousa quest open to any profession. No prior case is required. Start with Nub at the slave quarters on Hutta (-906, 1638). He can replace the active waypoint, abandon an unfinished run or recover a record of the ending. Abandoning clears the quest on the server. The client may show the old entry until relog.

## Playthrough

1. **A Broken Lift**. Ask Kett at the salvage yard (-803, 1644) about the tow pin. Her answer changes with all five Tin Finch outcomes. Ask about the maker's stamp. Take the pin to Nub.
2. **A Weaver's Secret**. Use the radial on the basket outside the west wall of the enclosed bazaar pen (-778, 1506). Nima stitched Dena's tunnels and Ree's freight route into the hem.
3. **The Night Shift**. Pick passes or a whistle from Olan (-907, 1636). Deliver Pell's bread to the basket. These supplies live in the character's story data.
4. **Missing from the Manifest**. At the register (-754, 1492), inspect the connection between the mill's bad debts and the missing tug. Move Siv and Bran to exempt freight or copy their names for Kavru (-765, 1492). Kavru can buy the list after confirmation. His offer can be refused to reopen the register.
5. **When the Lights Go Out**. Use the relay (-934, 1672). Test the pump breaker, then disable the watch circuit. The guards' monitors go dark in the story. The shared city lights and ambient patrols stay intact.
6. **The Third Bell**. Signal at the west lamp (-969, 1678) on foot. Two temporary workers follow the caller. Within 15 minutes bring both to the checkpoint (-1050, 1678) and then the mooring chest (-1146, 1720). Wait for both to be within 14 m at each stop. Use the selected supply to evade the patrol or fight the level 16 catcher and level 22 akk dog. Others can help kill those two specific spawns. Mounting, death, leaving the route, losing a worker by over 64 m or timing out sends the party back to the lamp. On login, a missing party resets only this leg.
7. **Beyond the River**. Choose the fate of the testimony with Marda (-1141, 1723). A full inventory or failed item creation leaves either handoff open. Every outcome awards one named tapestry made from an existing decoration.

| Outcome | Bank credits | Lead for The Hutt Behind the Curtain |
| --- | ---: | --- |
| home | 3,000 | Siv and Bran escape. The roll is burned and the refuge stays secret. |
| testify | 3,000 | Both escape. The Guild has Siv's statement about M-77 and the lower works. |
| sold | 4,000 | Kavru sends the two underground. No escape or testimony. The player keeps the map. |

## Case and journal

`BilbousaThirdBell:getCase(pPlayer)` returns no values until settlement. Afterward it returns the ending, the supply (`papers` or `whistle`), the method (`papers`, `whistle`, `fight` or `betrayal`) and the embroidered route. All four come from character screenplay data. The later conspiracy can read the lead even if the tapestry is gone. Compare the hotel voucher with the Tin Finch chit at the register or revisit Nub after completing both cases in either order.

The saved stage is authoritative. The native journal mirrors the chosen path in 16 zero-based rows for `quest/bilbousa_third_bell` (0xCC504540). The login hook in `screenplays/playerTriggers.lua` restores missing task bits. A single yellow waypoint and task timers use this quest's key. A lost escort can be retried without changing the evidence or earning extra rewards.

## Integration and tests

Install the mobile and screenplay includes together. The existing resident and street-life scripts give Nub, Kett, Olan and Kavru individual conversations. The escape templates supply Marda, the workers and the two pursuers. The dialogue lives under `mobile/conversations/hutta` and the quest under `screenplays/quests`. The quest spawns six shared props and the pilot. It makes no snapshot, database schema or C++ changes.

Stage the quest list and task IFFs under `datatables/questlist/quest` and `datatables/questtask/quest`, with `string/en/quest/ground/bilbousa_third_bell.stf` in `stardust_3_07`. Keep the merged `misc/quest_crc_string_table.iff` in `stardust_3_05` and the server override in `stardust_3_s` synchronized. Deploy the current resources and restart Core3. Verify Hutta is enabled and the filtered server snapshot takes priority over the full client and older snapshots.

Run these standalone Lua 5.3 tests from the Stardust-3 root.

```
lua MMOCoreORB/bin/scripts/screenplays/tests/bilbousa_street_life_test.lua
lua MMOCoreORB/bin/scripts/screenplays/tests/bilbousa_tin_finch_test.lua
lua MMOCoreORB/bin/scripts/screenplays/tests/bilbousa_third_bell_test.lua
```

On a running host check the basket and register are reachable, both workers path around the city edge, the patrol engages the caller, and the landing is dry. Test concurrent parties, restart mid-escort, retry settlement with a full pack and check the journal timer, task text, map decoration and single payout. Check the Aldera and Tin Finch entries remain intact on the same character.
