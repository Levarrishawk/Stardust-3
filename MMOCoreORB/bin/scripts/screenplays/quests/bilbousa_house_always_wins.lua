-- The hotel sells a second finish. Only the mounted circuit can certify a lap.
local Journal = require("managers.quest.journal")
local title, case = "The House Always Wins", "BilbousaHouseAlwaysWins"
local key = "quest/bilbousa_house_always_wins"
BilbousaHouseAlwaysWins = ScreenPlay:new {numberOfActs = 1, screenplayName = case}
registerScreenPlay("BilbousaHouseAlwaysWins", true)

local chapters = {
	"Easy Money", "The Red Skiff", "A Mechanical Failure", "The Western Turn",
	"Long Odds", "The Silent Partner", "Double or Nothing"
}
local objectives = {
	slips = {1, -804, 1563, "Sskan wants a runner. Collect the pair of red betting slips from the Track Shill beside his food cart. Decide whether to keep a rubbing of the serial number."},
	window = {1, -888, 1705, "Take the folded slips to the House Bookmaker inside Bilbousa Hotel. Ask about Sskan's tickets and watch which half he pays."},
	tip = {2, -804, 1563, "Bring the punched stub back to the Track Shill. Ask how the favorite came in last."},
	driver = {2, -883, 1438, "Find Niri Palk outside the Bay Six garage. Someone collected in her name after she went into the mud."},
	bench = {3, -880, 1436, "Open the red skiff's tool chest at the northeast corner of the garage. Inspect the lift governor and the race transponder."},
	mechanic = {3, -876, 1434, "Show the scorched governor to the Bay Six Scrapper. Ask about Niri's skiff."},
	relay = {4, -538, 1012, "Inspect the service relay east of the western checkpoint. Dismount at the relay. You do not need to be racing yet."},
	seal = {4, -538, 1012, "Use the relay again. Copy its payee list quietly or tag the return channel for a dealer key. Finish or cancel any open Bilbousa lap before sealing the recorder."},
	lap = {5, 380, 627, "Start a fresh Bilbousa Circuit lap at the race droid. Drive the same vehicle through all four gates in order and back to the finish within an hour. Any valid time counts. Retry at the droid if interrupted."},
	compare = {5, 354, 624, "Dismount and use the timing printer west of the finish droid. Compare your western split with the time on the hotel's ticket."},
	audit = {6, -888, 1705, "Return to the House Bookmaker in Bilbousa Hotel with both times. Ask who owns the second clock."},
	partner = {6, -888, 1705, "Question Morru beside the bookmaker about Niri's skiff. Find out how a ticket printed after the race turns into a legitimate payout."},
	witness = {7, -883, 1438, "Take Morru's release to Niri outside the garage. Decide with her whether to sign a public claim for the skiff or keep her name out of the file."},
	ledger = {7, -858, 1704, "Use the settlement terminal outside the hotel to retrieve the escrow and your evidence. Check who holds the deed to the red skiff."},
	decision = {7, -802, 1560, "Return to Sskan at the food cart. Choose to expose the fix, take a cut or take over his book. You can reconsider before closing."},
	settle = {7, -802, 1560, "Confirm your terms with Sskan or change your mind. Make room for a pair of racing goggles. Ask about the after-hours series once the book is settled."}
}
local journalRows = {
	"slips", "window", "tip", "driver", "bench", "mechanic", "relay", "seal",
	"lap", "compare", "audit", "partner", "witness", "ledger", "decision", "settle"
}
local index = {}
for i, name in ipairs(journalRows) do index[name] = i - 1 end
local outcomes = {
	expose = {7500, "Open Book", "The hotel refunds the losing tickets. Every pit on the circuit gets a copy of the cutoff frequency."},
	join = {12000, "Inside Money", "Sskan tears your marker in half. The stool beside him is yours on race nights."},
	own = {9500, "House Account", "The dealers report to you. Your first order cancels the cutoff contracts."}
}

