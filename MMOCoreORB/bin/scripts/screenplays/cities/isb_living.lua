-- Internal Affairs 09. The club marker, the creditor's account and the seized
-- register connect the payments. None closes the investigation into Vale.
local L = {}
L.destinations = {
	jubilee = {"Jubilee Room - Spaceport District", -231, 3218},
	outlander = {"Outlander Club - upper gaming floor", 2273, -4395, 0},
	dewback = {"Dewback Inn - upstairs, Suite One", -1954, -169},
	countingRoom = {"Level 1312 - cantina rear office", -5816, -4921, 0},
}
L.route = {"jubilee", "jubilee", "outlander", "outlander", "dewback", "dewback", "countingRoom", "bureauRecords", "vaulOffice", "vaulOffice"}
L.posts = {
	attendant = {37000316, 4.5, .25, 2.4, 180, "isb_beli"},
	eveningTalvik = {37000316, 8.1, .25, -2.8, -45, "isb_talvik", onCall=true},
	cashier = {37000714, -2.8, 3.3, -17, 90, "isb_croupier"},
	markers = {37000714, -15, 3.3, -18.75, 0, "object/tangible/furniture/all/frn_all_data_terminal_free_s2.iff", 4,
		"Outlander Club - House Markers", "Reconcile the closing balance",
		"OUTLANDER CLUB     /     BLUE 36\n\nR. TALVIK     Opening debt   5,400\nCash received   0      Closing debt   5,050\n\n350 credited for first delivery. Remaining debt assigned to Sira Venn. Forward correspondence to Suite One, Dewback Inn, Collective Commerce District.\n\nA second hand has written 'First lot delivered' on the reverse."},
	creditor = {37002625, -13.6, 4.24, -7.6, 27, "isb_venn"},
	instalments = {37002625, -7.22, 4.24, 0.56, 180, "object/tangible/furniture/all/frn_all_data_terminal_free_s1.iff", 6,
		"Sira Venn - Household Accounts", "Copy the assigned account",
		"VENN     /     PRIVATE ACCOUNTS\n\nBlue 36     R. Talvik\n350 each for lots 44, 51 and 73. Credit on receipt, before auction. No payment for late sheets.\n\nBuyer   The Cutters\nCollections   Noll Brask, deputy to the house boss\n\nOffice behind the main bar, Level 1312. Use the dispatch reader. Delivery reference BLUE 36."},
	impounds = {37000978, -28.8, -.895, .5, 90, "object/tangible/furniture/imperial/data_terminal_s1.iff", 7,
		"Cutters - Dispatch Reader", "Present Blue 36",
		"CORUSCANT PORT AUTHORITY     /     RESTRICTED\n\nLots 44, 51, 73   Impounded property\nExported under R. Talvik's Records seal. Three deliveries. Each precedes the public auction by one day.\n\nLot 51   Freight lighter LARK. Owner's appeal pending. The Cutters billed her for the return of her own ship.\n\nTransfer log, original government sheets and seals copied to the case file."},
}

-- Share the off-duty scene only while someone is following Talvik. The Records
-- post stays available to officers at other points in the campaign.
local evening = "IsbMissingHour:eveningTalvik"
local function patron()
	local id = readData(evening)
	if id == 0 then return end
	local o = getSceneObject(id)
	if o and SceneObject(o):getParentID() == L.posts.eveningTalvik[1] and SceneObject(o):isAiAgent()
			and AiAgent(o):getCreatureTemplateName() == "isb_talvik" then return o end
end

local function arrive()
	if patron() then return true end
	local t = L.posts.eveningTalvik
	local o = spawnMobile("coruscant", t[6], 0, t[2], t[3], t[4], t[5], t[1])
	if not o then return false end
	if SceneObject(o):getParentID() ~= t[1] or SceneObject(o):getZoneName() ~= "coruscant" then
		SceneObject(o):destroyObjectFromWorld()
		return false
	end
	if patron() then SceneObject(o):destroyObjectFromWorld() return true end
	AiAgent(o):addObjectFlag(AI_STATIONARY)
	CreatureObject(o):setCustomObjectName("Renn Talvik (Off Duty)")
	writeData(evening, SceneObject(o):getObjectID())
	return true
end

function L.release()
	local o = patron()
	if not o then return end
	local building = getSceneObject(37000314)
	if not building then return end
	local guests = SceneObject(building):getPlayersInRange(64)
	if not guests then return end
	for _, p in ipairs(guests) do
		if SceneObject(p):getParentID() == L.posts.eveningTalvik[1] and tonumber(readScreenPlayData(p, "ISBService", "livingStage")) == 2 then return end
	end
	if readData(evening) ~= SceneObject(o):getObjectID() then return end
	writeData(evening, 0)
	SceneObject(o):destroyObjectFromWorld()
end

