local Journal = require("managers.quest.journal")
local title, case = "The Black List", "BilbousaBlackList"
local key = "quest/bilbousa_black_list"
local puck = "Varrik Sorn / Seven Suns Trading Consortium / M-77"
local reward = "object/tangible/loot/misc/datadisk_corrupt.iff"

BilbousaBlackList = ScreenPlay:new {numberOfActs = 1, screenplayName = case}
registerScreenPlay("BilbousaBlackList", true)

local chapters = {
	"A Seat at the Table", "The Hunter Who Died Twice", "Loose Ends", "The Guild's Dirty Laundry",
	"An Unlicensed Professional", "The Most Dangerous Game", "No One Collects on Me", "Payment Declined"
}
-- Mark doors for indoor meetings. Verify the actual cell at conversation time.
local objectives = {
	cloner = {1, -678, 1418, "Take Pel's damaged puck to the Cloner Records Slicer by the alley registry. Ask for Venn."},
	registry = {2, -680, 1416, "Compare the alley registry with the warrant. Find proof Pel was alive when he signed."},
	medic = {2, -925, 1571, "Find the Guild Medic in the side room of the Bounty Hunter's Guild. Ask about the scar."},
	probe = {3, -705, 1600, "Send the Guild's Arakyd probe after the three signatures, southeast of the starport."},
	drekk = {3, -1220, 1364, "Use the seeker southwest of Bilbousa. Drekk Voss rigs his traps to the loudest beacon."},
	syla = {3, 108, 4876, "Use the seeker on Lok south of the stronghold. Syla Vennik loops a perfect pulse.", "lok"},
	korr = {3, 3956, -4716, "Use the seeker east of Mos Eisley on Tatooine. Expect Korr Malvek and his guards.", "tatooine"},
	vaak = {4, -695, 1575, "Show Vaak Tor the expired serials at Skye's booth in the Bilbousa cantina on Hutta."},
	skye = {4, -695, 1575, "Ask Skye at Vaak's table about The Black List and the Tin Finch order."},
	jora = {4, -925, 1571, "Find Jora Tann outside the Guild. Ask about The Black List and reach Kessk."},
	warrant = {5, -914, 1568, "Trace the forged warrants through the dispatch relay by the Guild steps."},
	tail = {6, -1253, 1860, "At the listening post northwest of town, reverse your pursuer's signal and recover the authorization."},
	breach = {7, -252, 2056, "Break into Sorn's compound northeast of Bilbousa. Use the outer panel and defeat the patrol."},
	cells = {7, -258, 2069, "At the cell controls, choose between freeing the prisoners now and silencing the sentry."},
	varrik = {7, -252, 2084, "Use the trophy rack against the rear wall to isolate Varrik's live signature. Defeat him and recover the master puck."},
	verdict = {8, -925, 1571, "Return to Zirta Besadii at the rear of the Guild. Decide who gets the file."}
}
local outcomes = {
	guild = {credits = 12000, result = "Zirta has the complete file. The Guild sealed its dispatch office."},
	sealed = {credits = 10000, result = "Zirta has the murder warrants. Only your copy names the financier."},
	blackmail = {credits = 15000, result = "The dispatch clerk paid for your silence out of the Seven Suns account."},
	hunters = {credits = 9000, result = "The surviving hunters have copies. Kessk and Venn tore up their orders."}
}

local function master(p) return CreatureObject(p):hasEffectiveSkill("combat_bountyhunter_master") end
local function tell(p, message) CreatureObject(p):sendSystemMessage(message) end
local function objectId(p) return SceneObject(p):getObjectID() end
local function get(p, field) return readScreenPlayData(p, case, field) end
local function put(p, field, value) writeScreenPlayData(p, case, field, value) end
local function stage(p)
	local state = get(p, "stage")
	return state and state ~= "" and state or "offer"
end

