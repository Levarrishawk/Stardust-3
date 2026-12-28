local Journal = require("managers.quest.journal")
local title, case = "Wanted: Dead, Alive or Otherwise", "BilbousaWanted"
local key = "quest/bilbousa_wanted_dead_alive_or_otherwise"
local reward = "object/tangible/quest/bounty_hunter_2_datapad.iff"
BilbousaWanted = ScreenPlay:new {numberOfActs=1, screenplayName=case}
registerScreenPlay("BilbousaWanted", true)

-- Twelve objectives, then one mutually exclusive ending. These names
-- and their order are also the client journal's saved task bits.
local journalRows = {
	"deaths", "brace", "kell", "dispatch", "impostor", "wake", "widow", "imprint",
	"doctor", "trail", "broker", "ruling", "done_open", "done_seal", "done_sell", "done_shelter"
}
local description = "A murderer has three certified deaths and a fourth victim. Help Guild examiner Nera Vos and hunter Venn track the people selling second lives in Bilbousa. Every profession can take the case."
local summary = "You traced three death notices to one broker and decided who could see his register. Nera Vos at the Bounty Hunter's Guild keeps a copy of your verdict."
local goals = {
	deaths = {"The Walking Dead", -629, 1464, "Inside Bilbousa's cloning center, cross the foyer to insurance. Compare Bren Hask's three certificates at the death index. Find the one number no new name can change."},
	brace = {"The Man With a Limp", -629, 1464, "Enter the recovery ward off the cloning center foyer. Use the brace return cabinet at the east end of the row against the south wall. Hask's file lists a right brace. Venn saw the man favor his left leg."},
	kell = {"Borrowed Footsteps", -628, 1503, "Find Kell beside the freight generators north of the cloning center. He wore the left brace. Ask how a dockhand's name ended up on a murderer's warrant."},
	dispatch = {"The False Hunter", -943, 1562, "Check Venn's collection times at the warrant comparator just inside the Bounty Hunter's Guild. A false hunter used her serial to collect three times."},
	impostor = {"Two Hunters, One Badge", -916, 1572, "Confront the supposed deputy by the dispatch relay east of the Guild entrance. Listen to Venn's live call and ask how he signed for three bodies in different ports at the same time."},
	wake = {"The Widow", -869, 1675, "Read the memorial register on the hotel approach. The hired assassin Sira Noll is attending her own funeral under a borrowed name. Look for someone who signed before the invitation went out."},
	widow = {"Paying Her Respects", -865, 1682, "Inside the hotel turn left off the lantern atrium into the cafe. Find the Quiet Mourner beside the urn and candles at the rear. Offer her protection or call in a Guild escort."},
	imprint = {"The Surgeon", -629, 1464, "Take either side ramp to the lower cloning vault. Compare the three scans at the imprint reader. Find the feature Hask carried through all three changes of identity."},
	doctor = {"First, Do No Harm", -629, 1464, "Speak to Dr. Ardo in the lower cloning vault. Decide whether to copy every patient name or take only the transactions. The broker sold some names to murderers and others to people in hiding."},
	trail = {"The Broker", -1100, 1270, "Use the dead drop southwest of Bilbousa. Follow the payment courier west on foot, keeping 8 to 55 meters behind. If spotted, return to the drop. Master Bounty Hunters can trace the transmission instead."},
	broker = {"One More Death", -1210, 1270, "Confront the broker at the swamp exchange. Use the same scar on three files to demand a live arrest, or fight Bren Hask. Stay on foot near the exchange during combat."},
	ruling = {"Dead, Alive or Otherwise", -943, 1562, "Return to Nera Vos just inside the Bounty Hunter's Guild. Bring one free inventory slot for your case recorder. Decide who receives the broker's register."}
}
local outcomes = {
	open = {8600, "A Matter of Public Record", "You gave the register to the Guild for public hearings. The false warrants were struck down. Every name in the copy you took can now be read in court."},
	seal = {7400, "Closed Hearing", "You sealed the register and filed the murder warrants. The families received the truth about Hask, but the buyers behind the false claims escaped scrutiny."},
	sell = {10600, "Another Name for Sale", "You sold the register to the dispatch office. Its clerks paid well for a chance to remove their own names. A new blank certificate arrived the next morning."},
	shelter = {9400, "The Living Witnesses", "Kell and Sira testified under protection. The payment trail convicted the broker without exposing any of the surgeon's other patients. Venn tore up the last false warrant."}
}
local rows = {}
for i, name in ipairs(journalRows) do rows[name] = i - 1 end
local function get(p, field) return readScreenPlayData(p, case, field) or "" end
local function put(p, field, value) writeScreenPlayData(p, case, field, value) end
local function tell(p, text) CreatureObject(p):sendSystemMessage(text) end
local function id(o) return SceneObject(o):getObjectID() end
local function stage(p) return get(p, "stage") end
local function master(p) return CreatureObject(p):hasEffectiveSkill("combat_bountyhunter_master") end
function BilbousaWanted:getCase(p)
	local ending = stage(p):match("^done_(%a+)$")
	if outcomes[ending] then
		return ending, get(p, "kell"), get(p, "widow"), get(p, "patients"), get(p, "hask")
	end