local function tell(p, message) CreatureObject(p):sendSystemMessage(message) end
local function objectId(p) return SceneObject(p):getObjectID() end
local function get(p, field) return readScreenPlayData(p, case, field) or "" end
local function put(p, field, value) writeScreenPlayData(p, case, field, value) end
local function stage(p)
	local state = get(p, "stage")
	return state and state ~= "" and state or "offer"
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
	local label = title .. " " .. goal[1] .. "/7 - " .. chapters[goal[1]]
	Journal.waypoint(p, key, "hutta", x, 0, y, label, detail)
	tell(p, label .. ". " .. detail)
end

local function advance(p, state)
	put(p, "stage", state)
	syncJournal(p, state, true)
	if objectives[state] then mark(p, state) else Journal.clearWaypoint(p, key) end
end

-- Only use the key exported by the loaded badge map. A legacy numeric
-- fallback could award an unrelated badge. A saved finish is its own receipt.
local function dirtyRacing(p)
	local heat = get(p, "heat")
	if (heat ~= "prize" and heat ~= "paid") or not BilbousaHouseAlwaysWins:getCase(p) then return end
	local badge = BDG_DIRTY_RACING
	local ghost = CreatureObject(p):getPlayerObject()
	if not ghost or not badge then return end
	if not PlayerObject(ghost):hasBadge(badge) then PlayerObject(ghost):awardBadge(badge) end
	return PlayerObject(ghost):hasBadge(badge)
end

function BilbousaHouseAlwaysWins:playerLoggedIn(p)
	if not p or not CreatureObject(p):getPlayerObject() then return end
	local state = stage(p)
	if state ~= "offer" then syncJournal(p, state, false) end
	if state:match("^done_") then dirtyRacing(p) end
end

function BilbousaHouseAlwaysWins:getCase(p)
	local ending = stage(p):match("^done_(%a+)$")
	if outcomes[ending] then
		return ending, get(p, "ticket"), get(p, "wire"), get(p, "claim"), tonumber(get(p, "time"))
	end
end

local function siteKey(name) return case .. ":site:" .. name end
local sites = {
	bench = {"Red Skiff - Parts Chest", "toolchest_med_s01"},
	relay = {"Western Turn - Service Relay", "data_terminal_free_s2"},
	compare = {"Bilbousa Circuit - Timing Printer", "data_terminal_free_s1"},
	ledger = {"Hotel - Settlement Terminal", "data_terminal_free_s1", 135}
}
local function place(name, prop)
	local k, point = siteKey(name), objectives[name]
	if readData(k) ~= 0 and getSceneObject(readData(k)) then return true end
	local x, y = point[2], point[3]
	local z = getWorldFloor(x, y, "hutta")
	if not z then return false end
	local obj
	if prop then
		obj = spawnSceneObject("hutta", "object/tangible/furniture/all/frn_all_" .. prop[2] .. ".iff", x, z, y, 0, math.rad(prop[3] or 0))
		if not obj then return false end
		SceneObject(obj):setCustomObjectName(prop[1])
		SceneObject(obj):setObjectMenuComponent("BilbousaHouseMenu")
	else
		obj = spawnMobile("hutta", "bilbousa_niri", 0, x, z, y, 115, 0)
		if not obj then return false end
		AiAgent(obj):addObjectFlag(AI_STATIC)
	end
	writeData(k, objectId(obj))
	return true
end

function BilbousaHouseAlwaysWins:start()
	if not isZoneEnabled("hutta") then return end
	if not BDG_DIRTY_RACING then
		print("[Bilbousa] Missing BDG_DIRTY_RACING in badge_map.iff. Finished series will retry the badge on login.")
	end
	local missing = not place("driver")
	for name, prop in pairs(sites) do
		if not place(name, prop) then missing = true end
	end
	if missing then createEvent(60000, case, "start", nil, "") end
end

local function seconds(ms) return string.format("%.2f", tonumber(ms) / 1000) end
local function racing(p) return readScreenPlayData(p, "HUTTARACE", "waypoint") ~= "" end
local function arm(p)
	put(p, "armed", tostring(getTimestampMilli()))
	put(p, "splitStart", "")
	put(p, "split", "")
end

