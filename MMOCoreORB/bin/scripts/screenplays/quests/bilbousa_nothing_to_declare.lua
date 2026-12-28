local Journal = require("managers.quest.journal")
local title, case = "Nothing to Declare", "BilbousaNothingToDeclare"
local key = "quest/bilbousa_nothing_to_declare"
local cylinder = "Seven Suns Industrial Facility / Restricted / Exempt / M-77"
local reward = "object/tangible/holiday/empire_day/component/rank_code_cylinder.iff"

BilbousaNothingToDeclare = ScreenPlay:new {numberOfActs = 1, screenplayName = case}
registerScreenPlay("BilbousaNothingToDeclare", true)

local chapters = {
	"A Professional Courtesy", "The Finest Tea on Nal Hutta", "The Customs Man", "Nothing to Declare",
	"The King's Share", "Honor Among Scoundrels", "The Kessel Connection", "The Art of the Deal"
}
-- Interior waypoints mark doors. Conversation checks use the actual room.
local objectives = {
	inspect = {1, -716, 1604, "Pass Pesk's customs inspection on the way to the Backstreet Fence."},
	fence = {1, -724, 1623, "Deliver the test tin to the Backstreet Fence near the starport."},
	blend = {2, -718, 1628, "Use the tea press near the fence. Pack three portions of Sweetblossom under cold wax."},
	sola = {2, -888, 1705, "Take the white tin to Sola Dree inside the hotel, on the raised floor near the bookmaker."},
	daro = {2, -753, 1647, "Offer Daro Ven the blue tin beside the Berth Four meter, south of the fee desk."},
	kett = {2, -834, 1648, "Ask Kett about tea in the salvage yard. Deliver the red tin."},
	manifest = {3, -756, 1677, "Slice the port manifest. Identify the buyer who asked for a thumbprint and follow the return wire."},
	plant = {4, -718, 1628, "Use the tea press to plant a tracker under the marked case's false bottom."},
	seize = {4, -716, 1604, "Get Pesk to seize the marked case for private impound under M-77."},
	breach = {5, -1056, 1810, "Follow the tracker northwest to Shed Seven. Disable the sentries at the gate console."},
	archive = {5, -1068, 1809, "Open the marked crate against the back wall and copy the customs archive before the patrol returns."},
	escape = {5, -1002, 1750, "Get southeast to the drainage relay. Transmit the archive before the patrol returns."},
	partner = {6, -724, 1623, "Confront the Backstreet Fence about the signatures on the flight lists."},
	reckoning = {6, -695, 1575, "Ask Vessa about the crossed-out crews at the back table in the cantina."},
	lok = {7, 402, 4812, "Find Doss Karden south of Nym's stronghold on Lok. Deal with the runners and take the original ledger.", "lok"},
	deal = {8, -695, 1575, "Return to Vessa's table in the Bilbousa cantina on Hutta. Settle the deal."}
}
local outcomes = {
	network = {credits = 7500, result = "Vessa kept the network. Every captain has a vote."},
	independent = {credits = 9000, result = "You hold the distribution codes. The routes are yours."},
	cartel = {credits = 12000, result = "The Hutts bought the captains' names and berths."}
}

local function master(p) return CreatureObject(p):hasEffectiveSkill("combat_smuggler_master") end
local function tell(p, message) CreatureObject(p):sendSystemMessage(message) end
local function objectId(p) return SceneObject(p):getObjectID() end
local function get(p, field) return readScreenPlayData(p, case, field) end
local function put(p, field, value) writeScreenPlayData(p, case, field, value) end
local function stage(p)
	local state = get(p, "stage")
	return state and state ~= "" and state or "offer"
end

-- Later profession changes never erase the evidence or the route owner.
function BilbousaNothingToDeclare:getCase(p)
	local ending = stage(p):match("^done_(%a+)$")
	if outcomes[ending] then
		return ending, get(p, "inspection"), get(p, "rell"), get(p, "runners"), get(p, "cylinder")
	end
end

