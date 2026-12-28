# Bilbousa city stories

Three independent, one-time disputes are available to any character. Each uses five active tasks and one of three ending rows. No credits are debited. Cloning, tab and port transactions take place in the story only. The selected reward is deposited once in the player's bank.

| Quest and start | Evidence | Ending and credits |
| --- | --- | --- |
| A Shadow on the Next Berth, Freight Skipper at (-759, 1670) | Ask the clerk, read Four then Five, challenge Zelbo about the early charge, return to the skipper | Freight board 1,400 / skipper 1,800 / rent 2,300 |
| Who's Buying?, Talla Vey near the bar inside the cantina at (-695, 1575) | Ask Skye, order blue milk, question the dealer, check ticket 41 outside, return to Talla | Patrons 1,400 / staff 1,700 / split 2,200 |
| Absolutely No Refunds, Olo Tev outside the cloning center at (-630, 1469) | Read the insurance archive, ask the slicer, check the left brace by the ramp, audit the archive, return to Olo | Correction 1,500 / Guild 2,000 / resale 2,500 |

The quest, conversation and mobile files use the stem `bilbousa_city_stories`. The skipper, dockmaster and dealer use the street roster. The Landing Fee Clerk, Skye and Cloner Records Slicer offer their original conversation from the interview screen. The Guild route still checks Master Bounty Hunter. The two new contacts and six objects spawn through Lua. No snapshot changes are needed.

## Verification

From the Stardust-3 root run `lua5.3 MMOCoreORB/bin/scripts/screenplays/tests/bilbousa_city_stories_test.lua`. Also run the Bilbousa street-life and other Bilbousa quest tests. The simulation covers all 27 combinations of endings, journal reconstruction, shared interviews, withdrawals and blocked interactions.

The new journal keys under `quest/` are `bilbousa_shadow_on_the_next_berth`, `bilbousa_whos_buying` and `bilbousa_absolutely_no_refunds`. Use the list, task and ground string resources from stardust_3_07. Check the matching quest CRC catalogs in stardust_3_05 and stardust_3_s before packing. Keep the filtered server snapshot ahead of the full city snapshot. These changes require Hutta and the existing journal bindings, updated archives and a server restart. No C++ rebuild is needed for these scripts.

On a test server check all three starts, the indoor doorway markers, sight lines and radial access. Carry all three cases, relog and ask each giver to refresh the waypoint. Withdraw one and check the other two. Repeat with the Tin Finch release pending and the Guild cloner interview active. Check that each handoff shows only its selected ending, removes only its own marker and pays once across relogs.
