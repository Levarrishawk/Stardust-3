local Journal = require("managers.quest.journal")
local zone, key = "hutta", "quest/bilbousa_tin_finch"
local title = "The Ballad of the Tin Finch"
local case = "BilbousaTinFinch"
local serial = "M-77/6"
local souvenir = "object/tangible/loot/misc/datadisk_corrupt.iff"

BilbousaTinFinch = ScreenPlay:new {numberOfActs = 1, screenplayName = case}
registerScreenPlay("BilbousaTinFinch", true)

-- Static members of the existing cast. Resolve replacements by live roster slot.
local slots = {
	clerk = "tolls:3", rigger = "cargo:3", scrapper = "garage:1", gunner = "cantina:1",
	hunter = "guild:2", spotter = "guild:3", debtor = "exchange:2", oddsman = "hotel:1", fixer = "exchange:3"
}

local chapters = {
	"A Missing Tug", "A Fresh Coat of Paint", "One Drink Too Many", "Two Warrants, One Tug",
	"Safe and Sound", "The Other Payroll", "Dead Men Collect No Bounties"
}

local outcomes = {
	pirates = {title = "The Pirate's Share", who = "rigger", after = "gone", credits = 3000, result = "Taro sold the ledger and got his crew away."},
	guild = {title = "The Guild's Due", who = "hunter", after = "puck", credits = 3000, result = "Jora took Taro and Rissa alive. The Guild holds the pay."},
	workers = {title = "An Honest Day's Pay", who = "debtor", credits = 3000, result = "Seli paid the shifts before Gorru could seize the mill."},
	hutt = {title = "A Hutt's Best Friend", who = "oddsman", after = "flowers", credits = 4000, result = "The hotel's silent partner bought both books and the wages."},
	self = {title = "Finders Keepers", who = "fixer", after = "charged", credits = 5000, result = "You cashed the payroll. Seli's workers went unpaid."}
}

-- Waypoints are exterior landmarks. Interior dialogue still requires the actual room.
local objectives = {
	teb = {1, -746, 1708, "Ask Teb at the starport cargo stacks about the tow cable."},
	paint = {2, -876, 1434, "Question the Bay Six Scrapper at the garage about the repaint."},
	booth = {3, -695, 1575, "Enter the cantina. Find Skye at the south booth in the main room."},
	warrant = {4, -925, 1571, "Compare warrants with Jora Tann outside the Bounty Hunter's Guild."},
	forger = {4, -926, 1574, "Take both orders to the Warrant Forger beside Jora."},
	hull = {5, -1140, 1445, "Use the radial menu on the beached Tin Finch west of Bilbousa. Check the keel."},
	log = {5, -1137, 1447, "Use the tow console beside the tug. Match the beacon to the mark under the paint."},
	safe = {5, -1137, 1443, "Open the payroll safe beside the tug. Use the departure berth from the tow log."},
	compare = {6, -761, 1572, "Compare both payrolls with Seli, the forewoman at the bank."},
	decision = {7, -758, 1674, "Ask the Landing Fee Clerk at the starport manifest stand to issue a release."},
	pirates = {7, -746, 1708, "Deliver Taro's release to Teb at the cargo stacks."},
	guild = {7, -925, 1571, "Turn the crew in to Jora Tann at the Guild steps."},
	workers = {7, -761, 1572, "Return the wages to Seli at the bank."},
	hutt = {7, -888, 1705, "Take the hotel's bid from the House Bookmaker inside, seated by Morru."},
	self = {7, -758, 1574, "Cash the payroll with Gorru's Accounts Slicer outside the bank."}
}

-- A screen with a consequence is only valid for its current speaker and stage.
local steps = {
	offer = {who = "clerk", sign = "teb"},
	teb = {who = "rigger", bill = "paint"},
	paint = {who = "scrapper", primer = "booth"},
	booth = {who = "gunner", keys = "warrant"},
	warrant = {who = "hunter", seal = "forger", name = "forger"},
	forger = {who = "spotter", match = "hull"},
	compare = {who = "debtor", file = "decision"},
	decision = {who = "clerk"}
}
for id, ending in pairs(outcomes) do
	steps.decision["route_" .. id] = id
	steps[id] = {who = ending.who, ["finish_" .. id] = "done_" .. id}
end

local function stage(p)
	local value = readScreenPlayData(p, case, "stage")
	return value and value ~= "" and value or "offer"
end

