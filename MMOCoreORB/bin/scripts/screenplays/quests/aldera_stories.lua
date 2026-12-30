local Journal = require("managers.quest.journal")
local AlderaJournal = require("screenplays.quests.aldera_journal")
local zone = "alderaan"

AlderaStories = ScreenPlay:new { numberOfActs = 1, screenplayName = "AlderaStories" }
registerScreenPlay("AlderaStories", true)
includeFile("quests/aldera_trail.lua")
includeFile("quests/aldera_reception.lua")
includeFile("quests/aldera_field.lua")
local wild = require("screenplays.quests.aldera_wilds")

-- Only the state name is durable. Field actors and the civilian roster are
-- resolved by their current object IDs, never persisted on a character.
local stories = {
	old = {title = "The Old Ways", key = "quest/aldera_old_ways", giver = "rancher",
		item = "painting/painting_valley_view", reward = "The Old Ways - Berren's framed trail map"},
	star = {title = "A Star Out of Place", key = "quest/aldera_star_out_of_place", giver = "astronomer",
		item = "painting/painting_starmap", reward = "Stargazer of Alderaan - Vey's annotated star chart"},
	encore = {title = "The Empty Encore", key = "quest/aldera_empty_encore", giver = "critic",
		item = "painting/painting_dance_party", reward = "Patron of the Arts - Signed Grand Theater poster"},
	waters = {title = "Still Waters", key = "quest/aldera_still_waters", giver = "keeper",
		item = "painting/painting_waterfall", reward = "Still Waters - Iri and Sol's memorial mosaic"},
	record = {title = "Off the Record", key = "quest/aldera_off_the_record", giver = "reporter",
		item = "painting/painting_cargoport", editions = {
			done_protected = "Aldera Gazette - Two Places at Once",
			done_exposed = "Aldera Gazette - The Driver's Dispatch Slip"
		}},
	machine = {title = "The Machine That Said No", key = "quest/aldera_machine_that_said_no", giver = "mechanic",
		item = "furniture/all/frn_all_toolchest_lg_s01", reward = "B4-N's workshop tool chest"},
	seating = {title = "A Matter of Seating", key = "quest/aldera_matter_of_seating", giver = "envoy",
		item = "furniture/modern/dining_table_modern_style_01", reward = "Honorary Diplomat - Palace dining table"}
}

local contacts = {
	rancher = {"old", "growers:1"}, astronomer = {"star", "orrery:1"},
	critic = {"encore", "theater:1"}, understudy = {"encore", "theater:2"},
	subscriber = {"encore", "salon:2"}, stylist = {"encore", "salon:1"},
	musician = {"encore", "wings:1"}, director = {"encore", "wings:2"}, lead = {"encore", "wings:3"},
	keeper = {"waters", "springs:1"}, painter = {"waters", "springs:5"},
	historian = {"waters", "northSeminar:1"}, archivist = {"waters", "northSeminar:3"},
	reporter = {"record", "eastFoyer:1"}, driver = {"record", "eastFoyer:2"}, registrar = {"record", "clinic:1"},
	coldstore = {"record", "relief:4"}, recorder = {"record", "council:3"},
	mechanic = {"machine", "garage:1", "star", "recorder"}, labdroid = {"machine", "garage:3"},
	labtech = {"machine", "workshop:3"}, injured = {"machine", "emergency:2"},
	envoy = {"seating", "springs:3", "old", "hearing"}, delegate = {"seating", "springs:4"},
	orchardist = {"seating", "growers:2"}, hill = {"seating", "council:4"},
	attache = {"seating", "reception:1"}, secretary = {"seating", "reception:2"}
}

