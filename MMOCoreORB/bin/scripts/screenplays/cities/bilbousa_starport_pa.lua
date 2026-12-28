-- A single station clock serves everyone in Bilbousa's starport.
BilbousaStarportPA = ScreenPlay:new {
	numberOfActs = 1,
	screenplayName = "BilbousaStarportPA"
}
registerScreenPlay("BilbousaStarportPA", true)

local starportID = 390000001
local intervalMs = 5 * 60 * 1000
local durationMs = 64279
local dueKey = "BilbousaStarportPA:due"
local listenerPrefix = "BilbousaStarportPA:listener:"

local function schedule(name)
	local due = getTimestampMilli() + intervalMs
	writeData(dueKey, due)
	createEvent(intervalMs, name, "announce", nil, tostring(due))
end

function BilbousaStarportPA:start()
	if isZoneEnabled("hutta") and readData(dueKey) <= getTimestampMilli() then
		schedule(self.screenplayName)
	end
end

local function online(pPlayer)
	local pGhost = CreatureObject(pPlayer):getPlayerObject()
	return pGhost and PlayerObject(pGhost):isOnline()
end

local function playForOccupant(pPlayer, cellID, endsAt)
	if not pPlayer then return end
	local player = SceneObject(pPlayer)
	if not player:isPlayerCreature() or player:getParentID() ~= cellID or player:getZoneName() ~= "hutta" or not online(pPlayer) then return end

	-- A passenger can move into another room during the scan.
	local key = listenerPrefix .. player:getObjectID()
	if readData(key) == endsAt then return end
	writeData(key, endsAt)
	CreatureObject(pPlayer):playMusicMessage("sound/hutt_spaceport_pa.snd")
end

function BilbousaStarportPA:announce(_, token)
	if tonumber(token) ~= readData(dueKey) then return end
	if not isZoneEnabled("hutta") then
		deleteData(dueKey)
		return
	end
	-- Keep the clock running even if the building or its occupants are unavailable.
	schedule(self.screenplayName)
	local pPort = getSceneObject(starportID)
	if not pPort or not SceneObject(pPort):isBuildingObject() or SceneObject(pPort):getZoneName() ~= "hutta" then return end
	if not hasObserver(EXITEDBUILDING, self.screenplayName, "onExit", pPort) then
		createObserver(EXITEDBUILDING, self.screenplayName, "onExit", pPort)
	end

	-- These 16 snapshot cells include the foyers, ticket desks, arrivals and departures.
	local endsAt = getTimestampMilli() + durationMs
	for cellID = 390000002, 390000017 do
		local pCell = getSceneObject(cellID)
		if pCell and SceneObject(pCell):isCellObject() and SceneObject(pCell):getParentID() == starportID then
			-- SceneObject is rebound for each occupant. Keep the room on a separate handle.
			local cell = SceneObject1(pCell)
			local i = 0
			while i < cell:getContainerObjectsSize() do
				playForOccupant(cell:getContainerObject(i), cellID, endsAt)
				i = i + 1
			end
		end
	end
end

function BilbousaStarportPA:onExit(pPort, pPlayer)
	if not pPort or SceneObject(pPort):getObjectID() ~= starportID or not pPlayer or not SceneObject(pPlayer):isPlayerCreature() then return 0 end
	local key = listenerPrefix .. SceneObject(pPlayer):getObjectID()
	local endsAt = readData(key)
	if endsAt > 0 then
		deleteData(key)
		-- Replacing the active scripted sound fades it out. Only do this during this announcement.
		if getTimestampMilli() < endsAt and online(pPlayer) then
			CreatureObject(pPlayer):playMusicMessage("sound/hutt_spaceport_pa_stop.snd")
		end
	end
	return 0
end
