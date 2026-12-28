local Journal = require("managers.quest.journal")
local title, case = "The Price of Spice", "BilbousaPriceOfSpice"
local key, mine = "quest/bilbousa_the_price_of_spice", 390000449
BilbousaPriceOfSpice = ScreenPlay:new {numberOfActs=1, screenplayName=case}
registerScreenPlay("BilbousaPriceOfSpice", true)

-- Twelve story tasks and exactly one of the four closing rows. Keep this order.
local journalRows = {
	"tea", "seals", "toll", "wreck", "water", "intake", "pump", "witness",
	"sump", "guard", "cargo", "cut", "done_fleet", "done_cartel", "done_burn", "done_compact"
}
local description = "The Spice Runner needs a tin of tea delivered in Bilbousa. Follow a missing convoy to the abandoned mine and discover why the smugglers died thirsty. Bring friends for the mine or find a quiet way through."
local summary = "You traced Blue Wake to a stolen shipment in the abandoned mine and chose who would control it. Ask the Spice Runner near Bilbousa starport about further salvage runs."
local goals = {
	tea = {"A Nice Cup of Tea", -802, 1509, "Take the sealed tin from the Spice Runner to Tova Rel at the north end of the western stall row in Bilbousa's bazaar. Tell her it is for the night shift."},
	seals = {"Fresh Seals", -756, 1623, "Use the freight seal press south of the starport. Stamp a replacement for the missing convoy. A registered seal can support a claim against its owners."},
	toll = {"An Understanding", -758, 1674, "Negotiate a salvage permit with Zelbo's Landing Fee Clerk by the starport manifest stand. A public claim puts the drivers' families on record. A private one protects the route."},
	wreck = {"The Missing Shipment", 1382, 4206, "Head northeast into the swamps. Search the smashed convoy's flight recorder southwest of the abandoned spice mine. Find out why all three drivers stopped."},
	water = {"Something in the Water", 1433, 4244, "Follow the tracks northeast to the stranded water tender. Compare the drinking tank with the sealed reserve. The drivers all drank from the same tap."},
	intake = {"The Abandoned Mine", 1519, 4285, "Enter the abandoned mine. Follow the airlock west and the tunnel north. Turn east at the first fork, before the descent. Read the intake log for the blue return line."},
	pump = {"The Last Clean Tank", 1519, 4285, "Go west down to receiving. Take the northwest door into the pump room. Stop the discharge and choose whether to warn the settlement or save pressure for the sump."},
	witness = {"The Empty Canteen", 1519, 4285, "Leave the pump room south. Take the southwest door of receiving, follow the passage south and west into processing. Find Iri Vale in the northwest side room."},
	sump = {"The Sump", 1519, 4285, "Leave processing by the southeast exit. Take the first south branch, follow the bend west and go south to the last junction. Turn west. Use the sump controls to lure away the marsh spiders or fight them with your party."},
	guard = {"Rivals at the Lock", 1519, 4285, "Return east to the junction and go south into the bonded store. Use the guard channel to turn the two gangs against each other or confront them. Iri said both captains were promised the full load."},
	cargo = {"A Very Dry Cargo", 1519, 4285, "Open the bonded shipment in the same room. Check the dry tins under the false bottom and save proof that the water was contaminated deliberately."},
	cut = {"The Cartel's Cut", -720, 1624, "Return to the Spice Runner near Bilbousa starport. Decide the fate of Blue Wake. A public claim and an early warning to the settlement let the drivers' families bid together."}
}
local outcomes = {
	fleet = {7200, "Under New Colors", "The Freebooters took the shipment. Their first cargo on the new route was clean water. Their second went unlisted."},
	cartel = {9200, "Bottled at the Source", "Zelbo bought every tin and the original contract. The water carts now bear his seal. The drivers' families have to pay like everyone else."},
	burn = {5800, "Down to the Last Grain", "You destroyed the Blue Wake and published the contract. The cartel lost its stock. The settlement kept its wells."},
	compact = {8400, "A Share for the Thirsty", "The drivers' families exercised their salvage claim. They traded the seized stock for the water concession and tore up the price list."}
}
local rows = {}
for i, name in ipairs(journalRows) do rows[name] = i - 1 end
local function get(p, field) return readScreenPlayData(p, case, field) or "" end
local function put(p, field, value) writeScreenPlayData(p, case, field, value) end
local function tell(p, text) CreatureObject(p):sendSystemMessage(text) end
local function id(o) return SceneObject(o):getObjectID() end
local function stage(p) return get(p, "stage") end
local function master(p) return CreatureObject(p):hasEffectiveSkill("combat_smuggler_master") end
function BilbousaPriceOfSpice:getCase(p)
	local ending = stage(p):match("^done_(%a+)$")
	if outcomes[ending] then return ending, get(p, "seal"), get(p, "permit"), get(p, "pump") end
