local Journal = require("managers.quest.journal")
local case = "BilbousaSmugglersNetwork"
BilbousaSmugglersNetwork = ScreenPlay:new {numberOfActs=1, screenplayName=case}
registerScreenPlay("BilbousaSmugglersNetwork", true)

-- Each contract owns one repeatable journal. Preserve step order, then one
-- mutually exclusive receipt bit. Steps contain id, heading, site, directions,
-- radial, result and (where applicable) a second radial and retry hint.
local stories = {
	contraband = {
		key = "quest/bilbousa_network_contraband", title = "The Smuggler's Network - A Song for Lok",
		pay = 5600, risk = 45,
		description = "A band on Lok paid for six tuning forks. We owe them six military signal jammers. They do play a very convincing low C.",
		summary = "You sent the jammers to the band on Lok. The next Imperial broadcast opened with a dozen bars of a very old drinking song.",
		question = "Which section hired you?",
		covers = {{"Only the brass section got paid.", "Brass"}, {"The drummer signed the bill.", "Percussion"}},
		steps = {
			{"pack", "Pack the instruments", "cargo", "Use the hollow instrument cases at the Bilbousa freight stack. Leave the brass reeds in place.", "Fit jammers below the reeds", "A low hum starts up in the lining. Even the lid vibrates in tune."},
			{"tune", "Give the cases a voice", "bench", "At the salvage workshop, set the test bench to the lowest C on its dial. The reeds have to sound like a working instrument.", "Tune to low C", "The scanner plays back a bass note. Customs will hear a wind section.", "Tune to high C", "The reeds whistle over the hum. Try the other end of the scale."},
			{"lok", "Deliver to the band", "band", "Fly to Lok. Find the band's road case south of Nym's stronghold and transfer the jammers. Answer any customs hail there before leaving.", "Swap the instrument cases", "The drummer taps out a receipt on the lid. The Imperial weather report dissolves into music."},
			{"collect", "Collect your fee", "broker", "Return to Tessik Ro at the freight seal press south of Bilbousa starport on Nal Hutta (-754, 1623). Collect your share of the run."}
		},
		endings = {
			{"clear", "A clean run", "You cleared the port without an inspection and earned 5600 credits."},
			{"bluff", "A convincing story", "Customs accepted your cover. You earned the full 5600 credits."},
			{"cut", "The cost of doing business", "Tessik paid off the inspector out of your fee. Your share came to 4200 credits."}
		}
	},
	impound = {
		key = "quest/bilbousa_network_impound", title = "The Smuggler's Network - Lost and Found",
		pay = 3100, risk = 30,
		description = "Customs pinched a pump from a widow's vaporator. They've already sold it back to her twice. Get it out before they open the morning auction.",
		summary = "You got the widow's pump out of impound. Her next bill from customs is for the water she used to wash off their chalk.",
		question = "Why is the seal broken?",
		covers = {{"The receipt has teeth marks from a tooka.", "Animal damage"}, {"The seal is scorched around the edges.", "Fire damage"}},
		steps = {
			{"slip", "Find the auction lot", "customs", "Read the impound docket outside Bilbousa starport. Check which lot was withdrawn for leaks.", "Read the auction docket", "Lot 16 is a working pump. Lot 61 leaks. The widow says hers has leaked since the wedding."},
			{"pump", "Reclaim the leaking pump", "cage", "Open the withdrawn lot at the impound cage. Use the lot number for the leaky pump.", "Release lot 61", "The pump drips on your boots before the latch clicks shut.", "Release lot 16", "Dry as bone. The auctioneer is counting bids. Read the numbers the other way round."},
			{"returnpump", "Return the pump", "freight", "Put the pump in the widow's consignment by the cargo canopy at the south freight depot. Clear any customs hold at the same consignment.", "Load the widow's cart", "You hear water moving through the pipes. The widow spits a mouthful on the auctioneer's shoes."},
			{"collect", "Collect your fee", "broker", "Return to Tessik Ro at the freight seal press south of Bilbousa starport on Nal Hutta (-754, 1623). Collect your share of the run."}
		},
		endings = {
			{"clear", "A clean run", "You cleared the port without an inspection and earned 3100 credits."},
			{"bluff", "A convincing story", "Customs accepted your cover. You earned the full 3100 credits."},
			{"cut", "The cost of doing business", "Tessik paid off the inspector out of your fee. Your share came to 2325 credits."}
		}
	},
	safe = {
		key = "quest/bilbousa_network_safe", title = "The Smuggler's Network - A Safe Bet",
		pay = 3900, risk = 40,
		description = "A Hutt keeps the dockworkers' tips in a safe. Tonight he's at the tables. I want the wage chips out before he has to come back for another stake.",
		summary = "You sliced the tip safe and paid the night shift. The boss still thinks the day shift took it.",
		question = "Who signed for the chips?",
		covers = {{"Your payslip covers sunrise.", "Day shift"}, {"Your payslip starts at moonrise.", "Night shift"}},
		steps = {
			{"stub", "Read the shift stub", "freight", "Find a shift stub by the cargo canopy at the south freight depot. The foreman reverses the order of the bells when he closes up.", "Read the foreman's stub", "The tally reads long, short, short. The last bell opens the lock first."},
			{"slice", "Slice the tip safe", "safe", "At the safe on the counting house's west wall, tap the bells backward. Listen for the catch before releasing the wage chips.", "Short, short, long", "A tray of chips rolls out on felt. Someone has written their rent on each one.", "Long, short, short", "Wrong end first. The safe prints a fresh deposit slip."},
			{"split", "Split the tips", "cargo", "Feed the chips into the empty cases at the freight stack. Clear any customs hold there so the porters can take their shares.", "Sort chips by shift", "The porters leave one chip in the safe. That's the boss's tip."},
			{"collect", "Collect your fee", "broker", "Return to Tessik Ro at the freight seal press south of Bilbousa starport on Nal Hutta (-754, 1623). Collect your share of the run."}
		},
		endings = {
			{"clear", "A clean run", "You cleared the port without an inspection and earned 3900 credits."},
			{"bluff", "A convincing story", "Customs accepted your cover. You earned the full 3900 credits."},
			{"cut", "The cost of doing business", "Tessik paid off the inspector out of your fee. Your share came to 2925 credits."}
		}
	},
	freight = {
		key = "quest/bilbousa_network_freight", title = "The Smuggler's Network - Dozen to a Pair",
		pay = 2200, risk = 15,
		description = "The Hutts put a levy on every pair of respirators. The cutters in the lower yards can't afford to breathe in pairs. Split the order.",
		summary = "You supplied the cutters with restricted respirators. For the first time in years the foreman could hear himself complain.",
		question = "What is in the sample case?",
		covers = {{"Your sample draws air in.", "Intake filters"}, {"Your sample blows dust out.", "Exhaust filters"}},
		steps = {
			{"masks", "Collect the respirators", "cage", "Pick up the restricted masks from the blind side of the impound cage. Each left filter has a matching right.", "Lift the canvas flap", "Twelve sets. Each half is worth less than the filing fee."},
			{"divide", "Break up the order", "cargo", "Use the instrument cases to separate left and right filters. Pairs attract the levy.", "Pack left and right separately", "One case wheezes in. The other wheezes out.", "Pack complete sets", "The scale rings up twelve levies. Separate the halves."},
			{"unload", "Supply the cutters", "bench", "Fit the filters at the cutters' test bench by the salvage workshop. If the port queries the order, answer from the bench.", "Reassemble the respirators", "The cutters put their masks on in silence. Someone finally turns off the old air pump."},
			{"collect", "Collect your fee", "broker", "Return to Tessik Ro at the freight seal press south of Bilbousa starport on Nal Hutta (-754, 1623). Collect your share of the run."}
		},
		endings = {
			{"clear", "A clean run", "You cleared the port without an inspection and earned 2200 credits."},
			{"bluff", "A convincing story", "Customs accepted your cover. You earned the full 2200 credits."},
			{"cut", "The cost of doing business", "Tessik paid off the inspector out of your fee. Your share came to 1650 credits."}
		}
	},
	spice = {
		key = "quest/bilbousa_network_spice", title = "The Smuggler's Network - The Blue Plate Special",
		pay = 3400, risk = 35,
		description = "The cook wants a batch of Blue Wake that passes for seasoning. Last time he served the inspectors first. Three of them asked for the recipe.",
		summary = "You blended a house order of Blue Wake. The cook sent back the empty tins, licked clean.",
		question = "What's the special today?",
		covers = {{"The cook has laid out the spoons.", "Soup"}, {"The kitchen is sharpening its carving knives.", "Roast"}},
		steps = {
			{"base", "Take the cook's order", "pantry", "Collect the sealed Blue Wake base and a cook's chit at the pantry by the cantina. Use the contract supplies at the bench.", "Take the sealed tins", "The cook draws two blue moons above a single white sun. 'Read the sky, master blender.'"},
			{"blend", "Blend the house order", "bench", "At the test bench by the salvage workshop, match the blue and white measures to the cook's two moons and one sun.", "Two blue, one white", "The mixture settles into the color of a perfect Bilbousa dawn.", "One blue, two white", "Pale enough for a hospital. The bench returns the sealed measures."},
			{"finish", "Finish the batch", "bench", "The order calls for loose seasoning. Mill the blend without pressing it into tablets.", "Mill and seal the powder", "The mill stamps a little dancing cook on each tin.", "Press the tablets", "The tablets jam the shaker. The cook needs powder."},
			{"serve", "Deliver the seasoning", "pantry", "Put the finished tins back in the cantina pantry. Handle any customs inspection at the pantry.", "Stack the finished tins", "The cook slips a tin behind the bar. 'That's for the soup. The rest is for the staff.'"},
			{"collect", "Collect your fee", "broker", "Return to Tessik Ro at the freight seal press south of Bilbousa starport on Nal Hutta (-754, 1623). Collect your share of the run."}
		},
		endings = {
			{"clear", "A clean run", "You cleared the port without an inspection and earned 3400 credits."},
			{"bluff", "A convincing story", "Customs accepted your cover. You earned the full 3400 credits."},
			{"cut", "The cost of doing business", "Tessik paid off the inspector out of your fee. Your share came to 2550 credits."}
		}
	},
	informant = {
		key = "quest/bilbousa_network_informant", title = "The Smuggler's Network - One More Mouth",
		pay = 4700, risk = 50,
		description = "Our tally clerk Lio counted a missing crewman at supper. They found out who told us. Get Lio to the westbound skiff while there's still a place at the table.",
		summary = "Lio reached the skiff with the real crew tally. At supper the foreman found a place set for every person on the list.",
		question = "Where does your porter work?",
		covers = {{"The pass smells of floor polish.", "Cleaning detail"}, {"The pass has a soup stain.", "Galley detail"}},
		steps = {
			{"pass", "Issue a relief pass", "customs", "Issue a relief porter's pass at the customs docket by the starport. Lio needs a job with no fixed berth.", "Stamp a relief pass", "The pass has a blank line for a home address. Leave it blank."},
			{"signal", "Signal the tally clerk", "signal", "Go on foot to the call box west of Shed Seven. Signal Lio when ready to escort the clerk west. You have five minutes after the signal.", "Whistle for Lio", "Lio steps out. 'They counted the plates. They forgot about the spoons.'"},
			{"escort", "Walk Lio to the skiff", "skiff", "Walk west on foot. Stay within 36 m of Lio. Use the skiff beacon with Lio within 12 m and clear any hail there. If separated, signal again at the call box.", "Call in the westbound skiff", "Lio counts the spoons in the galley. 'Enough for everybody.' The skiff pulls away."},
			{"collect", "Collect your fee", "broker", "Return to Tessik Ro at the freight seal press south of Bilbousa starport on Nal Hutta (-754, 1623). Collect your share of the run."}
		},
		endings = {
			{"clear", "A clean run", "You cleared the port without an inspection and earned 4700 credits."},
			{"bluff", "A convincing story", "Customs accepted your cover. You earned the full 4700 credits."},
			{"cut", "The cost of doing business", "Tessik paid off the inspector out of your fee. Your share came to 3525 credits."}
		}
	},
	imperial = {
		key = "quest/bilbousa_network_imperial", title = "The Smuggler's Network - Property of the Empire",
		pay = 5200, risk = 60,
		description = "An Imperial survey team lost its rangefinders at sabacc. A customs lieutenant bought them for a song. The marsh pilots need them in the fog.",
		summary = "The pilots took the rangefinders out into the fog. An Imperial launch spent the night looking for its own equipment in a laundry bin.",
		question = "What did you survey?",
		covers = {{"Your survey sheet shows water depths.", "Channel survey"}, {"Your sheet lists trees by canopy height.", "Timber survey"}},
		steps = {
			{"optics", "Collect the rangefinders", "safe", "Recover the stolen Imperial rangefinders from the safe on the west wall of the counting house. Note where the lieutenant left the tracking tag.", "Take the lieutenant's case", "The tag is sewn into the lining. The lenses themselves are clean."},
			{"tag", "Divert the tracking tag", "pantry", "Use the laundry bin by the cantina pantry. Make sure the tracking signal stays with the dirty linens.", "Discard the lining", "The cart trundles away. A pair of white helmets follows it.", "Discard the lenses", "The lenses are the part the pilots paid for. The stitching carries the signal."},
			{"mark", "Change the consignment", "customs", "At the port customs docket, file the optics as used survey stock bound for the marsh.", "File the survey return", "The docket accepts the return. The Empire is now paying the freight."},
			{"supply", "Equip the marsh pilots", "skiff", "Use the west skiff beacon to transfer the rangefinders. Answer any customs hail before the pilots head into the marsh.", "Hand off the rangefinders", "A pilot flashes a light from across the marsh. Then it disappears into the fog."},
			{"collect", "Collect your fee", "broker", "Return to Tessik Ro at the freight seal press south of Bilbousa starport on Nal Hutta (-754, 1623). Collect your share of the run."}
		},
		endings = {
			{"clear", "A clean run", "You cleared the port without an inspection and earned 5200 credits."},
			{"bluff", "A convincing story", "Customs accepted your cover. You earned the full 5200 credits."},
			{"cut", "The cost of doing business", "Tessik paid off the inspector out of your fee. Your share came to 3900 credits."}
		}
	},
}