-- The optional series has no stake, daily limit or server-wide competition.
-- The first heat sets both targets. A missed target never erases a good heat.
local heats = {pace=true, stretch=true, final=true}
local function instructions(p)
	local heat = get(p, "heat")
	if heat == "pace" then return "Heat 1. Set a pace with one complete lap." end
	if heat == "stretch" then return "Heat 2. Match or beat " .. seconds(get(p, "targetLeg")) .. " s from the western turn to the finish." end
	if heat == "final" then return "Heat 3. Match or beat your first lap of " .. seconds(get(p, "targetLap")) .. " s." end
end
local function score(p, heat, elapsed, split)
	if heat == "pace" then
		put(p, "targetLap", tostring(elapsed))
		put(p, "targetLeg", tostring(elapsed - split))
		put(p, "heat", "stretch")
	elseif heat == "stretch" then
		tell(p, "Western turn to finish in " .. seconds(elapsed - split) .. " s.")
		if elapsed - split <= tonumber(get(p, "targetLeg")) then put(p, "heat", "final") end
	elseif elapsed <= tonumber(get(p, "targetLap")) then
		put(p, "heat", "prize")
		if not dirtyRacing(p) then
			tell(p, "Your Dirty Racing finish is saved. Check with Sskan or log in again when the badge is available.")
		end
		tell(p, "After hours - All three heats cleared! Collect your night goggles from Sskan at the food cart (-802, 1560).")
		return
	end
	tell(p, "After hours - " .. instructions(p) .. " Start another run at the droid or reset the series with Sskan.")
end

-- A pair on the shoulders of the road, beyond the city's 800 m boundary.
-- The first attempt at heat two draws fire before the timed stretch.
-- Later runs have one chance at the southern exit, never two waves per lap.
local positions = {
	[1] = {{1246, 1361, 85}, {1247, 1388, 135}},
	[4] = {{-25, 641, 85}, {12, 666, -145}}
}
local warnings = {
	expose = "Niri on comms. Those dealers you put out of work have found us!",
	join = "Sskan on comms. Somebody wants your share of the pot!",
	own = "Sskan on comms. The old crew wants the window back, boss!"
}
local function raidKey(owner) return case .. ":road:" .. owner .. ":" end
local function shooter(id)
	local npc = id ~= 0 and getSceneObject(id)
	if npc and SceneObject(npc):isAiAgent() and SceneObject(npc):getZoneName() == "hutta"
		and AiAgent(npc):getCreatureTemplateName() == "bilbousa_track_gunner"
		and not CreatureObject(npc):isDead() then return npc end
end
local function disperse(owner)
	local key = raidKey(owner)
	for i = 1, 2 do
		local id = readData(key .. i)
		if id ~= 0 then
			deleteData(key .. i)
			local npc = shooter(id)
			if npc then SceneObject(npc):destroyObjectFromWorld() end
		end
	end
end

-- No raw player or agent reference survives a tick. The first gunner's ID
-- distinguishes this wave from a later one, including after a reconnect.
function BilbousaHouseAlwaysWins:watchRoad(_, args)
	local owner, first, started, expires = args:match("^(%d+):(%d+):(%d+):(%d+)$")
	if not owner or readData(raidKey(owner) .. 1) ~= tonumber(first) then return end
	local p = getSceneObject(tonumber(owner))
	local ghost = p and SceneObject(p):isPlayerCreature() and CreatureObject(p):getPlayerObject()
	if ghost and PlayerObject(ghost):isOnline() and getTimestamp() < tonumber(expires)
		and SceneObject(p):getZoneName() == "hutta" and not CreatureObject(p):isDead()
		and not CreatureObject(p):isIncapacitated() and CreatureObject(p):isRidingMount()
		and tonumber(readScreenPlayData(p, "HUTTARACE", "starttime")) == tonumber(started) then
		local vehicle = SceneObject(p):getParent()
		if vehicle and objectId(vehicle) == tonumber(readScreenPlayData(p, "HUTTARACE", "vehicle")) then
			for i = 1, 2 do
				local npc = shooter(readData(raidKey(owner) .. i))
				if npc and SceneObject(vehicle):getDistanceTo(npc) <= 85 then
					createEvent(1000, case, "watchRoad", nil, args)
					return
				end
			end
		end
	end
	disperse(owner)