end

-- Read the original story verdicts without requiring a souvenir, current
-- mastery or an active journal. The chosen evidence stays with this case.
local function refund(p)
	if BilbousaCityStories then return BilbousaCityStories:getCase(p, "refund") end
end
local function blacklist(p)
	if BilbousaBlackList then return BilbousaBlackList:getCase(p) end
end
local invoices = {
	erase = {"Follow Olo's anonymous correction", "Olo kept a carbon without Kell's name. The left brace was returned after the declared death. The carbon points to a dock locker."},
	report = {"Reopen Kell's live warrant", "Your report put the warrant back in circulation. A second hunter tried to collect before Kell's left brace even came off."},
	resell = {"Trace the resold certificate", "The buyer put a new patient's name on Olo's old bill. The left brace still carries Kell's dock locker number."}
}
local files = {
	guild = {"Request Zirta's sealed dispatch audit", "Zirta opens the sealed office records. Three different ports accepted Venn's serial in the same minute."},
	sealed = {"Use the financier's protected copy", "Your private copy ties the three fees to the same buyer. Venn's serial was active in three ports at once."},
	blackmail = {"Call in the dispatch clerk's debt", "The clerk remembers paying for your silence. He admits stamping three claims at once using Venn's number."},
	hunters = {"Compare the surviving hunters' copies", "Kessk and Venn line up their copies. Three bodies in three ports, all signed for by Venn at the same instant."}
}

local function sync(p, state, notify)
	local n = rows[state]
	if not n or Journal.done(p, key) then return end
	if not Journal.active(p, key) and not Journal.begin(p, key, notify and n == 0) then return end
	local finished = not goals[state]
	for i = 0, #journalRows - 1 do
		if i < math.min(n, rows.ruling + 1) or (finished and i == n) then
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
function BilbousaWanted:playerLoggedIn(p)
	if p and CreatureObject(p):getPlayerObject() then sync(p, stage(p), false) end
end


-- Interior coordinates are local. Only the quest's own actors and props
-- are spawned here. Venn stays with the street patrol and calls in.
local buildings = {[390000048]=390000035, [390000068]=390000066, [390000071]=390000066,
	[390000070]=390000066, [390000079]=390000074}
local reader = "tangible/furniture/all/frn_all_data_terminal_free_s1"
local cabinet = "tangible/furniture/all/frn_all_toolchest_med_s01"
local candle = "tangible/furniture/all/frn_all_light_lamp_candlestick_free_s01"
local sites = {
	examiner = {npc=true, cell=390000048, x=-3, h=4.2, y=22, facing=100},
	deaths = {label="Cloning insurance - death index", model=reader, cell=390000068, x=8.2, h=-0.05, y=6.4, facing=270},
	brace = {label="Recovery ward - brace returns", model=cabinet, cell=390000071, x=-17.3, h=-0.05, y=8.7, facing=0},
	kell = {npc=true, x=-628, y=1503, facing=-65},
	dispatch = {label="Guild warrant comparator", model=reader, cell=390000048, x=4.3, h=4.2, y=22.5, facing=270},
	impostor = {npc=true, x=-916, y=1572, facing=-65},
	wake = {label="Sira Noll - memorial register", model=reader, x=-869, y=1675, facing=135},
	urn = {decor=true, label="In memory of Sira Noll", model="tangible/furniture/tatooine/frn_tato_vase_style_01", cell=390000079, x=14, h=1.3, y=-14},
	votiveLeft = {decor=true, label="Memorial candles", model=candle, cell=390000079, x=13.1, h=1.3, y=-14},
	votiveRight = {decor=true, label="Memorial candles", model=candle, cell=390000079, x=14.9, h=1.3, y=-14},
	widow = {npc=true, cell=390000079, x=15.7, h=1.3, y=-12, facing=-140},
	imprint = {label="Vault - imprint reader", model=reader, cell=390000070, x=-7.1, h=-4.79, y=-5.5, facing=90},
	doctor = {npc=true, cell=390000070, x=3, h=-4.79, y=-5.5, facing=302},
	trail = {label="Unclaimed property - payment drop", model=cabinet, x=-1100, y=1270, facing=45},
	broker = {npc=true, x=-1210, y=1270, facing=90}
}
local function room(at) return at.cell or 0 end
local function slot(name) return case .. ":site:" .. name end
local function placed(o, cell)
	return o and SceneObject(o):getZoneName() == "hutta" and SceneObject(o):getParentID() == cell