local function near(p, target, zone, cell)
	if not p or not target or not SceneObject(p):isPlayerCreature() then return false end
	local player = CreatureObject(p)
	return player:getPlayerObject() and not player:isDead() and not player:isIncapacitated() and not player:isInCombat()
		and SceneObject(p):getZoneName() == zone and SceneObject(target):getZoneName() == zone
		and SceneObject(p):getParentID() == cell and SceneObject(target):getParentID() == cell
		and SceneObject(p):getDistanceTo3d(target) <= 6
end

-- The ambush and handoff on Lok share one objective. All three deals
-- finish the same final task, keeping the two 16-bit journal masks in range.
local journalRows = {
	"inspect", "fence", "blend", "sola", "daro", "kett", "manifest", "plant",
	"seize", "breach", "archive", "escape", "partner", "reckoning", "lok", "deal"
}
local index = {}
for i, name in ipairs(journalRows) do index[name] = i - 1 end
local function row(state)
	if state == "ambush" or state == "recover" then return "lok" end
	return state
end
local timed = {archive = true, escape = true}
local function deadlineKey(owner) return case .. ":alarm:" .. owner end
local function remaining(p) return readData(deadlineKey(objectId(p))) - getTimestamp() end

local function syncJournal(p, state, notify)
	if state == "offer" then Journal.abort(p, key, notify) return end
	local finished = outcomes[state:match("^done_(%a+)$")]
	local current = finished and #journalRows or index[row(state)]
	if not current or Journal.done(p, key) then return end
	if not Journal.active(p, key) and not Journal.begin(p, key, notify and current == 0) then return end
	for n = 0, #journalRows - 1 do
		if n < current then
			if not Journal.taskDone(p, key, n) then Journal.task(p, key, n, "complete", false) end
		elseif n > current and (Journal.taskActive(p, key, n) or Journal.taskDone(p, key, n)) then
			Journal.task(p, key, n, "clear", false)
		end
	end
	if finished then
		Journal.complete(p, key, notify)
	elseif not Journal.taskActive(p, key, current) then
		Journal.task(p, key, current, "active", notify)
	end
	if timed[state] then Journal.timer(p, key, current, math.max(0, remaining(p))) end
end

local function mark(p, state)
	local goal = objectives[row(state)]
	local label = title .. " " .. goal[1] .. "/8 - " .. chapters[goal[1]]
	local detail = goal[4]
	if state == "ambush" then detail = "Stay near Doss on Lok and defeat both rival Kessel runners."
	elseif state == "recover" then detail = "Take the original ledger from Doss on Lok." end
	Journal.waypoint(p, key, goal[5] or "hutta", goal[2], 0, goal[3], label, detail)
	tell(p, label .. ". " .. detail)
end

local function advance(p, state)
	local prior = stage(p)
	if timed[prior] then
		Journal.timer(p, key, index[prior], 0)
		if not timed[state] then deleteData(deadlineKey(objectId(p))) end
	end
	put(p, "stage", state)
	syncJournal(p, state, true)
	if objectives[row(state)] then mark(p, state) else Journal.clearWaypoint(p, key) end
end

-- The alarm belongs to one character. A restart with no live clock
-- restores the gate rather than granting a free copy of the archive.
local function checkClock(p)
	if timed[stage(p)] and remaining(p) <= 0 then
		tell(p, "The patrol resealed Shed Seven. Your tracker is still live. Reset the sentries at the gate.")
		advance(p, "breach")
		return false
	end
	return true
end

function BilbousaNothingToDeclare:alarm(_, args)
	local owner, deadline = args:match("^(%d+):(%d+)$")
	if not owner or readData(deadlineKey(owner)) ~= tonumber(deadline) then return end
	local p = getSceneObject(tonumber(owner))
	local ghost = p and SceneObject(p):isPlayerCreature() and CreatureObject(p):getPlayerObject()
	if not ghost or not PlayerObject(ghost):isOnline() then deleteData(deadlineKey(owner)) return end
	if timed[stage(p)] and checkClock(p) then createEvent(1000, case, "alarm", nil, args) end
end

local function mobile(zone, role, x, y, heading, cell, height)
	local h = height or getWorldFloor(x, y, zone)
	if h then return spawnMobile(zone, "bilbousa_" .. role, 0, x, h, y, heading, cell or 0) end
