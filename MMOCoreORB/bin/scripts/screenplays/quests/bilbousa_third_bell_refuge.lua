local Journal = require("managers.quest.journal")
local case = "BilbousaThirdBellRefuge"
BilbousaThirdBellRefuge = ScreenPlay:new {numberOfActs=1, screenplayName=case}
registerScreenPlay("BilbousaThirdBellRefuge", true)

-- One-time journals in ferry order. Keep the row IDs stable. Steps are
-- {id, heading, site, directions}, followed by any mutually exclusive receipts.
local order = {"crossing", "medicine", "hands", "chain", "passage", "hold"}
local stories = {
	crossing = {
		key = "quest/bilbousa_refuge_crossing", title = "Two More Bowls", giver = "tev", pay = 3500,
		description = "Marda's boat has room for two more people. Tev Anlo needs their names off the auction books before the night crew changes shifts.",
		summary = "Two workers made the crossing. The ferrymen will take you to Stillwater from the landing west of Bilbousa.",
		steps = {
			{"lien", "Break the paper trail", "lien", "Use the duplicate auction ledger at the south edge of the bazaar. Follow Tev's instructions for your crossing."},
			{"lamp", "Call the night shift", "lamp", "Use the signal lamp northwest of Bilbousa. Dismount and be ready to walk two workers to the landing."},
			{"board", "Get both passengers aboard", "landing", "Walk west to the landing. Stay within 40 m of both workers. Use the skiff winch with both within 12 m. You have five minutes. If separated, retry at the lamp."},
			{"welcome", "Count the bowls", "ola", "Meet Ola Ves by the fire at Stillwater. If you missed the skiff, use the landing winch beside Tev Anlo."}
		},
		endings = {
			{"neighbors", "A place at the table", "Teya and Kas joined Siv and Bran. No names went on the passenger roll."},
			{"amends", "Two seats paid for twice", "You cancelled Kavru's claim and brought Siv and Bran out of the lower works. Your first sale is still on record."}
		}
	},
	medicine = {
		key = "quest/bilbousa_refuge_medicine", title = "What the Water Carries", giver = "vori", pay = 2500,
		description = "Vori's clinic is down to one clean cup. The mill hands have a fever and the only relief shipment is sitting outside Bilbousa's cloner.",
		summary = "You brought back the clinic supplies and restored the drinking water at Stillwater.",
		steps = {
			{"stores", "Collect the sealed case", "stores", "Take the south winch back to Bilbousa. Open the relief chest beside the west wall of the cloning center. Take the medical case with the unbroken seal."},
			{"filter", "Flush the still", "filter", "Use Tev's winch to return. At the clinic still, drain the dirty water before fitting the new filter."},
			{"treat", "Stock the clinic", "vori", "Give the medical case to Vori Deen. Decide whether to keep the spare supplies at the clinic or send them with the ferry."}
		},
		endings = {
			{"clinic", "A bed in reserve", "Vori saved the spare dressings for the night watch."},
			{"boat", "A floating clinic", "The ferrymen can treat passengers on the way in."}
		}
	},
	hands = {
		key = "quest/bilbousa_refuge_hands", title = "The Night Roster", giver = "ola", pay = 2800,
		description = "The refuge needs more than a box of supplies. Find a surgeon who can keep a secret and a mechanic who can keep a lift quiet.",
		summary = "Dr. Neral and Mek agreed to work rotating shifts at Stillwater. Neither put the settlement on a public roster.",
		steps = {
			{"doctor", "Find a relief surgeon", "physician", "Take the skiff back to Bilbousa and speak to Dr. Neral by the medical cases outside the cloner. Tell her where Vori put the spare supplies."},
			{"repair", "Find a lift mechanic", "mechanic", "Speak to Mek Lann beside the hoverlifter in the salvage yard. Bring him the surgeon's proposal for a night shift."},
			{"roster", "Assign the first watch", "ola", "Return by Tev's winch to Ola at the fire. Both volunteers signed. Decide who should lead the first watch."}
		},
		endings = {
			{"doctor", "A surgeon on call", "Neral will open a casualty lane during an evacuation."},
			{"engineer", "A quiet lift", "Mek will rig the west sluice to slow the first patrol."}
		}
	},
	chain = {
		key = "quest/bilbousa_refuge_chain", title = "The Chain Has Ears", giver = "renn", pay = 3200,
		description = "A collar left behind by a runaway still sends a pulse to the slave catchers. Renno has been counting the replies.",
		summary = "You broke the collar network and took a recovery captain's orders back to the watch.",
		steps = {
			{"collar", "Listen to the collar", "collar", "Inspect the broken collar at Renno's watch post. One wire powers the lock and the other carries the beacon."},
			{"relay", "Sabotage the recovery relay", "relay", "At the slave catchers' relay west of camp, cut the beacon or give it a false destination. Leave the collar releases working."},
			{"orders", "Warn the watch", "renn", "Report the intercepted orders to Renno at the north watch. The recovery crew has already set out."}
		},
		endings = {
			{"cut", "Dead air", "The collars are silent. The patrol has lost its scout."},
			{"echo", "A borrowed signal", "The transmitter sends the patrol after an empty barge. Keep that frequency for the sluice."}
		}
	},
	passage = {
		key = "quest/bilbousa_refuge_passage", title = "Freight Without a Fare", giver = "ida", pay = 3000,
		description = "If the watch loses the landing, everyone is trapped. Ida Ro wants to hide a second passage in the salvage yard's ordinary freight traffic.",
		summary = "A covered freight lift now links the salvage yard and Stillwater. Use the yard hoist or the south winch for passage.",
		steps = {
			{"code", "Set the freight signal", "winch", "Use the south winch to copy Ida's three-bell freight code. Take the regular skiff to Bilbousa."},
			{"yard", "Open the covered lift", "yard", "Use the hoist control beside the hoverlifter at the north end of the salvage yard. Send three short bells and ride the empty freight carrier back to Stillwater."},
			{"route", "Confirm the passage", "ida", "Report to Ida Ro beside the south winch. She can keep the route open for later crossings."}
		}, endings = {}
	},
	hold = {
		key = "quest/bilbousa_refuge_hold", title = "Until the Fourth Bell", giver = "renn", pay = 6000,
		description = "Captain Vorn is coming for the workers. Use your contacts to prepare the watch, then stand against his crews or lead them into an empty channel.",
		summary = "The fourth bell sounded at Stillwater. The workers held the landing and the route stayed in their hands.",
		steps = {
			{"call", "Call in a favor", "radio", "Use the radio at the north watch. Your dealings with Seven Suns determine who answers. The boatmen can help if the case is still open."},
			{"defense", "Hold the north bank", "alarm", "At the north bank, confront Vorn in two waves or send a decoy through the sluice. For combat stay on foot within 55 m of the alarm. Signal again if the watch breaks."},
			{"sluice", "Seal the channel", "sluice", "Work the east sluice. If you cut the collar signal, close the quiet gate. If you planted a false echo, flood the empty channel."},
			{"bell", "Ring the fourth bell", "ola", "Tell Ola Ves the bank is clear. Decide whether other boat crews should learn the call or only Marda should hold the route."}
		},
		endings = {
			{"open", "A light among the reeds", "Trusted crews can learn the signal from Marda. New arrivals will find a place at the fire."},
			{"quiet", "One pilot knows", "Marda keeps the landing secret. The workers chose a single trusted route for new arrivals."}
		}
	}
}

