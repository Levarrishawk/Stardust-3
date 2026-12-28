local Journal = require("managers.quest.journal")
local case = "BilbousaStillwaterTrades"
BilbousaStillwaterTrades = ScreenPlay:new {numberOfActs=1, screenplayName=case}
registerScreenPlay("BilbousaStillwaterTrades", true)

-- Independent jobs. Row order is the client bit order. An ending adds
-- exactly one receipt after the ordinary objectives.
local stories = {
	medic = {
		key = "quest/bilbousa_stillwater_medic", title = "The Second Pulse",
		giver = "patient", fee = 4800, profession = "Medic or Doctor",
		prize = "object/tangible/loot/misc/dermal_analyxer.iff", label = "Tari's Quiet Pulse Reader",
		description = "Tari's clinic reader counts two heartbeats. The second belongs to a mill worker who died years ago. Find out why the new relief coats are making people sick.",
		summary = "You treated the mill workers and stopped their coats reporting back to the lower works. Tari kept the first clean reading.",
		steps = {
			{"pulse", "Separate the pulses", "reader", "Use the pulse reader beside Stillwater's west clinic. Isolate the rigid, repeating signal from Tari's uneven pulse."},
			{"exam", "Ask Tari about the signal", "patient", "Ask Tari to help you test whether the second signal follows her or something she is wearing."},
			{"record", "Trace the patient number", "records", "Take the south winch to Bilbousa. At the returns console by the cloner, trace the repeated number through the record left by your first crossing."},
			{"assay", "Find the contaminated layer", "assay", "Return by Tev's winch. At the clinic sample case, compare the coat's lining against a clean control. Check for amber residue from the recall strip."},
			{"patch", "Prepare a counterpatch", "reader", "Set the reader to cancel the strip's mechanical rhythm. It repeats on every third beat. Leave the living pulse alone."},
			{"care", "Treat the night shift", "patient", "Return to Tari with the calibrated counterpatch. Ask her permission to neutralize the strips and check the other workers."},
			{"file", "Decide who keeps the file", "patient", "Speak to Tari again. Send the Guild an anonymous record of the recall scheme or destroy the master key so nobody can rebuild the patient list."}
		},
		endings = {
			{"report", "Evidence without names", "The Guild received a clean strip and the bill for a dead man's coat. The names stayed at the clinic."},
			{"erase", "An empty register", "Tari destroyed the patient key. The reader now counts only the living."}
		}
	},
	ranger = {
		key = "quest/bilbousa_stillwater_ranger", title = "Tracks Against the Tide",
		giver = "lookout", fee = 5200, profession = "Ranger",
		prize = "object/tangible/loot/tool/binoculars_broken_s2.iff", label = "Sav's Weathered Field Glasses",
		description = "A freight crew vanished between the landing and the reeds. The tracks run upstream, but the tracker dog came home with dry feet. Find the wagons before the catchers do.",
		summary = "You found the lost freight crew and turned the catchers away from Stillwater. Sav hung the old harness on the watch post.",
		steps = {
			{"harness", "Read Brindle's harness", "harness", "Find the abandoned harness southwest of Stillwater. Compare the wet tow rope with the dry burrs caught under the dog's collar."},
			{"trail", "Follow the scent", "scent", "Use the scent marker on foot. Follow Brindle east, staying 5 to 55 m behind for up to three minutes, or read the two signposts by hand. Return to the marker if you lose the dog."},
			{"wagon", "Find the missing freight", "wagon", "Read the axle marks at the stranded wagon east of camp. The light wheels belong to the empty decoy, the loaded wheels made deep grooves."},
			{"snare", "Disarm the recall snare", "snare", "Inspect the catchers' trip line beyond the wagon. The blue lead signals the patrol. Leave the red release intact."},
			{"guide", "Bring the crew through", "signal", "Use the stranded crew's field radio. Send them the safe crossing signal from The Third Bell or use the covered freight run if Ida opened it."},
			{"watch", "Close the trail", "lookout", "Report to Sav at the north watch. Leave a trail to an empty barge or wipe out the signs of every crossing."}
		},
		endings = {
			{"barge", "A very expensive detour", "Sav led the patrol to a barge loaded with wet rope. The freight crew came home dry."},
			{"sweep", "No tracks left", "You swept the last wheel marks into the tide. Sav put the route back in the heads of the boatmen."}
		}
	},
	tailor = {
		key = "quest/bilbousa_stillwater_tailor", title = "A Map in the Hem",
		giver = "seam", fee = 4600, profession = "Tailor",
		prize = "object/tangible/furniture/decorative/tatooine_tapestry.iff", label = "Olee's Fourth Bell Tapestry",
		description = "Olee needs relief coats that will pass a mill inspection. A hidden seam in Nima's old map might carry an escape route past the very people who sold it.",
		summary = "You made a run of convincing work coats, with a private message in every hem. Olee kept the pattern off the mill's books.",
		steps = {
			{"measure", "Fit the night shift", "frame", "At the cutting frame east of the fire, allow room for a worker to reach overhead. Use the extra fold at the shoulder."},
			{"sample", "Copy an inspector's coat", "sample", "Use the south winch to return to Bilbousa. At the uniform returns basket beside the southwest arch in the bazaar, copy the inspection braid without taking its metal recall strip."},
			{"weft", "Make a quiet braid", "spools", "Return to Olee's east tent by Tev's winch. At the thread basket, choose a dull fiber that can pass the gate without reflecting its lamp."},
			{"weave", "Stitch Nima's map", "frame", "Work the three stitches at the frame in order. Read the pattern from the frame as often as needed. A wrong stitch unpicks only this seam."},
			{"test", "Test the disguise", "mirror", "Check the coat at the inspection mirror beside the south landing. Turn the hem inward to hide the route and leave the inspection braid visible."},
			{"pattern", "Decide what the wearer reads", "seam", "Take the coat back to Olee. Put the real directions under the inner fold or sew a decoy route and teach the true signal by touch."}
		},
		endings = {
			{"lining", "Directions under the fold", "Each worker can find the crossing by following the stitches inside the coat."},
			{"decoy", "A pattern for the wrong eyes", "The visible map leads to a dead end. The workers can feel the real crossing signal in the cuff."}
		}
	}
}