end

local function live(id, role, zone)
	local npc = id ~= 0 and getSceneObject(id)
	if npc and SceneObject(npc):isAiAgent() and SceneObject(npc):getZoneName() == zone
		and AiAgent(npc):getCreatureTemplateName() == "bilbousa_" .. role and not CreatureObject(npc):isDead() then return npc end
end

-- Only these two spawns count. The first ID also invalidates delayed
-- callbacks after withdrawal, disconnection or another attempt.
local function group(owner) return case .. ":order:" .. owner .. ":" end
local function flag(id) return case .. ":kessel_runner:" .. id end
local function clearFight(owner)
	local prefix = group(owner)
	deleteData(prefix .. "deadline")
	for i = 1, 2 do
		local id = readData(prefix .. i)
		if id ~= 0 then
			deleteData(prefix .. i)
			deleteData(flag(id))
			local npc = live(id, "kessel_runner", "lok")
			if npc then SceneObject(npc):destroyObjectFromWorld() end
		end
	end
end

local function resetFight(p)
	clearFight(objectId(p))
	tell(p, "The runners slipped away. Return to Doss on Lok for another chance.")
	advance(p, "lok")
end

function BilbousaNothingToDeclare:runnerDown(victim, attacker)
	if victim and attacker then
		local k = flag(objectId(victim))
		if readData(k) == 1 then writeData(k, 2) end
	end
	return 1
end

local function fight(p)
	if CreatureObject(p):isRidingMount() then return "foot" end
	local owner = objectId(p)
	clearFight(owner)
	local prefix, pair = group(owner), {}
	for i, at in ipairs({{393, 4814}, {410, 4816}}) do
		local npc = mobile("lok", "kessel_runner", at[1], at[2], 90)
		if not npc then clearFight(owner) return "busy" end
		pair[i] = npc
		writeData(prefix .. i, objectId(npc))
		writeData(flag(objectId(npc)), 1)
		createObserver(OBJECTDESTRUCTION, case, "runnerDown", npc)
	end
	writeData(prefix .. "deadline", getTimestamp() + 600)
	advance(p, "ambush")
	createEvent(3000, case, "checkFight", nil, owner .. ":" .. objectId(pair[1]))
	for _, npc in ipairs(pair) do AiAgent(npc):setDefender(p) end
end

local function fightStatus(p)
	local obj = SceneObject(p)
	local prefix = group(objectId(p))
	if not master(p) or obj:getZoneName() ~= "lok" or obj:getParentID() ~= 0 or CreatureObject(p):isDead() or CreatureObject(p):isRidingMount()
		or getTimestamp() >= readData(prefix .. "deadline") or (obj:getWorldPositionX() - 402)^2 + (obj:getWorldPositionY() - 4812)^2 > 65^2 then return end
	local down = 0
	for i = 1, 2 do
		local id = readData(prefix .. i)
		if readData(flag(id)) == 2 then down = down + 1
		elseif not live(id, "kessel_runner", "lok") then return end
	end
	return down
end

function BilbousaNothingToDeclare:checkFight(_, args)
	local owner, first = args:match("^(%d+):(%d+)$")
	if not owner or readData(group(owner) .. 1) ~= tonumber(first) then return end
	local p = getSceneObject(tonumber(owner))
	local ghost = p and SceneObject(p):isPlayerCreature() and CreatureObject(p):getPlayerObject()
	if not ghost or not PlayerObject(ghost):isOnline() or stage(p) ~= "ambush" then clearFight(owner) return end
	local down = fightStatus(p)
	if not down then resetFight(p) return end
	if down == 2 and not CreatureObject(p):isIncapacitated() then
		clearFight(owner)
		writeScreenPlayData(p, case, "runners", "fight")
		tell(p, "The runners are down. Doss has the original ledger.")
		advance(p, "recover")
		return
	end
	createEvent(3000, case, "checkFight", nil, args)
end

