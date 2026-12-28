local Journal = require("managers.quest.journal")
local zone, key = "hutta", "quest/bilbousa_matter_of_interest"
local title, case = "A Matter of Interest", "BilbousaMatterOfInterest"
local agreement = "Seven Suns Trading Consortium / Gorru / Joint Call 77"
local ledger = "object/tangible/loot/misc/ledger_s01.iff"

BilbousaMatterOfInterest = ScreenPlay:new {numberOfActs = 1, screenplayName = case}
registerScreenPlay("BilbousaMatterOfInterest", true)

local chapters = {
	"Another Night's Interest", "The Other Book", "A Professional Courtesy",
	"Collateral Damage", "Hostile Acquisition", "Paid in Full"
}
local objectives = {
	receipts = {1, -756, 1594, "Check the receipt spindle north of the bank for payments on Seli's boiler."},
	book = {2, -887, 1673, "Copy the matching account from Gorru's night deposit box outside the hotel."},
	slicer = {3, -758, 1574, "Ask Gorru's Accounts Slicer outside the bank about his private accounts."},
	witness = {4, -992, 1514, "Warn Vela Tor, the former cashier by the dispatch post south of the western stronghold."},
	writ = {4, -995, 1515, "Use the dispatch post beside Vela to divert the collectors or face them on foot."},
	defend = {4, -995, 1515, "Stay near the dispatch post. Defeat both contract collectors before they find Vela."},
	testimony = {4, -992, 1514, "Return to Vela for her statement and the night key."},
	gate = {5, -1115, 1556, "Breach the liability register at the records station west of the stronghold."},
	vault = {5, -1126, 1559, "Open the records vault beside the bookcases. Find the investment agreement covering all seven loans."},
	rider = {5, -1126, 1549, "Inspect the loose assignment at the copy desk. Decide who can use the blank deed."},
	decision = {6, -759, 1570, "Confront Gorru outside the bank. Decide what happens to the debts."},
	rival = {6, -836, 1645, "Hear Ulbenn's bid at the salvage yard. You can still return the portfolio to Gorru."}
}

local outcomes = {
	burn = {credits = 3000, result = "The workers have the deeds. Seli fed the last page to the boiler."},
	transfer = {credits = 4000, result = "Ulbenn bought the debts. His salvage crew has marked the mill for parts."},
	blackmail = {credits = 5000, result = "Gorru paid for silence. Seli's mill is free. The rest of the street still owes."},
	collect = {credits = 6000, result = "Gorru put you on the payroll. Seli's name heads your collection list."}
}

local function stage(p)
	local state = readScreenPlayData(p, case, "stage")
	return state and state ~= "" and state or "offer"
end

-- The Hutt Behind the Curtain can check the signed assignment separately
-- from the evidence. Discarding the physical ledger never destroys the case.
function BilbousaMatterOfInterest:getCase(p)
	local ending = stage(p):match("^done_(%a+)$")
	if outcomes[ending] then
		return ending, readScreenPlayData(p, case, "slicer"), readScreenPlayData(p, case, "protection"),
			readScreenPlayData(p, case, "assignment"), readScreenPlayData(p, case, "agreement")
	end
end

local function tell(p, message) CreatureObject(p):sendSystemMessage(message) end
local function objectId(p) return SceneObject(p):getObjectID() end
local function near(p, target)
	if not p or not target or not SceneObject(p):isPlayerCreature() then return false end
	local player = CreatureObject(p)
	return player:getPlayerObject() and not player:isDead() and not player:isIncapacitated() and not player:isInCombat()
		and SceneObject(p):getZoneName() == zone and SceneObject(target):getZoneName() == zone
		and SceneObject(p):getParentID() == SceneObject(target):getParentID() and SceneObject(p):getDistanceTo3d(target) <= 6
end

