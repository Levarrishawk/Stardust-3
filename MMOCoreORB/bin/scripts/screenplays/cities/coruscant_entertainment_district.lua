CoruscantEntertainmentScreenPlay = ScreenPlay:new {
	numberOfActs = 1,

	screenplayName = "CoruscantEntertainmentScreenPlay",
	greatHallCellID = 37002512,
	throneRoomCellID = 37002514,
	councilChamberCellID = 37002516,
	operaPerformanceHallCellID = 1493525002,
	operaBuildingID = 1493525000,
	taxiStops = {
		district = {
			mobile = "entertainment_district_taxi_driver",
			driver = {x = 2161.65, height = 0, y = -4475.65, heading = 135},
			arrival = {x = 2163.25, height = 0, y = -4476.65},
			destinations = {board = "opera"},
		},
		southCantina = {
			mobile = "south_cantina_taxi_driver",
			driver = {x = 2266, height = 0, y = -4484, heading = -76},
			arrival = {x = 2263.75, height = 0, y = -4483.4},
			destinations = {board = "opera"},
		},
		opera = {
			mobile = "opera_house_taxi_driver",
			driver = {x = 2043.4, height = 594, y = -4493.9, heading = -50},
			arrival = {x = 2042.2, height = 594.05, y = -4491.6},
			destinations = {board = "district", boardSouthCantina = "southCantina"},
		},
	},

	mountedSwoopRoute = {
		{-5746, 0, -5051},
		{-5660, 0, -5049},
		{-5659, 0, -4743},
		{-5862, 0, -4745},
		{-5865, 0, -5047}
	},
	mountedSwoopSpeed = 17,
	mountedSwoopUpdateInterval = 100,
	mountedSwoopRacerCount = 25
}

registerScreenPlay("CoruscantEntertainmentScreenPlay", true)

function CoruscantEntertainmentScreenPlay:start()
	if (isZoneEnabled("coruscant")) then
		self:spawnMobiles()
		self:spawnSceneObjects()
		self:spawnDistrictTheatreSeats()
		self:spawnBackstageDoor()
		self:populateOperaAuditorium()
		self:spawnElanAtOutlanderBar()
		self:spawnOperaHouseStaff()
		self:spawnMonumentGrillStaff()
		self:spawnDewbackInnOccupants()
		self:spawnTaxiDrivers()
		self:spawnMountedSwoopPatrol()
		self:spawnPalaceMusicAreas()
		-- World-space bounds of the rooftop auditorium, including the private box.
		self:spawnPalaceMusicRectangle("Opera Auditorium", self.operaPerformanceHallCellID, 1965, -4511, 2016, -4457, 594, "enteredOperaAuditorium", "exitedOperaAuditorium")
	end
end

function CoruscantEntertainmentScreenPlay:isOperaTaxiPadAvailable()
	local pBuilding = getSceneObject(self.operaBuildingID)
	return pBuilding ~= nil and SceneObject(pBuilding):isBuildingObject() and SceneObject(pBuilding):getZoneName() == "coruscant"
end

-- Terrace coordinates are in world space. Foyer and hall coordinates are cell-local.
local operaStaff = {
	opera_house_doorman = {cell = 0, x = 2034, height = 594, z = -4480.7, heading = 115,
		cue = "wave_on_directing", radius = 7, cooldown = 60},
	opera_house_protocol_droid = {cell = 1493525001, x = -12.1, height = 0, z = -28.45, heading = 100},
	opera_house_third_horn = {cell = 1493525001, x = 10.8, height = 3, z = -17, heading = -105},
	opera_house_head_usher = {cell = 1493525002, x = 5.3, height = 3, z = -13.9, heading = 157,
		cue = "point_left", radius = 6, cooldown = 45},
	opera_house_water_technician = {cell = 1493525002, x = -25, height = 3, z = 8.5, heading = 90,
		cue = "check_wrist_device", radius = 7, cooldown = 35},
	opera_house_box_aide = {cell = 1493525002, x = 5, height = 3, z = 30.55, heading = 135,
		cue = "check_wrist_device", radius = 4, cooldown = 55},
}

function CoruscantEntertainmentScreenPlay:spawnOperaHouseStaff()
	if not self:isOperaTaxiPadAvailable() then return end
	for mobile, post in pairs(operaStaff) do
		local key = self.screenplayName .. ":" .. mobile
		local pCell = getSceneObject(post.cell)
		local validPost = post.cell == 0 or (pCell ~= nil and SceneObject(pCell):isCellObject()
			and SceneObject(pCell):getParentID() == self.operaBuildingID)
		if validPost and getSceneObject(readData(key)) == nil then
			local pStaff = spawnMobile("coruscant", mobile, 0, post.x, post.height, post.z, post.heading, post.cell)
			if pStaff ~= nil then
				AiAgent(pStaff):addObjectFlag(AI_STATIONARY)
				writeData(key, SceneObject(pStaff):getObjectID())
				if post.cue ~= nil then
					createObserver(OBJECTINRANGEMOVED, self.screenplayName, "operaStaffSeesGuest", pStaff)
				end
			end
		end
	end
end

function CoruscantEntertainmentScreenPlay:operaStaffSeesGuest(pStaff, pGuest)
	if pGuest == nil or not SceneObject(pGuest):isPlayerCreature() then return 0 end
	local staff = SceneObject(pStaff)
	if staff:getParentID() ~= SceneObject(pGuest):getParentID() then return 0 end
	local mobile = AiAgent(pStaff):getCreatureTemplateName()
	local post = operaStaff[mobile]
	if post == nil or post.cue == nil or staff:getDistanceTo3d(pGuest) > post.radius then return 0 end

	local key = self.screenplayName .. ":" .. mobile .. ":nextCue"
	local now = os.time()
	if now < readData(key) then return 0 end
	writeData(key, now + post.cooldown)
	if mobile == "opera_house_doorman" then
		staff:faceObject(pGuest, true)
		spatialChat(pStaff, "Welcome to the Galaxies Opera House. This way, please.")
	end
	CreatureObject(pStaff):doAnimation(post.cue)
	return 0
end

local grillBuilding = 37000108
local grillEntrance = 37000109
local grillStaff = {
	host = {mobile = "dressed_npe_bartender", name = "Monument Grill Host", cell = grillEntrance,
		x = 45.0, height = 0.1, z = 1.30, heading = 153},
	chef = {mobile = "npc_dressed_meat_chef", name = "Head Chef", cell = 37000119,
		x = -27.51, height = -0.895, z = -1.08, heading = 180, actions = {"manipulate_medium", "manipulate_low"}},
	line = {mobile = "dressed_meatlump_male_chef_02", name = "Line Cook", cell = 37000119,
		x = -27.41, height = -0.895, z = 1.05, heading = -90, actions = {"manipulate_medium", "manipulate_high"}},
	prep = {mobile = "dressed_meatlump_female_chef_02", name = "Prep Cook", cell = 37000121,
		x = -30.07, height = -0.895, z = 10.49, heading = -90, actions = {"manipulate_low", "manipulate_medium"}},
	pass = {mobile = "dressed_meatlump_male_chef_02", name = "Plating Cook", cell = 37000121,
		x = -25.0, height = -0.895, z = 10.40, heading = 90, actions = {"manipulate_medium", "manipulate_low"}},
}

function CoruscantEntertainmentScreenPlay:spawnMonumentGrillStaff()
	local pBuilding = getSceneObject(grillBuilding)
	if pBuilding == nil or not SceneObject(pBuilding):isBuildingObject() then return end
	local prefix = self.screenplayName .. ":grill:"
	local generation = readData(prefix .. "shift") + 1
	writeData(prefix .. "shift", generation)
	for role, post in pairs(grillStaff) do
		local pCell = getSceneObject(post.cell)
		if pCell ~= nil and SceneObject(pCell):getParentID() == grillBuilding then
			local pStaff = getSceneObject(readData(prefix .. role))
			if pStaff == nil then
				pStaff = spawnMobile("coruscant", post.mobile, 0, post.x, post.height, post.z, post.heading, post.cell)
				if pStaff ~= nil then
					AiAgent(pStaff):addObjectFlag(AI_STATIONARY)
					CreatureObject(pStaff):setCustomObjectName(post.name)
					writeData(prefix .. role, SceneObject(pStaff):getObjectID())
				else
					printLuaError(self.screenplayName .. ": could not spawn " .. post.name)
				end
			end
			if pStaff ~= nil and role == "host" then
				AiAgent(pStaff):setConvoTemplate("monumentGrillHost")
				CreatureObject(pStaff):setOptionBit(CONVERSABLE)
			end
			if pStaff ~= nil and post.actions ~= nil then
				createEvent(math.random(500, 5000), self.screenplayName, "workGrillStation", pStaff, role .. "/" .. generation)
			end
		end
	end
	if not hasObserver(ENTEREDBUILDING, self.screenplayName, "enteredMonumentGrill", pBuilding) then
		createObserver(ENTEREDBUILDING, self.screenplayName, "enteredMonumentGrill", pBuilding)
	end
end

function CoruscantEntertainmentScreenPlay:enteredMonumentGrill(pBuilding, pGuest)
	if pGuest ~= nil and SceneObject(pGuest):isPlayerCreature() and SceneObject(pGuest):getParentID() == grillEntrance then
		-- Allow the entering client to receive the host before the greeting arrives.
		createEvent(900, self.screenplayName, "greetGrillArrival", pGuest, "")
	end
	return 0
end

function CoruscantEntertainmentScreenPlay:greetGrillArrival(pGuest)
	if pGuest == nil or SceneObject(pGuest):getParentID() ~= grillEntrance then return 0 end
	local pHost = getSceneObject(readData(self.screenplayName .. ":grill:host"))
	if pHost ~= nil and SceneObject(pHost):getParentID() == grillEntrance then
		SceneObject(pHost):faceObject(pGuest, true)
		CreatureObject(pHost):doAnimation("greet")
		spatialChat(pHost, "Welcome to the Monument Grill. Please come to the stand when you're ready to check in.")
	end
	return 0
end