function BilbousaNothingToDeclare:playerLoggedIn(p)
	if not p or not CreatureObject(p):getPlayerObject() then return end
	local state = stage(p)
	if state == "offer" or not checkClock(p) then return end
	if state == "ambush" and not fightStatus(p) then resetFight(p) return end
	syncJournal(p, state, false)
end

local actors = {
	vessa = {"hutta", 8, 12, -150, 390000021, -0.895, 390000018},
	gambler = {"hutta", -18, 7.3, -127, 390000080, 1.6, 390000074},
	pesk = {"hutta", -716, 1604, -120},
	assessor = {"hutta", -753, 1647, 210},
	doss = {"lok", 402, 4812, -20}
}
local slots = {fence = "spice:2", purser = "salvage:2"}
local function actorKey(role) return case .. ":actor:" .. role end
local steps = {
	offer = {who="vessa", accept="inspect"},
	inspect = {who="pesk", bluff="fence", favor="fence", bribe="fence"},
	fence = {who="fence", recipe="blend"},
	sola = {who="gambler", white="daro"},
	daro = {who="assessor", blue="kett"},
	kett = {who="purser", red="manifest"},
	seize = {who="pesk", bond="breach"},
	partner = {who="fence", cover="reckoning", expose="reckoning"},
	reckoning = {who="vessa", travel="lok"},
	lok = {who="doss", divert="deal"},
	ambush = {who="doss"},
	recover = {who="doss", take="deal"},
	deal = {who="vessa", network="done_network", independent="done_independent", cartel="done_cartel"}
}

local function meeting(p, npc)
	if not npc or not SceneObject(npc):isAiAgent() or CreatureObject(npc):isDead() or CreatureObject(npc):isInCombat() then return end
	local role = AiAgent(npc):getCreatureTemplateName():match("^bilbousa_(.+)$")
	local actor = actors[role]
	if not actor and not slots[role] then return end
	local slot = actor and actorKey(role) or "BilbousaStreetLife:" .. slots[role]
	if readData(slot) ~= objectId(npc) or not near(p, npc, actor and actor[1] or "hutta", actor and actor[5] or 0) then return end
	local state = stage(p)
	if role == "vessa" and BilbousaNothingToDeclare:getCase(p) then return "lead", state, role end
	if not master(p) then return "locked", state, role end
	if steps[state] and steps[state].who == role then
		if state == "lok" and get(p, "rell") == "cover" then return "signal", state, role end
		return state, state, role
	end
	if role == "vessa" and objectives[row(state)] then return "working", state, role end
	return "idle_" .. role, state, role
end

local function clues(p)
	local notes = {"Customs cylinder. " .. cylinder .. "."}
	if BilbousaTinFinch and BilbousaTinFinch:getCase(p) then table.insert(notes, "The seal matches Taro's advance.") end
	if BilbousaThirdBell and BilbousaThirdBell:getCase(p) then table.insert(notes, "The destination is on Nima's map.") end
	if BilbousaMatterOfInterest and BilbousaMatterOfInterest:getCase(p) then table.insert(notes, "Gorru's lenders own the freight line.") end
	return table.concat(notes, " ")
end

local function settle(p, ending)
	if get(p, "cylinder") ~= cylinder or get(p, "ledger") ~= "original" then return "away" end
	local bag = SceneObject(p):getSlottedObject("inventory")
	if not bag or SceneObject(bag):isContainerFullRecursive() then return "full" end
	local item = giveItem(bag, reward, -1)
	if not item then return "full" end
	SceneObject(item):setCustomObjectName("Encrypted Customs Authorization Cylinder - M-77")
	advance(p, "done_" .. ending)
	CreatureObject(p):addBankCredits(outcomes[ending].credits, true)
	tell(p, title .. " complete. " .. outcomes[ending].credits .. " credits deposited.")
	tell(p, "The Hutt Behind the Curtain - Customs authorization recorded. Vessa can retrieve your copy.")
	tell(p, "The Smuggler's Network - Ask Tessik Ro by the seal press south of Bilbousa starport (-754, 1623) about work for Master Smugglers.")
	if BilbousaCurtain then BilbousaCurtain:invite(p) end
end