-- Native zero-based rows. A diversion skips defend. Only Ulbenn's sale
-- includes rival, even when the player heard his offer before settling.
local journalRows = {
	"receipts", "book", "slicer", "witness", "writ", "defend", "testimony", "gate",
	"vault", "rider", "decision", "rival", "done_burn", "done_transfer", "done_blackmail", "done_collect"
}
local index = {}
for i, name in ipairs(journalRows) do index[name] = i - 1 end
local previous = {
	book = "receipts", slicer = "book", witness = "slicer", writ = "witness", defend = "writ",
	testimony = "defend", gate = "testimony", vault = "gate", rider = "vault", decision = "rider",
	rival = "decision", done_burn = "decision", done_transfer = "rival", done_blackmail = "decision", done_collect = "decision"
}
local function syncJournal(p, state, notify)
	if state == "offer" then Journal.abort(p, key, notify) return end
	if not index[state] or Journal.done(p, key) then return end
	if not Journal.active(p, key) and not Journal.begin(p, key, notify and state == "receipts") then return end
	local complete = {}
	local finished = state:match("^done_")
	local cursor = state
	while cursor do
		if finished or cursor ~= state then complete[cursor] = true end
		if cursor == "testimony" and readScreenPlayData(p, case, "protection") ~= "fight" then
			cursor = "writ"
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
end

local function mark(p, state)
	local goal = objectives[state]
	local label = title .. " " .. goal[1] .. "/6 - " .. chapters[goal[1]]
	Journal.waypoint(p, key, zone, goal[2], 0, goal[3], label, goal[4])
	tell(p, label .. ". " .. goal[4])
end

local function advance(p, state)
	writeScreenPlayData(p, case, "stage", state)
	syncJournal(p, state, true)
	if objectives[state] then mark(p, state) else Journal.clearWaypoint(p, key) end
end

local function mobile(role, x, y, heading)
	local h = getWorldFloor(x, y, zone)
	if h then return spawnMobile(zone, "bilbousa_" .. role, 0, x, h, y, heading, 0) end
end

local function live(id, role)
	local npc = id ~= 0 and getSceneObject(id)
	if npc and SceneObject(npc):isAiAgent() and SceneObject(npc):getZoneName() == zone
		and AiAgent(npc):getCreatureTemplateName() == "bilbousa_" .. role and not CreatureObject(npc):isDead() then
		return npc
	end
end

-- Only these two spawns count. The first ID also invalidates delayed
-- callbacks after withdrawal, disconnection or another attempt.
local function group(owner) return case .. ":order:" .. owner .. ":" end
local function flag(id) return case .. ":collector:" .. id end
local function clearFight(owner)
	local prefix = group(owner)
	deleteData(prefix .. "deadline")
	for i = 1, 2 do
		local id = readData(prefix .. i)
		if id ~= 0 then
			deleteData(prefix .. i)
			deleteData(flag(id))
			local npc = live(id, "collector")
			if npc then SceneObject(npc):destroyObjectFromWorld() end
		end
	end
end

local function resetFight(p)
	clearFight(objectId(p))
	tell(p, "Vela slipped out the back. Try the dispatch post again.")
	advance(p, "writ")
end

function BilbousaMatterOfInterest:collectorDown(victim, attacker)
	if victim and attacker then
		local k = flag(objectId(victim))
		if readData(k) == 1 then writeData(k, 2) end
	end
	return 1
end

local function fight(p)
	if CreatureObject(p):isRidingMount() then tell(p, "Dismount before confronting the collectors.") return end
	local owner = objectId(p)
	clearFight(owner)
	local prefix, pair = group(owner), {}
	for i, at in ipairs({{-1005, 1511}, {-1007, 1517}}) do
		local npc = mobile("collector", at[1], at[2], 90)
		if not npc then resetFight(p) return end
		pair[i] = npc
		writeData(prefix .. i, objectId(npc))
		writeData(flag(objectId(npc)), 1)
		createObserver(OBJECTDESTRUCTION, case, "collectorDown", npc)
	end
	writeData(prefix .. "deadline", getTimestamp() + 600)
	advance(p, "defend")
	createEvent(3000, case, "checkFight", nil, owner .. ":" .. objectId(pair[1]))
	for _, npc in ipairs(pair) do AiAgent(npc):setDefender(p) end
end

local function fightStatus(p)
	local obj = SceneObject(p)
	local prefix = group(objectId(p))
	if obj:getZoneName() ~= zone or obj:getParentID() ~= 0 or CreatureObject(p):isDead() or CreatureObject(p):isRidingMount()
		or getTimestamp() >= readData(prefix .. "deadline") or (obj:getWorldPositionX() + 995)^2 + (obj:getWorldPositionY() - 1515)^2 > 65^2 then return end
	local down = 0
	for i = 1, 2 do
		local id = readData(prefix .. i)
		if readData(flag(id)) == 2 then down = down + 1
		elseif not live(id, "collector") then return end
	end
	return down