end

-- Only completed earlier cases count. Neither the cylinder nor a current
-- profession is needed to recognize the player's past arrangements.
local function trade(p)
	if BilbousaNothingToDeclare then return BilbousaNothingToDeclare:getCase(p) end
end
local function city(p)
	if BilbousaCurtain then return BilbousaCurtain:getCase(p) end
end
local stamps = {
	network = {"Call in Vessa's captains", "Vessa puts the seal to a vote. A dozen captains countersign before the kettle boils."},
	independent = {"Sign with your distribution codes", "Your private route code opens the Seven Suns freight register. You sign as the carrier."},
	cartel = {"Redeem the cartel's purchase receipt", "The same Hutts who bought the captains' names have insured this load. Their stamp carries a water concession number."}
}
local access = {
	free = {"Use Seli's workers' pass", "The mill hands recognize you. They marked the pipe the smugglers spliced into the shelter supply."},
	thieves = {"Signal Rissa's freight watch", "Rissa recognizes the false bill. Her watch saw a water tender reversing into the return line."},
	guild = {"Serve Zirta's inspection warrant", "The Guild opens the impound footage. You can see the bypass being fitted to the water main."},
	cartel = {"Use Morru's priority line", "Morru's clerk forwards the inspection film before anyone can cut out the water tender."},
	eighth = {"Exercise your Seven Suns ownership", "Your owner override reveals an unauthorized bypass. Someone is poisoning your own supply line."}
}

local function sync(p, state, notify)
	local n = rows[state]
	if not n or Journal.done(p, key) then return end
	if not Journal.active(p, key) and not Journal.begin(p, key, notify and n == 0) then return end
	local finished = not goals[state]
	for i = 0, #journalRows - 1 do
		if i < math.min(n, rows.cut + 1) or (finished and i == n) then
			if not Journal.taskDone(p, key, i) then Journal.task(p, key, i, "complete", false) end
		elseif i ~= n and (Journal.taskActive(p, key, i) or Journal.taskDone(p, key, i)) then
			Journal.task(p, key, i, "clear", false)
		end
	end
	if finished then Journal.complete(p, key, notify)
	elseif not Journal.taskActive(p, key, n) then Journal.task(p, key, n, "active", notify) end
end

local function mark(p, state)
	local g = goals[state]
	local label = title .. " - " .. g[1]
	Journal.waypoint(p, key, "hutta", g[2], 0, g[3], label, g[4])
	tell(p, g[1] .. ". " .. g[4])
end
local function advance(p, state)
	put(p, "stage", state)
	sync(p, state, true)
	if goals[state] then mark(p, state) else Journal.clearWaypoint(p, key) end
end
function BilbousaPriceOfSpice:playerLoggedIn(p)
	if p and CreatureObject(p):getPlayerObject() then sync(p, stage(p), false) end
end