-- Stage names double as the opening pages for dialogue objectives. Only
-- links in the current speaker's row can commit a transition or an award.
local talks = {
	old = {who = "rancher", take_old = "orchard"},
	hearing = {who = "envoy", lease = "lease_report", bypass = "bypass_report", gate_right = "gate_report"},
	lease_report = {who = "rancher", old_reward = "done_lease"},
	bypass_report = {who = "rancher", old_reward = "done_bypass"},
	gate_report = {who = "rancher", old_reward = "done_gate"},
	star = {who = "astronomer", take_star = "sight"},
	recorder = {who = "mechanic", recover = "findings"},
	findings = {who = "astronomer", star_reward = "done_star"},
	encore = {who = "critic", take_encore = "interview"},
	interview = {who = "understudy", ask_patron = "patron"},
	patron = {who = "subscriber", get_cloak = "cloak"},
	cloak = {who = "stylist", collect = "timing"},
	timing = {who = "musician", consult = "cut"},
	cut = {who = "director", persuade = "speech"},
	speech = {who = "lead", return_cloak = "rehearse"},
	rehearse = {who = "understudy", backstage = "lights"},
	rehearse_artist = {who = "understudy", guest = "debut", backstage = "lights"},
	artist_review = {who = "critic", encore_reward = "done_artist"},
	review = {who = "critic", encore_reward = "done_encore"},

	waters = {who = "keeper", take_waters = "filter"},
	sketch = {who = "painter", borrow_sketch = "ledger"},
	ledger = {who = "historian", ask_archive = "names"},
	names = {who = "archivist", take_names = "mosaic"},
	dedication = {who = "keeper", waters_reward = "done_waters"},

	record = {who = "reporter", take_record = "witness"},
	witness = {who = "driver", get_times = "intake"},
	intake = {who = "registrar", inspect_case = "cooler"},
	audit = {who = "coldstore", proof = "edition"},
	edition = {who = "reporter", verify = "invoice", exposed_reward = "done_exposed"},
	invoice = {who = "recorder", certify = "redacted"},
	redacted = {who = "reporter", protected_reward = "done_protected"},

	machine = {who = "mechanic", take_machine = "wake"},
	wake = {who = "labdroid", permission = "bench"},
	repair = {who = "labtech", isolate = "playback"},
	patient = {who = "injured", testimony = "consent"},
	consent = {who = "labdroid", monitor = "lab_report", apprentice = "shop_report"},
	lab_report = {who = "mechanic", lab_reward = "done_lab"},
	shop_report = {who = "mechanic", shop_reward = "done_shop"},

	seating = {who = "envoy", take_seating = "dairy"},
	dairy = {who = "delegate", meet_mara = "sister"},
	sister = {who = "orchardist", meet_tal = "brother"},
	brother = {who = "hill", palace = "mediator"},
	mediator = {who = "attache", get_cards = "briefing"},
	briefing = {who = "secretary", take_cards = "cards"},
	family_report = {who = "envoy", family_reward = "done_family"},
	trade_report = {who = "envoy", trade_reward = "done_trade"}
}