local terminal = "tangible/furniture/all/frn_all_data_terminal_free_s1"
local caseModel = "tangible/furniture/all/frn_all_toolchest_lg_s01"
local sites = {
	broker = {x=-754, y=1623, angle=140},
	cargo = {x=-779, y=1679, angle=270, model=caseModel, label="Freight Stack - Instrument Cases"},
	customs = {x=-731, y=1712, angle=90, model=terminal, label="Port Customs - Auction Docket"},
	cage = {x=-807, y=1686, angle=90, model=caseModel, label="Impound Cage - Auction Lots"},
	bench = {x=-821, y=1667, angle=135, model="tangible/furniture/all/frn_all_technical_console_s01", label="Cutters' Test Bench"},
	safe = {x=-699, y=1504, angle=270, model=caseModel, label="Counting House - Deposit Safe"},
	pantry = {x=-683, y=1584, angle=0, model=caseModel, label="Cantina Pantry - Cook's Stores"},
	freight = {x=-860, y=1475, angle=180, model=caseModel, label="South Freight Depot - Consignments"},
	signal = {x=-1071, y=1810, angle=270, model=terminal, label="Shed Seven - Night Call Box"},
	skiff = {x=-1190, y=1810, angle=90, model="tangible/furniture/all/frn_all_data_terminal_free_s2", label="Westbound Skiff Beacon"},
	band = {x=378, y=4780, zone="lok", angle=30, model=caseModel, label="Road Case - The Tone Deaf Six"}
}