local reader = "tangible/furniture/all/frn_all_data_terminal_free_s1"
local console = "tangible/furniture/all/frn_all_technical_console_s02"
local chest = "tangible/furniture/all/frn_all_toolchest_med_s01"
local sites = {
	tev={npc=true, x=-1159, y=1719, angle=-22},
	physician={npc=true, x=-632, y=1440, angle=-60},
	mechanic={npc=true, x=-811, y=1673, angle=223},
	lien={model=reader, x=-775, y=1479, angle=90, label="Auction Office - Duplicate Ledger"},
	lamp={model=reader, x=-1048, y=1751, angle=120, label="Night Shift Signal Lamp"},
	landing={model=reader, x=-1163, y=1725, angle=90, label="River Landing - Skiff Winch"},
	stores={model=chest, x=-630, y=1438, angle=270, label="Relief Shipment - Medical Cases"},
	yard={model=reader, x=-816, y=1673, angle=180, label="Salvage Yard - Freight Hoist"},
	ola={npc=true, x=5315, y=5682, angle=130},
	vori={npc=true, x=5300, y=5683, angle=95},
	renn={npc=true, x=5315, y=5701, angle=165},
	ida={npc=true, x=5322, y=5660, angle=-70},
	cook={npc=true, x=5321, y=5681, angle=-115, mood="happy"},
	porter={npc=true, x=5304, y=5677, angle=-50, mood="npc_standing_drinking"},
	patient={npc=true, x=5301, y=5689, angle=200, mood="worried"},
	seam={npc=true, x=5336, y=5686, angle=-120, mood="calm"},
	loader={npc=true, x=5328, y=5661, angle=-90, mood="neutral"},
	lookout={npc=true, x=5324, y=5704, angle=15, mood="nervous"},
	winch={model=console, x=5317, y=5658, angle=0, label="Stillwater - South Winch"},
	filter={model=console, x=5301, y=5677, angle=65, label="Clinic Still"},
	collar={model=chest, x=5310, y=5700, angle=80, label="Watch Post - Broken Collar"},
	radio={model=reader, x=5320, y=5701, angle=220, label="Watch Post - Shortwave Radio"},
	relay={model=console, x=5238, y=5664, angle=90, label="Recovery Crew - Collar Relay"},
	alarm={model=console, x=5318, y=5760, angle=180, label="North Bank Alarm"},
	sluice={model=console, x=5357, y=5750, angle=250, label="East Sluice"}
}