local rancher = {791, -1294, "Berren Vos", "Report the settlement to Berren in the West Association Hall meeting room."}
local review = {960, -1520, "Nilo Brek", "Ask Nilo Brek in the foyer for his review."}
local pell = {868, -1601, "Pell Runo", "Report B4-N's decision to Pell at the south garage."}
local orin = {1245, -1278, "Orin Pel", "Ask Orin at Crown Springs how the reception went."}
local objectives = {
	orchard = {390, -1450, "Orchard cart", "Cross the stream west of Aldera. Inspect the fruit cart on foot and call Mallow."},
	station = {316, -1518, "Abandoned waystation", "Walk Mallow to the station lamp and inspect the brands on its base."},
	bell = {224, -1474, "Herders' alarm bell", "Bring Mallow to the second station. Check the alarm for signs of predators."},
	defend = {224, -1474, "Protect Mallow", "Stay near Mallow and defeat both prowling vorn tigers."},
	charter = {190, -1382, "Old boundary post", "Lift the cap on the last post and make a rubbing of the charter."},
	hearing = {1245, -1278, "Orin Pel", "Take the rubbing to Orin Pel at Crown Springs. Choose a settlement."},
	lease_report = rancher, bypass_report = rancher, gate_report = rancher,

	sight = {1239, -1418, "Orrery sighting stand", "Take a bearing at the stand beside the university orrery."},
	tower = {1000, -1331, "Grand Tower receiver", "Take the Grand Tower lift. Read the east window receiver in the observation lounge."},
	grove = {1191, -1217, "Whisper Grove survey", "At the grove receiver, match the pulse you saw at both stations."},
	beacon = {1802, -1094, "Lost weather platform", "Approach the ridge from the north, above the lake. Check the beacon beside the nesting thranta."},
	recorder = {868, -1601, "Pell Runo", "Ask Pell Runo at the south garage to read the damaged flight recorder."},
	findings = {1235, -1416, "Professor Nira Vey", "Take the recovered migration record to Professor Vey at the orrery."},

	interview = {960, -1520, "Understudy", "Interview the understudy beside Nilo in the theater foyer."},
	patron = {1015, -1432, "Salon Client", "Ask the seated client in the salon about the last shuttle west."},
	cloak = {1015, -1432, "Salon Stylist", "Collect the silver cloak with the little boat from the stylist."},
	timing = {960, -1520, "Pit Musician", "Ask the pit musician beside the left front row to time the scenes."},
	cut = {960, -1520, "Stage Director", "Find the director across the aisle. Cut four minutes from the show."},
	speech = {960, -1520, "Leading Actor", "Persuade the actor beside the director to give up his speech."},
	rehearse = {960, -1520, "Understudy", "Return the cloak to the understudy in the foyer and rehearse the last line."},
	lights = {960, -1520, "Lighting desk", "Use the desk on the left of the auditorium. Hold the pause for one breath."},
	debut = {960, -1520, "Stage microphone", "Dance or play music by the left stage microphone, then use it during your performance."},
	review = review, artist_review = review,

	filter = {1257, -1276, "Spillway service box", "Open the service box beside Tessa. The whistle comes from the left channel."},
	sketch = {1247, -1272, "Landscape Painter", "Show the painted tile to the artist across the basin at Crown Springs."},
	ledger = {1335, -1315, "History Lecturer", "Take the reflection sketch to the history lecturer in the North University seminar room."},
	names = {1335, -1315, "Student Archivist", "Ask the student archivist at the seminar table about the original work crew."},
	mosaic = {1250, -1270, "Mosaic worktable", "Restore the tiles on the table near the painter. Reverse the reflected order of bell, reed, cup."},
	dedication = {1257, -1274, "Tessa Vael", "Help Tessa dedicate the memorial to Iri Daal, potter, and Sol Arren, bellfounder."},

	witness = {1513, -1258, "Relief Driver", "Interview the driver beside Lena in the East Association Hall foyer."},
	intake = {1452, -1383, "Clinic Registrar", "Ask the main hospital's clinic registrar for the arrival time of cooler C-17."},
	cooler = {1452, -1383, "Rejected cooler", "Check the discarded refrigeration unit beside the clinic registrar's desk."},
	audit = {1513, -1258, "Cold Storage Specialist", "Compare the strip with the maintenance certificate in the East Association Hall meeting room."},
	edition = {1513, -1258, "Lena Senn", "Speak to Lena in the foyer. Decide whether to print the dispatch slip or seek public proof."},
	invoice = {1012, -1720, "Council Recorder", "Get the Council Recorder at South Association Hall to certify the workshop test for C-17 at eight."},
	redacted = {1513, -1258, "Lena Senn", "Bring the public invoice to Lena in the East Association Hall foyer."},

	wake = {867, -1602, "B4-N", "Speak to the university lab droid beside Pell at the south garage."},
	bench = {1283, -1450, "Test bench", "Inspect the damaged test bench in the South University droid lab. Leave the power relay open."},
	repair = {1283, -1450, "Bench Technician", "Ask the technician in the lab to help reconnect the recording lead."},
	playback = {1283, -1450, "Bench recorder", "Use the test bench again. Recover the last warning before the current spike at 14:08."},
	patient = {1452, -1383, "Injured Apprentice", "Ask the injured apprentice at the main hospital's triage desk about the warning."},
	consent = {867, -1602, "B4-N", "Return to the south garage and discuss the droid's future with B4-N."},
	lab_report = pell, shop_report = pell,

	dairy = {1246, -1280, "Jori", "Speak with Jori, the visiting delegate beside Orin at Crown Springs."},
	sister = {791, -1294, "Mara", "Find Mara, the Valley Grower in the West Association Hall meeting room."},
	brother = {1012, -1720, "Tal", "Speak with Tal, the Hill District Delegate at the South Association Hall council table."},
	mediator = {1150, -1608, "Vela", "Meet Vela in the Royal Palace diplomatic reception room."},
	briefing = {1150, -1608, "Protocol Secretary", "Collect the place cards from the secretary seated opposite Vela."},
	cards = {1150, -1608, "Place card stand", "Use the stand in the Royal Palace state banquet hall. Seat four guests and submit your plan."},
	family_report = orin, trade_report = orin
}

