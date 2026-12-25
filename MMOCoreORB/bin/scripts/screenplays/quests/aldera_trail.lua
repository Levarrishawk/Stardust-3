-- One escort per owner. A missing live encounter can be restarted
-- from any trail post. The escort ID invalidates old timer callbacks.
local function key(owner) return "AlderaStories:trail:" .. owner .. ":" end
local function killKey(id) return "AlderaStories:tiger:" .. id end
local walking = {station = true, bell = true, defend = true}

local function animal(id, template)
	local p = id ~= 0 and getSceneObject(id)
	if p and SceneObject(p):isAiAgent() and AiAgent(p):getCreatureTemplateName() == template
		and SceneObject(p):getZoneName() == "alderaan" and not CreatureObject(p):isDead() then return p end
end

local function escort(owner)
	return animal(readData(key(owner) .. "nerf"), "aldera_trail_nerf")
end

-- The journal clock follows the existing three-second escort checks.
local interval, limit = 3, 300
function AlderaStories:trailSeconds(p, state)
	if walking[state] then
		return math.max(0, readData(key(SceneObject(p):getObjectID()) .. "deadline") - getTimestamp())
	end
end

function AlderaStories:fallenTigers(p)
	return readData(key(SceneObject(p):getObjectID()) .. "down")
end

function AlderaStories:lostTrail(p)
	return walking[self:stage(p, "old")] and not escort(SceneObject(p):getObjectID())
end

function AlderaStories:clearTrail(owner)
	local prefix = key(owner)
	local nerf = escort(owner)
	deleteData(prefix .. "nerf")
	deleteData(prefix .. "deadline")
	deleteData(prefix .. "down")
	if nerf then
		AiAgent(nerf):setFollowObject(nil)
		SceneObject(nerf):destroyObjectFromWorld()
	end
	for i = 1, 2 do
		local id = readData(prefix .. i)
		if id ~= 0 then
			deleteData(prefix .. i)
			deleteData(killKey(id))
			local tiger = animal(id, "aldera_trail_tiger")
			if tiger then SceneObject(tiger):destroyObjectFromWorld() end
		end
	end
end

function AlderaStories:resetTrail(p)
	self:clearTrail(SceneObject(p):getObjectID())
	CreatureObject(p):sendSystemMessage("Mallow has gone back to the orchard. Whistle for her again at the cart.")
	self:advance(p, "old", "orchard")
end

-- Surveyed dry ground inside Aldera's no-build ring. The generic spawn
-- search needs 20 m clearance, including from the cart and station props.
local function trailAnimal(p, template, x, y, heading)
	local h = getTerrainHeight(p, x, y)
	if h and h > 0 then return spawnMobile("alderaan", template, 0, x, h, y, heading, 0) end
end

local function summon(p)
	local nerf = trailAnimal(p, "aldera_trail_nerf", 386, -1454, 220)
	if not nerf then return false end
	local owner = SceneObject(p):getObjectID()
	local id = SceneObject(nerf):getObjectID()
	writeData(key(owner) .. "nerf", id)
	writeData(key(owner) .. "deadline", getTimestamp() + limit * interval)
	local agent = AiAgent(nerf)
	agent:removeObjectFlag(AI_STATIONARY)
	agent:addObjectFlag(AI_NOAIAGGRO)
	agent:addObjectFlag(AI_ESCORT)
	agent:addObjectFlag(AI_FOLLOW)
	agent:setFollowObject(p)
	agent:setMovementState(AI_FOLLOWING)
	agent:setAITemplate()
	createEvent(interval * 1000, "AlderaStories", "checkTrail", nil, owner .. ":" .. id .. ":0")
	return true
end

-- Observe the two specific attackers. Party members can help, but a
-- different player's encounter or a wild vorn never supplies credit.
function AlderaStories:tigerDown(victim, attacker)
	if victim and attacker then
		local flag = killKey(SceneObject(victim):getObjectID())
		if readData(flag) == 1 then writeData(flag, 2) end
	end
	return 1
end