function L.selectIndex(box)
	box.setPrompt("Blue 36   /   R. Talvik\nOpening debt 5,400. Closing debt 5,050.\nNo cash, no winnings. Which entry accounts for the difference?")
	box.add("Sale of chips to a guest for 350", "chips")
	box.add("Credit of 350 against a delivery, signed S. Venn", "delivery")
	box.add("Cash payment of 350 on Blue 63", "reversed")
	box.add("Increase of 350 in the table limit", "limit")
	box.setOkButtonText("Pull marker")
	box.setCancelButtonText("Leave")
end
L.errors = {
	chips="The guest paid for chips. No credit went to Talvik's account.",
	reversed="A similar number. Talvik carried Blue 36.",
	limit="A higher limit lets him borrow more. It leaves his balance unchanged.",
}

-- A short shared recovery window lets a party fight once and file separate
-- copies. Ignore deaths from a previous attempt and replace missing actors.
local lock = "ISBService:blue36:"
local crew = {
	{"isb_brask", -26.8, -.895, 2.45, 138},
	{"isb_cutter", -25.4, -.895, -1.75, -30},
}
function L.guardDown(_, mob)
	if not mob then return 1 end
	local id = SceneObject(mob):getObjectID()
	for i in ipairs(crew) do
		if readData(lock .. i) == id then
			writeData(lock .. i, 0)
			writeData(lock .. "down" .. i, 1)
			for j in ipairs(crew) do
				if readData(lock .. "down" .. j) ~= 1 then return 1 end
			end
			writeData(lock .. "open", os.time() + 180)
			break
		end
	end
	return 1
end

function L.open()
	return readData(lock .. "open") > os.time()
end

function L.recover(p, screenplay)
	if L.open() then return true end
	if readData(lock .. "open") > 0 then
		for i in ipairs(crew) do writeData(lock .. "down" .. i, 0) end
		writeData(lock .. "open", 0)
	end
	local failed = false
	local cell = L.posts.impounds[1]
	for i, t in ipairs(crew) do
		local id = readData(lock .. i)
		local o = id ~= 0 and getSceneObject(id)
		if readData(lock .. "down" .. i) ~= 1 and (not o or CreatureObject(o):isDead()) then
			o = spawnMobile("coruscant", t[1], 0, t[2], t[3], t[4], t[5], cell)
			if o and SceneObject(o):getParentID() == cell and SceneObject(o):getZoneName() == "coruscant" then
				writeData(lock .. i, SceneObject(o):getObjectID())
				createObserver(OBJECTDESTRUCTION, screenplay, "cuttersDown", o)
			else
				if o then SceneObject(o):destroyObjectFromWorld() end
				failed = true
			end
		end
	end
	CreatureObject(p):sendSystemMessage(failed and "The reader lost contact with the office. Present Blue 36 again."
		or "Brask recognized the marker! Defeat the Cutters' deputy and his runner, then reopen the dispatch reader.")
	return false
end

local contacts = {
	eveningTalvik={2, "oneDrink", "blueCounter"},
	cashier={3, "upstairsOnly", "pullMarker"},
	creditor={5, "payingGuest", "seeBook"},
}
local outcomes = {arrestTalvik="arrest", reviewTalvik="review"}
L.actions = {takeLiving=true, watchBar=true, confrontSeal=true, debtFinding=true, arrestTalvik=true, reviewTalvik=true}
for _, post in pairs(contacts) do L.actions[post[3]]=true end

function L.dialogue(role, action, n, decision)
	if role == "vaul" then
		if n == 0 then
			if action == "takeLiving" then return action, 1 end
			return "thirdDemand"
		elseif n < 9 then return "debtPending"
		elseif n == 9 then
			if action == "debtFinding" then return action, 10 end
			return "priceOfSheet"
		elseif n == 10 then
			if outcomes[action] then return action, 11, outcomes[action] end
			return "debtFinding"
		elseif n == 11 then return decision == "arrest" and "arrestTalvik" or "reviewTalvik" end
	elseif role == "attendant" then
		if n == 1 then
			if action == "watchBar" then
				if arrive() then return action, 2 end
				return "delayedGuest"
			end
			return "lastTram"
		elseif n == 2 then return arrive() and "watchBar" or "delayedGuest"
		elseif n > 2 then return "emptyGlass" end
	elseif role == "talvik" then
		if n == 8 then
			if action == "confrontSeal" then return action, 9 end
			return "backAtWork"
		elseif n == 11 then return decision == "arrest" and "awaitEscort" or "withVaul"
		elseif n >= 9 then return "confrontSeal"
		elseif n > 0 then return "onDuty" end
	else
		local row = contacts[role]
		if row and n == row[1] then
			if action == row[3] then return action, n + 1 end
			return row[2]
		elseif row and n > row[1] then return row[3] end
	end
	return "restricted"
end
return L