end

function BilbousaMatterOfInterest:checkFight(_, args)
	local owner, first = args:match("^(%d+):(%d+)$")
	if not owner or readData(group(owner) .. 1) ~= tonumber(first) then return end
	local p = getSceneObject(tonumber(owner))
	local ghost = p and SceneObject(p):isPlayerCreature() and CreatureObject(p):getPlayerObject()
	if not ghost or not PlayerObject(ghost):isOnline() or stage(p) ~= "defend" then clearFight(owner) return end
	local down = fightStatus(p)
	if not down then resetFight(p) return end
	if down == 2 and not CreatureObject(p):isIncapacitated() then
		clearFight(owner)
		writeScreenPlayData(p, case, "protection", "fight")
		tell(p, "The second collector drops a red slip. Someone has already paid for Vela's funeral.")
		advance(p, "testimony")
		return
	end
	createEvent(3000, case, "checkFight", nil, args)
end

function BilbousaMatterOfInterest:playerLoggedIn(p)
	if not p or not CreatureObject(p):getPlayerObject() then return end
	local state = stage(p)
	if state == "defend" and not fightStatus(p) then resetFight(p) return end
	if state ~= "offer" then syncJournal(p, state, false) end
end

local slots = {debtor = "exchange:2", fixer = "exchange:3", lender = "exchange:1", buyer = "salvage:1"}
local cashierKey = case .. ":cashier"
local steps = {
	offer = {who = "debtor", accept = "receipts"},
	slicer = {who = "fixer", seal = "witness", force = "witness"},
	witness = {who = "cashier", warn = "writ"},
	testimony = {who = "cashier", key = "gate"},
	decision = {who = "lender", carry = "rival", burn = "done_burn", blackmail = "done_blackmail", collect = "done_collect"},
	rival = {who = "buyer", transfer = "done_transfer", ["return"] = "decision"}
}

local function meeting(p, npc)
	if not near(p, npc) or not SceneObject(npc):isAiAgent() or CreatureObject(npc):isDead() or CreatureObject(npc):isInCombat() then return end
	local role = AiAgent(npc):getCreatureTemplateName():match("^bilbousa_(.+)$")
	local slot = role == "cashier" and cashierKey or slots[role] and "BilbousaStreetLife:" .. slots[role]
	if not slot or readData(slot) ~= objectId(npc) then return end
	local state = stage(p)
	if steps[state] and steps[state].who == role then return state, state, role end
	local ending = BilbousaMatterOfInterest:getCase(p)
	if role == "debtor" then return ending and "lead" or "working", state, role end
	if role == "fixer" then return index[state] and index[state] > index.slicer and "quiet" or "desk", state, role end
	if role == "cashier" then
		if state == "writ" or state == "defend" then return "hiding", state, role end
		return index[state] and index[state] >= index.gate and "safe" or "away", state, role
	end
	if role == "lender" and state == "rival" then return "carrying", state, role end
	if role == "buyer" and ending then return "buyer_after", state, role end
	return ending and "after" or role, state, role
end

local function settle(p, ending)
	if readScreenPlayData(p, case, "agreement") ~= agreement then return "away" end
	local bag = SceneObject(p):getSlottedObject("inventory")
	if not bag or SceneObject(bag):isContainerFullRecursive() then return "full" end
	local copy = giveItem(bag, ledger, -1)
	if not copy then return "full" end
	SceneObject(copy):setCustomObjectName("Sealed Investment Agreement - Seven Suns Trading Consortium")
	advance(p, "done_" .. ending)
	CreatureObject(p):addBankCredits(outcomes[ending].credits, true)
	tell(p, title .. " complete. " .. outcomes[ending].credits .. " credits deposited.")
	tell(p, "The Hutt Behind the Curtain - Sealed investment agreement recorded. Ask Seli to compare the seal.")
	if BilbousaCurtain then BilbousaCurtain:invite(p) end
end