-- The Hutt Behind the Curtain reads this after any respec, even if the
-- player no longer has the physical souvenir. No unfinished case qualifies.
function BilbousaBlackList:getCase(p)
	local ending = stage(p):match("^done_(%a+)$")
	if outcomes[ending] then
		return ending, get(p, "warning"), get(p, "pursuit"), get(p, "prisoners"), get(p, "puck")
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

local journalRows = {
	"cloner", "registry", "medic", "probe", "drekk", "syla", "korr", "vaak",
	"skye", "jora", "warrant", "tail", "breach", "cells", "varrik", "verdict"
}
local index = {}
for i, name in ipairs(journalRows) do index[name] = i - 1 end
local function row(state) return state:match("^fight_(%a+)$") or state end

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
end

local function mark(p, state)
	local goal = objectives[row(state)]
	local label = title .. " " .. goal[1] .. "/8 - " .. chapters[goal[1]]
	local detail = goal[4]
	if state ~= row(state) then detail = "Eliminate the entire detail. Stay on foot within 65 m of the signal." end
	Journal.waypoint(p, key, goal[5] or "hutta", goal[2], 0, goal[3], label, detail)
	tell(p, label .. ". " .. detail)
end

local function advance(p, state)
	put(p, "stage", state)
	syncJournal(p, state, true)
	if objectives[row(state)] then mark(p, state) else Journal.clearWaypoint(p, key) end
end

local function contracts(p)
	return "Seven Suns / M-77. Paid out on Pel Norr, Liss and Jek. Pending on Vek Taro, Rissa, Skye, Seli, Vessa Renn, Kessk, Venn, Jora Tann, Gorru the Hutt and " .. CreatureObject(p):getFirstName() .. "."
end

-- Each suspect leaves a different link in the chain. Extra defenders
-- depend on the player's tracking decisions at the signal.
local encounters = {
	drekk = {next="syla", team={"drekk"}, extra="tracker_droid",
		clue="Drekk's trip circuit has three names scratched into the casing. All three hunters went to the same address. Syla sold him the coordinates."},
	syla = {next="korr", team={"syla"}, extra="echo",
		clue="Syla's recorder can make a dead hunter sign a warrant. Korr Malvek shipped her the voices in a Guild dispatch pouch."},
	korr = {next="vaak", team={"korr", "guard", "guard"},
		clue="Korr's pouch holds expired warrants issued a second time. A receipt in the lining names Vaak Tor as the broker."},
	tail = {next="breach", team={"rival"}, extra="tracker_droid",
		clue="Your own execution order. Authorized by Varrik Sorn, the Undertaker. The former Guild master took his last payment at a compound northeast of town."},
	breach = {next="cells", team={"guard", "tracker_droid"},
		clue="Two live hunters in the cells. The sentry and the locks share one power pack. Over the intercom someone whispers, 'His heart skips every seventh beat.'"},
	-- Sorn and his sentry enter the yard south of the trophy rack on the rear wall.
	varrik = {next="verdict", team={"varrik"}, extra="tracker_droid", spawnOffsetY=-4,
		clue="Sorn's master puck holds a dispatch clerk's seal and a Hutt's private payment instructions. Seven Suns paid for every hunter who followed the missing smugglers."}
}

-- Never touch a terminal mission or another player's squad. The first
-- spawn ID invalidates stale callbacks, even on a retry of the same hunt.
local function group(owner) return case .. ":hunt:" .. owner .. ":" end
local function flag(id) return case .. ":target:" .. id end
local function live(id)
	local npc = id ~= 0 and getSceneObject(id)
	if npc and SceneObject(npc):isAiAgent() and not CreatureObject(npc):isDead()
		and AiAgent(npc):getCreatureTemplateName():match("^bilbousa_list_") then return npc end
end

local function clearFight(owner)
	local prefix = group(owner)
	for i = 1, readData(prefix .. "count") do
		local id = readData(prefix .. i)
		local npc = live(id)
		if npc and readData(flag(id)) == 1 then SceneObject(npc):destroyObjectFromWorld() end
		deleteData(flag(id))
		deleteData(prefix .. i)
	end
	deleteData(prefix .. "count")
	deleteData(prefix .. "deadline")