for k, v in pairs(wild.stories) do stories[k] = v end
for k, v in pairs(wild.contacts) do contacts[k] = v end
for k, v in pairs(wild.talks) do talks[k] = v end
for k, v in pairs(wild.objectives) do objectives[k] = v end

local function tell(p, message)
	CreatureObject(p):sendSystemMessage(message)
end

function AlderaStories:stage(p, story)
	local state = readScreenPlayData(p, self.screenplayName, story)
	if not state or state == "" then return story end
	return state
end

local function rewardName(quest, state)
	return quest.editions and quest.editions[state] or quest.reward
end

function AlderaStories:cardCount(p, count)
	AlderaJournal.count(p, stories.seating.key, "cards", count, 4)
end

function AlderaStories:tigerCount(p, count)
	AlderaJournal.count(p, stories.old.key, "defend", count, 2)
end

local function syncJournal(p, story, state, notify)
	local key = stories[story].key
	local path = AlderaJournal.sync(p, story, key, state, notify)
	if not path then return end
	-- Quest-wide counters outlive a task change on the client. Replace them
	-- on restart and resend them after login, even outside the counted step.
	if wild.stories[story] then
		AlderaStories:wildProgress(p, story, state, path)
	elseif story == "seating" then
		if state == "cards" then
			AlderaStories:cardCount(p, AlderaStories:placedCards(p))
		elseif state == "dairy" or not notify then
			AlderaStories:cardCount(p, path.cards and 4 or 0)
		end
	elseif story == "old" then
		local remaining = AlderaStories:trailSeconds(p, state)
		if remaining then AlderaJournal.timer(p, key, state, remaining) end
		if state == "defend" then
			AlderaStories:tigerCount(p, AlderaStories:fallenTigers(p))
		elseif state == "orchard" or not notify then
			AlderaStories:tigerCount(p, path.defend and 2 or 0)
		end
	end
end

-- Reconstruct pre-journal saves without replaying dialogue, granting items
-- or replacing any of the character's persistent datapad waypoints.
function AlderaStories:playerLoggedIn(p)
	if not p or not CreatureObject(p):getPlayerObject() then return end
	for story in pairs(stories) do
		local state = self:stage(p, story)
		if state ~= story then
			if story == "old" and self:lostTrail(p) and isZoneEnabled(zone) then
				self:resetTrail(p)
			elseif not self:recoverWild(p, story, state) then
				syncJournal(p, story, state, false)
			end
		end
	end
end

function AlderaStories:advance(p, story, state)
	local quest = stories[story]
	local nextStop = objectives[state]
	if not nextStop and state ~= story and not state:match("^done_") then return end
	if story == "seating" and state ~= "cards" then deleteScreenPlayData(p, self.screenplayName, "places") end
	if story == "old" then
		local before = self:stage(p, story)
		if before ~= state and self:trailSeconds(p, before) then AlderaJournal.timer(p, quest.key, before, 0) end
	end
	if wild.stories[story] then self:leaveWild(p, story, self:stage(p, story), state) end
	writeScreenPlayData(p, self.screenplayName, story, state)
	syncJournal(p, story, state, true)
	if nextStop then
		Journal.waypoint(p, quest.key, zone, nextStop[1], 0, nextStop[2], quest.title .. " - " .. nextStop[3], nextStop[4])
		tell(p, quest.title .. " - " .. nextStop[4])
	else
		Journal.clearWaypoint(p, quest.key)
		if state:match("^done_") then tell(p, quest.title .. " complete. Received " .. rewardName(quest, state) .. ".") end
	end
end

local function nearby(p, target)
	if not p or not target or not SceneObject(p):isPlayerCreature() then return false end
	local player = CreatureObject(p)
	return player:getPlayerObject() and not player:isDead() and not player:isIncapacitated()
		and not player:isInCombat() and SceneObject(p):getZoneName() == zone
		and SceneObject(target):getZoneName() == zone and SceneObject(p):getParentID() == SceneObject(target):getParentID()
		and SceneObject(p):getDistanceTo3d(target) <= 6
end

