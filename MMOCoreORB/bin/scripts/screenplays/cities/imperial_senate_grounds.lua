ImperialSenateGrounds = ScreenPlay:new {
	screenplayName = "ImperialSenateGrounds",
	numberOfActs = 1,
}
registerScreenPlay("ImperialSenateGrounds", true)

local security = "imperial_senate_grounds_security"
local senator = "imperial_senate_grounds_senator"
local staff = "imperial_senate_grounds_staff"
local visitor = "imperial_senate_grounds_visitor"

-- World X, height, northing, heading, display name and idle mood. All posts are outside.
local posts = {
	-- Arrivals and the walk beside the reflecting pools.
	{"transitPost", security, 1689,0,4023,178},
	{"arrivingAide", staff, 1693,0,4049,70, "Delegation Courier"},
	{"arrivingDelegate", senator, 1695,0,4050,-110},
	{"poolVisitor", visitor, 1707,0,4118,90, nil,"curious"},
	{"poolVisitor2", visitor, 1705,0,4117,72},
	{"colonnadeAide", staff, 1686,0,4162,80},
	{"colonnadeDelegate", senator, 1688,0,4162,-90},
	{"press", visitor, 1689,0,4188,45, "Senate Correspondent"},
	-- Dry promenades between the south basins and around both flanks.
	{"westPoolSurveyor", staff, 1451,0,4062,88, "Waterworks Surveyor"},
	{"westPoolTechnician", visitor, 1453,0,4062,-92, "Basin Technician"},
	{"eastPoolPetitioner", visitor, 1841,0,4122,-85, "Petition Bearer"},
	{"eastPoolCourier", staff, 1994,0,4078,80, "Senate Courier"},
	{"westGardenVisitor", visitor, 1408,0,4361,160, "Gallery Visitor"},
	{"westGardenGuide", staff, 1409,0,4359,-24, "Senate Guide"},
	{"westGardenPost", security, 1455,0,4492,-78},
	{"eastGardenAttendant", staff, 1970,0,4509,150, "Grounds Attendant"},
	{"eastGardenObserver", visitor, 1968,0,4510,92, "Architectural Surveyor"},
	-- The west, east, and north terraces are half a metre above the plaza.
	{"westTerraceCourier", staff, 1486,0.5,4446,14, "Registry Messenger"},
	{"eastTerracePost", security, 1915,0.5,4430,91},
	{"rearTerraceAide", staff, 1719,0.5,4649,4, "Committee Secretary"},
	{"rearTerraceVisitor", visitor, 1720,0.5,4651,-147, "Provincial Delegate"},
	-- The far side of the building, at the north basins.
	{"northPoolPost", security, 1704,0,4744,-90},
	{"northPoolArchivist", staff, 1560,0,4775,93, "Senate Archivist"},
	{"northPoolStudent", visitor, 1562,0,4775,-87, "Visiting Scholar"},
	-- Staff and visitors stand beside the queue guides and scanner mouths.
	{"documents", "imperial_senate_grounds_document_officer", 1694.6,0,4194.9,140},
	{"depositOfficer", security, 1701.65,0,4194.9,180, "Senate Security (Safe Deposit)"},
	{"queueVisitor", visitor, 1695.8,0,4193.5,-40},
	{"queueCourier", staff, 1706.8,0,4194.8,-38, "Diplomatic Courier"},
	{"westPost", security, 1695.7,0,4203.5,120},
	{"inspection", security, 1702.6,0,4203.5,120, "Senate Security (Baggage Inspection)"},
	{"eastPost", security, 1708.9,0,4204.0,-115},
	{"clerk", "imperial_senate_grounds_clerk", 1693.3,0,4208,90},
	{"petitioner", visitor, 1695.1,0,4208,-90, "Petitioner"},
	-- On the raised entrance terrace, clear of the portico and the door trigger.
	{"terracePost", security, 1709,0.5,4221,-170},
	{"terraceDelegate", senator, 1692,0.5,4219,68},
	{"terraceAide", staff, 1694,0.5,4219.8,-110},
}