local console = "tangible/furniture/all/frn_all_technical_console_s02"
local terminal = "tangible/furniture/all/frn_all_data_terminal_free_s1"
local chest = "tangible/furniture/all/frn_all_toolchest_med_s01"
local basket = "tangible/furniture/decorative/basket_closed"
local sites = {
	-- These three are the original refuge residents. Their IDs are owned by Stillwater.
	patient = {npc=true, x=5301, y=5689},
	lookout = {npc=true, x=5324, y=5704},
	seam = {npc=true, x=5336, y=5686},
	reader = {model=console, x=5306, y=5687, angle=240, label="Clinic - Pulse Reader"},
	assay = {model=chest, x=5306, y=5691, angle=210, label="Clinic - Control Samples"},
	records = {model=terminal, x=-628, y=1433, angle=225, label="Cloner - Relief Returns"},
	harness = {model=basket, x=5264, y=5635, angle=110, label="Torn Tracker Harness"},
	scent = {model=chest, x=5270, y=5622, angle=15, label="Brindle's Scent Marker"},
	burrs = {model=basket, x=5311, y=5617, angle=30, label="Dry Burrs - First Trail Sign"},
	reeds = {model=basket, x=5354, y=5627, angle=-20, label="Bent Reeds - Second Trail Sign"},
	wagon = {model=chest, x=5401, y=5624, angle=270, label="Overturned Freight Locker"},
	snare = {model=console, x=5414, y=5632, angle=245, label="Slave Catchers' Trip Line"},
	signal = {model=terminal, x=5405, y=5634, angle=230, label="Stranded Crew - Field Radio"},
	wreck = {model="static/vehicle/static_hoverlifter", x=5398, y=5631, angle=70},
	cargo = {model="static/structure/military/bunker_crate_style_01", x=5405, y=5621, angle=60},
	frame = {model="tangible/furniture/all/frn_all_desk_map_table", x=5330, y=5683, angle=90, label="Olee's Cutting Frame"},
	spools = {model=basket, x=5332, y=5680, angle=10, label="Net Mender's Thread Basket"},
	sample = {model=basket, x=-777, y=1472, angle=90, label="Bazaar - Uniform Returns"},
	mirror = {model=terminal, x=5324, y=5666, angle=200, label="Freight Inspection Mirror"}
}