-- The later conspiracy can read these three character fields without looking
-- for an inventory item or depending on an NPC or an active profession.
function BilbousaTinFinch:getCase(p)
	local ending = stage(p):match("^done_(%a+)$")
	if not outcomes[ending] then return end
	return ending, readScreenPlayData(p, case, "witness"), readScreenPlayData(p, case, "black_chit")
end

local function tell(p, message)
	CreatureObject(p):sendSystemMessage(message)
end

-- Stable, zero-based rows in datatables/questtask/quest/bilbousa_tin_finch.iff.
-- One witness account and one handoff are possible in a given character's file.
local journalRows = {
	"teb", "paint", "booth", "warrant", "sealed", "named", "hull", "log",
	"safe", "compare", "decision", "pirates", "guild", "workers", "hutt", "self"
}
local journalIndex = {}
for i, name in ipairs(journalRows) do journalIndex[name] = i - 1 end

local function syncJournal(p, state, notify)
	if state == "offer" then
		Journal.abort(p, key, notify)
		return
	end
	local finished = state:match("^done_(%a+)$")
	local witness = readScreenPlayData(p, case, "witness") == "named" and "named" or "sealed"
	local current = journalIndex[finished or (state == "forger" and witness or state)]
	if not current or Journal.done(p, key) then return end
	if not Journal.active(p, key) and not Journal.begin(p, key, notify and current == 0) then return end

	-- Rebuild the actual path, including older saves and voided releases.
	-- Clear discarded branches before exposing the new active objective.
	for i, name in ipairs(journalRows) do
		local n = i - 1
		local prior = n < current and n <= journalIndex.decision
		if name == "sealed" or name == "named" then prior = prior and name == witness end
		if prior or (finished and n == current) then
			if not Journal.taskDone(p, key, n) then Journal.task(p, key, n, "complete", false) end
		elseif n ~= current and (Journal.taskActive(p, key, n) or Journal.taskDone(p, key, n)) then
			Journal.task(p, key, n, "clear", false)
		end
	end
	if finished then
		Journal.complete(p, key, notify)
	elseif not Journal.taskActive(p, key, current) then
		Journal.task(p, key, current, "active", notify)
	end
end

function BilbousaTinFinch:playerLoggedIn(p)
	if not p or not CreatureObject(p):getPlayerObject() then return end
	local saved = stage(p)
	if saved ~= "offer" then syncJournal(p, saved, false) end
end

local function mark(p, state)
	local goal = objectives[state]
	local label = "Tin Finch " .. goal[1] .. "/7 - " .. chapters[goal[1]]
	Journal.waypoint(p, key, zone, goal[2], 0, goal[3], label, goal[4])
	tell(p, label .. ". " .. goal[4])
	if outcomes[state] then tell(p, "You can change recipients at the Landing Fee Clerk before handoff.") end
end

local function advance(p, state)
	writeScreenPlayData(p, case, "stage", state)
	syncJournal(p, state, true)
	if objectives[state] then mark(p, state) else Journal.clearWaypoint(p, key) end
end

local function settle(p, state, nextState)
	local ending = outcomes[state]
	if not ending or nextState ~= "done_" .. state or readScreenPlayData(p, case, "black_chit") ~= serial then return "away" end
	local bag = SceneObject(p):getSlottedObject("inventory")
	if not bag or SceneObject(bag):isContainerFullRecursive() then return "full" end
	local chip = giveItem(bag, souvenir, -1)
	if not chip then return "full" end
	SceneObject(chip):setCustomObjectName("Tin Finch - Black credit chit (" .. serial .. ")")
	advance(p, nextState)
	CreatureObject(p):addBankCredits(ending.credits, true)
	tell(p, title .. " complete. " .. ending.title .. ". " .. ending.credits .. " credits deposited.")
	tell(p, "The Hutt Behind the Curtain - Black chit recorded. The Landing Fee Clerk can retrieve your case notes.")
	if BilbousaCurtain then BilbousaCurtain:invite(p) end
end

local function near(p, target)
	if not p or not target or not SceneObject(p):isPlayerCreature() then return false end
	local player = CreatureObject(p)
	return player:getPlayerObject() and not player:isDead() and not player:isIncapacitated() and not player:isInCombat()
		and SceneObject(p):getZoneName() == zone and SceneObject(target):getZoneName() == zone
		and SceneObject(p):getParentID() == SceneObject(target):getParentID() and SceneObject(p):getDistanceTo3d(target) <= 6
end