-- Outdoor camp, no public travel point or minimap city. Keep the central
-- paths between the fire, clinic, winch and watch clear for arrivals.
local scenery = {
	{"corellia/corl_tent_hut_s01", 5292,5684,90},
	{"corellia/corl_tent_med", 5315,5711,180},
	{"corellia/corl_tent_med", 5343,5685,-90},
	{"corellia/corl_tent_small", 5330,5698,225},
	{"corellia/corl_tent_small", 5300,5666,45},
	{"general/camp_tent_s01", 5339,5676,-75},
	{"general/camp_tent_s01", 5336,5670,-50},
	{"general/camp_tent_s01", 5302,5697,120},
	{"general/camp_cot_s01", 5301,5687,0},
	{"general/camp_cot_s01", 5301,5691,0},
	{"general/camp_cot_s01", 5335,5682,0},
	{"general/camp_campfire_logs_smoldering_s01", 5318,5680,0},
	{"general/camp_stool_short_s01", 5316,5680,0},
	{"general/camp_stool_short_s01", 5318,5682,0},
	{"general/camp_stool_short_s01", 5319,5678,0},
	{"general/camp_stool_short_s01", 5336,5684,0},
	{"military/bunker_crate_style_01", 5333,5660,70},
	{"military/bunker_crate_style_01", 5329,5655,25},
	{"military/bunker_crate_style_01", 5296,5674,70},
	{"military/bunker_crate_style_01", 5305,5703,45},
	{"military/bunker_crate_style_01", 5234,5659,30},
	{"general/camp_tent_s01", 5231,5666,110}
}
for i, row in ipairs(scenery) do
	sites["prop" .. i] = {model="static/structure/" .. row[1], x=row[2], y=row[3], angle=row[4]}
end
for i, pt in ipairs({{5312,5661},{5304,5683},{5332,5687},{5323,5697},{5313,5676}}) do
	sites["light" .. i] = {model="tangible/furniture/city/streetlamp_med_green_01", x=pt[1], y=pt[2], angle=180}
end
local skiff = "tangible/tcg/series7/garage_display_vehicles/landspeeder_desert_skiff"
sites.riverBoat = {model=skiff, x=-1167, y=1726, angle=0}
sites.campBoat = {model=skiff, x=5318, y=5648, angle=90}
sites.lifter = {model="static/vehicle/static_hoverlifter", x=-813, y=1676, angle=90}
for i, pt in ipairs({
	{5305,5648,15}, {5298,5653,70}, {5286,5668,20}, {5282,5677,80}, {5281,5687,115},
	{5291,5698,140}, {5300,5712,45}, {5347,5669,30}, {5352,5680,130}, {5350,5693,10},
	{5342,5701,75}, {5335,5710,55}, {5336,5648,10}
}) do
	sites["reeds" .. i] = {model="building/kashyyyk/kash_swamp_reed_s02", x=pt[1], y=pt[2], angle=pt[3]}
end

local function get(p, k) return readScreenPlayData(p, case, k) or "" end
local function put(p, k, v) writeScreenPlayData(p, case, k, tostring(v)) end
local function erase(p, k) deleteScreenPlayData(p, case, k) end
local function number(p, k) return tonumber(get(p, k)) or 0 end
local function oid(obj) return SceneObject(obj):getObjectID() end
local function tell(p, msg) CreatureObject(p):sendSystemMessage(msg) end
local function slot(name) return case .. ":site:" .. name end
local function onHutta(o)
	return o and SceneObject(o):getZoneName() == "hutta" and SceneObject(o):getParentID() == 0
end
local function present(name)
	local id = readData(slot(name))
	return id ~= 0 and onHutta(getSceneObject(id))
end
local function spawn(name, at)
	if present(name) then return true end
	local h = getWorldFloor(at.x, at.y, "hutta")
	if not h then return false end
	local obj
	if at.npc then
		obj = spawnMobile("hutta", "bilbousa_refuge_" .. name, 0, at.x, h, at.y, at.angle, 0)
	else
		obj = spawnSceneObject("hutta", "object/" .. at.model .. ".iff", at.x, h, at.y, 0, math.rad(at.angle))
	end
	if not onHutta(obj) then
		if obj then SceneObject(obj):destroyObjectFromWorld() end
		return false
	end
	if at.label then
		SceneObject(obj):setCustomObjectName(at.label)
		SceneObject(obj):setObjectMenuComponent("BilbousaRefugeMenu")
	elseif at.npc then
		AiAgent(obj):addObjectFlag(AI_STATIC)
		if at.mood then CreatureObject(obj):setMoodString(at.mood) end
	end
	writeData(slot(name), oid(obj))
	return true