local function get(p, k) return readScreenPlayData(p, case, k) or "" end
local function put(p, k, v) writeScreenPlayData(p, case, k, tostring(v)) end
local function erase(p, k) deleteScreenPlayData(p, case, k) end
local function number(p, k) return tonumber(get(p, k)) or 0 end
local function oid(obj) return SceneObject(obj):getObjectID() end
local function tell(p, msg) CreatureObject(p):sendSystemMessage(msg) end
local function slot(name) return case .. ":site:" .. name end
local function zone(site) return site.zone or "hutta" end
local function placed(obj, at)
	return obj and SceneObject(obj):getZoneName() == zone(at) and SceneObject(obj):getParentID() == 0
end
local function present(name)
	local id = readData(slot(name))
	return isZoneEnabled(zone(sites[name])) and id ~= 0 and placed(getSceneObject(id), sites[name])
end
local function spawn(name, at)
	if present(name) then return true end
	local z = zone(at)
	local h = getWorldFloor(at.x, at.y, z)
	if not h then return false end
	local obj
	if name == "broker" then
		obj = spawnMobile(z, "bilbousa_network_broker", 0, at.x, h, at.y, at.angle, 0)
	else
		obj = spawnSceneObject(z, "object/" .. at.model .. ".iff", at.x, h, at.y, 0, math.rad(at.angle))
	end
	if not placed(obj, at) then
		if obj then SceneObject(obj):destroyObjectFromWorld() end
		return false
	end
	if at.model then
		SceneObject(obj):setCustomObjectName(at.label)
		SceneObject(obj):setObjectMenuComponent("BilbousaNetworkMenu")
	else
		AiAgent(obj):addObjectFlag(AI_STATIC)
	end
	writeData(slot(name), oid(obj))
	return true