local function ambush(p)
	local prefix = key(SceneObject(p):getObjectID())
	local pack = {}
	for i, at in ipairs({{212, -1480, 65}, {222, -1460, 170}}) do
		local mob = trailAnimal(p, "aldera_trail_tiger", at[1], at[2], at[3])
		if not mob then return false end
		local id = SceneObject(mob):getObjectID()
		writeData(prefix .. i, id)
		writeData(killKey(id), 1)
		createObserver(OBJECTDESTRUCTION, "AlderaStories", "tigerDown", mob)
		pack[i] = mob
	end
	AlderaStories:advance(p, "old", "defend")
	for _, mob in ipairs(pack) do AiAgent(mob):setDefender(p) end
	return true
end

function AlderaStories:walkTrail(p, name)
	local owner = SceneObject(p):getObjectID()
	local player = CreatureObject(p)
	if name == "charter" then
		player:sendSystemMessage("Under the cap, two family seals frame a charter. You take a rubbing of the flood clause and both signatures.")
		self:advance(p, "old", "hearing")
		return
	end
	if player:isRidingMount() then
		player:sendSystemMessage("Dismount first. Mallow only follows people on foot.")
		return
	end
	if name == "orchard" then
		if escort(owner) then return end
		if not summon(p) then
			player:sendSystemMessage("No answer from the pasture. Try whistling again.")
			return
		end
		player:sendSystemMessage("The hoofprints pass straight through the fallen fruit. Mallow noses your pocket and falls into step.")
		self:advance(p, "old", "station")
		return
	end
	local nerf = escort(owner)
	if not nerf then self:resetTrail(p) return end
	if SceneObject(p):getDistanceTo3d(nerf) > 14 then
		player:sendSystemMessage("Wait for Mallow to catch up. If you lose her, return to the orchard.")
		return
	end
	if name == "station" then
		player:sendSystemMessage("The grower's leaf and the rancher's horn share one brand. Mallow turns toward a second post. Something has clawed the wood.")
		self:advance(p, "old", "bell")
	elseif name == "bell" and not ambush(p) then
		self:resetTrail(p)
	end
end

function AlderaStories:checkTrail(_, args)
	local owner, id, ticks = args:match("^(%d+):(%d+):(%d+)$")
	if not owner or readData(key(owner) .. "nerf") ~= tonumber(id) then return end
	local p = getSceneObject(tonumber(owner))
	local ghost = p and SceneObject(p):isPlayerCreature() and CreatureObject(p):getPlayerObject()
	if not ghost or not PlayerObject(ghost):isOnline() then
		self:clearTrail(owner)
		return
	end
	local state = self:stage(p, "old")
	-- Fifteen minutes on foot, with room to kite both tigers within the valley.
	if not walking[state] then self:clearTrail(owner) return end
	local nerf = escort(owner)
	local player = CreatureObject(p)
	if not nerf or SceneObject(p):getZoneName() ~= "alderaan" or SceneObject(p):getParentID() ~= 0
		or player:isDead() or player:isRidingMount() or tonumber(ticks) >= limit
		or SceneObject(p):getDistanceTo3d(nerf) > 64 or SceneObject(p):getWorldPositionX() > 480
		or SceneObject(p):getWorldPositionX() < 140 or math.abs(SceneObject(p):getWorldPositionY() + 1474) > 120 then
		self:resetTrail(p)
		return
	end
	if state == "defend" then
		if math.abs(SceneObject(p):getWorldPositionX() - 224) > 80 or math.abs(SceneObject(p):getWorldPositionY() + 1474) > 80 then
			self:resetTrail(p)
			return
		end
		local down = 0
		for i = 1, 2 do
			local tiger = readData(key(owner) .. i)
			if readData(killKey(tiger)) == 2 then
				down = down + 1
			elseif not animal(tiger, "aldera_trail_tiger") then
				self:resetTrail(p)
				return
			end
		end
		if down ~= self:fallenTigers(p) then
			writeData(key(owner) .. "down", down)
			self:tigerCount(p, down)
		end
		if down == 2 and not player:isIncapacitated() then
			self:clearTrail(owner)
			player:sendSystemMessage("Mallow answers a distant calf and heads home. You spot the last boundary post to the north.")
			self:advance(p, "old", "charter")
			return
		end
	end
	createEvent(interval * 1000, self.screenplayName, "checkTrail", nil, owner .. ":" .. id .. ":" .. (tonumber(ticks) + 1))
end
