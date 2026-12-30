-- The same names identify screenplay states, stable journal rows and field interactions.
local W = {}
W.stories = {
	spirit = {title = "The Spirit of Appenza", key = "quest/aldera_spirit_of_appenza", giver = "pilgrim",
		item = "loot/quest/wind_crystal", reward = "Appenza - The Pilgrim's Wind Crystal"},
	photo = {title = "The Photograph That Never Was", key = "quest/aldera_photograph_that_never_was", giver = "holographer",
		item = "painting/painting_waterfall", reward = "Istabith Falls - Den's Framed Lake Study"},
	wind = {title = "The Wind Riders", key = "quest/aldera_wind_riders", giver = "handler",
		item = "wearables/backpack/backpack_s03", reward = "Wind Riders - Sela's Flight Harness Pack"}
}

W.tasks = {
	spirit = {"ribbons", "echo", "chimes", "refuge", "squall", "cairn", "found", "wonder", "done_wonder", "reason", "done_reason"},
	photo = {"wide", "double", "detail", "regular", "visitor", "campsite", "projector", "restore", "done_restore",
		"return_plate", "done_plate", "leave", "done_leave"},
	wind = {"tracks", "leaf", "willow", "net", "soothe", "harness", "tend", "poachers", "saddle", "release", "flight", "done_flight"}
}
W.forks = {reason = "found", return_plate = "projector", leave = "projector"}
W.contacts = {
	pilgrim = {"spirit", "firstSnow:3"}, child = {"spirit", "summit:1"},
	holographer = {"photo", "firstSnow:1"}, regular = {"photo", "grove:1"}, visitor = {"photo", "firstSnow:2"},
	handler = {"wind", "flight:1"}
}
W.talks = {
	spirit = {who = "pilgrim", take_spirit = "ribbons"},
	found = {who = "child", keep_story = "wonder", compare_tracks = "reason"},
	wonder = {who = "pilgrim", wonder_reward = "done_wonder"},
	reason = {who = "pilgrim", reason_reward = "done_reason"},
	photo = {who = "holographer", take_photo = "wide"},
	regular = {who = "regular", glass = "visitor"},
	visitor = {who = "visitor", tea = "campsite"},
	restore = {who = "holographer", restore_reward = "done_restore"},
	return_plate = {who = "holographer", plate_reward = "done_plate"},
	leave = {who = "holographer", leave_reward = "done_leave"},
	wind = {who = "handler", take_wind = "tracks"},
	flight = {who = "handler", flight_reward = "done_flight"}
}
W.followups = {
	done_restore = {visitor = "still_here"}, done_plate = {visitor = "at_home"}, done_leave = {visitor = "anniversary"}
}