end

local function ambush(p, heat, gate, started)
	if heat ~= "stretch" and heat ~= "final" then return end
	local last, now = tonumber(get(p, "lastRaid")), getTimestamp()
	if last and (now - last < 90 or tonumber(get(p, "raidLap")) == started) then return end
	if gate == 1 then
		if last or heat ~= "stretch" then return end
	elseif gate ~= 4 or math.random(3) ~= 1 then
		return
	end
	if CreatureObject(p):isDead() or CreatureObject(p):isIncapacitated()
		or not CreatureObject(p):isRidingMount() or SceneObject(p):getZoneName() ~= "hutta"
		or tonumber(readScreenPlayData(p, "HUTTARACE", "starttime")) ~= started then return end
	local owner, pair = objectId(p), {}
	disperse(owner)
	for i, point in ipairs(positions[gate]) do
		local x, y = point[1], point[2]
		local z = getWorldFloor(x, y, "hutta")
		local npc = z and spawnMobile("hutta", "bilbousa_track_gunner", 0, x, z, y, point[3], 0)
		if not npc then disperse(owner) return end
		writeData(raidKey(owner) .. i, objectId(npc))
		pair[i] = npc
	end
	put(p, "lastRaid", tostring(now))
	put(p, "raidLap", tostring(started))
	local args = string.format("%d:%d:%d:%d", owner, objectId(pair[1]), started, now + 12)
	createEvent(1000, case, "watchRoad", nil, args)
	local ending = BilbousaHouseAlwaysWins:getCase(p)
	tell(p, warnings[ending] .. (gate == 1 and " Northeast turn!" or " South turn!") .. " Stay mounted and punch through!")
	for _, npc in ipairs(pair) do
		AiAgent(npc):setDefender(p)
		AiAgent(npc):executeBehavior()
	end
end

-- Called only by the Bilbousa circuit for a validated gate or finish.
-- A cancelled lap can leave a split, but a new start cannot use it.
function BilbousaHouseAlwaysWins:recordGate(p, gate, started, elapsed)
	local state, heat = stage(p), get(p, "heat")
	if state ~= "lap" and not (heats[heat] and get(p, "paused") ~= "yes" and self:getCase(p)) then return end
	local armed = tonumber(get(p, "armed"))
	if not armed or started < armed or elapsed <= 0 then return end
	if gate == 1 or gate == 4 then
		if state ~= "lap" then ambush(p, heat, gate, started) end
		return
	end
	if gate == 3 then
		put(p, "splitStart", tostring(started))
		put(p, "split", tostring(elapsed))
		if state == "lap" then
			tell(p, "Two pings. Yours and the red skiff's. Western split " .. seconds(elapsed) .. " s. Keep driving!")
		elseif heat == "stretch" then
			tell(p, "The last stretch starts now. You have " .. seconds(get(p, "targetLeg")) .. " s.")
		end
	elseif gate == 5 and tonumber(get(p, "splitStart")) == started then
		if state ~= "lap" then disperse(objectId(p)) end
		local split = tonumber(get(p, "split"))
		if not split or split >= elapsed then return end
		put(p, "splitStart", "")
		if state == "lap" then
			put(p, "time", tostring(elapsed))
			put(p, "evidenceSplit", tostring(split))
			advance(p, "compare")
		else
			score(p, heat, elapsed, split)
		end
	end
end

local function claimReport(p)
	if get(p, "claim") == "signed" then
		return "Niri gets the deed back. Every dealer in town can read her name."
	end
	return "The hotel keeps the wreck. Niri has a new callsign and a berth with a different crew."