-- Only the character who made the decision hears its consequences.
local followups = {
	done_waters = {painter = "painted"},
	done_exposed = {driver = "grounded"},
	done_protected = {driver = "breakfast"},
	done_lab = {labdroid = "examiner"},
	done_shop = {labdroid = "inspector"},
	done_family = {orchardist = "reunion", hill = "honey"},
	done_trade = {delegate = "freight", orchardist = "shared_cart"}
}

for k, v in pairs(wild.followups) do followups[k] = v end

local function meeting(p, npc, action)
	-- Verify the actual resident, including replacements after a city restart.
	if not nearby(p, npc) or not SceneObject(npc):isAiAgent() or CreatureObject(npc):isDead() then return end
	local role = AiAgent(npc):getCreatureTemplateName():match("^aldera_civilian_(.+)$")
	local contact = contacts[role]
	if not contact or readData("AlderaCivilianLife:" .. contact[2]) ~= SceneObject(npc):getObjectID() then return end
	-- Pell and Orin also handle a step in an earlier story. Resolve each
	-- response against live character progress, including mid-dialogue retries.
	local other, step = contact[3], contact[4]
	if other and AlderaStories:stage(p, other) == step then
		if not action or action == role .. "_topics" then return role .. "_topics" end
		if action == step or talks[step][action] or (step == "recorder" and action == "power") then
			return step, other, step
		end
	end
	local story = contact[1]
	local state = AlderaStories:stage(p, story)
	local giver = stories[story].giver == role
	if state == "rehearse" and role == "understudy" and CreatureObject(p):hasSkill("social_entertainer_novice") then
		return "rehearse_artist", story, state
	end
	if talks[state] and talks[state].who == role then return state, story, state end
	if not giver then
		local reply = followups[state] and followups[state][role]
		return reply or "idle_" .. role, story, state
	end
	if state:match("^done_") then return state, story, state end
	return "working", story, state
end

AlderaStoryHandler = conv_handler:new {}

function AlderaStoryHandler:getInitialScreen(p, npc, template)
	local page = meeting(p, npc)
	return LuaConversationTemplate(template):getScreen(page or "away")
end

function AlderaStoryHandler:runScreenHandlers(template, p, npc, selected, screen)
	if not screen then return screen end
	local action = LuaConversationScreen(screen):getScreenID()
	local page, story, state = meeting(p, npc, action)
	local convo = LuaConversationTemplate(template)
	if not page then return convo:getScreen("away") end
	if action == "own_topic" then
		screen = convo:getScreen(page)
		action = page
	end
	if page == "working" then
		if action == "withdraw" then
			if story == "old" then AlderaStories:clearTrail(SceneObject(p):getObjectID()) end
			AlderaStories:advance(p, story, story)
		elseif action == "directions" then
			if story == "old" and AlderaStories:lostTrail(p) then
				AlderaStories:resetTrail(p)
			elseif not AlderaStories:recoverWild(p, story, state) then
				AlderaStories:advance(p, story, state)
			end
		elseif action == "working" and objectives[state] then
			local copy = LuaConversationScreen(screen):cloneScreen()
			LuaConversationScreen(copy):setCustomDialogText(stories[story].title .. " - " .. objectives[state][4])
			return copy
		elseif action ~= "confirm" and action ~= "later" then
			return convo:getScreen("away")
		end
		return screen
	end

	local nextState = talks[page] and talks[page][action]
	if nextState and action ~= "who" then
		if nextState:match("^done_") then
			local bag = SceneObject(p):getSlottedObject("inventory")
			if not bag or SceneObject(bag):isContainerFullRecursive() then return convo:getScreen("full") end
			local quest = stories[story]
			local item = giveItem(bag, "object/tangible/" .. quest.item .. ".iff", -1)
			if not item then return convo:getScreen("full") end
			SceneObject(item):setCustomObjectName(rewardName(quest, nextState))
		end
		AlderaStories:advance(p, story, nextState)
	elseif action == "withdraw" or action == "directions" or action:match("_reward$") then
		return convo:getScreen("away")
	end
	return screen
end

