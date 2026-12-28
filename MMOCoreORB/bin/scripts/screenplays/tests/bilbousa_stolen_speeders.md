# The stolen X-34

Three optional jobs share an investigation. Any character can start them in any order, including all at once. The final conversation recognizes each of the three decisions. The X-34 is a shared display prop. Repairs, recovery seals and evidence are per-character quest state. These scripts never remove a player's vehicle, change public scenery or grant a mount.

| Job | Start | Evidence and settlement |
| --- | --- | --- |
| Nine Crates Make Twelve | Ask Ulbenn at (-836, 1645) why Kett is short three. | Check the scale, recall crates 10 through 12, question the Nikto Pirate at Bay Six, settle with Ulbenn. The three choices pay 1,700 / 1,900 / 2,300 credits. |
| Some Assembly Required | Ask the Bay Six Scrapper at (-876, 1434) about the X-34. | Inspect the frame, pair the two 40-rated coils, fit them facing forward, start the original ignition and speak to Miri. Return, track or sell the speeder for 1,800 / 2,100 / 2,500 credits. |
| The Last Honest Droid | Speak to C4-L at (-756, 1706) in the starport plaza. | Stay the wipe, read the mirror image at the camera, look up BX-12 and seal the testimony bank. Choose sworn protection, courier employment or a simulated wipe for 1,600 / 1,900 / 2,200 credits. |

After all three handoffs, speak to C4-L again. Publish the evidence for 1,200 credits or take Vulo's payment of 1,800. The choice is saved as `BilbousaHonestDroid.disposition`. A player may leave and return before deciding. No fourth journal key is needed.

## Integration and verification

The existing Bilbousa city stories screenplay loads `quests/bilbousa_stolen_speeders.lua`. The city stories conversation must load before A Matter of Interest and Tin Finch. Ulbenn and the Scrapper retain those conversations. The Nikto Pirate is from the existing roster. C4-L, Miri and ten evidence objects spawn via Lua. No snapshot or C++ edits are required.

Run `lua5.3 MMOCoreORB/bin/scripts/screenplays/tests/bilbousa_city_stories_test.lua` from Stardust-3, plus the other Bilbousa screenplay tests. The new cases have 9, 9 and 8 journal rows, including the three alternative endings of each. The journal keys are `quest/bilbousa_nine_crates_make_twelve`, `quest/bilbousa_some_assembly_required` and `quest/bilbousa_the_last_honest_droid`.

For live checks, load the updated client _05 catalog, the _07 lists, tasks and strings and the matching _s server catalog. Keep the filtered server Hutta snapshot ahead of the full _06 copy. Enable Hutta and restart Core3. Check both existing NPC menu branches before and after completing their other quests, clearance and radial access from both sides of the X-34, recovery of incomplete jobs after a relog, simultaneous use of the same crate by two players, and single payment after returning to C4-L.