local function get(p, field) return readScreenPlayData(p, case, field) or "" end
local function put(p, field, v) writeScreenPlayData(p, case, field, tostring(v)) end
local function erase(p, field) deleteScreenPlayData(p, case, field) end
local function step(p, job) return tonumber(get(p, job)) or 0 end
local function result(p, job) return get(p, job .. "_result") end
local function tell(p, msg) CreatureObject(p):sendSystemMessage(msg) end
local function oid(o) return SceneObject(o):getObjectID() end
local function outside(o)
	return o and SceneObject(o):getZoneName() == "hutta" and SceneObject(o):getParentID() == 0
end
local function slot(name)
	local owner = sites[name].npc and "BilbousaThirdBellRefuge" or case
	return owner .. ":site:" .. name
end
local function near(p, o, name)
	if not p or not o or not SceneObject(p):isPlayerCreature() or readData(slot(name)) ~= oid(o) then return false end
	local a = CreatureObject(p)
	return a:getPlayerObject() and not a:isDead() and not a:isIncapacitated() and not a:isInCombat()
		and outside(p) and outside(o) and SceneObject(p):getDistanceTo3d(o) <= 6
end
local function spawn(name, at)
	local id = readData(slot(name))
	if id ~= 0 and outside(getSceneObject(id)) then return true end
	local h = getWorldFloor(at.x, at.y, "hutta")
	local o = h and spawnSceneObject("hutta", "object/" .. at.model .. ".iff", at.x, h, at.y, 0, math.rad(at.angle))
	if not outside(o) then
		if o then SceneObject(o):destroyObjectFromWorld() end
		return false
	end
	if at.label then
		SceneObject(o):setCustomObjectName(at.label)
		SceneObject(o):setObjectMenuComponent("BilbousaTradeMenu")
	end
	writeData(slot(name), oid(o))
	return true
end
function BilbousaStillwaterTrades:start()
	if not isZoneEnabled("hutta") then return end
	local missing = false
	for name, at in pairs(sites) do
		if not at.npc and not spawn(name, at) then missing = true end
	end
	if missing then createEvent(60000, case, "start", nil, "") end
end

local skills = {medic={"science_medic","science_doctor"}, ranger={"outdoors_ranger"}, tailor={"crafting_tailor"}}
local function qualified(p, job, master)
	local actor = CreatureObject(p)
	for _, skill in ipairs(skills[job]) do
		if actor:hasEffectiveSkill(skill .. "_master") or (not master and actor:hasEffectiveSkill(skill .. "_novice")) then return true end
	end
	return false
end
local function bell(p)
	if BilbousaThirdBell then return BilbousaThirdBell:getCase(p) end
end
local function refuge(p, which)
	if not BilbousaThirdBellRefuge then return "" end
	return BilbousaThirdBellRefuge:getReceipt(p, which)
end
local function admitted(p)
	local crossing = refuge(p, "crossing")
	return bell(p) and (crossing == "amends" or crossing == "neighbors")
end
local function ready(p, job)
	return admitted(p) and qualified(p, job) and result(p, job) == ""
end
local function signal(p)
	local ending, supply = bell(p)
	if ending == "sold" then return "cancelled lien" end
	if supply == "whistle" then return "two short blasts" end
	return "freight passes"