end
local function seal(p, wire)
	if readData("HUTTARACE.droid") == 0 or not getSceneObject(readData("HUTTARACE.droid")) then
		tell(p, "The circuit is closed. Return to this relay when the race droid is back on duty.")
		return
	end
	if racing(p) then
		tell(p, "An entry is already open. Finish or cancel it at the race droid (380, 627), then return to seal the recorder.")
		return
	end
	put(p, "wire", wire)
	arm(p)
	tell(p, wire == "roll" and "Payee list secured. You can trace every lost stake." or "Return channel tagged. The hotel will send you the dealer key.")
	tell(p, "Niri on comms. 'I've sealed my number into your recorder. You drive. I'll watch the hotel clock.'")
	advance(p, "lap")
end

local function options(item, p)
	if not near(p, item, "hutta", 0) then return end
	local state = stage(p)
	local site = state == "seal" and "relay" or state
	if not sites[site] or readData(siteKey(site)) ~= objectId(item) then return end
	if state == "bench" then
		return {{100, "Inspect the governor and transponder", function()
			tell(p, "The lift governor is burned through. A fine wire leads to a receiver under the official inspection seal. The transponder has a second serial plate.")
			advance(p, "mechanic")
		end}}
	elseif state == "relay" then
		return {{100, "Read the western service log", function()
			tell(p, "The relay takes a passing driver's time and sends it to the hotel twice. The second packet carries Niri's number. The next empty slot is yours.")
			advance(p, "seal")
		end}}
	elseif state == "seal" then
		return {
			{100, "Copy the payee list for refunds", function() seal(p, "roll") end},
			{101, "Tag the dealer key for a takeover", function() seal(p, "key") end}
		}
	elseif state == "compare" then
		return {{100, "Print both finish slips", function()
			local split, finish = seconds(get(p, "evidenceSplit")), seconds(get(p, "time"))
			tell(p, "Your split " .. split .. " s. Red skiff split " .. split .. " s. Your finish " .. finish .. " s. The hotel booked a bet on red to lose nine seconds AFTER you finished.")
			tell(p, get(p, "ticket") == "copy" and "Your rubbing matches the new ticket. They've been recycling the same number." or "The stub has no serial left. The two matching splits will have to do.")
			advance(p, "audit")
		end}}
	elseif state == "ledger" then
		return {{100, "File the release and draw the escrow", function()
			tell(p, claimReport(p))
			tell(p, get(p, "wire") == "roll" and "The payee list unlocks a recovery fee if you expose the book." or "The dealer key unlocks the reserve if you take over the book.")
			advance(p, "decision")
		end}}
	end
end

BilbousaHouseMenu = {}
function BilbousaHouseMenu:fillObjectMenuResponse(item, menu, p)
	for _, a in ipairs(options(item, p) or {}) do LuaObjectMenuResponse(menu):addRadialMenuItem(a[1], 3, a[2]) end
end
function BilbousaHouseMenu:handleObjectMenuSelect(item, p, selection)
	for _, a in ipairs(options(item, p) or {}) do
		if a[1] == selection then a[3]() break end
	end
	return 0
end


local contacts = {
	bookie = {0, "foodcart:1"}, shill = {0, "foodcart:2"}, niri = {0},
	scrapper = {0, "garage:1"}, oddsman = {390000080, "hotel:1"}, morru = {390000080, "hotel:2"}
}
local speakers = {
	offer="bookie", slips="shill", window="oddsman", tip="shill", driver="niri", mechanic="scrapper",
	audit="oddsman", partner="morru", witness="niri", decision="bookie", settle="bookie"
}
local function meeting(p, npc)
	if not npc or not SceneObject(npc):isAiAgent() or CreatureObject(npc):isDead() or CreatureObject(npc):isInCombat() then return end
	local who = AiAgent(npc):getCreatureTemplateName():match("^bilbousa_(.+)$")
	local contact = contacts[who]
	if not contact or not near(p, npc, "hutta", contact[1]) then return end
	local k = contact[2] and "BilbousaStreetLife:" .. contact[2] or siteKey("driver")
	if readData(k) ~= objectId(npc) then return end
	local state = stage(p)
	if BilbousaHouseAlwaysWins:getCase(p) then
		if who == "bookie" then
			local heat = get(p, "heat")
			if heat == "" then return "series", state, who end
			if heats[heat] then return get(p, "paused") == "yes" and "resting" or "heating", state, who end
			if heat == "prize" then return "prize", state, who end
		end
		return "after", state, who
	end
	if speakers[state] == who then
		if state == "settle" then return "terms_" .. get(p, "bid"), state, who end
		return state, state, who
	end
	if who == "bookie" and objectives[state] then return "working", state, who end
	return "idle", state, who