-- A public apron and a secure landing establish travel direction without using player facing.
-- The three adjacent thresholds start at the same northing as the continuous fence.
local areas = {
	{"public", 1685.3, 4184, 1714.7, 4201.99, "onPublicSide"},
	{"secure", 1685.3, 4209, 1714.7, 4239, "onSecureSide"},
	{"westDetector", 1695.36, 4202, 1698.64, 4208.99, "onDetector"},
	{"eastDetector", 1702.36, 4202, 1705.64, 4208.99, "onDetector"},
	{"exit", 1687.4, 4202, 1691.10, 4208.99, "onExit"},
}
local bank = "object/tangible/terminal/terminal_bank.iff"
local announcement = "Proceed one at a time through the checkpoint, remove all weapons from your possession.   A safe deposit box is provided for your convenience.  Failure to comply will be met with strict reprocussions!"
local function dataKey(key) return "ImperialSenateGrounds:" .. key end


includeFile("cities/imperial_senate_square_groups.lua")
local squareGroups = ImperialSenateGrounds.squareGroups
local squareByKey = {}
for _, group in ipairs(squareGroups) do
	squareByKey[group.key] = group
	local count = #group.members
	local radius = count == 2 and 1.15 or 1.55
	for seat, member in ipairs(group.members) do
		local bearing = (group.heading + (seat - 1) * 360 / count) % 360
		local angle = math.rad(bearing)
		local key = "square:" .. group.key .. ":" .. seat
		member.postKey = dataKey("post:" .. key)
		table.insert(posts, {key, member[1], group.x + radius * math.sin(angle), group.height or 0,
			group.north + radius * math.cos(angle), bearing - 180, member[2]})
	end
end

function ImperialSenateGrounds:ensurePosts()
	for _, p in ipairs(posts) do
		local key = dataKey("post:" .. p[1])
		local current = getSceneObject(readData(key))
		if not current or CreatureObject(current):isDead() or SceneObject(current):getZoneName() ~= "coruscant" then
			local npc = spawnMobile("coruscant", p[2], 0, p[3], p[4], p[5], p[6], 0)
			if npc then
				writeData(key, SceneObject(npc):getObjectID())
				AiAgent(npc):addObjectFlag(AI_STATIONARY)
				if p[7] then self:setCustomName(npc, p[7]) end
				if p[8] then self:setMoodString(npc, p[8]) end
			end
		end
	end
end

function ImperialSenateGrounds:ensureCheckpoint()
	local bankKey = dataKey("deposit")
	if not getSceneObject(readData(bankKey)) then
		-- Both native display surfaces face local +Z. Turn them toward the public approach.
		local terminal = spawnSceneObject("coruscant", bank, 1700, 0, 4195, 0, 0, 0, 1, 0)
		if terminal then writeData(bankKey, SceneObject(terminal):getObjectID()) end
	end
	for _, a in ipairs(areas) do
		local key = dataKey("area:" .. a[1])
		if not getSceneObject(readData(key)) then
			local area = spawnRectangularActiveArea("coruscant", "object/active_area.iff", a[2], a[3], a[4], a[5], 0, 0)
			if area then
				createObserver(ENTEREDAREA, self.screenplayName, a[6], area)
				writeData(key, SceneObject(area):getObjectID())
			end
		end
	end
end

-- Use the existing grounds heartbeat for both maintenance and the shorter listening interval.
local function scheduleGroundsTick(self)
	self:checkSquareConversations()
	createEvent(5000, self.screenplayName, "checkSquareConversations", nil, "")
	createEvent(10000, self.screenplayName, "checkSquareConversations", nil, "")
	createEvent(15000, self.screenplayName, "announce", nil, "")
end

function ImperialSenateGrounds:start()
	if not isZoneEnabled("coruscant") then return end
	self:ensurePosts()
	self:ensureCheckpoint()
	self:ensureConcourse()
	if readData(dataKey("announcerRunning")) ~= 1 then
		writeData(dataKey("announcerRunning"), 1)
		scheduleGroundsTick(self)
	end
end

function ImperialSenateGrounds:announce()
	self:ensurePosts()
	self:ensureCheckpoint()
	self:ensureConcourse()
	local officer = getSceneObject(readData(dataKey("post:depositOfficer")))
	if officer and not CreatureObject(officer):isDead() and not CreatureObject(officer):isIncapacitated() then
		spatialChat(officer, announcement)
	end
	scheduleGroundsTick(self)
end

local function isGroundVisitor(p)
	if not p or not SceneObject(p):isPlayerCreature() then return false end
	local obj = SceneObject(p)
	local height = obj:getWorldPositionZ()
	return (obj:getParentID() == 0 or CreatureObject(p):isRidingMount()) and height >= -1 and height < 7
end

local senateBuildingId = 1493100288

