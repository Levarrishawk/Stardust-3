# The Price of Spice

Start with the Spice Runner beside the Backstreet Fence at (-720, 1624) on Hutta. The quest is open to all professions and can be completed without combat. The contacts and cargo are personal quest interactions on shared NPCs and props.

## Route

1. **A Nice Cup of Tea**. Take the tin to Tova Rel in the north bazaar (-802, 1509).
2. **Fresh Seals**. Stamp a seal at (-756, 1623). Each completed ending of Nothing to Declare offers its own signature. A current Master Smuggler can make a copy independently. The normal freight seal always works.
3. **An Understanding**. Speak with the Landing Fee Clerk at (-758, 1674). An ordinary seal supports public or private filings. A countersigned seal or copy also permits escrow. Other desk business still opens A Shadow on the Next Berth and The Ballad of the Tin Finch.
4. **The Missing Shipment**. Read the convoy recorder at (1382, 4206).
5. **Something in the Water**. Compare the supply and reserve at (1433, 4244).
6. **The Abandoned Mine**. Enter at (1519, 4285). Follow the airlock west, then north. Turn east to intake (room 4). Trace return line three or use your authority from The Hutt Behind the Curtain. Go west down to receiving and north to the pump (6). Warn the settlement or keep pressure. Follow the southwest exit of receiving south and west to processing. Talk to Iri in the northwest side room (10). From processing's southeast exit take the first south branch, follow the bend west and go south to the last junction. West leads to the sump (14), south to the bonded store (15). Use both control panels and collect the cargo in the store.
7. **The Cartel's Cut**. Return to the Spice Runner. The Freebooters pay 7,200 credits, Zelbo pays 9,200 and destroying the stock pays 5,800. A public or escrow filing and the settlement alarm unlock the families' 8,400-credit joint claim. Escrow adds 300 and using the prior Seven Suns authority adds 500 to any ending.

The pump choice determines the quiet solution at the sump. Cross-connect the captains' contracts or use current Master Smuggler training to clear the guard channel. For combat, gather players on the same objective in the room before starting. Stay inside until all opponents fall. Leaving, death or a ten-minute timeout allows a retry at the panel. Group assistance never copies story decisions.

After the story, veterans may each sign up at the sump for a repeatable two-room combat run. Use the sump again to start, then fight at the guard channel. The crew receives 2,400 credits each and a one-hour cooldown. The second fight can be resumed after relog. Salvage preserves the original journal and ending.

## Integration and acceptance

The quest, conversation and mobiles use the name `bilbousa_the_price_of_spice`. The street roster supplies the runner and clerk. The existing Tin Finch dialogue includes the clerk topic. The login hook restores task masks from `BilbousaPriceOfSpice`. All earlier case data is read through existing accessors. Dynamic scenery and encounter spawns use building 390000449 and stock templates. Seven Suns retains its encounter rooms. No new snapshot IDs or C++ rebuild are required.

Use `quest/bilbousa_the_price_of_spice` (0x2229BFF9) with the _07 list, task and ground strings and matching _05 client and _s server CRC catalogs. Rows 0 through 11 are objectives. Exactly one row from 12 through 15 records the ending. Package and load the resources, enable Hutta and keep the filtered server snapshot and updated catalog ahead of older copies. Restart Core3 after deploying the scripts.

Run `lua5.3 MMOCoreORB/bin/scripts/screenplays/tests/bilbousa_the_price_of_spice_test.lua` from the Stardust-3 root. On a live host, check swamp terrain, waypoint visibility, mine navigation, mixed-progress parties, AI behavior, balance and the cooldown across a restart. Verify both old desk topics and the Backstreet Fence still work.