end
local patterns = {
	home={"long","short","short"}, testify={"short","long","short"}, sold={"short","short","long"}
}
local function seam(p)
	local stitches = patterns[bell(p)]
	local n = (tonumber(get(p, "stitches")) or 0) + 1
	return "Nima's hem reads " .. table.concat(stitches, ", ") .. ". Next stitch " .. n .. " of 3.", stitches[n], n
end
local function record(p)
	local ending = bell(p)
	if ending == "sold" then return "Use the number on Kavru's cancelled lien" end
	if ending == "testify" then return "Use Siv's protected witness number" end
	return "Look for Marda's empty passenger line"
end

-- Independent receipts and waypoints let one character work several
-- trades without resetting the main refuge stories or another profession.
local function sync(p, story, step, result, notify)
	local key = story.key
	local rows = #story.steps
	if not Journal.active(p, key) then
		if Journal.done(p, key) then return end
		Journal.begin(p, key, notify)
	end
	for n = 1, rows + #story.endings do
		local index = n - 1
		local complete = n <= rows and (result or n < step) or n > rows and story.endings[n - rows][1] == result
		if complete then
			if not Journal.taskDone(p, key, index) then Journal.task(p, key, index, "complete", false) end
		elseif not result and n == step then
			if not Journal.taskActive(p, key, index) then Journal.task(p, key, index, "active", notify) end
		elseif Journal.taskActive(p, key, index) or Journal.taskDone(p, key, index) then
			Journal.task(p, key, index, "clear", false)
		end
	end
	if result then Journal.complete(p, key, notify) end
end
local function location(p, job, row)
	if row[1] == "trail" then
		local leg = get(p, "sign")
		if leg == "burrs" then return leg, "Check the first basket east of the marker. Dry burrs stay on the high bank." end
		if leg == "reeds" then return leg, "Read the second basket farther east. A loaded axle breaks reeds below the waterline." end
	elseif row[1] == "weave" then
		return row[3], seam(p)
	elseif row[1] == "guide" then
		return row[3], "The safe signal from your crossing is " .. signal(p) .. ". Use the field radio."
	end
	return row[3], row[4]
end
local function mark(p, job, notify)
	local story = stories[job]
	local row = story.steps[step(p, job)]
	if not row or not ready(p, job) then Journal.clearWaypoint(p, story.key) return end
	local where, text = location(p, job, row)
	local at = sites[where]
	Journal.waypoint(p, story.key, "hutta", at.x, 0, at.y, row[2], text)
	if notify then tell(p, row[2] .. ". " .. text) end
end
local function advance(p, job)
	local n = step(p, job) + 1
	put(p, job, n)
	sync(p, stories[job], n, nil, true)
	mark(p, job, true)
end
function BilbousaStillwaterTrades:playerLoggedIn(p)
	if not p or not CreatureObject(p):getPlayerObject() then return end
	for job, story in pairs(stories) do
		local n, done = step(p, job), result(p, job)
		if done ~= "" then
			sync(p, story, 0, done, false)
		elseif story.steps[n] then
			sync(p, story, n, nil, false)
			mark(p, job, false)
		end
	end
end

-- Following the animal is optional. The slower spoor route also remains
-- available after disconnect, a lost animal or a navmesh failure.
local function tracker(owner) return case .. ":tracker:" .. owner end
local function animal(id)
	local o = id ~= 0 and getSceneObject(id)
	if o and SceneObject(o):isAiAgent() and AiAgent(o):getCreatureTemplateName() == "bilbousa_stillwater_tracker" then return o end
end
local function recall(owner)
	local npc = animal(readData(tracker(owner)))
	deleteData(tracker(owner))
	if npc then SceneObject(npc):destroyObjectFromWorld() end
end
local function drive(npc, x)
	local h = getWorldFloor(x, 5622, "hutta")
	if not h then return end
	local ai = AiAgent(npc)
	ai:clearPatrolPoints()
	ai:clearCurrentPath()
	ai:setMovementState(AI_PATROLLING)
	ai:setNextPosition(x, h, 5622, 0)
	ai:executeBehavior()
