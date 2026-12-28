# Red Gate profession quests

Two independent, solo, one-time investigations in Bilbousa. Start either first, or carry both at once. They share a salvage factor, an illegal ring west of the Guild and the match number RG-19. The first outcome gives the other profession an extra way to read the scoring box. Previous Black List, Stillwater and banquet decisions add clues without locking access.

| Quest | Requirement | Start | Reward |
| --- | --- | --- | --- |
| The Smoking Gun | Novice Weaponsmith or higher | Orra Senn, Guild armory | 5,600 credits and Senn's Empty Evidence Rack |
| The Hutt's Menagerie | Novice Creature Handler or higher | Vela Ralo, palace keeper's station | 5,600 credits and Ralo's Fossil Egg |

## Walkthrough

1. Enter the Guild at (-925, 1571). Go north from the lobby into the mess, then west up to the armory (390000052). Inspect the evidence chest beside the racks. The charge counter is still full. Interview Tebb Nox at (-897, 1438) and retrieve an empty case from the locker to the southeast.
2. Find the Red Gate scoring box at (-1193, 1481). Read collar nineteen and copy the pattern at the repair jig. Your Black List receipt determines the three marks, fixed when you examine the score. Recheck the pattern at any time. A mistake clears only the current impression. Test on the empty cage at the transport gate. Clear the bets at the scoring box. Return to Orra and choose the Guild, Freebooters or Third Bell.
3. Enter the palace at (-767, 1410). Go south, up the eastern stairs and southeast from the petition office into the visitors' gallery. Take the east service stair down to the waterworks. Head south to the keeper's stair and descend to Vela's station (390000192). The enclosed pit and detention cells are outside this route. Read the delivery register and question Tebb. If he has both topics, select the outstanding one on a second visit.
4. Follow the paw prints at the sack to the blind at (-1170, 1580). Dismount and call twice using the soft call option. Speak to your own Nix, lower an open hand, then turn south. Lead her on foot, staying within 40 m for up to five minutes. Use the transport gate at (-1172, 1493) with Nix within 12 m. Alternatively pack her in the padded carrier at the blind after she trusts you, then check her in at the same gate. A lost or interrupted escort can be called back at the blind. The trust step survives once she starts following.
5. Trace her number in the betting book. Return to Vela and choose palace protection, release into the wild or sanctuary. After both jobs, revisit Tebb for one of nine combined conversations. This gives no additional payment.

The blank, pattern, custody and carrier are per-player quest state. No personal weapon or pet is taken. Nix is a temporary, non-tameable encounter. Only the two stock keepsakes enter inventory. If the pack is full, clear space and repeat the final choice. Losing training holds progress. Retrain and ask for the next waypoint. Withdrawing during fieldwork resets just that job.

## Verification and deployment

Run `lua5.3 MMOCoreORB/bin/scripts/screenplays/tests/bilbousa_menagerie_test.lua` from the Stardust-3 root. The test uses real quest, conversation and journal scripts with a simulated world, timed events and movement. Check both orders, five die patterns, nine outcomes and two transports. Each journal uses eight objective rows plus three exclusive endings. Final masks in listed choice order are 511, 767 and 1279.

On a Hutta-enabled test server check entrances, actual movement and interaction range, simultaneous player ownership, disconnect and restart, carrier fallback, stale radial selections, unrelated active journals and a full inventory at hand-in. The new contacts and props are dynamic. No snapshot or C++ changes are needed. Deploy the Lua scripts with the Hutta terrain and interiors. Keep the filtered server snapshot and current stardust_3_s catalog ahead of older copies. The client needs the stardust_3_05 catalog and both stardust_3_07 list, task and English text triplets. Restart with those resources before testing.