end

function BilbousaBlackList:targetDown(victim, attacker)
	if victim and attacker then
		local k = flag(objectId(victim))
		if readData(k) == 1 then writeData(k, 2) end
	end
	return 1
end

local function startFight(p, name, extra)
	if CreatureObject(p):isRidingMount() then tell(p, "Dismount first.") return false end
	local owner, goal, wave = objectId(p), objectives[name], encounters[name]
	local prefix, zone, team = group(owner), goal[5] or "hutta", {}
	clearFight(owner)
	for i = 1, #wave.team + (extra and 1 or 0) do
		local role = wave.team[i] or wave.extra
		local x = goal[2] + ({8, -8, 0})[i]
		local y = goal[3] + (wave.spawnOffsetY or (i == 3 and -9 or 4))
		local h = getWorldFloor(x, y, zone)
		local npc = h and spawnMobile(zone, "bilbousa_list_" .. role, 0, x, h, y, 180, 0)
		if not npc then
			clearFight(owner)
			tell(p, "The signal broke up. Try the scan again.")
			return false
		end
		team[i] = npc
		writeData(prefix .. i, objectId(npc))
		writeData(prefix .. "count", i)
		writeData(flag(objectId(npc)), 1)
		createObserver(OBJECTDESTRUCTION, case, "targetDown", npc)
	end
	writeData(prefix .. "deadline", getTimestamp() + 600)
	advance(p, "fight_" .. name)
	createEvent(3000, case, "checkFight", nil, owner .. ":" .. objectId(team[1]))
	for _, npc in ipairs(team) do AiAgent(npc):setDefender(p) end
	return true
end

local function fightStatus(p, name)
	local prefix, obj = group(objectId(p)), SceneObject(p)
	local count, goal = readData(prefix .. "count"), objectives[name]
	if count == 0 or not goal or not master(p) or obj:getZoneName() ~= (goal[5] or "hutta") or obj:getParentID() ~= 0
		or CreatureObject(p):isDead() or CreatureObject(p):isRidingMount() or getTimestamp() >= readData(prefix .. "deadline")
		or (obj:getWorldPositionX() - goal[2])^2 + (obj:getWorldPositionY() - goal[3])^2 > 65^2 then return end
	local down = 0
	for i = 1, count do
		local id = readData(prefix .. i)
		if readData(flag(id)) == 2 then down = down + 1
		elseif not live(id) then return end
	end
	return down == count and not CreatureObject(p):isIncapacitated()
end

local function resetFight(p, name)
	clearFight(objectId(p))
	tell(p, "Contact lost. Return to the last signal to try again.")
	advance(p, name)
end

function BilbousaBlackList:checkFight(_, args)
	local owner, first = args:match("^(%d+):(%d+)$")
	if not owner or readData(group(owner) .. 1) ~= tonumber(first) then return end
	local p = getSceneObject(tonumber(owner))
	local ghost = p and SceneObject(p):isPlayerCreature() and CreatureObject(p):getPlayerObject()
	if not ghost or not PlayerObject(ghost):isOnline() then clearFight(owner) return end
	local name = stage(p):match("^fight_(%a+)$")
	local wave = encounters[name]
	if not wave then clearFight(owner) return end
	local finished = fightStatus(p, name)
	if finished == nil then resetFight(p, name) return end
	if not finished then createEvent(3000, case, "checkFight", nil, args) return end
	clearFight(owner)
	tell(p, wave.clue)
	if name == "varrik" then
		put(p, "puck", puck)
		tell(p, contracts(p))
	end
	advance(p, wave.next)
end

function BilbousaBlackList:playerLoggedIn(p)
	if not p or not CreatureObject(p):getPlayerObject() then return end
	local state = stage(p)
	if state == "offer" then return end
	local name = state:match("^fight_(%a+)$")
	if encounters[name] and fightStatus(p, name) == nil then resetFight(p, name) return end
	syncJournal(p, state, false)