end
local function spawn(name, at)
	local cell = room(at)
	if cell ~= 0 then
		local c, b = getSceneObject(cell), getSceneObject(buildings[cell])
		if not c or not b or not SceneObject(c):isCellObject() or not SceneObject(b):isBuildingObject()
			or not placed(c, buildings[cell]) or SceneObject(b):getZoneName() ~= "hutta" then return false end
	end
	local old = readData(slot(name))
	if old ~= 0 and placed(getSceneObject(old), cell) then return true end
	local h, a = at.h or getWorldFloor(at.x, at.y, "hutta"), at.facing or 0
	if not h then return false end
	local obj
	if at.npc then
		obj = spawnMobile("hutta", "bilbousa_wanted_" .. name, 0, at.x, h, at.y, a, cell)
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
		if not at.decor then SceneObject(obj):setObjectMenuComponent("BilbousaWantedMenu") end
	end
	writeData(slot(name), id(obj))
	return true
end
function BilbousaWanted:start()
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


-- At most one active target per investigator. Timers include the exact
-- spawn ID so an old callback cannot close a replacement encounter.
local function field(owner) return case .. ":field:" .. owner end
local function down(n) return case .. ":down:" .. n end
local function live(n, role)
	local npc = n ~= 0 and getSceneObject(n)
	if npc and SceneObject(npc):isAiAgent() and AiAgent(npc):getCreatureTemplateName() == "bilbousa_wanted_" .. role then return npc end
end
local function clear(owner)
	local n = readData(field(owner))
	if n == 0 then return end
	local npc = live(n, "runner") or live(n, "hask")
	if npc and not CreatureObject(npc):isDead() then SceneObject(npc):destroyObjectFromWorld() end
	deleteData(field(owner))
	deleteData(down(n))
end
local function active(owner, state)
	local p = getSceneObject(owner)
	if not p or not SceneObject(p):isPlayerCreature() or not placed(p, 0) or stage(p) ~= state then return end
	local a = CreatureObject(p)
	local ghost = a:getPlayerObject()
	if ghost and PlayerObject(ghost):isOnline() and not a:isDead() and not a:isIncapacitated() and not a:isRidingMount() then return p end
end
local function sendWest(npc, x)
	local h = getWorldFloor(x, 1270, "hutta")
	if not h then return end
	local ai = AiAgent(npc)
	ai:clearPatrolPoints()
	ai:clearCurrentPath()
	ai:setMovementState(AI_PATROLLING)
	ai:setNextPosition(x, h, 1270, 0)
	ai:executeBehavior()
end
local function launch(p, role, x)
	if CreatureObject(p):isRidingMount() or readData(field(id(p))) ~= 0 then return end
	local h = getWorldFloor(x, 1270, "hutta")
	local npc = h and spawnMobile("hutta", "bilbousa_wanted_" .. role, 0, x, h, 1270, 90, 0)
	if not placed(npc, 0) then
		if npc then SceneObject(npc):destroyObjectFromWorld() end
		return
	end
	writeData(field(id(p)), id(npc))
	return npc
end
local function follow(p)
	local runner = launch(p, "runner", -1118)
	if not runner then tell(p, "Try the payment drop again on foot.") return end
	sendWest(runner, -1148)
	tell(p, "Follow the payment courier west. Stay on foot, 8 to 55 meters behind him.")
	createEvent(2000, case, "watch", nil, id(p) .. ":" .. id(runner) .. ":" .. getTimestamp() .. ":-1118:0:-1148")
