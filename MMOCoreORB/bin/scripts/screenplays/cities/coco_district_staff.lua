CoCoDistrictStaff = ScreenPlay:new { screenplayName = "CoCoDistrictStaff", numberOfActs = 1 }
registerScreenPlay("CoCoDistrictStaff", true)

local museum, theatre, workshop = 37000579, 37000554, 37000555
local reception, ancient, nature, art, stair, landing = 37002631, 37002632, 37002633, 37002634, 37002635, 37002636
local jedi, republic, imperial, fossils, fleet = 37002637, 37002638, 37002639, 37002650, 37002652
local lobby, house, service = 37002601, 37002602, 37002611
local front, scholar, mechanic = "coco_front_of_house", "coco_collections_staff", "coco_workshop_staff"
local prefix = "CoCoDistrictStaff:"
local ground, upper = 0.04, 6.48

-- Building, cell, local X/height/Y, heading. Exterior staff use world coordinates.
local posts = {
	{key="guide", name="Nemi Varo (Museum Tour Guide)", mobile="coco_museum_guide", building=museum, cell=reception, x=-19.6, h=ground, y=7.1, dir=0},
	{key="editions", name="Museum Editions Clerk", mobile=front, building=museum, cell=reception, x=-29.95, h=ground, y=5.8, dir=90, convo="cocoMuseumEditions"},
	{key="antiquities", name="Curator of Antiquities", mobile=scholar, building=museum, cell=ancient, x=-6.9, h=ground, y=-6.0, dir=85, convo="cocoAncientHistory"},
	{key="naturalist", name="Collections Naturalist", mobile=scholar, building=museum, cell=nature, x=14.6, h=ground, y=-8.8, dir=70, convo="cocoNaturalHistory"},
	{key="preparator", name="Fossil Preparator", mobile=mechanic, building=museum, cell=fossils, x=36.1, h=ground, y=-11.8, dir=180, working=true},
	{key="conservator", name="Art Conservator", mobile=scholar, building=museum, cell=art, x=22.8, h=ground, y=10.4, dir=0, convo="cocoArtGallery"},
	{key="archivist", name="Temple Archivist", mobile=scholar, building=museum, cell=jedi, x=-8.5, h=upper, y=6.6, dir=0, convo="cocoArchive"},
	{key="registrar", name="Senate Records Registrar", mobile=front, building=museum, cell=republic, x=11.9, h=upper, y=9.1, dir=-90, convo="cocoCharter"},
	{key="attache", name="Imperial Exhibition Attache", mobile=front, building=museum, cell=fleet, x=35.7, h=upper, y=-8.8, dir=130, convo="cocoFleet"},
	{key="boxOffice", name="Box Office Clerk", mobile=front, building=theatre, cell=lobby, x=-9.2, h=ground, y=9.10, dir=0, convo="cocoBoxOffice"},
	{key="lobbyUsher", name="Lobby Usher", mobile=front, building=theatre, cell=lobby, x=3.1, h=ground, y=8.95, dir=-25, convo="cocoTheatreUsher"},
	{key="houseUsher", name="Auditorium Usher", mobile=front, building=theatre, cell=house, x=-2.15, h=ground, y=5.75, dir=35, convo="cocoTheatreUsher"},
	{key="stagehand", name="Stage Electrician", mobile=mechanic, building=theatre, cell=house, x=14.5, h=ground, y=-5.0, dir=-120, working=true},
	{key="advisor", name="Repulsor Service Adviser", mobile=front, building=workshop, cell=service, x=4.75, h=ground, y=2.85, dir=40, convo="cocoRepulsor"},
	{key="fitter", name="Repulsorlift Mechanic", mobile=mechanic, building=workshop, cell=service, x=-1.0, h=ground, y=-3.37, dir=180, working=true},
	{key="dispatcher", name="Freight Dispatcher", mobile=front, building=37000551, cell=0, x=-1862.0, h=40, y=-195.6, dir=155, convo="cocoDispatch"},
	{key="loader", name="Freight Bay Supervisor", mobile=mechanic, building=37000551, cell=0, x=-1852.3, h=40, y=-229.2, dir=-90},
	{key="instruments", name="Instrument Works Calibrator", mobile=mechanic, building=37000556, cell=0, x=-1915.6, h=40, y=-102.8, dir=75, convo="cocoInstrument"},
	{key="exchange", name="Trade Exchange Courier", mobile=front, building=37000566, cell=0, x=-1934.4, h=40, y=-89.9, dir=-100},
	{key="cafe", name="Kettle Cafe Host", mobile=front, building=37000552, cell=0, x=-1851.4, h=40, y=-112.7, dir=65, convo="cocoCafe"},
	{key="offices", name="Commerce Offices Porter", mobile=front, building=37000553, cell=0, x=-1851.2, h=40, y=-72.2, dir=95},
	{key="utilities", name="Municipal Utilities Technician", mobile=mechanic, building=37000557, cell=0, x=-1892, h=40, y=-126.2, dir=180, working=true},
}

