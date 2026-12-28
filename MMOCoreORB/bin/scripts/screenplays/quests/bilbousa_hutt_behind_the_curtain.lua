local Journal = require("managers.quest.journal")
local title, case = "The Hutt Behind the Curtain", "BilbousaCurtain"
local key = "quest/bilbousa_hutt_behind_the_curtain"
local mine = 390000449

BilbousaCurtain = ScreenPlay:new {numberOfActs = 1, screenplayName = case}
registerScreenPlay("BilbousaCurtain", true)

local chapters = {
	"An Old Friend", "Five Pieces", "A Gathering of Thieves", "The Last Shipment",
	"The Dead Refinery", "The Man Who Wasn't There", "The Silent Partner", "Dinner with Morru",
	"A City Under Siege", "An Unlikely Alliance", "The Fall of Seven Suns", title
}
-- World waypoints for interior steps mark entrances. Mine directions
-- follow the connected portals, not a straight line to a buried cell.
local objectives = {
	pieces = {2, -695, 1575, "Open all five case files with Skye at the south booth in the Bilbousa cantina."},
	council = {3, -695, 1575, "Ask Skye to bring the others onto the booth's secure channel."},
	tag = {4, -776, 1683, "Tag the last shipment on the starport cargo scales."},
	convoy = {4, 1364, 4356, "Go to the freight lay-by northeast of Bilbousa. Start the tail on foot and stay 8 to 60 m behind the loader."},
	intake = {5, 1548, 4316, "Read the receiving roster at the mine's outer freight yard. Look for the one employee who never sleeps."},
	scrapper = {6, -876, 1434, "Ask the Bay Six Scrapper about the receiving officer's service record."},
	delivery = {6, -887, 1677, "Trace the droid's delivery to the hotel and check the finishing order on the race slips."},
	book = {7, -888, 1705, "Question the House Bookmaker inside Bilbousa Hotel. Who paid out on the losing skiff?"},
	dinner = {8, -888, 1705, "Sit down with Morru beside the bookmaker. Hear his offer for the witnesses."},
	siege = {9, -695, 1575, "Ask Skye to mark two emergencies, one at a time. Respond at different district relays. Allies cover the rest."},
	alliance = {10, -695, 1575, "Return to Skye. Review the survivors and decide whether to dismantle Seven Suns or take it intact."},
	docks = {11, 1519, 4285, "Bring a group to the abandoned mine. Through the airlock, follow the tunnel north, then west down to Drazk's receiving dock."},
	works = {11, 1519, 4285, "From receiving take the southwest door south, then turn west. Activate the panel in the recessed processing floor."},
	filter = {11, 1519, 4285, "Leave processing by the southeast exit. Follow the east hall past observation to the filtration tanks. Spring the Black List ambush."},
	tram = {11, 1519, 4285, "Take the southeast filtration exit and descend the ramp to the tram. Confront Kharvek for the vault codes."},
	vault = {12, 1519, 4285, "Leave the tram east. Use the vault on the upper storage deck, then speak to M-77 for a private line to Morru."}
}
local journalRows = {
	"pieces", "council", "tag", "convoy", "intake", "scrapper", "delivery", "book",
	"dinner", "siege", "alliance", "docks", "works", "filter", "tram", "vault"
}
local index = {}
for i, name in ipairs(journalRows) do index[name] = i - 1 end
local outcomes = {
	free = {20000, "A Free City", "Seli made payroll on the first bell. The workers own the mill and the old intake shelters runaways."},
	thieves = {24000, "Honor Among Thieves", "The captains broke up the monopoly. Rissa filed the first honest freight bill in berth six."},
	guild = {35000, "The Guild Always Collects", "Zirta took Morru and the books. Every paid signature now has a warrant beside it."},
	cartel = {30000, "Long Live the Cartel", "Morru kept his empire. His clerk has instructions to put your calls through first."},
	eighth = {28000, "The Eighth Sun", "The amended assignment held. You own Seven Suns. Morru has applied for a job."}
}

local function tell(p, message) CreatureObject(p):sendSystemMessage(message) end
local function objectId(p) return SceneObject(p):getObjectID() end
local function get(p, field) return readScreenPlayData(p, case, field) or "" end
local function put(p, field, value) writeScreenPlayData(p, case, field, value) end
local function stage(p)
	local state = get(p, "stage")
	return state and state ~= "" and state or "offer"
end

-- Completed cases are the authority, including after a profession change.
-- Never infer completion from a journal bit, inventory item or invitation.
local function history(p)
	if not (BilbousaTinFinch and BilbousaThirdBell and BilbousaMatterOfInterest
		and BilbousaNothingToDeclare and BilbousaBlackList) then return end
	local h = {}
	h.tug, h.witness = BilbousaTinFinch:getCase(p)
	h.bell, h.supply, h.escape = BilbousaThirdBell:getCase(p)
	h.debt, h.slicer, h.protection, h.blank = BilbousaMatterOfInterest:getCase(p)
	h.trade, h.inspection, h.rell, h.runners = BilbousaNothingToDeclare:getCase(p)
	h.list, h.warning, h.pursuit, h.captives = BilbousaBlackList:getCase(p)
	if h.tug and h.bell and h.debt and h.trade and h.list then return h end