end
function BilbousaWanted:watch(_, args)
	local owner, n, start, prev, idle, goal = args:match("^(%d+):(%d+):(%d+):(-?%d+):(%d+):(-?%d+)$")
	if not owner or readData(field(owner)) ~= tonumber(n) then return end
	local p, npc = active(tonumber(owner), "trail"), live(tonumber(n), "runner")
	if not p then clear(owner) return end
	if not placed(npc, 0) or CreatureObject(npc):isDead() or SceneObject(p):getDistanceTo3d(npc) > 55
		or SceneObject(p):getWorldPositionX() - SceneObject(npc):getWorldPositionX() < 8 then
		clear(owner)
		tell(p, "The courier broke contact. Return to the payment drop to try again.")
		return
	end
	local x = math.floor(SceneObject(npc):getWorldPositionX())
	idle = x < tonumber(prev) and 0 or tonumber(idle) + 1
	-- A stalled patrol still transmits its collection receipt.
	if x <= -1194 or idle >= 10 or getTimestamp() - tonumber(start) >= 120 then
		clear(owner)
		tell(p, "The courier checks in. 'Three deaths paid, one outstanding.' Venn triangulates the broker's reply just west of the drop.")
		advance(p, "broker")
		return
	end
	goal = tonumber(goal)
	if x <= goal + 4 then
		goal = math.max(-1199, goal - 30)
		sendWest(npc, goal)
	elseif idle == 4 then sendWest(npc, goal) end
	createEvent(2000, case, "watch", nil, owner .. ":" .. n .. ":" .. start .. ":" .. x .. ":" .. idle .. ":" .. goal)
end

local function fight(p)
	local hask = launch(p, "hask", -1219)
	if not hask then return false end
	writeData(down(id(hask)), 1)
	createObserver(OBJECTDESTRUCTION, case, "targetDown", hask)
	createEvent(2000, case, "checkFight", nil, id(p) .. ":" .. id(hask) .. ":" .. (getTimestamp() + 600))
	AiAgent(hask):setDefender(p)
	return true
end
function BilbousaWanted:targetDown(victim, attacker)
	if victim and attacker and readData(down(id(victim))) == 1 then writeData(down(id(victim)), 2) end
	return 1
end
function BilbousaWanted:checkFight(_, args)
	local owner, n, deadline = args:match("^(%d+):(%d+):(%d+)$")
	if not owner or readData(field(owner)) ~= tonumber(n) then return end
	local p = active(tonumber(owner), "broker")
	local broker = getSceneObject(readData(slot("broker")))
	local hask = live(tonumber(n), "hask")
	local won = readData(down(n)) == 2
	if not p or not placed(broker, 0) or SceneObject(p):getDistanceTo3d(broker) > 80 or getTimestamp() >= tonumber(deadline)
		or (not won and (not placed(hask, 0) or CreatureObject(hask):isDead())) then
		clear(owner)
		if p then tell(p, "The exchange went cold. Speak to the broker again.") end
	elseif won then
		clear(owner)
		put(p, "hask", "dead")
		tell(p, "Hask is down. Venn takes the broker into custody and hands you his sales register.")
		advance(p, "ruling")
	else createEvent(2000, case, "checkFight", nil, args) end
end