-- Use the existing mine's side rooms. Seven Suns keeps the main floor,
-- filtration chambers, tram and vault. Interior coordinates are local.
local terminal = "tangible/furniture/all/frn_all_data_terminal_free_s1"
local panel = "tangible/furniture/all/frn_all_technical_console_s02"
local crate = "tangible/furniture/all/frn_all_toolchest_lg_s01"
local sites = {
	vendor = {x=-802, y=1509, facing=95, npc=true},
	seals = {x=-756, y=1623, facing=0, label="Freight seal press", model=terminal},
	wreck = {x=1382, y=4206, label="Broken convoy recorder", model=crate},
	wagon = {x=1374, y=4203, facing=80, model="static/worldbuilding/vehicles/landspeeder_static_destroyed"},
	outrider = {x=1390, y=4212, facing=210, model="static/worldbuilding/vehicles/speeder_bike_static_destroyed"},
	water = {x=1433, y=4244, label="Water tender - sampling valves", model=terminal},
	tender = {x=1441, y=4246, facing=145, model="static/worldbuilding/vehicles/landspeeder_static_destroyed"},
	intake = {x=3, h=-12, y=29, room=4, label="Intake - Blue Wake return line", model=terminal},
	pump = {x=-71, h=-20, y=58, room=6, label="Settlement supply pump", model=panel},
	witness = {x=-126, h=-20, y=-25, room=10, facing=90, npc=true},
	sump = {x=-103, h=-20, y=-93, room=14, facing=75, label="Sump controls and salvage roster", model=terminal},
	guard = {x=-81, h=-20, y=-110, room=15, facing=300, label="Bonded store - guard channel", model=terminal},
	cargo = {x=-91, h=-20, y=-115, room=15, facing=15, label="Blue Wake - bonded shipment", model=crate}
}
local function room(at) return at.room and mine + at.room or 0 end
local function slot(name) return case .. ":site:" .. name end
local function placed(o, cell)
	return o and SceneObject(o):getZoneName() == "hutta" and SceneObject(o):getParentID() == cell
end
local function spawn(name, at)
	local cell = room(at)
	if cell ~= 0 then
		local c, b = getSceneObject(cell), getSceneObject(mine)
		if not c or not b or not SceneObject(c):isCellObject() or not SceneObject(b):isBuildingObject()
			or not placed(c, mine) or SceneObject(b):getZoneName() ~= "hutta" then return false end
	end
	local old = readData(slot(name))
	if old ~= 0 and placed(getSceneObject(old), cell) then return true end
	local h, a = at.h or getWorldFloor(at.x, at.y, "hutta"), at.facing or 0
	if not h then return false end
	local obj
	if at.npc then
		obj = spawnMobile("hutta", "bilbousa_spice_" .. name, 0, at.x, h, at.y, a, cell)
	else
		obj = spawnSceneObject("hutta", "object/" .. at.model .. ".iff", at.x, h, at.y, cell, math.rad(a))
	end
	if not placed(obj, cell) then
		if obj then SceneObject(obj):destroyObjectFromWorld() end
		return false
	end
	if at.npc then AiAgent(obj):addObjectFlag(AI_STATIC)
	elseif at.label then
		SceneObject(obj):setCustomObjectName(at.label)
		SceneObject(obj):setObjectMenuComponent("BilbousaSpiceMenu")
	end
	writeData(slot(name), id(obj))
	return true
end
function BilbousaPriceOfSpice:start()
	if not isZoneEnabled("hutta") then return end
	local missing = false
	for name, at in pairs(sites) do
		if not spawn(name, at) then missing = true end
	end
	if missing then createEvent(60000, case, "start", nil, "") end
end

local function near(p, obj, cell)
	if not p or not obj or not SceneObject(p):isPlayerCreature() then return false end
	local a = CreatureObject(p)
	return a:getPlayerObject() and not a:isDead() and not a:isIncapacitated() and not a:isInCombat()
		and placed(p, cell) and placed(obj, cell) and SceneObject(p):getDistanceTo3d(obj) <= 6
end

-- Story teams and post-story salvage crews never share credit. Salvage is
-- opt-in per player and uses separate state so the journal stays complete.
local fights = {
	sump = {next="guard", roles={"brood","skitter","skitter"}, points={{-111,-96},{-108,-94},{-110,-91}}},
	guard = {next="cargo", roles={"captain","collector","gunner"}, points={{-87,-115},{-84,-117},{-93,-112}}}
}
local function ticket(owner) return case .. ":fight:" .. owner end
local function battle(token) return case .. ":battle:" .. token .. ":" end
local function target(n) return case .. ":target:" .. n end
local function online(owner)
	local p = getSceneObject(owner)
	local ghost = p and SceneObject(p):isPlayerCreature() and CreatureObject(p):getPlayerObject()
	if ghost and PlayerObject(ghost):isOnline() then return p end