end

function BilbousaCurtain:invite(p)
	if not p or not isZoneEnabled("hutta") or stage(p) ~= "offer" or get(p, "invited") == "yes" or not history(p) then return end
	local name = CreatureObject(p):getFirstName()
	if not name or name == "" then return end
	sendMail("Unknown", "We need to talk.", "Five jobs. Five employers. One account. Somebody is keeping a count of the people who tried to kill you. Come to the south booth in the Bilbousa cantina. Ask Skye about the fifth job. Come alone.", name)
	put(p, "invited", "yes")
	tell(p, title .. " - An Old Friend. Meet Skye at the south booth in the Bilbousa cantina (-695, 1575).")
end

local districts = {
	port = {-776, 1683, "Starport", "Rissa's berth", "Cut power to the mooring clamps", "The ship is clear. Rissa can ground Drazk's transport.", 0},
	booth = {-687, 1584, "Cantina", "Skye's booth", "Warn Skye through the bar comlink", "Skye slips out the kitchen door with the turret frequencies.", 0},
	guild = {-936, 1579, "Guild", "the hunters", "Expose the false Guild recall", "Venn identifies the sniper team and Kessk marks their tracker.", 90},
	bank = {-785, 1594, "Bank", "Gorru's last account", "Freeze the portfolio before the joint call", "Gorru has one account left. He stops payment on Kharvek's reinforcements.", 0},
	pen = {-775, 1500, "Bazaar", "the night shift", "Open Kavru's pen on the third bell", "Nub gets the shift away with the Overseer's repair schedule.", 270},
	hotel = {-887, 1677, "Hotel", "M-77's original memory", "Divert the bookmaker's courier to the mine", "The courier returns M-77 to the vault with its original signatory register.", 135}
}
local order = {"port","booth","guild","bank","pen","hotel"}
local function safe(p, name)
	local value = get(p, name)
	return value == "saved" or value == "allies"
end
local function support(h)
	return {
		port = h.tug == "pirates" or h.trade == "network",
		booth = h.witness == "sealed" or h.tug == "workers",
		guild = h.list == "hunters" or h.list == "guild" or h.warning == "warn",
		bank = h.debt == "collect" or h.debt == "blackmail" or h.protection == "recall",
		pen = h.bell ~= "sold" or h.debt == "burn",
		hotel = h.trade == "independent" and h.rell == "cover" or h.slicer == "seal" and h.list == "sealed"
	}