local function personal(screen, text)
	local copy = LuaConversationScreen(screen):cloneScreen()
	LuaConversationScreen(copy):setCustomDialogText(text)
	return copy
end

NothingToDeclareHandler = conv_handler:new {}

function NothingToDeclareHandler:getInitialScreen(p, npc, template)
	local page = meeting(p, npc)
	return LuaConversationTemplate(template):getScreen("nd_" .. (page or "away"))
end

local questions = {
	offer = {missing=true}, fence = {test=true}, seize = {wave=true, public=true}, partner = {confess=true},
	reckoning = {names=true}, deal = {terms_network=true, terms_independent=true, terms_cartel=true}
}

function NothingToDeclareHandler:runScreenHandlers(template, p, npc, selected, screen)
	if not screen then return screen end
	local convo = LuaConversationTemplate(template)
	local function show(id) return convo:getScreen("nd_" .. id) end
	local page, state, role = meeting(p, npc)
	local action = LuaConversationScreen(screen):getScreenID():match("^nd_(.+)$")
	if not page or not action then return show("away") end
	if page == "locked" then return show("locked") end
	if action == "open" and role == "purser" then return show(page) end
	if action == page then
		if page == "working" then return personal(screen, chapters[objectives[row(state)][1]] .. ". " .. objectives[row(state)][4]) end
		if page == "fence" then
			local reacts = {
				bribe = "Pesk came by to settle his bet. Exactly two hundred and fifty. You were being followed.",
				favor = "Pesk called to say we're even. That's my favorite sort of lie. You were being followed.",
				bluff = "Pesk wants to know when the funeral is. Told him that depends on how you do tonight. You were being followed."
			}
			return personal(screen, reacts[get(p, "inspection")] or "You were being followed.")
		end
		return screen
	end
	if action == "later" then return screen end
	if page == "lead" and action == "record" then
		local ending, _, rell = BilbousaNothingToDeclare:getCase(p)
		local note = rell == "cover" and "Rell's name is sealed." or "Rell is on record."
		return personal(screen, outcomes[ending].result .. " " .. note .. " " .. clues(p))
	end
	if page == "working" then
		if action == "mark" then
			if checkClock(p) then syncJournal(p, state, false) mark(p, state) end
		elseif action == "withdraw" then
			clearFight(objectId(p))
			for _, field in ipairs({"inspection","tap","cylinder","rell","runners","ledger"}) do deleteScreenPlayData(p, case, field) end
			advance(p, "offer")
		elseif action ~= "confirm" then return show("away") end
		return screen
	end
	if page ~= state and page ~= "signal" then return show("away") end
	if state == "deal" and action == "terms_independent" and BilbousaMatterOfInterest then
		local _, _, _, assignment = BilbousaMatterOfInterest:getCase(p)
		if assignment == "kept" then
			return personal(screen, "You've got Gorru's signed blank. Add my distribution codes and you might just own the place one day. Nine thousand credits from the reserve. I walk away.")
		end
	end
	if questions[state] and questions[state][action] then return screen end
	if state == "lok" and action == "engage" then
		local problem = fight(p)
		return problem and show(problem) or screen
	end
	local nextState = steps[state] and steps[state][action]
	if not nextState then return show("away") end
	if state == "deal" then
		local problem = settle(p, action)
		return problem and show(problem) or screen
	elseif state == "inspect" then
		if action == "bribe" then
			if CreatureObject(p):getCashCredits() < 250 then return show("poor") end
			CreatureObject(p):subtractCashCredits(250)
		end
		put(p, "inspection", action)
	elseif state == "partner" then
		put(p, "rell", action)
	elseif state == "lok" then
		if page ~= "signal" then return show("away") end
		put(p, "runners", "divert")
	elseif state == "reckoning" and not isZoneEnabled("lok") then
		return show("closed")
	end
	if nextState == "deal" then
		put(p, "ledger", "original")
		tell(p, "Doss's ledger pairs blue crew marks with red kill orders. Seven Suns paid a hunter for each name. The next entry reads Vessa Renn.")
		tell(p, clues(p))
	end
	advance(p, nextState)
	return screen
