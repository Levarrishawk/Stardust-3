# The Hutt Behind the Curtain

Start with Skye in the south booth of the Bilbousa cantina (entrance near -695, 1575). The anonymous invitation goes out after the last of the five cases closes, in any order, or on login for an eligible character. The conversation also works without the mail. Each case must return a completed ending via its own `getCase`. The previous mastery checks still belong to Nothing to Declare and The Black List. No current profession, carried proof, journal bit or specific prior ending is required to begin.

## Walkthrough

1. **An Old Friend**. Ask Skye about the fifth job. She remembers whether the hunter petition named her.
2. **Five Pieces**. Speak to her again. Compare Taro's advance, Nima's embroidery, Gorru's agreement, the customs cylinder and Sorn's authorization. Cross-check the crew marks against the death warrants.
3. **A Gathering of Thieves**. Open the private conference at the booth. Who speaks for the crew, workers and captains depends on previous choices. The actual patrols and other players' witnesses stay in place.
4. **The Last Shipment**. Tag the load on the starport scales (-765, 1671). Use the freight relay (1364, 4356) north of the abandoned spice mine. Follow the moving loader east on foot, 8 to 60 m behind it. Upon detection or losing it return to the lay-by. If AI movement stalls while in range, the intercepted roll call supplies the same lead after 20 seconds without progress. The entire tail has a 160-second fallback.
5. **The Dead Refinery**. Compare all shifts at the receiving yard (1548, 4316). One employee has signed every delivery for fifteen years.
6. **The Man Who Wasn't There**. Ask the Bay Six Scrapper (-876, 1434) about the vocabulator. Read the delivery log outside the hotel (-885, 1702).
7. **The Silent Partner**. Challenge the House Bookmaker on the hotel floor about the losing red skiff. The winning tickets were printed after the race.
8. **Dinner with Morru**. Talk to the Hutt beside the bookmaker. His responses reference all five endings. Accept for the option of handing over witnesses, refuse outright or feign agreement. Accepting and feigning both obtain an executive pass. Refusing leaves an extra sentry at the tram.
9. **A City Under Siege**. Skye can mark any district relay. Handle two different emergencies personally, in either order. Marking is reversible. Acting at a relay spends a response. Each remaining district is resolved from the prior cases. An uncovered district loses its assistance. This is personal to the character and leaves shared NPCs intact.
10. **An Unlikely Alliance**. Review the reports with Skye. Choose to shut the works down or preserve the operating keys. Preserving the presses leaves an extra sentry online. Bring experienced allies for the assault.
11. **The Fall of Seven Suns**. Enter the abandoned mine at 1519, 4285. Follow the airlock north, then turn west down to receiving. Fight Captain Drazk. Follow the southwest exit south and turn west to the recessed floor for the Overseer. Take the southeast exit, then the east hall past observation to the filtration tanks. Fight the three surviving Black List hunters. Use the southeast ramp down to the tram to confront Kharvek. All fights start from a room panel.
12. **The Hutt Behind the Curtain**. Exit the tram east into the upper level of storage. Use Kharvek's codes at the vault and speak with M-77 beside it. Morru makes his last offer over a private line from his transport. The final confirmation needs one free inventory slot. The personal decision and credits are permanent. Revisit Skye, the scrapper, the bookmaker or Morru to hear the consequences.

## District outcomes

| Relay | Unattended assistance | Effect when covered |
| --- | --- | --- |
| Starport -765, 1671 | Pirate payroll or Vessa's network | Rissa grounds one reinforcement. |
| Cantina -696, 1580 | Protected Skye or restored the payroll | Skye disables the dock sentry. |
| Guild -934, 1582 | Gave the file to Zirta or the hunters, or warned Kessk | Two tracker droids stay offline. |
| Bank -777, 1608 | Collected or blackmailed, or recalled the collectors | Gorru blocks Kharvek's second squad. |
| Bazaar -783, 1497 | Protected the escapees or burned the loans | Nub stops a processing sentry. |
| Hotel -885, 1702 | Independent routes and shielded Rell, or protected the slicer and concealed the financier | M-77 retains the original register. |

## Endings and evidence

| Decision | Bank credits | Consequence |
| --- | ---: | --- |
| free | 20,000 | A Free City. Publish the records and give the refinery to its workers. |
| thieves | 24,000 | Honor Among Thieves. Reopen the routes under the independent captains. |
| guild | 35,000 | The Guild Always Collects. Give Morru and the archive to Zirta. |
| cartel | 30,000 | Long Live the Cartel. Conceal the records and serve Morru. |
| eighth | 28,000 | The Eighth Sun. File an amended assignment and take control personally. |

The secret route requires keeping Skye's name sealed, helping the escapees, retaining Gorru's signed blank, taking independent distribution, warning Kessk and Venn, feigning agreement at dinner, securing the hotel register and keeping the works intact. File the eighth share at the vault before taking the standard copy. Only then does M-77 offer the takeover. All four other dispositions remain available. The secret grant is a named signet on the existing ring model. Each ordinary grant is a personalized charter on the existing ledger model.

`BilbousaCurtain:getCase(pPlayer)` returns nothing until settlement. Afterwards it returns the ending, dinner response, assault plan, archive choice and district table. Each district records saved, allies, lost or sold. No shared city state changes. Skye can restore waypoints or withdraw a case before settlement. Withdrawal clears the finale only. The client can retain a cleared journal row until relog.

## Integration and QA

Deploy the registrations, case completion hooks, login hook, dialogue, city cast, mobiles and quest together. The new conversation loads before Tin Finch. Morru has his own template so Zelbo keeps his original behavior. The mine uses existing building 390000449 with room indices 5, 9, 18, 23 and 24 in both Hutta snapshots. The connected route is 0, 1, 2, 3, 5, 7, 8, 9, 12, 16, 18, 22, 23, 24. No snapshot edits, new object identifiers, schema migration or C++ build are needed.

The player starting a panel supplies the opposition modifiers. Group members already at that step in that room share credit. Other players can help. No hard party size is imposed. Each team has a separate spawn roster. Stay in the room, alive, until all its defenders fall. Temporary incapacitation delays credit. Death, leaving, loss of a spawn, logout or a 15-minute timeout permits a retry from the same room. Restart removes temporary encounters and retains the durable step. Everyone chooses their own ending.

Journal key `quest/bilbousa_hutt_behind_the_curtain` uses CRC `0x307F9A74`. Package the three resources in `stardust_3_07` and both catalogs from `stardust_3_05` and `stardust_3_s`. Confirm Hutta is enabled, the new catalog wins and the filtered server snapshot precedes unfiltered and older Hutta copies. The 16 task rows use the existing default journal layout. The group recommendation is in the text because the active client's UI string table lacks the group label.

From the Stardust-3 root, run `lua MMOCoreORB/bin/scripts/screenplays/tests/bilbousa_hutt_behind_the_curtain_test.lua` with Lua 5.3. Also run the older Bilbousa and Aldera fixtures. On a host verify invitation delivery, patrol speed and detection, district reactions, mine access, mixed-progress parties, balance for four to eight players, journal updates, all settlements and post-login reactions.
