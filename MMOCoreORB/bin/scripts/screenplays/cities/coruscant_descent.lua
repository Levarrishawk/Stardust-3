-- The Descent. A single numbered run owns the seven main buildings, five optional branches and their shared roster.
-- Only QA instance 01 is installed. Add matching city, Undercroft, Warrens, Ossuary, Refuge and Great Nest roots with future distribution copies.
CoruscantDescent = ScreenPlay:new {
    screenplayName = "CoruscantDescent",
    copies = { 1493990500 },
    cities = { [1493990500] = 1494000500 },
    depths = { [1493990500] = 1494010500 },
    warrens = { [1493990500] = 1494020500 },
    ossuaries = { [1493990500] = 1494030500 },
    refuges = { [1493990500] = 1494040500 },
    nests = { [1493990500] = 1494050500 },
    skies = { [1493990500] = 1494060500 },
    districts = { [1493990500] = 1494070500 },
    transits = { [1493990500] = 1494080500 },
    markets = { [1493990500] = 1494090500 },
    hoist = 1493973222,
    capacity = 8,
    idleSeconds = 15 * 60,
    maxSeconds = 4 * 60 * 60,
}
registerScreenPlay("CoruscantDescent", true)

local D = CoruscantDescent
local zone = "coruscant"
local rooms = {"landing", "pump_hall", "west_intake", "east_intake", "relay"}
local cityRooms = {"freight_lobby", "viaduct", "flat_07", "exchange", "lower_platform"}
local lower = {}
for _, room in ipairs(cityRooms) do
    lower[room] = true
    rooms[#rooms + 1] = room
end
local depthRooms = {"line_684", "overlook", "salvage_hide", "tuning_hall", "drain_lock"}
local deep = {}
for _, room in ipairs(depthRooms) do
    deep[room] = true
    rooms[#rooms + 1] = room
end
local drainRooms = {"south_cage", "collector", "quiet_bend", "east_siphon", "settling_chamber", "spillway", "outfall"}
local drain = {}
for _, room in ipairs(drainRooms) do
    drain[room] = true
    rooms[#rooms + 1] = room
end
local stoneRooms = {"upper_seal", "aqueduct", "south_pier", "old_sounding", "last_cage"}
local stone = {}
for _, room in ipairs(stoneRooms) do
    stone[room] = true
    rooms[#rooms + 1] = room
end
local refugeRooms = {"refuge_cage", "air_trunk", "coach_home", "return_fans", "deep_lock",
    "blind_spur", "rust_gallery", "chain_viaduct", "silent_station", "buried_avenue", "broken_aqueduct", "seal_walk", "buried_shrine", "shrine_heart"}
local refugeCells = {}
for _, room in ipairs(refugeRooms) do
    refugeCells[room] = true
    rooms[#rooms + 1] = room
end
local nestRooms = {"nest_lock", "call_throat", "lost_station", "great_cistern"}
local nestCells = {}
for _, room in ipairs(nestRooms) do
    nestCells[room] = true
    rooms[#rooms + 1] = room
end
-- Freestanding stock props only. Navigation uses a consistent lift panel throughout the descent.
local panels = {
    recorder = "object/tangible/furniture/imperial/data_terminal_s1.iff",
    machinery = "object/tangible/furniture/imperial/data_terminal_s2.iff",
    archive = "object/tangible/furniture/imperial/data_terminal_s3.iff",
    console = "object/tangible/furniture/all/frn_all_command_console.iff",
    reader = "object/tangible/furniture/all/frn_all_data_terminal_free_s1.iff",
    lift = "object/tangible/furniture/all/frn_all_data_terminal_free_s2.iff",
    projector = "object/tangible/furniture/all/frn_all_technical_console_s02.iff",
    directory = "object/tangible/furniture/all/frn_all_technical_console_s01.iff",
}
local nest = "object/tangible/item/som/lava_beetle_nest.iff"
-- Named cell, x, height, y, degrees, template, target name, radial.
local entrance = {"hoist", 0, 2.36, 20.06, 0, panels.lift, "Deep Service Hoist", "Choose descent instance"}
local controls = {
    {"landing", 0, .035, 47.87, 180, panels.lift, "Surface Hoist", "Return to the Sump"},
    {"west_intake", -35, .035, -5, 0, nest, "Western Cthon Nest", "Destroy nest"},
    {"east_intake", 35, .035, -5, 0, nest, "Eastern Cthon Nest", "Destroy nest"},
    {"relay", 0, .035, -48.31, 0, panels.console, "Freight Lift Relay", "Restore freight power"},
    {"relay", 6.68, .035, -48.25, 0, panels.lift, "Emergency Hoist", "Return to the Sump"},
    {"freight_lobby", 0, .035, 75.76, 180, panels.lift, "Freight Lift", "Return to Level 3286"},
    {"flat_07", -26.19, .035, 19, 90, panels.recorder, "Apartment 07 - Message Unit", "Play last message"},
    {"exchange", 0, .035, -68.77, 0, panels.archive, "Transit Archive", "Trace the unscheduled ascents"},
    {"lower_platform", 0, .035, -96.7, 0, nest, "Cthon Transit Nest", "Clear the lift shaft"},
    {"lower_platform", 0, .035, -102.36, 0, panels.console, "Lower Line Control", "Recover the destination log"},
    {"line_684", 0, .035, 65.75, 180, panels.lift, "Lower Line Lift", "Return to Level 2117"},
    {"overlook", -3, .035, 31.63, 0, panels.reader, "Survey Pickup", "Record the vibrations"},
    {"salvage_hide", 67.46, .035, 37, 270, panels.recorder, "Salvager's Recorder", "Play the last entry"},
    {"tuning_hall", -64.41, .035, 14, 90, panels.archive, "Acoustic Repeater", "Isolate the incoming signal"},
    {"drain_lock", -63, .035, -43.54, 0, panels.machinery, "South Drain Interlock", "Trace the incoming signal"},
    {"south_cage", 0, .035, 76.38, 180, panels.lift, "South Drain Lift", "Return to Level 684"},
    {"collector", 2.8, .035, 28, 180, panels.reader, "Flood Survey Unit", "Trace the twin cables"},
    {"quiet_bend", -32.45, .035, 22, 90, panels.recorder, "Abandoned Field Recorder", "Listen to the hollow"},
    {"east_siphon", 48.46, .035, 26, 270, panels.machinery, "East Caller", "Disconnect the east caller"},
    {"spillway", 25.67, .035, -52, 270, panels.machinery, "South Caller", "Disconnect the south caller"},
    {"outfall", 20, .035, -77.36, 0, panels.console, "Outfall Control", "Recover the transmission"},
    {"upper_seal", 0, .035, 86.9, 180, panels.lift, "Aqueduct Lift", "Return to Level 117"},
    {"south_pier", -0.65, .035, -106.2, 0, panels.machinery, "Broken Survey Line", "Reconnect the cable"},
    {"old_sounding", -36.95, .035, -89, 90, panels.recorder, "Sounding Recorder", "Play the last recording"},
    {"last_cage", 0, .035, -130.92, 0, panels.console, "Last Cage Control", "Read the destination register"},
    {"refuge_cage", 0, .035, 59.16, 180, panels.lift, "Last Cage", "Return to Level 27"},
    {"air_trunk", -0.77, .035, 1.22, 0, panels.recorder, "Coach Intercom", "Call the coach"},
    {"return_fans", 51.59, .035, 5.5, 270, panels.machinery, "Return Fan Control", "Restore the air supply"},
    {"air_trunk", 10.74, .035, 1.15, 0, panels.reader, "Old Fare Box", "Replay the last stop"},
    {"deep_lock", -55.18, .035, 5.5, 90, panels.machinery, "Deep Lock", "Open the channel to Level 4"},
    {"nest_lock", 0, .035, 63, 180, panels.lift, "Cistern Lift", "Return to Level 5"},
    {"call_throat", 0, .035, 11, 0, panels.archive, "Freight Relay", "Trace the transmission"},
    {"lost_station", 32, .035, 25, 270, panels.recorder, "Recording Station", "Monitor the dry gallery"},
    {"great_cistern", 3, .035, -25, 0, panels.console, "The Caller", "Listen to the woman"},
}
local guards = {
    {"pump_hall", "crsc_sump_cthon", 1, 17, 0, "Cthon Forager"},
    {"pump_hall", "crsc_sump_cthon", -11, 9, 60, "Cthon Stalker"},
    {"pump_hall", "crsc_sump_cthon", 11, -9, -60, "Cthon Stalker"},
    {"west_intake", "crsc_sump_cthon", -35, 4, 90, "Cthon Nest Guard"},
    {"west_intake", "crsc_sump_cthon", -32, -8, 0, "Cthon Broodling"},
    {"west_intake", "crsc_sump_cthon", -37, -13, 0, "Cthon Nest Guard"},
    {"east_intake", "crsc_sump_cthon", 35, 4, -90, "Cthon Nest Guard"},
    {"east_intake", "crsc_sump_cthon", 32, -8, 0, "Cthon Broodling"},
    {"east_intake", "crsc_sump_cthon", 37, -13, 0, "Cthon Nest Guard"},
    {"relay", "crsc_line_boss_intake", 0, -43, 0, "The Intake Matriarch"},
    {"relay", "crsc_sump_cthon", 12, -41, -78, "Cthon Stalker"},
    {"relay", "crsc_sump_cthon", -12, -41, 78, "Cthon Stalker"},
    {"viaduct", "crsc_sump_cthon", 4, -13, 0, "Cthon Scout"},
    {"viaduct", "crsc_sump_cthon", -1, -22, 27, "Cthon Scout"},
    {"viaduct", "crsc_sump_cthon", 6, -35, -8, "Cthon Scout"},
    {"exchange", "crsc_sump_cthon", -10, -69, 53, "Cthon Prowler"},
    {"exchange", "crsc_sump_cthon", 9, -65, -66, "Cthon Prowler"},
    {"exchange", "crsc_sump_brute", 0.8, -64, 0, "Cthon Linebreaker"},
    {"lower_platform", "crsc_line_boss_brood", 0, -92, 0, "The Shaft Broodmother"},
    {"lower_platform", "crsc_sump_cthon", -12, -93, 58, "Cthon Nest Guard"},
    {"lower_platform", "crsc_sump_cthon", -3, -98, 0, "Cthon Broodling"},
    {"lower_platform", "crsc_sump_cthon", 12, -93, -58, "Cthon Nest Guard"},
    {"lower_platform", "crsc_sump_cthon", 3, -98, 0, "Cthon Broodling"},
    {"tuning_hall", "crsc_sump_fault", -61.1, 26, 80, "Shorted Relay Tender"},
    {"tuning_hall", "crsc_line_boss_relay", -56.1, 11, 9, "RT-9, the Last Line Tender"},
    {"tuning_hall", "crsc_sump_fault", -62, 1.5, 18, "Shorted Relay Tender"},
    {"east_siphon", "crsc_sump_cthon", 25, 25, -90, "Agitated Cthon"},
    {"east_siphon", "crsc_sump_cthon", 35, 28, -90, "Agitated Cthon"},
    {"east_siphon", "crsc_sump_cthon", 44, 24.6, -90, "Agitated Cthon"},
    {"spillway", "crsc_sump_cthon", 21, -26, 0, "Cthon Tunnel Guard"},
    {"spillway", "crsc_sump_cthon", 17, -34, 0, "Cthon Tunnel Guard"},
    {"spillway", "crsc_sump_cthon", 22, -42, 0, "Cthon Tunnel Guard"},
    {"spillway", "crsc_sump_cthon", 16, -50, 0, "Cthon Tunnel Guard"},
    {"spillway", "crsc_line_boss_den", 21, -51, 0, "The Spillway Howler"},
    -- Protected witnesses on the dry shelf. They are never checked by guarded().
    {"quiet_bend", "crsc_descent_traveler", -44.52, 26.24, 108, "a sheltering Cthon", .525, CROUCHED},
    {"quiet_bend", "crsc_descent_straggler", -43.53, 25.79, -6, "a sleeping Cthon youngling", .525, PRONE},
    {"south_pier", "crsc_sump_cthon", -3, -81, 12, "Cthon Echo Hunter"},
    {"south_pier", "crsc_sump_cthon", 3, -89, -36, "Cthon Echo Hunter"},
    {"south_pier", "crsc_sump_cthon", -2, -97, 38, "Cthon Echo Hunter"},
    {"south_pier", "crsc_line_boss_pier", -2.42, -104, 11, "The Blind Listener"},
    -- Passive occupants share the run cleanup list. The coach stays sheltered from the outer walks.
    {"coach_home", "crsc_refuge_keeper", -3.13, -1.03, 4, "Veya, keeper of the last coach"},
    {"coach_home", "crsc_refuge_fitter", -6.57, -3.34, 88, "Noll, air fitter"},
    {"coach_home", "crsc_refuge_child", -3.14, -3.55, -89, "Iri"},
    {"coach_home", "crsc_refuge_unit", -5.98, -1.16, 23, "Pell, a patched astromech"},
    -- The brood on the terraces stays protected during the fight.
    {"call_throat", "crsc_sump_cthon", -3, 36, 15, "Cthon Caller Guard"},
    {"call_throat", "crsc_sump_cthon", 4, 31, -27, "Cthon Caller Guard"},
    {"call_throat", "crsc_sump_cthon", -4, 21, 18, "Cthon Caller Guard"},
    {"call_throat", "crsc_sump_brute", 2, 16, -12, "Cthon Den Warden"},
    {"call_throat", "crsc_sump_cthon", -1, 14, 9, "Cthon Caller Guard"},
    {"great_cistern", "crsc_nest_exile", -1.22, -33.35, 42, "Sela Taris, a fallen Jedi", 0.655, POSTURESITTING},
    {"great_cistern", "crsc_nest_protector", -3.62, -35.89, 20, "Guardian of the Great Nest", 0.655, CROUCHED},
    {"great_cistern", "crsc_descent_straggler", 0.04, -33.02, -84, "a sleeping Cthon infant", 0.655, PRONE},
    {"great_cistern", "crsc_descent_traveler", -12.52, -34, 36, "a resting Cthon", 0.655, CROUCHED},
    {"great_cistern", "crsc_descent_straggler", -11.28, -33.54, -109, "a sleeping Cthon pup", 0.655, PRONE},
    {"great_cistern", "crsc_descent_traveler", 8.48, -35, 63, "a resting Cthon", 0.655, CROUCHED},
    {"great_cistern", "crsc_descent_traveler", 20.48, -33, 90, "a resting Cthon", 0.655, CROUCHED},
    {"great_cistern", "crsc_descent_straggler", 21.72, -32.54, -109, "a sleeping Cthon pup", 0.655, PRONE},
    {"great_cistern", "crsc_descent_traveler", -20.52, -36, 117, "a resting Cthon", 0.655, CROUCHED},
    {"great_cistern", "crsc_descent_traveler", -16.52, -46, 144, "a resting Cthon", 1.455, CROUCHED},
    {"great_cistern", "crsc_descent_straggler", -15.28, -45.54, -109, "a sleeping Cthon pup", 1.455, PRONE},
    {"great_cistern", "crsc_descent_traveler", 14.48, -46, 171, "a resting Cthon", 1.455, CROUCHED},
    {"great_cistern", "crsc_descent_traveler", 20.48, -46, 198, "a resting Cthon", 1.455, CROUCHED},
    {"great_cistern", "crsc_descent_straggler", 21.72, -45.54, -109, "a sleeping Cthon pup", 1.455, PRONE},
    {"great_cistern", "crsc_descent_traveler", -21.52, -58, 225, "a resting Cthon", 2.765, CROUCHED},
    {"great_cistern", "crsc_descent_traveler", -6.52, -58, 252, "a resting Cthon", 2.765, CROUCHED},
    {"great_cistern", "crsc_descent_straggler", -5.28, -57.54, -109, "a sleeping Cthon pup", 2.765, PRONE},
    {"great_cistern", "crsc_descent_traveler", 2.48, -56, 279, "a resting Cthon", 2.765, CROUCHED},
    {"great_cistern", "crsc_descent_traveler", 13.48, -60, 306, "a resting Cthon", 2.765, CROUCHED},
    {"great_cistern", "crsc_descent_straggler", 14.72, -59.54, -109, "a sleeping Cthon pup", 2.765, PRONE},
    -- 3286. Scouts among the pumps, then separate packs at both intakes and the relay flanks.
    {"pump_hall", "crsc_sump_cthon", -3, 21, 0, "Cthon Forager"},
    {"pump_hall", "crsc_sump_cthon", 7.75, 18, 23, "Cthon Forager"},
    {"pump_hall", "crsc_sump_cthon", -14, 6, -18, "Cthon Forager"},
    {"pump_hall", "crsc_sump_cthon", 11.5, 4.25, 8, "Cthon Forager"},
    {"pump_hall", "crsc_sump_cthon", -3, -15, -27, "Cthon Forager"},
    {"pump_hall", "crsc_sump_brute", 2, -18, 14, "Cthon Pump Brute"},
    {"pump_hall", "crsc_sump_cthon", 7.75, -16, 0, "Cthon Forager"},
    {"west_intake", "crsc_sump_cthon", -30, 8, 50, "Cthon Nest Guard"},
    {"west_intake", "crsc_sump_cthon", -39, 7.25, 73, "Cthon Nest Guard"},
    {"west_intake", "crsc_sump_cthon", -34, -19, 32, "Cthon Nest Guard"},
    {"west_intake", "crsc_sump_brute", -38.5, -23, 58, "Cthon Intake Brute"},
    {"relay", "crsc_sump_cthon", -27.25, -38, 55, "Cthon Relay Guard"},
    {"relay", "crsc_sump_cthon", -32, -44, 78, "Cthon Relay Guard"},
    {"relay", "crsc_sump_cthon", -19, -43, 37, "Cthon Relay Guard"},
    {"east_intake", "crsc_sump_cthon", 30, 8, -50, "Cthon Nest Guard"},
    {"east_intake", "crsc_sump_cthon", 38.75, 7, -27, "Cthon Nest Guard"},
    {"east_intake", "crsc_sump_cthon", 34, -19, -68, "Cthon Nest Guard"},
    {"east_intake", "crsc_sump_brute", 38.5, -23, -42, "Cthon Intake Brute"},
    {"relay", "crsc_sump_cthon", 27.25, -38, -55, "Cthon Relay Guard"},
    {"relay", "crsc_sump_cthon", 32, -44, -32, "Cthon Relay Guard"},
    {"relay", "crsc_sump_cthon", 19, -43, -73, "Cthon Relay Guard"},
    -- 2117. Broken tramway, archive entrance and both ends of the platform.
    {"viaduct", "crsc_sump_cthon", -2, 37, 0, "Cthon Track Hunter"},
    {"viaduct", "crsc_sump_cthon", 4, 34, 23, "Cthon Track Hunter"},
    {"viaduct", "crsc_sump_cthon", 7, 39, -18, "Cthon Track Hunter"},
    {"viaduct", "crsc_sump_cthon", -3, 13, 8, "Cthon Track Hunter"},
    {"viaduct", "crsc_sump_brute", 3, 9, -27, "Cthon Line Brute"},
    {"viaduct", "crsc_sump_cthon", 6, 14, 14, "Cthon Track Hunter"},
    {"viaduct", "crsc_sump_cthon", -4, -9, 0, "Cthon Track Hunter"},
    {"viaduct", "crsc_sump_cthon", 6, -24, 23, "Cthon Track Hunter"},
    {"viaduct", "crsc_sump_cthon", -2, -37, -18, "Cthon Track Hunter"},
    {"viaduct", "crsc_sump_cthon", 4, -46, 8, "Cthon Track Hunter"},
    {"viaduct", "crsc_sump_cthon", 6.5, -43.75, -27, "Cthon Track Hunter"},
    {"exchange", "crsc_sump_cthon", -16, -62, 0, "Cthon Prowler"},
    {"exchange", "crsc_sump_cthon", -15, -72, 23, "Cthon Prowler"},
    {"exchange", "crsc_sump_cthon", -9, -74, -18, "Cthon Prowler"},
    {"exchange", "crsc_sump_cthon", 7, -73, 8, "Cthon Prowler"},
    {"exchange", "crsc_sump_brute", 14, -70, -27, "Cthon Line Brute"},
    {"exchange", "crsc_sump_cthon", 13, -61, 14, "Cthon Prowler"},
    {"lower_platform", "crsc_sump_cthon", -16, -88, 0, "Cthon Nest Guard"},
    {"lower_platform", "crsc_sump_cthon", -8, -89, 23, "Cthon Nest Guard"},
    {"lower_platform", "crsc_sump_cthon", 6, -87, -18, "Cthon Nest Guard"},
    {"lower_platform", "crsc_sump_cthon", 14, -87, 8, "Cthon Nest Guard"},
    {"lower_platform", "crsc_sump_cthon", -10, -99, -27, "Cthon Nest Guard"},
    {"lower_platform", "crsc_sump_cthon", 11, -98, 14, "Cthon Nest Guard"},
    -- 684. Stay on the survey ledge, clear of the migrating column on the sloped roof.
    {"overlook", "crsc_sump_cthon", -18, 35, 90, "Cthon Ledge Hunter"},
    {"overlook", "crsc_sump_cthon", -22, 41, 113, "Cthon Ledge Hunter"},
    {"overlook", "crsc_sump_cthon", -26, 36, 72, "Cthon Ledge Hunter"},
    {"overlook", "crsc_sump_brute", -37, 35, 98, "Cthon Ledge Brute"},
    {"overlook", "crsc_sump_cthon", -40, 41, 63, "Cthon Ledge Hunter"},
    {"overlook", "crsc_sump_cthon", 18.25, 36, -90, "Cthon Ledge Hunter"},
    {"overlook", "crsc_sump_cthon", 22, 41, -67, "Cthon Ledge Hunter"},
    {"overlook", "crsc_sump_cthon", 26, 36, -108, "Cthon Ledge Hunter"},
    {"overlook", "crsc_sump_brute", 37, 35, -82, "Cthon Ledge Brute"},
    {"overlook", "crsc_sump_cthon", 40, 41, -117, "Cthon Ledge Hunter"},
    {"tuning_hall", "crsc_sump_fault", -53, 36, 45, "Shorted Relay Tender"},
    {"tuning_hall", "crsc_sump_fault", -60, 38, 68, "Shorted Relay Tender"},
    {"tuning_hall", "crsc_sump_fault", -64.5, 29, 27, "Shorted Relay Tender"},
    {"tuning_hall", "crsc_sump_fault", -69, 20.5, 53, "Shorted Relay Tender"},
    {"tuning_hall", "crsc_sump_fault", -56, 21, 18, "Shorted Relay Tender"},
    {"tuning_hall", "crsc_sump_fault", -67, 7, 59, "Shorted Relay Tender"},
    {"tuning_hall", "crsc_sump_fault", -56, -5, 45, "Shorted Relay Tender"},
    {"tuning_hall", "crsc_sump_fault", -66, -9, 68, "Shorted Relay Tender"},
    {"drain_lock", "crsc_sump_cthon", -58, -21, 0, "Cthon Drain Hunter"},
    {"drain_lock", "crsc_sump_cthon", -68, -20, 23, "Cthon Drain Hunter"},
    {"drain_lock", "crsc_sump_brute", -63, -24, -18, "Cthon Drain Brute"},
    {"drain_lock", "crsc_sump_cthon", -56.75, -25, 8, "Cthon Drain Hunter"},
    -- 117. Two collector packs and a den in the settling chamber. Leave the dry shelf alone.
    {"collector", "crsc_sump_cthon", -3, 47, 0, "Cthon Wader"},
    {"collector", "crsc_sump_cthon", 2.75, 45, 23, "Cthon Wader"},
    {"collector", "crsc_sump_cthon", 0, 41, -18, "Cthon Wader"},
    {"collector", "crsc_sump_cthon", -4, 21.5, 8, "Cthon Wader"},
    {"collector", "crsc_sump_brute", 1.75, 18, -27, "Cthon Sluice Brute"},
    {"collector", "crsc_sump_cthon", -1, 14, 14, "Cthon Wader"},
    {"east_siphon", "crsc_sump_cthon", 17, 23, -90, "Agitated Cthon"},
    {"east_siphon", "crsc_sump_cthon", 20, 27.75, -67, "Agitated Cthon"},
    {"east_siphon", "crsc_sump_cthon", 32, 24.25, -108, "Agitated Cthon"},
    {"east_siphon", "crsc_sump_brute", 39, 29, -82, "Cthon Siphon Brute"},
    {"settling_chamber", "crsc_sump_cthon", -1.5, 1.5, -60, "Cthon Wader"},
    {"settling_chamber", "crsc_sump_cthon", 2, -4, -37, "Cthon Wader"},
    {"settling_chamber", "crsc_sump_brute", 9, 2, -78, "Cthon Sluice Brute"},
    {"settling_chamber", "crsc_sump_cthon", 15, -5.25, -52, "Cthon Wader"},
    {"settling_chamber", "crsc_sump_cthon", 20.25, 0, -87, "Cthon Wader"},
    {"settling_chamber", "crsc_sump_cthon", 24, -5, -46, "Cthon Wader"},
    {"spillway", "crsc_sump_cthon", 17, -18, 0, "Cthon Tunnel Guard"},
    {"spillway", "crsc_sump_cthon", 23, -19, 23, "Cthon Tunnel Guard"},
    {"spillway", "crsc_sump_cthon", 16, -28, -18, "Cthon Tunnel Guard"},
    {"spillway", "crsc_sump_cthon", 23, -36, 8, "Cthon Tunnel Guard"},
    {"spillway", "crsc_sump_cthon", 17.25, -43, -27, "Cthon Tunnel Guard"},
    -- 27. Separated hunting parties along the curved spine, with a brute on the wide crown.
    {"aqueduct", "crsc_sump_cthon", 2.68, 48, 0, "Cthon Echo Hunter"},
    {"aqueduct", "crsc_sump_cthon", 4.21, 43, 23, "Cthon Echo Hunter"},
    {"aqueduct", "crsc_sump_cthon", 5.87, 38, -18, "Cthon Echo Hunter"},
    {"aqueduct", "crsc_sump_cthon", 10.34, 24, 8, "Cthon Echo Hunter"},
    {"aqueduct", "crsc_sump_cthon", 11.64, 19, -27, "Cthon Echo Hunter"},
    {"aqueduct", "crsc_sump_cthon", 12.69, 14, 14, "Cthon Echo Hunter"},
    {"aqueduct", "crsc_sump_cthon", 13.89, 4, 0, "Cthon Echo Hunter"},
    {"aqueduct", "crsc_sump_brute", 14, 0, 23, "Cthon Arch Brute"},
    {"aqueduct", "crsc_sump_cthon", 13.83, -5, -18, "Cthon Echo Hunter"},
    {"aqueduct", "crsc_sump_cthon", 10.89, -22, 8, "Cthon Echo Hunter"},
    {"aqueduct", "crsc_sump_cthon", 9.46, -27, -27, "Cthon Echo Hunter"},
    {"aqueduct", "crsc_sump_cthon", 7.88, -32, 14, "Cthon Echo Hunter"},
    {"aqueduct", "crsc_sump_cthon", 2.97, -47, 0, "Cthon Echo Hunter"},
    {"aqueduct", "crsc_sump_cthon", 1.62, -52, 23, "Cthon Echo Hunter"},
    {"aqueduct", "crsc_sump_cthon", 0.6, -57, -18, "Cthon Echo Hunter"},
    {"south_pier", "crsc_sump_cthon", -8, -77.25, 0, "Cthon Echo Hunter"},
    {"south_pier", "crsc_sump_cthon", 6, -78, 23, "Cthon Echo Hunter"},
    {"south_pier", "crsc_sump_cthon", -10, -87.25, -18, "Cthon Echo Hunter"},
    {"south_pier", "crsc_sump_brute", 9, -87.5, 8, "Cthon Pier Brute"},
    {"south_pier", "crsc_sump_cthon", -8, -97.25, -27, "Cthon Echo Hunter"},
    {"south_pier", "crsc_sump_cthon", 5.25, -94, 14, "Cthon Echo Hunter"},
    {"south_pier", "crsc_sump_cthon", 7.25, -100.75, 0, "Cthon Echo Hunter"},
    -- 5. Only the remote catwalks and fan machinery. Keep the coach, intercom and arrival clear.
    {"air_trunk", "crsc_sump_cthon", -22, 5.5, 90, "Cthon Vent Creeper"},
    {"air_trunk", "crsc_sump_cthon", -26, 6.2, 113, "Cthon Vent Creeper"},
    {"air_trunk", "crsc_sump_cthon", -31, 4.8, 72, "Cthon Vent Creeper"},
    {"air_trunk", "crsc_sump_cthon", 22, 5.5, -90, "Cthon Vent Creeper"},
    {"air_trunk", "crsc_sump_cthon", 26, 6.2, -67, "Cthon Vent Creeper"},
    {"air_trunk", "crsc_sump_cthon", 31, 4.8, -108, "Cthon Vent Creeper"},
    {"return_fans", "crsc_sump_cthon", 41, 8, -90, "Cthon Vent Creeper"},
    {"return_fans", "crsc_sump_brute", 45, 4, -67, "Cthon Fan Brute"},
    {"return_fans", "crsc_sump_cthon", 49.25, 8.75, -108, "Cthon Vent Creeper"},
    {"return_fans", "crsc_sump_cthon", 42, 2.75, -82, "Cthon Vent Creeper"},
    -- 4. Relay sentries and two flanking groups below the terraces. Leave the sleeping brood untouched.
    {"call_throat", "crsc_sump_cthon", -8, 34, 0, "Cthon Caller Guard"},
    {"call_throat", "crsc_sump_cthon", 9, 36, 23, "Cthon Caller Guard"},
    {"call_throat", "crsc_sump_cthon", -9, 26, -18, "Cthon Caller Guard"},
    {"call_throat", "crsc_sump_cthon", 7, 25, 8, "Cthon Caller Guard"},
    {"call_throat", "crsc_sump_brute", 9.25, 16.5, -27, "Cthon Throat Brute"},
    {"call_throat", "crsc_sump_cthon", -7, 13, 14, "Cthon Caller Guard"},
    {"great_cistern", "crsc_sump_cthon", -9, -3, 48, "Cthon Brood Sentinel"},
    {"great_cistern", "crsc_sump_cthon", -15, -5, 71, "Cthon Brood Sentinel"},
    {"great_cistern", "crsc_sump_brute", -12, -9, 30, "Cthon Nest Brute"},
    {"great_cistern", "crsc_sump_cthon", -24, -13, 56, "Cthon Brood Sentinel"},
    {"great_cistern", "crsc_sump_cthon", -21, -18, 21, "Cthon Brood Sentinel"},
    {"great_cistern", "crsc_sump_cthon", -16, -18, 62, "Cthon Brood Sentinel"},
    {"great_cistern", "crsc_sump_cthon", -9, -21, 48, "Cthon Brood Sentinel"},
    {"great_cistern", "crsc_sump_cthon", -5, -17, 71, "Cthon Brood Sentinel"},
    {"great_cistern", "crsc_sump_cthon", 9, -3, -48, "Cthon Brood Sentinel"},
    {"great_cistern", "crsc_sump_cthon", 15, -5, -25, "Cthon Brood Sentinel"},
    {"great_cistern", "crsc_sump_brute", 12, -9, -66, "Cthon Nest Brute"},
    {"great_cistern", "crsc_sump_cthon", 24, -13, -40, "Cthon Brood Sentinel"},
    {"great_cistern", "crsc_sump_cthon", 21, -18, -75, "Cthon Brood Sentinel"},
    {"great_cistern", "crsc_sump_cthon", 16, -18, -34, "Cthon Brood Sentinel"},
    {"great_cistern", "crsc_sump_cthon", 9, -21, -48, "Cthon Brood Sentinel"},
    {"great_cistern", "crsc_sump_cthon", 5, -17, -25, "Cthon Brood Sentinel"},
}

local function key(id, field) return "CoruscantDescent:" .. id .. ":" .. field end
local function oid(p) return SceneObject(p):getObjectID() end
local function tell(p, msg) CreatureObject(p):sendSystemMessage(msg) end
local function ref(k)
    local id = readData(k)
    if id ~= 0 then return getSceneObject(id) end
end

-- The Forgotten Sky is optional. Only the first tram ride populates this copy.
local skyRooms = {"sky_tram", "sky_arcade", "promenade", "west_orchard", "sky_turbines", "east_mooring", "sky_optics", "civic_rotunda"}
local skyCells = {}
for _, room in ipairs(skyRooms) do skyCells[room] = true end
local skyControls = {
    {"sky_tram", 0, 0.035, 129, 180, panels.lift, "Survey Tram", "Return to the Ossuary"},
    {"sky_turbines", -119, 0.035, -62, 0, panels.machinery, "West Turbine Governor", "Connect the west circuit"},
    {"sky_optics", 119, 0.035, -62, 0, panels.reader, "East Lens Control", "Align the east circuit"},
    {"promenade", 0, 0.035, -56, 0, panels.machinery, "Canal Distribution Box", "Restore the canal circuit"},
    {"promenade", 0, 0.035, 30, 0, panels.projector, "Celestial Promenade", "Run the sky projectors"},
    {"civic_rotunda", 0, 0.035, -117, 0, panels.archive, "Municipal Archive", "Recover the Custodian records"},
    {"sky_arcade", -5, 0.035, 85, 90, panels.directory, "Promenade Directory", "Read the maintenance diagram"},
}
local skyMobs = {
    {"sky_arcade", "crsc_sump_cthon", -3, 95, 32, "Pale Cthon scavenger"},
    {"sky_arcade", "crsc_sump_cthon", 4, 92, -22, "Pale Cthon scavenger"},
    {"sky_arcade", "crsc_sump_cthon", -2, 79, 0, "Pale Cthon scavenger"},
    {"sky_arcade", "crsc_sump_cthon", 3, 74, -30, "Pale Cthon scavenger"},
    {"sky_arcade", "crsc_sky_attendant", -4, 69, 20, "Faulty promenade attendant"},
    {"sky_arcade", "crsc_sky_attendant", 4, 68, -10, "Faulty promenade attendant"},
    {"promenade", "crsc_sump_cthon", -14, 36, 0, "Pale Cthon scavenger"},
    {"promenade", "crsc_sump_cthon", -20, 38, 55, "Pale Cthon scavenger"},
    {"promenade", "crsc_sump_cthon", -25, 43, 20, "Pale Cthon scavenger"},
    {"promenade", "crsc_sump_cthon", -20, -11, 34, "Pale Cthon scavenger"},
    {"promenade", "crsc_sump_cthon", -26, -8, 0, "Pale Cthon scavenger"},
    {"promenade", "crsc_sump_crawler", -12, -38, 15, "Blind vault crawler"},
    {"promenade", "crsc_sump_crawler", -18, -34, 20, "Blind vault crawler"},
    {"promenade", "crsc_sump_crawler", -23, -44, 40, "Blind vault crawler"},
    {"promenade", "crsc_sump_brute", -28, -16, 40, "Pale Cthon pack leader"},
    {"promenade", "crsc_sump_cthon", 14, 36, 0, "Pale Cthon scavenger"},
    {"promenade", "crsc_sump_cthon", 20, 38, -55, "Pale Cthon scavenger"},
    {"promenade", "crsc_sump_cthon", 25, 43, -20, "Pale Cthon scavenger"},
    {"promenade", "crsc_sump_cthon", 20, -11, 34, "Pale Cthon scavenger"},
    {"promenade", "crsc_sump_cthon", 26, -8, 0, "Pale Cthon scavenger"},
    {"promenade", "crsc_sump_crawler", 12, -38, -15, "Blind vault crawler"},
    {"promenade", "crsc_sump_crawler", 18, -34, 20, "Blind vault crawler"},
    {"promenade", "crsc_sump_crawler", 23, -44, -40, "Blind vault crawler"},
    {"promenade", "crsc_sump_brute", 28, -16, -40, "Pale Cthon pack leader"},
    {"promenade", "crsc_sky_attendant", -10, -52, 30, "Faulty promenade attendant"},
    {"promenade", "crsc_sky_attendant", 9, -53, -30, "Faulty promenade attendant"},
    {"promenade", "crsc_sky_attendant", 3, -59, 15, "Faulty promenade attendant"},
    {"west_orchard", "crsc_sump_crawler", -68, 2, 70, "Blind vault crawler"},
    {"west_orchard", "crsc_sump_crawler", -73, -3, 110, "Blind vault crawler"},
    {"west_orchard", "crsc_sump_crawler", -80, -6, 75, "Blind vault crawler"},
    {"west_orchard", "crsc_sump_crawler", -87, 4, 116, "Blind vault crawler"},
    {"west_orchard", "crsc_sump_crawler", -96, -1, 100, "Blind vault crawler"},
    {"west_orchard", "crsc_sump_crawler", -103, -9, 0, "Blind vault crawler"},
    {"west_orchard", "crsc_sump_crawler", -109, -14, 0, "Blind vault crawler"},
    {"west_orchard", "crsc_sump_brute", -104, 3, 90, "Pale Cthon pack leader"},
    {"sky_turbines", "crsc_sky_attendant", -113, -31, 11, "Faulty promenade attendant"},
    {"sky_turbines", "crsc_sky_attendant", -111, -39, 20, "Faulty promenade attendant"},
    {"sky_turbines", "crsc_sky_attendant", -125, -41, 68, "Faulty promenade attendant"},
    {"sky_turbines", "crsc_sky_attendant", -126, -48, 11, "Faulty promenade attendant"},
    {"sky_turbines", "crsc_sky_attendant", -112, -54, -18, "Faulty promenade attendant"},
    {"sky_turbines", "crsc_sky_attendant", -116, -60, 0, "Faulty promenade attendant"},
    {"east_mooring", "crsc_sump_cthon", 65, -3, -75, "Pale Cthon scavenger"},
    {"east_mooring", "crsc_sump_cthon", 71, 2, -100, "Pale Cthon scavenger"},
    {"east_mooring", "crsc_sump_cthon", 80, 1, -120, "Pale Cthon scavenger"},
    {"east_mooring", "crsc_sump_cthon", 91, -4, -80, "Pale Cthon scavenger"},
    {"east_mooring", "crsc_sump_cthon", 100, 4, -90, "Pale Cthon scavenger"},
    {"east_mooring", "crsc_sump_cthon", 107, -6, -34, "Pale Cthon scavenger"},
    {"east_mooring", "crsc_sump_cthon", 104, -15, 0, "Pale Cthon scavenger"},
    {"east_mooring", "crsc_sump_brute", 111, -11, 0, "Pale Cthon pack leader"},
    {"sky_optics", "crsc_sky_attendant", 112, -34, -65, "Faulty promenade attendant"},
    {"sky_optics", "crsc_sky_attendant", 116, -40, -15, "Faulty promenade attendant"},
    {"sky_optics", "crsc_sky_attendant", 124, -35, -33, "Faulty promenade attendant"},
    {"sky_optics", "crsc_sky_attendant", 126, -48, -40, "Faulty promenade attendant"},
    {"sky_optics", "crsc_sky_attendant", 115, -52, 24, "Faulty promenade attendant"},
    {"sky_optics", "crsc_sky_attendant", 122, -58, 0, "Faulty promenade attendant"},
    {"civic_rotunda", "crsc_sky_attendant", -5, -78, 20, "Faulty promenade attendant"},
    {"civic_rotunda", "crsc_sky_attendant", 6, -80, -20, "Faulty promenade attendant"},
    {"civic_rotunda", "crsc_sky_attendant", -14, -88, 17, "Faulty promenade attendant"},
    {"civic_rotunda", "crsc_sky_attendant", 14, -90, -20, "Faulty promenade attendant"},
    {"civic_rotunda", "crsc_sky_attendant", 9, -104, -20, "Faulty promenade attendant"},
    {"civic_rotunda", "crsc_sky_attendant", -8, -105, 15, "Faulty promenade attendant"},
    {"civic_rotunda", "crsc_sky_custodian", 0, -99, 0, "The Custodian"},
}

-- The gallery is part of the same run. Keep the city recorder usable even if this branch is offline.
local districtOffset = #controls + #skyControls
local districtRooms = {"rear_gallery", "window_court", "ration_shop", "parcel_lane", "east_block", "flat_12", "creche", "evac_station", "last_car"}
local districtCells = {}
for _, room in ipairs(districtRooms) do districtCells[room] = true end
local districtControls = {
    {"rear_gallery", 0, 0.035, 80, 180, panels.lift, "Gallery to Apartment 07", "Return to the Buried City"},
    {"window_court", -7, 0.035, 48, 0, panels.directory, "Window Court Directory", "Locate evacuation records"},
    {"ration_shop", -57, 0.035, 39, 180, panels.reader, "Supper Shop Till", "Read the last order"},
    {"parcel_lane", -73, 0.035, -12, 90, panels.reader, "Unclaimed Parcels", "Scan the left luggage"},
    {"flat_12", 84, 0.035, 28, -90, panels.recorder, "Apartment 12 - Answering Unit", "Listen to the neighbor"},
    {"creche", 51, 0.035, -26, 0, panels.recorder, "Creche Attendance Pad", "Read the evacuation roll"},
    {"evac_station", 0, 0.035, -84, 0, panels.console, "Line Nine Dispatch", "Reconstruct the evacuation manifest"},
    {"last_car", 16.7, 0.035, -95, -90, panels.recorder, "Last Car - Conductor Log", "Play the recovered recording"},
    {"last_car", -16.7, 0.035, -95, 90, panels.lift, "Crew Passage", "Return to Apartment 07"},
}
local districtMobs = {
    {"window_court", "crsc_sump_cthon", -8, 28, 25, "Window Court Stalker"},
    {"window_court", "crsc_sump_cthon", -4, 24, 10, "Window Court Stalker"},
    {"window_court", "crsc_sump_cthon", -11, 23, 43, "Window Court Stalker"},
    {"window_court", "crsc_sump_cthon", 6, 18, -16, "Window Court Stalker"},
    {"window_court", "crsc_sump_cthon", 10, 14, -39, "Window Court Stalker"},
    {"window_court", "crsc_sump_cthon", 5, 12, 1, "Window Court Stalker"},
    {"window_court", "crsc_sump_cthon", -23, 14, 45, "Window Court Stalker"},
    {"window_court", "crsc_sump_cthon", -26, 10, 73, "Window Court Stalker"},
    {"window_court", "crsc_sump_cthon", -21, 9, 36, "Window Court Stalker"},
    {"window_court", "crsc_sump_cthon", 21, -6, -60, "Window Court Stalker"},
    {"window_court", "crsc_sump_cthon", 26, -8, -30, "Window Court Stalker"},
    {"window_court", "crsc_sump_cthon", 19, -9, -19, "Window Court Stalker"},
    {"window_court", "crsc_sump_cthon", -9, -29, 37, "Window Court Stalker"},
    {"window_court", "crsc_sump_cthon", -6, -34, 0, "Window Court Stalker"},
    {"window_court", "crsc_sump_cthon", 2, -33, -20, "Window Court Stalker"},
    {"window_court", "crsc_sump_cthon", 7, -31, -50, "Window Court Stalker"},
    {"window_court", "crsc_sump_brute", -2, -37, 0, "Court Pack Leader"},
    {"window_court", "crsc_sump_brute", 8, 9, -30, "Court Pack Leader"},
    {"ration_shop", "crsc_sump_crawler", -52, 28, 90, "Pantry Scavenger"},
    {"ration_shop", "crsc_sump_crawler", -55, 24, 71, "Pantry Scavenger"},
    {"ration_shop", "crsc_sump_crawler", -55, 32, 123, "Pantry Scavenger"},
    {"ration_shop", "crsc_sump_crawler", -67, 31, 90, "Pantry Scavenger"},
    {"ration_shop", "crsc_sump_crawler", -65, 21, 40, "Pantry Scavenger"},
    {"parcel_lane", "crsc_sump_cthon", -51, -9, 100, "Parcel Lane Lurker"},
    {"parcel_lane", "crsc_sump_cthon", -55, -5, 80, "Parcel Lane Lurker"},
    {"parcel_lane", "crsc_sump_cthon", -60, -11, 60, "Parcel Lane Lurker"},
    {"parcel_lane", "crsc_sump_cthon", -61, 1, 12, "Parcel Lane Lurker"},
    {"parcel_lane", "crsc_sump_cthon", -70, -15, 48, "Parcel Lane Lurker"},
    {"parcel_lane", "crsc_sump_cthon", -67, -19, 32, "Parcel Lane Lurker"},
    {"parcel_lane", "crsc_sump_cthon", -73, -6, 78, "Parcel Lane Lurker"},
    {"parcel_lane", "crsc_sump_brute", -69, -11, 57, "Parcel Lane Den Mother"},
    {"east_block", "crsc_sump_cthon", 48, 26, -75, "Tenement Hunter"},
    {"east_block", "crsc_sump_cthon", 51, 32, -86, "Tenement Hunter"},
    {"east_block", "crsc_sump_cthon", 53, 25, -33, "Tenement Hunter"},
    {"east_block", "crsc_sump_cthon", 57, 19, -42, "Tenement Hunter"},
    {"east_block", "crsc_sump_cthon", 58, 35, -105, "Tenement Hunter"},
    {"east_block", "crsc_sump_cthon", 61, 31, -69, "Tenement Hunter"},
    {"creche", "crsc_sump_crawler", 45, -18, -18, "Wall Crawler"},
    {"creche", "crsc_sump_crawler", 48, -20, 21, "Wall Crawler"},
    {"creche", "crsc_sump_crawler", 55, -20, -26, "Wall Crawler"},
    {"creche", "crsc_sump_crawler", 64, -16, -48, "Wall Crawler"},
    {"creche", "crsc_sump_crawler", 64, 2, -130, "Wall Crawler"},
    {"evac_station", "crsc_sump_cthon", -7, -58, 23, "Stranded Line Prowler"},
    {"evac_station", "crsc_sump_cthon", 3, -60, -22, "Stranded Line Prowler"},
    {"evac_station", "crsc_sump_cthon", 9, -58, -39, "Stranded Line Prowler"},
    {"evac_station", "crsc_sump_cthon", -12, -73, 32, "Stranded Line Prowler"},
    {"evac_station", "crsc_sump_cthon", -7, -77, 10, "Stranded Line Prowler"},
    {"evac_station", "crsc_sump_cthon", 7, -77, -10, "Stranded Line Prowler"},
    {"evac_station", "crsc_sump_cthon", 13, -73, -49, "Stranded Line Prowler"},
    {"evac_station", "crsc_sump_cthon", 3, -81, -20, "Stranded Line Prowler"},
    {"evac_station", "crsc_sump_cthon", -4, -81, 20, "Stranded Line Prowler"},
    {"evac_station", "crsc_sump_brute", 0, -76, 0, "Matriarch of the Last Car"},
}

-- Optional survey cradle. Line Six shares the roster and expiry of its parent run.
local transitOffset = districtOffset + #districtControls
local transitRooms = {"cradle_dock", "west_drop", "hanging_car", "broken_spans", "haulage", "rescue_car", "dead_end"}
local transitCells = {}
for _, room in ipairs(transitRooms) do transitCells[room] = true end
local transitControls = {
    {"cradle_dock", -167, 0.035, 32, 90, panels.lift, "Survey Cradle", "Return to the Undercroft overlook"},
    {"cradle_dock", -149, 0.035, 26, 0, panels.archive, "Line Six - Inspection Board", "Read the outstanding fault"},
    {"west_drop", -82, -9.115, 13, 180, panels.machinery, "West Brake Governor", "Set the west brake"},
    {"hanging_car", -44, -11.965, 7.18, 180, panels.recorder, "Conductor Intercom", "Play the last service call"},
    {"broken_spans", 68, -2.586849, 38, 180, panels.machinery, "North Spur - Catch Relay", "Engage the catch"},
    {"haulage", 111, 0.035, 17, 180, panels.console, "Traction Motor Controller", "Isolate the drive"},
    {"rescue_car", 112.2, 0.035, -33, -90, panels.recorder, "Rescue Car - Crew Recorder", "Play the return dispatch"},
    {"dead_end", 135, 0.035, -103, -90, panels.console, "Line Six - Emergency Winder", "Secure the line and light the signal"},
    {"dead_end", 118, 0.035, -92, 180, panels.lift, "Return Cradle", "Return to the Undercroft overlook"},
}
local transitMobs = {
    {"west_drop", "crsc_sump_cthon", -124, -2.815, 31, -85, "Suspension Stalker"},
    {"west_drop", "crsc_sump_cthon", -119, -3.565, 34, -110, "Suspension Stalker"},
    {"west_drop", "crsc_sump_cthon", -117, -3.865, 25, -20, "Suspension Stalker"},
    {"west_drop", "crsc_sump_cthon", -118, -3.715, 9, 8, "Suspension Stalker"},
    {"west_drop", "crsc_sump_cthon", -113, -4.465, 5, -43, "Suspension Stalker"},
    {"west_drop", "crsc_sump_cthon", -108, -5.215, 8, -74, "Suspension Stalker"},
    {"west_drop", "crsc_sump_fault", -93, -7.465, 5, -90, "Seized Brake Tender"},
    {"west_drop", "crsc_sump_fault", -90, -7.915, 9, -102, "Seized Brake Tender"},
    {"west_drop", "crsc_sump_fault", -84, -8.815, 4, -79, "Seized Brake Tender"},
    {"west_drop", "crsc_sump_fault", -81, -9.265, 9, -107, "Seized Brake Tender"},
    {"west_drop", "crsc_sump_fault", -78, -9.715, 6, -82, "Seized Brake Tender"},
    {"hanging_car", "crsc_sump_crawler", -55, -11.965, 5, -70, "Carriage Crawler"},
    {"hanging_car", "crsc_sump_crawler", -52, -11.965, 7, -100, "Carriage Crawler"},
    {"hanging_car", "crsc_sump_crawler", -47, -11.965, 6, -95, "Carriage Crawler"},
    {"hanging_car", "crsc_sump_crawler", -36, -11.965, 7, -101, "Carriage Crawler"},
    {"hanging_car", "crsc_sump_crawler", -32, -11.965, 5, -70, "Carriage Crawler"},
    {"broken_spans", "crsc_sump_cthon", -10, -10.452395, 7, -97, "Gantry Stalker"},
    {"broken_spans", "crsc_sump_cthon", -8, -10.250714, 2, -59, "Gantry Stalker"},
    {"broken_spans", "crsc_sump_cthon", -10, -10.452395, -11, -3, "Gantry Stalker"},
    {"broken_spans", "crsc_sump_cthon", -8, -10.250714, -17, 25, "Gantry Stalker"},
    {"broken_spans", "crsc_sump_cthon", 9, -8.536429, -29, -76, "Gantry Stalker"},
    {"broken_spans", "crsc_sump_cthon", 15, -7.931387, -27, -118, "Gantry Stalker"},
    {"broken_spans", "crsc_sump_cthon", 25, -6.922983, -32, -54, "Gantry Stalker"},
    {"broken_spans", "crsc_sump_cthon", 32, -6.217101, -27, -90, "Gantry Stalker"},
    {"broken_spans", "crsc_sump_cthon", 36, -5.813739, -30, -76, "Gantry Stalker"},
    {"broken_spans", "crsc_sump_cthon", 53, -4.099454, -28, -87, "Gantry Stalker"},
    {"broken_spans", "crsc_sump_cthon", 68, -2.586849, -17, 180, "Gantry Stalker"},
    {"broken_spans", "crsc_sump_cthon", 69, -2.486008, -13, -143, "Gantry Stalker"},
    {"broken_spans", "crsc_sump_brute", 32, -6.217101, -32, -65, "Broken Span Patriarch"},
    {"broken_spans", "crsc_sump_fault", 68, -2.586849, 28, 180, "Seized Catch Tender"},
    {"broken_spans", "crsc_sump_fault", 63, -3.09105, 33, 143, "Seized Catch Tender"},
    {"broken_spans", "crsc_sump_fault", 72, -2.183487, 34, -126, "Seized Catch Tender"},
    {"broken_spans", "crsc_sump_fault", 68, -2.586849, 35, 173, "Seized Catch Tender"},
    {"haulage", "crsc_sump_fault", 103, 0.035, 4, -78, "Runaway Motor Tender"},
    {"haulage", "crsc_sump_fault", 105, 0.035, 10, -115, "Runaway Motor Tender"},
    {"haulage", "crsc_sump_fault", 109, 0.035, 3, -81, "Runaway Motor Tender"},
    {"haulage", "crsc_sump_fault", 113, 0.035, 7, -92, "Runaway Motor Tender"},
    {"haulage", "crsc_sump_fault", 118, 0.035, 10, -105, "Runaway Motor Tender"},
    {"haulage", "crsc_sump_fault", 116, 0.035, -4, -65, "Runaway Motor Tender"},
    {"rescue_car", "crsc_sump_crawler", 110, 0.035, -23, 20, "Conduit Crawler"},
    {"rescue_car", "crsc_sump_crawler", 112, 0.035, -28, -19, "Conduit Crawler"},
    {"rescue_car", "crsc_sump_crawler", 111, 0.035, -37, -5, "Conduit Crawler"},
    {"rescue_car", "crsc_sump_crawler", 110, 0.035, -43, 18, "Conduit Crawler"},
    {"dead_end", "crsc_sump_cthon", 110, 0.035, -66, 20, "Cable Nest Hunter"},
    {"dead_end", "crsc_sump_cthon", 103, 0.035, -68, 68, "Cable Nest Hunter"},
    {"dead_end", "crsc_sump_cthon", 92, 0.035, -71, 31, "Cable Nest Hunter"},
    {"dead_end", "crsc_sump_cthon", 91, 0.035, -88, 10, "Cable Nest Hunter"},
    {"dead_end", "crsc_sump_cthon", 96, 0.035, -100, -15, "Cable Nest Hunter"},
    {"dead_end", "crsc_sump_cthon", 101, 0.035, -102, -78, "Cable Nest Hunter"},
    {"dead_end", "crsc_sump_cthon", 119, 0.035, -99, -115, "Cable Nest Hunter"},
    {"dead_end", "crsc_sump_cthon", 122, 0.035, -107, -58, "Cable Nest Hunter"},
    {"dead_end", "crsc_sump_cthon", 129, 0.035, -97, -114, "Cable Nest Hunter"},
    {"dead_end", "crsc_sump_cthon", 130, 0.035, -110, -46, "Cable Nest Hunter"},
    {"dead_end", "crsc_sump_brute", 127, 0.035, -103, -90, "The Winder Matriarch"},
}

-- Optional Level 117 detour. Lantern Quay shares the roster and expiry of its parent run.
local marketOffset = transitOffset + #transitControls
local marketRooms = {"tow_landing", "lantern_quay", "net_ramp", "fish_hall", "rag_ramp", "cloth_hall", "kettle_row", "market_intake"}
local marketCells = {}
for _, room in ipairs(marketRooms) do marketCells[room] = true end
local marketControls = {
    {"tow_landing", 0, 2.435, 65, 180, panels.lift, "Market Towline", "Return to Quiet Bend"},
    {"tow_landing", -4, 2.435, 47, 90, panels.directory, "Quay Ration Board", "Check the water allotment"},
    {"fish_hall", -74, -0.265, -32, 0, panels.machinery, "Refrigeration Manifold", "Recover a pressure regulator"},
    {"fish_hall", -91, -0.265, 19, 90, panels.reader, "Cold Store Register", "Read the last sale"},
    {"cloth_hall", 74, -0.265, -32, 0, panels.machinery, "Sealed Stock Locker", "Recover a roll of filter cloth"},
    {"market_intake", 0, 2.435, -111, 0, panels.console, "Intake Drive", "Clear the intake and prime the line"},
    {"cloth_hall", 91, -0.265, 18, -90, panels.recorder, "Stallholder Recorder", "Listen to the saved message"},
    {"kettle_row", 11, 2.435, -59, 0, panels.machinery, "Communal Still", "Restart the still and collect a quay lantern"},
    {"kettle_row", -18, 2.435, -47, 90, panels.lift, "Porters Towline", "Return to Quiet Bend"},
}
local marketMobs = {
    {"tow_landing", "crsc_sump_scavenger", 2.6, 2.435, 63, -113, "Vek - Line Tender"},
    {"lantern_quay", "crsc_sump_picker", -6, 2.435, 17, 177, "Quay Trader"},
    {"lantern_quay", "crsc_sump_picker", 6, 2.435, -21, 7, "Quay Trader"},
    {"lantern_quay", "crsc_sump_picker", 20, 2.435, 1, 181, "Quay Trader"},
    {"lantern_quay", "crsc_sump_picker", -20, 2.435, -9, 157, "Quay Trader"},
    {"lantern_quay", "crsc_sump_scavenger", -13, 2.435, 14, 92, "Water Carrier"},
    {"lantern_quay", "crsc_sump_scavenger", 12, 2.435, -18, -86, "Water Carrier"},
    {"lantern_quay", "crsc_sump_scavenger", -2, 2.435, -33, 179, "Water Carrier"},
    {"lantern_quay", "crsc_sump_sanitation", 2, 2.435, 9, -21, "Quay Porter"},
    {"net_ramp", "crsc_market_chuba", -48, 0.41, 13, 80, "Gutter Chuba"},
    {"net_ramp", "crsc_market_chuba", -50, 0.0725, 17, 119, "Gutter Chuba"},
    {"rag_ramp", "crsc_sump_crawler", 48, 0.41, 12, -80, "Silk Mite"},
    {"rag_ramp", "crsc_sump_crawler", 50, 0.0725, 16, -109, "Silk Mite"},
    {"fish_hall", "crsc_market_chuba", -57, -0.265, 16, 83, "Gutter Chuba"},
    {"fish_hall", "crsc_market_chuba", -61, -0.265, 11, 65, "Gutter Chuba"},
    {"fish_hall", "crsc_market_chuba", -68, -0.265, 15, 73, "Gutter Chuba"},
    {"fish_hall", "crsc_market_chuba", -75, -0.265, 12, 71, "Gutter Chuba"},
    {"fish_hall", "crsc_market_chuba", -79, -0.265, 16, 99, "Gutter Chuba"},
    {"fish_hall", "crsc_market_chuba", -88, -0.265, 14, 86, "Gutter Chuba"},
    {"fish_hall", "crsc_market_chuba", -73, -0.265, 7, 41, "Gutter Chuba"},
    {"fish_hall", "crsc_market_chuba", -76, -0.265, 4, 10, "Gutter Chuba"},
    {"fish_hall", "crsc_market_chuba", -72, -0.265, 0, 14, "Gutter Chuba"},
    {"fish_hall", "crsc_market_chuba", -69, -0.265, -8, 2, "Gutter Chuba"},
    {"fish_hall", "crsc_market_chuba", -76, -0.265, -11, 21, "Gutter Chuba"},
    {"fish_hall", "crsc_market_chuba", -82, -0.265, -14, 47, "Gutter Chuba"},
    {"fish_hall", "crsc_market_chuba", -88, -0.265, -11, 64, "Gutter Chuba"},
    {"fish_hall", "crsc_market_chuba", -72, -0.265, -18, -16, "Gutter Chuba"},
    {"fish_hall", "crsc_market_chuba", -76, -0.265, -22, 22, "Gutter Chuba"},
    {"fish_hall", "crsc_market_matron", -74, -0.265, -26, 0, "The Gutting Floor Matron"},
    {"cloth_hall", "crsc_sump_cthon", 57, -0.265, 15, -71, "Threadbare Cthon"},
    {"cloth_hall", "crsc_sump_cthon", 61, -0.265, 11, -34, "Threadbare Cthon"},
    {"cloth_hall", "crsc_sump_cthon", 68, -0.265, 14, -72, "Threadbare Cthon"},
    {"cloth_hall", "crsc_sump_cthon", 75, -0.265, 18, -92, "Threadbare Cthon"},
    {"cloth_hall", "crsc_sump_cthon", 78, -0.265, 13, -84, "Threadbare Cthon"},
    {"cloth_hall", "crsc_sump_cthon", 88, -0.265, 12, -65, "Threadbare Cthon"},
    {"cloth_hall", "crsc_sump_cthon", 73, -0.265, 7, -13, "Threadbare Cthon"},
    {"cloth_hall", "crsc_sump_cthon", 72, -0.265, 2, -32, "Threadbare Cthon"},
    {"cloth_hall", "crsc_sump_cthon", 80, -0.265, 0, -44, "Threadbare Cthon"},
    {"cloth_hall", "crsc_sump_cthon", 82, -0.265, -5, -38, "Threadbare Cthon"},
    {"cloth_hall", "crsc_sump_cthon", 73, -0.265, -10, -2, "Threadbare Cthon"},
    {"cloth_hall", "crsc_sump_cthon", 76, -0.265, -13, -16, "Threadbare Cthon"},
    {"cloth_hall", "crsc_sump_cthon", 69, -0.265, -18, 17, "Threadbare Cthon"},
    {"cloth_hall", "crsc_sump_cthon", 78, -0.265, -21, -13, "Threadbare Cthon"},
    {"cloth_hall", "crsc_sump_cthon", 73, -0.265, -24, 11, "Threadbare Cthon"},
    {"cloth_hall", "crsc_sump_brute", 74, -0.265, -28, 0, "Rag Hall Broodkeeper"},
    {"kettle_row", "crsc_sump_picker", 8, 2.435, -58, 80, "Nara - Still Keeper"},
    {"kettle_row", "crsc_sump_scavenger", -10, 2.435, -54, -33, "Quay Resident"},
    {"kettle_row", "crsc_sump_scavenger", -13, 2.435, -55, 47, "Quay Resident"},
    {"kettle_row", "crsc_sump_scavenger", 13, 2.435, -54, -60, "Quay Resident"},
    {"kettle_row", "crsc_sump_scavenger", 6, 2.435, -56, 140, "Quay Resident"},
    {"kettle_row", "crsc_sump_scavenger", -6, 2.435, -61, 0, "Quay Resident"},
    {"kettle_row", "crsc_sump_sanitation", -14, 2.435, -60, 27, "Ration Dispenser"},
    {"market_intake", "crsc_sump_cthon", -4, 2.435, -78, 44, "Intake Cthon"},
    {"market_intake", "crsc_sump_cthon", 4, 2.435, -80, -24, "Intake Cthon"},
    {"market_intake", "crsc_sump_cthon", -7, 2.435, -83, 13, "Intake Cthon"},
    {"market_intake", "crsc_sump_cthon", 1, 2.435, -85, 11, "Intake Cthon"},
    {"market_intake", "crsc_sump_cthon", 8, 2.435, -90, -45, "Intake Cthon"},
    {"market_intake", "crsc_sump_cthon", -6, 2.435, -92, 22, "Intake Cthon"},
    {"market_intake", "crsc_sump_cthon", -1, 2.435, -95, 12, "Intake Cthon"},
    {"market_intake", "crsc_sump_cthon", 4, 2.435, -97, -17, "Intake Cthon"},
    {"market_intake", "crsc_sump_cthon", 21, 2.435, -94, -45, "Intake Cthon"},
    {"market_intake", "crsc_sump_cthon", -20, 2.435, -98, 30, "Intake Cthon"},
    {"market_intake", "crsc_sump_cthon", -9, 2.435, -102, 11, "Intake Cthon"},
    {"market_intake", "crsc_sump_cthon", 7, 2.435, -105, -33, "Intake Cthon"},
    {"market_intake", "crsc_sump_cthon", 3, 2.435, -106, 5, "Intake Cthon"},
    {"market_intake", "crsc_sump_cthon", -4, 2.435, -107, 0, "Intake Cthon"},
    {"market_intake", "crsc_sump_brute", -7, 2.435, -99, 5, "Cthon Sluice Guard"},
    {"market_intake", "crsc_sump_brute", 6, 2.435, -101, -20, "Cthon Sluice Guard"},
    {"market_intake", "crsc_market_keeper", 0, 2.435, -106, 0, "The Throat of the Sluice"},
}

local shrineOffset = marketOffset + #marketControls
local shrineControls = {
    {"chain_viaduct", 0, -3.7394, -93.4, 0, "object/tangible/furniture/decorative/crsc_shrine_depths_rubbing.iff", "Broken Survey Seal", "Examine the survey seal"},
    {"buried_avenue", 0, -9.7006, -199.85, 0, "object/tangible/furniture/decorative/crsc_shrine_depths_rubbing.iff", "Mason's Seal", "Trace the overlaid cuts"},
    {"buried_shrine", -130, -17.437, -347, 90, "object/tangible/furniture/decorative/crsc_shrine_depths_rubbing.iff", "Jedi Foundation Seal", "Study the damaged seal"},
    {"shrine_heart", -120, -11.602, -469, 0, "object/tangible/furniture/decorative/crsc_shrine_depths_holocron.iff", "Sealed Sith Holocron", "Touch the holocron"},
}

local function named(id, name)
    local tag = id == D.hoist and "hoist" or "distribution"
    if marketCells[name] then
        id = D.markets[id]
        if not id then return end
        tag = "drowned_market"
    elseif transitCells[name] then
        id = D.transits[id]
        if not id then return end
        tag = "suspended_line"
    elseif districtCells[name] then
        id = D.districts[id]
        if not id then return end
        tag = "residential_district"
    elseif skyCells[name] then
        id = D.skies[id]
        if not id then return end
        tag = "forgotten_sky"
    elseif nestCells[name] then
        id = D.nests[id]
        if not id then return end
        tag = "great_nest"
    elseif refugeCells[name] then
        id = D.refuges[id]
        if not id then return end
        tag = "refuge"
    elseif stone[name] then
        id = D.ossuaries[id]
        if not id then return end
        tag = "ossuary"
    elseif drain[name] then
        id = D.warrens[id]
        if not id then return end
        tag = "warrens"
    elseif deep[name] then
        id = D.depths[id]
        if not id then return end
        tag = "undercroft"
    elseif lower[name] then
        id = D.cities[id]
        if not id then return end
        tag = "buried_city"
    end
    local b = getSceneObject(id)
    if not b or not SceneObject(b):isBuildingObject() or SceneObject(b):getZoneName() ~= zone
        or SceneObject(b):getTemplateObjectPath() ~= "object/building/coruscant/works_descent_" .. tag .. ".iff" then return end
    local c = BuildingObject(b):getNamedCell(name)
    if c and SceneObject(c):isCellObject() and SceneObject(c):getParentID() == id then return c end
end

local function ready(id)
    for _, root in ipairs(D.copies) do
        if id == root then
            for _, room in ipairs(rooms) do if not named(id, room) then return false end end
            return true
        end
    end
    return false
end

local function players(id)
    local result = {}
    local function collect(room)
        local c = named(id, room)
        if c then
            local cell = SceneObject1(c) -- SceneObject is rebound for each occupant.
            for j = 0, cell:getContainerObjectsSize() - 1 do
                local p = cell:getContainerObject(j)
                if p and SceneObject(p):isPlayerCreature() then result[#result+1] = p end
            end
        end
    end
    for _, room in ipairs(id == D.hoist and {"hoist"} or rooms) do collect(room) end
    if D.districts[id] then for _, room in ipairs(districtRooms) do collect(room) end end
    if D.transits[id] then for _, room in ipairs(transitRooms) do collect(room) end end
    if D.markets[id] then for _, room in ipairs(marketRooms) do collect(room) end end
    if D.skies[id] then for _, room in ipairs(skyRooms) do collect(room) end end
    return result
end

local function permitted(id, p)
    if readData(key(id, "until")) <= os.time() then return false end
    for i = 1, D.capacity do
        if readData(key(id, "member" .. i)) == oid(p) then return true end
    end
    return false
end

local function godMode(p)
    local ghost = CreatureObject(p):getPlayerObject()
    return ghost ~= nil and PlayerObject(ghost):hasGodMode()
end

-- A QA ride is personal and lasts only for this run while god mode is active.
-- Never set the party's objective flags just to let a tester ride a lift.
local function qaActive(id, p)
    local flag = key(id, "qaRide:" .. oid(p))
    if readData(flag) ~= 1 then return false end
    if godMode(p) then return true end
    deleteData(flag)
    return false
end

local function hasAccess(id, p, field)
    return readData(key(id, field)) == 1 or qaActive(id, p)
end

local function roster(p)
    local party, seen = {oid(p)}, {[oid(p)] = true}
    local c = CreatureObject(p)
    if c:isGrouped() then
        for i = 0, c:getGroupSize() - 1 do
            local member = c:getGroupMember(i)
            if member and SceneObject(member):isPlayerCreature() and not seen[oid(member)] then
                party[#party+1] = oid(member)
                seen[oid(member)] = true
            end
        end
    end
    return party
end

local function travel(p, x, h, y, cell)
    if CreatureObject(p):isRidingMount() then CreatureObject(p):dismount() end
    SceneObject(p):switchZone(zone, x, h, y, cell)
end

local function surface(p)
    travel(p, 3935, 0, 2702, 0)
end

local function place(id, index, spec)
    local k = key(id, "control" .. index)
    local cell = named(id, spec[1])
    if not cell then return false end
    local item = ref(k)
    if item and SceneObject(item):getParentID() == oid(cell) and SceneObject(item):getTemplateObjectPath() == spec[6] then return true end
    local oldPanel = item and SceneObject(item):getParentID() == oid(cell)
        and SceneObject(item):getTemplateObjectPath() == "object/tangible/dungeon/terminal_free_s1.iff" and item
    item = spawnSceneObject(zone, spec[6], spec[2], spec[3], spec[4], oid(cell), math.rad(spec[5]))
    if not item then return false end
    if SceneObject(item):getParentID() ~= oid(cell) then
        SceneObject(item):destroyObjectFromWorld()
        return false
    end
    SceneObject(item):setCustomObjectName(spec[7])
    SceneObject(item):setObjectMenuComponent("CoruscantDescentMenu")
    writeData(k, oid(item))
    if oldPanel then SceneObject(oldPanel):destroyObjectFromWorld() end
    return true
end

local function remove(id, field)
    local k = key(id, field)
    local p = ref(k)
    deleteData(k)
    if p and not SceneObject(p):isPlayerCreature() then
        SceneObject(p):destroyObjectFromWorld()
    end
end

-- The broken skyway is a separate floor island within sight of the survey rail.
-- Local X decreases uphill. No path or combat link to the party's ledge.
local line = {{-24,-.3}, {-17,.82}, {-11,-.57}, {-4,.3}, {3,-1}, {8,.73}, {10.6,-.48}, {19,-.13}}
local function deck(x) return -4 - .68 * x end

local function disperse(id)
    for i in ipairs(line) do
        remove(id, "climber" .. i)
        deleteData(key(id, "step" .. i))
        deleteData(key(id, "retry" .. i))
    end
    deleteData(key(id, "crossing"))
end

local function climb(id, i, mob, cell, now)
    local x = SceneObject(mob):getPositionX()
    if x <= -40.8 or x > 44 or SceneObject(mob):getParentID() ~= cell then
        return remove(id, "climber" .. i)
    end
    local goal = readData(key(id, "step" .. i))
    if now < readData(key(id, "retry" .. i)) and (goal == 0 or x > 45 - goal + 1.3) then return end
    -- Store distance from the foot of the span in metres, reserving zero for a pause.
    local target = math.max(-43, math.floor(x - 12))
    local ai = AiAgent(mob)
    ai:removeObjectFlag(AI_STATIONARY)
    ai:clearPatrolPoints()
    ai:clearCurrentPath()
    ai:setMovementState(AI_PATROLLING)
    ai:setNextPosition(target, deck(target), line[i][2], cell)
    ai:executeBehavior()
    writeData(key(id, "step" .. i), 45 - target)
    writeData(key(id, "retry" .. i), now + 13)
end

local function migration(id, now)
    local started = readData(key(id, "crossing"))
    if started == 0 and (readData(key(id, "silenced")) == 1 or now < readData(key(id, "nextWave"))) then return end
    local room = named(id, "overlook")
    if not room then return end
    local cell, watching = SceneObject1(room), false
    for j = 0, cell:getContainerObjectsSize() - 1 do
        local p = cell:getContainerObject(j)
        if p and SceneObject(p):isPlayerCreature() and permitted(id, p)
                and hasAccess(id, p, "recovered") then
            watching = true
            break
        end
    end
    if not watching or (started > 0 and now - started >= 120) then
        if started > 0 then disperse(id) end
        return
    end
    if started == 0 then
        writeData(key(id, "crossing"), now)
        for i, pos in ipairs(line) do
            local name = i == 7 and "crsc_descent_straggler" or "crsc_descent_traveler"
            local mob = spawnMobile(zone, name, 0, pos[1], deck(pos[1]), pos[2], i == 6 and 90 or -90, oid(room))
            if mob then
                writeData(key(id, "climber" .. i), oid(mob))
                if i == 6 then
                    -- One adult turns back until the juvenile catches up.
                    AiAgent(mob):addObjectFlag(AI_STATIONARY)
                    writeData(key(id, "retry" .. i), now + 3)
                end
            end
        end
    end
    local active = false
    for i in ipairs(line) do
        local mob = ref(key(id, "climber" .. i))
        if mob then
            active = true
            climb(id, i, mob, oid(room), now)
        end
    end
    if not active then
        disperse(id)
        writeData(key(id, "nextWave"), now + 15)
    end
end

local skyPath = "object/tangible/furniture/decorative/crsc_sky_"
local function clearSky(id)
    for i = 1, 3 do
        remove(id, "screen" .. i)
        deleteData(key(id, "circuit" .. i))
    end
    for i in ipairs(skyControls) do remove(id, "control" .. (#controls + i)) end
    for i in ipairs(skyMobs) do remove(id, "skyMob" .. i) end
    for _, field in ipairs({"skyOpen", "skyStart", "skyPhase", "custodianDown"}) do deleteData(key(id, field)) end
end

function D:skyFallen(mob)
    if not mob then return 1 end
    for _, id in ipairs(self.copies) do
        if readData(key(id, "skyOpen")) == 1 and readData(key(id, "skyMob" .. #skyMobs)) == oid(mob) then
            writeData(key(id, "custodianDown"), 1)
            break
        end
    end
    return 1
end

local function loadSky(id)
    if readData(key(id, "skyOpen")) == 1 then return true end
    for _, name in ipairs(skyRooms) do if not named(id, name) then return false end end
    for i, spec in ipairs(skyControls) do
        if not place(id, #controls + i, spec) then clearSky(id) return false end
    end
    for i, row in ipairs(skyMobs) do
        local c = named(id, row[1])
        if not c then clearSky(id) return false end
        local mob = spawnMobile(zone, row[2], 0, row[3], .035, row[4], row[5], oid(c))
        if not mob then clearSky(id) return false end
        writeData(key(id, "skyMob" .. i), oid(mob))
        if SceneObject(mob):getParentID() ~= oid(c) then clearSky(id) return false end
        CreatureObject(mob):setCustomObjectName(row[6])
        if row[2] == "crsc_sky_custodian" then createObserver(OBJECTDESTRUCTION, D.screenplayName, "skyFallen", mob) end
    end
    writeData(key(id, "skyOpen"), 1)
    return true
end

local function clearDistrict(id)
    for i in ipairs(districtControls) do remove(id, "control" .. (districtOffset + i)) end
    for i in ipairs(districtMobs) do remove(id, "courtMob" .. i) end
    for n = 3, 7 do deleteData(key(id, "courtLog" .. n)) end
    deleteData(key(id, "districtOpen"))
end

local function loadDistrict(id)
    if readData(key(id, "districtOpen")) == 1 then return true end
    for _, room in ipairs(districtRooms) do if not named(id, room) then return false end end
    for i, spec in ipairs(districtControls) do
        if not place(id, districtOffset + i, spec) then clearDistrict(id) return false end
    end
    for i, row in ipairs(districtMobs) do
        local c = named(id, row[1])
        if not c then clearDistrict(id) return false end
        local mob = spawnMobile(zone, row[2], 0, row[3], .035, row[4], row[5], oid(c))
        if not mob then clearDistrict(id) return false end
        writeData(key(id, "courtMob" .. i), oid(mob))
        if SceneObject(mob):getParentID() ~= oid(c) then clearDistrict(id) return false end
        CreatureObject(mob):setCustomObjectName(row[6])
    end
    writeData(key(id, "districtOpen"), 1)
    return true
end

local function clearTransit(id)
    for i in ipairs(transitControls) do remove(id, "control" .. (transitOffset + i)) end
    for i in ipairs(transitMobs) do remove(id, "transitMob" .. i) end
    remove(id, "transitBeacon")
    for _, n in ipairs({3, 5, 6}) do deleteData(key(id, "transitStep" .. n)) end
    deleteData(key(id, "transitOpen"))
end

local function loadTransit(id)
    if readData(key(id, "transitOpen")) == 1 then return true end
    for _, room in ipairs(transitRooms) do if not named(id, room) then return false end end
    for i, spec in ipairs(transitControls) do
        if not place(id, transitOffset + i, spec) then clearTransit(id) return false end
    end
    for i, row in ipairs(transitMobs) do
        local c = named(id, row[1])
        if not c then clearTransit(id) return false end
        local mob = spawnMobile(zone, row[2], 0, row[3], row[4], row[5], row[6], oid(c))
        if not mob then clearTransit(id) return false end
        writeData(key(id, "transitMob" .. i), oid(mob))
        if SceneObject(mob):getParentID() ~= oid(c) then clearTransit(id) return false end
        CreatureObject(mob):setCustomObjectName(row[7])
    end
    writeData(key(id, "transitOpen"), 1)
    return true
end

local function clearMarket(id)
    for i in ipairs(marketControls) do remove(id, "control" .. (marketOffset + i)) end
    for i in ipairs(marketMobs) do remove(id, "marketMob" .. i) end
    remove(id, "marketBeacon")
    for _, n in ipairs({3, 5, 6}) do deleteData(key(id, "marketStep" .. n)) end
    deleteData(key(id, "marketOpen"))
end

local function loadMarket(id)
    if readData(key(id, "marketOpen")) == 1 then return true end
    for _, room in ipairs(marketRooms) do if not named(id, room) then return false end end
    for i, spec in ipairs(marketControls) do
        if not place(id, marketOffset + i, spec) then clearMarket(id) return false end
    end
    for i, row in ipairs(marketMobs) do
        local c = named(id, row[1])
        if not c then clearMarket(id) return false end
        local mob = spawnMobile(zone, row[2], 0, row[3], row[4], row[5], row[6], oid(c))
        if not mob then clearMarket(id) return false end
        writeData(key(id, "marketMob" .. i), oid(mob))
        if SceneObject(mob):getParentID() ~= oid(c) then clearMarket(id) return false end
        CreatureObject(mob):setCustomObjectName(row[7])
    end
    writeData(key(id, "marketOpen"), 1)
    return true
end

local ops = require("managers.quest.coruscant_descent")(D, key, named, ref, oid, tell, permitted, qaActive, guards, remove)
DescentVennHandler = conv_handler:new {}
function DescentVennHandler:getInitialScreen(p, npc, template)
    local screen = ops.meet(p, npc)
    return LuaConversationTemplate(template):getScreen(screen)
end

function DescentVennHandler:runScreenHandlers(template, p, npc, selected, screen)
    if not screen then return screen end
    local action = LuaConversationScreen(screen):getScreenID()
    if action ~= "accept" and action ~= "report" and action ~= "atlas" then return screen end
    local result = ops.meet(p, npc, action)
    return LuaConversationTemplate(template):getScreen(result)
end

local function reset(id)
    ops.reset(id)
    disperse(id)
    deleteData(key(id, "until"))
    for _, p in ipairs(players(id)) do surface(p) end
    clearSky(id)
    clearDistrict(id)
    clearTransit(id)
    clearMarket(id)
    for i in ipairs(shrineControls) do remove(id, "control" .. (shrineOffset + i)) end
    for i in ipairs(controls) do remove(id, "control" .. i) end
    for i in ipairs(guards) do remove(id, "guard" .. i) end
    for i = 1, D.capacity do
        local member = readData(key(id, "member" .. i))
        if member ~= 0 then deleteData(key(id, "qaRide:" .. member)) end
        deleteData(key(id, "member" .. i))
        deleteData(key(id, "heard" .. i))
    end
    for _, field in ipairs({"last", "nest2", "nest3", "powered", "traced", "cleared", "recovered", "sample", "silenced", "decoded", "nextWave", "echo", "eastCut", "southCut", "outfall", "splice", "register", "knock", "airflow", "route4", "refuge",
        "signal", "battle", "fallen1", "fallen2", "complete"}) do deleteData(key(id, field)) end
end

local function populate(id)
    for i, spec in ipairs(controls) do
        if not place(id, i, spec) then return false end
    end
    for i, row in ipairs(guards) do
        local c = named(id, row[1])
        if not c then return false end
        local mob = spawnMobile(zone, row[2], 0, row[3], row[7] or .035, row[4], row[5], oid(c))
        if not mob then return false end
        if SceneObject(mob):getParentID() ~= oid(c) then
            SceneObject(mob):destroyObjectFromWorld()
            return false
        end
        if row[8] then
            AiAgent(mob):addObjectFlag(AI_STATIONARY)
            CreatureObject(mob):setPosture(row[8])
        end
        CreatureObject(mob):setCustomObjectName(row[6])
        writeData(key(id, "guard" .. i), oid(mob))
        if row[2] == "crsc_nest_exile" or row[2] == "crsc_nest_protector" then
            createObserver(OBJECTDESTRUCTION, D.screenplayName, "nestFallen", mob)
        end
        if row[2] == "crsc_nest_exile" then
            -- Arm both callbacks before lifting spawn protection, including for a lethal opener.
            createObserver(DEFENDERADDED, D.screenplayName, "nestEngaged", mob)
            createObserver(DAMAGERECEIVED, D.screenplayName, "nestEngaged", mob)
            CreatureObject(mob):setOptionsBitmask(AIENABLED)
            CreatureObject(mob):setPvpStatusBitmask(ATTACKABLE)
        end
    end
    return true
end

local function canUse(item, p)
    if not item or not p or not SceneObject(p):isPlayerCreature() then return false end
    local player = SceneObject1(p) -- Keep the player bound while inspecting the item.
    return player:getZoneName() == zone and SceneObject(item):getZoneName() == zone
        and player:getParentID() == SceneObject(item):getParentID() and player:getDistanceTo(item) <= 6
        and not CreatureObject(p):isDead() and not CreatureObject(p):isIncapacitated()
end

local function runFor(root)
    for _, id in ipairs(D.copies) do
        if root == id or root == D.cities[id] or root == D.depths[id] or root == D.warrens[id] or root == D.ossuaries[id] or root == D.refuges[id] or root == D.nests[id] or root == D.skies[id] or root == D.districts[id] or root == D.transits[id] or root == D.markets[id] then return id end
    end
end

local function identify(item)
    if not item then return end
    local root = SceneObject(item):getRootParent()
    if not root then return end
    local id = oid(root)
    if id == D.hoist and oid(item) == readData(key(id, "control0")) then return id, 0, entrance end
    id = runFor(id)
    if not id then return end
    for i, spec in ipairs(controls) do
        if oid(item) == readData(key(id, "control" .. i)) then return id, i, spec end
    end
    for i, spec in ipairs(skyControls) do
        local index = #controls + i
        if oid(item) == readData(key(id, "control" .. index)) then return id, index, spec end
    end
    for i, spec in ipairs(districtControls) do
        local index = districtOffset + i
        if oid(item) == readData(key(id, "control" .. index)) then return id, index, spec end
    end
    for i, spec in ipairs(transitControls) do
        local index = transitOffset + i
        if oid(item) == readData(key(id, "control" .. index)) then return id, index, spec end
    end
    for i, spec in ipairs(marketControls) do
        local index = marketOffset + i
        if oid(item) == readData(key(id, "control" .. index)) then return id, index, spec end
    end
    for i, spec in ipairs(shrineControls) do
        local index = shrineOffset + i
        if oid(item) == readData(key(id, "control" .. index)) then return id, index, spec end
    end
end

function D:selectCopy(item, p)
    local sui = SuiListBox.new(self.screenplayName, "onCopySelected")
    sui.setTitle("The Descent - Select Zone Instance")
    sui.setPrompt("Levels 3286, 2117, 684, 117, 27, 5 and 4. Equip a rebreather from 117 down. Choose the same number as your party. The first arrival reserves all seven levels for the current group of up to eight.")
    sui.setStoredData("door", tostring(oid(item)))
    local count = 0
    for n, id in ipairs(self.copies) do
        if ready(id) then
            local label = "Available"
            if readData(key(id, "until")) ~= 0 then
                label = permitted(id, p) and "Your party" or "Occupied"
            end
            sui.add(string.format("Instance %02d - %s", n, label), tostring(id))
            count = count + 1
        end
    end
    if count > 0 then sui.sendTo(p) else tell(p, "The hoist is offline.") end
end

function D:onCopySelected(p, box, event, selected)
    local row = tonumber(selected)
    if not p or not box or tonumber(event) ~= 0 or not row or row < 0 or row >= #self.copies or row ~= math.floor(row) then return end
    local data = LuaSuiBoxPage(box):getSuiPageData()
    if not data then return end
    local page = LuaSuiPageData(data)
    local id = tonumber(page:getStoredData(tostring(math.floor(row))))
    local door = tonumber(page:getStoredData("door"))
    if not door or door ~= readData(key(self.hoist, "control0")) or not ready(id) then return end
    if not canUse(getSceneObject(door), p) then return end
    -- A single hoist tick handles every claim, even for simultaneous stale SUI replies.
    writeData(key(oid(p), "request"), id)
    writeData(key(oid(p), "requestUntil"), os.time() + 6)
    createEvent(8000, self.screenplayName, "expireRequest", p, "")
end

function D:expireRequest(p)
    if p and readData(key(oid(p), "requestUntil")) < os.time() then
        deleteData(key(oid(p), "request"))
        deleteData(key(oid(p), "requestUntil"))
    end
end

local function admit(id, p)
    if not ready(id) or not canUse(ref(key(D.hoist, "control0")), p) then return end
    if readData(key(id, "until")) == 0 then
        local team = roster(p)
        if #team > D.capacity then return tell(p, "This hoist takes up to eight players.") end
        for n, other in ipairs(D.copies) do
            if other ~= id and readData(key(other, "until")) > os.time() then
                for i = 1, D.capacity do
                    local member = readData(key(other, "member" .. i))
                    for _, candidate in ipairs(team) do
                        if candidate == member then
                            return tell(p, string.format("A party member is already assigned to instance %02d.", n))
                        end
                    end
                end
            end
        end
        if #players(id) > 0 then return tell(p, "The hoist is resetting. Please try again.") end
        if not populate(id) then
            reset(id)
            return tell(p, "The distribution level failed its startup check.")
        end
        for i, member in ipairs(team) do writeData(key(id, "member" .. i), member) end
        writeData(key(id, "until"), os.time() + D.maxSeconds)
    end
    if not permitted(id, p) then return tell(p, "Another party has reserved this instance.") end
    writeData(key(id, "last"), os.time())
    local c = named(id, "landing")
    if not c then return end
    ops.progress(id, p)
    travel(p, (oid(p) % 5 - 2) * .82, .035, 41, oid(c))
    if readData(key(id, "powered")) == 1 then
        writeScreenPlayData(p, D.screenplayName, "distribution", "1")
        tell(p, "Freight power restored. Use the relay at the far end of the hall to reach Level 2117.")
    else
        tell(p, "Level 3286. Cthon this high? Clear both intake nests, then restart the freight lift at the far end of the pump hall.")
    end
end


local function guarded(id, room)
    if ops.guarded(id, room) then return true end
    for i, row in ipairs(guards) do
        if row[1] == room then
            local mob = ref(key(id, "guard" .. i))
            if mob and not CreatureObject(mob):isDead() then return true end
        end
    end
    return false
end

local function broadcast(id, text)
    for _, member in ipairs(players(id)) do
        if permitted(id, member) then tell(member, text) end
    end
end

local function ride(id, p, down)
    local c = named(id, down and "freight_lobby" or "relay")
    if not c then return tell(p, "The freight car is offline. Try again in a moment.") end
    local x = (oid(p) % 5 - 2) * .82
    writeData(key(id, "last"), os.time())
    if not down then
        travel(p, x, .035, -45.6, oid(c))
        return tell(p, "Municipal Distribution. The emergency hoist beside the relay returns to the Sump.")
    end
    travel(p, x, .035, 70.3, oid(c))
    if readData(key(id, "recovered")) == 1 then
        tell(p, "Use Lower Line Control beyond the exchange to descend to Level 684.")
    elseif readData(key(id, "cleared")) == 1 then
        tell(p, "Recover the destination log at Lower Line Control.")
    elseif readData(key(id, "traced")) == 1 then
        tell(p, "Clear the nest on the lower platform beyond the transit exchange.")
    else
        tell(p, "Level 2117. Fresh tracks cross the old tramway. Follow them to the transit archive and trace the freight calls.")
    end
end

local function lowerLine(id, p, down)
    local c = named(id, down and "line_684" or "lower_platform")
    if not c then return tell(p, "The lower line is offline.") end
    writeData(key(id, "last"), os.time())
    travel(p, (oid(p) % 5 - 2) * .82, .035, down and 57.4 or -99.87, oid(c))
    if not down then
        tell(p, "Level 2117. Lower Line Control also has an express return to 3286.")
    elseif readData(key(id, "decoded")) == 1 then
        tell(p, "Use the South Drain interlock with a rebreather equipped to reach Level 117.")
    elseif readData(key(id, "silenced")) == 1 then
        tell(p, "Follow the repeater cables to the South Drain interlock.")
    elseif readData(key(id, "sample")) == 1 then
        tell(p, "Find the acoustic repeater at the uphill end of the overlook.")
    else
        tell(p, "Level 684. Something is shaking the rail. Take a reading at the survey pickup on the overlook.")
    end
end

-- The South Drain is the last breathable stop. Match equipped templates, never inventory or item names.
local function sealed(id, p)
    if qaActive(id, p) then return true end
    local gear = SceneObject(p):getSlottedObject("eyes")
    if not gear then return false end
    local path = SceneObject(gear):getTemplateObjectPath()
    return path == "object/tangible/wearables/goggles/rebreather.iff"
        or path == "object/tangible/wearables/armor/mandalorian/armor_mandalorian_helmet.iff"
end

local function drainLift(id, p, down)
    if down and not sealed(id, p) then
        return tell(p, "The lift will not open into that air. Equip a Death Watch rebreather or a sealed Mandalorian helmet.")
    end
    local c = named(id, down and "south_cage" or "drain_lock")
    if not c then
        if not down then return surface(p) end
        return tell(p, "The South Drain lift is offline.")
    end
    writeData(key(id, "last"), os.time())
    travel(p, (oid(p) % 5 - 2) * .82 + (down and 0 or -63), .035, down and 70 or -40.4, oid(c))
    if not down then
        return tell(p, "Level 684. The air is breathable here. The interlock can also take you up to 2117.")
    end
    if readData(key(id, "outfall")) == 1 then
        tell(p, "The outfall control leads to the Ossuary on Level 27.")
    elseif readData(key(id, "southCut")) == 1 then
        tell(p, "Read the gate memory at the end of the spillway.")
    elseif readData(key(id, "eastCut")) == 1 then
        tell(p, "Return to the collector. Follow it south through the settling chamber to the second caller.")
    elseif readData(key(id, "echo")) == 1 then
        tell(p, "The first caller is in the east siphon, off the main collector.")
    else
        tell(p, "Level 117. Keep your air seal on. Find the survey unit at the intersection of the flooded drains.")
    end
end

local function skyGift(p, item)
    local field = "skyGift_" .. item
    if readScreenPlayData(p, D.screenplayName, field) == "1" then return true end
    local bag = CreatureObject(p):getSlottedObject("inventory")
    if not bag or SceneObject(bag):isContainerFullRecursive() then return false end
    if not giveItem(bag, skyPath .. item .. ".iff", -1) then return false end
    writeScreenPlayData(p, D.screenplayName, field, "1")
    return true
end

local function skyAudience(id, message, award)
    local c = named(id, "promenade")
    if not c then return end
    local cell = SceneObject1(c)
    for i = 0, cell:getContainerObjectsSize() - 1 do
        local p = cell:getContainerObject(i)
        if p and SceneObject(p):isPlayerCreature() and permitted(id, p) then
            tell(p, message)
            if award and sealed(id, p) then
                local ghost = CreatureObject(p):getPlayerObject()
                if ghost and not PlayerObject(ghost):hasBadge(140) then PlayerObject(ghost):awardBadge(140) end
                writeScreenPlayData(p, D.screenplayName, "sawSky", "1")
                if not skyGift(p, "projector") then tell(p, "Make room and use the promenade console again to collect your miniature projector.") end
            end
        end
    end
end

local function skyTick(id, now)
    local start = readData(key(id, "skyStart"))
    if start == 0 then return end
    local elapsed = now - start
    local phase = elapsed >= 30 and 5 or elapsed >= 27 and 4 or elapsed >= 24 and 3 or elapsed >= 14 and 2 or 1
    if readData(key(id, "skyPhase")) == phase then return end
    local c = named(id, "promenade")
    local failed = not c
    for i = 1, 3 do
        local field = "screen" .. i
        local path = skyPath .. (phase == 1 and "day" or "dusk") .. i .. ".iff"
        local lit = phase <= 2 or (phase == 3 and i ~= 1) or (phase == 4 and i == 2)
        local old = ref(key(id, field))
        if old and (not lit or SceneObject(old):getTemplateObjectPath() ~= path) then
            remove(id, field)
            old = nil
        end
        if lit and not old and c then
            local panel = spawnSceneObject(zone, path, 0, .035, 0, oid(c), 0)
            if panel then writeData(key(id, field), oid(panel)) end
            if not panel or SceneObject(panel):getParentID() ~= oid(c) then failed = true end
        end
    end
    if failed or phase == 5 then
        for i = 1, 3 do remove(id, "screen" .. i) end
        deleteData(key(id, "skyStart"))
        deleteData(key(id, "skyPhase"))
        skyAudience(id, failed and "Projector fault. Try the console again." or "The last lens goes dark. The evening announcement plays to an empty avenue.", false)
        return
    end
    writeData(key(id, "skyPhase"), phase)
    if phase == 1 then skyAudience(id, "A hundred shutters open overhead. 'Good morning, citizens. Welcome to the Celestial Promenade.'", true)
    elseif phase == 2 then skyAudience(id, "'End of second shift. Sunset will begin shortly.'", false)
    elseif phase == 3 then skyAudience(id, "The western bank sputters out.", false)
    else skyAudience(id, "A second bank fails. Only the central lens is still turning.", false) end
end

local function visitSky(id, index, p)
    if not D.skies[id] or not permitted(id, p) or not hasAccess(id, p, "outfall") then return end
    if not sealed(id, p) then return drainLift(id, p, false) end
    if index == 0 then
        if not loadSky(id) then return tell(p, "The survey tram is offline. The main aqueduct is still open.") end
        local c = named(id, "sky_tram")
        if not c then return end
        travel(p, (oid(p) % 5 - 2) * .82, .035, 124, oid(c))
        return tell(p, "The Forgotten Sky. Follow the arcade to the promenade. This tram returns to the Ossuary.")
    end
    if readData(key(id, "skyOpen")) ~= 1 then return end
    if index == 1 then
        local c = named(id, "old_sounding")
        if not c then return surface(p) end
        travel(p, -34.15, .035, -89 + (oid(p) % 5 - 2) * .68, oid(c))
        return tell(p, "Level 27. The south pier leads to the last cage.")
    elseif index == 7 then
        return tell(p, "Municipal lighting. Cross the western orchard to the turbines and the eastern berths to the lenses. The third circuit is at the far end of the canal. Start the show on the first bridge.")
    elseif index == 6 then
        if readData(key(id, "custodianDown")) ~= 1 then return tell(p, "The Custodian still controls the archive.") end
        if not skyGift(p, "record") or not skyGift(p, "column") then return tell(p, "Make room for the archive relics and use the archive again.") end
        return tell(p, "Last council minutes. 'When the roof goes on, what do we tell the children?' A long silence. 'Tell them we kept the sky.'")
    elseif index >= 2 and index <= 4 then
        local flag = key(id, "circuit" .. (index - 1))
        if readData(flag) == 1 then return tell(p, "This circuit is already online.") end
        for i, row in ipairs(skyMobs) do
            if row[1] == skyControls[index][1] and row[2] == "crsc_sky_attendant" then
                local unit = ref(key(id, "skyMob" .. i))
                if unit and not CreatureObject(unit):isDead() then return tell(p, "The local attendants keep tripping the breakers. Disable them first.") end
            end
        end
        writeData(flag, 1)
        local total = 0
        for i = 1, 3 do total = total + readData(key(id, "circuit" .. i)) end
        return broadcast(id, skyControls[index][7] .. " online. " .. total .. "/3 circuits restored." .. (total == 3 and " Gather on the promenade and activate the console on the first bridge." or ""))
    elseif index == 5 then
        if readScreenPlayData(p, D.screenplayName, "sawSky") == "1" and readScreenPlayData(p, D.screenplayName, "skyGift_projector") ~= "1" then
            return tell(p, skyGift(p, "projector") and "You recover a miniature of the old projector." or "Make room for the miniature projector.")
        end
        if readData(key(id, "skyStart")) ~= 0 then return tell(p, "Projection in progress.") end
        for i, title in ipairs({"west turbines beyond the orchard", "east optics beyond the landing platforms", "distribution box at the far end of the canal"}) do
            if readData(key(id, "circuit" .. i)) == 0 then return tell(p, "Restore power at the " .. title .. ".") end
        end
        writeData(key(id, "skyStart"), os.time())
        skyTick(id, os.time())
    end
end

local function stoneLift(id, p, down)
    local c = named(id, down and "upper_seal" or "outfall")
    if not c then
        if not down then return drainLift(id, p, false) end
        return tell(p, "The Ossuary lift is offline.")
    end
    writeData(key(id, "last"), os.time())
    travel(p, (oid(p) % 5 - 2) * .82 + (down and 0 or 20), .035, down and 79 or -74.84, oid(c))
    if not down then return tell(p, "Level 117. The outfall control also has a return to Level 684.") end
    if readData(key(id, "splice")) == 1 then
        return tell(p, "The cable runs through the south pier to the last cage.")
    end
    tell(p, "Level 27. The Ossuary. Keep your air seal on. Follow the aqueduct to the cable drums on the far pier.")
end

local function refugeLift(id, p, down)
    local c = named(id, down and "refuge_cage" or "last_cage")
    if not c then
        if not down then return drainLift(id, p, false) end
        return tell(p, "No answer from the lower cage.")
    end
    writeData(key(id, "last"), os.time())
    travel(p, (oid(p) % 5 - 2) * .82, .035, down and 53 or -127.9, oid(c))
    if not down then return tell(p, "Level 27. Cross the aqueduct to return to the Warrens.") end
    if readData(key(id, "route4")) == 1 then
        return tell(p, "Veya sent the route to the lock on the right as you face the coach.")
    elseif readData(key(id, "airflow")) == 1 then
        return tell(p, "The fans are turning again. Answer Veya at the coach intercom.")
    elseif readData(key(id, "knock")) == 1 then
        return tell(p, "As you face the coach, take the left catwalk to the return fans.")
    end
    tell(p, "Level 5. Keep your mask on. Someone is wiping a circle in the mist on the window. Try the intercom by the hatch.")
end

local function nestLift(id, p, down)
    if not sealed(id, p) then return drainLift(id, p, false) end
    local c = named(id, down and "nest_lock" or "deep_lock")
    if not c then
        if not down then return surface(p) end
        return tell(p, "No answer from the cistern.")
    end
    local offset = (oid(p) % 5 - 2) * .82
    writeData(key(id, "last"), os.time())
    travel(p, down and offset or -52.18, .035, down and 55 or 5.5 + offset, oid(c))
    if not down then return tell(p, "Level 5. The return cage is across the long walk.") end
    if readData(key(id, "complete")) == 1 then return tell(p, "The caller is silent. The lift can take you directly to the Sump.") end
    tell(p, "Level 4. The Great Nest. Clear the guards and trace the patched cable to the relay. A recording station branches off the passage.")
end

local defenders = {}
local exileField
for i, row in ipairs(guards) do
    if row[2] == "crsc_nest_exile" or row[2] == "crsc_nest_protector" then
        defenders[#defenders+1] = "guard" .. i
        if row[2] == "crsc_nest_exile" then exileField = "guard" .. i end
    end
end

local function startNestBattle(id, p, engaged)
    if readData(key(id, "battle")) ~= 0 or readData(key(id, "complete")) ~= 0 then return end
    local pair = {}
    for i, field in ipairs(defenders) do
        local mob = ref(key(id, field))
        if not mob or CreatureObject(mob):isDead() then return tell(p, "The link to the nest has failed.") end
        pair[i] = mob
    end
    -- engageCombat can synchronously notify DEFENDERADDED on the terminal route.
    writeData(key(id, "battle"), 1)
    ops.music(id)
    broadcast(id, "Sela rises. 'I left children behind once. I will never do that again.' The guardian moves to her side.")
    for _, mob in ipairs(pair) do
        AiAgent(mob):removeObjectFlag(AI_STATIONARY)
        local actor = CreatureObject(mob)
        actor:setPosture(UPRIGHT)
        actor:setOptionsBitmask(AIENABLED)
        actor:setPvpStatusBitmask(ATTACKABLE + AGGRESSIVE + ENEMY)
        if mob ~= engaged then actor:engageCombat(p) end
    end
end

function D:nestEngaged(mob, attacker)
    if not mob or not attacker or not SceneObject(attacker):isCreatureObject() then return 0 end
    local p = attacker
    if not SceneObject(p):isPlayerCreature() then p = CreatureObject(p):getOwner() end
    if not p or not SceneObject(p):isPlayerCreature() then return 0 end
    for _, id in ipairs(self.copies) do
        if readData(key(id, exileField)) == oid(mob) and permitted(id, p) and hasAccess(id, p, "refuge") then
            startNestBattle(id, p, mob)
            return 1
        end
    end
    return 0
end

local function finishNest(id)
    if readData(key(id, "complete")) ~= 0 or readData(key(id, "until")) <= os.time() then return end
    if readData(key(id, "fallen1")) ~= 1 or readData(key(id, "fallen2")) ~= 1 then return end
    if readData(key(id, "signal")) ~= 1 then
        return broadcast(id, "The defenders have fallen. Trace the transmission at the Freight Relay to find out how the Cthon reached the surface.")
    end
    writeData(key(id, "complete"), 1)
    local ending = "The caller plays one last entry. Sela Taris, refugee of Order 66. 'The water is at the bedding. If I send their cries up the line, the adults will lead them out.' The relay falls silent."
    for _, member in ipairs(players(id)) do
        if permitted(id, member) then
            writeScreenPlayData(member, D.screenplayName, "greatNest", "sever")
            writeScreenPlayData(member, D.screenplayName, "complete", "1")
            ops.progress(id, member)
            tell(member, ending .. " The Descent complete. The migration has stopped. Report to Nemi Sorn at the Sump hoist when you return. Keep exploring or take the Level 4 lift to the Sump.")
        end
    end
end

-- Only the two defenders in this run can satisfy the combat objective.
function D:nestFallen(mob)
    if not mob then return 1 end
    for _, id in ipairs(self.copies) do
        if readData(key(id, "battle")) == 1 and readData(key(id, "until")) > os.time() then
            for i, field in ipairs(defenders) do
                if readData(key(id, field)) == oid(mob) then
                    writeData(key(id, "fallen" .. i), 1)
                    finishNest(id)
                    return 1
                end
            end
        end
    end
    return 1
end

-- A second member's pending Listen command must never commit the party to combat.
local function listener(id, p)
    for i = 1, D.capacity do
        if readData(key(id, "member" .. i)) == oid(p) then return key(id, "heard" .. i) end
    end
end

local function finale(id, index, p, returnToSump)
    if not permitted(id, p) or not hasAccess(id, p, "refuge") then return surface(p) end
    if not sealed(id, p) then return drainLift(id, p, false) end
    if index == 31 then
        if returnToSump and readData(key(id, "complete")) == 1 then return surface(p) end
        return nestLift(id, p, false)
    end
    if index == 33 then
        writeScreenPlayData(p, D.screenplayName, "dryGallery", "1")
        return tell(p, "The new air from Veya's fans reaches a dry gallery below the coach. Three notes on the monitor. A pup answers. Its cries match the signal on the freight lines.")
    end
    if readData(key(id, "complete")) == 1 then return tell(p, "The line is quiet. The lift at the entrance can return you to the Sump.") end
    if index == 32 then
        if guarded(id, "call_throat") then return tell(p, "Clear the Cthon guarding the relay first.") end
        writeData(key(id, "signal"), 1)
        if readData(key(id, "battle")) == 1 then
            if readData(key(id, "fallen1")) == 1 and readData(key(id, "fallen2")) == 1 then return finishNest(id) end
            return broadcast(id, "The signal led the Cthon up the freight lines. Defeat Sela and the guardian in the cistern.")
        end
        return broadcast(id, "Three notes. A pause. The same three notes, played up every freight line to the Sump. Follow the wire across the cistern to the caller.")
    end
    if index ~= 34 then return end
    if readData(key(id, "signal")) ~= 1 then return tell(p, "The caller is locked. Trace the relay in the passage first.") end
    if readData(key(id, "battle")) == 1 then
        for _, field in ipairs(defenders) do
            local mob = ref(key(id, field))
            if mob and CreatureObject(mob):isDead() then D:nestFallen(mob) end
        end
        if readData(key(id, "complete")) == 0 then tell(p, "Sela and the guardian still hold the line.") end
        return
    end
    local heard = listener(id, p)
    if not heard then return end
    if readData(heard) ~= 1 then
        writeData(heard, 1)
        return tell(p, "Sela draws a pup close. 'I fled the Temple during Order 66. These creatures fed me. Now the water is rising. I played the pups' cries up the freight lines. The adults cleared a path to the surface. I knew what it would cost.'")
    end
    startNestBattle(id, p)
end

local function shelter(id, index, p)
    if not hasAccess(id, p, "register") then return surface(p) end
    if index >= 31 then return finale(id, index, p, false) end
    if index == 26 then return refugeLift(id, p, false) end
    if index == 29 then
        writeScreenPlayData(p, D.screenplayName, "passenger", "1")
        return tell(p, "A child's voice on the old fare box. 'Pell, play the sound of the doors again.' Two notes. A little laugh. 'Now say our stop.' A route scratched into the casing continues south through the Deep Lock. Several kilometres on foot, with no ride back.")
    end
    if index == 27 then
        if readData(key(id, "knock")) ~= 1 then
            writeData(key(id, "knock"), 1)
            return broadcast(id, "Veya presses a hand to the glass. 'Leave the hatch shut. The return fans stopped when the last cage came through. Can you start them? Take the left walk as you face us.'")
        end
        if readData(key(id, "airflow")) ~= 1 then return tell(p, "Veya points to the left catwalk. The return fans are at its far end.") end
        if readData(key(id, "route4")) == 1 then return tell(p, "Veya says, 'The other way now. Right at the window, to the deep lock.'") end
        writeData(key(id, "route4"), 1)
        return broadcast(id, "Veya says, 'I gave her my spare mask the night the Temple burned. She still calls up for filters. Lately I hear the little ones crying on her line.' She sends a lift code to the deep lock, right of the window.")
    end
    if index == 28 then
        if readData(key(id, "knock")) ~= 1 then return tell(p, "A handwritten repair tag asks you to call the coach intercom before switching the fans.") end
        if readData(key(id, "airflow")) == 1 then return tell(p, "Pressure steady. The coach intercom is live.") end
        writeData(key(id, "airflow"), 1)
        return broadcast(id, "The return line shudders. Air begins to move through the coach filter. Veya is calling on the intercom.")
    end
    if index ~= 30 then return end
    if readData(key(id, "route4")) ~= 1 then return tell(p, "The deep lock needs a code from the coach. Use the intercom beside the hatch.") end
    if readData(key(id, "refuge")) == 1 then return nestLift(id, p, true) end
    writeData(key(id, "refuge"), 1)
    for _, member in ipairs(players(id)) do
        if permitted(id, member) then
            writeScreenPlayData(member, D.screenplayName, "refuge", "1")
            ops.progress(id, member)
            tell(member, "The code opens a channel to Level 4. A woman whispers, 'Hush. They're at the door.' The Great Nest lies below. Use the deep lock again to descend.")
        end
    end
end

local function crossing(id, index, p)
    if not hasAccess(id, p, "outfall") then return surface(p) end
    if index >= 26 then return shelter(id, index, p) end
    if index == 22 then return stoneLift(id, p, false) end
    if index == 24 then
        writeScreenPlayData(p, D.screenplayName, "sounding", "1")
        return tell(p, "Beneath the survey log, a woman's whispered count. She stops at sixty-six. The Cthon young settle to the sound of her breathing.")
    end
    if index == 23 then
        if readData(key(id, "splice")) == 1 then return tell(p, "The line is live. Follow it through the south arch to the cage.") end
        if guarded(id, "south_pier") then return tell(p, "The Cthon are guarding the cable drums. Clear the pier first.") end
        writeData(key(id, "splice"), 1)
        return broadcast(id, "You bridge the broken line. A lift bell answers, far below. Read the destination register in the cage beyond the south arch.")
    end
    if index ~= 25 then return end
    if readData(key(id, "splice")) ~= 1 then return tell(p, "No signal. Reconnect the cable beside the drums on the south pier.") end
    if readData(key(id, "register")) == 1 then return refugeLift(id, p, true) end
    writeData(key(id, "register"), 1)
    for _, member in ipairs(players(id)) do
        if permitted(id, member) then
            writeScreenPlayData(member, D.screenplayName, "ossuary", "1")
            ops.progress(id, member)
            tell(member, "One passenger went down to Level 5. No return logged. Every cage since has come up full of Cthon. Use the cage again to descend to the Last Refuge.")
        end
    end
end

local function wade(id, index, p)
    if not hasAccess(id, p, "decoded") then return surface(p) end
    if index == 16 or not sealed(id, p) then return drainLift(id, p, false) end
    if index >= 22 then return crossing(id, index, p) end
    if index == 18 then
        writeScreenPlayData(p, D.screenplayName, "quietBend", "1")
        return tell(p, "A tiny call from the bedding. Three notes, a pause, three more. The adult answers. You heard that same call through sixty metres of pipe.")
    end
    if index == 17 then
        if readData(key(id, "echo")) == 1 then return tell(p, "The cables run east and south. Small tracks lead west to higher ground.") end
        writeData(key(id, "echo"), 1)
        return broadcast(id, "Two cables splice into the old survey line. Both carry the same cry. Disconnect the caller down the east siphon. Small tracks lead west, away from the sound.")
    end
    if readData(key(id, "echo")) ~= 1 then return tell(p, "Trace the cables at the collector intersection first.") end
    if index == 19 then
        if readData(key(id, "eastCut")) == 1 then return tell(p, "The east caller is silent. Follow the south line.") end
        if guarded(id, "east_siphon") then return tell(p, "The agitated Cthon crowd the east caller. Clear them first.") end
        writeData(key(id, "eastCut"), 1)
        return broadcast(id, "The cry cuts off in mid-note. It was a recording, set to repeat. Go back to the junction and follow the collector south through the settling chamber.")
    end
    if readData(key(id, "eastCut")) ~= 1 then return tell(p, "Disconnect the east caller first.") end
    if index == 20 then
        if readData(key(id, "southCut")) == 1 then return tell(p, "The outfall gate holds the last transmission.") end
        if guarded(id, "spillway") then return tell(p, "The den warden and its pack guard the south caller.") end
        writeData(key(id, "southCut"), 1)
        return broadcast(id, "The second caller goes quiet. Beneath the recording you hear a woman counting the pauses. Recover the original transmission at the outfall gate.")
    end
    if readData(key(id, "southCut")) ~= 1 then return tell(p, "Disconnect the caller in the spillway first.") end
    if readData(key(id, "outfall")) == 1 then return stoneLift(id, p, true) end
    writeData(key(id, "outfall"), 1)
    for _, member in ipairs(players(id)) do
        if permitted(id, member) then
            writeScreenPlayData(member, D.screenplayName, "warrens", "1")
            ops.progress(id, member)
            tell(member, "A woman's voice. 'Keep the little ones ahead of them. They will follow.' The carrier runs through the Ossuary on Level 27. Use the outfall control again to descend or return to 684.")
        end
    end
end

local function survey(id, index, p)
    if not hasAccess(id, p, "recovered") then return surface(p) end
    if index >= 16 then return wade(id, index, p) end
    if index == 11 then return lowerLine(id, p, false) end
    if index == 13 then
        writeScreenPlayData(p, D.screenplayName, "salvager", "1")
        return tell(p, "A whisper on the recorder. 'One stopped for the little one. Looked right at me. Then a woman counted to three and the rail started singing again and they both climbed.'")
    end
    if index == 12 then
        if readData(key(id, "silenced")) == 1 then return tell(p, "The rail is quiet.") end
        if readData(key(id, "sample")) == 1 then return tell(p, "The repeater lies at the high end of the broken span. Stay on the ledge.") end
        writeData(key(id, "sample"), 1)
        return broadcast(id, "Three low pulses. A pause. Three more. The signal is climbing the supports ahead of the Cthon. Follow the ledge toward the high end of the span and isolate the repeater.")
    end
    if readData(key(id, "sample")) ~= 1 then return tell(p, "Record a reference signal at the survey pickup first.") end
    if index == 14 then
        if readData(key(id, "silenced")) == 1 then return tell(p, "The incoming line runs to the South Drain.") end
        if guarded(id, "tuning_hall") then return tell(p, "The relay tenders keep reconnecting the circuit. Disable the remaining tenders.") end
        writeData(key(id, "silenced"), 1)
        return broadcast(id, "The diaphragms fall silent. A weaker pulse keeps coming up through the drain. Trace it at the interlock beyond the hall.")
    end
    if readData(key(id, "silenced")) ~= 1 then return tell(p, "Isolate the repeater in the tuning hall first.") end
    if readData(key(id, "decoded")) == 1 then return drainLift(id, p, true) end
    writeData(key(id, "decoded"), 1)
    for _, member in ipairs(players(id)) do
        if permitted(id, member) then
            writeScreenPlayData(member, D.screenplayName, "undercroft", "1")
            ops.progress(id, member)
            tell(member, "The pulses match the freight calls. Someone is drawing the Cthon upward from the Warrens, Level 117. Equip a rebreather and use this interlock again to descend.")
        end
    end
end

local function investigate(id, index, p)
    if not hasAccess(id, p, "powered") then return surface(p) end
    if index >= 11 then return survey(id, index, p) end
    if index == 6 then return ride(id, p, false) end
    if index == 7 then
        writeScreenPlayData(p, D.screenplayName, "flat07", "1")
        return tell(p, "A voice crackles through the dust. 'Save me a plate, Venn. They have us shoring up the line again. I can see our window from the last car.'")
    end
    if index == 8 then
        if readData(key(id, "traced")) == 1 then return tell(p, "The calls came through the lower platform, behind the archive.") end
        if guarded(id, "exchange") then return tell(p, "Clear the Cthon from the exchange first.") end
        writeData(key(id, "traced"), 1)
        return broadcast(id, "The passenger line closed a century ago. Someone is still calling empty cars up from below. Clear the nest on the platform behind the archive.")
    end
    if readData(key(id, "traced")) ~= 1 then return tell(p, "Trace the freight calls at the transit archive first.") end
    if index == 9 then
        if guarded(id, "lower_platform") then return tell(p, "The brood warden and its pack guard the nest.") end
        if readData(key(id, "cleared")) == 1 then return end
        writeData(key(id, "cleared"), 1)
        remove(id, "control9")
        return broadcast(id, "The shaft is clear. Recover the destination log from Lower Line Control beside the shutter.")
    end
    if index == 10 then
        if readData(key(id, "cleared")) ~= 1 then return tell(p, "The nest is blocking the lower line.") end
        if readData(key(id, "recovered")) == 1 then return lowerLine(id, p, true) end
        writeData(key(id, "recovered"), 1)
        for _, member in ipairs(players(id)) do
            if permitted(id, member) then
                writeScreenPlayData(member, D.screenplayName, "buriedCity", "1")
                ops.progress(id, member)
                tell(member, "The last transfer came from the Undercroft, Level 684. A living operator ordered every ascent. The freight manifest lists one passenger, S. Taris, and a consignment of mask filters. Use Lower Line Control again to descend to 684.")
            end
        end
    end
end

local courtRecord = {
    [3] = {"the supper shop on the west side", "Last order, Apartment 07. Two hot suppers. Venn returned for eighteen more. The cook took a promise in place of credits."},
    [4] = {"the parcel lockers behind the shop", "Eighteen school satchels checked in by Venn. One parcel went out. Venn's window lamp, delivered to Apartment 12."},
    [5] = {"Apartment 12 through the east lobby", "A neighbor whispers. 'Venn, I put your lamp in the window like you asked. Three short flashes. I can see him slowing down.'"},
    [6] = {"the creche beside the east lobby", "Evacuation roll. Eighteen children remain after the final departure. Someone has added a line by hand. 'Walk them to the platform in pairs. Bring their coats.'"},
}

local function courtStatus(id, p)
    local missing = {}
    for i = 3, 6 do
        if readData(key(id, "courtLog" .. i)) == 0 then missing[#missing+1] = courtRecord[i][1] end
    end
    if #missing > 0 then
        return tell(p, "Window Court. " .. (4 - #missing) .. "/4 records found. Check " .. table.concat(missing, ", ") .. ".")
    end
    if readData(key(id, "courtLog7")) == 0 then return tell(p, "All four records recovered. Use Line Nine Dispatch at the far end of the court.") end
    return tell(p, "Board the last car. The conductor log is at the east end. The west passage returns to Apartment 07.")
end

local function visitDistrict(id, index, p)
    if not D.districts[id] or not permitted(id, p) or not hasAccess(id, p, "powered") then return end
    if index == 0 then
        if not loadDistrict(id) then return tell(p, "The rear gallery is sealed. The lower line is still open.") end
        local c = named(id, "rear_gallery")
        if not c then return end
        travel(p, (oid(p) % 5 - 2) * .82, .035, 75, oid(c))
        tell(p, "The Forgotten Residential District. The last tram left eighteen children behind. Find out where they went. This gallery returns to Apartment 07.")
        return courtStatus(id, p)
    end
    if readData(key(id, "districtOpen")) ~= 1 then return end
    if index == 1 or index == 9 then
        local c = named(id, "flat_07")
        if not c then return surface(p) end
        travel(p, -23.4, .035, 19 + (oid(p) % 5 - 2) * .63, oid(c))
        return tell(p, "Apartment 07. The exchange and lower line lie beyond the viaduct.")
    end
    if index == 2 then return courtStatus(id, p) end
    if index == 8 then
        if readData(key(id, "courtLog7")) ~= 1 then return courtStatus(id, p) end
        tell(p, "The voice from Apartment 07. 'I saw our window, Venn. Three flashes. Came back on the maintenance rail.' A child interrupts. 'You missed one!' Then Venn laughs. 'Count the driver, love. Twenty.'")
        local ghost = CreatureObject(p):getPlayerObject()
        if not ghost then return end
        if not PlayerObject(ghost):hasBadge(141) then PlayerObject(ghost):awardBadge(141) end
        if readScreenPlayData(p, D.screenplayName, "courtDish") ~= "1" then
            local bag = CreatureObject(p):getSlottedObject("inventory")
            if not bag or SceneObject(bag):isContainerFullRecursive() or not giveItem(bag, "object/tangible/furniture/decorative/crsc_window_court_dish.iff", -1) then
                return tell(p, "Make room in your inventory and replay the log to recover Venn's supper bowl.")
            end
            writeScreenPlayData(p, D.screenplayName, "courtDish", "1")
            tell(p, "You recover Venn's supper bowl. The crew passage at the other end of the car leads back to Apartment 07.")
        end
        return
    end
    if index == 7 then
        for i = 3, 6 do if readData(key(id, "courtLog" .. i)) == 0 then return courtStatus(id, p) end end
    end
    local field = key(id, "courtLog" .. index)
    local line = index == 7 and "Dispatch corrected. An unscheduled car reached the upper shelter. Nineteen passengers and one driver, all accounted for. The conductor log is still in the car." or courtRecord[index][2]
    if readData(field) == 1 then
        tell(p, line)
    else
        for i, row in ipairs(districtMobs) do
            if row[1] == districtControls[index][1] then
                local mob = ref(key(id, "courtMob" .. i))
                if mob and not CreatureObject(mob):isDead() then return tell(p, "Clear the " .. row[6] .. " from this area before using the terminal.") end
            end
        end
        writeData(field, 1)
        for _, member in ipairs(players(id)) do
            local root = SceneObject(member):getRootParent()
            if root and oid(root) == D.districts[id] and permitted(id, member) then
                tell(member, line)
                courtStatus(id, member)
            end
        end
        return
    end
    return courtStatus(id, p)
end

local transitSteps = {
    [3] = {"Set the west brake on the descent before Car One.", "West brake set. The carriage stops slipping."},
    [5] = {"Beyond Car One, take the south bypass around the break. Follow the north spur to the catch relay.", "North catch engaged. The far end of the broken span is holding."},
    [6] = {"Isolate the traction motor inside the east haulage tower.", "Drive isolated. The counterweight is still pulling on the last car."},
}
local function transitHint(id)
    for _, n in ipairs({3, 5, 6}) do
        if readData(key(id, "transitStep" .. n)) == 0 then return transitSteps[n][1] end
    end
    return "Cross Car Two to the end of the line. Secure the emergency winder beside the great wheel."
end

local function transitTell(id, text)
    for _, member in ipairs(players(id)) do
        local root = SceneObject(member):getRootParent()
        if root and oid(root) == D.transits[id] and permitted(id, member) then tell(member, text) end
    end
end

local function visitTransit(id, index, p)
    if not D.transits[id] or not permitted(id, p) or not hasAccess(id, p, "recovered") then return end
    if index == 0 then
        if not loadTransit(id) then return tell(p, "The survey cradle is offline. The overlook is still open.") end
        local c = named(id, "cradle_dock")
        if not c then return end
        travel(p, -162, .035, 32 + (oid(p) % 5 - 2) * .76, oid(c))
        return tell(p, "Line Six. The automatic drive keeps trying to haul a broken train. This cradle returns to the overlook. " .. transitHint(id))
    end
    if readData(key(id, "transitOpen")) ~= 1 then return end
    if index == 1 or index == 9 then
        local c = named(id, "overlook")
        if not c then return surface(p) end
        travel(p, -3 + (oid(p) % 5 - 2) * .76, .035, 35.25, oid(c))
        return tell(p, "Undercroft overlook. The Survey Pickup is beside the rail.")
    end
    if index == 2 then return tell(p, "Line Six inspection order, overdue. " .. transitHint(id)) end
    if index == 4 then
        return tell(p, "Conductor's channel. 'The south walk held. We got all the passengers across. Now get someone onto the north spur before that catch tears out.'")
    end
    if index == 7 then
        return tell(p, "Rescue crew. 'That tapping you hear after every pull? There are people below us. Every time this thing drops another metre, they knock.'")
    end
    if index == 8 then
        for _, n in ipairs({3, 5, 6}) do
            if readData(key(id, "transitStep" .. n)) == 0 then return tell(p, transitHint(id)) end
        end
    elseif not transitSteps[index] then return
    elseif readData(key(id, "transitStep" .. index)) == 1 then return tell(p, transitHint(id)) end

    -- Only the local maintenance units and the final nest guard hold the switches.
    for i, row in ipairs(transitMobs) do
        if row[1] == transitControls[index][1] and row[2] == (index == 8 and "crsc_sump_brute" or "crsc_sump_fault") then
            local mob = ref(key(id, "transitMob" .. i))
            if mob and not CreatureObject(mob):isDead() then return tell(p, row[7] .. " is still guarding the controls.") end
        end
    end
    if index ~= 8 then
        writeData(key(id, "transitStep" .. index), 1)
        return transitTell(id, transitSteps[index][2] .. " " .. transitHint(id))
    end
    if not ref(key(id, "transitBeacon")) then
        local c = named(id, "dead_end")
        if not c then return end
        local beacon = spawnSceneObject(zone, "object/tangible/furniture/decorative/crsc_line_six_beacon.iff", 138, .035, -103, oid(c), 0)
        if not beacon or SceneObject(beacon):getParentID() ~= oid(c) then
            if beacon then SceneObject(beacon):destroyObjectFromWorld() end
            return tell(p, "The signal failed. Try the winder again.")
        end
        writeData(key(id, "transitBeacon"), oid(beacon))
        transitTell(id, "The last pawl drops into place. Blue lamps come on around the wheel. Far below, three knocks. After a pause, three more. Each crew member can sign off at the winder.")
    end
    local ghost = CreatureObject(p):getPlayerObject()
    if not ghost then return end
    if not PlayerObject(ghost):hasBadge(142) then PlayerObject(ghost):awardBadge(142) end
    if readScreenPlayData(p, D.screenplayName, "lineSixCar") ~= "1" then
        local bag = CreatureObject(p):getSlottedObject("inventory")
        if not bag or SceneObject(bag):isContainerFullRecursive() or not giveItem(bag, "object/tangible/furniture/decorative/crsc_line_six_model.iff", -1) then
            return tell(p, "Make room in your inventory and use the winder again to collect the miniature transit car.")
        end
        writeScreenPlayData(p, D.screenplayName, "lineSixCar", "1")
        tell(p, "You recover a miniature Line Six carriage from the operator's locker.")
    end
    return tell(p, "Line Six secured. The return cradle is on the northwest corner of this platform.")
end

local marketSteps = {
    [3] = {"crsc_market_matron", "A regulator from the fish hall. The needle still moves."},
    [5] = {"crsc_sump_brute", "The inner wrap is dry. There is enough filter cloth here for months."},
    [6] = {"crsc_market_keeper", "The intake wheel shudders. You hear water moving in the pipes back on Kettle Row."},
}
local function marketHint(id)
    if ref(key(id, "marketBeacon")) then return "The still is running. Collect a lantern at the still on Kettle Row." end
    local fish = readData(key(id, "marketStep3")) == 1
    local cloth = readData(key(id, "marketStep5")) == 1
    if not fish and not cloth then return "Take the west ramp for a regulator in the fish hall and the east ramp for filter cloth. Both stores are at the south ends of the halls." end
    if not fish then return "Find the refrigeration manifold at the south end of the west fish hall." end
    if not cloth then return "Find the sealed stock locker at the south end of the east cloth hall." end
    if readData(key(id, "marketStep6")) == 0 then return "Go south through Kettle Row. Clear the intake beneath the great wheel and prime the line." end
    return "Restart the communal still on the east side of Kettle Row."
end

local function marketTell(id, text)
    for _, member in ipairs(players(id)) do
        local root = SceneObject(member):getRootParent()
        if root and oid(root) == D.markets[id] and permitted(id, member) then tell(member, text) end
    end
end

local function visitMarket(id, index, p)
    if not D.markets[id] or not permitted(id, p) or not hasAccess(id, p, "decoded") then return end
    if not sealed(id, p) then return drainLift(id, p, false) end
    if index == 0 then
        if not loadMarket(id) then return tell(p, "The towline is slack. Try again from Quiet Bend.") end
        local c = named(id, "tow_landing")
        if not c then return end
        travel(p, (oid(p) % 5 - 2) * .76, 2.435, 60, oid(c))
        return tell(p, "Lantern Quay. Keep your mask on. The still supplies drinking water to forty families. " .. marketHint(id))
    end
    if readData(key(id, "marketOpen")) ~= 1 then return end
    if index == 1 or index == 9 then
        local c = named(id, "quiet_bend")
        if not c then return surface(p) end
        travel(p, -30, .035, 23.8 + (oid(p) % 5 - 2) * .68, oid(c))
        return tell(p, "Quiet Bend. The field recorder is beside the towline.")
    end
    if index == 2 then
        if ref(key(id, "marketBeacon")) then return tell(p, "Full measures today. Bring a clean vessel. " .. marketHint(id)) end
        return tell(p, "One cup per household. The last line is scratched into the board. 'If you can fix a still, we can pay in light.' " .. marketHint(id))
    end
    if index == 4 then
        return tell(p, "Last sale before the flood. Two silverfin, one string of lamp cells. Paid in full. A child's hand has added, 'We still owe them the fish.'")
    end
    if index == 7 then
        return tell(p, "A woman's voice cuts through the static. 'We moved the whole row upstairs. Look for the blue light over the still. I'll leave a place for you.'")
    end
    if index == 6 or index == 8 then
        if readData(key(id, "marketStep3")) == 0 or readData(key(id, "marketStep5")) == 0
            or (index == 8 and readData(key(id, "marketStep6")) == 0) then return tell(p, marketHint(id)) end
    end
    local step = marketSteps[index]
    if step then
        if readData(key(id, "marketStep" .. index)) == 1 then return tell(p, marketHint(id)) end
        for i, row in ipairs(marketMobs) do
            if row[1] == marketControls[index][1] and row[2] == step[1] then
                local mob = ref(key(id, "marketMob" .. i))
                if mob and not CreatureObject(mob):isDead() then return tell(p, row[7] .. " is still guarding the equipment.") end
            end
        end
        writeData(key(id, "marketStep" .. index), 1)
        return marketTell(id, step[2] .. " " .. marketHint(id))
    end
    if index ~= 8 then return end
    if not ref(key(id, "marketBeacon")) then
        local c = named(id, "kettle_row")
        if not c then return end
        local beacon = spawnSceneObject(zone, "object/tangible/furniture/decorative/crsc_quay_beacon.iff", 11, 2.435, -64, oid(c), 0)
        if not beacon or SceneObject(beacon):getParentID() ~= oid(c) then
            if beacon then SceneObject(beacon):destroyObjectFromWorld() end
            return tell(p, "The pilot light failed. Try the still again.")
        end
        writeData(key(id, "marketBeacon"), oid(beacon))
        marketTell(id, "Blue light spills across Kettle Row. Nara pours out the first cup, rinses it and fills it again. 'That one is for the line tender.' Each of you can collect a lantern at the still.")
    end
    local ghost = CreatureObject(p):getPlayerObject()
    if not ghost then return end
    if not PlayerObject(ghost):hasBadge(143) then PlayerObject(ghost):awardBadge(143) end
    if readScreenPlayData(p, D.screenplayName, "quayLantern") ~= "1" then
        local bag = CreatureObject(p):getSlottedObject("inventory")
        if not bag or SceneObject(bag):isContainerFullRecursive() or not giveItem(bag, "object/tangible/furniture/decorative/crsc_quay_lantern.iff", -1) then
            return tell(p, "Make room in your inventory and use the winder again to collect the miniature market car.")
        end
        writeScreenPlayData(p, D.screenplayName, "quayLantern", "1")
        tell(p, "Nara gives you a salvaged lantern from the old quay.")
    end
    return tell(p, "The still is running. The porters' towline in the northwest corner of Kettle Row leads to Quiet Bend.")
end

local function visitShrine(id, index, p)
    if not hasAccess(id, p, "register") or not sealed(id, p) then
        return tell(p, "Check your air seal before going any farther.")
    end
    if index <= 3 then
        local clues = {
            "A surveyor cut away the destination, but the grooves of the route run on beneath the scar. Someone kept maintaining this line long after the trains stopped.",
            "The mason has marked two ages of stone. The pale piers were driven down on either side of an older vault. Even the test borings stop short of its roof.",
            "A broken Jedi crest. You are beneath the foundations of the Temple, now the Imperial Palace. A single trail of wet bootprints crosses the dust.",
        }
        writeScreenPlayData(p, D.screenplayName, "shrineSeal" .. index, "1")
        return tell(p, clues[index])
    end
    if index ~= 4 then return end
    local ghost = CreatureObject(p):getPlayerObject()
    if not ghost then return end
    if not PlayerObject(ghost):hasBadge(144) then PlayerObject(ghost):awardBadge(144) end
    if readScreenPlayData(p, D.screenplayName, "shrineCast") ~= "1" then
        local bag = CreatureObject(p):getSlottedObject("inventory")
        if not bag or SceneObject(bag):isContainerFullRecursive() or not giveItem(bag, "object/tangible/furniture/decorative/crsc_shrine_depths_rubbing.iff", -1) then
            return tell(p, "Make room in your inventory and touch the holocron again to collect a cast of the foundation seal.")
        end
        writeScreenPlayData(p, D.screenplayName, "shrineCast", "1")
        tell(p, "You take a cast of the broken seal at the base of the holocron.")
    end
    for i = 1, 3 do
        if readScreenPlayData(p, D.screenplayName, "shrineSeal" .. i) ~= "1" then
            return tell(p, "The holocron stays shut. Water still glistens in the last bootprint. There is no trail leading back.")
        end
    end
    ops.watcher(id, p)
    return tell(p, "In the polished stone you see the old line, the untouched vault and the Temple rising over it. A gloved hand closes over yours. The reflection clears. You are alone.")
end

local function operate(id, index, spec, p)
    if index == 0 then return D:selectCopy(ref(key(id, "control0")), p) end
    if index == 1 or index == 5 or not permitted(id, p) then return surface(p) end
    if index > shrineOffset then return visitShrine(id, index - shrineOffset, p) end
    if index > marketOffset then return visitMarket(id, index - marketOffset, p) end
    if index > transitOffset then return visitTransit(id, index - transitOffset, p) end
    if index > districtOffset then return visitDistrict(id, index - districtOffset, p) end
    if index > #controls then return visitSky(id, index - #controls, p) end
    if index >= 6 then return investigate(id, index, p) end
    if index == 2 or index == 3 then
        if guarded(id, spec[1]) then return tell(p, "The Cthon are still guarding this nest.") end
        if readData(key(id, "nest" .. index)) ~= 0 then return end
        writeData(key(id, "nest" .. index), 1)
        remove(id, "control" .. index)
        if readData(key(id, "nest" .. (5-index))) == 0 then
            broadcast(id, "Nest destroyed. Clear the other intake gallery.")
        else
            broadcast(id, "Both nests destroyed. Clear the relay room and restore freight power.")
        end
    elseif index == 4 then
        if readData(key(id, "powered")) == 1 then return ride(id, p, true) end
        if readData(key(id, "nest2")) + readData(key(id, "nest3")) ~= 2 then
            return tell(p, "The intake sensors are blocked. Destroy both nests first.")
        end
        if guarded(id, "relay") then return tell(p, "Clear the Cthon from the relay room first.") end
        writeData(key(id, "powered"), 1)
        for _, member in ipairs(players(id)) do
            if permitted(id, member) then
                writeScreenPlayData(member, D.screenplayName, "distribution", "1")
                ops.progress(id, member)
                tell(member, "Level 3286 secured. The log shows hundreds of unscheduled ascents. Every override came from below, signed by the same cracked voiceprint. Three notes precede it. Use this relay again to descend to Level 2117.")
            end
        end
    end
end

CoruscantDescentMenu = {}
-- Only the six registered down controls can issue a QA ride.
local qaLifts = {
    [4]  = {2117, ride},
    [10] = {684, lowerLine},
    [15] = {117, drainLift},
    [21] = {27, stoneLift},
    [25] = {5, refugeLift},
    [30] = {4, nestLift},
}

function CoruscantDescentMenu:fillObjectMenuResponse(item, menu, p)
    if not canUse(item, p) then return end
    local id, index, spec = identify(item)
    if not spec then return end
    local label = spec[8]
    if index == 18 and D.markets[id] and permitted(id, p) and hasAccess(id, p, "decoded") then
        LuaObjectMenuResponse(menu):addRadialMenuItem(26, 3, "Follow the towline to the Drowned Market")
    end
    if index == 12 and D.transits[id] and permitted(id, p) and hasAccess(id, p, "recovered") then
        LuaObjectMenuResponse(menu):addRadialMenuItem(25, 3, "Take the cradle to the Suspended Transit Line")
    end
    if index == 7 and D.districts[id] and permitted(id, p) and hasAccess(id, p, "powered") then
        LuaObjectMenuResponse(menu):addRadialMenuItem(24, 3, "Explore the Forgotten Residential District")
    end
    if index == 24 and D.skies[id] and permitted(id, p) and hasAccess(id, p, "outfall") then
        LuaObjectMenuResponse(menu):addRadialMenuItem(23, 3, "Take survey tram to the Forgotten Sky")
    end
    if index == 4 and readData(key(id, "powered")) == 1 then label = "Descend to Level 2117" end
    if index == 10 and readData(key(id, "recovered")) == 1 then
        label = "Descend to Level 684"
        LuaObjectMenuResponse(menu):addRadialMenuItem(21, 3, "Return to Level 3286")
    end
    if index == 15 and readData(key(id, "decoded")) == 1 then
        label = "Descend to Level 117"
        LuaObjectMenuResponse(menu):addRadialMenuItem(21, 3, "Return to Level 2117")
    end
    if index == 21 and readData(key(id, "outfall")) == 1 then
        label = "Descend to Level 27"
        LuaObjectMenuResponse(menu):addRadialMenuItem(21, 3, "Return to Level 684")
    end
    if index == 25 and readData(key(id, "register")) == 1 then label = "Descend to Level 5" end
    if index == 27 and readData(key(id, "airflow")) == 1 then label = "Answer Veya" end
    if index == 30 and readData(key(id, "refuge")) == 1 then label = "Descend to Level 4" end
    if index == 31 and readData(key(id, "complete")) == 1 then
        LuaObjectMenuResponse(menu):addRadialMenuItem(21, 3, "Return to the Sump")
    end
    if index == 34 then
        if readData(key(id, "complete")) == 1 then label = "Check the silent line"
        elseif readData(key(id, "battle")) == 1 then label = "Check the caller"
        elseif listener(id, p) and readData(listener(id, p)) == 1 then
            label = "Sever the call (combat)"
        end
    end
    LuaObjectMenuResponse(menu):addRadialMenuItem(20, 3, label)
    local lift = qaLifts[index]
    if lift and permitted(id, p) and godMode(p) then
        LuaObjectMenuResponse(menu):addRadialMenuItem(22, 3, "QA - Bypass to Level " .. lift[1])
    end
end

function CoruscantDescentMenu:handleObjectMenuSelect(item, p, option)
    if (option == 20 or option == 21 or option == 22 or option == 23 or option == 24 or option == 25 or option == 26) and canUse(item, p) then
        local id, index, spec = identify(item)
        if option == 26 then
            if index == 18 then visitMarket(id, 0, p) end
        elseif option == 25 then
            if index == 12 then visitTransit(id, 0, p) end
        elseif option == 24 then
            if index == 7 then visitDistrict(id, 0, p) end
        elseif option == 23 then
            if index == 24 then visitSky(id, 0, p) end
        elseif option == 22 then
            local lift = qaLifts[index]
            if lift and permitted(id, p) and godMode(p) then
                writeData(key(id, "qaRide:" .. oid(p)), 1)
                lift[2](id, p, true)
            end
        elseif option == 21 then
            if index == 31 and permitted(id, p) then finale(id, index, p, true) end
            if index == 21 and permitted(id, p) and readData(key(id, "outfall")) == 1 then drainLift(id, p, false) end
            if index == 15 and permitted(id, p) and readData(key(id, "decoded")) == 1 then lowerLine(id, p, false) end
            if index == 10 and permitted(id, p) and readData(key(id, "recovered")) == 1 then ride(id, p, false) end
        elseif spec then
            operate(id, index, spec, p)
        end
    end
    return 0
end

local function unlocked(id, root, p)
    if root == id or qaActive(id, p) then return true end
    if readData(key(id, "powered")) ~= 1 then return false end
    if root == D.cities[id] then return true end
    if root == D.districts[id] then return readData(key(id, "districtOpen")) == 1 end
    if readData(key(id, "recovered")) ~= 1 then return false end
    if root == D.depths[id] then return true end
    if root == D.transits[id] then return readData(key(id, "transitOpen")) == 1 end
    if readData(key(id, "decoded")) ~= 1 then return false end
    if root == D.warrens[id] then return true end
    if root == D.markets[id] then return readData(key(id, "marketOpen")) == 1 end
    if readData(key(id, "outfall")) ~= 1 then return false end
    if root == D.ossuaries[id] then return true end
    if root == D.skies[id] then return readData(key(id, "skyOpen")) == 1 end
    if readData(key(id, "register")) ~= 1 then return false end
    return root == D.refuges[id] or (root == D.nests[id] and readData(key(id, "refuge")) == 1)
end

function D:playerLoggedIn(p)
    if not p or SceneObject(p):getZoneName() ~= zone then return end
    local root = SceneObject(p):getRootParent()
    if not root then return end
    local id = runFor(oid(root))
    if not id then return end
    if not permitted(id, p) or not unlocked(id, oid(root), p) then
        surface(p)
    elseif (oid(root) == D.warrens[id] or oid(root) == D.ossuaries[id] or oid(root) == D.refuges[id] or oid(root) == D.nests[id] or oid(root) == D.skies[id] or oid(root) == D.markets[id]) and not sealed(id, p) then
        drainLift(id, p, false)
    else
        ops.progress(id, p)
        writeData(key(id, "last"), os.time())
    end
end

local function service(id, now)
    local expiry = readData(key(id, "until"))
    if expiry == 0 then
        -- Recover a character restored to an old cell after a process restart.
        for _, p in ipairs(players(id)) do surface(p) end
        return
    end
    if now >= expiry then return reset(id) end
    local present, inRefuge = false, false
    for _, p in ipairs(players(id)) do
        local root = SceneObject(p):getRootParent()
        if permitted(id, p) and root and unlocked(id, oid(root), p) then
            if (oid(root) == D.warrens[id] or oid(root) == D.ossuaries[id] or oid(root) == D.refuges[id] or oid(root) == D.nests[id] or oid(root) == D.skies[id] or oid(root) == D.markets[id]) and not sealed(id, p) then
                drainLift(id, p, false)
                tell(p, "Your air seal failed. Emergency lift to Level 684.")
            end
            if oid(root) == D.refuges[id] then inRefuge = true end
            present = true
        else
            surface(p)
        end
    end
    -- The shrine is physically part of the Refuge. Retry missing scenery without blocking the main lifts.
    if inRefuge and D.refuges[id] == 1494040500 then
        for i, spec in ipairs(shrineControls) do
            if not ref(key(id, "control" .. (shrineOffset + i))) then place(id, shrineOffset + i, spec) end
        end
    end
    if present then
        writeData(key(id, "last"), now)
    elseif now - readData(key(id, "last")) >= D.idleSeconds or readData(key(id, "complete")) == 1 then
        reset(id)
    end
end

function D:pulse(_, run)
    if not isZoneEnabled(zone) or tonumber(run) ~= readData(key(self.hoist, "run")) then return end
    local now = os.time()
    if now >= readData(key(self.hoist, "service")) then
        if not place(self.hoist, 0, entrance) then
            print("CoruscantDescent: waiting for the Sump hoist cell or control")
        end
        ops.engineer()
        for _, id in ipairs(self.copies) do service(id, now) end
        writeData(key(self.hoist, "service"), now + 10)
    end
    for _, id in ipairs(self.copies) do
        ops.tick(id, now)
        migration(id, now)
        if D.skies[id] then skyTick(id, now) end
    end
    for _, p in ipairs(players(self.hoist)) do
        local request = key(oid(p), "request")
        local id = readData(request)
        if id ~= 0 then
            deleteData(request)
            if readData(key(oid(p), "requestUntil")) >= now then admit(id, p) end
            deleteData(key(oid(p), "requestUntil"))
        end
    end
    createEvent(1000, self.screenplayName, "pulse", nil, run)
end

function D:start()
    if not isZoneEnabled(zone) then return end
    local run = readData(key(self.hoist, "run")) + 1
    writeData(key(self.hoist, "run"), run)
    deleteData(key(self.hoist, "service"))
    self:pulse(nil, tostring(run))
end