end

local contacts = {
	zirta_the_hutt = {"zirta", 390000049}, hutta_guild_medic = {"medic", 390000057},
	bilbousa_slicer = {"slicer", 0, "alley:2"}, bilbousa_seeker = {"vaak", 390000021, "cantina:2"},
	bilbousa_gunner = {"skye", 390000021, "cantina:1"}, bilbousa_hunter = {"jora", 0, "guild:2"}
}
local steps = {
	offer = {who="zirta", accept="cloner"},
	cloner = {who="slicer", compare="registry"},
	medic = {who="medic", sample="probe"},
	vaak = {who="vaak", receipt="skye"},
	skye = {who="skye", copy="jora"},
	jora = {who="jora", warn="warrant", quiet="warrant"},
	verdict = {who="zirta", guild="done_guild", sealed="done_sealed", blackmail="done_blackmail", hunters="done_hunters"}
}
local questions = {
	offer={bodies=true}, cloner={venn=true}, medic={informant=true}, vaak={buyer=true}, skye={order=true}, jora={kessk=true},
	verdict={decide=true, terms_guild=true, terms_sealed=true, terms_blackmail=true, terms_hunters=true}
}

local function meeting(p, npc)
	if not npc or not SceneObject(npc):isAiAgent() or CreatureObject(npc):isDead() or CreatureObject(npc):isInCombat() then return end
	local contact = contacts[AiAgent(npc):getCreatureTemplateName()]
	if not contact or not near(p, npc, "hutta", contact[2]) then return end
	if contact[3] and readData("BilbousaStreetLife:" .. contact[3]) ~= objectId(npc) then return end
	local role, state = contact[1], stage(p)
	if role == "zirta" and BilbousaBlackList:getCase(p) then return "lead", state end
	if not master(p) then return "locked", state end
	if steps[state] and steps[state].who == role then return state, state end
	if role == "zirta" and objectives[row(state)] then return "working", state end
	return "idle", state
end

local function dossier(p)
	local notes = {}
	if BilbousaTinFinch and BilbousaTinFinch:getCase(p) then table.insert(notes, "Taro's advance paid for the bait.") end
	if BilbousaThirdBell and BilbousaThirdBell:getCase(p) then table.insert(notes, "Nima stitched the delivery route.") end
	if BilbousaMatterOfInterest and BilbousaMatterOfInterest:getCase(p) then table.insert(notes, "Gorru borrowed from his own executioner.") end
	if BilbousaNothingToDeclare and BilbousaNothingToDeclare:getCase(p) then table.insert(notes, "The customs seizures supplied the names.") end
	if #notes == 4 then table.insert(notes, "Five exhibits. One Hutt bought the lot. Who?") end
	if #notes == 0 then return "Look for a seven-point sun on the Tin Finch payroll, a worker's stitching, a lender's agreement and a customs seal." end
	return table.concat(notes, " ")
end

local function settle(p, ending)
	if get(p, "puck") ~= puck then return "away" end
	local bag = SceneObject(p):getSlottedObject("inventory")
	if not bag or SceneObject(bag):isContainerFullRecursive() then return "full" end
	local item = giveItem(bag, reward, -1)
	if not item then return "full" end
	SceneObject(item):setCustomObjectName("Black List Bounty Puck - " .. CreatureObject(p):getFirstName() .. " - Payment Declined")
	advance(p, "done_" .. ending)
	CreatureObject(p):addBankCredits(outcomes[ending].credits, true)
	tell(p, title .. " complete. " .. outcomes[ending].credits .. " credits deposited. " .. outcomes[ending].result)
	tell(p, "The Hutt Behind the Curtain - Sorn's master authorization recorded. Review your copy at the Guild.")
	tell(p, "Elite Guild contracts unlocked. Speak to Sivra Pell in the Guild lobby as a Master Bounty Hunter.")
	if BilbousaCurtain then BilbousaCurtain:invite(p) end
end

