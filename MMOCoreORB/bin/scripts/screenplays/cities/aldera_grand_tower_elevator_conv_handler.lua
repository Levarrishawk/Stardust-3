local lobby = 610000833
local lounge = 610000834

local function canRide(pPlayer, source)
	if not pPlayer or not source or not SceneObject(pPlayer):isPlayerCreature() then return false end

	local player = SceneObject1(pPlayer)
	local cell = player:getParentID()
	return (cell == lobby or cell == lounge) and SceneObject(source):getParentID() == cell
		and player:getZoneName() == "alderaan" and SceneObject(source):getZoneName() == "alderaan"
		and player:getDistanceTo(source) <= 6
		and not CreatureObject(pPlayer):isDead() and not CreatureObject(pPlayer):isIncapacitated()
end

local function ride(pPlayer, source)
	if not canRide(pPlayer, source) then return end

	-- The lobby and landing have different footprints. Use clear fixed exits on both floors.
	local up = SceneObject(source):getParentID() == lobby
	local cell = getSceneObject(up and lounge or lobby)
	if not cell or not SceneObject(cell):isCellObject() or SceneObject(cell):getParentID() ~= 610000832 then return end

	if up then
		SceneObject(pPlayer):switchZone("alderaan", -0.8, 88.89, -5.6, lounge)
	else
		SceneObject(pPlayer):switchZone("alderaan", 9.6, -192, 0, lobby)
	end
end

AlderaGrandTowerLiftMenu = {}

function AlderaGrandTowerLiftMenu:fillObjectMenuResponse(item, menu, pPlayer)
	if not canRide(pPlayer, item) then return end

	local up = SceneObject(item):getParentID() == lobby
	LuaObjectMenuResponse(menu):addRadialMenuItem(20, 3, up and "Ascend to the observation lounge" or "Return to the lobby")
end

function AlderaGrandTowerLiftMenu:handleObjectMenuSelect(item, pPlayer, option)
	if option == 20 then ride(pPlayer, item) end
	return 0
end

alderaGrandTowerElevatorConvoHandler = conv_handler:new {}

function alderaGrandTowerElevatorConvoHandler:getInitialScreen(pPlayer, pNpc, pConvTemplate)
	local convoTemplate = LuaConversationTemplate(pConvTemplate)

	if (pNpc ~= nil and SceneObject(pNpc):getParentID() == lounge) then
		return convoTemplate:getScreen("operator")
	end

	return convoTemplate:getScreen("doorman")
end

function alderaGrandTowerElevatorConvoHandler:runScreenHandlers(pConvTemplate, pPlayer, pNpc, selectedOption, pConvScreen)
	if (pPlayer == nil or pNpc == nil or SceneObject(pPlayer):getZoneName() ~= "alderaan") then
		return pConvScreen
	end

	local screenID = LuaConversationScreen(pConvScreen):getScreenID()
	local npcCell = SceneObject(pNpc):getParentID()

	if (screenID == "go_up" and npcCell == lobby) or (screenID == "go_down" and npcCell == lounge) then
		ride(pPlayer, pNpc)
	end

	return pConvScreen
end