end
local function startTrail(p)
	if CreatureObject(p):isRidingMount() then tell(p, "Dismount before releasing Brindle.") return end
	local h = getWorldFloor(5284, 5622, "hutta")
	local npc = h and spawnMobile("hutta", "bilbousa_stillwater_tracker", 0, 5284, h, 5622, 90, 0)
	if not outside(npc) then
		if npc then SceneObject(npc):destroyObjectFromWorld() end
		tell(p, "Brindle won't take the scent. Try the marker again or follow the signs by hand.")
		return
	end
	writeData(tracker(oid(p)), oid(npc))
	drive(npc, 5316)
	tell(p, "Brindle is heading east. Stay on foot, 5 to 55 meters behind him.")
	createEvent(2000, case, "watch", nil, oid(p) .. ":" .. oid(npc) .. ":" .. getTimestamp() .. ":5284:0:5316")
end
function BilbousaStillwaterTrades:watch(_, args)
	local owner, id, start, prev, idle, goal = args:match("^(%d+):(%d+):(%d+):(%d+):(%d+):(%d+)$")
	if not owner or readData(tracker(owner)) ~= tonumber(id) then return end
	local p, dog = getSceneObject(tonumber(owner)), animal(tonumber(id))
	local ghost = p and SceneObject(p):isPlayerCreature() and CreatureObject(p):getPlayerObject()
	if not ghost or not PlayerObject(ghost):isOnline() or step(p, "ranger") ~= 2 or not ready(p, "ranger") then
		recall(owner)
		return
	end
	local a, o = CreatureObject(p), SceneObject(p)
	local lost = not outside(p) or not outside(dog) or CreatureObject(dog):isDead() or a:isRidingMount()
		or a:isDead() or a:isIncapacitated() or a:isInCombat() or o:getDistanceTo3d(dog) > 55
		or getTimestamp() - tonumber(start) >= 180
	local x = not lost and math.floor(SceneObject(dog):getWorldPositionX()) or 0
	idle = x > tonumber(prev) and 0 or tonumber(idle) + 1
	if lost or x - o:getWorldPositionX() < 5 or idle >= 10 then
		recall(owner)
		tell(p, "The trail went cold. Use the scent marker to retry or read the signs yourself.")
		return
	end
	if x >= 5380 then
		recall(owner)
		tell(p, "Brindle noses a coat button out of a deep rut. The wagon is just beyond the reeds.")
		advance(p, "ranger")
		return
	end
	goal = tonumber(goal)
	if x >= goal - 4 then
		goal = math.min(5386, goal + 34)
		drive(dog, goal)
	elseif idle == 4 then drive(dog, goal) end
	createEvent(2000, case, "watch", nil, owner .. ":" .. id .. ":" .. start .. ":" .. x .. ":" .. idle .. ":" .. goal)
end