local finchLines = {
	workers = "You paid my shift. By breakfast Gorru had added every credit to the loan.",
	pirates = "Taro sold one set of books. I'd like you to find the set he missed.",
	guild = "While the Guild counts our wages, Gorru charges interest on the empty envelopes.",
	hutt = "I know who got the payroll. The same hotel sends flowers every time a mill goes under.",
	self = "You walked off with our wages. You can at least tell me where my father's money went."
}
local bellLines = {
	home = "I heard you got two people across the river without a name on paper. Could you do that for a cashier?",
	testify = "I heard Siv's statement. I can put the droid she named on the hotel's payroll.",
	sold = "Kavru got two names from you. Give me a reason to trust you with mine."
}

local function finch(p)
	if BilbousaTinFinch then return BilbousaTinFinch:getCase(p) end
end
local function bell(p)
	if BilbousaThirdBell then return BilbousaThirdBell:getCase(p) end
end

local function compare(p)
	local _, _, chit = finch(p)
	local _, _, _, map = bell(p)
	local links = {"The agreement names Seven Suns Trading Consortium. One call transfers everything Gorru holds."}
	if chit then table.insert(links, "The seal matches Taro's chit " .. chit .. ".") end
	if map then table.insert(links, "Nima stitched the same seven points over the lower works.") end
	if not chit and not map then table.insert(links, "Look for the seven-pointed sun on freight and payroll records.") end
	return table.concat(links, " ")
end

local function personal(screen, text)
	local copy = LuaConversationScreen(screen):cloneScreen()
	LuaConversationScreen(copy):setCustomDialogText(text)
	return copy
end

local function opening(p, convo, page, state)
	local screen = convo:getScreen("mi_" .. page)
	if page == "working" and objectives[state] then
		return personal(screen, chapters[objectives[state][1]] .. ". " .. objectives[state][4])
	elseif page == "offer" then
		local prior = finch(p)
		if finchLines[prior] then
			return personal(screen, finchLines[prior] .. " Three generations paid six thousand each for one boiler. At dawn Gorru will ask me for another six.")
		end
	elseif page == "witness" then
		local prior = bell(p)
		if bellLines[prior] then return personal(screen, bellLines[prior]) end
	elseif page == "lead" then
		local ending = BilbousaMatterOfInterest:getCase(p)
		local replies = {
			burn = "The boiler finally paid for itself. Kept us warm all night burning the notes.",
			transfer = "Ulbenn's crew chalked a price on the wall. Then they chalked one on the wall behind it.",
			blackmail = "My deed came back. My neighbor's didn't. She still looks up when I open the gate.",
			collect = "If you're here for the payment, my father left it with your employer thirty years ago."
		}
		return personal(screen, replies[ending] .. " The seal left a print. You can still read it.")
	elseif page == "after" or page == "buyer_after" then
		return personal(screen, outcomes[BilbousaMatterOfInterest:getCase(p)].result)
	end
	return screen
end

BilbousaInterestHandler = conv_handler:new {}

function BilbousaInterestHandler:getInitialScreen(p, npc, template)
	local page = meeting(p, npc)
	return LuaConversationTemplate(template):getScreen("mi_" .. (page or "away"))
end

local questions = {
	offer = {dawn=true}, slicer = {courtesy=true}, testimony = {debt=true},
	decision = {call=true, fires=true, offer_sale=true, ransom=true, job=true}
}