-- All locations are screenplay props. The garden pads use their paved
-- heights, the lounge and auditorium use local coordinates, and wilderness
-- props sit on Core3's terrain. No dependency on client-only garden IDs.
local terminal = "all/frn_all_data_terminal_free_s2"
local lamp = "all/frn_all_lamp_free_s01_lit"
-- Expose the flat lid at 3.279 m. The cart wheels start 2 mm below the
-- origin and the beacon base starts 13 mm above it.
local loadingPad = "object/static/structure/military/bunker_crate_style_01.iff"
local sites = {
	orchard = {story = "old", model = "decorative/foodcart", angle = -22, lift = 0.22, support = {path = loadingPad, dz = -3.281},
		label = "Orchard fruit cart", use = "Check the tracks and whistle for Mallow"},
	station = {story = "old", model = lamp, label = "Abandoned waystation lamp", use = "Read the old herd brands"},
	bell = {story = "old", model = "decorative/crsc_descent_prize_bell", label = "Herders' alarm bell", use = "Check the alarm with Mallow",
		lift = 1.15, support = {path = "object/static/structure/tatooine/pillar_pristine_small_style_01.iff", dx = 0.5, dy = 0.5, dz = -2.2}},
	charter = {story = "old", model = lamp, label = "Capped boundary post", use = "Copy the flood charter"},
	sight = {story = "star", model = terminal, label = "Orrery sighting stand", use = "Sight along the inner ring", height = 28.334},
	tower = {story = "star", model = terminal, label = "East window receiver", use = "Record the pulse above the ridge",
		cell = 610000834, building = 610000832, x = 18, h = 88.24, y = 2.5, angle = -90},
	grove = {story = "star", model = terminal, label = "Whisper Grove survey receiver", use = "Match two short flashes, then a long one", height = 28.457},
	beacon = {story = "star", model = "all/frn_all_technical_console_s01", lift = 0.19, support = {path = loadingPad, dz = -3.266},
		label = "Weather platform - distress beacon", use = "Isolate the beacon and salvage the recorder"},
	debut = {story = "encore", model = "decorative/microphone_s02", label = "Guest performer microphone", use = "Give the understudy a cue",
		cell = 610000087, building = 610000081, x = -6.5, h = 2.1, y = 48.5, angle = 180},
	lights = {story = "encore", model = terminal, label = "Harbor lights - stage cues", use = "Raise the lights after one breath",
		cell = 610000087, building = 610000081, x = -8.5, h = 1.0, y = 39.7, angle = 90},
	filter = {story = "waters", model = "all/frn_all_toolchest_med_s01", label = "Crown Springs - spillway service box", height = 28.407, angle = 90},
	mosaic = {story = "waters", model = "all/frn_all_table_s02", label = "Painter's mosaic worktable", height = 28.407},
	cooler = {story = "record", model = "technical/chest_s01", label = "Rejected refrigeration unit C-17",
		cell = 610000036, building = 610000031, x = -18.4, h = 0.26, y = -16},
	bench = {story = "machine", model = "all/frn_all_technical_console_s02", label = "Damaged test bench - B4-N",
		cell = 610000129, building = 610000120, x = -11.5, h = 1.133, y = -13.65},
	cards = {story = "seating", model = terminal, label = "Palace banquet - place card stand",
		cell = 610000029, building = 610000018, x = 17, h = 3.225, y = -24.64, angle = 90}
}

for k, v in pairs(wild.sites) do sites[k] = v end

local function siteKey(name) return "AlderaStories:site:" .. name end

local function placed(name, cell)
	local id = readData(siteKey(name))
	local obj = id ~= 0 and getSceneObject(id)
	if obj and SceneObject(obj):getZoneName() == zone and SceneObject(obj):getParentID() == cell then return obj end
end

local function spawnProp(name, path, x, h, y, cell, angle)
	local item = spawnSceneObject(zone, path, x, h, y, cell, math.rad(angle or 0))
	if not item then return end
	if SceneObject(item):getParentID() ~= cell then
		SceneObject(item):destroyObjectFromWorld()
		return
	end
	writeData(siteKey(name), SceneObject(item):getObjectID())
	return item
end