-- X, Y and optional exhibit commentary. Heights are cell-local, including the two stair landings.
local route = {
	{reception,-13.4,7.1}, {ancient,-10.2,7.1}, {ancient,-3.0,6.4, "Look through those broken uprights. The sanctuary doorway still frames its old processional path, even with the roof gone.", 180},
	{ancient,5.6,6.7}, {art,10.5,6.7}, {art,15.4,6.7, "Walk a little way around the Bespin glass. Watch the opening in the middle change shape against the wall.", 100},
	{art,11.1,3.2}, {nature,11.1,-1.3}, {nature,13.3,-6.6, "The teeth tell us what this krayt could eat. The full skeleton in the next nave tells us how much animal those jaws had to feed.", 115},
	{nature,13.4,-10.9}, {ancient,5.6,-10.9}, {ancient,5.6,7.1}, {reception,-14.0,7.1},
	{reception,-24.4,2.1}, {stair,-24.4,-1.2}, {stair,-24.4,-16.8}, {stair,-13.4,-16.8}, {landing,-10.4,-16.8},
	{landing,-5.2,-15.2}, {jedi,-5.2,-10.9}, {jedi,-9.9,-6.1}, {jedi,-9.9,5.7},
	{jedi,-5.2,6.0,"Four corner towers and a fifth spire at their centre. From here you can see all five. The little casts at our editions counter were taken from this study.",180},
	{republic,3.1,6.0}, {republic,8.2,6.0,"That whole pod carried a single Senate delegation. The charter behind us records what it meant for a world to take one of those places.",180},
	{imperial,17.0,6.0}, {imperial,21.1,5.0,"Our newest commission faces you as you enter. Compare the solitary figure here with the shared platform next door. You can continue to the fleet models, or follow me back downstairs.",15},
	{imperial,18.5,0.0}, {imperial,18.5,-10.4}, {imperial,22,-10.8}, {landing,22,-15.4},
	{landing,-10.4,-16.8}, {stair,-13.4,-16.8}, {stair,-24.4,-16.8}, {stair,-24.4,-1.2}, {reception,-24.4,2.1},
	{reception,-19.6,7.1},
}

local function height(point)
	if point[1] == stair then return point[3] <= -15 and upper or ground end
	return (point[1] == landing or point[1] == jedi or point[1] == republic or point[1] == imperial) and upper or ground
end

local function inBuilding(cell, building)
	local pCell = getSceneObject(cell)
	return pCell ~= nil and SceneObject(pCell):isCellObject() and SceneObject(pCell):getParentID() == building
end

local function isGuide(pNpc)
	return pNpc ~= nil and SceneObject(pNpc):getObjectID() == readData(prefix .. "guide")
end

local function park(pNpc)
	local ai = AiAgent(pNpc)
	ai:clearPatrolPoints()
	ai:clearCurrentPath()
	ai:setMovementState(AI_OBLIVIOUS)
	ai:addObjectFlag(AI_STATIONARY)
end

function CoCoDistrictStaff:start()
	if not isZoneEnabled("coruscant") then return end
	local run = readData(prefix .. "run") + 1
	writeData(prefix .. "run", run)
	self:populate(nil, tostring(run))
	local pGuide = getSceneObject(readData(prefix .. "guide"))
	if pGuide ~= nil and readData(prefix .. "step") > 0 then
		local serial = readData(prefix .. "tour") + 1
		writeData(prefix .. "tour", serial)
		createEvent(1500, self.screenplayName, "tourTick", pGuide, serial .. "/0")
	end
end

function CoCoDistrictStaff:populate(_, run)
	if tonumber(run) ~= readData(prefix .. "run") then return 0 end
	local missing = false
	for _, post in ipairs(posts) do
		if getSceneObject(readData(prefix .. post.key)) == nil then
			local pBuilding = getSceneObject(post.building)
			local ready = pBuilding ~= nil and SceneObject(pBuilding):getZoneName() == "coruscant"
				and (post.cell == 0 or inBuilding(post.cell, post.building))
			local pNpc = ready and spawnMobile("coruscant", post.mobile, 0, post.x, post.h, post.y, post.dir, post.cell) or nil
			if pNpc == nil then
				missing = true
			else
				AiAgent(pNpc):addObjectFlag(AI_STATIONARY)
				CreatureObject(pNpc):setCustomObjectName(post.name)
				if post.working then
					createObserver(OBJECTINRANGEMOVED, self.screenplayName, "workAtStation", pNpc)
				end
				if post.convo then
					AiAgent(pNpc):setConvoTemplate(post.convo)
					CreatureObject(pNpc):setOptionBit(CONVERSABLE)
					CreatureObject(pNpc):setOptionBit(INTERESTING)
				end
				writeData(prefix .. post.key, SceneObject(pNpc):getObjectID())
				if post.key == "guide" then deleteData(prefix .. "step") end
			end
		end
	end
	if missing then createEvent(60000, self.screenplayName, "populate", nil, run) end
	return 0