-- Building-local positions on the two side strips of senate_concourse, at floor height zero.
local concoursePosts = {
	{"entryGuard", security, 5.4, -166, -125},
	{"middleGuard", security, -5.4, -140, 95},
	{"galleryGuard", security, -5.25, -114.5, 135},
	{"pamlo", "senate_concourse_pamlo", -5.25, -157.8, 4},
	{"breemu", "senate_concourse_breemu", -5.1, -155.8, -176},
	{"greyshade", "senate_concourse_greyshade", 5.25, -129.8, -4},
	{"marroi", "senate_concourse_marroi", 5.1, -127.8, 176},
}

-- Each exchange starts with the first senator and alternates. Delay is time to the next line.
local conversations = {
	{first = "pamlo", second = "breemu", scenes = {
		{
			{"A girl on Taris sent me a map of her school. She marked the spot where the roof leaks onto her desk.", "explain", 6200},
			{"May I borrow it? The minister has heard the estimate three times. He ought to see where she sits.", "rub_chin_thoughtful", 5800},
			{"You may have my copy. I promised her the original would go on my wall.", "nod_head_once"},
		}, {
			{"They've given the visitors from Humbarine the last row of the gallery again.", "look_left", 4900},
			{"I know. My mother is up there. If I start mumbling she'll cup a hand to her ear until I stop.", "explain", 6300},
			{"Would she consider doing that for the rest of us?", "nod_head_once"},
		},
	}},
	{first = "greyshade", second = "marroi", scenes = {
		{
			{"My freighter spent six days awaiting clearance. The inspector billed me for the use of his landing pad.", "shrug_shoulders", 5700},
			{"The pad I can understand. Who billed you for the six days?", "rub_chin_thoughtful", 4800},
			{"My captain. I paid her first.", "nod_head_once"},
		}, {
			{"You left the price off this copy, Senator.", "point_forward", 3700},
			{"Turn it over. There's a figure in pencil, in my own hand.", "explain", 4900},
			{"Ah. Now I understand why you wanted the pencil back.", "nod_head_once"},
		},
	}},
}

local function concourseCell()
	-- The snapshot assigns this ID to cell 1, the concourse. It may load after the grounds.
	local cell = getSceneObject(1493100289)
	if cell and SceneObject(cell):isCellObject() and SceneObject(cell):getParentID() == senateBuildingId then
		return cell
	end
end

local function canSpeak(p, cellID)
	return p and SceneObject(p):getParentID() == cellID
		and not CreatureObject(p):isDead() and not CreatureObject(p):isIncapacitated()
end

local function squareActor(member)
	local npc = getSceneObject(readData(member.postKey))
	if canSpeak(npc, 0) and SceneObject(npc):getZoneName() == "coruscant" then return npc end
end

local function hasSquareListener(anchor)
	for _, p in ipairs(SceneObject(anchor):getPlayersInRange(22) or {}) do
		if isGroundVisitor(p) then return true end
	end
	return false
end

