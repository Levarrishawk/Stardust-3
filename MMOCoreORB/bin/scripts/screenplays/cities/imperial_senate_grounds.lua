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

function ImperialSenateGrounds:start()
	if not isZoneEnabled("coruscant") then return end
	self:ensurePosts()
	self:ensureCheckpoint()
	if readData(dataKey("announcerRunning")) ~= 1 then
		writeData(dataKey("announcerRunning"), 1)
		createEvent(15000, self.screenplayName, "announce", nil, "")
	end
end

function ImperialSenateGrounds:announce()
	self:ensurePosts()
	self:ensureCheckpoint()
	local officer = getSceneObject(readData(dataKey("post:depositOfficer")))
	if officer and not CreatureObject(officer):isDead() and not CreatureObject(officer):isIncapacitated() then
		spatialChat(officer, announcement)
	end
	createEvent(15000, self.screenplayName, "announce", nil, "")
end

local function isGroundVisitor(p)
	if not p or not SceneObject(p):isPlayerCreature() then return false end
	local obj = SceneObject(p)
	local height = obj:getWorldPositionZ()
	return (obj:getParentID() == 0 or CreatureObject(p):isRidingMount()) and height >= -1 and height < 7
end

-- The entrance vestibule uses outdoor world coordinates up to the concourse portal.
local senateBuildingId = 1493100288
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