-- The current step, live object and any optional evidence are checked
-- again when a radial is selected, including after a profession change.
local function options(item, p)
	local list = {}
	if not item or not p or readData(field(id(p))) ~= 0 then return list end
	local state = stage(p)
	local at = sites[state]
	if not at or not at.label or id(item) ~= readData(slot(state)) or not near(p, item, room(at)) then return list end
	local function add(n, label, text, nextStep, memory, value)
		table.insert(list, {n, label, text, nextStep, memory, value})
	end
	if state == "deaths" then
		add(20, "Compare the faces", "Three faces. Three names. The fourth victim still had Hask's picture in his hand. Look at the machine stamps.")
		add(21, "Compare the machine stamps", "Three deaths, one patient number, Q-17. A right brace was ordered on the last account. Venn says the man outside favored his left leg.", "brace")
	elseif state == "brace" then
		add(22, "Scan the right brace", "The factory seal is unbroken. Somebody billed the Guild for an injury Hask never had.")
		add(23, "Read the worn left brace", "Kell, dock laborer. His left brace was returned after his death was certified. His work pass puts him north of the cloner.", "kell")
		local old = refund(p)
		if invoices[old] then add(24, invoices[old][1], invoices[old][2], "kell", "invoice", old) end
	elseif state == "dispatch" then
		add(25, "Sort the three claims by collection time", "Venn claimed three bodies in three different ports at 08:16. Her duty log puts her in Bilbousa. Deputy Rusk drew all three fees.", "impostor")
		local old = blacklist(p)
		if files[old] then add(26, files[old][1], files[old][2], "impostor", "file", old) end
		if master(p) then add(27, "Master Bounty Hunter - check the live transponder", "Venn's signal is still moving past the cloner. The duplicate is parked with Rusk by the dispatch relay east of the Guild entrance.", "impostor", "file", "probe") end
	elseif state == "wake" then
		add(28, "Check the last mourner to arrive", "The undertaker signed last, after counting the chairs. Rusk told you to look for someone who knew before the invitations went out.")
		add(29, "Read the first entry under the seal", "The Widow signed eight minutes before Sira Noll was pronounced dead. The ink carries Sira's own thumbprint. A server saw her in the hotel cafe.", "widow")
	elseif state == "imprint" then
		add(30, "Match the three jawlines", "Every face was remade. Sira said the surgeon never got the old burn out of Hask's hand.")
		add(31, "Overlay the three palm scans", "An identical crescent burn on each right palm. Hask bought three lives from Dr. Ardo and sold three deaths to the Guild.", "doctor")
	elseif state == "trail" then
		add(32, "Release the marked payment and follow on foot")
		if master(p) then add(33, "Master Bounty Hunter - triangulate the collection ping", "Your seeker follows the duplicate serial to a broker west of here. Hask's handprint opened his last transmission.", "broker") end
	end
	return list
end
BilbousaWantedMenu = {}
function BilbousaWantedMenu:fillObjectMenuResponse(item, menu, p)
	for _, opt in ipairs(options(item, p)) do LuaObjectMenuResponse(menu):addRadialMenuItem(opt[1], 3, opt[2]) end
end
function BilbousaWantedMenu:handleObjectMenuSelect(item, p, selection)
	for _, opt in ipairs(options(item, p)) do
		if selection == opt[1] then
			if selection == 32 then follow(p)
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

local function protected(p)
	return get(p, "kell") == "cover" and get(p, "widow") == "promise" and get(p, "patients") == "redact"
end
local function evidencePay(p)
	local amount = 0
	if invoices[get(p, "invoice")] then amount = amount + 300 end
	if files[get(p, "file")] or get(p, "file") == "probe" then amount = amount + 400 end
	if get(p, "hask") == "alive" then amount = amount + 500 end
	return amount
end

local function meeting(p, npc)
	if not npc or not SceneObject(npc):isAiAgent() or CreatureObject(npc):isDead() or CreatureObject(npc):isInCombat() then return end
	local role = AiAgent(npc):getCreatureTemplateName():match("^bilbousa_wanted_(%a+)$")
	local at = sites[role]
	if not at or not at.npc or id(npc) ~= readData(slot(role)) or not near(p, npc, room(at)) then return end
	local state = stage(p)
	if role == "examiner" then
		if state == "" then return "offer" end
		if state == "ruling" then return protected(p) and "protected" or "ruling" end
		if goals[state] then return "working" end
		if BilbousaWanted:getCase(p) then return "after" end
	elseif role == state and readData(field(id(p))) == 0 then return role
	else return "idle_" .. role end
end

local function personal(screen, text)
	local copy = LuaConversationScreen(screen):cloneScreen()
	LuaConversationScreen(copy):setCustomDialogText(text)
	return copy