end
function BilbousaThirdBellRefuge:start()
	if not isZoneEnabled("hutta") then return end
	local missing = false
	for name, at in pairs(sites) do
		if not spawn(name, at) then missing = true end
	end
	if missing then createEvent(60000, case, "start", nil, "") end
end
local function near(p, obj, name)
	if not p or not obj or not SceneObject(p):isPlayerCreature() or oid(obj) ~= readData(slot(name)) then return false end
	local actor = CreatureObject(p)
	return actor:getPlayerObject() and not actor:isDead() and not actor:isIncapacitated() and not actor:isInCombat()
		and onHutta(p) and onHutta(obj) and SceneObject(p):getDistanceTo3d(obj) <= 6
end

local function bell(p)
	if BilbousaThirdBell then return BilbousaThirdBell:getCase(p) end
end
local function charter(p)
	local ending = BilbousaCurtain and BilbousaCurtain:getCase(p)
	return ending or "pending"
end
-- The settlement predates the finale. Read the actual ending at the radio
-- and remember whose help arrived even if the charter changes later.
local help = {
	pending={"Call Marda's boatmen", "Marda sends a pilot with a basket of spare lamps. We can make the empty sluice look like a landing."},
	free={"Call Seli's mill crew", "Seli sends the mill shift. They block the second launch with a timber boom."},
	thieves={"Ask Rissa for a decoy tug", "Rissa borrows a tug from berth six. Vorn's second launch follows it downstream."},
	guild={"Ask Zirta to impound the launch", "Zirta finds a warrant for the second pilot. Kessk takes him off the water."},
	cartel={"Call in Morru's private favor", "Morru recalls his second crew. 'That is the last time I misplace a boat for you.'"},
	eighth={"Freeze the Seven Suns payroll", "M-77 accepts your signet. The second pilot reads his new balance and goes home."}
}
local function receipt(p, job) return get(p, "done_" .. job) end
function BilbousaThirdBellRefuge:getReceipt(p, job)
	return receipt(p, job)
end
local function nextJob(p)
	for _, job in ipairs(order) do if receipt(p, job) == "" then return job end end
end
local function current(p)
	local job = get(p, "job")
	if job ~= "" and job == nextJob(p) and bell(p) then return stories[job], number(p, "step"), job end
end
local function admitted(p)
	return bell(p) and (receipt(p, "crossing") ~= "" or get(p, "job") == "crossing" and number(p, "step") == 4)
end
local function reason(p)
	local result = bell(p)
	if result == "sold" then return "Kavru's lien on Siv and Bran is in the duplicate ledger. Void it. You took payment for those two once. Bring them out this time." end
	if result == "testify" then return "Siv's testimony gave us a witness number. Use it to protect two more workers. Keep Bran's name off the new roll." end
	return "Siv and Bran kept your secret. Copy the blank line from Marda's roll for Teya and Kas. They'll come out at the lamp."
end
function BilbousaThirdBellRefuge:afterCurtain(p)
	if not bell(p) then return end
	if receipt(p, "hold") ~= "" then tell(p, "Stillwater - Ola has word from the new owners of Seven Suns.")
	elseif get(p, "support") ~= "" then tell(p, "Stillwater - The boatmen are already committed. Ola will have news when you return.")
	elseif receipt(p, "crossing") ~= "" then tell(p, "Stillwater - The watch can now use your Seven Suns contacts at the north bank.")
	else tell(p, "Stillwater - Ask Tev Anlo at Marda's landing (-1159, 1719) who needs a crossing.") end
end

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
local function directions(p, row)
	if row[1] == "lien" then return row[4] .. " " .. reason(p) end
	if row[1] == "sluice" then return row[4] .. (receipt(p, "chain") == "echo" and " You sent the echo." or " You cut the signal.") end
	return row[4]
end
local function mark(p, story, step, notify)
	local row = story.steps[step]
	local at = sites[row[3]]
	local text = directions(p, row)
	Journal.waypoint(p, story.key, "hutta", at.x, 0, at.y, row[2], text)
	if notify then tell(p, row[2] .. ". " .. text) end
end
local function advance(p, step)
	local story = current(p)
	put(p, "step", step)
	sync(p, story, step, nil, true)
	mark(p, story, step, true)
end
sites.ola.hint = "Meet Ola Ves at the fire."
sites.vori.hint = "Visit Vori Deen at the clinic west of the fire."
sites.renn.hint = "Find Renno at the north watch."
sites.ida.hint = "Talk to Ida Ro by the south winch."
sites.tev.hint = "Start with Tev at the landing west of Bilbousa."

