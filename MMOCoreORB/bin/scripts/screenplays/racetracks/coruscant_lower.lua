local RaceTrack = require("screenplays.racetracks.racetrackengine")
local registerCircuit = require("screenplays.racetracks.mounted_circuit")

-- The existing mounted patrol and grandstand are owned by CoruscantEntertainmentScreenPlay.
coruscant_racetrack_screenplay = RaceTrack:new {
	trackConfig = {
		className = "coruscant_racetrack_screenplay", planetName = "coruscant", trackName = "CORURACE",
		badgeToAward = BDG_RACING_CORUSCANT, lootGroup = "coruscant_lower",
		badgeKey = "BDG_RACING_CORUSCANT", title = "Level 1312", prefix = "1312", deckHeight = 0,
		-- Market side of the gap between the red and green arches.
		raceCoordinator = {template = "coruscant_race_coordinator", x = -5749, z = 0, y = -5039, heading = 0},
		startLabel = "Start - Green arch",
		startMessage = "Clock running! East to the first turn, then keep left.",
		mountMessage = "Ride a vehicle through the start. Move clear of the green arch first, then cross it heading east.",
		timeResolution = 2, waypointRadius = 10, expiryTime = 3600, resetTime = 22 * 3600 + 10 * 60,
		-- Start and finish share the fifth gate. Coordinates are world X/Y at deck height zero.
		waypoints = {
			{x = -5660, y = -5050, label = "1/4 - Southeast turn"},
			{x = -5660, y = -4746, label = "2/4 - Northeast turn"},
			{x = -5866, y = -4745, label = "3/4 - Northwest turn"},
			{x = -5866, y = -5050, label = "4/4 - Southwest turn"},
			{x = -5734, y = -5050, label = "Finish - Green arch"},
		},
	},
}

coruscant_racetrack_convo_handler = conv_handler:new {}
registerCircuit(coruscant_racetrack_screenplay, coruscant_racetrack_convo_handler)