local function placeSite(name, site)
	local parent = site.cell or 0
	local item = placed(name, parent)
	local base = site.support
	local support = base and placed(name .. ":support", parent)
	if item and (not base or support) then return true end

	local x, y = site.x or objectives[name][1], site.y or objectives[name][2]
	if not item then
		if site.cell then
			local cell = getSceneObject(site.cell)
			if not cell or not SceneObject(cell):isCellObject() or SceneObject(cell):getParentID() ~= site.building then return false end
		end
		-- Derive a missing half from its partner. A new floor ray could hit the
		-- top of the existing arch or plinth and stack the replacement on it.
		local h = site.h or site.height
		if support then
			h = SceneObject(support):getPositionZ() - base.dz
		elseif not h then
			local floor = getWorldFloor(x, y, zone)
			if not floor then return false end
			h = floor + (site.lift or 0)
		end
		item = spawnProp(name, "object/tangible/furniture/" .. site.model .. ".iff", x, h, y, parent, site.angle)
		if not item then return false end
		SceneObject(item):setCustomObjectName(site.label)
		SceneObject(item):setObjectMenuComponent("AlderaStoryMenu")
	end
	-- The support is scenery only. The original site ID owns the radial menu.
	if base and not support then
		return spawnProp(name .. ":support", base.path, x + (base.dx or 0),
			SceneObject(item):getPositionZ() + base.dz, y + (base.dy or 0), parent, base.angle or site.angle) ~= nil
	end
	return true
end

function AlderaStories:start()
	if not isZoneEnabled(zone) then return end
	local missing = not self:spawnHerd()
	for name, site in pairs(sites) do
		if not placeSite(name, site) then missing = true end
	end
	if not placed("nest", 0) then
		local h = getWorldFloor(1806, -1092, zone)
		local nest = h and spawnMobile(zone, "aldera_nesting_thranta", 0, 1806, h, -1092, 240, 0)
		if nest then
			AiAgent(nest):addObjectFlag(AI_STATIC)
			writeData(siteKey("nest"), SceneObject(nest):getObjectID())
		end
	end
	if missing then createEvent(60000, self.screenplayName, "start", nil, "") end
end

local function currentSite(item, p)
	if not nearby(p, item) then return end
	local id = SceneObject(item):getObjectID()
	for name, site in pairs(sites) do
		if readData(siteKey(name)) == id and SceneObject(item):getParentID() == (site.cell or 0) then
			if site.story == "old" and AlderaStories:lostTrail(p) then return "lost", site end
			local state = AlderaStories:stage(p, site.story)
			if state == name or (name == "bench" and state == "playback") or (name == "net" and wild.cache[state]) then
				return state, site
			end
			return
		end
	end
end

-- Each row gives the radial label, next stage (nil to retry), feedback
-- and optional skill. The same skill check runs again when the player acts.
local choices = {
	filter = {
		{"Check the middle channel", nil, "A paintbrush and two buttons. The whistle is louder to the left."},
		{"Open the left spillway filter", "sketch", "A blue tile slides out. Through the service hatch you see an older garden beneath the basin, its wall lined with broken tiles."},
		{"Check the right channel", nil, "Clear water. The apprentice points to the channel on the left."}
	},
	mosaic = {
		{"Bell, reed, cup", nil, "That's the reflection. The lettering on the edge is backward."},
		{"Reed, cup, bell", nil, "The pipe doesn't join up. The reed belongs between the two trades."},
		{"Cup, reed, bell", "dedication", "The channels join. Water runs from the cup through the reed to the bell. You uncover two spaces for names."}
	},
	cooler = {
		{"Read the service sticker alone", nil, "Northbank Cooling certified C-17 at eight. The sticker covers the original temperature strip."},
		{"Lift the sticker and read the strip", "audit", "C-17 went gray at 05:40, twenty minutes before dispatch. Hospital seal intact since 07:05. Certified at Northbank's workshop at 08:00."}
	},
	bench = {
		{"Request the bench technician's help", "repair", "The recording lead has melted. The technician beside the bench has a spare."},
		{"Artisan - bridge the recording lead", "playback", "You fit a copper bridge and leave the power relay open. The backup comes to life.", "crafting_artisan_novice"},
		{"Droid Engineer - read the backup port", "playback", "You bypass the damaged lead and read B4-N's intact backup directly.", "crafting_droidengineer_novice"}
	},
	playback = {
		{"14:02 - initial warning", nil, "B4-N reports a hot contact. The next recording is five minutes later."},
		{"14:07 - interrupted warning", "patient", "B4-N's voice cuts through the static. 'Stop. Your hand is still on the contact!' A human orders the relay closed. Then the recorder goes dark."},
		{"14:09 - after the surge", nil, "A chair falls over. Someone calls for a medic. Try the fragment just before the spike."}
	}
}