end

local greetings = {
	free = "Your workers turned my mill into a cooperative. Now they want a share of my race purse?",
	thieves = "The captains you put in charge won't carry my skiff. I had to buy one locally.",
	guild = "A crackle from the detention block. 'Zirta allows one call. I had hoped to use it to order lunch.'",
	cartel = "My right hand has found my left hand in the till. How awkward.",
	eighth = "I checked twice. Your purchase of Seven Suns did not include my sporting interests."
}
local function partner(p)
	local ending = BilbousaCurtain and BilbousaCurtain:getCase(p)
	if greetings[ending] then return greetings[ending] end
	if BilbousaTinFinch and BilbousaTinFinch:getCase(p) == "hutt" then
		return "Ah, the courier with the two books. Have you come to sell me a third?"
	end
	return "A sad business. Fine pilot. I bought the wreck before the mud had dried. Tell me, what do you think a sunken skiff is worth?"
end
local function report(p, who)
	local ending = BilbousaHouseAlwaysWins:getCase(p)
	if who == "niri" then
		return get(p, "claim") == "signed" and "Got the seat back. Two men followed me home. I put them to work scraping mud." or "Niri? Don't know her. Ask for Blue Three if you ever need a pilot."
	elseif who == "morru" then
		if ending == "join" then return "How pleasant to meet another patron of the sport." end
		return "Next season I shall invest in footraces."
	elseif who == "scrapper" then
		return ending == "join" and "A new order came in. Twelve governors. No serials." or "Pull the little wire before you start her up. Everybody knows that trick now."
	elseif who == "oddsman" then
		return ending == "own" and "Your receipts are in the safe, boss." or ending == "expose" and "Refunds at the other window. Please." or "Your share is in the usual envelope."
	end
	return outcomes[ending][3]
end

local function price(p, ending)
	local pay = outcomes[ending][1]
	if ending == "join" then return pay + (get(p, "ticket") == "clean" and 1000 or 0) end
	if get(p, "ticket") == "copy" then pay = pay + 1000 end
	if ending == "own" and get(p, "wire") == "key" or ending == "expose" and get(p, "wire") == "roll" then pay = pay + 1500 end
	return pay
end
local function terms(p, ending)
	local offer = {
		expose = "Print everything and refund the crowd. I'll be lucky to keep the cart.",
		join = "We split the next pot. The second clock keeps running.",
		own = "You keep the book and the dealers. No more cutting engines."
	}
	return offer[ending] .. " That's " .. price(p, ending) .. " credits and racing goggles for you. " .. claimReport(p)
end
local function goggles(p, model, label)
	local bag = SceneObject(p):getSlottedObject("inventory")
	if not bag or SceneObject(bag):isContainerFullRecursive() then return false end
	local item = giveItem(bag, "object/tangible/wearables/goggles/goggles_" .. model .. ".iff", -1)
	if not item then return false end
	SceneObject(item):setCustomObjectName(label)
	return true
end

local function personal(screen, text)
	local copy = LuaConversationScreen(screen):cloneScreen()
	LuaConversationScreen(copy):setCustomDialogText(text)
	return copy
end
HouseWinsHandler = conv_handler:new {}
function HouseWinsHandler:getInitialScreen(p, npc, template)
	local page = meeting(p, npc)
	return LuaConversationTemplate(template):getScreen("hw_" .. (page or "away"))
end