end

-- Interactive props are shared. The marked cargo, droid bypass and
-- confiscation order are personal and never mutate the port's patrols.
local terminal = "tangible/furniture/all/frn_all_data_terminal_free_s2"
local sites = {
	blend = {"tangible/furniture/all/frn_all_technical_console_s01", "Rell's tea press", 270},
	manifest = {terminal, "Zelbo's customs manifest", 180},
	breach = {"tangible/furniture/all/frn_all_data_terminal_free_s1", "Shed Seven - sentry circuit", 90},
	archive = {"tangible/furniture/all/frn_all_toolchest_med_s01", "Impounded tea - seven-point seal", 90},
	escape = {"tangible/furniture/all/frn_all_data_terminal_free_s1", "Drainage relay - outbound freight", 270}
}
local wall = "static/structure/corellia/corl_imprv_wall_4x16_s02"
local cargo = "static/structure/military/bunker_crate_style_01"
local droid = "static/structure/general/droid_droideka_powerdown"
local dressing = {
	back = {wall, -1070, 1808, 90}, north = {wall, -1061.5, 1816, 0}, south = {wall, -1061.5, 1800, 180},
	stackA = {cargo, -1066, 1813, 0}, stackB = {cargo, -1066, 1803, 0}, stackC = {cargo, -1061, 1813, 0},
	guardA = {droid, -1056, 1804, 90}, guardB = {droid, -1056, 1813, 90}
}
local function siteKey(name) return case .. ":site:" .. name end

local function place(name, model, x, y, heading, label)
	local id = readData(siteKey(name))
	local existing = id ~= 0 and getSceneObject(id)
	if existing and SceneObject(existing):getZoneName() == "hutta" and SceneObject(existing):getParentID() == 0 then return true end
	local h = getWorldFloor(x, y, "hutta")
	local item = h and spawnSceneObject("hutta", "object/" .. model .. ".iff", x, h, y, 0, math.rad(heading))
	if not item then return false end
	if SceneObject(item):getZoneName() ~= "hutta" or SceneObject(item):getParentID() ~= 0 then
		SceneObject(item):destroyObjectFromWorld()
		return false
	end
	if label then
		SceneObject(item):setCustomObjectName(label)
		SceneObject(item):setObjectMenuComponent("NothingToDeclareMenu")
	end
	writeData(siteKey(name), objectId(item))
	return true
end

local function spawnContact(role, at)
	local cell = at[5] or 0
	if cell ~= 0 then
		local room = getSceneObject(cell)
		if not room or not SceneObject(room):isCellObject() or SceneObject(room):getParentID() ~= at[7] then return false end
	end
	local npc = live(readData(actorKey(role)), role, at[1])
	if npc and SceneObject(npc):getParentID() == cell then return true end
	npc = mobile(at[1], role, at[2], at[3], at[4], cell, at[6])
	if not npc then return false end
	if SceneObject(npc):getParentID() ~= cell or SceneObject(npc):getZoneName() ~= at[1] then
		SceneObject(npc):destroyObjectFromWorld()
		return false
	end
	AiAgent(npc):addObjectFlag(AI_STATIC)
	writeData(actorKey(role), objectId(npc))
	return true
end

function BilbousaNothingToDeclare:start()
	if not isZoneEnabled("hutta") then return end
	local missing = false
	for role, at in pairs(actors) do
		if isZoneEnabled(at[1]) and not spawnContact(role, at) then missing = true end
	end
	for name, site in pairs(sites) do
		if not place(name, site[1], objectives[name][2], objectives[name][3], site[3] or 0, site[2]) then missing = true end
	end
	for name, prop in pairs(dressing) do
		if not place(name, prop[1], prop[2], prop[3], prop[4]) then missing = true end
	end
	if missing then createEvent(60000, case, "start", nil, "") end
end