end
local function enemy(n)
	local o = getSceneObject(n)
	if o and SceneObject(o):isAiAgent() and AiAgent(o):getCreatureTemplateName():match("^bilbousa_spice_") then return o end
end
local function release(k)
	for i = 1, readData(k .. "size") do
		local n = readData(k .. "mob" .. i)
		local npc = enemy(n)
		if npc and readData(target(n)) == 1 then SceneObject(npc):destroyObjectFromWorld() end
		deleteData(target(n))
		deleteData(k .. "mob" .. i)
	end
	for i = 1, readData(k .. "count") do
		local t = ticket(readData(k .. "player" .. i))
		if readData(t) == readData(k .. "token") then deleteData(t) end
		deleteData(k .. "player" .. i)
	end
	for _, field in ipairs({"size","count","token","expires","salvage"}) do deleteData(k .. field) end
end
function BilbousaPriceOfSpice:targetDown(victim, attacker)
	if victim and attacker and readData(target(id(victim))) == 1 then writeData(target(id(victim)), 2) end
	return 1
end

local function cleared(p) return BilbousaPriceOfSpice:getCase(p) ~= nil end
local function available(p) return getTimestamp() >= (tonumber(get(p, "nextRun")) or 0) end
local function present(p, name, salvage)
	if not p or not placed(p, room(sites[name])) or CreatureObject(p):isDead() then return false end
	if salvage then return cleared(p) and available(p) and get(p, "run") == name end
	return stage(p) == name
end

