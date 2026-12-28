# Wanted: Dead, Alive or Otherwise

Start with Nera Vos in the Bounty Hunter's Guild entry hall (-943, 1562). All professions can finish this case. The two older cases are optional. Venn calls in from her existing patrol.

## Field route

1. **The Walking Dead**. In cloning insurance compare the machine stamps on Bren Hask's three death notices. Keep the original claims archive available for Olo.
2. **The Man With a Limp**. Inspect the left brace in the recovery ward. Speak to Kell north of the cloner (-628, 1503). Protect him or enter a signed statement.
3. **The False Hunter**. Compare collection times at the Guild. Challenge Deputy Rusk by the dispatch relay east of the entrance (-916, 1572) about those timestamps.
4. **The Widow**. Check the first entry in the memorial register outside the hotel (-869, 1675). Turn left off the atrium into the cafe. Find the Quiet Mourner by the urn and candles at the back. Promise protection or arrange an arrest.
5. **The Surgeon**. Return to the cloning center. Descend either side ramp to the lower vault. Match the right palm scans and ask Dr. Ardo for the payments alone or the entire patient register.
6. **The Broker**. Use the marked payment at (-1100, 1270) and follow the courier west on foot. Stay 8 to 55 meters behind. A stall can be resolved by intercepting the payment receipt. At (-1210, 1270) identify the burn for a live arrest or fight Hask on foot within 80 meters of the exchange. The fight expires after ten minutes. Return to Nera with a free inventory slot.

Nera can restore directions or cancel the case. A failed tail or fight retries at that objective. Transient encounters use the investigator and spawn IDs. The case recorder and payout are awarded only once, after a successful inventory transfer.

## Evidence and outcomes

The brace cabinet offers a lead for each ending of Absolutely No Refunds. Using it pays 300 extra. Each Black List verdict supplies a different dispatch record. Venn also recalls the warning and prisoner decisions. Prior cases continue to work after a profession change. A current Master Bounty Hunter can instead check a live transponder or trace the payment without a foot pursuit. A dispatch lead or transponder match adds 400 once. Live capture adds 500.

Opening the case pays 8,600 credits, sealing it pays 7,400 and selling it pays 10,600. Protect Kell, promise Sira protection and redact other patients to unlock a fourth verdict for 9,400. Each ending awards a named Hunter of the Dead case recorder using a stock bounty hunter datapad. It grants no badge or character title.

## Deployment and tests

The standalone quest, mobile definitions and conversation use `bilbousa_wanted_dead_alive_or_otherwise.lua`. The script and mobile loaders, conversation registry and player login hook load them alongside the other city cases. State lives under `BilbousaWanted`. No snapshot edits, database migration or C++ rebuild are required.

Stage the _07 list, task table and ground strings for `quest/bilbousa_wanted_dead_alive_or_otherwise` (0x9D63D404). The shared category is `@quest/ground/bilbousa_tin_finch:category`. Objectives occupy rows 0 through 11. Only the chosen verdict from rows 12 through 15 completes. Load the matching _05 client and _s server catalogs. Enable Hutta and keep the filtered server snapshot ahead of older or unfiltered copies. Restart Core3 after packaging and deployment.

From the Stardust-3 root run `lua5.3 MMOCoreORB/bin/scripts/screenplays/tests/bilbousa_wanted_dead_alive_or_otherwise_test.lua` and the other Bilbousa tests. Check live NPC visibility, memorial placement, vault ramps, pursuit terrain, spawn cleanup with two players, combat balance, a full inventory, journal recovery and the named reward.