-- Rebuild the available actions at selection time. A cached radial must
-- still match the player, skill, registered prop and current substep.
local function choices(p, job, id, where)
	local list = {}
	local function add(n, title, text, action)
		table.insert(list, {n, title, text, action})
	end
	local function retry(n, title, text) add(n, title, text, "stay") end
	if id == "pulse" then
		add(20, "Isolate the repeating beat", "One pulse skips when Tari coughs. The other keeps perfect time. Its patient number is M-77.")
		retry(21, "Mask the regular pulse", "Now you can hear Tari coughing. Keep the signal that never varies.")
	elseif id == "record" then
		retry(22, "Search the living workers' roll", "No match. The returns clerk keeps a second roll for freight.")
		add(23, record(p), "M-77. Returned deceased, three years ago. Still drawing one coat per shift. The lining carries his number.")
	elseif id == "assay" then
		add(24, "Test the inner lining", "Amber dust on the lining. The strip sheds it each time the number goes out, every third beat.")
		retry(25, "Test the outer braid", "The outer braid is clean. Turn the coat inside out.")
		if result(p, "tailor") ~= "" then
			add(26, "Compare Olee's strip-free braid", "Only the old lining sheds amber dust. Olee's version is safe. The strip fires every third beat.")
		end
		if result(p, "ranger") ~= "" then
			add(27, "Match the wagon's lot number", "The recovered lot gives you a control. Only the numbered lining sheds dust, every third beat.")
		end
	elseif id == "patch" then
		retry(28, "Cancel the first beat", "That would mask Tari's own pulse. The strip fires on the third beat.")
		add(29, "Cancel every third beat", "The test strip falls silent. The living pulse stays on the screen.")
		if qualified(p, job, true) then
			add(30, "Master - invert the recall signal", "A reversed trace cancels the strip without touching the living pulse.")
		end
	elseif id == "harness" then
		add(31, "Take the dry burrs", "Salt burrs, still dry. Somebody dragged that rope through the water after the wagons turned east.")
		retry(32, "Take the wet rope", "The rope smells of bilge. Brindle's collar is bone dry.")
	elseif id == "trail" then
		if where == "burrs" then
			retry(35, "Follow the wet rope downhill", "The rope never touched a wheel. Look up the bank.")
			add(36, "Follow burrs along the high bank", "A nick in the axle left a dotted line through the reeds.", "reeds")
		elseif where == "reeds" then
			add(37, "Follow the deep breaks east", "The reeds are broken below the waterline. There is a coat button in the rut.", "found")
			retry(38, "Follow the bent tips north", "A passing skiff bent the tips. Look for weight on the stems.")
		elseif animal(readData(tracker(oid(p)))) then
			add(39, "Call Brindle back", "Brindle drops the scent. Try again or read the trail yourself.", "recall")
		else
			add(33, "Release Brindle", nil, "dog")
			add(34, "Track by hand", "A clump of burrs points east.", "burrs")
		end
	elseif id == "wagon" then
		retry(40, "Check the shallow wheel marks", "Empty wheels. The catchers want you to follow them.")
		add(41, "Search the deep ruts", "A hand waves under the wagon. The crew are hiding from a trip line wired to a relief coat.")
	elseif id == "snare" then
		add(42, "Cut the blue alarm lead", "The patrol lamp goes dark. The red release slides free.")
		retry(43, "Pull the red release", "The blue lamp starts blinking. Cut the alarm first.")
		if result(p, "medic") == "report" then
			add(44, "Replay the Guild evidence strip", "The snare reports a dead mill worker. The patrol writes it off.")
		elseif result(p, "medic") == "erase" then
			add(45, "Send Tari's empty register", "The catchers' reader has no names to match. The release clicks open.")
		end
	elseif id == "guide" then
		retry(46, "Send the mill all-clear", "The crew stay under cover. They need the signal from your crossing.")
		add(47, "Signal - " .. signal(p), "A whistle answers from the reeds. The crew head for Marda's boat.")
		if refuge(p, "passage") == "running" then
			add(48, "Use Ida's covered lift", "Ida answers with three short bells. The last wagon slips away under a load of scrap.")
		end
	elseif id == "measure" then
		retry(49, "Pin the shoulder flat", "Olee can't raise her arm. Leave room to haul a line.")
		add(50, "Leave a fold at the shoulder", "Olee hauls the line overhead. The extra fold hides a thumb's width of cloth.")
	elseif id == "sample" then
		add(51, "Trace the braid without the strip", "The metal peels away. The braid is ordinary net thread under a coat of black wax.")
		retry(52, "Unpick the metal strip", "A lamp flickers under the strip. Leave it here. You only need the braid.")
	elseif id == "weft" then
		retry(53, "Wax the shiny thread", "The gate lamp catches every twist. Try dull net thread.")
		add(54, "Wax the dull net thread", "The braid matches. Nima's map fits inside the new fold.")
		if result(p, "ranger") == "barge" then
			add(55, "Unwind the decoy barge's rope", "A black strand inside the rope makes a perfect braid. There is room for Nima's map.")
		elseif result(p, "ranger") == "sweep" then
			add(56, "Use Sav's reed fibers", "The reeds that hid the wheel tracks take the wax beautifully. Nima's map fits inside.")
		end
	elseif id == "weave" then
		local hint, expected, n = seam(p)
		retry(57, "Read Nima's pattern", hint)
		for i, stitch in ipairs({"short","long"}) do
			local correct = stitch == expected
			add(57 + 2 * (n-1) + i, "Stitch " .. n .. " - " .. stitch,
				correct and "The thread holds." or "The seam puckers. Unpick it and start the three stitches again.",
				correct and (n == 3 and "sewn" or "stitch") or "unpick")
		end
	elseif id == "test" then
		add(64, "Fold the hem inward", "The lamp catches the braid. Nima's map stays in shadow.")
		retry(65, "Show the hem to the lamp", "Three stitches stand out like a beacon. Turn the hem in.")
		if result(p, "medic") ~= "" then
			add(66, "Run Tari's pulse check on the fold", "The folded coat passes the lamp. The reader counts just one heartbeat.")
		end
	end
	return list
