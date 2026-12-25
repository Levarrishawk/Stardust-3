# Nothing to Declare

Start at Vessa Renn's table inside the Bilbousa cantina on Hutta. Follow the west entrance near -695, 1575 to the main room, local 8, 12. The character must have active Master Smuggler (`combat_smuggler_master`). The scripted gate uses `hasEffectiveSkill` on offers, interactions and final handoff. The three general quests are optional. A player who switches out of the profession can resume after restoring mastery. An interrupted timed encounter may need a retry.

## Playthrough

1. **A Professional Courtesy**. Carry Vessa's test tin through Pesk's inspection (-716, 1604). Bluff him, invoke a favor or pay 250 cash credits. Only the paid option removes money. It is nonrefundable on abandonment. Deliver to the Backstreet Fence (-724, 1623) and learn what Vessa was testing.
2. **The Finest Tea on Nal Hutta**. Use the fence's press (-730, 1627) to cold-pack his Sweetblossom into three tins. Visit Sola Dree in the hotel near the bookmaker, Daro Ven (-734, 1656) at the port and Kett (-803, 1644) at salvage. Ask Kett about tea even if she has a Third Bell handoff. The spice, tins, seals and tracker use personal quest state. The press does not consume inventory spice or add a general crafting schematic.
3. **The Customs Man**. Open Zelbo's manifest (-755, 1671). Identify the buyer collecting thumbprints. Use the terminal again and follow the amber return. The Tin Finch chit offers a second way to trace the buyer. The seized cargo went straight back to Seven Suns. The cylinder is recorded provisionally.
4. **Nothing to Declare**. Plant the pickup at the press and have Pesk seize the case under M-77. Being waved through or choosing public auction allows a retry.
5. **The King's Share**. Loop the sentries at Shed Seven (-1054, 1808). Players who helped the workers in The Third Bell may instead borrow a loader signal. Search the marked crate (-1066, 1809) and transmit the archive at the relay (-1025, 1750) within one 120-second window. A timeout or missing clock restores the gate. The droids are shared scenery. A private alarm simulates the returning patrol without disabling the city's NPCs.
6. **Honor Among Scoundrels**. Confront Rell Vos, the Backstreet Fence. Shield him for a recall phrase or put his name on record. Make Vessa explain the crosses next to rival crews.
7. **The Kessel Connection**. Meet Doss Karden on Lok (402, 4812) south of Nym's stronghold. Use Rell's phrase if available or fight two level 14 runners on foot within 65 m and ten minutes. Return to Doss after the fight. Only the two spawned opponents count. Allies can help. Death, leaving, losing mastery or losing the encounter resets this leg.
8. **The Art of the Deal**. Take the original ledger back to Vessa in Bilbousa. Choose the owner of the routes on a secure call. The independent offer recognizes a retained blank assignment from A Matter of Interest. Each offer has a final confirmation. Make room for the cylinder before signing.

| Saved ending | Bank credits | Consequence |
| --- | ---: | --- |
| network | 7,500 | Vessa keeps the network under the captains' supervision. |
| independent | 9,000 | The player controls distribution and keeps the codes. |
| cartel | 12,000 | The Hutts buy the captains' names and berths. |

## The Hutt Behind the Curtain

`BilbousaNothingToDeclare:getCase(pPlayer)` returns no values until a successful handoff. It then returns the ending, inspection (`bluff`, `favor`, `bribe`), Rell decision (`cover`, `expose`), ambush resolution (`divert`, `fight`) and encrypted customs authorization (`Seven Suns Industrial Facility / Restricted / Exempt / M-77`). Every ending proves completion as an active Master Smuggler. The ledger links seizures to paid hunts and puts Vessa next in line.

The permanent lead is independent of current skills and the named rank code cylinder in inventory. Revisit Vessa for a reading even after losing the item or changing professions. Her notes compare completed cases in either order. During an active job she can restore the current waypoint or abandon the investigation. Cleared rows may remain visible on the client until relog.

## Integration and checks

Install the Lua registrations, `mobile/hutta/bilbousa_customs.lua`, the conversation and the quest together. The new conversation loads before The Third Bell and adds a tea option to Kett. Her handler forwards only the new subject. The existing street cast still owns Kett and the fence. The quest owns five additional contacts, five interactive props, eight scenery pieces and per-player rival pairs. No C++, database schema or world snapshot changes are required.

The journal uses `quest/bilbousa_nothing_to_declare` (0xC7EE30F5). The 16 zero-based task rows include the Lok trip on row 14 and the Hutta return on row 15. Deploy the quest list, task table and English STF from `stardust_3_07` and the matching CRC catalogs from `stardust_3_05` and `stardust_3_s`. Restart Core3 with Hutta and Lok enabled. Verify the filtered Hutta server snapshot precedes older and unfiltered copies and the current catalog wins.

From Stardust-3 run `lua MMOCoreORB/bin/scripts/screenplays/tests/bilbousa_nothing_to_declare_test.lua` under Lua 5.3 along with the existing Bilbousa fixtures. On the host, check the two interior conversations, active and inactive mastery, loss and recovery of the timer, movement between planets, rival combat, simultaneous players, all three settlements and post-respec evidence. Check that the Aldera and earlier Bilbousa journals and waypoints survive.