end
function BilbousaSmugglersNetwork:start()
	if not isZoneEnabled("hutta") then return end
	local missing = false
	for name, at in pairs(sites) do
		if isZoneEnabled(zone(at)) and not spawn(name, at) then missing = true end
	end
	if missing then createEvent(60000, case, "start", nil, "") end
end

local function near(p, obj, name)
	if not p or not obj or not SceneObject(p):isPlayerCreature() or oid(obj) ~= readData(slot(name)) then return false end
	local actor, at = CreatureObject(p), sites[name]
	return actor:getPlayerObject() and not actor:isDead() and not actor:isIncapacitated() and not actor:isInCombat()
		and isZoneEnabled(zone(at)) and placed(p, at) and placed(obj, at) and SceneObject(p):getDistanceTo3d(obj) <= 6
end

-- The completed customs case survives respecs. Only current Masters can work.
local greetings = {
	network = "Vessa gave the captains a vote. Six votes for hiring you, one for paying you. Lucky for you, I keep the purse.",
	independent = "Your distribution codes opened the door. Mind closing it? I charge extra for an audience.",
	cartel = "Your Hutt friends sent me a list of captains. They forgot to take your name off it. Best keep working."
}
local function access(p)
	if not CreatureObject(p):hasEffectiveSkill("combat_smuggler_master") then return "skill" end
	local ending = BilbousaNothingToDeclare and BilbousaNothingToDeclare:getCase(p)
	if not greetings[ending] then return "customs" end
	return nil, ending
