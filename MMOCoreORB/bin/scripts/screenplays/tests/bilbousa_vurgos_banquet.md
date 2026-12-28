# Vurgo's banquet

Three independent, one-time, solo investigations of Besk Tull's attempt on Vurgo. All three start at Novice in the matching profession. A completed investigation changes clues or options in the others. Earlier city outcomes are optional. The final toast can be reenacted on Vurgo's orders, so no one has to repeat a completed job.

## Contacts and stage directions

| Journal | Contact | Skill prefix | Credits and keepsake |
| --- | --- | --- | --- |
| An Audience with a Hutt | Talla Vey inside the Bilbousa cantina (-695, 1575) | social_entertainer | 5,200 and Talla's Encore Speaker |
| A Matter of Taste | Chef Tesk in the palace steam kitchen (-767, 1410 entrance) | crafting_chef | 5,400 and Tesk's Challenger Bowl |
| Selective Memory | C4-L at the starport (-756, 1706) | crafting_droidengineer | 5,600 and P7-R's First Voluntary Recording |

Ask the contact about the banquet. Their other choice returns to the existing city story at its current step, including earlier case reviews. Untrained characters get the original topic. Lost training holds an active investigation. Retrain and ask for directions. A full bag preserves the last choice until a keepsake fits. The recipe and spindle use quest state, with no consumption of player gear.

From the palace entrance go south, then east up the stairs. Take the southeast door from the petition office. Go west from the visitors' gallery through the court approach and household junction to the steam kitchen (cell 390000167). Take the south door to the private gallery (390000171). The cue desk is by the kitchen end, the sideboard and P7-R are east and Vurgo sits around the western bend. The journal points to building entrances. The three original contacts and eight shared workstations keep their registered IDs. Only Vurgo, P7-R, the sideboard, the cue desk and the cantina audition stand spawn for this screenplay.

## Walkthrough and live checks

1. At Talla's audition stand in the northeast of the cantina, use the radial and begin dancing or playing within 20 seconds. Remain performing within six meters for eight seconds. Check that stopping, changing cells or leaving the radius cancels the attempt. Find the paid applause at the till. Get Talla's invitation and speak to Vurgo. Repeat the performance at the cue desk. Cut the third clap and take the bill to Talla. Expose Besk or sell the receipt.
2. For Tesk gather sweet white bulbs and sealed smoked stock. Mix a clear cordial at the cantina till. At the steam cooker reduce, fold, then glaze. Compare the two cups at the tasting stand. Intercept the false-footed silver cup on the private gallery sideboard. Give the warning to the crew or Vurgo's guards.
3. For C4-L read the early scrap manifest at the outbound register. Recover the cold spindle at Bay Six. Isolate the command bus at the customs service stand. Ask P7-R for consent. At the sideboard apply the fragments in order of seal, applause, arm. Ask P7-R for playback. At C4-L restore the full record, redact the private exchange or let P7-R decide.
4. Try each order with and without Who's Buying?, A Hutt's Appetite and The Last Honest Droid. Retry incorrect recipe and memory sequences. Relog mid-sequence and with overlapping objectives at the till and sideboard. Check that no old quest loses progress. Verify one keepsake and deposit per job, even when reopening the final screen. After all three, talk to Vurgo for the matching one of twelve debriefs. This conversation has no fourth journal or payout.

## Verification

From the Stardust-3 root run `lua5.3 MMOCoreORB/bin/scripts/screenplays/tests/bilbousa_vurgos_banquet_test.lua` and the existing city stories test. The new fixture uses real Lua conversations and journal code with simulated actors, performance flags, timer callbacks, inventory and movement. It covers the six orders and twelve outcome combinations with four histories. All three journals have seven ordinary objectives. The last two, two and three rows respectively are alternative endings, so final completed masks are 255, 383 and, for P7-R's own key, 639.

Deploy on a Hutta-enabled server. Keep the filtered server snapshot and current stardust_3_s quest catalog ahead of older copies. The client needs the current stardust_3_05 catalog and the three list, task and English string triplets from stardust_3_07. Restart with the updated scripts and test on a freshly launched client. No snapshot edits are part of this batch.