-- Only these replies move the player on to a new speaker or object.
local replies = {
	offer={accept="slips"}, slips={copy="window", clean="window"}, window={punch="tip"}, tip={find="driver"},
	driver={crash="bench"}, mechanic={cut="relay"}, audit={owner="partner"}, partner={release="witness"},
	witness={signed="ledger", hidden="ledger"}
}
function HouseWinsHandler:runScreenHandlers(template, p, npc, selected, screen)
	if not screen then return screen end
	local function show(id) return LuaConversationTemplate(template):getScreen("hw_" .. id) end
	local page, state, who = meeting(p, npc)
	local action = LuaConversationScreen(screen):getScreenID():match("^hw_(.+)$")
	if not page or not action then return show("away") end
	if action == "open" then action, screen = page, show(page) end
	if action == "later" then return screen end
	if action == page then
		if who == "bookie" and (page == "prize" or page == "after") then dirtyRacing(p) end
		if page == "partner" then return personal(screen, partner(p)) end
		if page == "working" then return personal(screen, objectives[state][4]) end
		if page == "series" then
			local result = outcomes[BilbousaHouseAlwaysWins:getCase(p)]
			return personal(screen, result[3] .. " Set a pace, match the western stretch, then match the lap. Expect gunmen after heat one. Stay mounted. Finish all three for night goggles and the Dirty Racing badge.")
		end
		if page == "after" then return personal(screen, report(p, who)) end
		if page == "audit" then
			return personal(screen, "You're claiming Red Six matched your western split of " .. seconds(get(p, "evidenceSplit")) .. " seconds? Let's see the finish slip.")
		end
		if page == "decision" then
			return personal(screen, "Here are my best offers. Expose the book for " .. price(p, "expose") .. ", join me for " .. price(p, "join") .. " or take the window and " .. price(p, "own") .. ". Pick one and I'll spell it out.")
		end
		if state == "settle" and who == "bookie" then return personal(screen, terms(p, get(p, "bid"))) end
		if page == "heating" then return personal(screen, instructions(p) .. " Start at the race droid (380, 627). Watch for gunmen after heat one.") end
		return screen
	end
	local nextState = replies[page] and replies[page][action]
	if nextState then
		if page == "slips" then put(p, "ticket", action) end
		if page == "witness" then put(p, "claim", action) end
		advance(p, nextState)
		return screen
	end
	if page == "offer" and action == "pitch" then return screen end
	if page == "working" then
		if action == "mark" then syncJournal(p, state, false) mark(p, state) return screen end
		if action == "quit" then return screen end
		if action == "abort" then
			clearScreenPlayData(p, case)
			syncJournal(p, "offer", true)
			Journal.clearWaypoint(p, key)
			return screen
		end
	elseif page == "decision" then
		local bid = action:match("^terms_(%a+)$")
		if outcomes[bid] then
			put(p, "bid", bid)
			advance(p, "settle")
			return personal(show("terms_" .. bid), terms(p, bid))
		end
	elseif who == "bookie" and state == "settle" then
		local bid = get(p, "bid")
		if action == "decision" then
			advance(p, "decision")
			return show("decision")
		end
		if outcomes[bid] and action == "close_" .. bid then
			local result, credits = outcomes[bid], price(p, bid)
			if not goggles(p, "s04", "Red Six Racing Goggles - " .. result[2]) then return show("full") end
			advance(p, "done_" .. bid)
			CreatureObject(p):addBankCredits(credits, true)
			tell(p, title .. " complete. " .. result[2] .. ". " .. credits .. " credits deposited. " .. result[3])
			return screen
		end
	elseif (page == "heating" and action == "pause") or (page == "resting" and action == "resume") then
		if racing(p) then return show("busy") end
		local paused = action == "pause"
		put(p, "paused", paused and "yes" or "no")
		if not paused then
			arm(p)
			tell(p, "After hours - " .. instructions(p) .. " Watch the turns and stay mounted.")
		end
		return screen
	elseif page == "series" or page == "heating" then
		if action == "reset" and page == "heating" then return screen end
		if action == "enter" then
			if racing(p) then return show("busy") end
			arm(p)
			put(p, "heat", "pace")
			tell(p, "After hours - " .. instructions(p) .. " Start at the Bilbousa race droid (380, 627).")
			return screen
		end
	elseif page == "prize" and action == "collect" then
		if not goggles(p, "s03", "Western Turn - Night Circuit Goggles") then return show("full") end
		put(p, "heat", "paid")
		return screen
	end
	return show("away")
end
