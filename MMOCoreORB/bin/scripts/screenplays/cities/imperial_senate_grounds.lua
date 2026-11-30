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
	{"queueVisitor", visitor, 1695.8,0,4193.5,-40},
	{"queueCourier", staff, 1706.8,0,4194.8,-38, "Diplomatic Courier"},
	{"westPost", security, 1694.6,0,4202.6,100},
	{"inspection", security, 1701.3,0,4203.4,-94, "Senate Security (Baggage Inspection)"},
	{"eastPost", security, 1708.8,0,4201.5,-85},
	{"clerk", "imperial_senate_grounds_clerk", 1690,0,4206,90},
	{"petitioner", visitor, 1691.8,0,4206,-90, "Petitioner"},
	-- On the raised entrance terrace, clear of the portico and the door trigger.
	{"terracePost", security, 1709,0.5,4221,-170},
	{"terraceDelegate", senator, 1692,0.5,4219,68},
	{"terraceAide", staff, 1694,0.5,4219.8,-110},
}

-- Centers of the two walk-through arches in the Coruscant snapshot.
local laneCenters = {1697, 1704}

function ImperialSenateGrounds:start()
	if not isZoneEnabled("coruscant") then return end
	local retry = false
	for _, p in ipairs(posts) do
		local key = self.screenplayName .. ":post:" .. p[1]
		if not getSceneObject(readData(key)) then
			local npc = spawnMobile("coruscant", p[2], 0, p[3], p[4], p[5], p[6], 0)
			if npc then
				writeData(key, SceneObject(npc):getObjectID())
				AiAgent(npc):addObjectFlag(AI_STATIONARY)
				if p[7] then self:setCustomName(npc, p[7]) end
				if p[8] then self:setMoodString(npc, p[8]) end
			else
				retry = true
			end
		end
	end
	for _, x in ipairs(laneCenters) do
		local key = self.screenplayName .. ":scanner:" .. x
		if not getSceneObject(readData(key)) then
			local area = spawnRectangularActiveArea("coruscant", "object/active_area.iff",
				x - 1.27, 4201.15, x + 1.27, 4202.85, 0, 0)
			if area then
				createObserver(ENTEREDAREA, self.screenplayName, "screenVisitor", area)
				writeData(key, SceneObject(area):getObjectID())
			else
				retry = true
			end
		end
	end
	if retry then createEvent(60000, self.screenplayName, "start", nil, "") end
end

function ImperialSenateGrounds:screenVisitor(pArea, pObject)
	if pObject and SceneObject(pObject):isPlayerCreature() and SceneObject(pObject):getParentID() == 0 then
		local height = SceneObject(pObject):getPositionZ()
		if height >= -0.5 and height < 3.08 then
			CreatureObject(pObject):playMusicMessage("sound/item_bioscanner_complete.snd")
			CreatureObject(pObject):sendSystemMessage("Senate Security: Scan complete. Please collect your belongings.")
		end
	end
	return 0
end