end
local function current(p)
	local job = get(p, "job")
	return stories[job], number(p, "step"), job
end

-- A new run replaces only its own completed mask. On withdrawal restore the
-- last paid receipt for that route, without altering its counter or timer.
local function sync(p, story, step, result, notify)
	local key = story.key
	local rows = #story.steps
	if not Journal.active(p, key) then
		if Journal.done(p, key) then
			if result then return end
			Journal.regrant(p, key, notify)
		else
			Journal.begin(p, key, notify)
		end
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
local function intercepted(p, story, step, job)
	return step == #story.steps - 1 and number(p, "roll_" .. job) <= story.risk
end
local function directions(p, story, step, job)
	local text = story.steps[step][4]
	if intercepted(p, story, step, job) then
		local cover = story.covers[number(p, "cover_" .. job)]
		text = text .. " Customs hail! " .. story.question .. " " .. cover[1] .. " A bad answer costs a quarter of the fee."
	end
	return text
end
local function mark(p, story, step, job, notify)
	local row = story.steps[step]
	local at = sites[row[3]]
	if access(p) or not isZoneEnabled(zone(at)) then Journal.clearWaypoint(p, story.key) return end
	local desc = directions(p, story, step, job)
	Journal.waypoint(p, story.key, zone(at), at.x, 0, at.y, row[2], desc)
	if notify then tell(p, row[2] .. ". " .. desc) end