local function personal(screen, text)
	local copy = LuaConversationScreen(screen):cloneScreen()
	LuaConversationScreen(copy):setCustomDialogText(text)
	return copy
end

BlackListHandler = conv_handler:new {}

function BlackListHandler:getInitialScreen(p, npc, template)
	local page = meeting(p, npc)
	local topic = page and BilbousaStoryHandler and BilbousaStoryHandler:topic(p, npc)
	if topic then return LuaConversationTemplate(template):getScreen(topic) end
	return LuaConversationTemplate(template):getScreen("bl_" .. (page or "away"))
end

function BlackListHandler:runScreenHandlers(template, p, npc, selected, screen)
	if not screen then return screen end
	if BilbousaStoryHandler and LuaConversationScreen(screen):getScreenID():match("^bs_") then
		return BilbousaStoryHandler:runScreenHandlers(template, p, npc, selected, screen)
	end
	local function show(id) return LuaConversationTemplate(template):getScreen("bl_" .. id) end
	local page, state = meeting(p, npc)
	local action = LuaConversationScreen(screen):getScreenID():match("^bl_(.+)$")
	if not page or not action then return show("away") end
	if page == "locked" then return show("locked") end
	if action == "open" then return show(page) end
	if action == page then
		if page == "working" then return personal(screen, chapters[objectives[row(state)][1]] .. ". " .. objectives[row(state)][4]) end
		if page == "verdict" then
			local cost = get(p, "prisoners") == "free" and "Two of my hunters came home." or "My rescue team found the cells empty."
			return personal(screen, cost .. " Someone in this Guild sold the warrants. A Hutt paid through Seven Suns. Read the names before you decide who gets the file.")
		end
		return screen
	end
	if action == "later" then return screen end
	if page == "lead" then
		local ending, warning, pursuit, prisoners = BilbousaBlackList:getCase(p)
		if action == "record" then return personal(screen, contracts(p)) end
		if action == "links" then return personal(screen, dossier(p)) end
		if action == "result" then
			return personal(screen, outcomes[ending].result
				.. (warning == "warn" and " You warned the pair." or " You kept them in the dark.")
				.. (pursuit == "reverse" and " You turned the tracker." or " You drew the hunter out.")
				.. (prisoners == "free" and " Both prisoners escaped." or " The prisoners are missing."))
		end
		return show("away")
	end
	if page == "working" then
		if action == "mark" then
			syncJournal(p, state, false)
			mark(p, state)
		elseif action == "withdraw" then
			clearFight(objectId(p))
			for _, field in ipairs({"warning", "pursuit", "prisoners", "puck"}) do deleteScreenPlayData(p, case, field) end
			advance(p, "offer")
		elseif action ~= "confirm" then return show("away") end
		return screen
	end
	if page ~= state then return show("away") end
	if state == "skye" and action == "order" and BilbousaTinFinch then
		local _, witness = BilbousaTinFinch:getCase(p)
		if witness == "named" then
			return personal(screen, "Last time I trusted you, my name went on a Guild petition. Take the recording. The clerk sends Kessk and Venn out after us and tells a second crew to wait for them.")
		elseif witness == "sealed" then
			return personal(screen, "You kept me off Jora's petition. I'll give you the original. Hear the clerk? Kessk and Venn are hunting us. The second crew's hunting them.")
		end
	end
	if state == "verdict" and action == "read_puck" then return personal(screen, contracts(p)) end
	if state == "verdict" and action == "compare_files" then return personal(screen, dossier(p)) end
	if state == "verdict" and action == "terms_blackmail" and BilbousaMatterOfInterest then
		local _, _, _, assignment = BilbousaMatterOfInterest:getCase(p)
		if assignment == "kept" then
			return personal(screen, "Gorru's signed blank and my clerk's confession? They'll pay fifteen thousand to keep those apart. They will also know precisely who to send the next puck to.")
		end
	end
	if questions[state] and questions[state][action] then return screen end
	local nextState = steps[state] and steps[state][action]
	if not nextState then return show("away") end
	if state == "verdict" then
		local problem = settle(p, action)
		return problem and show(problem) or screen
	end
	if state == "offer" and (not isZoneEnabled("lok") or not isZoneEnabled("tatooine")) then return show("closed") end
	if state == "jora" then put(p, "warning", action) end
	advance(p, nextState)
	return screen