local actions = {
	blend = {
		{20, "Heat and seal all three tins", nil, "The wax runs. Rell replaces the seals. Use the cold press to preserve the marks."},
		{21, "Cold-press three Sweetblossom tins", "sola", "You pack three portions of Rell's spice. White wax for the gambler, blue for the assessor, red for Kett."}
	},
	manifest = {
		{22, "Trace the white mark to Sola", nil, "Weight only. Which buyer asked for the pilot's thumbprint?"},
		{23, "Trace the red mark to Kett", nil, "No buyer record. Which tin went to the man taking prints?"},
		{24, "Tap Daro's blue seal", nil, "Daro's requests go out on the black wire. The return wire is amber. Tap the reply to see who bought the cargo."},
		{32, "Trace the Tin Finch advance through berth six", nil, "The M-77/6 account paid Daro for the blue tin's thumbprint. The reply comes back on the amber wire.", "chit"}
	},
	tap = {
		{25, "Slice the black wire", nil, "The outgoing signal loops back to the public auction. Daro's tap reset. Find his seal again."},
		{26, "Slice the amber return", "plant", "Three independent ships seized. All three loads sold back to Seven Suns as exempt freight. You lift the M-77 cylinder. Shed Seven runs on the same amber circuit."}
	},
	plant = {
		{27, "Hide the pickup under a false bottom", "seize", "You fit the pickup from Vessa's lid beneath the tea and stamp the case M-77. Now you need someone to confiscate it."}
	},
	breach = {
		{28, "Trip the black alarm wire", nil, "A warning flashes on the public feed. The private return is still live. Remember the manifest."},
		{29, "Loop the amber sentry circuit", "archive", "Both sentry droids enter standby. Two minutes until the next sweep. Get the marked crate and transmit at the drainage relay."},
		{33, "Use the escape network's loader signal", "archive", "Two short pulses from the night shift. Both droids stand down for a freight pickup. You have two minutes to get the archive to the relay.", "network"}
	},
	archive = {
		{30, "Find the pickup and copy the intelligence archive", "escape", "The tea is gone. The false bottom holds outbound copies of every pilot's file. Rell Vos signed the orders. Vessa's mark is beside half the names."}
	},
	escape = {
		{31, "Transmit a copy and burn the tracking signal", "partner", "Transmission complete. Rell Vos trades as the Backstreet Fence. The port lists Vessa as his former partner."}
	}
}

local function available(item, p)
	if not near(p, item, "hutta", 0) or not master(p) then return end
	local state = stage(p)
	local site = state == "plant" and "blend" or state
	if not sites[site] or readData(siteKey(site)) ~= objectId(item) then return end
	if state == "manifest" and get(p, "tap") == "blue" then return actions.tap end
	local options = {}
	for _, action in ipairs(actions[state]) do
		local need = action[5]
		local allowed = not need
		if need == "chit" and BilbousaTinFinch then
			local _, _, chit = BilbousaTinFinch:getCase(p)
			allowed = chit == "M-77/6"
		elseif need == "network" and BilbousaThirdBell then
			local ending = BilbousaThirdBell:getCase(p)
			allowed = ending == "home" or ending == "testify"
		end
		if allowed then table.insert(options, action) end
	end
	return options
end

NothingToDeclareMenu = {}

function NothingToDeclareMenu:fillObjectMenuResponse(item, menu, p)
	for _, action in ipairs(available(item, p) or {}) do
		LuaObjectMenuResponse(menu):addRadialMenuItem(action[1], 3, action[2])
	end
end

function NothingToDeclareMenu:handleObjectMenuSelect(item, p, selection)
	for _, action in ipairs(available(item, p) or {}) do
		if selection == action[1] then
			if not checkClock(p) then return 0 end
			if selection == 24 or selection == 32 then
				put(p, "tap", "blue")
			elseif selection == 25 or selection == 26 then
				deleteScreenPlayData(p, case, "tap")
				if selection == 26 then put(p, "cylinder", cylinder) end
			elseif selection == 29 or selection == 33 then
				local owner = objectId(p)
				local deadline = getTimestamp() + 120
				writeData(deadlineKey(owner), deadline)
				createEvent(120000, case, "alarm", nil, owner .. ":" .. deadline)
			end
			tell(p, action[4])
			if action[3] then advance(p, action[3]) end
			break
		end
	end
	return 0
end