end
local function advance(p, step)
	local story, _, job = current(p)
	put(p, "step", step)
	sync(p, story, step, nil, true)
	mark(p, story, step, job, true)
end

-- Lio is private to one attempt. Keep world IDs transient and carry the
-- follower ID in the timer so an old event cannot cancel a later crossing.
local function escortKey(owner) return case .. ":escort:" .. owner end
local function follower(owner)
	local id = readData(escortKey(owner))
	local npc = id ~= 0 and getSceneObject(id)
	if npc and SceneObject(npc):isAiAgent() and AiAgent(npc):getCreatureTemplateName() == "bilbousa_network_lio" then return npc end
end
local function release(owner)
	local npc = follower(owner)
	deleteData(escortKey(owner))
	if npc then
		AiAgent(npc):setFollowObject(nil)
		SceneObject(npc):destroyObjectFromWorld()
	end
end
local function signal(p)
	if CreatureObject(p):isRidingMount() then tell(p, "Dismount before calling Lio.") return false end
	local owner = oid(p)
	release(owner)
	local x, y = sites.signal.x - 3, sites.signal.y
	local h = getWorldFloor(x, y, "hutta")
	local npc = h and spawnMobile("hutta", "bilbousa_network_lio", 0, x, h, y, -90, 0)
	if not npc then tell(p, "No answer. Signal Lio again.") return false end
	writeData(escortKey(owner), oid(npc))
	local agent = AiAgent(npc)
	agent:removeObjectFlag(AI_STATIONARY)
	agent:addObjectFlag(AI_NOAIAGGRO)
	agent:addObjectFlag(AI_ESCORT)
	agent:addObjectFlag(AI_FOLLOW)
	agent:setFollowObject(p)
	agent:setMovementState(AI_FOLLOWING)
	agent:setAITemplate()
	put(p, "deadline", getTimestamp() + 300)
	createEvent(3000, case, "checkEscort", nil, owner .. ":" .. oid(npc))
	return true
end
local function closeEnough(p, limit)
	local npc = follower(oid(p))
	local actor = CreatureObject(p)
	return npc and placed(npc, sites.skiff) and placed(p, sites.skiff) and not CreatureObject(npc):isDead()
		and not actor:isRidingMount() and not actor:isDead() and not actor:isIncapacitated()
		and getTimestamp() < number(p, "deadline") and SceneObject(p):getDistanceTo3d(npc) <= limit
end
local function regroup(p)
	release(oid(p))
	erase(p, "deadline")
	tell(p, "Lio slipped back into hiding. Signal again at the Shed Seven call box.")
	advance(p, 2)
end
function BilbousaSmugglersNetwork:checkEscort(_, args)
	local owner, id = args:match("^(%d+):(%d+)$")
	if not owner or readData(escortKey(owner)) ~= tonumber(id) then return end
	local p = getSceneObject(tonumber(owner))
	local ghost = p and SceneObject(p):isPlayerCreature() and CreatureObject(p):getPlayerObject()
	if not ghost or not PlayerObject(ghost):isOnline() or get(p, "job") ~= "informant" or number(p, "step") ~= 3 then
		release(owner)
	elseif access(p) or not closeEnough(p, 36) then
		regroup(p)
	else
		createEvent(3000, case, "checkEscort", nil, args)
	end
end

