CityAuthorityScreenPlay.huttaPrison = {
	buildingID = 390000155,
	intercomTemplate = "object/tangible/dungeon/keypad_terminal.iff",
	releaseDestination = { zone = "hutta", x = -767, z = 80, y = 1418, cellID = 0, heading = 0 },
	cells = {
		{
			cellID = 390000181,
			prisoner = { x = -32.45, z = 0.2, y = 78.32, heading = 7 },
			overflow = { x = -34.40, z = 0.2, y = 78.50, heading = 72 },
			intercom = { x = -32.45, z = 1.55, y = 79.37, heading = 180 },
		},
		{
			cellID = 390000182,
			prisoner = { x = -39.90, z = 0.2, y = 78.65, heading = 47 },
			overflow = { x = -38.20, z = 0.2, y = 78.74, heading = -69 },
			intercom = { x = -39.45, z = 1.55, y = 79.37, heading = 180 },
		},
		{
			cellID = 390000183,
			prisoner = { x = -32.40, z = 0.2, y = 86.68, heading = -173 },
			overflow = { x = -33.50, z = 0.2, y = 87.00, heading = 139 },
			intercom = { x = -32.40, z = 1.55, y = 85.63, heading = 0 },
		},
		{
			cellID = 390000184,
			prisoner = { x = -39.40, z = 0.2, y = 86.68, heading = -173 },
			overflow = { x = -38.10, z = 0.2, y = 86.60, heading = -119 },
			intercom = { x = -39.40, z = 1.55, y = 85.63, heading = 0 },
		},
		{
			cellID = 390000185,
			prisoner = { x = -8.35, z = 0.2, y = 78.32, heading = 7 },
			overflow = { x = -9.90, z = 0.2, y = 78.30, heading = 62 },
			intercom = { x = -8.35, z = 1.55, y = 79.37, heading = 180 },
		},
		{
			cellID = 390000186,
			prisoner = { x = -14.60, z = 0.2, y = 78.45, heading = -35 },
			overflow = { x = -15.70, z = 0.2, y = 78.50, heading = 42 },
			intercom = { x = -15.20, z = 1.55, y = 79.37, heading = 180 },
		},
		{
			cellID = 390000187,
			prisoner = { x = -8.28, z = 0.2, y = 86.68, heading = -173 },
			overflow = { x = -9.40, z = 0.2, y = 86.40, heading = 119 },
			intercom = { x = -8.28, z = 1.55, y = 85.63, heading = 0 },
		},
		{
			cellID = 390000188,
			prisoner = { x = -15.65, z = 0.2, y = 86.68, heading = -173 },
			overflow = { x = -14.60, z = 0.2, y = 87.10, heading = -138 },
			intercom = { x = -15.65, z = 1.55, y = 85.63, heading = 0 },
		},
	},
}

function CityAuthorityScreenPlay:getHuttaPrisonCell(cellID)
	local pCell = getSceneObject(cellID)
	if (pCell ~= nil and SceneObject(pCell):isCellObject() and
			SceneObject(pCell):getZoneName() == "hutta" and
			SceneObject(pCell):getParentID() == self.huttaPrison.buildingID) then
		return pCell
	end
	return nil
end

function CityAuthorityScreenPlay:getHuttaArrestDestination()
	self:spawnHuttaIntercoms()
	local pBuilding = getSceneObject(self.huttaPrison.buildingID)
	if (pBuilding == nil or SceneObject(pBuilding):getZoneName() ~= "hutta") then
		return nil
	end
	local populations = {}
	for _, pPlayer in ipairs(SceneObject(pBuilding):getPlayersInRange(200) or {}) do
		local cellID = SceneObject(pPlayer):getParentID()
		populations[cellID] = (populations[cellID] or 0) + 1
	end

	local destination, lowestPopulation
	for _, cell in ipairs(self.huttaPrison.cells) do
		local pCell = self:getHuttaPrisonCell(cell.cellID)
		local pIntercom = getSceneObject(readData(self.screenplayName .. ":huttaIntercom:" .. cell.cellID))
		if (pCell ~= nil and pIntercom ~= nil and SceneObject(pIntercom):getParentID() == cell.cellID and
				SceneObject(pIntercom):getTemplateObjectPath() == self.huttaPrison.intercomTemplate) then
			local population = populations[cell.cellID] or 0
			if (lowestPopulation == nil or population < lowestPopulation) then
				local position = population == 0 and cell.prisoner or cell.overflow
				destination = { zone = "hutta", cellID = cell.cellID,
						x = position.x, z = position.z, y = position.y, heading = position.heading }
				lowestPopulation = population
			end
		end
	end
	return destination
end