end
local function options(obj, p)
	if not p or not obj or not SceneObject(p):isPlayerCreature() then return end
	for job, story in pairs(stories) do
		local row = story.steps[step(p, job)]
		if row and ready(p, job) then
			local where = location(p, job, row)
			if not sites[where].npc and near(p, obj, where) then
				return choices(p, job, row[1], where), job
			end
		end
	end
end
BilbousaTradeMenu = {}
function BilbousaTradeMenu:fillObjectMenuResponse(obj, menu, p)
	for _, opt in ipairs(options(obj, p) or {}) do LuaObjectMenuResponse(menu):addRadialMenuItem(opt[1], 3, opt[2]) end
end
function BilbousaTradeMenu:handleObjectMenuSelect(obj, p, selection)
	local opts, job = options(obj, p)
	for _, opt in ipairs(opts or {}) do
		if selection == opt[1] then
			local action = opt[4]
			if opt[3] then tell(p, opt[3]) end
			if action == "stay" then return 0
			elseif action == "dog" then startTrail(p)
			elseif action == "recall" then recall(oid(p))
			elseif action == "burrs" or action == "reeds" then
				put(p, "sign", action)
				mark(p, job, true)
			elseif action == "stitch" or action == "unpick" then
				if action == "unpick" then erase(p, "stitches")
				else
					local _, _, n = seam(p)
					put(p, "stitches", n)
				end
				mark(p, job, true)
			else
				if action == "found" then erase(p, "sign") end
				if action == "sewn" then erase(p, "stitches") end
				advance(p, job)
			end
			break
		end
	end
	return 0
end

local function meeting(p, npc)
	if not npc or not SceneObject(npc):isAiAgent() then return "away" end
	local role = AiAgent(npc):getCreatureTemplateName():match("^bilbousa_refuge_(%a+)$")
	for job, story in pairs(stories) do
		if role == story.giver and near(p, npc, role) then
			if not admitted(p) then return "hidden" end
			if result(p, job) ~= "" then return "after", job end
			if not qualified(p, job) then return "locked", job end
			if step(p, job) == 0 then return "offer_" .. job, job end
			local row = story.steps[step(p, job)]
			if row then return row[3] == role and row[1] or "working", job end
		end
	end
	return "away"
end
local crossings = {
	home = "Marda left an empty line on the roll for us.",
	testify = "Siv gave the Guild her name so the rest of us could keep ours.",
	sold = "Bran still carries the lien you cancelled. He knows what your signature costs."
}
local function pitch(p, job)
	if job == "medic" then
		local kit = refuge(p, "medicine")
		local place = kit == "boat" and "The kit on the boat heard it first." or kit == "clinic" and "Vori's new kit picked it up." or "Vori thought the reader was broken."
		local clue = result(p, "tailor") ~= "" and "Bring that sample of Olee's." or "I haven't slept since."
		return place .. " Two pulses in my chest. One of them keeps time with the shift bell. " .. clue
	elseif job == "ranger" then
		local note = result(p, "medic") == "report" and "The Guild flagged the same lot on the bill you sent."
			or result(p, "medic") == "erase" and "Tari got the names out of their reader. They can still follow wheels."
			or "They were carrying relief coats from the lower works."
		return "Brindle came back without the freight crew. " .. note .. " Rope's wet, dog's dry. Care to explain that?"
	end
	local clue = result(p, "ranger") == "barge" and "Sav saved me some rope from that barge."
		or result(p, "ranger") == "sweep" and "Sav brought me reeds from the trail you swept."
		or "Nima hid a whole river in a handful of stitches."
	return clue .. " A coat gets a worker past the mill gate. I want mine to tell them where to turn once they're out."