-- The Tin Finch handler delegates only mi_ links. Recheck the speaker,
-- roster slot and current objective even for already-open conversations.
function BilbousaInterestHandler:runScreenHandlers(template, p, npc, selected, screen)
	if not screen then return screen end
	if BilbousaStoryHandler and LuaConversationScreen(screen):getScreenID():match("^bs_") then
		return BilbousaStoryHandler:runScreenHandlers(template, p, npc, selected, screen)
	end
	local convo = LuaConversationTemplate(template)
	local page, state, role = meeting(p, npc)
	local action = LuaConversationScreen(screen):getScreenID():match("^mi_(.+)$")
	if not page or not action then return convo:getScreen("mi_away") end
	if action == page or (action == "open" and (role == "debtor" or role == "fixer")) then
		return opening(p, convo, page, state)
	end
	if action == "later" then return screen end
	if page == "working" and objectives[state] then
		if action == "directions" then
			syncJournal(p, state, false)
			mark(p, state)
		elseif action == "withdraw" then
			clearFight(objectId(p))
			for _, field in ipairs({"slicer", "protection", "assignment", "agreement"}) do deleteScreenPlayData(p, case, field) end
			advance(p, "offer")
		elseif action ~= "confirm" then
			return convo:getScreen("mi_away")
		end
		return screen
	end
	if page == "lead" and action == "record" then
		local ending, _, _, assignment = BilbousaMatterOfInterest:getCase(p)
		local rider = assignment == "kept" and "You kept the signed blank." or "The blank transfer was voided."
		return personal(screen, outcomes[ending].result .. " " .. rider .. " " .. compare(p))
	end
	if page == "carrying" and action == "return" then advance(p, "decision") return screen end
	if page ~= state then return convo:getScreen("mi_away") end
	if questions[state] and questions[state][action] then return screen end
	local nextState = steps[state] and steps[state][action]
	if not nextState then return convo:getScreen("mi_away") end
	if outcomes[action] then
		local problem = settle(p, action)
		if problem then return convo:getScreen("mi_" .. problem) end
	else
		if state == "slicer" then writeScreenPlayData(p, case, "slicer", action) end
		advance(p, nextState)
	end
	return screen
end

local terminal = "tangible/furniture/all/frn_all_data_terminal_free_s1"
local sites = {
	receipts = {terminal, "Bank receipt spindle", 0},
	book = {"tangible/furniture/all/frn_all_toolchest_med_s01", "Hotel night deposit box", 135},
	writ = {"tangible/furniture/all/frn_all_data_terminal_free_s2", "Collectors' dispatch post", 120},
	gate = {"tangible/furniture/all/frn_all_technical_console_s02", "West records station - liability register", 90},
	vault = {"tangible/furniture/all/frn_all_toolchest_lg_s01", "West records station - deed vault", 90},
	rider = {"tangible/furniture/all/frn_all_technical_console_s01", "West records station - copy desk", 90}
}

-- The records yard is open on the east. Keep the three interactive
-- objects inside the footprint and clear of the approach from Vela.
local wall = "static/structure/corellia/corl_imprv_wall_4x16_s02"
local crate = "static/structure/military/bunker_crate_style_01"
local shelf = "tangible/furniture/technical/bookcase_s01"
local dressing = {
	back = {wall, -1128, 1554, 90}, north = {wall, -1119.5, 1562, 0}, south = {wall, -1119.5, 1546, 180},
	boxesA = {crate, -1116, 1559.3, 0}, boxesB = {crate, -1116, 1548.7, 180},
	booksA = {shelf, -1127, 1556, 90}, booksB = {shelf, -1127, 1554.4, 90},
	clerk = {"static/structure/general/droid_ra7_powerdown", -1126.6, 1551.6, 100}
}

local function siteKey(name) return case .. ":site:" .. name end

local function place(name, model, x, y, heading, label)
	local id = readData(siteKey(name))
	local existing = id ~= 0 and getSceneObject(id)
	if existing and SceneObject(existing):getZoneName() == zone and SceneObject(existing):getParentID() == 0 then return true end
	local h = getWorldFloor(x, y, zone)
	local item = h and spawnSceneObject(zone, "object/" .. model .. ".iff", x, h, y, 0, math.rad(heading))
	if not item then return false end
	if SceneObject(item):getZoneName() ~= zone or SceneObject(item):getParentID() ~= 0 then
		SceneObject(item):destroyObjectFromWorld()
		return false
	end
	if label then
		SceneObject(item):setCustomObjectName(label)
		SceneObject(item):setObjectMenuComponent("BilbousaInterestMenu")
	end
	writeData(siteKey(name), objectId(item))
	return true
end