end

-- Guild tracking equipment is part of this case. Native bounty droids
-- require a MissionObject and stay bound to the player's terminal bounty.
local terminal = "tangible/furniture/all/frn_all_data_terminal_free_s1"
local console = "tangible/furniture/all/frn_all_technical_console_s01"
local relay = "tangible/furniture/all/frn_all_technical_console_s02"
local sites = {
	registry = {terminal, "Cloning registry - disputed deaths", 0},
	probe = {console, "Guild Arakyd probe uplink", 180},
	drekk = {terminal, "Seeker droid - swamp repeater", 45},
	syla = {relay, "Seeker droid - scrubland repeater"},
	korr = {relay, "Seeker droid - desert repeater"},
	warrant = {terminal, "Guild dispatch - unlicensed warrants", 300},
	tail = {terminal, "Listening post - incoming trace", 110},
	breach = {console, "The Undertaker - perimeter security"},
	cells = {terminal, "Holding cells - emergency power"},
	varrik = {"tangible/furniture/all/frn_all_toolchest_med_s01", "Sorn's trophy rack - stolen bounty pucks", 180}
}
local wall = "static/structure/corellia/corl_imprv_wall_4x16_s02"
local crate = "static/structure/military/bunker_crate_style_01"
local drone = "static/structure/general/droid_probedroid_powerdown"
local scenery = {
	probe = {drone, -708, 1599, 180}, tracker = {drone, -1255, 1860, 90},
	west = {wall, -265, 2075, 90}, east = {wall, -239, 2075, -90},
	back = {wall, -252, 2086, 180}, cells = {crate, -261, 2071, 90},
	stack = {crate, -261, 2075, 90}, ship = {crate, -243, 2071, -90}
}
local function siteKey(name) return case .. ":site:" .. name end

local function place(name, model, zone, x, y, heading, label)
	if not isZoneEnabled(zone) then return true end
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
		SceneObject(item):setObjectMenuComponent("BlackListMenu")
	end
	writeData(siteKey(name), objectId(item))
	return true
end

function BilbousaBlackList:start()
	if not isZoneEnabled("hutta") then return end
	local missing = false
	for name, site in pairs(sites) do
		local goal = objectives[name]
		if not place(name, site[1], goal[5] or "hutta", goal[2], goal[3], site[3] or 0, site[2]) then missing = true end
	end
	for name, prop in pairs(scenery) do
		if not place("prop_" .. name, prop[1], "hutta", prop[2], prop[3], prop[4]) then missing = true end
	end
	if missing then createEvent(60000, case, "start", nil, "") end
end

