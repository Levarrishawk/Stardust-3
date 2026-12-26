-- Dispatch numbers and positions live on the player. Only temporary object IDs
-- go into the shared director map. A replacement scene gets a fresh anchor ID.
local World = {}
local zone = "chandrila"
local props = {
	post = "object/tangible/furniture/all/frn_all_data_terminal_free_s2.iff",
	case = "object/tangible/furniture/plain/plain_chest_s01.iff"
}

local function matches(o, site)
	if not o or SceneObject(o):getZoneName() ~= zone or SceneObject(o):getParentID() ~= 0 then return false end
	local path = props[site[1]]
	if path then return SceneObject(o):getTemplateObjectPath() == path end
	return SceneObject(o):isAiAgent() and AiAgent(o):getCreatureTemplateName() == "chandrila_rescue_" .. site[1]
end

function World.find(run, slot)
	local site = run.job.sites[slot]
	if not site then return end
	local id = readData(run.prefix .. slot)
	local o = id ~= 0 and getSceneObject(id)
	if matches(o, site) and (props[site[1]] or not CreatureObject(o):isDead()) then return o end
end

function World.remove(run, slot)
	local key = run.prefix .. slot
	local id = readData(key)
	local o = id ~= 0 and getSceneObject(id)
	deleteData(key)
	if matches(o, run.job.sites[slot]) then
		if not props[run.job.sites[slot][1]] then AiAgent(o):setFollowObject(nil) end
		SceneObject(o):destroyObjectFromWorld()
	end
end

function World.clear(run)
	for slot in pairs(run.job.sites) do World.remove(run, slot) end
	for _, k in ipairs({"anchor", "last", "confirm", "following"}) do deleteData(run.prefix .. k) end
end

local function coords(run, site)
	local i = run.variant[1] == 2 and site[5] and 5 or 3
	return run.x + site[i], run.y + site[i+1]
end

-- Use the native unforced area check for water, cities, no-build zones,
-- clearance and slope. Reject the (0,0,0) sentinel and check each actual floor.
local function checkArea(run, point)
	if not point or not point[3] or point[1] == 0 or point[3] == 0 or point[2] <= 0 then return false end
	local distance = math.sqrt((point[1] - run.post.x)^2 + (point[3] - run.post.y)^2)
	if distance < run.min or distance > run.max then return false end
	run.x, run.y = point[1], point[3]
	for _, site in pairs(run.job.sites) do
		local x, y = coords(run, site)
		-- The area scan checks water only at its centre. A dry junction
		-- can still put one of the two approaches in a river.
		local spot = getSpawnArea(zone, x, y, 0, 0, 1, 8, false)
		if not spot or not spot[2] or spot[2] <= 0 then return false end
		local h = getWorldFloor(x, y, zone)
		if not h or h <= 0 or math.abs(h - point[2]) > 8 then return false end
	end
	return true
end

local function locate(run)
	if run.x and run.y and checkArea(run, getSpawnArea(zone, run.x, run.y, 0, 0, 20, 8, false)) then
		return true
	end
	for _ = 1, 3 do
		if checkArea(run, getSpawnArea(zone, run.post.x, run.post.y, run.min + 25, run.max - 25, 20, 8, false)) then
			return true
		end
	end
	return false
end

local function place(run, slot)
	local site = run.job.sites[slot]
	local x, y = coords(run, site)
	if slot == "guest" and run.task[1] == "shelter" then
		-- Rebuild the walking pair at their last checkpoint after a disconnect.
		x, y = coords(run, run.job.sites.mid)
		y = y + 2
	end
	local h = getWorldFloor(x, y, zone)
	if not h or h <= 0 then return false end
	local model, label = props[site[1]], site[2]
	local o
	if model then
		o = spawnSceneObject(zone, model, x, h, y, 0, math.rad(180))
	else
		o = spawnMobile(zone, "chandrila_rescue_" .. site[1], 0, x, h, y, 180, 0)
		if o then
			AiAgent(o):addObjectFlag(AI_NOAIAGGRO)
			AiAgent(o):addObjectFlag(AI_STATIONARY)
			label = (slot == "second" and "Liri" or run.variant[5]) .. " (" .. label .. ")"
		end
	end
	if not matches(o, site) then
		if o then SceneObject(o):destroyObjectFromWorld() end
		return false
	end
	SceneObject(o):setCustomObjectName(label)
	SceneObject(o):setObjectMenuComponent("ChandrilaRescueMenu")
	writeData(run.prefix .. slot, SceneObject(o):getObjectID())
	return true
end

-- Hide the passenger until the player identifies the correct location.
local function needed(run, slot)
	if slot ~= "guest" and slot ~= "second" then return true end
	for i, row in ipairs(run.job.tasks) do
		if row[4] == slot then return run.step >= i end
	end
	return false
end

function World.restore(run)
	if not isZoneEnabled(zone) then return false end
	local new = readData(run.prefix .. "anchor") == 0
	if new and not locate(run) then return false end
	local anchor
	for slot in pairs(run.job.sites) do
		if needed(run, slot) then
			if not World.find(run, slot) then
				World.remove(run, slot)
				if slot == "guest" then deleteData(run.prefix .. "following") end
				if not place(run, slot) then
					World.clear(run)
					return false
				end
			end
			if not anchor and props[run.job.sites[slot][1]] then anchor = readData(run.prefix .. slot) end
		end
	end
	if new then
		writeData(run.prefix .. "anchor", anchor)
		createEvent(60000, "ChandrilaKettle", "checkSite", nil, run.owner .. ":" .. run.number .. ":" .. run.index .. ":" .. anchor)
	end
	writeData(run.prefix .. "last", getTimestamp())
	return true
end

function World.follow(run, p)
	local guest = World.find(run, "guest")
	if not guest then return false end
	local agent = AiAgent(guest)
	agent:removeObjectFlag(AI_STATIONARY)
	agent:addObjectFlag(AI_ESCORT)
	agent:addObjectFlag(AI_FOLLOW)
	agent:setFollowObject(p)
	agent:setMovementState(AI_FOLLOWING)
	agent:setAITemplate()
	writeData(run.prefix .. "following", SceneObject(guest):getObjectID())
	return true
end

function World.stop(run)
	local guest = World.find(run, "guest")
	if guest then
		local agent = AiAgent(guest)
		agent:setFollowObject(nil)
		agent:removeObjectFlag(AI_FOLLOW)
		agent:removeObjectFlag(AI_ESCORT)
		agent:addObjectFlag(AI_STATIONARY)
		agent:setAITemplate()
	end
	deleteData(run.prefix .. "following")
end

function World.close(run, p)
	local guest = World.find(run, "guest")
	return guest and SceneObject(p):getDistanceTo3d(guest) <= 10
end

function World.identify(run, p, item)
	if not item or not p or not SceneObject(p):isPlayerCreature() or not CreatureObject(p):getPlayerObject()
			or CreatureObject(p):isDead() or CreatureObject(p):isIncapacitated() or CreatureObject(p):isInCombat()
			or SceneObject(p):getZoneName() ~= zone or SceneObject(p):getParentID() ~= 0
			or SceneObject(p):getDistanceTo3d(item) > 6 then return end
	for slot in pairs(run.job.sites) do
		if readData(run.prefix .. slot) == SceneObject(item):getObjectID() and World.find(run, slot) then return slot end
	end
end

return World
