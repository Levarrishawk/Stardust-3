# The Ballad of the Tin Finch

This is Bilbousa's first standalone investigation. It is open to any profession and pays once per character. Start with the Landing Fee Clerk at the starport on Hutta, near -734, 1665. No patrol, ambient line, random event, or other quest is required.

## Playthrough

1. **A Missing Tug**. Ask the Landing Fee Clerk about the missing ship, then question Teb at the cargo stacks (-746, 1708). The clerk can replace a missing waypoint. Withdrawal before choosing a recipient clears the active case.
2. **A Fresh Coat of Paint**. Take the tow receipt to the Bay Six Scrapper (-876, 1434). Both approaches reveal the symbol under the new paint.
3. **One Drink Too Many**. Enter the west door of the cantina near -695, 1575. Find Skye in the south booth in the main room (390000021). Try either Taro's bar tab or the sun on the hull. The drink is dialogue only.
4. **Two Warrants, One Tug**. At the Guild steps, Jora Tann (-925, 1571) offers to file under your name or put Skye on the record to flag the kill order. Check the Warrant Forger's response and visit Skye again after deciding.
5. **Safe and Sound**. Use the radial on the hull at -1140, 1445, then the tow console (-1136, 1447) and the safe (-1136, 1443). Try the decoy and the wrong berth. The folded seventh point and berth six recover the course, the black advance chit and the two payrolls. The beached tug uses an existing display skiff with a terminal and a tool chest set beside it.
6. **The Other Payroll**. Seli (-761, 1572) identifies a replacement labor invoice and a claim on her mill predating the theft. Ask about the freight route for the link to Ree and Nima.
7. **Dead Men Collect No Bounties**. Ask the Landing Fee Clerk to issue a release. Return to the clerk to change recipients before the final handoff. The named recipient asks for confirmation. A full inventory leaves the release valid. Finish, revisit Seli, Skye and the recipient, then read the permanent case notes at the clerk.

| Outcome | Recipient | Bank credits | Consequence |
| --- | --- | ---: | --- |
| pirates | Teb | 3,000 | Taro sells the ledger and gets the crew away |
| guild | Jora Tann | 3,000 | The Guild takes Taro and Rissa alive and holds the wages |
| workers | Seli | 3,000 | The shifts get paid before foreclosure |
| hutt | House Bookmaker in the hotel by Morru | 4,000 | The silent partner acquires the wages and both books |
| self | Gorru's Accounts Slicer beside Seli | 5,000 | The player cashes the wages |

## The Hutt Behind the Curtain

Character screenplay data under `BilbousaTinFinch` holds the objective in `stage`, the Guild disclosure in `witness` (sealed or named) and the black chit serial in `black_chit`. Only a final handoff changes stage to `done_<outcome>`. The later story can call `BilbousaTinFinch:getCase(pPlayer)` for outcome, witness decision and chit serial. An unfinished case returns no values. The receipt ties Taro's advance to the conflicting warrants. The M-77 signature, replacement workers, exemption and hotel buyer leave the financier's identity open.

Every ending grants a named souvenir using the existing data disk model. Reading or retaining the case never requires possession of this item. The clerk can retrieve the serial and findings without issuing another reward. Consequences are personal dialogue and persisted choices. No shared NPC is removed or imprisoned. This chapter does not activate the other stories.

## Integration and checks

Install the Lua changes together and restart Core3. The mobile and screenplay loaders register the conversation and quest. Nine existing static residents gain dialogue in `mobile/hutta/bilbousa_residents.lua`. The existing city screenplay and patrols still own the NPCs. The quest mirrors character progress to the native journal and keeps a single yellow datapad waypoint. No database schema or C++ changes are required.

The new resources in `stardust_3_07` are `datatables/questlist/quest/bilbousa_tin_finch.iff`, `datatables/questtask/quest/bilbousa_tin_finch.iff` and `string/en/quest/ground/bilbousa_tin_finch.stf`. The shared `misc/quest_crc_string_table.iff` lives in `stardust_3_05` and contains the existing entries, all seven Aldera registrations and `quest/bilbousa_tin_finch` (0x0EA11342). Ship both updated archives. Check that the merged catalog wins over older copies, including the one in `stardust_3_s`. Preserve the filtered server Hutta snapshot ahead of the full client snapshot.

The 16 zero-based task rows follow `journalRows` in the screenplay. Rows 4 and 5 are alternate witness statements. Rows 11 through 15 are mutually exclusive handoffs. Keep their order stable. The login hook recovers earlier saves from the character's case file without replaying rewards or replacing waypoints. Check the journal under Bilbousa City on acceptance, after deciding on Skye, after voiding a release and with completed quests visible after handoff. Withdrawal at the clerk clears the case and journal. If a cleared row is still visible, check again after relogging.

Run from the Stardust-3 root with Lua 5.3.

```sh
lua5.3 MMOCoreORB/bin/scripts/screenplays/tests/bilbousa_tin_finch_test.lua
lua5.3 MMOCoreORB/bin/scripts/screenplays/tests/bilbousa_street_life_test.lua
```

On the host, verify Hutta is enabled, the filtered server snapshot precedes the full client and older Hutta snapshots, and the current city rooms are loaded. Verify the skiff, console and safe at terrain height and the three radials in order. Check the hotel and cantina waypoints from outside. Run two characters concurrently, relog after the console, remove and restore the waypoint, and restart with a pending release. Confirm one set of props and a single reward per character. These checks require a running server.
