local Journal = require("managers.quest.journal")
local zone, key = "hutta", "quest/bilbousa_third_bell"
local title, case = "The Third Bell", "BilbousaThirdBell"
local pattern = "Seven Suns / M-77 / west intake / three gates / lower works"
local tapestry = "object/tangible/furniture/decorative/tatooine_tapestry.iff"

BilbousaThirdBell = ScreenPlay:new {numberOfActs = 1, screenplayName = case}
registerScreenPlay("BilbousaThirdBell", true)

local chapters = {
	"A Broken Lift", "A Weaver's Secret", "The Night Shift", "Missing from the Manifest",
	"When the Lights Go Out", "The Third Bell", "Beyond the River"
}
local objectives = {
	pin = {1, -834, 1648, "Ask Kett in the salvage yard for a tow pin with a split ring."},
	fit = {1, -906, 1634, "Bring the pin to Nub in the slave quarters."},
	hem = {2, -776, 1506, "Use the mending basket outside the west wall of the bazaar pen. Find Nima's hem."},
	load = {3, -907, 1632, "Ask Olan beside Nub to pack supplies for the escape."},
	parcel = {3, -776, 1506, "Leave Pell's loaf in the mending basket and check for a reply."},
	roll = {4, -757, 1498, "Use the labor register by the auction. Change the manifest or take a copy to Kavru."},
	broker = {4, -765, 1492, "Meet Kavru at the auction. Sell the names or back out before he stamps the roll."},
	power = {5, -938, 1662, "Use the avenue relay. Black out the guards' watch circuit without stopping the lift."},
	bell = {6, -980, 1668, "Signal on foot at the west lamp behind the workers' quarters. Lead both workers west within fifteen minutes."},
	ford = {6, -1050, 1678, "Bring Siv and Bran to the checkpoint. Use Olan's supplies or fight the patrol."},
	defend = {6, -1050, 1678, "Stay near the checkpoint. Defeat Kavru's slave catcher and his collared akk dog."},
	dock = {6, -1163, 1720, "Lead both workers northwest to the landing and open the mooring chest by the stern of the skiff."},
	ashore = {7, -1161, 1722, "Talk to Marda at the landing. Protect the refuge or send Siv's testimony to the Guild."}
}

local outcomes = {
	home = {credits = 3000, result = "The boat got through. Marda burned the roll. Only the boatmen know where the two went."},
	testify = {credits = 3000, result = "The Guild has Siv's sworn account of the lower works. Bran's name stayed off the wire."},
	sold = {credits = 4000, result = "Kavru bought both names. The boat left empty. Two fresh bunks filled in the lower works."}
}

local function stage(p)
	local value = readScreenPlayData(p, case, "stage")
	return value and value ~= "" and value or "offer"
end

-- Persistent lead for The Hutt Behind the Curtain, independent of the souvenir.
function BilbousaThirdBell:getCase(p)
	local ending = stage(p):match("^done_(%a+)$")
	if outcomes[ending] then
		return ending, readScreenPlayData(p, case, "supply"), readScreenPlayData(p, case, "method"), readScreenPlayData(p, case, "map")
	end
end

local function tell(p, message) CreatureObject(p):sendSystemMessage(message) end
local function objectId(p) return SceneObject(p):getObjectID() end
local function group(owner) return case .. ":escape:" .. owner .. ":" end
local function killKey(id) return case .. ":pursuer:" .. id end
local walking = {ford = true, defend = true, dock = true}

-- Stable zero-based task rows. Reconstruct only the path this character took.
local journalRows = {
	"pin", "fit", "hem", "load", "parcel", "roll", "broker", "power",
	"bell", "ford", "defend", "dock", "ashore", "done_home", "done_testify", "done_sold"
}
local index = {}
for i, name in ipairs(journalRows) do index[name] = i - 1 end
local previous = {
	fit = "pin", hem = "fit", load = "hem", parcel = "load", roll = "parcel", broker = "roll",
	power = "roll", bell = "power", ford = "bell", defend = "ford", dock = "defend", ashore = "dock",
	done_home = "ashore", done_testify = "ashore", done_sold = "broker"
}