function CityAuthorityScreenPlay:spawnHuttaIntercoms()
	for _, cell in ipairs(self.huttaPrison.cells) do
		if (self:getHuttaPrisonCell(cell.cellID) ~= nil) then
			local key = self.screenplayName .. ":huttaIntercom:" .. cell.cellID
			local pIntercom = getSceneObject(readData(key))
			if (pIntercom == nil or SceneObject(pIntercom):getParentID() ~= cell.cellID or
					SceneObject(pIntercom):getTemplateObjectPath() ~= self.huttaPrison.intercomTemplate) then
				local position = cell.intercom
				pIntercom = spawnSceneObject("hutta", self.huttaPrison.intercomTemplate,
						position.x, position.z, position.y, cell.cellID, math.rad(position.heading))
			end
			if (pIntercom ~= nil) then
				SceneObject(pIntercom):setCustomObjectName("Hutt Cartel Detention Intercom")
				SceneObject(pIntercom):setObjectMenuComponent("CityAuthorityHuttaIntercom")
				writeData(key, SceneObject(pIntercom):getObjectID())
			else
				printLuaError("CityAuthorityScreenPlay: unable to spawn intercom in Hutta cell " .. cell.cellID)
			end
		else
			printLuaError("CityAuthorityScreenPlay: missing Hutta detention cell " .. cell.cellID)
		end
	end
end

function CityAuthorityScreenPlay:canUseHuttaIntercom(pIntercom, pPlayer)
	if (pIntercom == nil or pPlayer == nil or not SceneObject(pPlayer):isPlayerCreature() or
			SceneObject(pPlayer):getZoneName() ~= "hutta" or SceneObject(pIntercom):getZoneName() ~= "hutta" or
			CreatureObject(pPlayer):isDead() or CreatureObject(pPlayer):isIncapacitated() or
			not SceneObject(pPlayer):isInRangeWithObject(pIntercom, 4) or
			SceneObject(pIntercom):getTemplateObjectPath() ~= self.huttaPrison.intercomTemplate) then
		return false
	end

	local cellID = SceneObject(pIntercom):getParentID()
	if (SceneObject(pPlayer):getParentID() ~= cellID or self:getHuttaPrisonCell(cellID) == nil) then
		return false
	end
	for _, cell in ipairs(self.huttaPrison.cells) do
		if (cell.cellID == cellID) then
			return readData(self.screenplayName .. ":huttaIntercom:" .. cellID) == SceneObject(pIntercom):getObjectID()
		end
	end
	return false
end

function CityAuthorityScreenPlay:showHuttaSentence(pPlayer)
	local message
	if (self:getSentenceEnd(pPlayer) == 0 or self:getCustodyZone(pPlayer) ~= "hutta") then
		message = "Hutt Cartel Detention Control has no sentence recorded for you."
	else
		local remaining = self:getRemainingSentence(pPlayer)
		local fine = self:getReleaseFine(pPlayer)
		if (remaining > 0) then
			message = "You have " .. cityAuthorityWardenConvoHandler:formatRemainingTime(remaining) ..
					" remaining on your sentence. Your release fine is " .. fine .. " credits."
		else
			message = "Your sentence has elapsed. Use this intercom to pay the " .. fine ..
					" credit fine and process your release."
		end
	end
	CreatureObject(pPlayer):sendSystemMessage(message)
end

CityAuthorityHuttaIntercom = {}

function CityAuthorityHuttaIntercom:fillObjectMenuResponse(pIntercom, pMenu, pPlayer)
	local authority = CityAuthorityScreenPlay
	if (not authority:canUseHuttaIntercom(pIntercom, pPlayer)) then
		return
	end
	local menu = LuaObjectMenuResponse(pMenu)
	menu:addRadialMenuItem(20, 3, "Check sentence and release fine")
	if (authority:getCustodyZone(pPlayer) == "hutta" and authority:getSentenceEnd(pPlayer) > 0 and
			authority:getRemainingSentence(pPlayer) == 0) then
		menu:addRadialMenuItem(21, 3, "Pay " .. authority:getReleaseFine(pPlayer) .. " credits and leave detention")
	end
end

function CityAuthorityHuttaIntercom:handleObjectMenuSelect(pIntercom, pPlayer, selectedID)
	local authority = CityAuthorityScreenPlay
	if (not authority:canUseHuttaIntercom(pIntercom, pPlayer)) then
		return 0
	end
	if (selectedID == 20) then
		authority:showHuttaSentence(pPlayer)
	elseif (selectedID == 21 and authority:getCustodyZone(pPlayer) == "hutta" and authority:getSentenceEnd(pPlayer) > 0) then
		local _, message = authority:releasePlayer(pPlayer)
		CreatureObject(pPlayer):sendSystemMessage(message)
	end
	return 0
end
