local RaceTrack = require("screenplays.racetracks.racetrackengine")
local registerCircuit = require("screenplays.racetracks.mounted_circuit")

bilbousa_circuit_screenplay = RaceTrack:new {
	trackConfig = {
		className = "bilbousa_circuit_screenplay", planetName = "hutta", trackName = "HUTTARACE",
		badgeToAward = BDG_RACING_HUTTA, lootGroup = "bilbousa",
		badgeKey = "BDG_RACING_HUTTA", title = "Bilbousa", prefix = "Bilbousa",
		raceCoordinator = {template = "hutta_race_coordinator", x = 380, y = 627, z = 83, heading = 35},
		-- The coordinator is inside the finish radius. Start on confirmation, with gate one already marked.
		startAtDroid = true,
		startMessage = "Clock running! Mount up and ride northeast to the first checkpoint.",
		timeResolution = 2, waypointRadius = 20, expiryTime = 3600, resetTime = 22 * 3600 + 10 * 60,
		onGatePassed = function(p, gate, started, elapsed)
			if BilbousaHouseAlwaysWins and (gate == 1 or gate == 3 or gate == 4 or gate == 5) then
				BilbousaHouseAlwaysWins:recordGate(p, gate, started, elapsed)
			end
		end,
		waypoints = {
			{x = 1271, y = 1363, label = "1/4 - Northeast turn"},
			{x = -2, y = 1985, label = "2/4 - Northern turn"},
			{x = -563, y = 996, label = "3/4 - Western turn"},
			{x = -3, y = 643, label = "4/4 - Southern turn"},
			{x = 380, y = 627, label = "Finish - Race coordinator"},
		},
	},
}

bilbousa_circuit_convo_handler = conv_handler:new {}
registerCircuit(bilbousa_circuit_screenplay, bilbousa_circuit_convo_handler)