function BilbousaSmugglersNetwork:playerLoggedIn(p)
	if not p or not CreatureObject(p):getPlayerObject() then return end
	local story, step, job = current(p)
	for name, other in pairs(stories) do
		local receipt = get(p, "receipt_" .. name)
		if name ~= job and receipt ~= "" then sync(p, other, 0, receipt, false) end
	end
	if not story or not story.steps[step] then return end
	if story.steps[step][1] == "escort" and (access(p) or not closeEnough(p, 36)) then regroup(p) return end
	sync(p, story, step, nil, false)
	mark(p, story, step, job, false)
end

-- Resolve again on selection. A radial opened before moving, losing Master,
-- or progressing to the next operation at this same bench is stale.
BilbousaNetworkMenu = {}
local function options(obj, p)
	if not p or not SceneObject(p):isPlayerCreature() then return end
	local story, step, job = current(p)
	local row = story and story.steps[step]
	if not row or not row[5] or not near(p, obj, row[3]) or access(p) then return end
	local offset = 20 + 2 * step
	if intercepted(p, story, step, job) then
		return {{43, "Read cover papers"}, {40, "Customs - " .. story.covers[1][2]}, {41, "Customs - " .. story.covers[2][2]},
			{42, "Let Tessik pay customs (25% of fee)"}}, row
	end
	local choices = {{offset, row[5]}}
	if row[7] then
		local position = (step == 2 and job ~= "safe") and 1 or 2
		table.insert(choices, position, {offset+1, row[7]})
	end
	return choices, row
end

function BilbousaNetworkMenu:fillObjectMenuResponse(obj, menu, p)
	for _, opt in ipairs(options(obj, p) or {}) do LuaObjectMenuResponse(menu):addRadialMenuItem(opt[1], 3, opt[2]) end
end
function BilbousaNetworkMenu:handleObjectMenuSelect(obj, p, selection)
	local choices, row = options(obj, p)
	local valid = false
	for _, opt in ipairs(choices or {}) do if selection == opt[1] then valid = true end end
	if not valid then return 0 end
	local story, step, job = current(p)
	if selection == 43 then tell(p, directions(p, story, step, job)) return 0 end
	if row[7] and selection == 21 + 2 * step then tell(p, row[8]) return 0 end
	if row[1] == "signal" and not signal(p) then return 0 end
	if row[1] == "escort" then
		if not closeEnough(p, 36) then regroup(p) return 0 end
		if not closeEnough(p, 12) then tell(p, "Wait for Lio to come within 12 meters of you.") return 0 end
		release(oid(p))
		erase(p, "deadline")
	end
	if step == #story.steps - 1 then
		local result = "clear"
		if intercepted(p, story, step, job) then
			if selection == 39 + number(p, "cover_" .. job) then
				result = "bluff"
				tell(p, "Customs waves you through. Tessik owes you every credit.")
			else
				result = "cut"
				tell(p, "Tessik pays the inspector a quarter of your fee. The line goes quiet.")
			end
		end
		put(p, "result", result)
	end
	tell(p, row[6])
	advance(p, step + 1)
	return 0
end

local function delay(p, job)
	return number(p, "due_" .. job) - getTimestamp()
end
local function unavailable(p, job)
	local wait = delay(p, job)
	if wait > 0 then return "The last buyer is still in sight. Give it " .. math.ceil(wait / 60) .. " min." end
	for _, row in ipairs(stories[job].steps) do
		if not present(row[3]) then
			if row[3] == "band" then return "The Lok connection is down. Try a local run." end
			return "My contact missed check-in. Try a different run or ask again in a minute."
		end
	end
end
local function accept(p, job)
	-- A pending inspection follows the job across withdrawals and restarts.
	if get(p, "roll_" .. job) == "" then
		put(p, "roll_" .. job, math.random(100))
		put(p, "cover_" .. job, math.random(2))
	end
	put(p, "job", job)
	advance(p, 1)
end
local function clearRun(p, story)
	if story == stories.informant then release(oid(p)) end
	for _, field in ipairs({"job", "step", "result", "deadline"}) do erase(p, field) end
	Journal.clearWaypoint(p, story.key)