local function syncJournal(p, state, notify)
	if state == "offer" then Journal.abort(p, key, notify) return end
	if not index[state] or Journal.done(p, key) then return end
	if not Journal.active(p, key) and not Journal.begin(p, key, notify and state == "pin") then return end
	local complete = {}
	local finished = state:match("^done_")
	local cursor = state
	while cursor do
		if finished or cursor ~= state then complete[cursor] = true end
		if cursor == "dock" and readScreenPlayData(p, case, "method") ~= "fight" then
			cursor = "ford"
		else
			cursor = previous[cursor]
		end
	end
	for i, name in ipairs(journalRows) do
		local n = i - 1
		if complete[name] then
			if not Journal.taskDone(p, key, n) then Journal.task(p, key, n, "complete", false) end
		elseif name ~= state and (Journal.taskActive(p, key, n) or Journal.taskDone(p, key, n)) then
			Journal.task(p, key, n, "clear", false)
		end
	end
	if finished then
		Journal.complete(p, key, notify)
	elseif not Journal.taskActive(p, key, index[state]) then
		Journal.task(p, key, index[state], "active", notify)
	end
	if walking[state] then
		local left = readData(group(objectId(p)) .. "deadline") - getTimestamp()
		Journal.timer(p, key, index[state], math.max(0, left))
	end
end

local function mark(p, state)
	local goal = objectives[state]
	local label = "Third Bell " .. goal[1] .. "/7 - " .. chapters[goal[1]]
	Journal.waypoint(p, key, zone, goal[2], 0, goal[3], label, goal[4])
	tell(p, label .. ". " .. goal[4])
end

local function advance(p, state)
	local prior = stage(p)
	if walking[prior] then Journal.timer(p, key, index[prior], 0) end
	writeScreenPlayData(p, case, "stage", state)
	syncJournal(p, state, true)
	if objectives[state] then mark(p, state) else Journal.clearWaypoint(p, key) end
end

-- A timer carries the first follower's ID so a stale callback cannot reset a retry.
local function mobile(role, x, y, heading)
	local h = getWorldFloor(x, y, zone)
	if h then return spawnMobile(zone, "bilbousa_bell_" .. role, 0, x, h, y, heading, 0) end
end

local function live(id, role)
	local npc = id ~= 0 and getSceneObject(id)
	if npc and SceneObject(npc):isAiAgent() and SceneObject(npc):getZoneName() == zone
		and AiAgent(npc):getCreatureTemplateName() == "bilbousa_bell_" .. role and not CreatureObject(npc):isDead() then
		return npc
	end
end

local workers = {{"welder", -977, 1669}, {"miner", -983, 1669}}
local patrol = {{"handler", -1059, 1675}, {"hound", -1057, 1686}}

local function clearEscape(owner)
	local prefix = group(owner)
	deleteData(prefix .. "deadline")
	for _, role in ipairs({"welder", "miner", "handler", "hound"}) do
		local id = readData(prefix .. role)
		if id ~= 0 then
			deleteData(prefix .. role)
			local npc = live(id, role)
			if role == "handler" or role == "hound" then
				deleteData(killKey(id))
			elseif npc then
				AiAgent(npc):setFollowObject(nil)
			end
			if npc then SceneObject(npc):destroyObjectFromWorld() end
		end
	end
end

local function resetEscape(p)
	clearEscape(objectId(p))
	deleteScreenPlayData(p, case, "method")
	tell(p, "The shift scattered. Olan still has the supplies. Signal again at the west lamp.")
	advance(p, "bell")
end

local function escapeValid(p)
	local player, obj = CreatureObject(p), SceneObject(p)
	local prefix = group(objectId(p))
	if obj:getZoneName() ~= zone or obj:getParentID() ~= 0 or player:isDead() or player:isRidingMount()
		or getTimestamp() >= readData(prefix .. "deadline") or math.abs(obj:getWorldPositionX() + 1070) > 130
		or math.abs(obj:getWorldPositionY() - 1690) > 90 then return false end
	local farthest = 0
	for _, member in ipairs(workers) do
		local npc = live(readData(prefix .. member[1]), member[1])
		if not npc then return false end
		farthest = math.max(farthest, obj:getDistanceTo3d(npc))
	end
	return farthest <= 64, farthest