local function engage(p, name, salvage)
	local spec, at = fights[name], sites[name]
	local players, mobs = {p}, {}
	local actor = CreatureObject(p)
	if actor:isGrouped() then
		for i = 0, actor:getGroupSize() - 1 do
			local m = actor:getGroupMember(i)
			if m and SceneObject(m):isPlayerCreature() and id(m) ~= id(p) and online(id(m))
				and readData(ticket(id(m))) == 0 and present(m, name, salvage)
				and not CreatureObject(m):isIncapacitated() and not CreatureObject(m):isInCombat() then
				table.insert(players, m)
			end
		end
	end
	local token, k
	local size = (salvage or #players > 2) and 3 or 2
	for i = 1, size do
		local pt = spec.points[i]
		local npc = spawnMobile("hutta", "bilbousa_spice_" .. spec.roles[i], 0, pt[1], at.h, pt[2], 60, room(at))
		if not placed(npc, room(at)) then
			if npc then SceneObject(npc):destroyObjectFromWorld() end
			if k then release(k) end
			tell(p, "No answer on the channel. Try the controls again.")
			return
		end
		if not token then
			token = id(npc)
			k = battle(token)
			writeData(k .. "token", token)
		end
		mobs[i] = npc
		writeData(k .. "mob" .. i, id(npc))
		writeData(k .. "size", i)
		writeData(target(id(npc)), 1)
		createObserver(OBJECTDESTRUCTION, case, "targetDown", npc)
	end
	for i, member in ipairs(players) do
		writeData(k .. "player" .. i, id(member))
		writeData(ticket(id(member)), token)
		tell(member, "Defeat the defenders within ten minutes. Stay in this room for credit.")
	end
	writeData(k .. "count", #players)
	writeData(k .. "salvage", salvage and 1 or 0)
	writeData(k .. "expires", getTimestamp() + 600)
	createEvent(3000, case, "checkBattle", nil, name .. ":" .. token)
	for i, npc in ipairs(mobs) do AiAgent(npc):setDefender(players[(i-1) % #players + 1]) end
end

local function victory(p, name, salvage)
	if not salvage then
		advance(p, fights[name].next)
	elseif name == "sump" then
		put(p, "run", "guard")
		tell(p, "Sump cleared. Head east to the junction, then south to the bonded store. Open the guard channel for the second fight.")
	else
		put(p, "nextRun", tostring(getTimestamp() + 3600))
		put(p, "run", "")
		CreatureObject(p):addBankCredits(2400, true)
		tell(p, "Salvage paid. 2,400 credits deposited. The next crew can sign on at the sump in one hour.")
	end
end
function BilbousaPriceOfSpice:checkBattle(_, args)
	local name, token = args:match("^(%a+):(%d+)$")
	if not fights[name] then return end
	local k = battle(token)
	if readData(k .. "token") ~= tonumber(token) then return end
	local salvage = readData(k .. "salvage") == 1
	local failed, won, pending = getTimestamp() >= readData(k .. "expires"), true, false
	for i = 1, readData(k .. "size") do
		local n = readData(k .. "mob" .. i)
		if readData(target(n)) ~= 2 then
			won = false
			local npc = enemy(n)
			if not npc or CreatureObject(npc):isDead() or not placed(npc, room(sites[name])) then failed = true end
		end
	end
	for i = 1, readData(k .. "count") do
		local owner = readData(k .. "player" .. i)
		if readData(ticket(owner)) == tonumber(token) then
			local p = online(owner)
			if failed or not present(p, name, salvage) then
				deleteData(ticket(owner))
				if p then tell(p, "The crew lost contact. Retry at this room's controls.") end
			elseif won and not CreatureObject(p):isIncapacitated() then
				deleteData(ticket(owner))
				victory(p, name, salvage)
			else pending = true end
		end
	end
	if pending then createEvent(3000, case, "checkBattle", nil, args) else release(k) end
end

-- Rebuild on selection. A stale radial from another stage or another
-- character cannot exercise a profession, evidence or group option.
local function options(item, p)
	local list = {}
	if not p or not item or readData(ticket(id(p))) ~= 0 then return list end
	local name, state = nil, stage(p)
	for field, at in pairs(sites) do
		if at.label and readData(slot(field)) == id(item) and near(p, item, room(at)) then name = field break end
	end
	if not name then return list end
	local function add(n, label, text, nextStage, field, value)
		table.insert(list, {n, label, text, nextStage, field, value})
	end
	if cleared(p) and fights[name] then
		local run = get(p, "run")
		if run == "" and name == "sump" then
			if available(p) then
				add(50, "Sign on for a two-room salvage run", "Signed on. Each veteran must sign here. Use the controls again to begin the group fight.", nil, "run", "sump")
			else add(51, "Check salvage roster", "The crew is still unloading. Wait one hour from your last salvage payment.") end
		elseif run == name and available(p) then
			add(52, "Start salvage fight with signed crew", nil, "battle", name, true)
		end
	elseif name ~= state then return list
	elseif name == "seals" then
		add(20, "Stamp a replacement freight seal", "The press stamps three drivers' names on one slip. Their return cargo is listed as empty water cans.", "toll", "seal", "freight")
		local owner = trade(p)
		if stamps[owner] then add(21, stamps[owner][1], stamps[owner][2], "toll", "seal", owner) end
		if master(p) then add(22, "Master Smuggler - cut a second impression", "You keep a private copy of the water concession number and stamp the original in the drivers' names.", "toll", "seal", "copy") end
	elseif name == "wreck" then
		add(23, "Replay the collision alarm", "Three engines stopped before the first crash. The last voice says, 'Anybody else taste metal? We only filled up at the tender.'", "water")
	elseif name == "water" then
		add(24, "Test the sealed reserve alone", "Clean water. The reserve seal has never been broken. Try the tap the drivers used.")
		add(25, "Compare the tap with the reserve", "Blue crystals coat the drinking valve. The reserve is clean. The tender drew from the mine's BLUE RETURN. The supply tag reads INTAKE THREE.", "intake")
	elseif name == "intake" then
		add(26, "Trace the clear supply", "Clean up to the junction. The tender filled from a different pipe. Look for return line three.")
		add(27, "Trace blue return three", "A hose runs from the spice washer into the water main. The same water goes to the settlement. The pump at receiving is still running.", "pump", "entry", "manual")
		local ending, _, _, archive = city(p)
		local record = access[ending]
		if record then
			local note = archive == "shutdown" and " The old archive is dark. The local pump log survived." or " The active line is still feeding the settlement."
			add(28, record[1], record[2] .. note, "pump", "entry", ending)
		end
	elseif name == "pump" then
		add(29, "Cut supply and sound the settlement alarm", "The settlement closes its cisterns in time. Iri Vale answers on the emergency line from the northwest side of processing.", "witness", "pump", "alarm")
		add(30, "Cut supply and save the pressure", "The discharge stops. Water pressure can now flush the sump. A driver called Iri Vale is hiding off the northwest corner of processing.", "witness", "pump", "pressure")
	elseif name == "sump" then
		add(31, "Disturb the brood - group combat", nil, "battle", name, false)
		if get(p, "pump") == "pressure" then
			add(32, "Flush the sump with stored pressure", "The flood carries the brood away from the gate. Two captains are arguing over the shipment next door.", "guard")
		else
			add(33, "Play the driver's engine recording", "The spiders chase the engine noise down the waste chute. You hear two captains arguing over the same load.", "guard")
		end
	elseif name == "guard" then
		add(34, "Force the lock - group combat", nil, "battle", name, false)
		add(35, "Offer to divide the shipment evenly", "Both captains refuse. Each has a signed guarantee for the entire load. Let them compare notes.")
		add(36, "Cross-connect both captains' contracts", "The pirate captain and the cartel collector hear each other's guarantees. They leave together to find the broker.", "cargo")
		if master(p) then add(37, "Master Smuggler - spoof a customs recall", "Both crews race for the airlock to save their ships. The bonded shipment is yours.", "cargo") end
	elseif name == "cargo" then
		add(38, "Lift the dry tins and copy the contract", "Zelbo owns the bottled water concession. He paid both crews to ruin the wells, then blamed the dead drivers. You secure the Blue Wake and the signed contract.", "cut")
	end
	return list
end

BilbousaSpiceMenu = {}
function BilbousaSpiceMenu:fillObjectMenuResponse(item, menu, p)
	for _, opt in ipairs(options(item, p)) do LuaObjectMenuResponse(menu):addRadialMenuItem(opt[1], 3, opt[2]) end
end
function BilbousaSpiceMenu:handleObjectMenuSelect(item, p, selection)
	for _, opt in ipairs(options(item, p)) do
		if opt[1] == selection then
			if opt[4] == "battle" then engage(p, opt[5], opt[6])
			else
				tell(p, opt[3])
				if opt[5] then put(p, opt[5], opt[6]) end
				if opt[4] then advance(p, opt[4]) end
			end
			break
		end
	end
	return 0
end

local function jointClaim(p)
	return get(p, "pump") == "alarm" and (get(p, "permit") == "public" or get(p, "permit") == "escrow")
end
local function premium(p)
	local amount = 0
	if get(p, "permit") == "escrow" then amount = amount + 300 end
	if access[get(p, "entry")] then amount = amount + 500 end
	return amount
end

local function meeting(p, npc)
	if not npc or not SceneObject(npc):isAiAgent() or CreatureObject(npc):isDead() or CreatureObject(npc):isInCombat() then return end
	local role = AiAgent(npc):getCreatureTemplateName()
	local state = stage(p)
	if role == "bilbousa_courier" and readData("BilbousaStreetLife:spice:1") == id(npc) and near(p, npc, 0) then
		if state == "" then return "offer" end
		if state == "cut" then return jointClaim(p) and "deed" or "cut" end
		if goals[state] then return "working" end
		if cleared(p) then return "after" end
	elseif role == "bilbousa_clerk" and readData("BilbousaStreetLife:tolls:3") == id(npc) and near(p, npc, 0) and state == "toll" then
		local seal = get(p, "seal")
		if stamps[seal] or seal == "copy" then return "bond" end
		return "toll"
	elseif role == "bilbousa_spice_vendor" and readData(slot("vendor")) == id(npc) and near(p, npc, 0) then
		return state == "tea" and "tea" or "idle_vendor"
	elseif role == "bilbousa_spice_witness" and readData(slot("witness")) == id(npc) and near(p, npc, room(sites.witness)) then
		return state == "witness" and "witness" or "idle_witness"
	end
end

BilbousaSpiceHandler = conv_handler:new {}
function BilbousaSpiceHandler:topic(p, npc)
	if stage(p) ~= "toll" then return end
	local page = meeting(p, npc)
	if page == "toll" or page == "bond" then return "sp_" .. page end
end
function BilbousaSpiceHandler:getInitialScreen(p, npc, template)
	return LuaConversationTemplate(template):getScreen("sp_" .. (meeting(p, npc) or "away"))
end
local function personal(screen, text)
	local copy = LuaConversationScreen(screen):cloneScreen()
	LuaConversationScreen(copy):setCustomDialogText(text)
	return copy
end
local introductions = {
	network = "Vessa said you gave every captain a vote. Three of them just missed roll call.",
	independent = "Your distribution codes just turned up on a route you never opened.",
	cartel = "The Hutts who bought your list sent three of those captains into the swamp. None came back."
}
local function reply(p, page)
	if page == "offer" then
		local lead = introductions[trade(p)]
		if lead then return lead .. " Take this tin to Tova Rel in the bazaar. Say it's for the night shift. Don't let her put the kettle on." end
	elseif page == "tea" then
		local _, _, rell = trade(p)
		if rell == "cover" then return "Rell sent a warning under the name you saved. My brother's convoy never arrived. There's blue grit in his tea tin. Get me a new freight seal before Zelbo auctions off the wreck." end
	elseif page == "witness" then
		local ending, _, _, _, districts = city(p)
		if ending then
			local port = districts.port
			local lead = (port == "saved" or port == "allies") and "Rissa kept the port open. That's how I got word out." or "Nobody at the port took my call. I got a message out in a tea tin."
			return lead .. " I was the relief driver. I saw them hook the washer to our tanks. Two gangs have the rest of the spice."
		end
	elseif page == "working" then return goals[stage(p)][4]
	elseif page == "cut" or page == "deed" then
		local offer = page == "deed" and "The families filed in time. They can take the concession." or "No joint claim. The families needed a public filing and an early warning."
		local bonus = premium(p)
		local extra = bonus > 0 and (" Add " .. bonus .. " credits to any offer for the evidence.") or ""
		return "Zelbo paid both gangs. He wanted every thirsty soul buying his bottled water. " .. offer .. extra
	elseif page == "after" then
		local ending = BilbousaPriceOfSpice:getCase(p)
		if get(p, "run") == "guard" then return outcomes[ending][3] .. " Your crew has cleared the sump. Finish at the bonded store." end
		return outcomes[ending][3] .. " Ask me about the salvage crew."
	end
end

function BilbousaSpiceHandler:runScreenHandlers(template, p, npc, selected, screen)
	if not screen then return end
	local function show(name) return LuaConversationTemplate(template):getScreen("sp_" .. name) end
	local page = meeting(p, npc)
	local action = LuaConversationScreen(screen):getScreenID():match("^sp_(.+)$")
	if not action or not page then return show("away") end
	if action == page then
		local line = reply(p, page)
		return line and personal(screen, line) or screen
	end
	if action == "later" then return screen end
	if page == "after" and action == "salvage" then
		if not available(p) then return personal(screen, "The last haul is still unloading. The next crew leaves one hour after you got paid.") end
		if get(p, "run") == "guard" then
			return personal(screen, "You're already signed on. From the sump, go east to the junction and south into the bonded store. Use the guard channel there. Your share is 2,400 credits.")
		end
		return screen
	end
	if page == "offer" and action == "accept" then advance(p, "tea")
	elseif page == "tea" and action == "ticket" then advance(p, "seals")
	elseif (page == "toll" or page == "bond") and
		(action == "public" or action == "private" or (page == "bond" and action == "escrow")) then
		put(p, "permit", action)
		advance(p, "wreck")
	elseif page == "witness" and action == "engine" then advance(p, "sump")
	elseif (page == "cut" or page == "deed") and outcomes[action] then
		if action == "compact" and not jointClaim(p) then return show("away") end
		local amount = outcomes[action][1] + premium(p)
		advance(p, "done_" .. action)
		CreatureObject(p):addBankCredits(amount, true)
		tell(p, title .. " complete. " .. amount .. " credits deposited. Return to the sump for group salvage runs.")
	elseif page == "working" or page == "cut" or page == "deed" then
		if action == "manage" then return screen end
		if action == "mark" then
			sync(p, stage(p), false)
			mark(p, stage(p))
		elseif action == "withdraw" and readData(ticket(id(p))) == 0 then
			clearScreenPlayData(p, case)
			Journal.abort(p, key, true)
			Journal.clearWaypoint(p, key)
		else return show("away") end
	else return show("away") end
	return screen
end