local function finish(p, choice)
	local story, step, job = current(p)
	if not story or step ~= #story.steps then return end
	put(p, "done_" .. job, choice)
	erase(p, "job")
	erase(p, "step")
	sync(p, story, 0, choice, true)
	Journal.clearWaypoint(p, story.key)
	CreatureObject(p):addBankCredits(story.pay, true)
	tell(p, story.title .. " complete. " .. story.pay .. " credits deposited.")
	if job == "crossing" then
		tell(p, "Stillwater - Tari needs a Medic or Doctor at the west clinic. Sav needs a Ranger at the north watch. Olee needs a Tailor at the eastern tents.")
	end
	local next = stories[nextJob(p)]
	if next then tell(p, "Stillwater - " .. next.title .. ". " .. sites[next.giver].hint) end
end

-- Only attempt-local IDs live in global data. A restart returns the player
-- to the lamp or the alarm. Old timers cannot destroy a replacement pair.
local function attempt(owner) return case .. ":attempt:" .. owner .. ":" end
local function victim(id) return case .. ":target:" .. id end
local function online(owner)
	local p = getSceneObject(owner)
	local ghost = p and SceneObject(p):isPlayerCreature() and CreatureObject(p):getPlayerObject()
	if ghost and PlayerObject(ghost):isOnline() then return p end
end
local function mobile(id)
	local npc = id ~= 0 and getSceneObject(id)
	if npc and SceneObject(npc):isAiAgent() and AiAgent(npc):getCreatureTemplateName():match("^bilbousa_refuge_") then return npc end
end
local function clear(owner)
	local k = attempt(owner)
	for i = 1, readData(k .. "count") do
		local id = readData(k .. i)
		local npc = mobile(id)
		deleteData(victim(id))
		if npc and not CreatureObject(npc):isDead() then
			if readData(k .. "wave") == 0 then AiAgent(npc):setFollowObject(nil) end
			SceneObject(npc):destroyObjectFromWorld()
		end
		deleteData(k .. i)
	end
	for _, field in ipairs({"count","wave","expires","failed"}) do deleteData(k .. field) end
end
local function onFoot(p)
	local a = CreatureObject(p)
	return onHutta(p) and not a:isDead() and not a:isIncapacitated() and not a:isRidingMount()
end
local function beginAttempt(p, wave)
	if not onFoot(p) then tell(p, "Dismount before giving the signal.") return false end
	local owner = oid(p)
	local k = attempt(owner)
	local roles, points
	if wave == 0 then
		roles = bell(p) == "sold" and {"welder","miner"} or {"packer","sorter"}
		points = {{-1051,1750},{-1051,1753}}
	else
		roles = {wave == 1 and "catcher" or "captain"}
		local helpAtGate = receipt(p, "chain") == "cut" or receipt(p, "hands") == "engineer"
		if (wave == 1 and not helpAtGate) or (wave == 2 and get(p, "support") == "pending") then
			table.insert(roles, "catcher")
		end
		points = {{5310,5768},{5326,5768}}
	end
	writeData(k .. "wave", wave)
	local group = {}
	for i, role in ipairs(roles) do
		local x, y = points[i][1], points[i][2]
		local h = getWorldFloor(x, y, "hutta")
		local npc = h and spawnMobile("hutta", "bilbousa_refuge_" .. role, 0, x, h, y, 180, 0)
		if not onHutta(npc) then
			if npc then SceneObject(npc):destroyObjectFromWorld() end
			clear(owner)
			tell(p, "No answer. Try the signal again.")
			return false
		end
		group[i] = npc
		writeData(k .. i, oid(npc))
		writeData(k .. "count", i)
	end
	writeData(k .. "expires", getTimestamp() + 300)
	for _, npc in ipairs(group) do
		local ai = AiAgent(npc)
		if wave == 0 then
			ai:removeObjectFlag(AI_STATIONARY)
			ai:addObjectFlag(AI_NOAIAGGRO)
			ai:addObjectFlag(AI_ESCORT)
			ai:addObjectFlag(AI_FOLLOW)
			ai:setFollowObject(p)
			ai:setMovementState(AI_FOLLOWING)
			ai:setAITemplate()
		else
			writeData(victim(oid(npc)), owner)
			createObserver(OBJECTDESTRUCTION, case, "raiderDown", npc)
			ai:setDefender(p)
		end
	end
	if wave == 0 then
		tell(p, bell(p) == "sold" and "Bran holds up the cancelled lien. 'I know that signature. Lead the way.'" or "Teya takes Kas by the sleeve. 'Siv said to follow you.'")
		advance(p, 3)
	else
		tell(p, wave == 1 and "The first boat scrapes the bank. Stay within 55 m and stop the catchers." or "Captain Vorn jumps from the second boat. Hold the bank!")
	end
	createEvent(2000, case, "watch", nil, owner .. ":" .. oid(group[1]))
	return true