end
local function reply(p, page, job)
	local story = stories[job]
	if page == "locked" then
		return story.title .. " needs a " .. story.profession .. " trained to Novice or higher. " ..
			(step(p, job) > 0 and "I'll hold your place until you're trained again." or "We can wait.")
	elseif page == "after" then
		for _, ending in ipairs(story.endings) do
			if result(p, job) == ending[1] then return ending[3] end
		end
	elseif page == "working" then
		local _, text = location(p, job, story.steps[step(p, job)])
		return story.title .. ". " .. text
	elseif page == "offer_" .. job then
		return crossings[bell(p)] .. " " .. pitch(p, job) .. " The crew put up " .. story.fee .. " credits."
	end
end
local function personal(screen, text)
	local copy = LuaConversationScreen(screen):cloneScreen()
	LuaConversationScreen(copy):setCustomDialogText(text)
	return copy
end
local function finish(p, job, choice)
	local story = stories[job]
	local bag = SceneObject(p):getSlottedObject("inventory")
	if not bag or SceneObject(bag):isContainerFullRecursive() then return false end
	local item = giveItem(bag, story.prize, -1)
	if not item then return false end
	SceneObject(item):setCustomObjectName(story.label)
	put(p, job .. "_result", choice)
	erase(p, job)
	sync(p, story, 0, choice, true)
	Journal.clearWaypoint(p, story.key)
	CreatureObject(p):addBankCredits(story.fee, true)
	tell(p, story.title .. " complete. " .. story.fee .. " credits and " .. story.label .. ".")
	return true
end
local function withdraw(p, job)
	if job == "ranger" then
		recall(oid(p))
		erase(p, "sign")
	elseif job == "tailor" then erase(p, "stitches") end
	erase(p, job)
	Journal.abort(p, stories[job].key, false)
	Journal.clearWaypoint(p, stories[job].key)
end

BilbousaTradeHandler = conv_handler:new {}
function BilbousaTradeHandler:getInitialScreen(p, npc, template)
	local page = meeting(p, npc)
	return LuaConversationTemplate(template):getScreen(page)
end
function BilbousaTradeHandler:runScreenHandlers(template, p, npc, selected, screen)
	if not screen then return end
	local function show(name) return LuaConversationTemplate(template):getScreen(name) end
	local page, job = meeting(p, npc)
	if not job then return show(page) end
	local action = LuaConversationScreen(screen):getScreenID()
	if action == page or page == "locked" or page == "after" then
		local text = reply(p, page, job)
		return text and personal(show(page), text) or show(page)
	end
	if action == "later" then return screen end
	local story = stories[job]
	if page == "offer_" .. job and action == "take_" .. job then
		advance(p, job)
		return personal(screen, story.steps[1][4])
	elseif page == "working" then
		if action == "remind" then mark(p, job, true)
		elseif action == "drop" then withdraw(p, job)
		elseif action ~= "cancel" then return show("away") end
	elseif page == "exam" and action == "remove" or page == "care" and action == "treat" then
		advance(p, job)
	elseif step(p, job) == #story.steps then
		for _, ending in ipairs(story.endings) do
			if action == ending[1] then
				if not finish(p, job, action) then return show("full") end
				return screen
			end
		end
		return show("away")
	else return show("away") end
	return screen
end