end

function BilbousaThirdBell:playerLoggedIn(p)
	if not p or not CreatureObject(p):getPlayerObject() then return end
	local state = stage(p)
	if walking[state] and not escapeValid(p) then resetEscape(p) return end
	if state ~= "offer" then syncJournal(p, state, false) end
end

local function signal(p)
	local owner = objectId(p)
	local prefix = group(owner)
	clearEscape(owner)
	for _, member in ipairs(workers) do
		local npc = mobile(member[1], member[2], member[3], 90)
		if not npc then resetEscape(p) return end
		writeData(prefix .. member[1], objectId(npc))
		local agent = AiAgent(npc)
		agent:removeObjectFlag(AI_STATIONARY)
		agent:addObjectFlag(AI_NOAIAGGRO)
		agent:addObjectFlag(AI_ESCORT)
		agent:addObjectFlag(AI_FOLLOW)
		agent:setFollowObject(p)
		agent:setMovementState(AI_FOLLOWING)
		agent:setAITemplate()
	end
	writeData(prefix .. "deadline", getTimestamp() + 900)
	tell(p, "One bell. Two. On the third, two figures tumble out of the chute. Siv whispers, 'Go. I'll keep Bran on his feet.'")
	advance(p, "ford")
	createEvent(3000, case, "checkEscape", nil, owner .. ":" .. readData(prefix .. "welder"))
end

function BilbousaThirdBell:hunterDown(victim, attacker)
	if victim and attacker then
		local flag = killKey(objectId(victim))
		if readData(flag) == 1 then writeData(flag, 2) end
	end
	return 1
end

local function ambush(p)
	local prefix, enemies = group(objectId(p)), {}
	for i, member in ipairs(patrol) do
		local npc = mobile(member[1], member[2], member[3], 90)
		if not npc then resetEscape(p) return end
		writeData(prefix .. member[1], objectId(npc))
		writeData(killKey(objectId(npc)), 1)
		createObserver(OBJECTDESTRUCTION, case, "hunterDown", npc)
		enemies[i] = npc
	end
	writeScreenPlayData(p, case, "method", "fight")
	advance(p, "defend")
	for _, npc in ipairs(enemies) do AiAgent(npc):setDefender(p) end
end

function BilbousaThirdBell:checkEscape(_, args)
	local owner, first = args:match("^(%d+):(%d+)$")
	if not owner or readData(group(owner) .. "welder") ~= tonumber(first) then return end
	local p = getSceneObject(tonumber(owner))
	local ghost = p and SceneObject(p):isPlayerCreature() and CreatureObject(p):getPlayerObject()
	if not ghost or not PlayerObject(ghost):isOnline() or not walking[stage(p)] then clearEscape(owner) return end
	if not escapeValid(p) then resetEscape(p) return end
	if stage(p) == "defend" then
		local obj = SceneObject(p)
		if math.abs(obj:getWorldPositionX() + 1050) > 75 or math.abs(obj:getWorldPositionY() - 1678) > 75 then
			resetEscape(p)
			return
		end
		local down = 0
		for _, member in ipairs(patrol) do
			local id = readData(group(owner) .. member[1])
			if readData(killKey(id)) == 2 then
				down = down + 1
			elseif not live(id, member[1]) then
				resetEscape(p)
				return
			end
		end
		if down == #patrol and not CreatureObject(p):isIncapacitated() then
			tell(p, "Bran lifts a chain from the slave catcher's belt. Each link is stamped with a seven-pointed sun.")
			advance(p, "dock")
		end
	end
	createEvent(3000, case, "checkEscape", nil, args)
end

local function near(p, target)
	if not p or not target or not SceneObject(p):isPlayerCreature() then return false end
	local player = CreatureObject(p)
	return player:getPlayerObject() and not player:isDead() and not player:isIncapacitated() and not player:isInCombat()
		and SceneObject(p):getZoneName() == zone and SceneObject(target):getZoneName() == zone
		and SceneObject(p):getParentID() == SceneObject(target):getParentID() and SceneObject(p):getDistanceTo3d(target) <= 6