end
function BilbousaThirdBellRefuge:raiderDown(npc, attacker)
	if not npc then return 1 end
	local id = oid(npc)
	local owner = readData(victim(id))
	if owner == 0 then return 1 end
	local p = online(owner)
	if attacker and SceneObject(attacker):isCreatureObject() and not SceneObject(attacker):isPlayerCreature() then
		attacker = CreatureObject(attacker):getOwner()
	end
	if not p or not attacker or not SceneObject(attacker):isPlayerCreature()
		or (oid(attacker) ~= owner and not CreatureObject(p):isGroupedWith(attacker)) then
		writeData(attempt(owner) .. "failed", 1)
	end
	deleteData(victim(id))
	return 1
end
local function together(p, limit)
	local k = attempt(oid(p))
	if readData(k .. "count") ~= 2 or readData(k .. "wave") ~= 0 or getTimestamp() >= readData(k .. "expires") or not onFoot(p) then return false end
	for i = 1, 2 do
		local npc = mobile(readData(k .. i))
		if not onHutta(npc) or CreatureObject(npc):isDead() or SceneObject(p):getDistanceTo3d(npc) > limit then return false end
	end
	return true
end
local function regroup(p)
	clear(oid(p))
	tell(p, "The passengers went back into hiding. Try the night shift lamp again.")
	advance(p, 2)
end
function BilbousaThirdBellRefuge:watch(_, args)
	local owner, first = args:match("^(%d+):(%d+)$")
	if not owner then return end
	owner = tonumber(owner)
	local k = attempt(owner)
	if readData(k .. 1) ~= tonumber(first) then return end
	local p = online(owner)
	if not p then clear(owner) return end
	local _, step, job = current(p)
	local wave = readData(k .. "wave")
	if wave == 0 and job == "crossing" and step == 3 then
		if not together(p, 40) then regroup(p) return end
	elseif wave > 0 and job == "hold" and step == 2 then
		local o = SceneObject(p)
		local lost = not onFoot(p) or readData(k .. "failed") ~= 0 or getTimestamp() >= readData(k .. "expires")
			or (o:getWorldPositionX() - sites.alarm.x)^2 + (o:getWorldPositionY() - sites.alarm.y)^2 > 55^2
		local won = true
		for i = 1, readData(k .. "count") do
			local id = readData(k .. i)
			if readData(victim(id)) ~= 0 then
				local npc = mobile(id)
				if not onHutta(npc) or CreatureObject(npc):isDead() then lost = true end
				won = false
			end
		end
		if lost or won then
			clear(owner)
			if lost then tell(p, "The watch fell back. Regroup at the north alarm.")
			elseif wave == 1 then beginAttempt(p, 2)
			else put(p, "defense", "stand") advance(p, 3) end
			return
		end
	else clear(owner) return end
	createEvent(2000, case, "watch", nil, args)
end

function BilbousaThirdBellRefuge:playerLoggedIn(p)
	if not p or not CreatureObject(p):getPlayerObject() then return end
	for _, job in ipairs(order) do
		local result = receipt(p, job)
		if result ~= "" then sync(p, stories[job], 0, result, false) end
	end
	local story, step, job = current(p)
	if not story or not story.steps[step] then return end
	if job == "crossing" and step == 3 and not together(p, 40) then regroup(p) return end
	sync(p, story, step, nil, false)
	mark(p, story, step, false)
end

-- Only the passenger operating the winch moves. Check both ends before
-- consuming an escort or recording a successful test run.
local arrivals = {winch={5317,5662}, landing={-1160,1724}, yard={-816,1670}}
local function ride(p, dest)
	if not onFoot(p) then tell(p, "Dismount before boarding.") return false end
	local x, y = arrivals[dest][1], arrivals[dest][2]
	local h = present(dest) and getWorldFloor(x, y, "hutta")
	if not h then tell(p, "The other landing is out of service. Try again shortly.") return false end
	SceneObject(p):teleport(x, h, y, 0)
	return true
end