W.objectives = {
	ribbons = {1734, -1462, "Pilgrim's basket", "Take the southeast path past the city. Search the offerings at the foot of Appenza for Lio's blue ribbon."},
	echo = {1900, -1506, "Caller stone", "Read the first riddle on the lamp above the southern switchback. What speaks only when spoken to?"},
	chimes = {2108, -1454, "Wind chimes", "Climb east along the southern shoulder. Solve the second riddle at the hanging chimes."},
	refuge = {2210, -1400, "Pilgrims' fire", "A whiteout is closing in. Secure the windbreak at the old fire ring on the ridge."},
	squall = {2210, -1400, "Shelter", "Stay on foot within six meters of the fire for nine seconds. If interrupted, secure the windbreak again."},
	cairn = {2302, -1340, "Summit lantern", "Inspect the last lantern on the shoulder below the summit. Lio marked the trail with blue wool."},
	found = {2328, -1320, "Lio", "Go around the north side of the summit lantern. Speak to Lio and call the rescue team."},
	wonder = {1115, -1345, "Pava Renn", "Tell Pava Renn at First Snow what Lio remembers about the stranger."},
	reason = {1115, -1345, "Pava Renn", "Bring Lio's account of the tracks and the rescue signal to Pava Renn at First Snow."},

	wide = {1758, -784, "Istabith - lake view", "Use the first survey camera on the west bank. Match Den's wide plate with the entire lake in frame."},
	double = {1822, -934, "Istabith - double image", "At the second camera, south along the shore, place the waterline across the middle of the frame."},
	detail = {1948, -996, "Istabith - close study", "Use the third camera uphill along the south bank. Focus on the woman's hand in the spray."},
	regular = {1194, -1213, "Rell in Whisper Grove", "Ask Rell, the elder at Whisper Grove, who wore the ring with two little moons."},
	visitor = {1120, -1348, "Vina at First Snow", "Speak to Vina, the Lake District visitor beside Den at First Snow. Ask about her parents' anniversary."},
	campsite = {1738, -894, "Abandoned campsite", "Search the cold hearth on the west bank of the lake. Look for the brass tea tin."},
	projector = {1768, -864, "Hidden projector", "Follow the buried cable northeast. Examine the anniversary projector and decide what to do with it."},
	restore = {1119, -1346, "Den Varo", "Tell Den at First Snow that you restored the anniversary recording."},
	return_plate = {1119, -1346, "Den Varo", "Return to Den at First Snow to put the memory plate in Vina's hands."},
	leave = {1119, -1346, "Den Varo", "Tell Den at First Snow why the projector and its location should stay private."},

	tracks = {702, -836, "Snapped line", "Follow the north shore west from the starport. Look for a snapped poacher's line above the water."},
	leaf = {550, -812, "Silverleaf", "Gather silverleaf for the cut, leaving the roots intact."},
	willow = {460, -934, "River willow", "Collect pliable willow bark on the western shore for a splint and a soft guiding loop."},
	net = {298, -894, "Poacher's cache", "Dismount and open the net at the cache west of the stream. Be ready to face two poachers."},
	soothe = {298, -894, "Calm the thranta", "At the cache, choose how to calm the injured great thranta. Creature Handlers can approach it directly."},
	harness = {298, -894, "Make a harness", "Use the cache to weave a padded guiding loop from the willow and net cord. Leave both wings free."},
	tend = {298, -894, "Treat the wing", "Use the cache to dress the cut with silverleaf and splint the injured wing."},
	poachers = {298, -894, "Defend the thranta", "Defeat both poachers near your thranta. Stay on foot and keep it within sight."},
	saddle = {260, -886, "The wind gauge", "Walk west with the thranta. Wait for it at the low pass, then check the wind gauge."},
	release = {212, -848, "The rising air", "Lead the thranta northwest to its herd. Wait for it to reach the flight marker, then release it into the updraft."},
	flight = {1118, -1160, "Sela Tor", "Report the reunion to Sela Tor outside the southwest corner of the starport."}
}

local lamp = "all/frn_all_lamp_free_s01_lit"
local camera = "all/frn_all_data_terminal_free_s2"
W.sites = {
	ribbons = {story="spirit", model="decorative/basket_closed", label="Pilgrims' offerings"},
	echo = {story="spirit", model=lamp, label="Caller stone - I speak when spoken to, with no tongue of my own"},
	chimes = {story="spirit", model="ep3_rewards/wke_windchime", label="Chimes - I carry a voice but leave no tracks",
		angle=90, lift=0.18, support={path="object/tangible/furniture/all/frn_all_theed_arch_s02.iff", dz=-0.26}},
	refuge = {story="spirit", model="decorative/campfire", label="Appenza windbreak - pilgrims' fire",
		support={path="object/static/structure/general/rock_forestriverrock_lg.iff", dx=-1, dy=2.5, dz=0.28, angle=-45}},
	cairn = {story="spirit", model=lamp, label="Summit lantern - blue wool on the latch"},

	wide = {story="photo", model=camera, label="Istabith camera I - The whole lake", angle=-70},
	double = {story="photo", model=camera, label="Istabith camera II - Two skies", angle=-15},
	detail = {story="photo", model=camera, label="Istabith camera III - A hand in the spray", angle=-10},
	campsite = {story="photo", model="decorative/campfire", label="The old anniversary camp"},
	projector = {story="photo", model="decorative/crsc_sky_projector", lift=-0.095, label="Concealed anniversary projector"},

	tracks = {story="wind", model="decorative/basket_closed", label="Coil of snapped line"},
	leaf = {story="wind", model="wod_themepark/wod_themepark_herb_01", angle=120, label="Silverleaf"},
	willow = {story="wind", model="wod_themepark/wod_themepark_herb_06", label="River willow"},
	net = {story="wind", model="all/frn_all_toolchest_lg_s01", label="Poachers' net and tackle"},
	saddle = {story="wind", model="all/frn_all_lamp_free_s03_lit", label="Pass wind gauge"},
	release = {story="wind", model=lamp, label="Wind Riders' flight marker"}
}