end

local slots = {fitter = "quarters:3", purser = "salvage:2", loader = "quarters:2", broker = "auction:1"}
local pilotKey = case .. ":pilot"
local steps = {
	offer = {who = "fitter", accept = "pin"},
	pin = {who = "purser", take_pin = "fit"},
	fit = {who = "fitter", weaver = "hem"},
	load = {who = "loader", papers = "parcel", whistle = "parcel"},
	broker = {who = "broker", sold = "done_sold", retract = "roll"},
	ashore = {who = "bell_pilot", home = "done_home", testify = "done_testify"}
}

local function meeting(p, npc)
	if not near(p, npc) or not SceneObject(npc):isAiAgent() or CreatureObject(npc):isDead() or CreatureObject(npc):isInCombat() then return end
	local role = AiAgent(npc):getCreatureTemplateName():match("^bilbousa_(.+)$")
	local slot = role == "bell_pilot" and pilotKey or slots[role] and "BilbousaStreetLife:" .. slots[role]
	if not slot or readData(slot) ~= objectId(npc) then return end
	local state = stage(p)
	if steps[state] and steps[state].who == role then return state, state end
	if role == "fitter" then
		if objectives[state] then return "working", state end
		if BilbousaThirdBell:getCase(p) then return "lead", state end
		return
	end
	if role == "bell_pilot" and BilbousaThirdBell:getCase(p) then return state == "done_sold" and "empty" or "safe", state end
	return "idle_" .. role, state
end

local function settle(p, ending)
	if readScreenPlayData(p, case, "map") ~= pattern then return "away" end
	local bag = SceneObject(p):getSlottedObject("inventory")
	if not bag or SceneObject(bag):isContainerFullRecursive() then return "full" end
	local item = giveItem(bag, tapestry, -1)
	if not item then return "full" end
	SceneObject(item):setCustomObjectName("Nima's embroidered map - The Third Bell")
	if ending == "sold" then writeScreenPlayData(p, case, "method", "betrayal") end
	advance(p, "done_" .. ending)
	CreatureObject(p):addBankCredits(outcomes[ending].credits, true)
	tell(p, title .. " complete. " .. outcomes[ending].credits .. " credits deposited.")
	tell(p, "The Hutt Behind the Curtain - Nima's embroidered map recorded. Nub keeps a copy of the pattern.")
	tell(p, "The Third Bell - Ask Tev Anlo at the river landing (-1159, 1719) about two more bowls.")
	if BilbousaCurtain then BilbousaCurtain:invite(p) end
end

local finch = {
	pirates = "Taro sold the book. The crew got out. Seems a shame to leave the people who built the winch in chains.",
	guild = "The Guild took Taro alive. Still waiting for them to ask whose stamp was on his advance.",
	workers = "Seli got the wages out. Half the yard's buying you a drink. The other half can't leave.",
	hutt = "The hotel bought both books. Funny how the same people can still afford to buy a whole shift.",
	self = "You've got the mill's pay in your pocket. Spare a thought for the ones who earned it."
}

local function personal(screen, text)
	local copy = LuaConversationScreen(screen):cloneScreen()
	LuaConversationScreen(copy):setCustomDialogText(text)
	return copy
end

ThirdBellHandler = conv_handler:new {}

function ThirdBellHandler:getInitialScreen(p, npc, template)
	local page = meeting(p, npc)
	return LuaConversationTemplate(template):getScreen(page or "away")
end