function BilbousaMatterOfInterest:start()
	if not isZoneEnabled(zone) then return end
	local missing = false
	if not live(readData(cashierKey), "cashier") then
		local cashier = mobile("cashier", objectives.witness[2], objectives.witness[3], 240)
		if cashier then
			AiAgent(cashier):addObjectFlag(AI_STATIC)
			writeData(cashierKey, objectId(cashier))
		else
			missing = true
		end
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
	receipts = {{20, "Match the three boiler receipts", "book"}},
	book = {{21, "Copy the 6,000 credit principal"}, {22, "Copy the 12,000 credit overpayment", "slicer"}},
	writ = {{23, "Forward Vela's file to the burned mill", "testimony", "seal"},
		{24, "Stamp both orders recalled", "testimony", "force"}, {25, "Intercept the two collectors in person"}},
	gate = {{26, "Search for Seli under debtors"}, {27, "Turn Vela's key on Gorru's account", "vault"},
		{28, "Follow Nima's west intake marks to the service switch", "vault", "map"}},
	vault = {{29, "Read the seven loans separately"}, {30, "Read the joint call and copy the seal", "rider"},
		{31, "Match the seal against Taro's black chit", "rider", "chit"}},
	rider = {{32, "Void the signed blank before anyone can use it", "decision"},
		{33, "Pocket the signed blank assignment", "decision"}}
}
local messages = {
	[20] = "One boiler. Cost 6,000. Three receipts for 6,000 each. A thumbprint with a missing tip marks the first PAID IN FULL. The excess went to a hotel deposit box.",
	[21] = "The principal went to the boiler works. Look for what the family paid above the original six thousand.",
	[22] = "You copy the private book. Two renewals, twelve thousand to the hotel, each posted one minute after payoff. Both entries carry the bank slicer's initials.",
	[23] = "The collectors acknowledge the transfer. By the time they find the ashes, Vela will be gone.",
	[24] = "Two red orders blink out. 'Payment disputed. Return to branch.' Vela steps out from behind the shutter.",
	[26] = "Seli appears in the collateral index. Vela said the borrower was the one person whose name she couldn't enter.",
	[27] = "Gorru's name opens the liability register. Assets pledged include every deed the bank has seized. The vault releases.",
	[28] = "Three gates on the hem, three brass contacts under the intake. The service lock releases. Every deed in the vault is pledged in Gorru's name.",
	[29] = "Seven lenders. Each loan looks harmless on its own. A single cord runs through all seven seals.",
	[30] = "You lift a sealed counterpart. Behind it is a signed assignment with the buyer left blank. Take it to the copy desk.",
	[31] = "The notched seventh point on M-77/6 fits the impression. The buyer who financed the robbery also financed the bank. A blank assignment slips free.",
	[32] = "You perforate the transfer. No one can put a new owner's name above that signature.",
	[33] = "You fold the signed sheet inside your coat. One day, a name in that empty space could buy more than the mill."
}

local function available(item, p)
	if not near(p, item) or SceneObject(item):getParentID() ~= 0 then return end
	local state = stage(p)
	if not actions[state] or readData(siteKey(state)) ~= objectId(item) then return end
	local options = {}
	for _, choice in ipairs(actions[state]) do
		local need = choice[4]
		local allowed = not need
		if need == "map" then
			local _, _, _, map = bell(p)
			allowed = map and map ~= ""
		elseif need == "chit" then
			local _, _, chit = finch(p)
			allowed = chit and chit ~= ""
		elseif need then
			allowed = need == readScreenPlayData(p, case, "slicer")
		end
		if allowed then table.insert(options, choice) end
	end
	return options
end

BilbousaInterestMenu = {}

function BilbousaInterestMenu:fillObjectMenuResponse(item, menu, p)
	for _, choice in ipairs(available(item, p) or {}) do
		LuaObjectMenuResponse(menu):addRadialMenuItem(choice[1], 3, choice[2])
	end
end

function BilbousaInterestMenu:handleObjectMenuSelect(item, p, selection)
	for _, choice in ipairs(available(item, p) or {}) do
		if selection == choice[1] then
			if selection == 25 then fight(p) return 0 end
			if selection == 23 or selection == 24 then
				writeScreenPlayData(p, case, "protection", selection == 23 and "decoy" or "recall")
			elseif selection == 30 or selection == 31 then
				writeScreenPlayData(p, case, "agreement", agreement)
				tell(p, compare(p))
			elseif selection == 32 or selection == 33 then
				writeScreenPlayData(p, case, "assignment", selection == 33 and "kept" or "void")
			end
			tell(p, messages[selection])
			if choice[3] then advance(p, choice[3]) end
			break
		end
	end
	return 0
end
