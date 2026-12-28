# A Matter of Interest

The third general Bilbousa case starts with Seli outside the bank on Hutta (-761, 1572). Choose **A Matter of Interest** on her dialogue. No profession or earlier quest is required. Seli can mark the next stop, discard unfinished progress or read back the case after settlement. Withdrawal can take a relog to disappear from the client.

## Playthrough

1. **Another Night's Interest**. Visit the receipt spindle north of the bank (-756, 1594). Seli's family paid 6,000 three times for one 6,000-credit boiler. Check her response with each Tin Finch outcome.
2. **The Other Book**. At the hotel night deposit box (-887, 1673), try the principal and then copy the 12,000-credit excess. Two renewals follow completed payments.
3. **A Professional Courtesy**. Choose the private accounts topic with Gorru's Accounts Slicer (-758, 1574). Offer anonymity to get a false transfer or threaten exposure to get his recall stamp. The Tin Finch payroll and release options remain available on both speakers.
4. **Collateral Damage**. Talk to Vela Tor by the dispatch post south of the western stronghold (-992, 1514). Her greeting reflects The Third Bell. Use the dispatch post (-995, 1515) to divert the collectors with the selected paperwork, or fight the two level 16 collectors on foot. Others can help kill this pair. Death, mounting, leaving the 65 m radius, exceeding ten minutes or losing the encounter returns the player to the post. Return to Vela. She has seen Gorru's own collection order.
5. **Hostile Acquisition**. Enter the west records yard from the east. Open the register (-1115, 1556) with the night key under Gorru's name. At the vault (-1126, 1559) read the terms applying to all seven loans. Completed Third Bell and Tin Finch cases offer an intake bypass and seal comparison respectively, even if their physical rewards are gone. At the copy desk (-1126, 1549) void the signed blank assignment or keep it for potential use later.
6. **Paid in Full**. Confront Gorru (-759, 1570). Hear all four offers. Only the rival sale requires visiting Ulbenn (-836, 1645). Return the portfolio at either Hutt before signing to reconsider. The final confirmation needs a free inventory slot. A failed grant leaves the decision open.

| Outcome | Credits | Consequence |
| --- | ---: | --- |
| burn | 3,000 | The families regain their deeds. |
| transfer | 4,000 | Ulbenn buys the loans and marks the mill for salvage. |
| blackmail | 5,000 | Seli gets her deed while the other debts stand. |
| collect | 6,000 | Gorru employs the player with Seli first on the list. |

Each ending pays once and gives a named ledger representing the sealed investment agreement. The investigation establishes that Seven Suns Trading Consortium can call in Gorru's entire portfolio at once. Its owner remains unnamed.

## The Hutt Behind the Curtain

`BilbousaMatterOfInterest:getCase(pPlayer)` returns no values before settlement. Afterward it reads five permanent character fields from screenplay data.

| Return | Values |
| --- | --- |
| Ending | burn, transfer, blackmail, collect |
| Slicer deal | seal, force |
| Witness protection | decoy, recall, fight |
| Blank assignment | kept, void |
| Sealed agreement | Seven Suns Trading Consortium / Gorru / Joint Call 77 |

Read the agreement at Seli after completing the investigations in any order. The blank may support a later ownership claim. It is separate from the required evidence. No later storyline or change of profession needs the physical reward.

## Integration

The new mobile conversation loads before the Tin Finch template. It adds the private accounts topic to Seli and the slicer and supplies a second template for Vela, Gorru and Ulbenn. Tin Finch forwards only the new topic's prefixed screens. Dedicated lender and buyer roles reuse the two stationary Hutts in the street roster. The quest spawns Vela, six interactive props and eight scenery pieces. Collectors spawn only on request. No snapshot, C++ or database changes are required.

The login hook rebuilds only the selected journal path. Task numbers 0 through 15 follow `journalRows` for `quest/bilbousa_matter_of_interest` (0x5A7AD7C3). The quest list, task table and English strings under `stardust_3_07` use this quest's own resource names. Keep `misc/quest_crc_string_table.iff` synchronized in `stardust_3_05` and `stardust_3_s`. Ship the staged updates with the Lua changes and restart Core3. Confirm Hutta is enabled, the merged catalog is effective and the filtered Hutta server snapshot takes priority over full and older copies.

## Verification

From the Stardust-3 root run the four standalone Lua 5.3 fixtures in `MMOCoreORB/bin/scripts/screenplays/tests` named `bilbousa_matter_of_interest_test.lua`, `bilbousa_tin_finch_test.lua`, `bilbousa_third_bell_test.lua` and `bilbousa_street_life_test.lua`.

On a host verify both conversation topics during live payroll handoffs, navigation to all six props, clear access through the east opening, simultaneous collector fights, settlement with a full pack and a restart during combat. Inspect the completed journal with an Aldera story active, remove the ledger and revisit Seli. Confirm the other waypoints and journal entries survive.