local papers = {home="Copy Marda's blank line", testify="File the witness number", sold="Void Kavru's lien on Siv and Bran"}
local function options(obj, p)
	if not obj or not p or not SceneObject(p):isPlayerCreature() or not bell(p) then return end
	local story, step = current(p)
	local row = story and story.steps[step]
	local list = {}
	local function add(n, label) table.insert(list, {n, label}) end
	if row and near(p, obj, row[3]) then
		local id = row[1]
		if id == "lien" then add(20, papers[bell(p)])
		elseif id == "lamp" then add(21, "Signal two workers")
		elseif id == "board" then add(22, "Board both passengers and cast off")
		elseif id == "stores" then add(23, "Take the case with the unbroken seal") add(24, "Take the open case")
		elseif id == "filter" then
			if get(p, "drained") == "yes" then add(26, "Fit the fresh filter") else add(25, "Drain the dirty water") end
		elseif id == "collar" then add(27, "Read the collar pulse")
		elseif id == "relay" then add(28, "Cut the blue beacon line") add(29, "Loop a false signal to the barge") add(30, "Cut the red lock line")
		elseif id == "code" then add(31, "Copy Ida's freight code")
		elseif id == "yard" then add(32, "Ring three short bells and ride the lift") add(33, "Ring one long bell")
		elseif id == "call" then add(34, help[charter(p)][1])
		elseif id == "defense" and readData(attempt(oid(p)) .. "count") == 0 then
			add(35, "Stand against Vorn's crews")
			add(36, "Send the empty skiff as a decoy")
		elseif id == "sluice" then add(37, "Close the quiet gate") add(38, "Flood the empty channel") end
	end
	if admitted(p) then
		if near(p, obj, "landing") then add(40, "Board the skiff for Stillwater")
		elseif near(p, obj, "winch") then
			add(41, "Return to Marda's landing")
			if receipt(p, "passage") ~= "" then add(42, "Ride to Bilbousa salvage yard") end
		elseif receipt(p, "passage") ~= "" and near(p, obj, "yard") then add(43, "Take the freight lift to Stillwater") end
	end
	return list
end
BilbousaRefugeMenu = {}
function BilbousaRefugeMenu:fillObjectMenuResponse(obj, menu, p)
	for _, opt in ipairs(options(obj, p) or {}) do LuaObjectMenuResponse(menu):addRadialMenuItem(opt[1], 3, opt[2]) end
end
local function interact(p, n)
	if n >= 40 then ride(p, ({[40]="winch",[41]="landing",[42]="yard",[43]="winch"})[n]) return end
	if n == 20 then
		tell(p, bell(p) == "sold" and "The ledger prints Kavru's cancellation. This time you owe them the walk to the boat." or "Two names fade from the roll. A lamp flickers west of the pens.")
	elseif n == 21 then beginAttempt(p, 0) return
	elseif n == 22 then
		if not together(p, 40) then regroup(p) return end
		if not together(p, 12) then tell(p, "Wait until both passengers are within 12 meters.") return end
		if not ride(p, "winch") then return end
		clear(oid(p))
		tell(p, "Marda steers through a wall of reeds. There are cooking fires on the far side.")
	elseif n == 24 then tell(p, "The open case smells of swamp water. Try the sealed one.") return
	elseif n == 25 then put(p, "drained", "yes") tell(p, "The drain runs clear. Fit the filter now.") return
	elseif n == 26 then erase(p, "drained")
	elseif n == 27 then tell(p, "Red carries the release. Blue carries the beacon. A false echo would draw the patrol toward the dry channel.")
	elseif n == 28 or n == 29 then
		put(p, "signal", n == 28 and "cut" or "echo")
		tell(p, "You catch one last order. Vorn wants the north bank searched at fourth bell.")
	elseif n == 30 then tell(p, "The red line opens the locks. Keep it live.") return
	elseif n == 32 then
		if not ride(p, "winch") then return end
	elseif n == 33 then tell(p, "The hoist starts loading scrap. Ida's signal was three short bells.") return
	elseif n == 34 then
		local source = charter(p)
		put(p, "support", source)
		tell(p, help[source][2])
		if receipt(p, "hands") == "engineer" then tell(p, "Mek's lift blocks the first scout.") end
	elseif n == 35 then beginAttempt(p, 1) return
	elseif n == 36 then
		put(p, "defense", "decoy")
		tell(p, receipt(p, "hands") == "doctor" and "Neral clears the casualty lane. A lantern on the empty skiff draws Vorn past the beds." or "Mek starts the winch. The empty skiff pulls Vorn into the sluice.")
	elseif n == 37 or n == 38 then
		if (n == 37) ~= (receipt(p, "chain") == "cut") then tell(p, "Check the signal you left at the collar relay. Try the other gate.") return end
		tell(p, get(p, "defense") == "stand" and "The reinforcements are cut off. A fourth bell sounds across the reeds." or "The empty skiff slips out. Vorn runs aground on the mud flats.")
	end
	advance(p, number(p, "step") + 1)
end
function BilbousaRefugeMenu:handleObjectMenuSelect(obj, p, selection)
	for _, opt in ipairs(options(obj, p) or {}) do
		if opt[1] == selection then interact(p, selection) break end
	end
	return 0
end

local news = {
	pending="Seven Suns is still out there. Marda's crew keeps watch.",
	free="Seli sent us the first payroll from the workers' mill. Every line ends in a name instead of a number.",
	thieves="Rissa lets us slip a passenger onto the berth six freight run. She's billed the pirates for a crate of air.",
	guild="Zirta's first new warrant names a man who owned forty collars. Venn brought us the keys.",
	cartel="Morru has your ear. We still change the call every week. A favor from a Hutt always has a second price.",
	eighth="M-77 sent over a requisition for fourteen blankets. You own Seven Suns, so you've paid for them already."
}
local function welcome(p)
	if bell(p) == "sold" then return "Siv asked if you remembered selling her name. She saw you tear up the lien. Bran saved you a seat. Let that be enough for one night." end
	if bell(p) == "testify" then return "Siv's witness number brought us Teya and Kas. She says not to tell the Guild that Bran did the cooking." end
	return "You kept the first crossing quiet. Siv hung two extra cups on the wall this morning. Teya and Kas are filling them now."