function ThirdBellHandler:runScreenHandlers(template, p, npc, selected, screen)
	if not screen then return screen end
	local page, state = meeting(p, npc)
	local convo = LuaConversationTemplate(template)
	if not page then return convo:getScreen("away") end
	local action = LuaConversationScreen(screen):getScreenID()
	if NothingToDeclareHandler and action:match("^nd_") then
		return NothingToDeclareHandler:runScreenHandlers(template, p, npc, selected, screen)
	end
	if page == action then
		if page == "working" then return personal(screen, chapters[objectives[state][1]] .. ". " .. objectives[state][4]) end
		if page == "pin" and BilbousaTinFinch then
			local ending = BilbousaTinFinch:getCase(p)
			if finch[ending] then return personal(screen, finch[ending] .. " I've still got a spare tow pin from the Tin Finch.") end
		end
		return screen
	end
	if action == "later" then return screen end
	if page == "working" then
		if action == "directions" then
			syncJournal(p, state, false)
			mark(p, state)
		elseif action == "withdraw" then
			clearEscape(objectId(p))
			for _, field in ipairs({"map", "supply", "method"}) do deleteScreenPlayData(p, case, field) end
			advance(p, "offer")
		elseif action ~= "confirm" then
			return convo:getScreen("away")
		end
		return screen
	end
	if page == "lead" and action == "record" then
		local ending, _, _, map = BilbousaThirdBell:getCase(p)
		local connection = "Find out who owns the paper on that mill."
		if BilbousaTinFinch then
			local _, _, chit = BilbousaTinFinch:getCase(p)
			if chit then connection = "The seven-pointed sun matches the mark on the Tin Finch chit " .. chit .. ". Same buyer." end
		end
		return personal(screen, outcomes[ending].result .. " Nima's stitches read " .. map .. ". " .. connection)
	end
	if page ~= state then return convo:getScreen("away") end
	local nextState = steps[state][action]
	if nextState then
		if outcomes[action] then
			local problem = settle(p, action)
			if problem then return convo:getScreen(problem) end
		else
			if state == "load" then writeScreenPlayData(p, case, "supply", action) end
			advance(p, nextState)
		end
	elseif action ~= "ramp" and action ~= "reason" and action ~= "stamp" and action ~= "kit"
		and action ~= "price" and action ~= "terms" and action ~= "account" then
		return convo:getScreen("away")
	end
	return screen
end

-- The basket is outside the sealed pen. Darkness and the altered manifest
-- belong to the character's story. Leave the city's lights and patrols alone.
local terminal = "all/frn_all_data_terminal_free_s2"
local sites = {
	hem = {"decorative/basket_closed", "Nima's mending basket", 270},
	roll = {terminal, "Bazaar labor register", 90},
	power = {terminal, "Avenue power relay", 0},
	bell = {"decorative/streetlamp", "West lamp - third bell signal"},
	ford = {terminal, "River checkpoint", 90},
	dock = {"all/frn_all_toolchest_lg_s01", "Marda's mooring chest", 90}
}

local function siteKey(name) return case .. ":site:" .. name end

function BilbousaThirdBell:start()
	if not isZoneEnabled(zone) then return end
	local missing = false
	if not live(readData(pilotKey), "pilot") then
		local pilot = mobile("pilot", objectives.ashore[2], objectives.ashore[3], 120)
		if pilot then
			AiAgent(pilot):addObjectFlag(AI_STATIC)
			writeData(pilotKey, objectId(pilot))
		else
			missing = true
		end
	end
	for name, site in pairs(sites) do
		local id = readData(siteKey(name))
		local existing = id ~= 0 and getSceneObject(id)
		if not existing or SceneObject(existing):getZoneName() ~= zone or SceneObject(existing):getParentID() ~= 0 then
			local x, y = objectives[name][2], objectives[name][3]
			local h = getWorldFloor(x, y, zone)
			local item = h and spawnSceneObject(zone, "object/tangible/furniture/" .. site[1] .. ".iff", x, h, y, 0, math.rad(site[3] or 0))
			if item and SceneObject(item):getZoneName() == zone and SceneObject(item):getParentID() == 0 then
				SceneObject(item):setCustomObjectName(site[2])
				SceneObject(item):setObjectMenuComponent("ThirdBellMenu")
				writeData(siteKey(name), objectId(item))
			else
				if item then SceneObject(item):destroyObjectFromWorld() end
				missing = true
			end
		end
	end
	if missing then createEvent(60000, case, "start", nil, "") end
end