local function meeting(p, npc)
	if not near(p, npc) or not SceneObject(npc):isAiAgent() or CreatureObject(npc):isDead() or CreatureObject(npc):isInCombat() then return end
	local role = AiAgent(npc):getCreatureTemplateName():match("^bilbousa_(.+)$")
	if not slots[role] or readData("BilbousaStreetLife:" .. slots[role]) ~= SceneObject(npc):getObjectID() then return end
	local state = stage(p)
	if steps[state] and steps[state].who == role then
		if state == "forger" then return readScreenPlayData(p, case, "witness") == "named" and "named" or "sealed", state end
		return state, state
	end
	local ending = state:match("^done_(%a+)$")
	if outcomes[ending] then
		if role == "clerk" then return "lead", state end
		if role == "debtor" then
			if ending == "workers" then return "paid", state end
			return ending == "guild" and "held" or "unpaid", state
		end
		if role == outcomes[ending].who then return outcomes[ending].after, state end
	elseif role == "clerk" and objectives[state] then
		return outcomes[state] and "issued" or "working", state
	end
	if role == "gunner" then
		local witness = readScreenPlayData(p, case, "witness")
		if witness == "named" then return "exposed", state end
		if witness == "sealed" then return "trust", state end
	end
	return "idle_" .. role, state
end

TinFinchHandler = conv_handler:new {}

function TinFinchHandler:getInitialScreen(p, npc, template)
	local page = meeting(p, npc)
	local topic = page and BilbousaSpiceHandler and BilbousaSpiceHandler:topic(p, npc)
	if not topic and page and BilbousaStoryHandler then topic = BilbousaStoryHandler:topic(p, npc) end
	if topic then return LuaConversationTemplate(template):getScreen(topic) end
	return LuaConversationTemplate(template):getScreen(page or "away")
end

local function personal(screen, text)
	local copy = LuaConversationScreen(screen):cloneScreen()
	LuaConversationScreen(copy):setCustomDialogText(text)
	return copy
end

function TinFinchHandler:runScreenHandlers(template, p, npc, selected, screen)
	if not screen then return screen end
	local page, state = meeting(p, npc)
	local convo = LuaConversationTemplate(template)
	if not page then return convo:getScreen("away") end
	local action = LuaConversationScreen(screen):getScreenID()
	if action == "sp_other" and BilbousaSpiceHandler and BilbousaSpiceHandler:topic(p, npc) then
		action = BilbousaStoryHandler and BilbousaStoryHandler:topic(p, npc) or page
		screen = convo:getScreen(action)
	elseif BilbousaSpiceHandler and action:match("^sp_") then
		return BilbousaSpiceHandler:runScreenHandlers(template, p, npc, selected, screen)
	end
	if action == "bs_resume" then
		action, screen = page, convo:getScreen(page)
	elseif BilbousaStoryHandler and action:match("^bs_") then
		return BilbousaStoryHandler:runScreenHandlers(template, p, npc, selected, screen)
	end
	if HouseWinsHandler and action:match("^hw_") then
		return HouseWinsHandler:runScreenHandlers(template, p, npc, selected, screen)
	end
	if CurtainHandler and action:match("^hc_") then
		return CurtainHandler:runScreenHandlers(template, p, npc, selected, screen)
	end
	if BlackListHandler and action:match("^bl_") then
		return BlackListHandler:runScreenHandlers(template, p, npc, selected, screen)
	end
	if BilbousaInterestHandler and action:match("^mi_") then
		return BilbousaInterestHandler:runScreenHandlers(template, p, npc, selected, screen)
	end
	if page == action then
		if page == "working" then return personal(screen, chapters[objectives[state][1]] .. ". " .. objectives[state][4]) end
		return screen
	end
	if action == "later" then return screen end
	if page == "working" or page == "issued" then
		if action == "directions" then
			syncJournal(p, state, false)
			mark(p, state)
		elseif page == "issued" and action == "reconsider" then
			advance(p, "decision")
		elseif page == "working" and action == "withdraw" then
			deleteScreenPlayData(p, case, "black_chit")
			deleteScreenPlayData(p, case, "witness")
			advance(p, "offer")
		elseif page ~= "working" or action ~= "confirm" then
			return convo:getScreen("away")
		end
		return screen
	end
	if page == "lead" and action == "record" then
		local ending, witness, chit = BilbousaTinFinch:getCase(p)
		local source = witness == "named" and "Skye named in the Guild register." or "Skye's name sealed."
		return personal(screen, outcomes[ending].result .. " " .. source .. " Black chit " .. chit ..
			". Seven-pointed sun. Taro's advance came from the same account that posted both warrants. Match this mark to the buyer's books.")
	end
	local step = steps[state]
	if not step or action == "who" or (page ~= state and page ~= "sealed" and page ~= "named") then return convo:getScreen("away") end
	local nextState = step[action]
	if nextState then
		if outcomes[state] then
			local problem = settle(p, state, nextState)
			if problem then return convo:getScreen(problem) end
		else
			if state == "warrant" then writeScreenPlayData(p, case, "witness", action == "name" and "named" or "sealed") end
			advance(p, nextState)
		end
	elseif action:match("^finish_") or action:match("^route_") then
		return convo:getScreen("away")
	end
	return screen