end
local function withdraw(p, story, job)
	clearRun(p, story)
	Journal.abort(p, story.key, false)
	local prior = get(p, "receipt_" .. job)
	if prior ~= "" then sync(p, story, 0, prior, false) end
end
local function fee(p, story)
	local result = get(p, "result")
	if result == "cut" then return math.floor(story.pay * 3 / 4) end
	if result == "clear" or result == "bluff" then return story.pay end
end
local function settle(p, story, job)
	local amount, result = fee(p, story), get(p, "result")
	if not amount then return end
	clearRun(p, story)
	put(p, "receipt_" .. job, result)
	put(p, "due_" .. job, getTimestamp() + 1800)
	put(p, "runs_" .. job, number(p, "runs_" .. job) + 1)
	erase(p, "roll_" .. job)
	erase(p, "cover_" .. job)
	sync(p, story, 0, result, true)
	CreatureObject(p):addBankCredits(amount, true)
	tell(p, story.title .. " complete. " .. amount .. " credits deposited. This route reopens in 30 minutes.")
	return amount
end

BilbousaNetworkHandler = conv_handler:new {}
local function meeting(p, npc)
	if not near(p, npc, "broker") then return "away" end
	local lock, ending = access(p)
	if lock then return lock end
	local story, step, job = current(p)
	if not story then return "offer", ending end
	if step == #story.steps and fee(p, story) then return "pay_" .. job end
	return "working"
end
local function personal(screen, text)
	local copy = LuaConversationScreen(screen):cloneScreen()
	LuaConversationScreen(copy):setCustomDialogText(text)
	return copy
end
local function ledger(p)
	local lines = {}
	for _, job in ipairs({"contraband", "impound", "safe", "freight", "spice", "informant", "imperial"}) do
		local wait = delay(p, job)
		local note = wait > 0 and " (" .. math.ceil(wait / 60) .. " min)" or ""
		table.insert(lines, job .. " " .. number(p, "runs_" .. job) .. note)
	end
	return "Paid runs, with time left on each buyer. " .. table.concat(lines, ", ") .. "."
end
function BilbousaNetworkHandler:getInitialScreen(p, npc, template)
	local page = meeting(p, npc)
	return LuaConversationTemplate(template):getScreen(page)
end
function BilbousaNetworkHandler:runScreenHandlers(template, p, npc, selected, screen)
	if not screen then return end
	local function show(name) return LuaConversationTemplate(template):getScreen(name) end
	local page, ending = meeting(p, npc)
	local action = LuaConversationScreen(screen):getScreenID()
	if page == "away" or page == "skill" or page == "customs" then return show(page) end
	if action == "later" then return screen end
	if page == "offer" then
		if action == "offer" then return personal(screen, greetings[ending] .. " One job at a time. Which book?") end
		if action == "cargo" or action == "field" then return screen end
		if action == "ledger" then return personal(screen, ledger(p)) end
		local job = action:match("^brief_(%a+)$") or action:match("^take_(%a+)$")
		local story = stories[job]
		if not story then return show("away") end
		local blocked = unavailable(p, job)
		if blocked then return personal(show("closed"), blocked) end
		if action == "brief_" .. job then
			return personal(screen, story.description .. " " .. story.pay .. " credits. " .. story.risk
				.. "% inspection risk. Answer from your papers or lose a quarter of the fee.")
		end
		accept(p, job)
		return personal(screen, "Booked. " .. story.steps[1][4])
	end
	local story, step, job = current(p)
	if page == "working" then
		if action == "working" then return personal(screen, story.title .. ". " .. directions(p, story, step, job)) end
		if action == "remind" then mark(p, story, step, job, true) return screen end
		if action == "cancel" then return screen end
		if action == "drop" then withdraw(p, story, job) return screen end
	elseif action == page then
		return personal(screen, story.summary .. " Your share is " .. fee(p, story) .. " credits.")
	elseif action == "cash_" .. job then
		local amount = settle(p, story, job)
		return personal(screen, "Count it. " .. amount .. " credits. That buyer needs half an hour. I have other names in the book.")
	end
	return show("away")
end