-- Distinct IDs even when the same object is used twice. Recheck the supplied
-- item on selection so a cached menu cannot grant a different escape method.
local actions = {
	hem = {{20, "Unpick the yellow hem", "load"}},
	parcel = {{21, "Leave the loaf for the night shift", "roll"}},
	roll = {{22, "Move Siv and Bran to exempt freight M-77", "power"}, {23, "Copy both names for Kavru", "broker"}},
	power = {{24, "Trip the pump breaker"}, {25, "Isolate the watch circuit", "bell"}},
	bell = {{26, "Tap out the third bell"}},
	ford = {{27, "Present the freight passes", "dock", "papers"}, {28, "Blow two short blasts", "dock", "whistle"},
		{29, "Stand and fight the slave catcher and his akk dog"}},
	dock = {{30, "Open the chest and cast off", "ashore"}}
}
local messages = {
	[20] = "Nima's note reads, 'Left at the chute. Follow Dena's red thread under the river.' Seven yellow points mark a sun above a second factory. Ree's freight code M-77 runs along the riverbank.",
	[21] = "Pell mouths, 'Eat half. Save the rest for the night shift.' A note from Ree slips under the lid. 'Siv and Bran. File them under the droid's freight. At third bell the avenue must go dark. Leave the pumps running.'",
	[22] = "RECEIVER M-77. Seven Suns Trading Consortium. Two bunks paid from the hotel's bad debt account. You move both names to the freight crew.",
	[23] = "Kavru's seal is still wet. You take a carbon copy. You can still change your mind.",
	[24] = "The cage shudders. Nub resets the breaker. The lift needs hydraulic pressure. Try the guards' circuit.",
	[25] = "In the watch booth, the lights along the avenue wink out on the guards' monitor. The pump keeps ticking.",
	[27] = "The guard squints at the droid's stamp. 'Third load tonight. How many loaders does a dead refinery need?' He waves you on.",
	[28] = "Two sharp notes. The dog bolts for the kennels, dragging its handler east. Siv gets Bran through the gate.",
	[30] = "Siv pulls the rope free. Bran takes his first bite of bread. 'I've never had the second half before.' Marda waits by the landing."
}

local function available(item, p)
	if not near(p, item) or SceneObject(item):getParentID() ~= 0 then return end
	local state = stage(p)
	local site = state == "parcel" and "hem" or state
	if not actions[state] or readData(siteKey(site)) ~= objectId(item) then return end
	local options = {}
	for _, choice in ipairs(actions[state]) do
		if not choice[4] or readScreenPlayData(p, case, "supply") == choice[4] then table.insert(options, choice) end
	end
	return options
end

ThirdBellMenu = {}

function ThirdBellMenu:fillObjectMenuResponse(item, menu, p)
	for _, choice in ipairs(available(item, p) or {}) do
		LuaObjectMenuResponse(menu):addRadialMenuItem(choice[1], 3, choice[2])
	end
end

local function interact(p, choice)
	local state, id = stage(p), choice[1]
	if state == "bell" then
		if CreatureObject(p):isRidingMount() then tell(p, "Dismount before you signal.") return end
		signal(p)
		return
	end
	if walking[state] then
		local valid, distance = escapeValid(p)
		if not valid then resetEscape(p) return end
		if distance > 14 then tell(p, "Wait for both Siv and Bran to catch up.") return end
		if state == "ford" then
			if not choice[4] then ambush(p) return end
			writeScreenPlayData(p, case, "method", choice[4])
		else
			clearEscape(objectId(p))
		end
	elseif state == "hem" then
		writeScreenPlayData(p, case, "map", pattern)
	elseif state == "roll" then
		tell(p, "Beneath the shift list, a hotel voucher. Seven Suns bought Siv and Bran's mill debts two days before the Tin Finch vanished.")
		if BilbousaTinFinch then
			local _, _, chit = BilbousaTinFinch:getCase(p)
			if chit then tell(p, "The voucher carries the same serial as Taro's advance, " .. chit .. ". Someone paid for the theft and the replacement shift together.") end
		end
	end
	tell(p, messages[id])
	if choice[3] then advance(p, choice[3]) end
end

function ThirdBellMenu:handleObjectMenuSelect(item, p, selection)
	for _, choice in ipairs(available(item, p) or {}) do
		if choice[1] == selection then interact(p, choice) break end
	end
	return 0
end
