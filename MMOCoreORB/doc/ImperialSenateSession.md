# Imperial Senate sessions

The Senate meets in chamber cell 2 of Coruscant's Imperial Senate building (1493100288). Each planetary day, the cast assembles at 12:00 local time. Sessions continue with an empty chamber. The first agenda stages the trade-tax vote, the military appropriations debate, the Emperor's intervention and the unanimous military vote.

## Running a session

Enable god mode and use the terminal on the Emperor's central plinth, within three metres of the desk. Choose **Choose Senate session**, select an agenda by title and press **Start**. For a quick run, use **Choose accelerated rehearsal**. The desk also offers session status, stop, reset and debug logging. The entrance gallery terminal provides transport to the plinth for privileged characters. Status reports the agenda, current phase and time to the next scheduled opening. A rehearsal shortens dialogue and pauses to one tenth. The lift retains its motion timing. Stop and reset immediately dismiss the event cast. The scheduled opening remains armed. A second start during an active session reports that the Senate is already in session.

## Scheduling and cast

Edit `bin/scripts/screenplays/cities/imperial_senate_session.lua`. The controller's `startHour` and `startMinute` use the same planetary clock as the client. Core3 supplies zone elapsed time and the day length from the loaded terrain. On the current Coruscant terrain a cycle lasts 10,620 real seconds, starting at 06:00 local. Noon falls 2,655 seconds into each cycle. The controller schedules a single wake-up for the next opening. Restarting during a session dismisses transient actors. The scheduler follows the restarted zone's clock.

The first session occupies 11 pods (seven planetary senators and four speaking delegates). The chair and announcer bring the opening cast to 13. The royal party brings the peak to 16. The separate `backgroundSeats` list starts empty. Add unused tier/bay positions in small batches between client FPS measurements. The controller reserves three royal-party positions and caps the total event cast at 85.

Placement is building-local. Named delegates use the floor positions of the chamber's delegation pods. The chair and royal party use the existing central plinth. Palpatine and the escort emerge and withdraw through the lift; the existing dais has a fixed surface. The vizier, delegates, announcer, guards and Emperor use five session-only, noncombat mobile templates in `bin/scripts/mobile/townsperson/senate_session_cast.lua`. Mas Amedda has a dedicated male Chagrian appearance with ceremonial robes and a staff. Out-of-session chamber activity excludes this cast. The permanent exterior staff belong to the grounds screenplay.

## Editing the programme

The initial agenda is `bin/scripts/screenplays/cities/senate_agenda_revenue_and_defense.lua`. Each speech entry gives the role and spoken text. Direction entries control phases, gestures, reactions, timed pauses, votes and appearances. Use `aside` for a local whisper. Formal speech uses spatial shout with the chamber-only recipient filter. Voting uses a terminal sound and gavel strikes use a short interface click. Both sound cues target spectators in the chamber.

Set reading speed, minimum line duration and voting time on the controller. To add an agenda, register a new key in `SenateAgendas` with its title, opening roles and ordered cues. Include the file before the controller in `bin/scripts/screenplays/screenplays.lua`, and add the key to the controller's `agendas` list. Scheduled sessions rotate by planetary cycle. For a session without Palpatine, omit the escort, arrival, yield, Emperor dialogue and departure cues. Add new speaking roles to the controller's cast table. The session token and step number invalidate callbacks from prior performances.

Deploy the updated mobile and screenplay files together with a rebuilt Core3 server. For the first live rehearsal, observe from the plinth, a far delegation pod and the concourse. Check the named speaker, scope of speech and sound, lift motion and empty chamber after adjournment.

## Files in this change

- `src/terrain/ProceduralTerrainAppearance.h`
- `src/server/zone/managers/director/DirectorManager.h`
- `src/server/zone/managers/director/DirectorManager.cpp`
- `src/server/chat/ChatManager.idl`
- `src/server/chat/ChatManagerImplementation.cpp`
- `bin/scripts/screenplays/cities/senate_agenda_revenue_and_defense.lua`
- `bin/scripts/screenplays/cities/imperial_senate_session.lua`
- `bin/scripts/mobile/townsperson/senate_session_cast.lua`
- `bin/scripts/mobile/serverobjects.lua`
- `bin/scripts/screenplays/screenplays.lua`
- `bin/scripts/screenplays/cities/senate_plinth_terminal.lua`
- `doc/ImperialSenateSession.md`

## Verification

The Lua fixture ran the supplied 106 spoken lines in order with zero spectators. The first agenda took 10 minutes 53 seconds at normal speed. It exercised both session speeds, selecting a second test agenda, leaving the terminal, loss of god mode, conflicting starts, spawn failures, stopping and resetting during the royal entrance, and rescheduling the next noon. Live chamber sound, lift movement and client FPS require an in-game rehearsal after rebuilding Core3.