end
local function districtReport(p, h)
	local helped, lost, sold, allies = {}, {}, {}, support(h)
	for _, name in ipairs(order) do
		local covered = safe(p, name) or (stage(p) == "siege" and get(p, name) == "" and allies[name])
		table.insert(get(p, name) == "sold" and sold or covered and helped or lost, districts[name][3])
	end
	local function list(t) return #t == 0 and "none" or table.concat(t, ", ") end
	local word = stage(p) == "siege" and "At risk" or "Lost"
	return "Covered - " .. list(helped) .. ". " .. word .. " - " .. list(lost) .. "."
		.. (#sold > 0 and " Handed to Morru - " .. list(sold) .. "." or "")
end

function BilbousaCurtain:getCase(p)
	local ending = stage(p):match("^done_(%a+)$")
	if outcomes[ending] then
		local city = {}
		for _, name in ipairs(order) do city[name] = get(p, name) end
		return ending, get(p, "dinner"), get(p, "plan"), get(p, "archive"), city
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

local function syncJournal(p, state, notify)
	if state == "offer" then Journal.abort(p, key, notify) return end
	local finished = outcomes[state:match("^done_(%a+)$")]
	local current = finished and #journalRows or index[state]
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
	local goal = objectives[state]
	local x, y, detail = goal[2], goal[3], goal[4]
	local focus = state == "siege" and districts[get(p, "focus")]
	if focus then x, y, detail = focus[1], focus[2], focus[3] .. " - " .. focus[4] .. ". Use the emergency relay." end
	local label = title .. " " .. goal[1] .. "/12 - " .. chapters[goal[1]]
	Journal.waypoint(p, key, "hutta", x, 0, y, label, detail)
	tell(p, label .. ". " .. detail)
end

local function advance(p, state)
	put(p, "stage", state)
	syncJournal(p, state, true)
	if objectives[state] then mark(p, state) else Journal.clearWaypoint(p, key) end
end

function BilbousaCurtain:playerLoggedIn(p)
	if not p or not CreatureObject(p):getPlayerObject() then return end
	local state = stage(p)
	if state == "offer" then self:invite(p) return end
	if history(p) then syncJournal(p, state, false) end
end

local function online(id)
	local p = getSceneObject(id)
	local ghost = p and SceneObject(p):isPlayerCreature() and CreatureObject(p):getPlayerObject()
	if ghost and PlayerObject(ghost):isOnline() and SceneObject(p):getZoneName() == "hutta" then return p end
end
local function mobile(id, role)
	local npc = id ~= 0 and getSceneObject(id)
	if npc and SceneObject(npc):isAiAgent() and not CreatureObject(npc):isDead() then
		local template = AiAgent(npc):getCreatureTemplateName()
		if role and template == "bilbousa_suns_" .. role or not role and template:match("^bilbousa_suns_") then return npc end
	end
end

-- Follow an individual freight loader across the northern approach. A
-- jammed loader leaves a readable transponder so pathing cannot lock a run.
local function tailKey(id) return case .. ":tail:" .. id end
local function clearTail(owner)
	local k = tailKey(owner)
	local loader = mobile(readData(k), "loader")
	if loader then SceneObject(loader):destroyObjectFromWorld() end
	deleteData(k)
end
local function drive(npc, x)
	local height = getWorldFloor(x, 4356, "hutta")
	if not height then return end
	local ai = AiAgent(npc)
	ai:clearPatrolPoints()
	ai:clearCurrentPath()
	ai:setMovementState(AI_PATROLLING)
	ai:setNextPosition(x, height, 4356, 0)
	ai:executeBehavior()
end
local function beginTail(p)
	local owner = objectId(p)
	if CreatureObject(p):isRidingMount() then tell(p, "Dismount to follow the shipment.") return end
	if mobile(readData(tailKey(owner)), "loader") then return end
	local height = getWorldFloor(1380, 4356, "hutta")
	local loader = height and spawnMobile("hutta", "bilbousa_suns_loader", 0, 1380, height, 4356, 90, 0)
	if not loader then tell(p, "The freight lane is blocked. Try the transponder again.") return end
	writeData(tailKey(owner), objectId(loader))
	drive(loader, 1416)
	tell(p, "Follow the tagged loader east. Stay on foot, 8 to 60 m back. The escort checks its mirrors every two seconds.")
	createEvent(2000, case, "watchFreight", nil, owner .. ":" .. objectId(loader) .. ":" .. getTimestamp() .. ":1380:0:1416")
end
function BilbousaCurtain:watchFreight(_, args)
	local owner, id, start, last, stuck, goal = args:match("^(%d+):(%d+):(%d+):(%d+):(%d+):(%d+)$")
	if not owner or readData(tailKey(owner)) ~= tonumber(id) then return end
	local p, loader = online(tonumber(owner)), mobile(tonumber(id), "loader")
	if not p or stage(p) ~= "convoy" or not history(p) then clearTail(owner) return end
	local obj, actor = SceneObject(p), CreatureObject(p)
	if not loader or obj:getParentID() ~= 0 or actor:isRidingMount() or actor:isDead() or actor:isIncapacitated()
		or obj:getDistanceTo3d(loader) > 60 or SceneObject(loader):getWorldPositionX() - obj:getWorldPositionX() < 8 then
		clearTail(owner)
		tell(p, "The escort lost the trail or spotted you. Try again at the lay-by.")
		return
	end
	local x = math.floor(SceneObject(loader):getWorldPositionX())
	local idle = x > tonumber(last) and 0 or tonumber(stuck) + 1
	if x >= 1519 or idle >= 10 or getTimestamp() - tonumber(start) >= 160 then
		clearTail(owner)
		if x < 1519 then tell(p, "The convoy stalled. The transponder answers a roll call from the old spice mine.") end
		tell(p, "You catch the reply. Seven Suns, west intake. Nima stitched this place into the hem.")
		advance(p, "intake")
		return
	end
	goal = tonumber(goal)
	if x >= goal - 4 then
		goal = math.min(1524, goal + 36)
		drive(loader, goal)
	elseif idle == 4 then drive(loader, goal) end
	createEvent(2000, case, "watchFreight", nil, owner .. ":" .. id .. ":" .. start .. ":" .. x .. ":" .. idle .. ":" .. goal)
end

-- Shared scenery, individual evidence. The original Allum mine has the
-- same cell IDs in the full client and the filtered Hutta snapshot.
local terminal = "tangible/furniture/all/frn_all_data_terminal_free_s1"
local panel = "tangible/furniture/all/frn_all_technical_console_s02"
local sites = {
	convoy = {"Freight lay-by - tagged loader", 1364, 4356},
	intake = {"Seven Suns - receiving roster", 1548, 4316},
	docks = {"Receiving - Captain Drazk", -54, 31, 5, -20},
	works = {"Processing - Overseer controls", -96, -35, 9, -22},
	filter = {"Filtration - Black List recall", -2, -55, 18, -20},
	tram = {"Tram - executive lift", 14, -81, 23, -32},
	vault = {"Seven Suns - original contracts", 34, -109, 24, -32}
}
for _, name in ipairs(order) do
	local d = districts[name]
	sites[name] = {d[3] .. " - emergency relay", d[1], d[2], facing = d[7]}
end
sites.port[1] = "Starport cargo scales and emergency relay"
sites.hotel[1] = "Hotel delivery log and emergency relay"
local function siteKey(name) return case .. ":site:" .. name end
local function cell(at) return at[4] and mine + at[4] or 0 end
local function ready(room)
	if room == 0 then return true end
	local obj = getSceneObject(room)
	return obj and SceneObject(obj):isCellObject() and SceneObject(obj):getParentID() == mine
		and SceneObject(obj):getZoneName() == "hutta"
end
local function placed(obj, room)
	return obj and SceneObject(obj):getZoneName() == "hutta" and SceneObject(obj):getParentID() == room
end
local function place(name, at, model)
	local room, k = cell(at), siteKey(name)
	if not ready(room) then return false end
	if readData(k) ~= 0 and placed(getSceneObject(readData(k)), room) then return true end
	local h = at[5] or getWorldFloor(at[2], at[3], "hutta")
	local obj = h and spawnSceneObject("hutta", "object/" .. model .. ".iff", at[2], h, at[3], room, math.rad(at.facing or 0))
	if not placed(obj, room) then
		if obj then SceneObject(obj):destroyObjectFromWorld() end
		return false
	end
	if at[1] then
		SceneObject(obj):setCustomObjectName(at[1])
		SceneObject(obj):setObjectMenuComponent("BilbousaCurtainMenu")
	end
	writeData(k, objectId(obj))
	return true
end
local function receiver()
	local room, k = mine + 24, siteKey("receiver")
	if not ready(room) then return false end
	if placed(mobile(readData(k), "receiver"), room) then return true end
	local npc = spawnMobile("hutta", "bilbousa_suns_receiver", 0, 44, -32, -109, -90, room)
	if not placed(npc, room) then
		if npc then SceneObject(npc):destroyObjectFromWorld() end
		return false
	end
	AiAgent(npc):addObjectFlag(AI_STATIC)
	writeData(k, objectId(npc))
	return true
end

function BilbousaCurtain:start()
	if not isZoneEnabled("hutta") then return end
	local missing = not receiver()
	for name, at in pairs(sites) do
		if not place(name, at, at[4] and panel or terminal) then missing = true end
	end
	for i, at in ipairs({{false, 1553, 4319}, {false, 1554, 4314}, {false, 1542, 4318}, {false, 1362, 4350}}) do
		if not place("load" .. i, at, "static/structure/military/bunker_crate_style_01") then missing = true end
	end
	if missing then createEvent(60000, case, "start", nil, "") end
end

local battles = {
	docks = {next="works", team={"drazk","enforcer"}, points={{-66,34},{-70,25},{-62,38},{-66,22}},
		clue="Drazk's manifest lists a whole night shift under 'scrap metal'. The Overseer signed for them."},
	works = {next="filter", team={"overseer"}, points={{-106,-39},{-103,-43},{-107,-32}},
		clue="The Overseer's job log says the missing workers installed the private vault. Their next shift was cancelled by the Black List."},
	filter = {next="tram", team={"marksman","assault","tracker"}, points={{17,-54},{7,-54},{22,-54},{12,-54},{-2,-65}},
		clue="Three hunters, three receipts for the same execution. Kharvek countersigned them all. Find him at the tram."},
	tram = {next="vault", team={"kharvek","enforcer"}, points={{-2,-81},{-3,-86},{15,-91},{-3,-91}},
		clue="The last order bears Morru's thumbprint. Kharvek's lift code opens the vault. M-77 is waiting on the upper storage deck."}
}
-- Only the initiating player's arrangements determine the opposition.
-- Personal choices, evidence and rewards are never copied between members.
local function opposition(p, name)
	local team = {}
	for _, role in ipairs(battles[name].team) do table.insert(team, role) end
	local function add(role) table.insert(team, role) end
	if name == "docks" then
		if not safe(p, "port") then add("enforcer") else tell(p, "Rissa grounded the troop ship.") end
		if not safe(p, "booth") then add("sentry") else tell(p, "Skye silenced the dock sentry.") end
	elseif name == "works" then
		if not safe(p, "pen") then add("sentry") else tell(p, "Nub cut the repair line.") end
		if get(p, "plan") == "take" then add("sentry") else tell(p, "Seli's cutoff puts the spare line out of action.") end
	elseif name == "filter" then
		if not safe(p, "guild") then add("sentry") add("sentry") else tell(p, "Venn caught the handlers. Kessk scrapped both trackers.") end
	elseif name == "tram" then
		if not safe(p, "bank") then add("enforcer") else tell(p, "Gorru stopped the second squad's pay.") end
		if get(p, "dinner") == "refuse" then add("sentry") else tell(p, "Morru's dinner pass fooled the lift sentry.") end
	end
	return team
end

-- Runtime reservations are keyed by the first spawn ID. Only members
-- present at launch and still in the room at victory receive this step.
local function ticket(id) return case .. ":ticket:" .. id end
local function battleKey(token) return case .. ":room:" .. token .. ":" end
local function targetKey(id) return case .. ":enemy:" .. id end
local function release(prefix)
	for i = 1, readData(prefix .. "size") do
		local id = readData(prefix .. "mob" .. i)
		local npc = mobile(id)
		if npc and readData(targetKey(id)) == 1 then SceneObject(npc):destroyObjectFromWorld() end
		deleteData(targetKey(id))
		deleteData(prefix .. "mob" .. i)
	end
	for i = 1, readData(prefix .. "count") do
		local id = readData(prefix .. "member" .. i)
		if readData(ticket(id)) == readData(prefix .. "token") then deleteData(ticket(id)) end
		deleteData(prefix .. "member" .. i)
	end
	for _, field in ipairs({"token","size","count","until"}) do deleteData(prefix .. field) end
end

function BilbousaCurtain:targetDown(victim, attacker)
	if victim and attacker then
		local k = targetKey(objectId(victim))
		if readData(k) == 1 then writeData(k, 2) end
	end
	return 1
end

local function present(p, name)
	return p and placed(p, cell(sites[name])) and not CreatureObject(p):isDead()
		and stage(p) == name and history(p)
end
local function squad(p, name)
	local team, actor = {p}, CreatureObject(p)
	if actor:isGrouped() then
		for i = 0, actor:getGroupSize() - 1 do
			local member = actor:getGroupMember(i)
			if member and SceneObject(member):isPlayerCreature() and objectId(member) ~= objectId(p)
				and readData(ticket(objectId(member))) == 0 and online(objectId(member))
				and present(member, name) and not CreatureObject(member):isIncapacitated() then
				table.insert(team, member)
			end
		end
	end
	return team
end

local function engage(p, name)
	local at, fight = sites[name], battles[name]
	if not ready(cell(at)) or readData(ticket(objectId(p))) ~= 0 then return end
	local players, mobs = squad(p, name), {}
	local prefix, token
	for i, role in ipairs(opposition(p, name)) do
		local pt = fight.points[i]
		local npc = spawnMobile("hutta", "bilbousa_suns_" .. role, 0, pt[1], at[5], pt[2], 90, cell(at))
		if not placed(npc, cell(at)) then
			if npc then SceneObject(npc):destroyObjectFromWorld() end
			if prefix then release(prefix) end
			tell(p, "The alert failed. Try the controls again.")
			return
		end
		if i == 1 then
			token = objectId(npc)
			prefix = battleKey(token)
			writeData(prefix .. "token", token)
		end
		mobs[i] = npc
		writeData(prefix .. "mob" .. i, objectId(npc))
		writeData(prefix .. "size", i)
		writeData(targetKey(objectId(npc)), 1)
		createObserver(OBJECTDESTRUCTION, case, "targetDown", npc)
	end
	for i, member in ipairs(players) do
		writeData(prefix .. "member" .. i, objectId(member))
		writeData(ticket(objectId(member)), token)
		tell(member, "Seven Suns lockdown. Defeat all defenders and stay in this room. Fifteen minutes remaining.")
	end
	writeData(prefix .. "count", #players)
	writeData(prefix .. "until", getTimestamp() + 900)
	createEvent(3000, case, "checkBattle", nil, name .. ":" .. token)
	for i, npc in ipairs(mobs) do AiAgent(npc):setDefender(players[(i-1) % #players + 1]) end
end

function BilbousaCurtain:checkBattle(_, args)
	local name, token = args:match("^(%a+):(%d+)$")
	if not battles[name] then return end
	local prefix = battleKey(token)
	if readData(prefix .. "token") ~= tonumber(token) then return end
	local failed = getTimestamp() >= readData(prefix .. "until")
	local won = true
	for i = 1, readData(prefix .. "size") do
		local id = readData(prefix .. "mob" .. i)
		if readData(targetKey(id)) ~= 2 then
			won = false
			if not mobile(id) then failed = true end
		end
	end
	local pending = false
	for i = 1, readData(prefix .. "count") do
		local id = readData(prefix .. "member" .. i)
		if readData(ticket(id)) == tonumber(token) then
			local member = online(id)
			if failed or not present(member, name) then
				deleteData(ticket(id))
				if member then tell(member, "Lockdown lost. Retry this room at its controls.") end
			elseif won and not CreatureObject(member):isIncapacitated() then
				deleteData(ticket(id))
				tell(member, battles[name].clue)
				advance(member, battles[name].next)
			else pending = true end
		end
	end
	if pending then createEvent(3000, case, "checkBattle", nil, args) else release(prefix) end
end

local function eligible(p, h)
	return h.blank == "kept" and h.trade == "independent" and h.witness == "sealed"
		and h.bell ~= "sold" and h.warning == "warn" and get(p, "dinner") == "feign"
		and get(p, "plan") == "take" and safe(p, "hotel")
end
local function respond(p, h, name, sell)
	local first = get(p, "first")
	put(p, name, sell and "sold" or "saved")
	put(p, "focus", "")
	local d = districts[name]
	tell(p, sell and "You turn over " .. d[4] .. " to Morru. His clerk crosses another name off the list." or d[6])
	if first == "" then
		put(p, "first", name)
		mark(p, "siege")
		return
	end
	put(p, "second", name)
	local friends = support(h)
	for _, district in ipairs(order) do
		if get(p, district) == "" then put(p, district, friends[district] and "allies" or "lost") end
	end
	tell(p, districtReport(p, h))
	advance(p, "alliance")
end

-- The city props serve two purposes. Rebuild all options again at
-- selection time so an old menu cannot reuse a relay or reveal a secret.
local function options(item, p)
	if not p or not item or not SceneObject(p):isPlayerCreature() then return end
	local state = stage(p)
	local name = state == "tag" and "port" or state == "delivery" and "hotel" or state
	if state == "siege" then
		for _, district in ipairs(order) do
			if readData(siteKey(district)) == objectId(item) then name = district break end
		end
	end
	if not sites[name] or readData(siteKey(name)) ~= objectId(item) or not near(p, item, "hutta", cell(sites[name])) then return end
	local h = history(p)
	if not h or readData(ticket(objectId(p))) ~= 0 then return end
	local actions = {}
	local function add(id, label, action) table.insert(actions, {id, label, action}) end
	local function step(nextState, text)
		return function() tell(p, text) advance(p, nextState) end
	end
	if state == "tag" then
		local label = h.inspection == "bribe" and "Call in Pesk's debt" or h.inspection == "favor" and "Use Pesk's clearance" or "Reuse the funeral manifest"
		add(20, label .. " and tag the last load", step("convoy", "Rifles, counterfeit cylinders, a mill press. Then the scales add thirty people under 'replacement parts'. The convoy stops at a lay-by north of the old mine."))
	elseif state == "convoy" and readData(tailKey(objectId(p))) == 0 then
		add(21, "Follow the eastbound loader on foot", function() beginTail(p) end)
	elseif state == "intake" then
		add(22, "Search the day shift", function() tell(p, "The day shift went missing years ago. Look for a name on every shift.") end)
		add(23, "Compare all three shifts using Nima's map", step("scrapper", "M-77 signed every receipt for fifteen years without a day off. The only expense against that name was a replacement vocabulator from Bay Six."))
	elseif state == "delivery" then
		add(24, "Cross-check M-77's delivery against the race card", step("book", "The bookmaker took delivery during the last heat. Red skiff, last place. Every winning ticket was printed on red after the race."))
	elseif state == "siege" and get(p, name) == "" then
		local d = districts[name]
		add(25, d[5], function() respond(p, h, name, false) end)
		if get(p, "dinner") == "accept" then
			add(26, "Give Morru " .. d[4] .. " instead", function() respond(p, h, name, true) end)
		end
	elseif battles[state] then
		local action = get(p, "plan") == "take" and "Override" or "Sabotage"
		add(27, action .. " controls and start group encounter", function() engage(p, state) end)
	elseif state == "vault" and get(p, "archive") == "" then
		local take = get(p, "plan") == "take"
		add(28, take and "Copy the books and secure the operating keys" or "Copy the books and shut down the presses", function()
			put(p, "archive", take and "keys" or "shutdown")
			tell(p, "The vault is open. Seven Suns bought the tug, the debts, the prisoners and the warrants. Ask M-77 to connect you to Morru's transport.")
		end)
		if eligible(p, h) then
			add(29, "File Gorru's blank as an eighth share", function()
				put(p, "archive", "amended")
				tell(p, "Skye and the boatmen witness your claim. Kessk certifies it. M-77 registers the eighth share against your shipping codes. Call Morru.")
			end)
		end
	end
	return actions
end

BilbousaCurtainMenu = {}
function BilbousaCurtainMenu:fillObjectMenuResponse(item, menu, p)
	for _, a in ipairs(options(item, p) or {}) do LuaObjectMenuResponse(menu):addRadialMenuItem(a[1], 3, a[2]) end
end
function BilbousaCurtainMenu:handleObjectMenuSelect(item, p, selection)
	for _, a in ipairs(options(item, p) or {}) do
		if a[1] == selection then a[3]() break end
	end
	return 0
end

local contacts = {
	gunner = {"skye", 390000021, "cantina:1"}, scrapper = {"scrapper", 0, "garage:1"},
	oddsman = {"book", 390000080, "hotel:1"}, morru = {"morru", 390000080, "hotel:2"},
	suns_receiver = {"receiver", mine + 24}
}
local speakers = {offer="skye", pieces="skye", council="skye", scrapper="scrapper", book="book",
	dinner="morru", siege="skye", alliance="skye", vault="receiver"}
local function meeting(p, npc)
	if not npc or not SceneObject(npc):isAiAgent() or CreatureObject(npc):isDead() or CreatureObject(npc):isInCombat() then return end
	local role = AiAgent(npc):getCreatureTemplateName():match("^bilbousa_(.+)$")
	local contact = contacts[role]
	if not contact or not near(p, npc, "hutta", contact[2]) then return end
	local k = contact[3] and "BilbousaStreetLife:" .. contact[3] or siteKey("receiver")
	if readData(k) ~= objectId(npc) then return end
	local state, who, h = stage(p), contact[1], history(p)
	if not h then return "locked", state, who end
	local ending = BilbousaCurtain:getCase(p)
	if ending then return "after", state, who, h end
	if who == "receiver" and state == "vault" then
		if get(p, "archive") == "" then return "closed", state, who, h end
		if get(p, "archive") == "amended" and eligible(p, h) then return "signed", state, who, h end
	end
	if speakers[state] == who then return state, state, who, h end
	if who == "skye" and objectives[state] then return "working", state, who, h end
	return "idle", state, who, h
end

-- Morru has read the same files as Skye. Each settlement has a line,
-- including the ones where a witness or an entire crew was sold out.
local accounts = {
	pirates = "You paid Taro. He sent me a postcard from the ship I paid him to sink.",
	guild = "You turned in two pirates. I bought the tug at the impound auction.",
	workers = "You returned the wages. Very generous. I deducted the cost from next month's allocation.",
	hutt = "You sold me both books once before. I remember what you charged.",
	self = "You took the payroll. We have similar ideas about the value of honest work.",
	home = "You hid two workers from Kavru. I own the boatman's mortgage.",
	testify = "Siv testified. The Guild clerk sold me a transcript before she finished.",
	sold = "Kavru paid you for two names. I billed him for the empty seats on the boat.",
	burn = "Seli burned the deeds. Have you ever seen a lender keep just one copy?",
	transfer = "Ulbenn bought the debts with money he borrowed from me.",
	blackmail = "Gorru paid to keep you quiet. I charged him interest.",
	collect = "Gorru hired you. His first missed payment put you on my payroll.",
	network = "You gave the captains a vote. How many of them own their ships?",
	independent = "Your distribution codes get a ship past customs. Who do you think owns the dock?",
	cartel = "You sold the captains' berths to my associates. They speak highly of you."
}
local orders = {
	guild = "You gave Zirta my clerk. He was due for retirement.",
	sealed = "You kept my name out of the Guild's files. A kindness I should like to buy again.",
	blackmail = "I know exactly what my clerk paid you. It came out of my account.",
	hunters = "You sent everyone a copy. I had to change the locks on three planets."
}
local function conference(h)
	local pilot = h.tug == "guild" and "Rissa's message from lockup" or "Rissa"
	local voice = h.bell == "sold" and "Marda has a list of the missing" or "Nima can guide us to the intake"
	return pilot .. " - 'Kessk has three warrants for Taro.' Venn cuts in. 'Check the fourth. It's for Kessk.' Skye lays Sorn's list on the table. " .. voice .. ". For once nobody gets up to leave."
end

local function report(p, actor)
	local ending = BilbousaCurtain:getCase(p)
	if actor == "morru" then
		local replies = {free="Those workers refused my offer to buy the mill back.", thieves="The captains have started charging me freight.",
			guild="One call from detention. You had better make this good.", cartel="Ah, my favorite investment.", eighth="Have you read my application yet?"}
		return replies[ending]
	elseif actor == "book" then
		return safe(p, "hotel") and "M-77 kept the receipts. I can't get anyone to bet on red." or "What signatory register? I delivered an empty droid."
	elseif actor == "scrapper" then
		return safe(p, "port") and "Rissa brought the tug in for a new name. I told her to keep the old one." or "They towed the last ship off berth six. Nobody's claimed it."
	end
	return outcomes[ending][2] .. ". " .. outcomes[ending][3]
end

local function settle(p, h, ending)
	local result = outcomes[ending]
	if not result or get(p, "archive") == "" then return "away" end
	if ending == "eighth" and (get(p, "archive") ~= "amended" or not eligible(p, h)) then return "away" end
	local bag = SceneObject(p):getSlottedObject("inventory")
	if not bag or SceneObject(bag):isContainerFullRecursive() then return "full" end
	local model = ending == "eighth" and "wearables/ring/ring_s04" or "loot/misc/ledger_s01"
	local item = giveItem(bag, "object/tangible/" .. model .. ".iff", -1)
	if not item then return "full" end
	SceneObject(item):setCustomObjectName(ending == "eighth" and "The Eighth Sun - Seven Suns Signet" or "Bilbousa Charter - " .. result[2])
	advance(p, "done_" .. ending)
	CreatureObject(p):addBankCredits(result[1], true)
	tell(p, title .. " complete. " .. result[2] .. ". " .. result[1] .. " credits deposited.")
	tell(p, result[3])
	if BilbousaThirdBellRefuge then BilbousaThirdBellRefuge:afterCurtain(p) end
end

local function personal(screen, text)
	local copy = LuaConversationScreen(screen):cloneScreen()
	LuaConversationScreen(copy):setCustomDialogText(text)
	return copy
end

CurtainHandler = conv_handler:new {}
function CurtainHandler:getInitialScreen(p, npc, template)
	local page = meeting(p, npc)
	return LuaConversationTemplate(template):getScreen("hc_" .. (page or "away"))
end

local nextStep = {offer={accept="pieces"}, pieces={connect="council"}, council={follow="tag"},
	scrapper={address="delivery"}, book={reveal="dinner"}, dinner={accept_job="siege", refuse="siege", feign="siege"},
	alliance={take="docks", break_up="docks"}}
local questions = {
	offer={count=true}, pieces={chit=true,map=true,agreement=true,cylinder=true,puck=true},
	book={wrong=true,red=true}, dinner={offer_job=true}, siege={north=true,south=true}, alliance={orders=true}
}

function CurtainHandler:runScreenHandlers(template, p, npc, selected, screen)
	if not screen then return screen end
	if HouseWinsHandler and LuaConversationScreen(screen):getScreenID():match("^hw_") then
		return HouseWinsHandler:runScreenHandlers(template, p, npc, selected, screen)
	end
	local function show(id) return LuaConversationTemplate(template):getScreen("hc_" .. id) end
	local page, state, who, h = meeting(p, npc)
	local action = LuaConversationScreen(screen):getScreenID():match("^hc_(.+)$")
	if not page or not action then return show("away") end
	if page == "locked" then return show("locked") end
	if action == "open" then action, screen = page, show(page) end
	if action == "later" then return screen end
	if action == page then
		if page == "after" then return personal(screen, report(p, who)) end
		if page == "working" then return personal(screen, objectives[state][4]) end
		if page == "pieces" and h.witness == "named" then
			return personal(screen, "The last time I helped you my name went on a Guild petition. This time we put his name on it. Start with Taro's chit.")
		end
		if page == "book" and BilbousaHouseAlwaysWins then
			local ending = BilbousaHouseAlwaysWins:getCase(p)
			local replies = {
				expose = "I refunded every last stake. Now you bring me one of M-77's old slips? Read me the result.",
				join = "Your cut is safe. That droid carried a different sort of bet. Which ticket did you find?",
				own = "I showed you every account when you took over, boss. Except the one the droid carried. Which slip was it?"
			}
			if replies[ending] then return personal(screen, replies[ending]) end
		end
		if page == "council" then return personal(screen, conference(h)) end
		if page == "siege" or page == "alliance" then return personal(screen, districtReport(p, h)) end
		if page == "dinner" then return personal(screen, accounts[h.tug] .. " " .. accounts[h.bell]) end
		if page == "vault" and not safe(p, "hotel") then
			return personal(screen, "M-77's register is blank, but the lift codes still reach Morru. 'They wiped the droid. You copied the books. Very well. What do you want for them?'")
		end
		if page == "signed" then return personal(screen, "M-77 here. Your assignment was accepted before his ship cleared the dock. The former owner is on the line.") end
		return screen
	end
	if page == "after" and action == "city" then return personal(screen, districtReport(p, h)) end
	if page == "working" or page == "siege" or page == "alliance" then
		if action == "mark" then syncJournal(p, state, false) mark(p, state) return screen end
		if action == "confirm" then return screen end
		if action == "withdraw" then
			clearTail(objectId(p))
			deleteData(ticket(objectId(p)))
			for _, field in ipairs({"dinner","plan","first","second","focus","archive"}) do deleteScreenPlayData(p, case, field) end
			for _, name in ipairs(order) do deleteScreenPlayData(p, case, name) end
			advance(p, "offer")
			return screen
		end
	end
	if page == "signed" or page == "vault" then
		if action == "terms_eighth" and page ~= "signed" then return show("away") end
		if action == "offers" then
			local stand = {accept="You promised me witnesses.", refuse="You turned me down over dinner.", feign="I see now why Skye was smiling."}
			return personal(screen, (stand[get(p, "dinner")] or "The ship is waiting.") .. " One last bargain. Whose seal goes on the books?")
		end
		if outcomes[action:match("^terms_(%a+)$")] then return screen end
		if outcomes[action] then
			local problem = settle(p, h, action)
			return problem and show(problem) or screen
		end
		return show("away")
	end
	if page ~= state then return show("away") end
	if state == "pieces" and action == "map" then
		local signal = h.supply == "whistle" and "Two short blasts." or "An exempt freight pass."
		local crossing = h.escape == "betrayal" and "The boat was empty when Kavru took them." or h.escape == "fight" and "You fought through the ford." or "You got them past the patrol."
		return personal(screen, signal .. " " .. crossing .. " Now look through the hole in the chit. Nima stitched a gate right there. The west intake.")
	end
	if state == "pieces" and action == "cylinder" then
		local lok = h.runners == "divert" and "Rell's diversion bought you Doss's original." or "You fought two runners for Doss's ledger."
		return personal(screen, lok .. " Every load Zelbo seized sailed through on M-77's exemption. Look where the blue crew marks turn red.")
	end
	if state == "pieces" and action == "puck" then
		local survivors = h.captives == "free" and "The two hunters you freed confirm the signatures." or "The cell block went silent. Only the puck can testify."
		return personal(screen, survivors .. " First the smugglers. Then the hunters who traced the seizures. Seven Suns paid for every death. Who owns it?")
	end
	if state == "dinner" and action == "deeds" then return personal(screen, accounts[h.debt] .. " " .. accounts[h.trade]) end
	if state == "dinner" and action == "killers" then
		local trace = h.pursuit == "reverse" and "You even made my tracker chase itself." or "You used yourself as bait. I respect that."
		return personal(screen, orders[h.list] .. " " .. trace .. " The Undertaker was expensive. You were cheaper.")
	end
	if state == "council" and action == "crew" then
		local captains = h.trade == "cartel" and "Vessa won't answer. A dockhand sends the manifest." or "Vessa sends a copy of the seizure list."
		local hands = h.debt == "collect" and "Seli sends her foreman in her place." or "Seli recognizes her father's press."
		return personal(screen, captains .. " " .. hands .. " The starport scales are weighing people as spare parts.")
	end
	if state == "siege" and action:match("^route_") then
		local name = action:sub(7)
		if not districts[name] or get(p, name) ~= "" then return show("handled") end
		put(p, "focus", name)
		mark(p, state)
		return screen
	end
	if state == "alliance" and action == "team" then
		local lines = {}
		for _, name in ipairs(order) do if safe(p, name) then table.insert(lines, districts[name][6]) end end
		return personal(screen, #lines > 0 and table.concat(lines, " ") or "No one answered. We're going in without help.")
	end
	if questions[state] and questions[state][action] then return screen end
	local nextState = nextStep[state] and nextStep[state][action]
	if not nextState then return show("away") end
	if state == "dinner" then put(p, "dinner", action == "accept_job" and "accept" or action) end
	if state == "alliance" then put(p, "plan", action == "take" and "take" or "break") end
	advance(p, nextState)
	return screen
end