-- Menu and selection use the same eligibility checks. Choices on a
-- shared prop only affect this hunter's investigation and encounter.
local actions = {
	registry = {
		{20, "Compare the warrant to the burial date", nil, "They buried Pel three days before he signed. A clerk can falsify either date. Look for a living witness in the scan."},
		{21, "Compare the scan to the puck's grip sensor", "medic", "Fresh scar tissue on the print, absent at the last cloning. Three people handled the puck after Pel. Get the Guild medic to separate the signatures."}
	},
	probe = {
		{22, "Launch an Arakyd probe with the medic's samples", "drekk", "Three matches. Drekk Voss on Hutta, Syla Vennik on Lok, Korr Malvek on Tatooine. Your Guild seeker network has their last positions."}
	},
	drekk = {
		{23, "Seeker lock on the strongest beacon", "extra", "A trip line snaps. Drekk's tracker powers up behind you."},
		{24, "Mute the beacon and follow the footprints", "solo", "Drekk reaches for a silent detonator."}
	},
	syla = {
		{25, "Follow the pulse that never varies", "extra", "Two identical signatures. Syla's double steps out of cover."},
		{26, "Filter out the repeating pulse", "solo", "One breath catches halfway through. Syla breaks cover."}
	},
	korr = {
		{27, "Flush Korr and his bodyguards out of hiding", "solo", "Korr burns the address book. Take the dispatch pouch before he gets to it."}
	},
	warrant = {
		{28, "Read the dispatch clerk's private queue", "tail", "The Black List sells revenge to old targets. Fake warrants lure hunters into the open. A Hutt at the hotel just paid for one more."},
		{29, "Match the red orders to Vessa's customs cylinder", "tail", "Every blue customs mark has a red death order beside it. The Black List invoices Seven Suns for the pilots and then for the hunters.", "customs"}
	},
	tail = {
		{30, "Broadcast your position and draw out the hunter", "extra", "The tracker answers first. Its handler follows."},
		{31, "Reverse the trace using Kessk's warning code", "solo", "The droid follows your ghost. Its handler walks into your sights.", "warn"},
		{32, "Reverse the trace using the crew's freight signal", "solo", "Two short pulses. The night shift sends the droid after a loader. The hunter is alone.", "workers"}
	},
	breach = {
		{33, "Open the perimeter with your execution order", "solo", "The gate accepts you as a delivery. The patrol expected a body."}
	},
	cells = {
		{34, "Free both hunters and leave the sentry online", "varrik", "Two hunters limp away. One taps out six beats on your arm and leaves a gap at the seventh. The sentry wakes up."},
		{35, "Burn the lock circuit to disable the sentry", "varrik", "The sentry goes dark. The locks fuse. You hear a transport start up behind the cells."}
	},
	varrik = {
		{36, "Select the strongest, steadiest signal", nil, "Pel Norr. His stolen pulse repeats without a pause. The prisoner said Sorn's heart skips a beat."},
		{37, "Select six beats and a pause", "boss", "Varrik Sorn opens a channel. 'Pel got this far too. Did they send you his hands or just his puck?'"}
	}
}

local function available(item, p)
	if not p or not item or not SceneObject(p):isPlayerCreature() then return end
	local state = stage(p)
	if not sites[state] or readData(siteKey(state)) ~= objectId(item)
		or not near(p, item, objectives[state][5] or "hutta", 0) or not master(p) then return end
	local options = {}
	for _, action in ipairs(actions[state]) do
		local need = action[5]
		local allowed = not need
		if need == "warn" then allowed = get(p, "warning") == "warn"
		elseif need == "customs" and BilbousaNothingToDeclare then allowed = BilbousaNothingToDeclare:getCase(p)
		elseif need == "workers" and BilbousaThirdBell then
			local ending = BilbousaThirdBell:getCase(p)
			allowed = ending == "home" or ending == "testify"
		end
		if allowed then table.insert(options, action) end
	end
	return options, state
end

BlackListMenu = {}

function BlackListMenu:fillObjectMenuResponse(item, menu, p)
	for _, action in ipairs(available(item, p) or {}) do
		LuaObjectMenuResponse(menu):addRadialMenuItem(action[1], 3, action[2])
	end
end

function BlackListMenu:handleObjectMenuSelect(item, p, selection)
	local options, state = available(item, p)
	for _, action in ipairs(options or {}) do
		if selection == action[1] then
			local result = action[3]
			if result and encounters[state] then
				local extra = result == "extra" or (result == "boss" and get(p, "prisoners") == "free")
				if not startFight(p, state, extra) then return 0 end
				if state == "tail" then put(p, "pursuit", extra and "bait" or "reverse") end
			elseif result then
				if state == "cells" then put(p, "prisoners", selection == 34 and "free" or "cut") end
				advance(p, result)
			end
			tell(p, action[4])
			if state == "warrant" then
				tell(p, "LIVE WARRANT / " .. CreatureObject(p):getFirstName() .. " / Bring the puck back with the body. A tracker is following you. Lead it away from town.")
			end
			break
		end
	end
	return 0
end
