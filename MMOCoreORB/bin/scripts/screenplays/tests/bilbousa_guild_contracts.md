# Bilbousa elite contracts

Sivra Pell stands in the lobby of the Bounty Hunter's Guild at **-925, 1571** on Nal Hutta. Zirta refers hunters to her after The Black List. Sivra recognizes all four verdicts. The public bounty terminals, mission slots and street patrols work independently.

Sivra requires current Master Bounty Hunter and a completed Black List. Losing mastery suspends field work and payment. It does not remove receipts, unspent tokens or the last safe objective. One elite warrant may be active per character.

## Warrants

| Name | Field marker | Encounter | Credits |
| --- | --- | --- | ---: |
| The Ghost of Lok | Lok 207, 4530 | Sniper moves among three firing positions | 6,500 |
| The Spice Widow | Hutta -975, 2130 | Defeat the mercenaries to reach Sella Vey | 5,500 |
| The Collector | Tatooine 4330, -4840 | Gorrask hunts with a stolen tracker | 6,100 |
| The Surgeon | Hutta -518, 2110 | Follow the implant through changing disguises | 5,200 |
| The Iron Apostle | Hutta -210, 1660 | Two repair units restore the leader's health | 6,800 |
| The Swamp King | Hutta -362, 1360 | Break through the toll crew to reach Orek | 5,900 |
| The Last Witness | Hutta -510, 1140 | Stop three rival hunters and choose who protects Tavi | 6,200 |
| The Butcher of Bilbousa | Hutta -770, 2100 | Group recommended for wardens, Krail and his support team | 12,000 |

Read the lead and use the indicated reader in town. A wrong trace still locates the target but alerts an extra tracker. Travel to the marker, dismount, and start the encounter from its radial menu. Each eligible group member on the same hunt step within 32 meters joins automatically. The crew faces one extra tracker if any of those hunters alerted it. Group helpers and their pets may help with kills. They receive no proof unless registered on that attempt.

Stay within 75 meters of the marker, on foot and standing. The hunt expires after ten minutes. Death, incapacitation, leaving, losing eligibility or being offline at a check removes that hunter. If someone outside the crew takes a kill, the crew can restart at the marker. Failed waves do not erase investigation progress. Empty attempts remove surviving enemies. The encounter uses dynamic spawns and transient tickets, with no stored world object IDs on the player.

Each registered hunter takes proof individually and collects from Sivra. Each warrant reopens 30 minutes after payment. Hunters get one character-bound Guild token per payout or two for the Butcher. Redeem three for a weapon rack or six for a hunting trophy. Both use existing decoration templates. A failed issue leaves the balance untouched.

## Verification

From Stardust-3 run `lua5.3 MMOCoreORB/bin/scripts/screenplays/tests/bilbousa_guild_contracts_test.lua` and the other Bilbousa regressions. The standalone fixture runs real Lua handlers with a simulated world. It cannot validate AI pathing, combat balance or the client display.

For a live check use a server with the updated scripts, Nal Hutta, Lok and Tatooine enabled. Verify the server loads its filtered Hutta snapshot ahead of the full one and reads the updated quest catalog. Use the matching client catalog and journal resources.

1. Check the desk before and after The Black List, with and without mastery. Reopen Zirta's dossier and confirm the prior evidence and existing claims conversation still work.
2. Try both trace choices. Test the extra tracker, the three firing positions on Lok, Hem's disguises, the Apostle's repairs, and the camp waves. Check the marker and nearby terrain for line of sight and accessibility.
3. Start the Butcher with two qualified hunters and a helper. Check one shared fight, independent proof and no helper payout. Repeat with an unrelated hunter nearby. Test separation, timeout, disconnect, defeat and a restart mid-fight.
4. Complete both witness routes on separate runs. Check the two different closing rows, repeat after cooldown and abandon a subsequent run. Confirm the last paid receipt returns. Core3 may require relog to hide a first-time abandoned entry.
5. Check full-pack and successful reward redemption, repeat claims, skill loss before payment, other active quests and independent waypoints.

Every `quest/bilbousa_guild_*` list uses the shared Tin Finch category and allows repeats. Preserve the trace, hunt, proof and collect positions at indices 0 through 3. Only the witness adds `done_guild` and `done_hunters` at 4 and 5.