-- Each camera is fixed to an old photographic viewpoint. The operator
-- matches the original composition using the lens controls at the station.
W.choices = {
	ribbons = {
		{"Search the offerings for blue wool", "echo", "Two knots, one end neatly cut. Someone has tied the other end to a trail of little bells. A pale figure waits above you."}
	},
	echo = {
		{"Answer with a footprint", nil, "Your boot leaves a print. From across the ravine comes the sound of a second boot."},
		{"Answer with an echo", "chimes", "You call Lio's name. The mountain calls it back, then a chime answers higher up."},
		{"Answer with a bell", nil, "The bell has a tongue of its own. Try calling out."}
	},
	chimes = {
		{"The wind", "refuge", "The white cords point to a fire ring. A gust swallows the trail in blowing snow. Get to the windbreak!"},
		{"The snow", nil, "Snow covers tracks. What sets these bells moving?"},
		{"A pilgrim", nil, "Even the lightest step leaves a print in fresh snow."}
	},
	refuge = {
		{"Light the exposed ridge beacon", nil, "The match blows out. The windbreak has come loose on the uphill side."},
		{"Tie down the windbreak and wait", "squall", "You fasten the canvas. Stay close to the fire until the gust passes."}
	},
	cairn = {
		{"Follow the blue wool around the north face", "found", "A child's tracks lead around the lantern. A second set stops at its base. Someone beyond the crest calls for help."}
	},
	wide = {
		{"Frame the upper cascade alone", nil, "The negative has a strip of shoreline at the bottom. Open the lens."},
		{"Use the wide lens and include the shore", "double", "Plate one. At the water's edge a woman raises a cup to someone outside the frame. Den's oldest print shows the same gesture."}
	},
	double = {
		{"Split the frame at the waterline", "detail", "Plate two. The clouds and the falls appear twice. The woman appears only once. Look closely at her hand."},
		{"Crop out the reflection", nil, "The mark on the viewfinder divides the frame in half. Include the reflected sky."}
	},
	detail = {
		{"Focus on the falling water", nil, "Every drop comes into focus. Her hand is still a blur."},
		{"Focus on the hand holding the cup", "regular", "Plate three. Two little silver moons on a ring. Den left a note on the lens cap. 'Rell in Whisper Grove used to make those.'"}
	},
	campsite = {
		{"Open the brass tin beneath the ashes", "projector", "Two cups, one chipped. A dedication reads, 'Nemi, I still bring two.' A braided power cable runs northeast under the grass."}
	},
	projector = {
		{"Replace the failing cell", "restore", "A woman raises her cup. A voice behind the lens says, 'Same time next year?' She laughs and nods."},
		{"Remove the plate for Vina", "return_plate", "You wrap the plate in the lens cloth. The little counter stops on their forty-third anniversary."},
		{"Cover the projector and leave it alone", "leave", "You replace the grass over the cable. Somewhere in the spray a cup touches a saucer."}
	},
	tracks = {
		{"Inspect the cut line and wing marks", "leaf", "A wide fin has scored the mud. Poachers have strung the shore with fine wire. Gather silverleaf and soft willow before following the tracks west."}
	},
	leaf = {
		{"Pull up the root", nil, "The sap at the root stings. Sela asked for the soft leaves."},
		{"Pick the soft silver tips", "willow", "You crush the leaves between your fingers. The juice forms a cool dressing."}
	},
	willow = {
		{"Strip a fallen switch for bark and a splint", "net", "The wet bark bends without breaking. A great thranta is struggling in a net by a cache to the west."}
	},
	net = {{"Lift the net clear of the wing", "soothe", "The thranta twists away from you, dragging a length of torn net. Use the tackle to steady it."}},
	soothe = {
		{"Shade its eyes with the canvas", "harness", "The thranta grows still. Make a soft guiding loop before you touch its wing."},
		{"Creature Handler - match its breathing", "tend", "Your breath falls into rhythm with its own. It offers the wing without a harness.", "outdoors_creaturehandler_novice"}
	},
	harness = {
		{"Tie the wings together", nil, "The animal must be able to balance. Keep both wings free."},
		{"Pad the net cord with willow bark", "tend", "The guiding loop rests loosely around its shoulders."}
	},
	tend = {
		{"Apply silverleaf and fit the splint", "poachers", "The bleeding stops. Two poachers have come back for their catch!"}
	},
	saddle = {{"Check the wind with the thranta", "release", "The streamer kicks uphill. The herd is calling from the northwest."}},
	release = {{"Remove the splint and signal the herd", "flight", "A long call rolls across the pass. The great thranta tests the wing, catches the rising air and joins its herd."}}
}

-- Different radial IDs prevent replaying the previous step at the same cache.
W.bases = {soothe=21, harness=23, tend=25}
W.cache = {soothe=true, harness=true, tend=true}
return W