for k, v in pairs(wild.choices) do choices[k] = v end

-- The bench and its playback use the same prop. Disjoint IDs keep a
-- repeated repair click from selecting a recording on the next step.
local function choiceBase(name)
	return wild.bases[name] or (name == "playback" and 22 or 19)
end

local function available(p, choice)
	return choice and (not choice[4] or CreatureObject(p):hasSkill(choice[4]))
end

AlderaStoryMenu = {}

function AlderaStoryMenu:fillObjectMenuResponse(item, menu, p)
	local name, site = currentSite(item, p)
	if not site then return end
	local options = LuaObjectMenuResponse(menu)
	if name == "lost" then
		options:addRadialMenuItem(20, 3, "Pick up Mallow's trail at the orchard")
		return
	end
	if name == "cards" then
		AlderaStories:cardMenu(p, options)
	elseif choices[name] then
		for index, choice in ipairs(choices[name]) do
			if available(p, choice) then options:addRadialMenuItem(choiceBase(name) + index, 3, choice[1]) end
		end
	elseif name == "grove" then
		options:addRadialMenuItem(20, 3, "Match the orrery's eighty-second cycle")
		options:addRadialMenuItem(21, 3, site.use)
		options:addRadialMenuItem(22, 3, "Match one long flash, then two short ones")
	elseif name == "lights" then
		options:addRadialMenuItem(20, 3, "Raise the lights as the captain turns")
		options:addRadialMenuItem(21, 3, site.use)
	elseif name == "debut" then
		options:addRadialMenuItem(20, 3, site.use)
		options:addRadialMenuItem(21, 3, "Take the lighting desk instead")
	else
		options:addRadialMenuItem(20, 3, site.use)
	end
end

local survey = {
	sight = {"tower", "Two quick flashes and a long one, north of east. The light slips behind the ridge."},
	tower = {"grove", "From up here the light has shifted against the stars. Two short, one long. A nearby signal!"},
	grove = {"beacon", "The three bearings meet on the slope above the lake. The receiver decodes a weather service distress call."},
	beacon = {"recorder", "A broken strut lets the beacon swing in the wind, dipping behind the ridge. You silence it and lift the recorder out from under a thranta nest."}
}

function AlderaStoryMenu:handleObjectMenuSelect(item, p, option)
	local name, site = currentSite(item, p)
	if not site then return 0 end
	if name == "cards" then
		AlderaStories:placeCard(p, option)
	elseif choices[name] then
		local choice = choices[name][option - choiceBase(name)]
		if not available(p, choice) then return 0 end
		if wild.choices[name] then
			AlderaStories:wildChoice(p, name, site, choice)
		else
			tell(p, choice[3])
			if choice[2] then AlderaStories:advance(p, site.story, choice[2]) end
		end
	elseif name == "lost" and option == 20 then
		AlderaStories:resetTrail(p)
	elseif site.story == "old" and option == 20 then
		AlderaStories:walkTrail(p, name)
	elseif survey[name] and option == (name == "grove" and 21 or 20) then
		tell(p, survey[name][2])
		AlderaStories:advance(p, "star", survey[name][1])
	elseif name == "grove" and (option == 20 or option == 22) then
		tell(p, "No match. The first two flashes were short and the last one lingered. Try the receiver again.")
	elseif name == "debut" then
		local player = CreatureObject(p)
		if option == 21 then
			AlderaStories:advance(p, "encore", "lights")
		elseif option == 20 then
			if player:hasSkill("social_entertainer_novice") and (player:isDancing() or player:isPlayingMusic()) then
				tell(p, "The understudy catches your rhythm. 'You kept it.' The cloak turns, the lights rise and the front row stands to applaud.")
				AlderaStories:advance(p, "encore", "artist_review")
			else
				tell(p, "Start a dance or music performance here, then cue the understudy. You can also switch to the lighting desk.")
			end
		end
	elseif name == "lights" then
		if option == 20 then
			tell(p, "Too soon! The boat is still hidden. The director calls for another rehearsal. Give it one breath.")
		elseif option == 21 then
			tell(p, "The cloak turns. 'You kept it.' A breath. The harbor lights come up on a silver boat. This time, the front row stays for the bow.")
			AlderaStories:advance(p, "encore", "review")
		end
	end
	return 0
end