end
local kellLines = {
	erase = "You took my name off Olo's bill. I thought that bought me a clean start. Now a killer's walking around under my name.",
	report = "You put me back on the Guild board. My little ones saw the notice before I did. The man in that picture killed four people. I unload ships.",
	resell = "You sold my death right back to the man who bought it. He sold the name again. The new owner kills people for a living."
}
local function dialogue(p, page)
	if page == "working" then return goals[stage(p)][4] end
	if page == "after" then
		local ending = BilbousaWanted:getCase(p)
		return outcomes[ending][3]
	elseif page == "offer" then
		local old, warning = blacklist(p)
		if old then
			local lead = warning == "warn" and "Venn remembers the warning you sent through Kessk." or "Venn found an old warrant in Sorn's files."
			return lead .. " The same murderer has three certified deaths and just killed a fourth witness. Will you check the death index for Bren Hask?"
		end
	elseif page == "kell" then
		local line = kellLines[refund(p)]
		if line then return line .. " Venn's number is on the receipt. I can prove she never touched it." end
	elseif page == "impostor" then
		local old, warning, pursuit, prisoners = blacklist(p)
		if old then
			local proof = prisoners == "free" and "Both hunters you freed picked Rusk out of a lineup." or "I still have Rusk's voice on Sorn's dispatch line."
			return "Venn cuts in. '" .. proof .. " I'm at the cloner. Ask him how I collected in three ports at once.' Rusk reaches for his badge."
		end
	elseif page == "doctor" then
		local witness = get(p, "widow") == "promise" and "Sira trusted you with that scan." or "Sira gave you the scan before the escort took her."
		return witness .. " Hask bought names. Runaways bought new faces so their owners couldn't find them. Copy only the payments and they stay safe. The full register names everyone."
	elseif page == "ruling" or page == "protected" then
		local lead = get(p, "hask") == "alive" and "Hask is alive in custody." or "For once, Hask's death notice is genuine."
		local result = protected(p) and "Kell and Sira can testify without naming the other patients." or "We have the broker and his register. The joint witness order fell through."
		local extra = evidencePay(p)
		return lead .. " " .. result .. (extra > 0 and (" Add " .. extra .. " credits to any offer for the evidence.") or "")
	end
end

local function settle(p, ending)
	local bag = SceneObject(p):getSlottedObject("inventory")
	if not bag or SceneObject(bag):isContainerFullRecursive() then return false end
	local item = giveItem(bag, reward, -1)
	if not item then return false end
	local result = outcomes[ending]
	local amount = result[1] + evidencePay(p)
	SceneObject(item):setCustomObjectName("Hunter of the Dead - Q-17 - " .. result[2])
	advance(p, "done_" .. ending)
	CreatureObject(p):addBankCredits(amount, true)
	tell(p, title .. " complete. " .. amount .. " credits deposited. Your case recorder contains the Q-17 verdict.")
	return true
end

local decisions = {
	kell = {next="dispatch", field="kell", cover=true, book=true},
	widow = {next="imprint", field="widow", promise=true, detain=true},
	doctor = {next="trail", field="patients", redact=true, seize=true}
}
BilbousaWantedHandler = conv_handler:new {}
function BilbousaWantedHandler:getInitialScreen(p, npc, template)
	return LuaConversationTemplate(template):getScreen(meeting(p, npc) or "away")
end
function BilbousaWantedHandler:runScreenHandlers(template, p, npc, selected, screen)
	if not screen then return end
	local function show(name) return LuaConversationTemplate(template):getScreen(name) end
	local page = meeting(p, npc)
	local action = LuaConversationScreen(screen):getScreenID()
	if not page then return show("away") end
	if page == action then
		local text = dialogue(p, page)
		return text and personal(screen, text) or screen
	end
	if action == "later" then return screen end
	local choice = decisions[page]
	if page == "offer" and action == "accept" then advance(p, "deaths")
	elseif choice and choice[action] == true then
		put(p, choice.field, action)
		advance(p, choice.next)
	elseif page == "impostor" then
		if action == "boots" then return screen end
		if action ~= "clock" then return show("away") end
		advance(p, "wake")
	elseif page == "broker" then
		if action == "face" then return screen end
		if action == "arrest" then
			put(p, "hask", "alive")
			advance(p, "ruling")
		elseif action == "attack" then
			if not fight(p) then return show("retry") end
		else return show("away") end
	elseif (page == "protected" or page == "ruling") and outcomes[action] then
		if action == "shelter" and not protected(p) then return show("away") end
		if not settle(p, action) then return show("full") end
	elseif page == "working" or page == "protected" or page == "ruling" then
		if action == "manage" then return screen end
		if action == "mark" then
			sync(p, stage(p), false)
			mark(p, stage(p))
		elseif action == "withdraw" then
			clear(id(p))
			clearScreenPlayData(p, case)
			Journal.abort(p, key, true)
			Journal.clearWaypoint(p, key)
		else return show("away") end
	else return show("away") end
	return screen
end