function CoruscantEntertainmentScreenPlay:workGrillStation(pStaff, args)
	if pStaff == nil then return 0 end
	local role, generation = string.match(args, "^(%a+)/(%d+)$")
	local post = grillStaff[role]
	if post == nil or post.actions == nil or tonumber(generation) ~= readData(self.screenplayName .. ":grill:shift") then return 0 end
	if SceneObject(pStaff):getParentID() ~= post.cell then return 0 end
	CreatureObject(pStaff):doAnimation(post.actions[math.random(#post.actions)])
	createEvent(math.random(3800, 7800), self.screenplayName, "workGrillStation", pStaff, args)
	return 0
end

-- Public areas of the Dewback Inn. Coordinates and heights are local to its snapshot cells.
local innReception, innLounge, innHall = 37002621, 37002622, 37002641
local innPosts = {
	{key = "concierge", name = "Dewback Inn Concierge", mobile = "dewback_inn_staff", cell = innReception, x = -13.55, h = 0.04, z = 2.85, heading = 0, mood = "conversation"},
	{key = "arrival", name = "Arriving Hotel Guest", mobile = "coruscant_noble", cell = innReception, x = -13.55, h = 0.04, z = 5.90, heading = 180, mood = "conversation"},
	{key = "attendant", name = "Lounge Attendant", mobile = "dewback_inn_staff", cell = innLounge, x = 9.50, h = 0.04, z = 6.20, heading = 15, mood = "calm"},
	{key = "artDealer", name = "Visiting Art Dealer", mobile = "coruscant_noble", cell = innLounge, x = 9.55, h = 0.04, z = 10.90, heading = 70, mood = "conversation"},
	{key = "buyer", name = "Textile Buyer", mobile = "coruscant_noble", cell = innLounge, x = 11.00, h = 0.04, z = 11.42, heading = -110, mood = "entertained"},
	{key = "housekeeper", name = "Dewback Inn Housekeeper", mobile = "dewback_inn_staff", cell = innHall, x = 16.35, h = 4.24, z = 2.75, heading = -95, mood = "calm"},
	{key = "guest", name = "Conference Guest", mobile = "commoner", cell = innHall, x = 14.83, h = 4.24, z = 2.60, heading = 85, mood = "conversation"},
}

function CoruscantEntertainmentScreenPlay:spawnDewbackInnOccupants()
	for _, post in ipairs(innPosts) do
		local pCell = getSceneObject(post.cell)
		local key = self.screenplayName .. ":dewbackInn:" .. post.key
		if pCell ~= nil and SceneObject(pCell):isCellObject() and SceneObject(pCell):getParentID() == 37000565
				and getSceneObject(readData(key)) == nil then
			local pNpc = spawnMobile("coruscant", post.mobile, 0, post.x, post.h, post.z, post.heading, post.cell)
			if pNpc ~= nil then
				AiAgent(pNpc):addObjectFlag(AI_STATIONARY)
				CreatureObject(pNpc):setCustomObjectName(post.name)
				CreatureObject(pNpc):setMoodString(post.mood)
				writeData(key, SceneObject(pNpc):getObjectID())
			end
		end
	end
end

function CoruscantEntertainmentScreenPlay:spawnTaxiDrivers()
	for name, stop in pairs(self.taxiStops) do
		local key = self.screenplayName .. ":" .. stop.mobile
		if getSceneObject(readData(key)) == nil and (name ~= "opera" or self:isOperaTaxiPadAvailable()) then
			local d = stop.driver
			local pDriver = spawnMobile("coruscant", stop.mobile, 0, d.x, d.height, d.y, d.heading, 0)
			if pDriver ~= nil then
				AiAgent(pDriver):addObjectFlag(AI_STATIONARY)
				writeData(key, SceneObject(pDriver):getObjectID())
			else
				printLuaError(self.screenplayName .. ": failed to spawn " .. stop.mobile)
			end
		end
	end
end

function CoruscantEntertainmentScreenPlay:spawnBackstageDoor()
	local cellID = 37000721
	local pCell = getSceneObject(cellID)
	if pCell == nil or not SceneObject(pCell):isCellObject() then return end

	local template = "object/tangible/door/south_cantina_backstage_door.iff"
	local pDoor
	local cell = SceneObject1(pCell)
	for i = 0, cell:getContainerObjectsSize() - 1 do
		local pObject = cell:getContainerObject(i)
		if pObject ~= nil and SceneObject(pObject):getTemplateObjectPath() == template then
			pDoor = pObject
			break
		end
	end

	if pDoor == nil then
		pDoor = spawnSceneObject("coruscant", template, -7.41334, 0.0043, -17.64, cellID, 0)
		if pDoor == nil then return end
	end

	-- Invalidate any pending poll when the screenplay reattaches to this door.
	local key = self.screenplayName .. ":backstageDoorGeneration"
	local generation = readData(key) + 1
	writeData(key, generation)
	self:updateBackstageDoor(pDoor, tostring(generation))
end

function CoruscantEntertainmentScreenPlay:updateBackstageDoor(pDoor, generation)
	if tonumber(generation) ~= readData(self.screenplayName .. ":backstageDoorGeneration") then return 0 end
	if pDoor == nil or SceneObject(pDoor):getParentID() ~= 37000721 then return 0 end
	local pCell = getSceneObject(37000721)
	if pCell == nil then return 0 end

	local openBit = 0x4000 -- WINGS_OPEN drives the two client-side door hinges.
	local open = TangibleObject(pDoor):hasOptionBit(openBit)
	local radius = open and 4.4 or 3.5
	local occupied, nearby = false, false
	local cell = SceneObject1(pCell)
	for i = 0, cell:getContainerObjectsSize() - 1 do
		local pObject = cell:getContainerObject(i)
		if pObject ~= nil and SceneObject(pObject):isPlayerCreature() then
			occupied = true
			if SceneObject(pObject):getDistanceTo(pDoor) <= radius then
				nearby = true
				break
			end
		end
	end
	if nearby and not open then
		TangibleObject(pDoor):setOptionBit(openBit)
	elseif open and not nearby then
		TangibleObject(pDoor):clearOptionBit(openBit)
	end
	createEvent(occupied and 200 or 900, self.screenplayName, "updateBackstageDoor", pDoor, generation)
	return 0
end

-- The same sittable furniture used in the Galaxies Opera House performance hall.
function CoruscantEntertainmentScreenPlay:spawnDistrictTheatreSeats()
	local template = "object/tangible/furniture/plain/plain_chair_s01.iff"
	local atan2 = math.atan2 or math.atan
	local function populate(cellID, arrange)
		local pCell = getSceneObject(cellID)
		if pCell == nil or not SceneObject(pCell):isCellObject() then
			print(self.screenplayName .. ": missing district theatre cell " .. cellID)
			return
		end
		local cell = SceneObject1(pCell) -- Keep the room bound while SceneObject inspects each occupant.
		local placed = {}
		local function key(x, h, z)
			return string.format("%d/%d/%d", math.floor(x*100+.5), math.floor(h*100+.5), math.floor(z*100+.5))
		end
		for i = 0, cell:getContainerObjectsSize() - 1 do
			local p = cell:getContainerObject(i)
			if p ~= nil then
				local object = SceneObject(p)
				if object:getTemplateObjectPath() == template then
					placed[key(object:getPositionX(), object:getPositionZ(), object:getPositionY())] = true
				end
			end
		end
		arrange(function(x, z, heading)
			local height = 0.04
			local k = key(x, height, z)
			if not placed[k] then
				local p = spawnSceneObject("coruscant", template, x, height, z, cellID, heading)
				if p == nil then
					print(self.screenplayName .. ": could not place district theatre chair in " .. cellID .. " at " .. k)
				else
					placed[k] = true
				end
			end
		end)
	end

	populate(37002602, function(seat)
		for row = 0, 4 do
			for _, side in ipairs({-1, 1}) do
				for column = 0, 5 do
					local x = side * (3.25 + 1.75*column + .30*(row%2))
					local z = -6.10 + 2.55*row + .005*x*x
					local angle = math.min(math.rad(22), atan2(math.abs(x), z+14))
					seat(x, z, -side*(math.pi-angle))
				end
			end
		end
	end)
	populate(37002601, function(seat)
		for _, center in ipairs({-12, 9}) do
			for i = 0, 3 do
				seat(center + (i-1.5)*1.35, 14.70, math.pi)
			end
		end
	end)
end

function CoruscantEntertainmentScreenPlay:spawnOperaSeating()
	local cellID = self.operaPerformanceHallCellID
	local pCell = getSceneObject(cellID)
	if pCell == nil or not SceneObject(pCell):isCellObject() then
		print(self.screenplayName .. ": opera performance hall cell missing, skipping seats")
		return
	end

	local chairTemplate = "object/tangible/furniture/plain/plain_chair_s01.iff"
	local seats = {}
	local rows = {}
	local function seatKey(x, z, y)
		return string.format("%d/%d/%d", math.floor(x * 100 + 0.5), math.floor(z * 100 + 0.5), math.floor(y * 100 + 0.5))
	end

	for i = 0, SceneObject(pCell):getContainerObjectsSize() - 1 do
		local pObject = SceneObject(pCell):getContainerObject(i)
		if pObject ~= nil then
			local object = SceneObject(pObject)
			if object:getTemplateObjectPath() == chairTemplate then
				seats[seatKey(object:getPositionX(), object:getPositionZ(), object:getPositionY())] = pObject
			end
		end
	end

	local function placeChair(x, height, y, heading, oldX, oldHeight, oldY, previousX, previousHeight, previousY)
		local key = seatKey(x, height, y)
		if seats[key] ~= nil then
			return true
		end
		local oldKey = seatKey(oldX, oldHeight, oldY)
		if previousX ~= nil then
			local previousKey = seatKey(previousX, previousHeight, previousY)
			if seats[previousKey] ~= nil then
				oldKey = previousKey
			end
		end
		local oldChair = seats[oldKey]
		if oldChair ~= nil then
			local chair = SceneObject(oldChair)
			chair:setDirectionalHeading(heading)
			chair:teleport(x, height, y, cellID)
			if seatKey(chair:getPositionX(), chair:getPositionZ(), chair:getPositionY()) ~= key then
				return false
			end
			seats[oldKey] = nil
			seats[key] = oldChair
			return true
		end
		local pChair = spawnSceneObject("coruscant", chairTemplate, x, height, y, cellID, heading)
		seats[key] = pChair
		return pChair ~= nil
	end

	local cut = math.asin(4.5 / 26)
	local centerY = -15 + 24 * math.cos(cut)
	local sectorAngle = (2 * math.pi - 2 * cut) / 64
	local atan2 = math.atan2 or math.atan
	local function position(sector, radius)
		local i = math.floor(sector)
		local t = sector - i
		local a = cut + i * sectorAngle
		local b = a + sectorAngle
		return radius * 26 * ((1-t) * math.sin(a) + t * math.sin(b)),
			centerY - radius * 24 * ((1-t) * math.cos(a) + t * math.cos(b))
	end

	-- Each bank has 98 chairs. Shorter inner arcs take fewer seats.
	-- Keep the flat cross-row passage in front of the chairs and the sit hardpoint on the platform.
	local previousCounts = {10, 12, 14, 15, 15, 16, 16}
	local seatsPerRow = {9, 12, 14, 15, 15, 17, 16}
	local pitch = (0.925 - 0.245) / 7
	for _, first in ipairs({1, 17, 33, 49}) do
		local index = 0
		local previousRow, previousSeat = 1, 1
		local sectors = first == 49 and 14 or 13
		for row, count in ipairs(seatsPerRow) do
			local chairs = {}
			rows[#rows + 1] = chairs
			local radius = 0.245 + pitch * (row - 1 + 1.18)
			local height = -2.5 + 5.5 * row / 7
			for seat = 1, count do
				local fraction = (seat - 0.5) / count
				local previousRadius = 0.245 + pitch * (previousRow - 1 + 0.178)
				local previousFraction = (previousSeat - 0.5) / previousCounts[previousRow]
				local previousX, previousY = position(first + sectors * previousFraction, previousRadius)
				local previousHeight = -2.5 + 5.5 * previousRow / 7
				-- Leave room for a full player footprint beside the stair cheeks.
				local inset = 0.30
				local start, finish = first + inset, first + sectors - inset
				if row == 7 and first == 33 then
					start = first + 1.45
				elseif row == 7 and first == 17 then
					finish = first + sectors - 0.5
				end
				local x, y = position(start + (finish - start) * fraction, radius)
				local heading = atan2(-x, centerY - y)
				-- Reuse the corresponding original chair when upgrading an existing cell.
				local oldRow = math.floor(index / 14) + 1
				local oldRadius = 0.38 + 0.41 * (oldRow - 0.5) / 7
				local oldX, oldY = position(first + index % 14 + 0.5, oldRadius)
				if not placeChair(x, height, y, heading, oldX, -3.6 + 6.6 * oldRow / 7, oldY, previousX, previousHeight, previousY) then
					return
				end
				chairs[seat] = {chair = seats[seatKey(x, height, y)], heading = heading}
				index = index + 1
				previousSeat = previousSeat + 1
				if previousSeat > previousCounts[previousRow] then
					previousRow, previousSeat = previousRow + 1, 1
				end
			end
		end
	end

	local boxSeats = {-2.25, 0, 2.25}
	for _, x in ipairs(boxSeats) do
		-- The middle seat's original position lies on the join of two floor sectors.
		local seatX = x == 0 and 0.28 or x
		local priorY = centerY + 23.15
		if seatX ~= x and seats[seatKey(x, 3, centerY + 24.35)] ~= nil then
			priorY = centerY + 24.35
		end
		if not placeChair(seatX, 3, centerY + 24.35, math.pi, x, 3, centerY + 20.8, x, 3, priorY) then
			return
		end
	end
	return rows, #boxSeats
end

-- Pick gaps between occupied seats. Unique slots guarantee at least one patron
-- between parties, and no party can straddle a stair aisle or a row boundary.
local function operaRowPlan(count, vacancies)
	local occupied = count - vacancies
	local slots, gaps = {}, {}
	for i = 1, occupied + 1 do slots[i] = i end
	while vacancies > 0 do
		-- Leave at most four empty seats for each remaining gap.
		local minSize = math.max(2, vacancies - 4 * (#slots - 1))
		local size = math.random(minSize, math.min(4, vacancies))
		if vacancies - size == 1 then
			size = vacancies <= 4 and vacancies or size - 1
		end
		local slot = table.remove(slots, math.random(#slots))
		gaps[slot] = size
		vacancies = vacancies - size
	end

	local row = {}
	for i = 1, occupied + 1 do
		row[#row + 1] = string.rep(".", gaps[i] or 0)
		if i <= occupied then row[#row + 1] = "P" end
	end
	return table.concat(row)
end

local operaChairState = SITTINGONCHAIR or 0x80000 -- CreatureState::SITTINGONCHAIR in Core3.

local function findOperaPatron(id, cellID)
	if id == 0 then return nil end
	local pPatron = getSceneObject(id)
	if pPatron ~= nil and SceneObject(pPatron):getParentID() == cellID and SceneObject(pPatron):isAiAgent()
		and AiAgent(pPatron):getCreatureTemplateName() == "opera_house_patron" then
		return pPatron
	end
	return nil
end

local function seatOperaPatron(seat, key, cellID, seatedPlayers)
	local pPatron = findOperaPatron(readData(key), cellID)
	if pPatron ~= nil and SceneObject(pPatron):getDistanceTo3d(seat.chair) < 0.01 then
		if CreatureObject(pPatron):hasState(operaChairState) ~= 1 then CreatureObject(pPatron):setState(operaChairState) end
		return true
	end
	for _, pPlayer in ipairs(seatedPlayers) do
		if SceneObject(pPlayer):getDistanceTo3d(seat.chair) < 0.55 then return false end
	end

	-- A player's sit request supplies the chair origin in cell space.
	-- Chair playback handles the model's foot hardpoint.
	local chair = SceneObject(seat.chair)
	local x, height, y = chair:getPositionX(), chair:getPositionZ(), chair:getPositionY()
	if pPatron == nil then
		pPatron = spawnMobile("coruscant", "opera_house_patron", 0, x, height, y, math.deg(seat.heading), cellID)
		if pPatron == nil then return false end
		AiAgent(pPatron):addObjectFlag(AI_STATIONARY)
		writeData(key, SceneObject(pPatron):getObjectID())
	else
		-- Reseat a patron spawned with the previous forward offset.
		CreatureObject(pPatron):clearState(operaChairState)
		AiAgent(pPatron):setHomeLocation(x, height, y, getSceneObject(cellID))
		SceneObject(pPatron):setDirectionalHeading(seat.heading)
		SceneObject(pPatron):teleport(x, height, y, cellID)
	end
	CreatureObject(pPatron):setState(operaChairState)
	return true
end

local function vacateOperaSeat(key, cellID)
	local id = readData(key)
	if id == 0 then return end
	local pPatron = findOperaPatron(id, cellID)
	if pPatron ~= nil then SceneObject(pPatron):destroyObjectFromWorld() end
	deleteData(key)
end

function CoruscantEntertainmentScreenPlay:populateOperaAuditorium()
	local rows, boxCount = self:spawnOperaSeating()
	if rows == nil then return end
	local publicCount = 0
	for _, row in ipairs(rows) do publicCount = publicCount + #row end
	local target = math.floor((publicCount + boxCount) * 0.218 + 0.5)
	local cellID = self.operaPerformanceHallCellID
	local pCell = getSceneObject(cellID)
	local seatedPlayers = {}
	for i = 0, SceneObject(pCell):getContainerObjectsSize() - 1 do
		local pObj = SceneObject(pCell):getContainerObject(i)
		if pObj ~= nil and SceneObject(pObj):isPlayerCreature() and CreatureObject(pObj):hasState(operaChairState) == 1 then
			seatedPlayers[#seatedPlayers + 1] = pObj
		end
	end

	local totalSeats, assigned, missing = 0, 0, 0
	for rowIndex, row in ipairs(rows) do
		totalSeats = totalSeats + #row
		local nextAssigned = math.floor(totalSeats * target / publicCount + 0.5)
		local rowKey = self.screenplayName .. ":operaAudience:" .. rowIndex
		local wanted = nextAssigned - assigned
		local plan = readStringData(rowKey) or ""
		local _, planned = plan:gsub("P", "")
		if #plan ~= #row or planned ~= wanted then
			plan = operaRowPlan(#row, #row - wanted)
			writeStringData(rowKey, plan)
		end
		assigned = nextAssigned
		for i, seat in ipairs(row) do
			local key = rowKey .. ":" .. i
			if plan:sub(i, i) == "P" then
				if not seatOperaPatron(seat, key, cellID, seatedPlayers) then missing = missing + 1 end
			else
				vacateOperaSeat(key, cellID)
			end
		end
	end
	if missing > 0 then
		cancelEvent(self.screenplayName, "populateOperaAuditorium", pCell)
		createEvent(60000, self.screenplayName, "populateOperaAuditorium", pCell, "")
	end
end

function CoruscantEntertainmentScreenPlay:spawnPalaceMusicAreas()
	self:spawnCouncilChamberMusicArea()
	self:spawnPalaceMusicRectangle("Great Hall", self.greatHallCellID, -263, 4594, 25, 5003, 1.2, "enteredGreatHall", "exitedPalaceMusicArea")

	-- The throne room and both lift landings share a cell. The audience floor starts at the south doorway.
	self:spawnPalaceMusicRectangle("Throne Room", self.throneRoomCellID, -129, 4800.25, -101, 4827.3, 333, "enteredThroneRoom", "exitedPalaceMusicArea")
	-- Core3 only sends a cell-bound EXITEDAREA on a cell change. Walking back into the lobby also stops the theme.
	self:spawnPalaceMusicRectangle("Throne Lift Lobby", self.throneRoomCellID, -117.2, 4793.8, -112.8, 4800.2495, 333, "exitedPalaceMusicArea")
end

function CoruscantEntertainmentScreenPlay:spawnPalaceMusicRectangle(name, cellID, x1, y1, x2, y2, height, onEnter, onExit)
	local pCell = getSceneObject(cellID)
	if (pCell == nil or not SceneObject(pCell):isCellObject()) then
		print(self.screenplayName .. ": " .. name .. " cell missing, skipping music area")
		return
	end

	local pArea = spawnRectangularActiveArea("coruscant", "object/active_area.iff", x1, y1, x2, y2, height, cellID)
	if (pArea == nil) then
		print(self.screenplayName .. ": failed to spawn " .. name .. " music area")
		return
	end

	createObserver(ENTEREDAREA, self.screenplayName, onEnter, pArea)
	if (onExit ~= nil) then
		createObserver(EXITEDAREA, self.screenplayName, onExit, pArea)
	end
end

function CoruscantEntertainmentScreenPlay:spawnCouncilChamberMusicArea()
	local pCell = getSceneObject(self.councilChamberCellID)
	if (pCell == nil or not SceneObject(pCell):isCellObject()) then
		print(self.screenplayName .. ": Council Chamber cell missing, skipping music area")
		return
	end

	-- Active areas use world coordinates. The cell filter separates the chamber from the lift.
	local pArea = spawnActiveArea("coruscant", "object/active_area.iff", -181.45, 306, 4863.78, 12, self.councilChamberCellID)
	if (pArea == nil) then
		print(self.screenplayName .. ": failed to spawn Council Chamber music area")
		return
	end

	createObserver(ENTEREDAREA, self.screenplayName, "enteredCouncilChamber", pArea)
	createObserver(EXITEDAREA, self.screenplayName, "exitedPalaceMusicArea", pArea)
end

-- The installed 48 kHz MP3 contains 7,509 audio frames of 1,152 samples.
-- Scripted music messages accept finite 2D sounds; repeat the original cue.
local operaPerformanceMs = 180216

local function operaMusicKey(pPlayer)
	return string.format("CoruscantEntertainment:operaMusic:%.0f", SceneObject(pPlayer):getObjectID())
end

function CoruscantEntertainmentScreenPlay:enteredOperaAuditorium(pArea, pPlayer)
	if pPlayer == nil or not SceneObject(pPlayer):isPlayerCreature() then return 0 end
	local areaID = SceneObject(pArea):getObjectID()
	if SceneObject(pPlayer):getParentID() ~= self.operaPerformanceHallCellID or not TangibleObject(pPlayer):hasActiveArea(areaID) then return 0 end

	cancelEvent(self.screenplayName, "repeatOperaMusic", pPlayer)
	local visit = getTimestampMilli()
	writeData(operaMusicKey(pPlayer), visit)
	CreatureObject(pPlayer):playBackgroundMusic("sound/mus_squidlake.snd")
	createEvent(operaPerformanceMs, self.screenplayName, "repeatOperaMusic", pPlayer, string.format("%.0f/%.0f", areaID, visit))
	return 0
end

function CoruscantEntertainmentScreenPlay:repeatOperaMusic(pPlayer, args)
	if pPlayer == nil then return end
	local areaID, visit = args:match("^(%d+)/(%d+)$")
	local key = operaMusicKey(pPlayer)
	if visit == nil or readData(key) ~= tonumber(visit) then return end
	local pGhost = CreatureObject(pPlayer):getPlayerObject()
	if pGhost == nil or not PlayerObject(pGhost):isOnline() or SceneObject(pPlayer):getParentID() ~= self.operaPerformanceHallCellID
		or not TangibleObject(pPlayer):hasActiveArea(tonumber(areaID)) then
		deleteData(key)
		return
	end
	CreatureObject(pPlayer):playBackgroundMusic("sound/mus_squidlake.snd")
	createEvent(operaPerformanceMs, self.screenplayName, "repeatOperaMusic", pPlayer, args)
end

function CoruscantEntertainmentScreenPlay:exitedOperaAuditorium(pArea, pPlayer)
	if pPlayer ~= nil and SceneObject(pPlayer):isPlayerCreature() then
		if SceneObject(pPlayer):getParentID() == self.operaPerformanceHallCellID and TangibleObject(pPlayer):hasActiveArea(SceneObject(pArea):getObjectID()) then return 0 end
		deleteData(operaMusicKey(pPlayer))
		cancelEvent(self.screenplayName, "repeatOperaMusic", pPlayer)
		CreatureObject(pPlayer):playBackgroundMusic("sound/music_silence.snd")
	end
	return 0
end

function CoruscantEntertainmentScreenPlay:enteredCouncilChamber(pArea, pObject)
	if (pObject ~= nil and SceneObject(pObject):isPlayerCreature()) then
		CreatureObject(pObject):playMusicMessage("sound/mus_ruminations.snd")
	end
	return 0
end

function CoruscantEntertainmentScreenPlay:enteredGreatHall(pArea, pObject)
	if (pObject ~= nil and SceneObject(pObject):isPlayerCreature()) then
		CreatureObject(pObject):playMusicMessage("sound/mus_isd_hangar2.snd")
	end
	return 0
end

function CoruscantEntertainmentScreenPlay:enteredThroneRoom(pArea, pObject)
	if (pObject ~= nil and SceneObject(pObject):isPlayerCreature()) then
		CreatureObject(pObject):playMusicMessage("sound/music_emperor_theme_stereo.snd")
	end
	return 0
end

function CoruscantEntertainmentScreenPlay:exitedPalaceMusicArea(pArea, pObject)
	if (pObject ~= nil and SceneObject(pObject):isPlayerCreature()) then
		CreatureObject(pObject):playMusicMessage("sound/music_silence.snd")
	end
	return 0
end

function CoruscantEntertainmentScreenPlay:spawnMountedSwoopPatrol()
	local distances = CityScreenPlay:getVehiclePatrolSpawnDistances(self.mountedSwoopRoute, self.mountedSwoopRacerCount)
	for racerIndex, distance in ipairs(distances) do
		self:spawnMountedSwoopRacer(racerIndex, distance)
	end
end

function CoruscantEntertainmentScreenPlay:customizeMountedSwoop(pVehicle, racerIndex)
	local vehicle = TangibleObject(pVehicle)
	local variables = {"/private/index_color_1", "/private/index_color_2", "/private/index_color_0"}
	local combination = racerIndex - 1
	local combinationsAvailable = 1

	for channel, variable in ipairs(variables) do
		local colorCount = vehicle:getPaletteColorCount(variable)

		if (colorCount > 0) then
			local choices = math.min(colorCount, self.mountedSwoopRacerCount)
			local colorIndex = math.floor((combination % choices) * colorCount / choices)

			-- Rotate the accents without repeating a frame/trim combination.
			if (channel > 1) then
				colorIndex = (colorIndex + ((racerIndex - 1) % combinationsAvailable) * 7) % colorCount
			end

			vehicle:setCustomizationVariable(variable, colorIndex)
			combination = math.floor(combination / choices)
			combinationsAvailable = combinationsAvailable * choices
		end
	end

	if (racerIndex == 1 and combinationsAvailable < self.mountedSwoopRacerCount) then
		print(self.screenplayName .. ": swoop palettes provide fewer than " .. self.mountedSwoopRacerCount .. " unique color combinations")
	end
end

function CoruscantEntertainmentScreenPlay:getMountedSwoopRoutePoint(racerIndex, pointIndex)
	local point = self.mountedSwoopRoute[pointIndex]

	if (racerIndex == 1) then
		return {point[1], point[2], point[3]}
	end

	local offsetDistance = 1 + ((racerIndex + pointIndex * 3) % 3) * 0.5
	local offsetAngle = math.rad((racerIndex * 47 + pointIndex * 73) % 360)
	local offsetX = math.cos(offsetAngle) * offsetDistance
	local offsetY = math.sin(offsetAngle) * offsetDistance

	return {point[1] + offsetX, point[2], point[3] + offsetY}
end

function CoruscantEntertainmentScreenPlay:spawnMountedSwoopRacer(racerIndex, distance)
	local spawn = self.mountedSwoopRoute[1]
	local pointIndex = 2
	for i = 1, #self.mountedSwoopRoute do
		local point = self.mountedSwoopRoute[i]
		local nextIndex = i % #self.mountedSwoopRoute + 1
		local nextPoint = self.mountedSwoopRoute[nextIndex]
		local dx = nextPoint[1] - point[1]
		local dy = nextPoint[3] - point[3]
		local segmentLength = math.sqrt(dx * dx + dy * dy)
		if (distance < segmentLength) then
			local progress = distance / segmentLength
			spawn = {point[1] + dx * progress, point[2] + (nextPoint[2] - point[2]) * progress, point[3] + dy * progress}
			pointIndex = nextIndex
			break
		end
		distance = distance - segmentLength
	end

	local target = self:getMountedSwoopRoutePoint(racerIndex, pointIndex)
	local heading = math.atan(target[1] - spawn[1], target[3] - spawn[3])
	local riderTemplate = racerIndex % 2 == 0 and "ambient_valarian_swooper" or "ambient_jabba_swooper"
	local pVehicle = spawnSceneObject("coruscant", "object/mobile/vehicle/speederbike_swoop.iff", spawn[1], spawn[2], spawn[3], 0, heading)
	local pRider = spawnMobile("coruscant", riderTemplate, 0, spawn[1] + 2, spawn[2], spawn[3], math.deg(heading), 0)

	if (pVehicle == nil or pRider == nil) then
		if (pVehicle ~= nil) then
			SceneObject(pVehicle):destroyObjectFromWorld()
		end

		if (pRider ~= nil) then
			SceneObject(pRider):destroyObjectFromWorld()
		end

		return
	end

	self:customizeMountedSwoop(pVehicle, racerIndex)

	if not mountNpc(pRider, pVehicle) then
		AiAgent(pRider):info("Mounted swoop patrol failed to attach to its swoop")
		return
	end

	CreatureObject(pRider):clearOptionBit(AIENABLED)

	local vehicleID = SceneObject(pVehicle):getObjectID()

	writeData(vehicleID .. ":mountedSwoopRacerIndex", racerIndex)
	writeData(vehicleID .. ":mountedSwoopRoutePoint", pointIndex)
	createEvent(self.mountedSwoopUpdateInterval + ((racerIndex - 1) % 10) * 10, self.screenplayName, "moveMountedSwoopPatrol", pVehicle, "")
end

function CoruscantEntertainmentScreenPlay:moveMountedSwoopPatrol(pVehicle)
	if (pVehicle == nil or SceneObject(pVehicle):getZoneName() == "") then
		return
	end

	local vehicle = SceneObject(pVehicle)
	local vehicleID = vehicle:getObjectID()
	local racerIndex = readData(vehicleID .. ":mountedSwoopRacerIndex")
	local pointIndex = readData(vehicleID .. ":mountedSwoopRoutePoint")
	local target = self:getMountedSwoopRoutePoint(racerIndex, pointIndex)
	local currentX = vehicle:getPositionX()
	local currentZ = vehicle:getPositionZ()
	local currentY = vehicle:getPositionY()
	local dx = target[1] - currentX
	local dy = target[3] - currentY
	local distance = math.sqrt(dx * dx + dy * dy)
	local step = self.mountedSwoopSpeed * self.mountedSwoopUpdateInterval / 1000

	if (distance <= step) then
		currentX = target[1]
		currentZ = target[2]
		currentY = target[3]
		pointIndex = pointIndex + 1

		if (pointIndex > #self.mountedSwoopRoute) then
			pointIndex = 1
		end

	else
		currentX = currentX + dx / distance * step
		currentZ = currentZ + (target[2] - currentZ) / distance * step
		currentY = currentY + dy / distance * step
	end

	local canMove, detourX, detourZ, detourY = canMoveVehiclePatrol(pVehicle, currentX, currentZ, currentY, self.mountedSwoopSpeed, self.mountedSwoopUpdateInterval)
	if not canMove then
		if (detourX ~= nil) then
			vehicle:setDirectionalHeading(math.atan(detourX - vehicle:getPositionX(), detourY - vehicle:getPositionY()))
			checkVehiclePatrolImpact(pVehicle, detourX, detourZ, detourY, self.mountedSwoopSpeed)
			vehicle:teleport(detourX, detourZ, detourY, 0)
		end
		createEvent(self.mountedSwoopUpdateInterval, self.screenplayName, "moveMountedSwoopPatrol", pVehicle, "")
		return
	end

	writeData(vehicleID .. ":mountedSwoopRoutePoint", pointIndex)
	if (distance > 0) then
		vehicle:setDirectionalHeading(math.atan(dx, dy))
	end

	checkVehiclePatrolImpact(pVehicle, currentX, currentZ, currentY, self.mountedSwoopSpeed)
	vehicle:teleport(currentX, currentZ, currentY, 0)
	createEvent(self.mountedSwoopUpdateInterval, self.screenplayName, "moveMountedSwoopPatrol", pVehicle, "")
end

-- The parked craft face north. Stations are offsets from the hull origin, in metres.
local apronStations = {
	strut = {mobile = "pit_droid", x = -2.26, y = 3.85, heading = 115, actions = {"manipulate_low", "manipulate_medium"}},
	coolant = {mobile = "le_repair_droid", x = -2.73, y = -3.68, heading = 90, actions = {"manipulate_high", "manipulate_low"}},
	sensor = {mobile = "le_repair_droid", x = -0.33, y = 6.17, heading = 165, actions = {"manipulate_high", "manipulate_low"}},
	r2 = {mobile = "r2", x = -2.56, y = -1.42, heading = 90, actions = {"sp_10", "manipulate_medium"}},
	r4 = {mobile = "r4", x = -2.56, y = -1.42, heading = 90, actions = {"sp_10", "manipulate_medium"}},
}

local eastApronBays = {
	{y = -216, crew = {{"strut", "DUM-17 (Landing Gear)"}, {"r4", "R4-C7 (Hull Diagnostics)"}}},
	{y = -186, crew = {{"coolant", "LE-32 (Cooling Systems)"}}},
	{y = -156, crew = {{"r2", "R2-V8 (Hull Diagnostics)"}, {"sensor", "LE-46 (Sensor Technician)"}}},
	{y = -126, crew = {{"strut", "DUM-29 (Landing Gear)"}}},
	{y = -96, crew = {{"coolant", "LE-58 (Cooling Systems)"}, {"strut", "DUM-41 (Landing Gear)"}}},
	{y = -66, crew = {{"r4", "R4-K2 (Hull Diagnostics)"}}},
}

function CoruscantEntertainmentScreenPlay:spawnEastApronShuttles()
	for index, bay in ipairs(eastApronBays) do
		local key = self.screenplayName .. ":eastApron:" .. bay.y
		local pShuttle = getSceneObject(readData(key))
		if pShuttle == nil then
			pShuttle = spawnSceneObject("coruscant", "object/static/vehicle/coco_imperial_passenger_shuttle.iff", -1799, 40, bay.y, 0, 0)
		end
		if pShuttle ~= nil then
			writeData(key, SceneObject(pShuttle):getObjectID())
			local shift = readData(key .. ":shift") + 1
			writeData(key .. ":shift", shift)
			createEvent(650 * index, self.screenplayName, "serviceEastApronBay", pShuttle, index .. "/" .. shift .. "/0")
		end
	end
end

function CoruscantEntertainmentScreenPlay:serviceEastApronBay(pShuttle, args)
	if pShuttle == nil or SceneObject(pShuttle):getZoneName() ~= "coruscant" then return 0 end
	local index, shift, turn = string.match(args, "^(%d+)/(%d+)/(%d+)$")
	local bay = eastApronBays[tonumber(index)]
	if bay == nil then return 0 end
	local key = self.screenplayName .. ":eastApron:" .. bay.y
	if readData(key .. ":shift") ~= tonumber(shift) or readData(key) ~= SceneObject(pShuttle):getObjectID() then return 0 end

	-- Alternate technicians at paired stands so they work independently.
	turn = tonumber(turn)
	local count = #bay.crew
	local slot = turn % count + 1
	local assignment = bay.crew[slot]
	local station = apronStations[assignment[1]]
	local postKey = key .. ":" .. slot
	local pDroid = getSceneObject(readData(postKey))
	if pDroid == nil then
		local hull = SceneObject(pShuttle)
		pDroid = spawnMobile("coruscant", station.mobile, 0, hull:getWorldPositionX() + station.x, hull:getWorldPositionZ(),
			hull:getWorldPositionY() + station.y, station.heading, 0)
		if pDroid ~= nil then
			AiAgent(pDroid):addObjectFlag(AI_STATIONARY)
			CreatureObject(pDroid):setPvpStatusBitmask(0)
			CreatureObject(pDroid):setOptionBit(INVULNERABLE)
			SceneObject(pDroid):setCustomObjectName(assignment[2])
			writeData(postKey, SceneObject(pDroid):getObjectID())
		end
	end
	if pDroid ~= nil then
		local action = station.actions[math.floor(turn / count) % #station.actions + 1]
		CreatureObject(pDroid):doAnimation(action)
		if action == "sp_10" then
			-- The astromech's five-second repair-arm clip includes a welding pass.
			SceneObject(pDroid):playEffect("clienteffect/space_command/astromech_repair_welder.cef", "")
		end
	end
	local delay = math.floor(math.random(7200, 10400) / count)
	createEvent(delay, self.screenplayName, "serviceEastApronBay", pShuttle, index .. "/" .. shift .. "/" .. (turn + 1))
	return 0
end

function CoruscantEntertainmentScreenPlay:spawnSceneObjects()

-- Entertainment District Caberet Cantina
  spawnSceneObject("coruscant", "object/tangible/furniture/all/frn_all_couch_divan_s1.iff", 0.0, -0.7, -7.3, 37000721, math.rad(180) )
  spawnSceneObject("coruscant", "object/tangible/furniture/all/frn_all_couch_divan_s1.iff", -3.1, -0.7, -8.0, 37000721, math.rad(142) )
  spawnSceneObject("coruscant", "object/tangible/furniture/all/frn_all_couch_divan_s1.iff", 3.1, -0.7, -8.0, 37000721, math.rad(-142) )
  spawnSceneObject("coruscant", "object/tangible/furniture/all/frn_all_couch_divan_s1.iff", 4.9, -0.7, -11.0, 37000721, math.rad(-90) )
  spawnSceneObject("coruscant", "object/tangible/furniture/all/frn_all_couch_divan_s1.iff", -4.9, -0.7, -11.0, 37000721, math.rad(90) )
  spawnSceneObject("coruscant", "object/tangible/furniture/all/frn_all_couch_divan_s1.iff", -6.1, -0.7, -6.9, 37000721, math.rad(142) )
  spawnSceneObject("coruscant", "object/tangible/furniture/all/frn_all_couch_divan_s1.iff", 6.1, -0.7, -6.9, 37000721, math.rad(-142) )
  spawnSceneObject("coruscant", "object/tangible/furniture/all/frn_all_couch_divan_s1.iff", 2.5, -0.7, -4.3, 37000721, math.rad(-168) ) 
  spawnSceneObject("coruscant", "object/tangible/furniture/all/frn_all_couch_divan_s1.iff", -2.5, -0.7, -4.3, 37000721, math.rad(168) )
  spawnSceneObject("coruscant", "object/tangible/furniture/all/frn_all_couch_divan_s1.iff", 0.0, -0.7, -3.7, 37000721, math.rad(180) )

  spawnSceneObject("coruscant", "object/tangible/furniture/all/frn_all_table_s03.iff", -11.7, 0.5, -3.2, 37000721, math.rad(0) )
  spawnSceneObject("coruscant", "object/tangible/furniture/all/frn_all_table_s03.iff", -11.7, 0.5, -11.9, 37000721, math.rad(0) )
  spawnSceneObject("coruscant", "object/tangible/furniture/all/frn_all_table_s03.iff", 11.7, 0.5, -3.2, 37000721, math.rad(0) )
  spawnSceneObject("coruscant", "object/tangible/furniture/all/frn_all_table_s03.iff", 11.7, 0.5, -11.9, 37000721, math.rad(0) )
  
  spawnSceneObject("coruscant", "object/tangible/furniture/modern/chair_modern_style_01.iff", -11.8, 0.5, -1.2, 37000721, math.rad(180) )
  spawnSceneObject("coruscant", "object/tangible/furniture/modern/chair_modern_style_01.iff", -11.8, 0.5, -5.2, 37000721, math.rad(0) )
  spawnSceneObject("coruscant", "object/tangible/furniture/modern/chair_modern_style_01.iff", -13.0, 0.5, -4.7, 37000721, math.rad(51) )
  spawnSceneObject("coruscant", "object/tangible/furniture/modern/chair_modern_style_01.iff", -13.0, 0.5, -2.0, 37000721, math.rad(128) )
  
  spawnSceneObject("coruscant", "object/tangible/furniture/modern/chair_modern_style_01.iff", -11.8, 0.5, -9.9, 37000721, math.rad(180) )
  spawnSceneObject("coruscant", "object/tangible/furniture/modern/chair_modern_style_01.iff", -11.8, 0.5, -14.0, 37000721, math.rad(0) )
  spawnSceneObject("coruscant", "object/tangible/furniture/modern/chair_modern_style_01.iff", -13.0, 0.5, -13.3, 37000721, math.rad(51) )
  spawnSceneObject("coruscant", "object/tangible/furniture/modern/chair_modern_style_01.iff", -13.0, 0.5, -10.6, 37000721, math.rad(128) )
  
  spawnSceneObject("coruscant", "object/tangible/furniture/modern/chair_modern_style_01.iff", 11.8, 0.5, -1.2, 37000721, math.rad(180) )
  spawnSceneObject("coruscant", "object/tangible/furniture/modern/chair_modern_style_01.iff", 11.8, 0.5, -5.2, 37000721, math.rad(0) )
  spawnSceneObject("coruscant", "object/tangible/furniture/modern/chair_modern_style_01.iff", 13.0, 0.5, -4.7, 37000721, math.rad(51) )
  spawnSceneObject("coruscant", "object/tangible/furniture/modern/chair_modern_style_01.iff", 13.0, 0.5, -2.0, 37000721, math.rad(128) )
  
  spawnSceneObject("coruscant", "object/tangible/furniture/modern/chair_modern_style_01.iff", 11.8, 0.5, -9.9, 37000721, math.rad(180) )
  spawnSceneObject("coruscant", "object/tangible/furniture/modern/chair_modern_style_01.iff", 11.8, 0.5, -14.0, 37000721, math.rad(0) )
  spawnSceneObject("coruscant", "object/tangible/furniture/modern/chair_modern_style_01.iff", 13.0, 0.5, -13.3, 37000721, math.rad(51) )
  spawnSceneObject("coruscant", "object/tangible/furniture/modern/chair_modern_style_01.iff", 13.0, 0.5, -10.6, 37000721, math.rad(128) )
  
   
-- Entertainment District Sports Bar Cantina

  spawnSceneObject("coruscant", "object/tangible/furniture/all/frn_all_table_s03.iff", -7.7, 0.25, -3.25, 37000714, math.rad(0) )
  spawnSceneObject("coruscant", "object/tangible/furniture/all/frn_all_table_s03.iff", -7.5, 3.3, -16.98, 37000714, math.rad(0) )
  spawnSceneObject("coruscant", "object/tangible/furniture/all/frn_all_table_s03.iff", 7.7, 0.25, -3.25, 37000714, math.rad(0) )
  spawnSceneObject("coruscant", "object/tangible/furniture/all/frn_all_table_s03.iff", 7.5, 3.3, -16.98, 37000714, math.rad(0) )
  
   spawnSceneObject("coruscant", "object/static/structure/general/streetlamp_small_blue_style_01_on.iff", -12.2, 0.25, 1.6, 37000714, math.rad(0) )
  spawnSceneObject("coruscant", "object/static/structure/general/streetlamp_small_blue_style_01_on.iff", -13.2, 3.3, -18.1, 37000714, math.rad(0) )
  spawnSceneObject("coruscant", "object/static/structure/general/streetlamp_small_blue_style_01_on.iff", 12.2, 0.25, 1.6, 37000714, math.rad(0) )
  spawnSceneObject("coruscant", "object/static/structure/general/streetlamp_small_blue_style_01_on.iff", 13.2, 3.3, -18.1, 37000714, math.rad(0) )
  
  
  spawnSceneObject("coruscant", "object/tangible/furniture/modern/chair_modern_style_01.iff", -7.7, 0.25, -1.92, 37000714, math.rad(180) )
  spawnSceneObject("coruscant", "object/tangible/furniture/modern/chair_modern_style_01.iff", -7.7, 0.25, -4.58, 37000714, math.rad(0) )
  spawnSceneObject("coruscant", "object/tangible/furniture/modern/chair_modern_style_01.iff", -9.15, 0.25, -3.25, 37000714, math.rad(90) )
  spawnSceneObject("coruscant", "object/tangible/furniture/modern/chair_modern_style_01.iff", -6.25, 0.25, -3.25, 37000714, math.rad(-90) )
  
  spawnSceneObject("coruscant", "object/tangible/furniture/modern/chair_modern_style_01.iff", -7.5, 3.3, -15.65, 37000714, math.rad(180) )
  spawnSceneObject("coruscant", "object/tangible/furniture/modern/chair_modern_style_01.iff", -7.5, 3.3, -18.31, 37000714, math.rad(0) )
  spawnSceneObject("coruscant", "object/tangible/furniture/modern/chair_modern_style_01.iff", -8.95, 3.3, -16.98, 37000714, math.rad(90) )
  spawnSceneObject("coruscant", "object/tangible/furniture/modern/chair_modern_style_01.iff", -6.05, 3.3, -16.98, 37000714, math.rad(-90) )
  
  spawnSceneObject("coruscant", "object/tangible/furniture/modern/chair_modern_style_01.iff", 7.7, 0.25, -1.92, 37000714, math.rad(180) )
  spawnSceneObject("coruscant", "object/tangible/furniture/modern/chair_modern_style_01.iff", 7.7, 0.25, -4.58, 37000714, math.rad(0) )
  spawnSceneObject("coruscant", "object/tangible/furniture/modern/chair_modern_style_01.iff", 6.25, 0.25, -3.25, 37000714, math.rad(90) )
  spawnSceneObject("coruscant", "object/tangible/furniture/modern/chair_modern_style_01.iff", 9.15, 0.25, -3.25, 37000714, math.rad(-90) )
  
  spawnSceneObject("coruscant", "object/tangible/furniture/modern/chair_modern_style_01.iff", 7.5, 3.3, -15.65, 37000714, math.rad(180) )
  spawnSceneObject("coruscant", "object/tangible/furniture/modern/chair_modern_style_01.iff", 7.5, 3.3, -18.31, 37000714, math.rad(0) )
  spawnSceneObject("coruscant", "object/tangible/furniture/modern/chair_modern_style_01.iff", 6.05, 3.3, -16.98, 37000714, math.rad(90) )
  spawnSceneObject("coruscant", "object/tangible/furniture/modern/chair_modern_style_01.iff", 8.95, 3.3, -16.98, 37000714, math.rad(-90) )
  
  spawnSceneObject("coruscant", "object/tangible/gambling/wheel/roulette.iff", 0, 0.25, -14, 37000714, math.rad(0) )
  spawnSceneObject("coruscant", "object/tangible/gambling/wheel/roulette.iff", -5.65, 0.25, -10.6, 37000714, math.rad(47) )
  spawnSceneObject("coruscant", "object/tangible/gambling/wheel/roulette.iff", 5.65, 0.25, -10.6, 37000714, math.rad(-47) )
     
-- Starport Static Objects
  spawnSceneObject("coruscant", "object/static/structure/general/streetlamp_small_blue_style_01_on.iff", 12.2, 0.6, 50.2, 37000200, math.rad(0) )
  spawnSceneObject("coruscant", "object/static/structure/general/streetlamp_small_blue_style_01_on.iff", -0.2, 0.6, 48.1, 37000200, math.rad(0) )
  spawnSceneObject("coruscant", "object/static/structure/general/streetlamp_small_blue_style_01_on.iff", -13.5, 0.6, 50.9, 37000200, math.rad(0) )
 

 --          :::: Starport District ::::
  
  -- Starport District Cantina
  
  spawnSceneObject("coruscant", "object/tangible/furniture/all/frn_all_table_s03.iff", -11.7, 0.5, -3.2, 37000316, math.rad(0) )
  spawnSceneObject("coruscant", "object/tangible/furniture/all/frn_all_table_s03.iff", -11.7, 0.5, -11.9, 37000316, math.rad(0) )
  spawnSceneObject("coruscant", "object/tangible/furniture/all/frn_all_table_s03.iff", 11.7, 0.5, -3.2, 37000316, math.rad(0) )
  spawnSceneObject("coruscant", "object/tangible/furniture/all/frn_all_table_s03.iff", 11.7, 0.5, -11.9, 37000316, math.rad(0) )
  
  spawnSceneObject("coruscant", "object/static/structure/general/streetlamp_small_green_style_01_on.iff", -11.7, 0.5, -3.2, 37000316, math.rad(0) )
  spawnSceneObject("coruscant", "object/static/structure/general/streetlamp_small_green_style_01_on.iff", -11.7, 0.5, -11.9, 37000316, math.rad(0) )
  spawnSceneObject("coruscant", "object/static/structure/general/streetlamp_small_green_style_01_on.iff", 11.7, 0.5, -3.2, 37000316, math.rad(0) )
  spawnSceneObject("coruscant", "object/static/structure/general/streetlamp_small_green_style_01_on.iff", 11.7, 0.5, -11.9, 37000316, math.rad(0) )
  
  
  spawnSceneObject("coruscant", "object/tangible/furniture/modern/chair_modern_style_01.iff", -11.8, 0.5, -1.2, 37000316, math.rad(180) )
  spawnSceneObject("coruscant", "object/tangible/furniture/modern/chair_modern_style_01.iff", -11.8, 0.5, -5.2, 37000316, math.rad(0) )
  spawnSceneObject("coruscant", "object/tangible/furniture/modern/chair_modern_style_01.iff", -13.0, 0.5, -4.7, 37000316, math.rad(51) )
  spawnSceneObject("coruscant", "object/tangible/furniture/modern/chair_modern_style_01.iff", -13.0, 0.5, -2.0, 37000316, math.rad(128) )
  
  spawnSceneObject("coruscant", "object/tangible/furniture/modern/chair_modern_style_01.iff", -11.8, 0.5, -9.9, 37000316, math.rad(180) )
  spawnSceneObject("coruscant", "object/tangible/furniture/modern/chair_modern_style_01.iff", -11.8, 0.5, -14.0, 37000316, math.rad(0) )
  spawnSceneObject("coruscant", "object/tangible/furniture/modern/chair_modern_style_01.iff", -13.0, 0.5, -13.3, 37000316, math.rad(51) )
  spawnSceneObject("coruscant", "object/tangible/furniture/modern/chair_modern_style_01.iff", -13.0, 0.5, -10.6, 37000316, math.rad(128) )
  
  spawnSceneObject("coruscant", "object/tangible/furniture/modern/chair_modern_style_01.iff", 11.8, 0.5, -1.2, 37000316, math.rad(180) )
  spawnSceneObject("coruscant", "object/tangible/furniture/modern/chair_modern_style_01.iff", 11.8, 0.5, -5.2, 37000316, math.rad(0) )
  spawnSceneObject("coruscant", "object/tangible/furniture/modern/chair_modern_style_01.iff", 13.0, 0.5, -4.7, 37000316, math.rad(51) )
  spawnSceneObject("coruscant", "object/tangible/furniture/modern/chair_modern_style_01.iff", 13.0, 0.5, -2.0, 37000316, math.rad(128) )
  
  spawnSceneObject("coruscant", "object/tangible/furniture/modern/chair_modern_style_01.iff", 11.8, 0.5, -9.9, 37000316, math.rad(180) )
  spawnSceneObject("coruscant", "object/tangible/furniture/modern/chair_modern_style_01.iff", 11.8, 0.5, -14.0, 37000316, math.rad(0) )
  spawnSceneObject("coruscant", "object/tangible/furniture/modern/chair_modern_style_01.iff", 13.0, 0.5, -13.3, 37000316, math.rad(51) )
  spawnSceneObject("coruscant", "object/tangible/furniture/modern/chair_modern_style_01.iff", 13.0, 0.5, -10.6, 37000316, math.rad(128) )
  
  spawnSceneObject("coruscant", "object/tangible/gambling/wheel/roulette.iff", 0.0, -0.7, -6.0, 37000316, math.rad(0) )
  spawnSceneObject("coruscant", "object/tangible/gambling/wheel/roulette.iff", 4.8, -0.7, -8.6, 37000316, math.rad(0) )
  spawnSceneObject("coruscant", "object/tangible/gambling/wheel/roulette.iff", -4.8, -0.7, -8.6, 37000316, math.rad(0) )


-- Collective Commerce district Objects
  --Dex's Diner
  spawnSceneObject("coruscant", "object/tangible/furniture/modern/bar_piece_curve_s1.iff", 3.8, 0.1, -2.2, 37000549, math.rad(0) )
  spawnSceneObject("coruscant", "object/tangible/furniture/modern/bar_piece_straight_s2.iff", -1, 0.1, -1.3, 37000549, math.rad(0) )
  spawnSceneObject("coruscant", "object/tangible/furniture/modern/bar_piece_straight_s1.iff", -5.5, 0.1, -1.9, 37000549, math.rad(180) )
  spawnSceneObject("coruscant", "object/tangible/furniture/modern/bar_counter_s1.iff", 2.0, -0.1, 3.6, 37000549, math.rad(90) )
  spawnSceneObject("coruscant", "object/tangible/furniture/modern/bar_counter_s1.iff", -2.0, -0.1, 3.6, 37000549, math.rad(90) )
  spawnSceneObject("coruscant", "object/tangible/furniture/modern/bar_counter_s1.iff", -5.7, -0.1, 3.6, 37000549, math.rad(90) )
  spawnSceneObject("coruscant", "object/tangible/furniture/cheap/chair_s01.iff", 3.5, 0.1, 3.5, 37000549, math.rad(-90) )
  spawnSceneObject("coruscant", "object/tangible/furniture/cheap/chair_s01.iff", 0.8, 0.1, 3.5, 37000549, math.rad(90) )
  spawnSceneObject("coruscant", "object/tangible/furniture/cheap/chair_s01.iff", -0.6, 0.1, 3.5, 37000549, math.rad(-90) )
  spawnSceneObject("coruscant", "object/tangible/furniture/cheap/chair_s01.iff", -3.2, 0.1, 3.5, 37000549, math.rad(90) )
  spawnSceneObject("coruscant", "object/tangible/furniture/cheap/chair_s01.iff", -4.5, 0.1, 3.5, 37000549, math.rad(-90) )
  spawnSceneObject("coruscant", "object/tangible/furniture/cheap/chair_s01.iff", -6.7, 0.1, 3.5, 37000549, math.rad(90) )
  spawnSceneObject("coruscant", "object/static/structure/general/all_foodcart_s01.iff", -1.8, 0.1, -7.5, 37000549, math.rad(90) )
  --exterior
  spawnSceneObject("coruscant", "object/static/structure/corellia/corl_fountain_brazier_square_s01.iff", -1898.7, 40, -178.2, 0, math.rad(90) )
  spawnSceneObject("coruscant", "object/static/structure/corellia/corl_fountain_brazier_square_s01.iff", -1868.2, 40, -47, 0, math.rad(90) )

  self:spawnEastApronShuttles()
  
  spawnSceneObject("coruscant", "object/static/vehicle/e3/landspeeder.iff", -1850, 40, -135, 0, math.rad(90) )
  spawnSceneObject("coruscant", "object/static/vehicle/e3/landspeeder.iff", -1850, 40, -140, 0, math.rad(90) )
  -- Captured imperial bunker
  
  
    --Lower CityCantina Static Objects
  spawnSceneObject("coruscant", "object/static/structure/general/streetlamp_small_blue_style_01_on.iff", 27.1, -0.9, 12.0, 37000970, math.rad(0) )
  spawnSceneObject("coruscant", "object/static/structure/general/streetlamp_small_blue_style_01_on.iff", 27.1, -0.9, -10.9, 37000970, math.rad(0) )
  spawnSceneObject("coruscant", "object/static/structure/general/streetlamp_small_blue_style_01_on.iff", -16.4, -0.9, 0.4, 37000970, math.rad(0) )
  spawnSceneObject("coruscant", "object/static/structure/general/streetlamp_small_blue_style_01_on.iff", 15.0, -0.9, -3.9, 37000970, math.rad(0) )
  spawnSceneObject("coruscant", "object/static/structure/general/streetlamp_small_blue_style_01_on.iff", 15.6, -0.9, 5.7, 37000970, math.rad(0) )
  spawnSceneObject("coruscant", "object/static/structure/general/streetlamp_small_blue_style_01_on.iff", -1.2, -0.9, 11.3, 37000970, math.rad(0) )
  spawnSceneObject("coruscant", "object/static/structure/general/streetlamp_small_blue_style_01_on.iff", 11.8, -0.9, -10.2, 37000970, math.rad(0) )
  spawnSceneObject("coruscant", "object/static/structure/general/streetlamp_small_blue_style_01_on.iff", -1.1, -0.9, -10.3, 37000970, math.rad(0) )
  spawnSceneObject("coruscant", "object/static/structure/general/streetlamp_small_blue_style_01_on.iff", -11.4, -0.9, -7.6, 37000970, math.rad(0) )
  spawnSceneObject("coruscant", "object/static/item/item_scrolling_screen.iff", 9.8, 3.6, 0.1, 37000970, math.rad(0) )
 
  --Lower City Bank
  spawnSceneObject("coruscant", "object/building/corellia/bank_corellia.iff", -5733, 0, -4968, 0, math.rad(0) )
  spawnSceneObject("coruscant", "object/building/corellia/garage_corellia.iff", -5745, 0, -5075, 0, math.rad(0) )
  
  
  -- Collecte commerce district uprising objects
  
  spawnSceneObject("coruscant", "object/static/structure/military/military_wall_weak_imperial_style_01.iff", -1815, 38, -47, 0, math.rad(15) )
  spawnSceneObject("coruscant", "object/static/structure/military/military_wall_weak_imperial_style_01.iff", -1825, 38, -38, 0, math.rad(45) )
  spawnSceneObject("coruscant", "object/static/structure/military/military_wall_weak_imperial_style_01.iff", -1828, 38, -25, 0, math.rad(75) )
-- lower city shuttle
  spawnSceneObject("coruscant", "object/building/coruscant/lower_city_shuttleport.iff", -5816, 0, -4833, 0, math.rad(180) )
  
  
 -- Imperial Palace 
  spawnSceneObject("coruscant", "object/tangible/veteran_reward/frn_vet_emp_chair.iff", 4.1, 334.0, 23.5, 37002514, math.rad(180) )
  
  spawnSceneObject("coruscant", "object/tangible/furniture/all/frn_all_jedi_council_seat.iff", -57.3, 306.0, 58.5, 37002516, math.rad(-40) )
  spawnSceneObject("coruscant", "object/tangible/furniture/all/frn_all_jedi_council_seat.iff", -55.3, 306.0, 61.9, 37002516, math.rad(-75) )
  spawnSceneObject("coruscant", "object/tangible/furniture/all/frn_all_jedi_council_seat.iff", -55.3, 306.0, 65.5, 37002516, math.rad(-109) )
  spawnSceneObject("coruscant", "object/tangible/furniture/all/frn_all_jedi_council_seat.iff", -57.3, 306.0, 68.8, 37002516, math.rad(-137) ) 
  spawnSceneObject("coruscant", "object/tangible/furniture/all/frn_all_jedi_council_seat.iff", -60.4, 306.0, 70.9, 37002516, math.rad(-164) )
  spawnSceneObject("coruscant", "object/tangible/furniture/all/frn_all_jedi_council_seat.iff", -64.4, 306.0, 70.9, 37002516, math.rad(164) )
  spawnSceneObject("coruscant", "object/tangible/furniture/all/frn_all_jedi_council_seat.iff", -67.7, 306.0, 68.9, 37002516, math.rad(134) )
  spawnSceneObject("coruscant", "object/tangible/furniture/all/frn_all_jedi_council_seat.iff", -69.7, 306.0, 65.7, 37002516, math.rad(104) )
  spawnSceneObject("coruscant", "object/tangible/furniture/all/frn_all_jedi_council_seat.iff", -69.6, 306.0, 61.9, 37002516, math.rad(75) )
  spawnSceneObject("coruscant", "object/tangible/furniture/all/frn_all_jedi_council_seat.iff", -67.6, 306.0, 58.6, 37002516, math.rad(40) )
  
  
  
end

-- Each pair of endpoints follows an open stretch of sidewalk. Keep slot numbers stable.
local promenadeWalks = {
  -- South end and market frontage.
  {2141, -4553, 2131, -4543},
  {2134, -4551, 2153, -4551},
  {2157, -4547, 2167, -4557},
  {2163, -4542, 2149, -4556},
  {2123, -4540, 2123, -4521},
  {2122, -4528, 2122, -4505},
  {2119, -4519, 2119, -4538},
  {2120, -4509, 2120, -4495},
  -- Between the lantern tower and the gallery.
  {2124, -4498, 2138, -4484},
  {2130, -4486, 2140, -4476},
  {2145, -4485, 2122, -4485},
  {2119, -4481, 2119, -4500},
  {2156, -4481, 2142, -4481},
  {2126, -4481, 2112, -4495},
  {2138, -4480, 2124, -4480},
  -- Sidewalk between the gallery and the west rail.
  {2163, -4468, 2163, -4445},
  {2162, -4455, 2162, -4436},
  {2163, -4442, 2163, -4419},
  {2162, -4439, 2162, -4458},
  {2163, -4428, 2163, -4442},
  -- Cross street south of the terraced drum.
  {2131, -4419, 2150, -4419},
  {2120, -4416, 2120, -4402},
  {2157, -4415, 2134, -4415},
  {2143, -4413, 2162, -4413},
  {2149, -4411, 2159, -4401},
  {2121, -4405, 2135, -4419},
  {2163, -4397, 2153, -4407},
  {2120, -4395, 2120, -4418},
  -- North market approach.
  {2163, -4367, 2153, -4357},
  {2118, -4381, 2118, -4404},
  {2163, -4364, 2153, -4354},
  {2120, -4367, 2130, -4357},
  {2154, -4359, 2168, -4359},
  {2130, -4360, 2120, -4370},
  {2166, -4357, 2143, -4357},
  {2145, -4356, 2164, -4356},
  -- East promenade. Keep foot traffic in front of the precinct and its windows.
  {2249, -4413, 2249, -4425},
  {2250, -4419, 2249, -4407},
  {2246, -4417, 2246, -4434},
  {2245, -4425, 2241, -4413},
  {2249, -4430, 2249, -4446},
  {2239, -4416, 2241, -4402},
  {2245, -4406, 2243, -4391},
  {2249, -4406, 2249, -4390},
  {2243, -4394, 2240, -4381},
  {2249, -4378, 2247, -4392},
  {2243, -4373, 2244, -4384},
  {2247, -4440, 2245, -4456},
  {2239, -4436, 2239, -4450},
  {2249, -4445, 2249, -4460},
  {2249, -4452, 2246, -4463},
  {2243, -4478, 2243, -4465},
  {2249, -4476, 2248, -4490},
  {2246, -4487, 2246, -4501},
}

local function westBankWalkerKey(slot)
  return "CoruscantEntertainmentScreenPlay:westBankWalker:" .. slot
end

function CoruscantEntertainmentScreenPlay:spawnWestBankWalker(pUnused, args)
  local slot = tonumber(args)
  local walk = promenadeWalks[slot]
  if walk == nil or not isZoneEnabled("coruscant") then return end

  local key = westBankWalkerKey(slot)
  if getSceneObject(readData(key)) ~= nil then return end

  local atan2 = math.atan2 or math.atan
  local heading = math.deg(atan2(walk[3] - walk[1], walk[4] - walk[2]))
  local pNpc = spawnMobile("coruscant", "coruscant_promenade_pedestrian", 0, walk[1], 0, walk[2], heading, 0)
  if pNpc == nil then
    createEvent(60000, self.screenplayName, "spawnWestBankWalker", nil, tostring(slot))
    return
  end

  local id = SceneObject(pNpc):getObjectID()
  writeData(key, id)
  writeData(id .. ":westBankWalk", slot)
  self:setMoodString(pNpc, "neutral")
  AiAgent(pNpc):setMovementState(AI_PATROLLING)
  createObserver(DESTINATIONREACHED, self.screenplayName, "westBankWalkerArrived", pNpc)
  createObserver(CREATUREDESPAWNED, self.screenplayName, "westBankWalkerDespawned", pNpc)
  self:westBankWalkerArrived(pNpc)
end

function CoruscantEntertainmentScreenPlay:westBankWalkerArrived(pNpc)
  if pNpc == nil then return 1 end
  createEvent(getRandomNumber(3000, 9000), self.screenplayName, "walkWestBankWalker", pNpc, "")
  return 0
end

function CoruscantEntertainmentScreenPlay:walkWestBankWalker(pNpc)
  if pNpc == nil then return end
  local npc = SceneObject(pNpc)
  local walk = promenadeWalks[readData(npc:getObjectID() .. ":westBankWalk")]
  if walk == nil or npc:getZoneName() ~= "coruscant" or CreatureObject(pNpc):isDead() then return end

  local agent = AiAgent(pNpc)
  if agent:getPatrolPointsSize() == 0 then
    local x, y = walk[1], walk[2]
    if npc:getDistanceToPosition(x, 0, y) < npc:getDistanceToPosition(walk[3], 0, walk[4]) then
      x, y = walk[3], walk[4]
    end
    agent:setNextPosition(x, 0, y, 0)
  end
end

function CoruscantEntertainmentScreenPlay:westBankWalkerDespawned(pNpc)
  if pNpc == nil then return 1 end
  local id = SceneObject(pNpc):getObjectID()
  local slot = readData(id .. ":westBankWalk")
  deleteData(id .. ":westBankWalk")
  if promenadeWalks[slot] ~= nil and readData(westBankWalkerKey(slot)) == id then
    deleteData(westBankWalkerKey(slot))
    createEvent(60000, self.screenplayName, "spawnWestBankWalker", nil, tostring(slot))
  end
  return 1
end

function CoruscantEntertainmentScreenPlay:spawnPromenadePedestrians()
  for slot = 1, #promenadeWalks do
    self:spawnWestBankWalker(nil, slot)
  end

  local pedestrians = {
    -- Shuttleport forecourt and the approaches on either side of the terminal.
    {2239, -4543, -134},
    {2257, -4545, -116},
    {2264, -4541, 163},
    {2271, -4551, -88},
    {2276, -4561, -166},
    {2272, -4572, 62},
    {2269, -4584, -112},
    {2259, -4589, -88},
    {2239, -4585, 52},
    {2229, -4578, 118},
    {2227, -4561, 71},
    {2230, -4557, 24},

    -- Spectators facing the dancing hologram from outside the dais.
    {2256, -4523, 65, "entertained"},
    {2260, -4529, 37, "entertained"},
    {2264, -4533, 17, "entertained"},
    {2272, -4531, -12, "entertained"},
    {2281, -4528, -47, "entertained"},
    {2284, -4521, -75, "entertained"},
    {2283, -4511, -113, "entertained"},
    {2278, -4506, -141, "entertained"},
    {2272, -4502, -169, "entertained"},
    {2263, -4503, 157, "entertained"},
    {2258, -4509, 126, "entertained"},
    {2253, -4516, 94, "entertained"}
  }

  for _, pedestrian in ipairs(pedestrians) do
    local pNpc = spawnMobile("coruscant", "commoner", 60, pedestrian[1], 0, pedestrian[2], pedestrian[3], 0)
    self:setMoodString(pNpc, pedestrian[4] or "neutral")
  end
end

function CoruscantEntertainmentScreenPlay:spawnElanAtOutlanderBar()
    local barCell = 37000714
    local pCell = getSceneObject(barCell)
    if pCell == nil or not SceneObject(pCell):isCellObject() or SceneObject(pCell):getParentID() ~= 37000712 then return end

    local key = self.screenplayName .. ":outlander:elan"
    if getSceneObject(readData(key)) ~= nil then return end
    local pElan = spawnMobile("coruscant", "elan_sel_sabagno", 0, -2.35, 0.25, -4.35, -32, barCell)
    if pElan ~= nil then
        AiAgent(pElan):addObjectFlag(AI_STATIONARY)
        writeData(key, SceneObject(pElan):getObjectID())
    end
end

function CoruscantEntertainmentScreenPlay:spawnMobiles()
  self:spawnPromenadePedestrians()

	--Entertainment District Exterior
	
  local pNpc = spawnMobile("coruscant", "at_st", 60, 443, 6, -2928, 0, 0)
  self:setMoodString(pNpc, "neutral")
  --AiAgent(pMobile):addCreatureFlag(AI_STATIC)
  
  pNpc = spawnMobile("coruscant", "commoner", 60, 2255, 0, -4367, -118, 0)
  self:setMoodString(pNpc, "neutral")
--  AiAgent(pMobile):addCreatureFlag(AI_STATIC)
  
  pNpc = spawnMobile("coruscant", "commoner", 60, 2246, 0, -4362, 0, 0)
  self:setMoodString(pNpc, "neutral")
 -- AiAgent(pMobile):addCreatureFlag(AI_STATIC)
  
  pNpc = spawnMobile("coruscant", "commoner", 60, 2257, 0, -4496, -155, 0)
  self:setMoodString(pNpc, "neutral")
 -- AiAgent(pMobile):addCreatureFlag(AI_STATIC) 
  
  pNpc = spawnMobile("coruscant", "commoner", 60, 2246, 0, -4502, 97, 0)
  self:setMoodString(pNpc, "neutral")
 -- AiAgent(pMobile):addCreatureFlag(AI_STATIC) 
  
  pNpc = spawnMobile("coruscant", "commoner", 60, 2241, 0, -4512, -1, 0)
  self:setMoodString(pNpc, "neutral")
--  AiAgent(pMobile):addCreatureFlag(AI_STATIC)
  
  pNpc = spawnMobile("coruscant", "commoner", 60, 2257, 0, -4515, -176, 0)
  self:setMoodString(pNpc, "neutral")
 -- AiAgent(pMobile):addCreatureFlag(AI_STATIC)
    
  pNpc = spawnMobile("coruscant", "commoner", 60, 2252, 0, -4539, -18, 0)
  self:setMoodString(pNpc, "neutral")
 -- AiAgent(pMobile):addCreatureFlag(AI_STATIC)
  
  spawnMobile("coruscant", "civilian_patrolman", 60, 2238, 0, -4546, 90, 0)
  
  
  
  -- Give the two gallery patrols room for their native 35 m patrol radius.
  spawnMobile("coruscant", "civilian_patrolman", 60, 2240, 0, -4484, 90, 0)
  
  spawnMobile("coruscant", "civilian_patrolman", 60, 2240, 0, -4379, 90, 0)
 
  --  Cantina 1 
  spawnMobile("coruscant", "bartender", 60, 0.3, 0.3, 4.4, 176, 37000721)

  -- Entertainment District cabaret audience
  local cabaretAudience = {
    {"patron", 0.0, -0.7, -7.3, 180, "npc_sitting_chair"},
    {"patron", -3.1, -0.7, -8.0, 142, "npc_sitting_chair"},
    {"patron", 3.1, -0.7, -8.0, -142, "npc_sitting_chair"},
    {"patron", -6.1, -0.7, -6.9, 142, "npc_sitting_chair"},
    {"patron", 6.1, -0.7, -6.9, -142, "npc_sitting_chair"},
    {"commoner", -8.5, 0.5, -9.5, 105, "entertained"},
    {"commoner", 8.5, 0.5, -9.5, -105, "entertained"}
  }

  for i = 1, #cabaretAudience do
    local audienceData = cabaretAudience[i]
    local pPatron = spawnMobile("coruscant", audienceData[1], 60, audienceData[2], audienceData[3], audienceData[4], audienceData[5], 37000721)

    if pPatron ~= nil then
      AiAgent(pPatron):addObjectFlag(AI_STATIC)
      self:setMoodString(pPatron, audienceData[6])
    end
  end

  --
  spawnMobile("coruscant", "bartender", 60, 0.95, 0.25, -7.13, 20, 37000714)
  spawnMobile("coruscant", "bartender", 60, 0.3, 0.3, 4.4, 176, 37000316)

  -- Starport District gambling den patrons
  local jubileeGamblers = {
    {"gambler", -1.7, -0.7, -6.0, 90},
    {"gambler", 1.7, -0.7, -6.0, -90},
    {"gambler", 3.5, -0.7, -7.3, -135},
    {"gambler", 6.2, -0.7, -7.2, -135},
    {"gambler", -3.5, -0.7, -7.3, 135},
    {"gambler", -6.2, -0.7, -9.7, -45}
  }

  for i = 1, #jubileeGamblers do
    local gamblerData = jubileeGamblers[i]
    local pGambler = spawnMobile("coruscant", gamblerData[1], 60, gamblerData[2], gamblerData[3], gamblerData[4], gamblerData[5], 37000316)

    if pGambler ~= nil then
      AiAgent(pGambler):addObjectFlag(AI_STATIC)
      self:setMoodString(pGambler, "neutral")
    end
  end
 
  
	--  :: Starport District NPCs :: --
	
	
	spawnMobile("coruscant", "stormtrooper", 60, -69.2, 40, 3137, -99, 0)
	spawnMobile("coruscant", "stormtrooper", 60, -70.9, 40, 3146.4, -130, 0)
  spawnMobile("coruscant", "stormtrooper", 60, -167.8, 40, 3130.5, 79, 0)
  spawnMobile("coruscant", "stormtrooper", 60, -114.9, 40, 3216.3, -58, 0)
  spawnMobile("coruscant", "stormtrooper", 60, -123.8, 40, 3216.3, 58, 0)
  spawnMobile("coruscant", "stormtrooper", 60, -29.3, 40.4, 3190, -75, 0)
  
 
  
  pNpc = spawnMobile("coruscant", "at_st", 60, -176, 40, 3245, 90, 0)
  self:setMoodString(pNpc, "neutral")
 -- AiAgent(pMobile):addCreatureFlag(AI_STATIC)
  
  spawnMobile("coruscant", "commoner", 60, -121, 40, 3259, 22, 0)
  
  pNpc = spawnMobile("coruscant", "commoner", 60, -116, 40, 3231, -148, 0)
  self:setMoodString(pNpc, "conversation")
  
  pNpc = spawnMobile("coruscant", "commoner", 60, -118.4, 40, 3228.1, 46, 0)
  self:setMoodString(pNpc, "conversation")
  
  spawnMobile("coruscant", "commoner", 60, -129, 40, 3231, 143, 0)
  
  --Imp Bunker
  spawnMobile("coruscant", "fbase_specialist_noncom", 60, 7.0, -6.7, -8.0, -94, 37000432)
  spawnMobile("coruscant", "fbase_specialist_noncom", 60, 2.0, -6.7, -8.0, 94, 37000432) 
  spawnMobile("coruscant", "fbase_stormtrooper_medic", 60, 6.9, -13.8, 13.9, 174, 37000435) 
  spawnMobile("coruscant", "fbase_dark_trooper_hard", 60, 15.7, -13.8, -15.0, 0, 37000437)
  
  spawnMobile("coruscant", "stormtrooper", 60, -176.1, 40, 3272.3, 90, 0)
  spawnMobile("coruscant", "stormtrooper", 60, -176.1, 40, 3261.9, 90, 0) 
  
  pNpc = spawnMobile("coruscant", "at_st", 60, -69, 40, 3216, 0, 0)
  self:setMoodString(pNpc, "neutral")
 -- AiAgent(pMobile):addCreatureFlag(AI_STATIC)
  
  spawnMobile("coruscant", "imperial_recruiter", 60, -188.7, 40, 3269.4, 90, 0) 
  
  --  Collective Commerce District NPCs
  
  spawnMobile("coruscant", "dexter_jettster", 60, -0.4, 0.1, -2.85, 0, 37000549)

  pNpc = spawnMobile("coruscant", "commoner", 60, 3.3, 0.1, 3.4, -90, 37000549)
  self:setMoodString(pNpc, "npc_sitting_chair")
  
  pNpc = spawnMobile("coruscant", "commoner", 60, 1.0, 0.1, 3.4, 90, 37000549)
  self:setMoodString(pNpc, "npc_sitting_chair")
  
  pNpc = spawnMobile("coruscant", "commoner", 60, -0.6, 0.1, 3.4, -90, 37000549)
  self:setMoodString(pNpc, "npc_sitting_chair")
  
  pNpc = spawnMobile("coruscant", "commoner", 60, -3.2, 0.1, 3.4, 90, 37000549)
  self:setMoodString(pNpc, "npc_sitting_chair")
  
  pNpc = spawnMobile("coruscant", "commoner", 60, -4.5, 0.1, 3.4, -90, 37000549)
  self:setMoodString(pNpc, "npc_sitting_chair")
  
  pNpc = spawnMobile("coruscant", "commoner", 60, -6.6, 0.1, 3.4, 90, 37000549)
  self:setMoodString(pNpc, "npc_sitting_chair")
  
  pNpc = spawnMobile("coruscant", "commoner", 60, -5.7, 0.1, -0.3, -150, 37000549)
  self:setMoodString(pNpc, "conversation")
  
  pNpc = spawnMobile("coruscant", "commoner", 60, -7.0, 0.1, -1.8, 32, 37000549)
  self:setMoodString(pNpc, "conversation")
  
  pNpc = spawnMobile("coruscant", "commoner", 60, -2.3, 0.1, -0.1, 172, 37000549)
  self:setMoodString(pNpc, "angry")
  
  spawnMobile("coruscant", "r4", 60, -1851.8, 40, -143.6, 9, 0)
  
  pNpc = spawnMobile("coruscant", "commoner_fat", 60, -1852.1, 40, -141.5, 165, 0)
  self:setMoodString(pNpc, "conversation")
  
  spawnMobile("coruscant", "commoner", 60, -1853.8, 40, -128.2, -80, 0)
  spawnMobile("coruscant", "commoner", 60, -1879.2, 40, -122.7, 95, 0)
  spawnMobile("coruscant", "commoner", 60, -1912.6, 40, -119.8, -110, 0)
  spawnMobile("coruscant", "commoner", 60, -1929.6, 40, -133.6, 179, 0)
  spawnMobile("coruscant", "commoner", 60, -1916.9, 40, -170.7, -7, 0)
  spawnMobile("coruscant", "commoner", 60, -1931.8, 40, -196.3, 34, 0)
  
  pNpc = spawnMobile("coruscant", "commoner_fat", 60, -1888.2, 40, -192.3, -175, 0)
  self:setMoodString(pNpc, "conversation")
  
  pNpc = spawnMobile("coruscant", "commoner_fat", 60, -1889.6, 40, -195.9, 22, 0)
  self:setMoodString(pNpc, "conversation")
  
  spawnMobile("coruscant", "commoner", 60, -1874.8, 40, -153.9, 0, 0)
  
  pNpc = spawnMobile("coruscant", "commoner", 60, -1847.3, 40, -163.8, 175, 0)
  self:setMoodString(pNpc, "conversation")
  
  pNpc = spawnMobile("coruscant", "commoner_fat", 60, -1847.8, 40, -166.6, 8, 0)
  self:setMoodString(pNpc, "conversation")
  
  spawnMobile("coruscant", "commoner", 60, -1846.0, 40, -197.3, 51, 0)
  
  pNpc = spawnMobile("coruscant", "commoner_fat", 60, -1874.2, 40, -96.2, 48, 0)
  self:setMoodString(pNpc, "conversation")
  
  pNpc = spawnMobile("coruscant", "commoner", 60, -1871.3, 40, -93.1, -127, 0)
  self:setMoodString(pNpc, "angry")
  
  spawnMobile("coruscant", "commoner", 60, -1902.8, 40, -77.2, -91, 0)
  
  pNpc = spawnMobile("coruscant", "commoner", 60, -1921.7, 40, -101.2, -30, 0)
  self:setMoodString(pNpc, "conversation")
  
  pNpc = spawnMobile("coruscant", "commoner", 60, -1924.6, 40, -98, 132, 0)
  self:setMoodString(pNpc, "conversation")
  
  spawnMobile("coruscant", "commoner", 60, -1928.5, 40, -58.6, 0, 0)
  spawnMobile("coruscant", "commoner", 60, -1966.5, 40, -15.6, -141, 0)
  spawnMobile("coruscant", "commoner", 60, -1993.2, 40, -39.5, 178, 0)
  spawnMobile("coruscant", "commoner", 60, -1979.8, 40, -85.3, -9, 0)
  spawnMobile("coruscant", "commoner", 60, -1988.6, 40, -113.4, -178, 0)
  spawnMobile("coruscant", "commoner", 60, -1977.9, 40, -154.9, -102, 0)
  spawnMobile("coruscant", "commoner", 60, -1971.9, 40, -199.4, 85, 0)
  
  spawnMobile("coruscant", "imperial_first_lieutenant", 60, -1809.2, 47, -22.1, -142, 0)
  spawnMobile("coruscant", "imperial_first_lieutenant", 60, -1804.8, 47, -23.9, 178, 0)
  spawnMobile("coruscant", "imperial_first_lieutenant", 60, -1811, 47, -18, -90, 0)
  
  spawnMobile("coruscant", "stormtrooper", 60, 4.0, 0.5, 2.7, 176, 37000756)
  spawnMobile("coruscant", "stormtrooper", 60, -1799.1, 40, -21.8, 85, 0)
  spawnMobile("coruscant", "stormtrooper", 60, -1800.9, 40, -26.9, 176, 0)
  spawnMobile("coruscant", "stormtrooper", 60, -1808.9, 40, -26.9, 176, 0)
  spawnMobile("coruscant", "stormtrooper", 60, -1813.7, 40, -21.9, -90, 0)
  spawnMobile("coruscant", "stormtrooper", 60, -1813.7, 40, -14.1, -90, 0)
  
  
  
  -- Lower City 1312
    -- Race Spectators  Row 1 Westside
    
  
  pNpc = spawnMobile("coruscant", "commoner", 60, -5856, 0, -4821, -90, 0)
  self:setMoodString(pNpc, "entertained")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
   
  pNpc = spawnMobile("coruscant", "commoner", 60, -5856, 0, -4825, -90, 0)
  self:setMoodString(pNpc, "entertained")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
   
  pNpc = spawnMobile("coruscant", "commoner", 60, -5856, 0, -4829, -90, 0)
  self:setMoodString(pNpc, "entertained")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
   
  pNpc = spawnMobile("coruscant", "commoner", 60, -5856, 0, -4833, -90, 0)
  self:setMoodString(pNpc, "entertained")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
   
  pNpc = spawnMobile("coruscant", "commoner", 60, -5856, 0, -4837, -90, 0)
  self:setMoodString(pNpc, "entertained")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
   
  pNpc = spawnMobile("coruscant", "commoner", 60, -5856, 0, -4841, -90, 0)
  self:setMoodString(pNpc, "entertained")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
   
  pNpc = spawnMobile("coruscant", "commoner", 60, -5856, 0, -4845, -90, 0)
  self:setMoodString(pNpc, "entertained")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
   
  pNpc = spawnMobile("coruscant", "commoner", 60, -5856, 0, -4849, -90, 0)
  self:setMoodString(pNpc, "entertained")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
   
  pNpc = spawnMobile("coruscant", "commoner", 60, -5856, 0, -4853, -90, 0)
  self:setMoodString(pNpc, "entertained")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
   
  pNpc = spawnMobile("coruscant", "commoner", 60, -5856, 0, -4857, -90, 0)
  self:setMoodString(pNpc, "entertained")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
    
  pNpc = spawnMobile("coruscant", "commoner", 60, -5856, 0, -4861, -90, 0)
  self:setMoodString(pNpc, "entertained")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "commoner", 60, -5856, 0, -4865, -90, 0)
  self:setMoodString(pNpc, "entertained")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "commoner", 60, -5856, 0, -4869, -90, 0)
  self:setMoodString(pNpc, "entertained")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "commoner", 60, -5856, 0, -4873, -90, 0)
  self:setMoodString(pNpc, "entertained")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "commoner", 60, -5856, 0, -4877, -90, 0)
  self:setMoodString(pNpc, "entertained")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "commoner", 60, -5856, 0, -4881, -90, 0)
  self:setMoodString(pNpc, "entertained")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "commoner", 60, -5856, 0, -4885, -90, 0)
  self:setMoodString(pNpc, "entertained")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "commoner", 60, -5856, 0, -4889, -90, 0)
  self:setMoodString(pNpc, "entertained")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "commoner", 60, -5856, 0, -4894, -90, 0)
  self:setMoodString(pNpc, "entertained")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "commoner", 60, -5856, 0, -4898, -90, 0)
  self:setMoodString(pNpc, "entertained")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "commoner", 60, -5856, 0, -4902, -90, 0)
  self:setMoodString(pNpc, "entertained")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "commoner", 60, -5856, 0, -4906, -90, 0)
  self:setMoodString(pNpc, "entertained")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "commoner", 60, -5856, 0, -4910, -90, 0)
  self:setMoodString(pNpc, "entertained")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
    -- Race Spectators Row 2 Westside
    
  pNpc = spawnMobile("coruscant", "commoner", 60, -5854, 0, -4823, -90, 0)
  self:setMoodString(pNpc, "entertained")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
    
  pNpc = spawnMobile("coruscant", "commoner", 60, -5854, 0, -4827, -90, 0)
  self:setMoodString(pNpc, "entertained")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
    
  pNpc = spawnMobile("coruscant", "commoner", 60, -5854, 0, -4831, -90, 0)
  self:setMoodString(pNpc, "entertained")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
    
  pNpc = spawnMobile("coruscant", "commoner", 60, -5854, 0, -4835, -90, 0)
  self:setMoodString(pNpc, "entertained")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
    
  pNpc = spawnMobile("coruscant", "commoner", 60, -5854, 0, -4839, -90, 0)
  self:setMoodString(pNpc, "entertained")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
    
  pNpc = spawnMobile("coruscant", "commoner", 60, -5854, 0, -4843, -90, 0)
  self:setMoodString(pNpc, "entertained")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
    
  pNpc = spawnMobile("coruscant", "commoner", 60, -5854, 0, -4847, -90, 0)
  self:setMoodString(pNpc, "entertained")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
    
  pNpc = spawnMobile("coruscant", "commoner", 60, -5854, 0, -4851, -90, 0)
  self:setMoodString(pNpc, "entertained")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
    
  pNpc = spawnMobile("coruscant", "commoner", 60, -5854, 0, -4855, -90, 0)
  self:setMoodString(pNpc, "entertained")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
    
  pNpc = spawnMobile("coruscant", "commoner", 60, -5854, 0, -4859, -90, 0)
  self:setMoodString(pNpc, "entertained")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
    
  pNpc = spawnMobile("coruscant", "commoner", 60, -5854, 0, -4863, -90, 0)
  self:setMoodString(pNpc, "entertained")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "commoner", 60, -5854, 0, -4867, -90, 0)
  self:setMoodString(pNpc, "entertained")  
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "commoner", 60, -5854, 0, -4871, -90, 0)
  self:setMoodString(pNpc, "entertained")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "commoner", 60, -5854, 0, -4875, -90, 0)
  self:setMoodString(pNpc, "entertained")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "commoner", 60, -5854, 0, -4879, -90, 0)
  self:setMoodString(pNpc, "entertained")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "commoner", 60, -5854, 0, -4883, -90, 0)
  self:setMoodString(pNpc, "entertained")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "commoner", 60, -5854, 0, -4887, -90, 0)
  self:setMoodString(pNpc, "entertained")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "commoner", 60, -5854, 0, -4891, -90, 0)
  self:setMoodString(pNpc, "entertained")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "commoner", 60, -5854, 0, -4895, -90, 0)
  self:setMoodString(pNpc, "entertained")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "commoner", 60, -5854, 0, -4899, -90, 0)
  self:setMoodString(pNpc, "entertained")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "commoner", 60, -5854, 0, -4903, -90, 0)
  self:setMoodString(pNpc, "entertained")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "commoner", 60, -5854, 0, -4907, -90, 0)
  self:setMoodString(pNpc, "entertained")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  -- Lower City Market
  
  pNpc = spawnMobile("coruscant", "vendor", 60, -5747.8, 0, -4881.6, -82, 0)
  self:setMoodString(pNpc, "npc_accusing")
  
  pNpc = spawnMobile("coruscant", "vendor", 60, -5750.3, 0, -4896.8, -92, 0)
  self:setMoodString(pNpc, "angry")
  
  pNpc = spawnMobile("coruscant", "vendor", 60, -5750, 0, -4899, -102, 0)
  self:setMoodString(pNpc, "happy")
  
 
  self:setMoodString(pNpc, "neutral")
  
  pNpc = spawnMobile("coruscant", "commoner", 60, -5766.6, 0, -4918.3, -29, 0)
  self:setMoodString(pNpc, "conversation")
  
  pNpc = spawnMobile("coruscant", "commoner", 60, -5771.6, 0, -4917.5, 55, 0)
  self:setMoodString(pNpc, "conversation")
  
  pNpc = spawnMobile("coruscant", "commoner", 60, -5769.8, 0, -4910.3, 130, 0)
  self:setMoodString(pNpc, "conversation")
  
  pNpc = spawnMobile("coruscant", "commoner", 60, -5762.6, 0, -4911, -132, 0)
  self:setMoodString(pNpc, "conversation")
  
  pNpc = spawnMobile("coruscant", "smuggler", 60, -5786.8, 0, -4969.9, 0, 0)
  self:setMoodString(pNpc, "conversation")
  
  pNpc = spawnMobile("coruscant", "scoundrel", 60, -5786.8, 0, -4967.2, 180, 0)
  self:setMoodString(pNpc, "conversation")
  
  pNpc = spawnMobile("coruscant", "wookiee_brawler", 60, -5773.4, 0, -4948.9, 50, 0)
  self:setMoodString(pNpc, "npc_accusing")
  
  pNpc = spawnMobile("coruscant", "commoner", 60, -5771.8, 0, -4947.2, -139, 0)
  self:setMoodString(pNpc, "conversation")
  
  pNpc = spawnMobile("coruscant", "bounty_hunter_thug", 60, -5723.6, 0, -4842.7, 46, 0)
  self:setMoodString(pNpc, "npc_accusing")
  
  pNpc = spawnMobile("coruscant", "pirate", 60, -5720, 0, -4838.2, -146, 0)
  self:setMoodString(pNpc, "conversation")
  
  pNpc = spawnMobile("coruscant", "tough_thug_male_rodian", 60, -5703, 0, -4855.1, -60, 0)
  self:setMoodString(pNpc, "conversation")
  
  pNpc = spawnMobile("coruscant", "commoner", 60, -5716.4, 0, -4883.1, 50, 0)
  self:setMoodString(pNpc, "npc_accusing")
  
  pNpc = spawnMobile("coruscant", "gambler", 60, -5713.4, 0, -4880, -132, 0)
  self:setMoodString(pNpc, "npc_consoling")
  
  pNpc = spawnMobile("coruscant", "twilek_slave", 60, -5671.1, 0, -4903.8, -152, 0)
  self:setMoodString(pNpc, "worried")
  
  pNpc = spawnMobile("coruscant", "slaver", 60, -5672.4, 0, -4906.1, 31, 0)
  self:setMoodString(pNpc, "npc_accusing")
  
  pNpc = spawnMobile("coruscant", "slaver", 60, -5673.8, 0, -4905, 54, 0)
  self:setMoodString(pNpc, "npc_accusing")
  
  pNpc = spawnMobile("coruscant", "slavemaster", 60, -5674, 0, -4906.4, 48, 0)
  self:setMoodString(pNpc, "happy")
  
  
  pNpc = spawnMobile("coruscant", "r4", 60, -5706.7, 0, -4948.3, 114, 0)
  self:setMoodString(pNpc, "neutral")
  
  pNpc = spawnMobile("coruscant", "contractor", 60, -5705.4, 0, -4949.0, -57, 0)
  self:setMoodString(pNpc, "npc_consoling")
  
  pNpc = spawnMobile("coruscant", "tough_thug_male_rodian", 60, -5671.5, 0, -4961.9, -41, 0)
  self:setMoodString(pNpc, "neutral")
  
  pNpc = spawnMobile("coruscant", "mercenary", 60, -5680, 0, -4945, 143, 0)
  self:setMoodString(pNpc, "neutral")
  
  pNpc = spawnMobile("coruscant", "commoner", 60, -5767.0, 0, -4857.5, -133, 0)
  self:setMoodString(pNpc, "npc_accusing")
  
  pNpc = spawnMobile("coruscant", "commoner", 60, -5770.4, 0, -4859.8, 50, 0)
  self:setMoodString(pNpc, "npc_consoling")
  
  pNpc = spawnMobile("coruscant", "commoner", 60, -5754.8, 0, -4896.3, 90, 0)
  self:setMoodString(pNpc, "conversation")
  
  pNpc = spawnMobile("coruscant", "imperial_recruiter", 60, -5731, 0, -4927, 173, 0)
  self:setMoodString(pNpc, "conversation")
  
  pNpc = spawnMobile("coruscant", "commoner", 60, -5732, 0, -4930.1, 11, 0)
  self:setMoodString(pNpc, "conversation")
  
  
  pNpc = spawnMobile("coruscant", "thug", 60, -5706, 0, -4792, 0, 0)
  self:setMoodString(pNpc, "neutral")
  
  pNpc = spawnMobile("coruscant", "thug", 60, -5691, 0, -4787, -67, 0)
  self:setMoodString(pNpc, "neutral")
  
  pNpc = spawnMobile("coruscant", "thug", 60, -5695, 0, -4771, -97, 0)
  self:setMoodString(pNpc, "neutral")
  
  pNpc = spawnMobile("coruscant", "thug", 60, -5694, 0, -4764, -102, 0)
  self:setMoodString(pNpc, "neutral")
  
  pNpc = spawnMobile("coruscant", "thug", 60, -5703, 0, -4773, -80, 0)
  self:setMoodString(pNpc, "neutral")
  
  pNpc = spawnMobile("coruscant", "commoner", 60, -5787.2, 0, -4885.0, 54, 0)
  self:setMoodString(pNpc, "conversation")
  
  pNpc = spawnMobile("coruscant", "commoner", 60, -5784.5, 0, -4883.5, -128, 0)
  self:setMoodString(pNpc, "conversation")
  
  pNpc = spawnMobile("coruscant", "scavenger", 60, -5786, 0, -4793, 0, 0)
  self:setMoodString(pNpc, "angry")
  
  -- Inside LC Cantina
  
  pNpc = spawnMobile("coruscant", "entertainer", 60, 38.6, 0.1, 2.9, 133, 37000968)
  self:setMoodString(pNpc, "npc_accusing")
  
  pNpc = spawnMobile("coruscant", "smuggler", 60, 40.3, 0.1, 1.4, -57, 37000968)
  self:setMoodString(pNpc, "npc_consoling")
  
  pNpc = spawnMobile("coruscant", "commoner", 60, 30.3, 0.1, -8.7, 48, 37000969)
  self:setMoodString(pNpc, "npc_sitting_chair")
  
  pNpc = spawnMobile("coruscant", "commoner", 60, 30.1, 0.1, -5.6, 124, 37000969)
  self:setMoodString(pNpc, "npc_sitting_chair")
  
  pNpc = spawnMobile("coruscant", "bartender", 60, 8.6, -0.9, 0.6, 90, 37000970)
  self:setMoodString(pNpc, "neutral")

  pNpc = spawnMobile("coruscant", "bartender", 60, -0.9, -0.9, 3.3, 0, 37000970)
  self:setMoodString(pNpc, "conversation")
  
  pNpc = spawnMobile("coruscant", "bartender", 60, -1.7, -0.9, -2.4, -179, 37000970)
  self:setMoodString(pNpc, "npc_accusing")
  
  pNpc = spawnMobile("coruscant", "commoner", 60, -1.7, -0.9, -5.0, 0, 37000970)
  self:setMoodString(pNpc, "npc_consoling")
  
  pNpc = spawnMobile("coruscant", "patron",60,10.65,-0.894992,1.91,330,37000970)
  self:setMoodString(pNpc, "npc_standing_drinking")
  pNpc = spawnMobile("coruscant", "patron",60,-4.11,-0.894992,5.4,26.8951,37000970)
  self:setMoodString(pNpc, "happy")
  pNpc = spawnMobile("coruscant", "commoner",60,10.17,-0.894992,2.74,125.098,37000970)
  self:setMoodString(pNpc, "conversation")
  pNpc = spawnMobile("coruscant", "commoner_fat",60,2.11,-0.894992,5.4,180,37000970)
  self:setMoodString(pNpc, "npc_standing_drinking")
  pNpc = spawnMobile("coruscant", "commoner_fat",60,-3.2,-0.9,-10.8,65,37000970)
  self:setMoodString(pNpc, "npc_sitting_table_eating")
  pNpc = spawnMobile("coruscant", "commoner_naboo",60,3.11,0,5.4,161.005,37000970)
  self:setMoodString(pNpc, "bored")
  pNpc = spawnMobile("coruscant", "commoner_naboo",60,1.11,0,5.4,330.024,37000970)
  self:setMoodString(pNpc, "npc_standing_drinking")
  pNpc = spawnMobile("coruscant", "commoner_naboo",60,-3.11,0,5.4,16.6733,37000970)
  self:setMoodString(pNpc, "npc_standing_drinking")
  pNpc = spawnMobile("coruscant", "commoner_naboo",60,16.1,-0.9,4.1,340,37000970)
  self:setMoodString(pNpc, "conversation")
  pNpc = spawnMobile("coruscant", "commoner_tatooine",60,4.11,-0.894992,5.4,158.443,37000970)
  self:setMoodString(pNpc, "npc_standing_drinking")
  pNpc = spawnMobile("coruscant", "commoner_tatooine",60,1.99,-0.894992,-8.44,325.01,37000970)
  self:setMoodString(pNpc, "conversation")
  pNpc = spawnMobile("coruscant", "commoner_tatooine",60,1.19,-0.894992,-7.63,152.004,37000970)
  self:setMoodString(pNpc, "conversation")
  pNpc = spawnMobile("coruscant", "entertainer",60,9.4,0,3.9,310,37000970)
  self:setMoodString(pNpc, "conversation")
  pNpc = spawnMobile("coruscant", "patron",60,8.49,-0.894992,4.64,128.74,37000970)
  self:setMoodString(pNpc, "conversation")
  pNpc = spawnMobile("coruscant", "patron",60,13.7,-0.9,-5.6,67,37000970)
  self:setMoodString(pNpc, "npc_sitting_chair")
  pNpc = spawnMobile("coruscant", "patron",60,13.6,-0.9,-2.4,147,37000970)
  self:setMoodString(pNpc, "npc_sitting_chair")
  pNpc = spawnMobile("coruscant", "patron",60,16.3,-0.9,-5.6,320,37000970)
  self:setMoodString(pNpc, "npc_sitting_chair")
  pNpc = spawnMobile("coruscant", "patron",60,23.5,-0.9,-8.9,51,37000970)
  self:setMoodString(pNpc, "npc_sitting_table")
  pNpc = spawnMobile("coruscant", "patron",60,26.3,-0.9,-8.8,317,37000970)
  self:setMoodString(pNpc, "npc_sitting_table_eating")
  pNpc = spawnMobile("coruscant", "bounty_hunter",60,8.0,-0.9,-4.5,-21,37000970)
  self:setMoodString(pNpc, "angry")
  pNpc = spawnMobile("coruscant", "thug",60,6.8,-0.9,-4.5,-22,37000970)
  self:setMoodString(pNpc, "npc_worried")
  pNpc = spawnMobile("coruscant", "patron",60,-3.1,-0.9,11.6,97,37000970)
  self:setMoodString(pNpc, "npc_sitting_table")
  pNpc = spawnMobile("coruscant", "patron",60,1.2,-0.9,11.6,269,37000970)
  self:setMoodString(pNpc, "npc_sitting_chair")
  pNpc = spawnMobile("coruscant", "patron_ithorian",60,14.1,-0.9,4.3,51,37000970)
  self:setMoodString(pNpc, "npc_sitting_table")
  pNpc = spawnMobile("coruscant", "patron_klaatu",60,14.4,-0.9,7.5,139,37000970)
  self:setMoodString(pNpc, "npc_sitting_chair")
  pNpc = spawnMobile("coruscant", "patron_quarren",60,17.1,-0.9,7.8,226,37000970)
  self:setMoodString(pNpc, "npc_sitting_chair")
  
  pNpc = spawnMobile("coruscant", "jabba_swooper",60,-3.1,-0.9,-5.2,154,37000970)
  self:setMoodString(pNpc, "neutral")
  pNpc = spawnMobile("coruscant", "jabba_swooper",60,-5.4,-0.9,-5.2,79,37000970)
  self:setMoodString(pNpc, "neutral")
  pNpc = spawnMobile("coruscant", "jabba_swooper",60,-3.7,-0.9,-7.4,2,37000970)
  self:setMoodString(pNpc, "neutral")
  pNpc = spawnMobile("coruscant", "jabba_swooper_leader",60,5.7,-0.9,-12.4,3,37000970)
  self:setMoodString(pNpc, "neutral")
  pNpc = spawnMobile("coruscant", "jabba_swooper_leader",60,4.0,-0.9,-4.8,73,37000970)
  self:setMoodString(pNpc, "neutral")
  pNpc = spawnMobile("coruscant", "jabba_swooper",60,20.0,-0.9,-11.2,2,37000970)
  self:setMoodString(pNpc, "neutral")
  
  
  pNpc = spawnMobile("coruscant", "valarian_swooper",60,22.5,-0.9,-2.0,-104,37000970)
  self:setMoodString(pNpc, "neutral")
  pNpc = spawnMobile("coruscant", "valarian_swooper",60,5.4,-0.9,8.9,122,37000970)
  self:setMoodString(pNpc, "neutral")
  pNpc = spawnMobile("coruscant", "valarian_swooper",60,15.3,-0.9,10.2,-175,37000970)
  self:setMoodString(pNpc, "neutral")
  pNpc = spawnMobile("coruscant", "valarian_swooper_leader",60,24.3,-0.9,9.1,-148,37000970)
  self:setMoodString(pNpc, "neutral")
  pNpc = spawnMobile("coruscant", "valarian_swooper",60,6.5,-0.9,9.9,176,37000970)
  self:setMoodString(pNpc, "neutral")
  
  pNpc = spawnMobile("coruscant", "civil_patrol_sergeant",60,27.9,0.1,1.3,-179,37000970)
  self:setMoodString(pNpc, "neutral")
  
  pNpc = spawnMobile("coruscant", "valarian_swooper_leader",60,-5846.1,0,-5037.6,150,0)
  self:setMoodString(pNpc, "neutral")
  pNpc = spawnMobile("coruscant", "valarian_swooper",60,-5837.6,0,-5037.3,41,0)
  self:setMoodString(pNpc, "conversation")
  pNpc = spawnMobile("coruscant", "valarian_swooper",60,-5834.8,0,-5033.4,-130,0)
  self:setMoodString(pNpc, "conversation")
  pNpc = spawnMobile("coruscant", "valarian_swooper",60,-5840.3,0,-5026.2,87,0)
  self:setMoodString(pNpc, "neutral")
  pNpc = spawnMobile("coruscant", "valarian_swooper",60,-5830.0,0,-5018.0,-178,0)
  self:setMoodString(pNpc, "neutral")
  
  pNpc = spawnMobile("coruscant", "jabba_swooper_leader",60,-5678,0,-5032.6,-123,0)
  self:setMoodString(pNpc, "neutral")
  pNpc = spawnMobile("coruscant", "jabba_swooper",60,-5687.2,0,-5037.6,-16,0)
  self:setMoodString(pNpc, "conversation")
  pNpc = spawnMobile("coruscant", "jabba_swooper",60,-5687,0,-5032.6,-178,0)
  self:setMoodString(pNpc, "conversation")
  pNpc = spawnMobile("coruscant", "jabba_swooper",60,-5688.4,0,-5022.6,-165,0)
  self:setMoodString(pNpc, "conversation")
  pNpc = spawnMobile("coruscant", "jabba_swooper",60,-5694,0,-5029.6,108,0)
  self:setMoodString(pNpc, "conversation")
  
  pNpc = spawnMobile("coruscant", "tough_thug_male_rodian", 60, -5770, 0, -5012, 11, 0)
  self:setMoodString(pNpc, "neutral")
  pNpc = spawnMobile("coruscant", "tough_thug_male_rodian", 60, -5716, 0, -5031, -15, 0)
  self:setMoodString(pNpc, "neutral")
  
  
  
  
  --  MONUMENT SQUARE AGAIN
   -- Inside MS Cantina
  
  pNpc = spawnMobile("coruscant", "entertainer", 60, 38.6, 0.1, 2.9, 133, 37000109)
  self:setMoodString(pNpc, "conversation")
  
  pNpc = spawnMobile("coruscant", "coruscant_noble", 60, 40.3, 0.1, 1.4, -57, 37000109)
  self:setMoodString(pNpc, "npc_consoling")
  
  pNpc = spawnMobile("coruscant", "commoner", 60, 30.3, 0.1, -8.7, 48, 37000110)
  self:setMoodString(pNpc, "npc_sitting_chair")
  
  pNpc = spawnMobile("coruscant", "commoner", 60, 30.1, 0.1, -5.6, 124, 37000110)
  self:setMoodString(pNpc, "npc_sitting_chair")
  
  pNpc = spawnMobile("coruscant", "monument_grill_bartender", 60, 8.6, -0.9, 0.6, 90, 37000111)
  self:setMoodString(pNpc, "neutral")

  pNpc = spawnMobile("coruscant", "monument_grill_bartender", 60, -0.9, -0.9, 3.3, 0, 37000111)
  self:setMoodString(pNpc, "conversation")
  
  pNpc = spawnMobile("coruscant", "monument_grill_bartender", 60, -1.7, -0.9, -2.4, -179, 37000111)
  self:setMoodString(pNpc, "conversation")
  
  pNpc = spawnMobile("coruscant", "commoner", 60, -1.7, -0.9, -5.0, 0, 37000111)
  self:setMoodString(pNpc, "npc_consoling")
  
  pNpc = spawnMobile("coruscant", "patron",60,10.65,-0.894992,1.91,330,37000111)
  self:setMoodString(pNpc, "npc_standing_drinking")
  pNpc = spawnMobile("coruscant", "patron",60,-4.11,-0.894992,5.4,26.8951,37000111)
  self:setMoodString(pNpc, "happy")
  pNpc = spawnMobile("coruscant", "comm_operator",60,10.17,-0.894992,2.74,125.098,37000111)
  self:setMoodString(pNpc, "conversation")
  pNpc = spawnMobile("coruscant", "businessman",60,2.11,-0.894992,5.4,180,37000111)
  self:setMoodString(pNpc, "npc_standing_drinking")
  pNpc = spawnMobile("coruscant", "coruscant_noble",60,-3.2,-0.9,-10.8,65,37000111)
  self:setMoodString(pNpc, "npc_sitting_table_eating")
  pNpc = spawnMobile("coruscant", "patron",60,3.11,-0.895,5.4,161.005,37000111)
  self:setMoodString(pNpc, "bored")
  pNpc = spawnMobile("coruscant", "commoner_naboo",60,1.11,-0.895,5.4,330.024,37000111)
  self:setMoodString(pNpc, "npc_standing_drinking")
  pNpc = spawnMobile("coruscant", "coruscant_noble",60,-3.11,-0.895,5.4,16.6733,37000111)
  self:setMoodString(pNpc, "npc_standing_drinking")
  pNpc = spawnMobile("coruscant", "businessman",60,16.1,-0.9,4.1,340,37000111)
  self:setMoodString(pNpc, "conversation")
  pNpc = spawnMobile("coruscant", "coruscant_noble",60,4.11,-0.894992,5.4,158.443,37000111)
  self:setMoodString(pNpc, "npc_standing_drinking")
  pNpc = spawnMobile("coruscant", "patron",60,1.99,-0.894992,-8.44,325.01,37000111)
  self:setMoodString(pNpc, "conversation")
  pNpc = spawnMobile("coruscant", "commoner_naboo",60,1.19,-0.894992,-7.63,152.004,37000111)
  self:setMoodString(pNpc, "conversation")
  pNpc = spawnMobile("coruscant", "entertainer",60,9.4,-0.895,3.9,310,37000111)
  self:setMoodString(pNpc, "conversation")
  pNpc = spawnMobile("coruscant", "patron",60,8.49,-0.894992,4.64,128.74,37000111)
  self:setMoodString(pNpc, "conversation")
  pNpc = spawnMobile("coruscant", "patron",60,13.7,-0.9,-5.6,67,37000111)
  self:setMoodString(pNpc, "npc_sitting_chair")
  pNpc = spawnMobile("coruscant", "patron",60,13.6,-0.9,-2.4,147,37000111)
  self:setMoodString(pNpc, "npc_sitting_chair")
  pNpc = spawnMobile("coruscant", "patron",60,16.3,-0.9,-5.6,320,37000111)
  self:setMoodString(pNpc, "npc_sitting_chair")
  pNpc = spawnMobile("coruscant", "patron",60,23.5,-0.9,-8.9,51,37000111)
  self:setMoodString(pNpc, "npc_sitting_table")
  pNpc = spawnMobile("coruscant", "patron",60,26.3,-0.9,-8.8,317,37000111)
  self:setMoodString(pNpc, "npc_sitting_table_eating")
  pNpc = spawnMobile("coruscant", "coruscant_noble",60,8.0,-0.9,-4.5,-21,37000111)
  self:setMoodString(pNpc, "conversation")
  pNpc = spawnMobile("coruscant", "businessman",60,6.8,-0.9,-4.5,-22,37000111)
  self:setMoodString(pNpc, "happy")
  pNpc = spawnMobile("coruscant", "coruscant_noble",60,-3.1,-0.9,11.6,97,37000111)
  self:setMoodString(pNpc, "npc_sitting_table")
  pNpc = spawnMobile("coruscant", "patron",60,1.2,-0.9,11.6,269,37000111)
  self:setMoodString(pNpc, "npc_sitting_chair")
  pNpc = spawnMobile("coruscant", "coruscant_noble",60,14.1,-0.9,4.3,51,37000111)
  self:setMoodString(pNpc, "npc_sitting_table")
  pNpc = spawnMobile("coruscant", "businessman",60,14.4,-0.9,7.5,139,37000111)
  self:setMoodString(pNpc, "npc_sitting_chair")
  pNpc = spawnMobile("coruscant", "coruscant_noble",60,17.1,-0.9,7.8,226,37000111)
  self:setMoodString(pNpc, "npc_sitting_chair")
  
  -- Starport
  pNpc = spawnMobile("coruscant", "bartender",60,-33.0,1.6,49.9,25,37000205)
  self:setMoodString(pNpc, "conversation")
  pNpc = spawnMobile("coruscant", "patron",60,-27.4,1.6,49.5,0,37000205)
  self:setMoodString(pNpc, "npc_sitting_chair")
  pNpc = spawnMobile("coruscant", "patron",60,-25.8,1.6,50.9,-87,37000205)
  self:setMoodString(pNpc, "npc_sitting_chair")
  pNpc = spawnMobile("coruscant", "patron",60,-27.2,1.6,52.4,-179,37000205)
  self:setMoodString(pNpc, "npc_sitting_chair")
  
  pNpc = spawnMobile("coruscant", "patron",60,-34.5,1.6,64.2,-52,37000205)
  self:setMoodString(pNpc, "npc_sitting_chair")
  pNpc = spawnMobile("coruscant", "patron",60,-34.8,1.6,66.2,-139,37000205)
  self:setMoodString(pNpc, "npc_sitting_chair")
  pNpc = spawnMobile("coruscant", "patron",60,-36.6,1.6,63.8,37,37000205)
  self:setMoodString(pNpc, "npc_sitting_chair")
  pNpc = spawnMobile("coruscant", "patron",60,-29.2,1.6,66.2,-118,37000205)
  self:setMoodString(pNpc, "npc_sitting_chair")
  pNpc = spawnMobile("coruscant", "patron",60,-27.1,1.6,65.4,-116,37000205)
  self:setMoodString(pNpc, "npc_sitting_chair")
  pNpc = spawnMobile("coruscant", "patron",60,-29.7,1.6,64.2,62,37000205)
  self:setMoodString(pNpc, "npc_sitting_chair")
  
  pNpc = spawnMobile("coruscant", "patron",60,-43.5,1.6,50.1,36,37000206)
  self:setMoodString(pNpc, "conversation")
  pNpc = spawnMobile("coruscant", "patron",60,-41.0,1.6,52.2,-129,37000206)
  self:setMoodString(pNpc, "conversation")
  
  pNpc = spawnMobile("coruscant", "stormtrooper",60,-56.9,1.0,8.7,-6,37000210)
  self:setMoodString(pNpc, "conversation")
  pNpc = spawnMobile("coruscant", "patron",60,-56.9,1.0,10.9,179,37000210)
  self:setMoodString(pNpc, "conversation")
  
  pNpc = spawnMobile("coruscant", "patron",60,47.8,0.6,46.0,4,37000203)
  self:setMoodString(pNpc, "npc_sitting_chair")
  pNpc = spawnMobile("coruscant", "patron",60,48.1,0.6,48.9,-175,37000203)
  self:setMoodString(pNpc, "npc_sitting_chair")
  pNpc = spawnMobile("coruscant", "patron",60,43.4,0.6,47.4,-67,37000203)
  self:setMoodString(pNpc, "npc_sitting_chair")
  pNpc = spawnMobile("coruscant", "patron",60,36.0,0.6,35.5,73,37000203)
  self:setMoodString(pNpc, "npc_sitting_chair")
  
  --  Collective Commerce District Uprising NPCs
  
  spawnMobile("coruscant", "at_st", 60, -1819, 40, -30, 0, 0)
  spawnMobile("coruscant", "stormtrooper", 60, -1822, 40, -19, -145, 0)
  spawnMobile("coruscant", "stormtrooper", 60, -1816, 40, -37, -3, 0)
  
  
  
  spawnMobile("coruscant", "stormtrooper", 60, -1802.3, 40, -138.8, -90, 0)
  spawnMobile("coruscant", "stormtrooper", 60, -1802.3, 40, -233.8, -90, 0)
  
  spawnMobile("coruscant", "pilot", 60, -1803, 40, -154, 47, 0)
  
  spawnMobile("coruscant", "commoner", 60, -1849, 40, -113, 90, 0)
  
  pNpc = spawnMobile("coruscant", "pilot",60,-1803,40,-178,180,0)
  self:setMoodString(pNpc, "npc_accusing")
  pNpc = spawnMobile("coruscant", "technician",60,-1803,40,-182,0,0)
  self:setMoodString(pNpc, "conversation")
  

  
  spawnMobile("coruscant", "civil_patrol_captain", 60, -1849, 40, -188, 77, 0)
  
  spawnMobile("coruscant", "civil_patrol_captain", 60, -1916, 40, -166, 129, 0)
  spawnMobile("coruscant", "civil_patrol_captain", 60, -1919, 40, -189, 53, 0)
  spawnMobile("coruscant", "civil_patrol_captain", 60, -1919, 40, -175, -109, 0)
  
  
  
  spawnMobile("coruscant", "stormtrooper", 60, -1982, 40, -124, -138, 0)
  spawnMobile("coruscant", "stormtrooper", 60, -1977, 40, -128, -138, 0)
  spawnMobile("coruscant", "stormtrooper", 60, -1973, 40, -135, -138, 0)
  spawnMobile("coruscant", "stormtrooper", 60, -1968, 40, -144, -104, 0)
  
  spawnMobile("coruscant", "trainer_imagedesigner", 60, 0.5, 0.6, -5.4, -70, 0)
  
  pNpc = spawnMobile("coruscant", "commoner", 60, -4.7, 0.25, -4.93, 124, 37000714)
  self:setMoodString(pNpc, "entertained")
  pNpc = spawnMobile("coruscant", "commoner", 60, 3.9, 0.25, -6.2, -122, 37000714)
  self:setMoodString(pNpc, "entertained")
  pNpc = spawnMobile("coruscant", "commoner", 60, -5.5, 0.25, -12.2, 0, 37000714)
  self:setMoodString(pNpc, "angry")
  pNpc = spawnMobile("coruscant", "commoner", 60, 5.8, 0.25, -12.2, 0, 37000714)
  self:setMoodString(pNpc, "entertained")
  pNpc = spawnMobile("coruscant", "commoner", 60, 0.65, 0.25, -2.68, 178, 37000714)
  self:setMoodString(pNpc, "npc_accusing")
  
 -- Federal District ------------------------------------------------------------------------------------------------------
  -- ISB Quarter
  pNpc = spawnMobile("coruscant", "stormtrooper", 60, -108, 40, 5520, 177, 0)
  self:setMoodString(pNpc, "neutral")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "stormtrooper", 60, -134, 40, 5520, 177, 0)
  self:setMoodString(pNpc, "neutral")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "stormtrooper", 60, -126, 40, 5461, 0, 0)
  self:setMoodString(pNpc, "neutral")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "stormtrooper", 60, -111, 40, 5461, 0, 0)
  self:setMoodString(pNpc, "neutral")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "stormtrooper", 60, -117, 40, 5447, 0, 0)
  self:setMoodString(pNpc, "neutral")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "stormtrooper", 60, -123, 40, 5447, 0, 0)
  self:setMoodString(pNpc, "neutral")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "stormtrooper", 60, -95, 40, 5549, 177, 0)
  self:setMoodString(pNpc, "neutral")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "stormtrooper", 60, -85, 40, 5549, 177, 0)
  self:setMoodString(pNpc, "neutral")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "isb_officer", 60, -125, 40, 5500, 46, 0)
  self:setMoodString(pNpc, "conversation")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "isb_officer", 60, -122, 40, 5502, -132, 0)
  self:setMoodString(pNpc, "conversation")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "isb_officer", 60, -118, 40, 5479, -90, 0)
  self:setMoodString(pNpc, "npc_consoling")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "isb_officer", 60, -122, 40, 5479, 90, 0)
  self:setMoodString(pNpc, "npc_accusing")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  
  --Inside COMPNOR Arcology------------------------------
  pNpc = spawnMobile("coruscant", "dark_trooper", 60, 5.0, 0.3, -4.1, -90, 37002128)
  self:setMoodString(pNpc, "neutral")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)

  pNpc = spawnMobile("coruscant", "dark_trooper", 60, 6.7, -12.0, 25.6, -95, 37002130)
  self:setMoodString(pNpc, "neutral")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)

  pNpc = spawnMobile("coruscant", "stormtrooper", 60, -19.6, -12.0, 54.0, 120, 37002130)
  self:setMoodString(pNpc, "neutral")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "stormtrooper", 60, 25.0, -12.0, 52.7, 178, 37002130)
  self:setMoodString(pNpc, "neutral")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  -- Briefing room / conference
  pNpc = spawnMobile("coruscant", "stormtrooper", 60, 16.2, -12.0, 0.4, 84, 37002139)
  self:setMoodString(pNpc, "neutral")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "stormtrooper", 60, 16.2, -12.0, 5.7, 84, 37002139)
  self:setMoodString(pNpc, "neutral")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  -- armory
  pNpc = spawnMobile("coruscant", "stormtrooper", 60, -16.6, -20.0, 10.9, 180, 37002141)
  self:setMoodString(pNpc, "neutral")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "isb_officer", 60, 0.8, -12.0, 26.1, 131, 37002130)
  self:setMoodString(pNpc, "npc_sitting_chair")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "isb_officer", 60, 3.7, -12.0, 40.3, 1, 37002130)
  self:setMoodString(pNpc, "neutral")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "isb_officer", 60, 26.9, -12.0, 43.4, -89, 37002130)
  self:setMoodString(pNpc, "npc_sitting_chair")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "isb_officer", 60, 6.3, -12.0, 67.7, -0, 37002130)
  self:setMoodString(pNpc, "npc_sitting_chair")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "isb_officer", 60, 3.5, -12.0, 67.7, -0, 37002130)
  self:setMoodString(pNpc, "npc_sitting_chair")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "isb_officer", 60, 0.8, -12.0, 67.7, -0, 37002130)
  self:setMoodString(pNpc, "npc_sitting_chair")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "isb_officer", 60, 3.6, -12.0, 60.8, -10, 37002130)
  self:setMoodString(pNpc, "conversation")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "isb_officer", 60, 3.4, -12.0, 65.1, 168, 37002130)
  self:setMoodString(pNpc, "conversation")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "isb_officer", 60, -19.2, -12.0, 43.4, 0, 37002130)
  self:setMoodString(pNpc, "npc_sitting_chair")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "imperial_first_lieutenant", 60, 0.1, -12.0, 59.8, -1, 37002130)
  self:setMoodString(pNpc, "neutral")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "stormtrooper", 60, 11.0, -12.0, 62.,5, -90, 37002130)
  self:setMoodString(pNpc, "npc_sitting_chair")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  --conference room
  pNpc = spawnMobile("coruscant", "isb_officer", 60, 47.5, -12.0, 4.7, -0, 37002139)
  self:setMoodString(pNpc, "npc_sitting_chair")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "isb_officer", 60, 44.2, -12.0, 4.7, -14, 37002139)
  self:setMoodString(pNpc, "npc_sitting_chair")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "isb_officer", 60, 41.2, -12.0, 4.7, 7, 37002139)
  self:setMoodString(pNpc, "npc_sitting_chair")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "isb_officer", 60, 38.5, -12.0, 4.7, 29, 37002139)
  self:setMoodString(pNpc, "npc_sitting_chair")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "isb_officer", 60, 34.6, -12.0, 6.1, 51, 37002139)
  self:setMoodString(pNpc, "npc_sitting_chair")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "isb_officer", 60, 33.2, -12.0, 10.1, 90, 37002139)   -- replace with partagaz
  self:setMoodString(pNpc, "npc_sitting_chair")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "isb_officer", 60, 39.2, -12.0, 15.5, 180, 37002139)
  self:setMoodString(pNpc, "npc_sitting_chair")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "isb_officer", 60, 41.8, -12.0, 15.5, 180, 37002139)
  self:setMoodString(pNpc, "npc_sitting_chair")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "isb_officer", 60, 44.1, -12.0, 15.5, 180, 37002139)
  self:setMoodString(pNpc, "npc_sitting_chair")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "isb_officer", 60, 45.9, -12.0, 15.5, 178, 37002139)
  self:setMoodString(pNpc, "npc_sitting_chair")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "isb_officer", 60, 49.0, -12.0, 15.5, -169, 37002139)
  self:setMoodString(pNpc, "npc_sitting_chair")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  -- Laboratories
  pNpc = spawnMobile("coruscant", "isb_officer", 60, 19.4, -20.0, 116.3, -90, 37002138)
  self:setMoodString(pNpc, "neutral")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "imperial_warrant_officer_i", 60, 36.0, -20.0, 137.2, 168, 37002138)
  self:setMoodString(pNpc, "neutral")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "isb_officer", 60, 46.7, -12.0, 64, -50, 37002137)
  self:setMoodString(pNpc, "neutral")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "dark_trooper", 60, -2.5, -20.0, 71, 45, 37002146)
  self:setMoodString(pNpc, "neutral")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "dark_trooper", 60, -28.0, -20.0, 103, 180, 37002144)
  self:setMoodString(pNpc, "neutral")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  pNpc = spawnMobile("coruscant", "dark_trooper", 60, -26.0, -20.0, 103, 180, 37002144)
  self:setMoodString(pNpc, "neutral")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  pNpc = spawnMobile("coruscant", "dark_trooper", 60, -24.0, -20.0, 103, 180, 37002144)
  self:setMoodString(pNpc, "neutral")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  pNpc = spawnMobile("coruscant", "dark_trooper", 60, -22.0, -20.0, 103, 180, 37002144)
  self:setMoodString(pNpc, "neutral")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  pNpc = spawnMobile("coruscant", "dark_trooper", 60, -20.0, -20.0, 103, 180, 37002144)
  self:setMoodString(pNpc, "neutral")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  pNpc = spawnMobile("coruscant", "dark_trooper", 60, -18.0, -20.0, 103, 180, 37002144)
  self:setMoodString(pNpc, "neutral")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  pNpc = spawnMobile("coruscant", "dark_trooper", 60, -16.0, -20.0, 103, 180, 37002144)
  self:setMoodString(pNpc, "neutral")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  -- Prison Quarter
  pNpc = spawnMobile("coruscant", "stormtrooper", 60, -93, 40, 5605, 90, 0)
  self:setMoodString(pNpc, "neutral")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "stormtrooper", 60, -87, 40, 5605, -90, 0)
  self:setMoodString(pNpc, "neutral")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "imperial_first_lieutenant", 60, -1.2, 2.0, 4.7, 0, 37002228)
  self:setMoodString(pNpc, "npc_sitting_chair")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "imperial_first_lieutenant", 60, 1.1, 2.0, 4.8, 0, 37002228)
  self:setMoodString(pNpc, "npc_sitting_chair")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "imperial_major", 60, 0.1, 2.0, 4.6, 0, 37002228)
  self:setMoodString(pNpc, "neutral")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "stormtrooper", 60, 2.5, 1.0, -15.5, -3, 37002228)
  self:setMoodString(pNpc, "neutral")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "stormtrooper", 60, -2.1, 1.0, -15.5, -1, 37002228)
  self:setMoodString(pNpc, "neutral")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "stormtrooper", 60, -112.1, 47, 5607.1, -137, 0)
  self:setMoodString(pNpc, "neutral")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "stormtrooper", 60, -68.3, 47, 5607.1, 126, 0)
  self:setMoodString(pNpc, "neutral")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "at_st", 60, -79, 40, 5679, -90, 0)
  self:setMoodString(pNpc, "neutral")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "stormtrooper", 60, -86.8, 40, 5664, -0, 0)
  self:setMoodString(pNpc, "neutral")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "stormtrooper", 60, -107.7, 40, 5685, 180, 0)
  self:setMoodString(pNpc, "neutral")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "stormtrooper", 60, -107.7, 40, 5674, 0, 0)
  self:setMoodString(pNpc, "neutral")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "dathomir_prisoner", 60, -147, 40, 5681, 0, 0)
  self:setMoodString(pNpc, "neutral")
  pNpc = spawnMobile("coruscant", "dathomir_prisoner", 60, -168, 40, 5673, 0, 0)
  self:setMoodString(pNpc, "neutral")
  pNpc = spawnMobile("coruscant", "dathomir_prisoner", 60, -169, 40, 5698, 0, 0)
  self:setMoodString(pNpc, "neutral")
  pNpc = spawnMobile("coruscant", "dathomir_prisoner", 60, -162, 40, 5653, 0, 0)
  self:setMoodString(pNpc, "neutral")
  pNpc = spawnMobile("coruscant", "dathomir_prisoner", 60, -133, 40, 5638, 0, 0)
  self:setMoodString(pNpc, "neutral")
  pNpc = spawnMobile("coruscant", "dathomir_prisoner", 60, -168, 40, 5636, 0, 0)
  self:setMoodString(pNpc, "neutral")

  pNpc = spawnMobile("coruscant", "imperial_first_lieutenant", 60, 13.7, -23.0, 112.5, -90, 37002249)
  self:setMoodString(pNpc, "neutral")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "imperial_first_lieutenant", 60, -42.7, -23.0, 112.5, 90, 37002249)
  self:setMoodString(pNpc, "neutral")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "imperial_first_lieutenant", 60, -42.7, -23.0, 202.2, 90, 37002249)
  self:setMoodString(pNpc, "neutral")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "imperial_first_lieutenant", 60, 13.7, -23.0, 202.2, -90, 37002249)
  self:setMoodString(pNpc, "neutral")
  CreatureObject(pNpc):clearOptionBit(AIENABLED)
  
  pNpc = spawnMobile("coruscant", "dathomir_prisoner", 60, -18.0, -23.0, 179.7, 0, 37002249)
  self:setMoodString(pNpc, "neutral")
  pNpc = spawnMobile("coruscant", "dathomir_prisoner", 60, -19.1, -23.0, 174.7, 49, 37002249)
  self:setMoodString(pNpc, "neutral")
  pNpc = spawnMobile("coruscant", "dathomir_prisoner", 60, -25.2, -23.0, 170, 135, 37002249)
  self:setMoodString(pNpc, "neutral")
  
  pNpc = spawnMobile("coruscant", "dathomir_prisoner", 60, -3.0, -23.0, 163, 0, 37002249)
  self:setMoodString(pNpc, "neutral")
  pNpc = spawnMobile("coruscant", "dathomir_prisoner", 60, -11.4, -23.0, 169, 49, 37002249)
  self:setMoodString(pNpc, "neutral")
  pNpc = spawnMobile("coruscant", "dathomir_prisoner", 60, -5.2, -23.0, 177, 135, 37002249)
  self:setMoodString(pNpc, "neutral")
  
  pNpc = spawnMobile("coruscant", "dathomir_prisoner", 60, -3.2, -23.0, 129, 0, 37002249)
  self:setMoodString(pNpc, "neutral")
  pNpc = spawnMobile("coruscant", "dathomir_prisoner", 60, -7.7, -23.0, 133, 49, 37002249)
  self:setMoodString(pNpc, "neutral")
  pNpc = spawnMobile("coruscant", "dathomir_prisoner", 60, -6, -23.0, 141, 135, 37002249)
  self:setMoodString(pNpc, "neutral")
  
  pNpc = spawnMobile("coruscant", "dathomir_prisoner", 60, -18.2, -23.0, 126, 0, 37002249)
  self:setMoodString(pNpc, "neutral")
  pNpc = spawnMobile("coruscant", "dathomir_prisoner", 60, -23, -23.0, 140, 49, 37002249)
  self:setMoodString(pNpc, "neutral")
  pNpc = spawnMobile("coruscant", "dathomir_prisoner", 60, -22, -23.0, 150, 135, 37002249)
  self:setMoodString(pNpc, "neutral")
  -- Palace / Jedi Temple Quarter
  spawnMobile("coruscant", "imperial_palace_liaison_officer", 60, -112, 40, 3303, 180, 0)
  local pGreatHall = getSceneObject(imperialPalaceLiaisonConvoHandler.greatHallCellID)
  if pGreatHall ~= nil and SceneObject(pGreatHall):isCellObject() then
    spawnMobile("coruscant", "imperial_palace_liaison_officer", 60, 4, 1.2, -200, 0, imperialPalaceLiaisonConvoHandler.greatHallCellID)
  end
  pNpc = spawnMobile("coruscant", "royal_imperial_guard", 60, -4.6, 333.0, 4.8, 40, 37002514)
  self:setMoodString(pNpc, "neutral")
  pNpc = spawnMobile("coruscant", "royal_imperial_guard", 60, 12.8, 333.0, 4.8, -56, 37002514)
  self:setMoodString(pNpc, "neutral")
  pNpc = spawnMobile("coruscant", "emperors_hand", 60, -4.4, 333.0, 22.4, 131, 37002514)
  self:setMoodString(pNpc, "neutral")
  pNpc = spawnMobile("coruscant", "emperors_hand", 60, 12.4, 333.0, 22.4, -134, 37002514)
  self:setMoodString(pNpc, "neutral")
  pNpc = spawnMobile("coruscant", "royal_imperial_guard", 60, 1.3, 1.2, -7.4, 180, 37002512)
  self:setMoodString(pNpc, "neutral")
  pNpc = spawnMobile("coruscant", "royal_imperial_guard", 60, 6.5, 1.2, -7.4, 180, 37002512)
  self:setMoodString(pNpc, "neutral")
  pNpc = spawnMobile("coruscant", "fbase_stormtrooper_extreme", 60, -64.2, 0.0, -59.9, 0, 37002512)
  self:setMoodString(pNpc, "neutral")
  pNpc = spawnMobile("coruscant", "fbase_stormtrooper_extreme", 60, -64.5, 0.0, 51.2, 180, 37002512)
  self:setMoodString(pNpc, "neutral")
  pNpc = spawnMobile("coruscant", "fbase_stormtrooper_extreme", 60, 59.9, 0.0, -59.9, 0, 37002512)
  self:setMoodString(pNpc, "neutral")
  pNpc = spawnMobile("coruscant", "fbase_stormtrooper_extreme", 60, 62.9, 0.0, 51.2, 180, 37002512)
  self:setMoodString(pNpc, "neutral")
  pNpc = spawnMobile("coruscant", "fbase_stormtrooper_extreme", 60, -7.1, 1.2, -203.2, 0, 37002512)
  self:setMoodString(pNpc, "neutral")
  pNpc = spawnMobile("coruscant", "fbase_stormtrooper_extreme", 60, 7.1, 1.2, -203.2, 0, 37002512)
  self:setMoodString(pNpc, "neutral")
  
  
  
end