function ImperialSenateGrounds:squareLine(anchor, args)
	if not anchor then return end
	local key, seat = args:match("^(%w+)/(%d+)$")
	local group = squareByKey[key]
	seat = tonumber(seat)
	if not group or not group.members[seat] or SceneObject(anchor):getObjectID() ~= readData(group.members[1].postKey) then return end
	if not canSpeak(anchor, 0) or SceneObject(anchor):getZoneName() ~= "coruscant" or not hasSquareListener(anchor) then return end

	local actors = {}
	for i, member in ipairs(group.members) do
		local actor = squareActor(member)
		if not actor or not SceneObject(anchor):isInRangeWithObject3d(actor, 5) then return end
		actors[i] = actor
	end
	local speaker = actors[seat]
	SceneObject(speaker):faceObject(actors[seat % #actors + 1], true)
	for i, actor in ipairs(actors) do
		if i ~= seat then SceneObject(actor):faceObject(speaker, true) end
	end
	local member = group.members[seat]
	CreatureObject(speaker):doAnimation(member[4])
	spatialChat(speaker, member[3])
	if seat < #actors then
		local delay = 1700 + 52 * #member[3]
		createEvent(delay, self.screenplayName, "squareLine", anchor, key .. "/" .. (seat + 1))
	end
end

function ImperialSenateGrounds:checkSquareConversations()
	local now = getTimestampMilli()
	for _, group in ipairs(squareGroups) do
		local quietUntil = dataKey("squareQuiet:" .. group.key)
		if now >= readData(quietUntil) then
			local anchor = squareActor(group.members[1])
			if anchor and AiAgent(anchor):getNumberOfPlayersInRange() > 0 and hasSquareListener(anchor) then
				writeData(quietUntil, now + math.random(180000, 300000))
				createEvent(math.random(350, 1400), self.screenplayName, "squareLine", anchor, group.key .. "/1")
			end
		end
	end
end

local function hasHallListener(p, cellID)
	for _, player in ipairs(SceneObject(p):getPlayersInRange(14) or {}) do
		if SceneObject(player):getParentID() == cellID then return true end
	end
	return false
end

function ImperialSenateGrounds:concourseLine(first, args)
	local pairIndex, sceneIndex, lineIndex, partnerID = args:match("^(%d+)/(%d+)/(%d+)/(%d+)$")
	local pair = conversations[tonumber(pairIndex)]
	if not pair or not first then return end
	local second = getSceneObject(tonumber(partnerID))
	local cell = concourseCell()
	if not cell then return end
	local cellID = SceneObject(cell):getObjectID()
	if not canSpeak(first, cellID) or not canSpeak(second, cellID) or not hasHallListener(first, cellID) then return end
	local scene = pair.scenes[tonumber(sceneIndex)]
	local n = tonumber(lineIndex)
	local line = scene[n]
	local speaker, listener = first, second
	if n % 2 == 0 then speaker, listener = second, first end
	SceneObject(speaker):faceObject(listener, true)
	CreatureObject(speaker):doAnimation(line[2])
	spatialChatInCell(speaker, line[1], "say")
	if scene[n + 1] then
		createEvent(line[3], self.screenplayName, "concourseLine", first,
			pairIndex .. "/" .. sceneIndex .. "/" .. (n + 1) .. "/" .. partnerID)
	end
end

function ImperialSenateGrounds:ensureConcourse()
	local cell = concourseCell()
	if not cell then return end
	local cellID = SceneObject(cell):getObjectID()
	local actors = {}
	for _, post in ipairs(concoursePosts) do
		local key = dataKey("concourse:" .. post[1])
		local npc = getSceneObject(readData(key))
		if not npc or CreatureObject(npc):isDead() then
			npc = spawnMobile("coruscant", post[2], 0, post[3], 0, post[4], post[5], cellID)
			if npc then
				writeData(key, SceneObject(npc):getObjectID())
				AiAgent(npc):addObjectFlag(AI_STATIONARY)
			end
		end
		actors[post[1]] = npc
	end

	local now = getTimestampMilli()
	if now < readData(dataKey("hallQuietUntil")) then return end
	for i, pair in ipairs(conversations) do
		local first, second = actors[pair.first], actors[pair.second]
		local nextTalk = dataKey("nextTalk:" .. pair.first)
		if now >= readData(nextTalk) and canSpeak(first, cellID) and canSpeak(second, cellID) and hasHallListener(first, cellID) then
			local topic = dataKey("topic:" .. pair.first)
			local scene = readData(topic) % #pair.scenes + 1
			writeData(topic, scene)
			writeData(dataKey("hallQuietUntil"), now + 22000)
			writeData(nextTalk, now + math.random(90000, 125000))
			self:concourseLine(first, i .. "/" .. scene .. "/1/" .. SceneObject(second):getObjectID())
			return
		end
	end
end

-- The entrance vestibule uses outdoor world coordinates up to the concourse portal.
local function insideSenateCheckpoint(p)
	local obj = SceneObject(p)
	if obj:getZoneName() ~= "coruscant" then return false end
	if obj:getParentID() ~= 0 and not CreatureObject(p):isRidingMount() then
		local building = obj:getRootParent()
		return building ~= nil and SceneObject(building):getObjectID() == senateBuildingId
	end

	local x, north, height = obj:getWorldPositionX(), obj:getWorldPositionY(), obj:getWorldPositionZ()
	local forecourt = x >= 1685.5 and x <= 1714.5
		and north >= 4202 and north <= 4238 and height >= -1 and height < 7
	local vestibule = x >= 1694 and x <= 1708
		and north >= 4233 and north <= 4263.21 and height >= 0 and height <= 9.5
	return forecourt or vestibule
end

local function sideKey(p) return dataKey("side:" .. SceneObject(p):getObjectID()) end

function ImperialSenateGrounds:onPublicSide(_, p)
	if isGroundVisitor(p) then writeData(sideKey(p), 1) end
	return 0
end

function ImperialSenateGrounds:onSecureSide(_, p)
	if isGroundVisitor(p) then writeData(sideKey(p), 2) end
	return 0
end

local function entering(p)
	if not isGroundVisitor(p) then return false end
	local key = sideKey(p)
	local side = readData(key)
	writeData(key, 2)
	return side == 1 or (side == 0 and SceneObject(p):getWorldPositionY() < 4205.5), side == 1
end

local function deadline(self, p)
	return tonumber(readScreenPlayData(p, self.screenplayName, "inspectionDue"))
end

local function clearInspection(self, p)
	deleteScreenPlayData(p, self.screenplayName, "inspectionDue")
	deleteScreenPlayData(p, self.screenplayName, "concealed")
end

local function report(p)
	if CreatureObject(p):reportSenateCheckpointOffense() then
		CreatureObject(p):sendSystemMessage("Senate Security: Halt. City authorities have been alerted.")
		return true
	end
	return false
end

function ImperialSenateGrounds:onExit(_, p)
	if entering(p) then
		CreatureObject(p):sendSystemMessage("Senate Security: This passage is exit only. Do not enter.")
		if report(p) and deadline(self, p) then clearInspection(self, p) end
	end
	return 0
end

function ImperialSenateGrounds:onDetector(_, p)
	local inbound, fromPublicSide = entering(p)
	if not inbound then return 0 end
	local player = CreatureObject(p)
	player:playMusicMessage("sound/item_bioscanner_complete.snd")
	local due = deadline(self, p)
	if due and getTimestampMilli() >= due then
		if not fromPublicSide then
			self:checkCompliance(p, tostring(due))
			return 0
		end
		-- A late timer must not carry an expired warning across a fresh public-side entry.
		clearInspection(self, p)
		due = nil
	end
	local prior
	if due then prior = readScreenPlayData(p, self.screenplayName, "concealed") == "1" end
	local illicit, armed, concealed = player:getCheckpointInspection(prior)
	if illicit == nil then
		player:sendSystemMessage("Senate Security: Scanner offline. Please wait outside the checkpoint.")
		return 0
	end
	if not illicit and not armed then
		if due then clearInspection(self, p) end
		player:sendSystemMessage("Senate Security: Scan complete. You may proceed.")
		return 0
	end
	if not due then
		due = getTimestampMilli() + 20000
		writeScreenPlayData(p, self.screenplayName, "inspectionDue", tostring(due))
		writeScreenPlayData(p, self.screenplayName, "concealed", concealed and "1" or "0")
		createEvent(20000, self.screenplayName, "checkCompliance", p, tostring(due))
	end
	local items = (illicit and armed and "Weapons and contraband") or (armed and "Weapons") or "Contraband"
	local seconds = math.max(0, math.ceil((due - getTimestampMilli()) / 1000))
	player:sendSystemMessage("Senate Security: " .. items .. " detected. Return outside and deposit the items in the bank before entering. You have " .. seconds .. " seconds to clear the checkpoint.")
	return 0
end

function ImperialSenateGrounds:checkCompliance(p, token)
	local due = tonumber(token)
	if not p or not due or deadline(self, p) ~= due then return end
	local remaining = due - getTimestampMilli()
	if remaining > 0 then
		createEvent(remaining, self.screenplayName, "checkCompliance", p, token)
		return
	end
	if not insideSenateCheckpoint(p) then
		clearInspection(self, p)
		if SceneObject(p):getZoneName() == "coruscant" then
			CreatureObject(p):sendSystemMessage("Senate Security: Warning cleared. Deposit any restricted items before re-entering.")
		end
		return
	end
	local concealed = readScreenPlayData(p, self.screenplayName, "concealed") == "1"
	local illicit, armed = CreatureObject(p):getCheckpointInspection(concealed)
	if illicit == nil then
		createEvent(2000, self.screenplayName, "checkCompliance", p, token)
	elseif not illicit and not armed then
		clearInspection(self, p)
		CreatureObject(p):sendSystemMessage("Senate Security: Deposit confirmed. You may use either screening lane.")
	elseif report(p) then
		clearInspection(self, p)
	elseif not CreatureObject(p):isDead() and not CreatureObject(p):isIncapacitated() then
		createEvent(5000, self.screenplayName, "checkCompliance", p, token)
	end
end

function ImperialSenateGrounds:playerLoggedIn(p)
	local due = deadline(self, p)
	if due then
		createEvent(math.max(1, due-getTimestampMilli()), self.screenplayName, "checkCompliance", p, tostring(due))
	end
end