end

function CoCoDistrictStaff:workAtStation(pNpc, pVisitor)
	if pNpc == nil or pVisitor == nil or not SceneObject(pVisitor):isPlayerCreature() then return 0 end
	local actor = SceneObject(pNpc)
	if actor:getParentID() ~= SceneObject(pVisitor):getParentID() or actor:getDistanceTo3d(pVisitor) > 9 then return 0 end
	local key = prefix .. "work:" .. actor:getObjectID()
	local now = os.time()
	if now >= readData(key) then
		writeData(key, now + math.random(18, 32))
		CreatureObject(pNpc):doAnimation(math.random(2) == 1 and "check_wrist_device" or "manipulate_medium")
	end
	return 0
end

function CoCoDistrictStaff:walkLeg(pNpc, index)
	local point = route[index]
	if not inBuilding(point[1], museum) then return false end
	local ai = AiAgent(pNpc)
	ai:removeObjectFlag(AI_STATIONARY)
	ai:clearPatrolPoints()
	ai:clearCurrentPath()
	ai:setMovementState(AI_PATROLLING)
	ai:setNextPosition(point[2], height(point), point[3], point[1])
	ai:executeBehavior()
	return true
end

function CoCoDistrictStaff:finishTour(pNpc, reset)
	park(pNpc)
	if reset and inBuilding(reception, museum) then
		local home = route[#route]
		SceneObject(pNpc):switchZone("coruscant", home[2], ground, home[3], reception)
	end
	SceneObject(pNpc):updateDirection(0)
	deleteData(prefix .. "step")
end

function CoCoDistrictStaff:tourTick(pNpc, args)
	if not isGuide(pNpc) then return 0 end
	local serial, attempt = string.match(args, "^(%d+)/(%d+)$")
	if tonumber(serial) ~= readData(prefix .. "tour") then return 0 end
	local i = readData(prefix .. "step")
	local point = route[i]
	if point == nil then return 0 end
	local actor = SceneObject(pNpc)
	local dx, dy = actor:getPositionX()-point[2], actor:getPositionY()-point[3]
	local delay = 1500
	attempt = tonumber(attempt)
	if actor:getParentID() == point[1] and dx*dx+dy*dy <= .55*.55 and math.abs(actor:getPositionZ()-height(point)) < .7 then
		park(pNpc)
		if point[4] then
			actor:updateDirection(math.rad(point[5]))
			spatialChat(pNpc, point[4])
			delay = 16000
		end
		if i == #route then
			self:finishTour(pNpc, false)
			return 0
		end
		writeData(prefix .. "step", i+1)
		attempt = 0
	elseif attempt >= 50 then
		-- A blocked or unloaded route must not leave the reception desk without a guide.
		self:finishTour(pNpc, true)
		return 0
	else
		if attempt % 12 == 0 then self:walkLeg(pNpc, i) end
		attempt = attempt+1
	end
	createEvent(delay, self.screenplayName, "tourTick", pNpc, serial .. "/" .. attempt)
	return 0
end

CoCoMuseumTourHandler = conv_handler:new {}
function CoCoMuseumTourHandler:runScreenHandlers(pTemplate, pPlayer, pNpc, option, pScreen)
	if pScreen == nil or pPlayer == nil or not isGuide(pNpc) then return pScreen end
	local id = LuaConversationScreen(pScreen):getScreenID()
	if id ~= "hello" and id ~= "depart" then return pScreen end
	if readData(prefix .. "step") ~= 0 or SceneObject(pNpc):getParentID() ~= reception
			or SceneObject(pPlayer):getParentID() ~= reception then
		return LuaConversationTemplate(pTemplate):getScreen("underway")
	end
	if id == "depart" then
		local serial = readData(prefix .. "tour")+1
		writeData(prefix .. "tour", serial)
		writeData(prefix .. "step", 1)
		createEvent(2000, CoCoDistrictStaff.screenplayName, "tourTick", pNpc, serial .. "/0")
	end
	return pScreen
end