end
local function meeting(p, npc)
	if not npc or not SceneObject(npc):isAiAgent() then return "away" end
	local role = AiAgent(npc):getCreatureTemplateName():match("^bilbousa_refuge_(%a+)$")
	if not role or not sites[role] or not near(p, npc, role) then return "away" end
	if not bell(p) then return role == "tev" and "locked" or "stranger" end
	if role ~= "tev" and not admitted(p) then return "stranger" end
	local story, step = current(p)
	if story then
		local row = story.steps[step]
		if row and row[3] == role then return row[1] end
		return role == story.giver and "working" or "hint"
	end
	local job = nextJob(p)
	if not job then return "after" end
	if stories[job].giver == role then return "offer_" .. job end
	return "hint"
end
local function reply(p, page)
	if page == "offer_crossing" then return reason(p) end
	if page == "welcome" then return welcome(p) end
	if page == "doctor" then
		return receipt(p, "medicine") == "boat" and "A kit on the boat? Good. I've lost too many patients on the way to a bed."
			or "Vori set aside a bed and a dressing kit. I could do more with those than with a hundred death certificates."
	end
	if page == "orders" then return get(p, "signal") == "cut" and "The collar's gone quiet. Did you catch a name?" or "The barge is singing like a bird. Who answered?" end
	if page == "offer_hold" then return news[charter(p)] .. " Vorn's crews are coming. Fight them at the north bank or draw them off with a decoy." end
	if page == "bell" then
		local path = get(p, "defense") == "stand" and "Vorn's men left their chains on the bank." or "Vorn's crew are digging their boat out of the mud."
		return path .. " The fourth bell means a safe landing. Who should learn the call?"
	end
	if page == "hint" or page == "working" then
		local story, step = current(p)
		if story then return story.title .. ". " .. directions(p, story.steps[step]) end
		local next = stories[nextJob(p)]
		return next.title .. ". " .. sites[next.giver].hint
	end
	if page == "after" then
		local call = receipt(p, "hold") == "open" and "Three new crews answered the bell last night." or "Marda still makes the trip alone."
		return call .. " " .. news[charter(p)]
	end
end
local function personal(screen, text)
	local copy = LuaConversationScreen(screen):cloneScreen()
	LuaConversationScreen(copy):setCustomDialogText(text)
	return copy
end
local results = {
	treat={clinic="clinic", boat="boat"}, roster={medic="doctor", engineer="engineer"},
	route={running="running"}, bell={open="open", quiet="quiet"}
}
BilbousaRefugeHandler = conv_handler:new {}
function BilbousaRefugeHandler:getInitialScreen(p, npc, template)
	local page = meeting(p, npc)
	return LuaConversationTemplate(template):getScreen(page)
end
function BilbousaRefugeHandler:runScreenHandlers(template, p, npc, selected, screen)
	if not screen then return end
	local function show(name) return LuaConversationTemplate(template):getScreen(name) end
	local page = meeting(p, npc)
	local action = LuaConversationScreen(screen):getScreenID()
	if page == "away" or page == "locked" or page == "stranger" then return show(page) end
	if action == page then
		local text = reply(p, page)
		return text and personal(screen, text) or screen
	end
	if action == "later" then return screen end
	local offer = page:match("^offer_(%a+)$")
	if offer and action == "take_" .. offer then
		put(p, "job", offer)
		advance(p, 1)
		return personal(screen, stories[offer].steps[1][4])
	end
	local story, step = current(p)
	if not story then return show("away") end
	if page == "working" then
		if action == "remind" then mark(p, story, step, true)
		elseif action == "cancel" then return screen
		elseif action == "drop" then
			clear(oid(p))
			for _, field in ipairs({"job","step","drained","signal","support","defense"}) do erase(p, field) end
			Journal.abort(p, story.key, false)
			Journal.clearWaypoint(p, story.key)
		else return show("away") end
	elseif page == "welcome" and action == "bowls" then
		finish(p, bell(p) == "sold" and "amends" or "neighbors")
	elseif (page == "doctor" and action == "signed") or (page == "repair" and action == "fixed") then
		advance(p, step + 1)
	elseif page == "orders" and action == "warned" and get(p, "signal") ~= "" then
		finish(p, get(p, "signal"))
	elseif results[page] and results[page][action] then
		finish(p, results[page][action])
	else return show("away") end
	return screen
end