end

-- Three server props share the terrain at the west edge of the city foundation.
-- No shared container contents, locks, or despawns. Each radial checks the case afresh.
local sites = {
	hull = {
		model = "tcg/series7/garage_display_vehicles/landspeeder_desert_skiff", label = "Tin Finch - beached harbor tug",
		actions = {{20, "Scrape the new paint off the keel", "log",
			"Under two coats of blue, a yellow sun. Six points on the keel. The seventh folds under the tow plate."}}
	},
	log = {
		model = "furniture/all/frn_all_data_terminal_free_s2", label = "Tin Finch - tow console", facing = 90,
		actions = {
			{21, "Read the six-point beacon", nil, "The decoy repeats yesterday's trip. Check the underside of the tow plate. Count the folded point."},
			{22, "Read the seven-point beacon", "safe",
				"BERTH SIX. Exempt freight. Receiver M-77. A blacklist of hidden depots scrolls past. You copy the route and pocket Taro's black advance chit."}
		}
	},
	safe = {
		model = "furniture/all/frn_all_toolchest_lg_s01", label = "Tin Finch - payroll safe on a cut deck plate", facing = 90,
		actions = {
			{23, "Enter berth seven", nil, "The safe wants a berth, not a count of the sun's points. The log says six."},
			{24, "Enter berth six", "compare",
				"Inside are the refinery wages and two paysheets for the same shift. You take both rolls and the bearer order. The advance chit matches the warrants, down to the folded point."}
		}
	}
}

local function siteKey(name) return case .. ":site:" .. name end

function BilbousaTinFinch:start()
	if not isZoneEnabled(zone) then return end
	local missing = false
	for name, site in pairs(sites) do
		local id = readData(siteKey(name))
		local existing = id ~= 0 and getSceneObject(id)
		if not existing or SceneObject(existing):getZoneName() ~= zone or SceneObject(existing):getParentID() ~= 0 then
			local x, y = objectives[name][2], objectives[name][3]
			local h = getWorldFloor(x, y, zone)
			local prop = h and spawnSceneObject(zone, "object/tangible/" .. site.model .. ".iff", x, h, y, 0, math.rad(site.facing or 0))
			if prop and SceneObject(prop):getZoneName() == zone and SceneObject(prop):getParentID() == 0 then
				SceneObject(prop):setCustomObjectName(site.label)
				SceneObject(prop):setObjectMenuComponent("TinFinchMenu")
				writeData(siteKey(name), SceneObject(prop):getObjectID())
			else
				if prop then SceneObject(prop):destroyObjectFromWorld() end
				missing = true
			end
		end
	end
	if missing then createEvent(60000, self.screenplayName, "start", nil, "") end
end

local function siteAt(item, p)
	if not near(p, item) or SceneObject(item):getParentID() ~= 0 then return end
	local state = stage(p)
	if sites[state] and readData(siteKey(state)) == SceneObject(item):getObjectID() then return sites[state] end
end

TinFinchMenu = {}

function TinFinchMenu:fillObjectMenuResponse(item, menu, p)
	local site = siteAt(item, p)
	if not site then return end
	for _, option in ipairs(site.actions) do
		LuaObjectMenuResponse(menu):addRadialMenuItem(option[1], 3, option[2])
	end
end

function TinFinchMenu:handleObjectMenuSelect(item, p, selection)
	local site = siteAt(item, p)
	if site then
		for _, option in ipairs(site.actions) do
			if option[1] == selection then
				tell(p, option[4])
				if option[3] == "safe" then writeScreenPlayData(p, case, "black_chit", serial) end
				if option[3] then advance(p, option[3]) end
				break
			end
		end
	end
	return 0
end
