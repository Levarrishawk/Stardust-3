CoruscantShipyard = ScreenPlay:new {screenplayName = "CoruscantShipyard", numberOfActs = 1}
registerScreenPlay("CoruscantShipyard", true)

local zone = "coruscant"
local prefix = "CoruscantShipyard:"

local hallTemplate = "object/static/structure/coruscant/crsc_shipyard_south_hall.iff"
local towerTemplate = "object/building/coruscant/crsc_shipyard_atc.iff"
local hqTemplate = "object/building/coruscant/crsc_inspectorate_hq.iff"

-- Both ends of a haul are on the same outdoor deck.
local function lifter(number, x, height, y, endX, endY)
	local heading = math.deg((math.atan2 or math.atan)(endX - x, endY - y))
	return {number, "crsc_port_lifter", "CLL-8 Load Lifter", x, height, y, heading, endX = endX, endY = endY}
end

-- Stable roster numbers keep repeated starts independent of row order.
-- Crew: number, mobile, title, x, height, y, heading in degrees.
-- Props: number, path below object/static, x, height, y, optional heading in degrees.
-- Coordinates are local to the cell when one is specified.
local sites = {
	-- Shuttleport and west promenade
	{
		anchor = 1496996200, template = "object/building/coruscant/municipal_shuttleport.iff", cell = 0,
		lifters = {
			lifter(49, -4180, 0, 4394, -4180, 4371),
			lifter(50, -4179, 0, 4463, -4179, 4507),
		},
		crew = {
			{1, "crsc_port_inspector", "Manifest Inspector", -4186, 0, 4425, 25},
			{2, "crsc_port_berth_trooper", "Port Sentry", -4186, 0, 4455, 150},
			{4, "crsc_port_dispatch_officer", "Dispatch Officer", -4182, 0, 4400, 90},
		},
		props = {
			{1, "item/item_hoth_terminal_01.iff", -4187.5, 0, 4424},
			{2, "item/item_hoth_crate_01.iff", -4187.5, 0, 4422.95},
			{7, "vehicle/static_hoverlifter.iff", -4176, 0, 4400},
			{8, "item/item_hoth_crate_03.iff", -4179, 0, 4398},
			{9, "item/item_hoth_crate_02.iff", -4180.25, 0, 4398},
			{10, "item/item_hoth_crate_01.iff", -4179.55, 0, 4399.1},
		},
	},
	-- North Venator, south hall
	{
		anchor = 1496994156, template = hallTemplate, cell = 0,
		lifters = {
			lifter(51, -3585, 0.16, 5089, -3619, 5089),
		},
		crew = {
			{7, "compnor_technician", "Fuel Technician", -3580, 0.16, 5087.4, 85},
			{8, "crsc_port_baggage_droid", "Repair Droid", -3577.4, 0.16, 5087.4, 265},
		},
		props = {
			{11, "item/item_tank_gas.iff", -3579.85, 0.16, 5085.35},
			{12, "item/item_tank_gas.iff", -3579.08, 0.16, 5085.35},
			{13, "item/item_container_energy_gas.iff", -3577.65, 0.16, 5085.35},
			{14, "item/item_hoth_floor_light.iff", -3581.1, 0.16, 5085.35},
		},
	},
	-- North Venator, north hall
	{
		anchor = 1496994157, template = hallTemplate, cell = 0,
		lifters = {
			lifter(52, -2674, 0.16, 5699, -2712, 5699),
		},
		crew = {
			{9, "crsc_port_dispatch_pilot", "Flight Lieutenant", -2720, 0.16, 5700.6, 85},
			{10, "crsc_port_rating", "Deck Chief", -2717.4, 0.16, 5700.6, 265},
		},
		props = {
			{15, "item/item_hoth_buggy.iff", -2718, 0.16, 5702.6, 90},
			{16, "item/item_hoth_hand_radio.iff", -2720.64, 0.16, 5702.65},
		},
	},
	-- ISD berth, south hall
	{
		anchor = 1496993000, template = hallTemplate, cell = 0,
		lifters = {
			lifter(53, -3855, 0.16, 3989, -3896, 3989),
		},
		crew = {
			{11, "crsc_port_inspector", "Hull Inspector", -3850, 0.16, 3987.4, 85},
			{12, "compnor_technician", "Welding Technician", -3847.4, 0.16, 3987.4, 265},
		},
		props = {
			{17, "item/item_hoth_terminal_01.iff", -3850.4, 0.16, 3985.35},
			{18, "item/item_hoth_toolbox.iff", -3848.75, 0.16, 3985.35},
			{19, "item/item_hoth_standing_light.iff", -3846.95, 0.16, 3985.35},
			{20, "item/item_container_electronics.iff", -3845.45, 0.16, 3985.35},
		},
	},
	-- ISD berth, north hall
	{
		anchor = 1496993001, template = hallTemplate, cell = 0,
		lifters = {
			lifter(54, -2974, 0.16, 4899, -3003, 4899),
		},
		crew = {
			{13, "crsc_port_rating", "Loadmaster", -3010, 0.16, 4900.6, 85},
			{14, "crsc_port_dockhand", "Cargo Hand", -3007.4, 0.16, 4900.6, 265},
		},
		props = {
			{21, "item/item_hoth_crate_03.iff", -3010.6, 0.16, 4902.65},
			{22, "item/item_hoth_crate_02.iff", -3009.32, 0.16, 4902.65},
			{23, "item/item_hoth_crate_01.iff", -3008.32, 0.16, 4902.65},
		},
	},
	-- South Venator, south hall
	{
		anchor = 1496994056, template = hallTemplate, cell = 0,
		lifters = {
			lifter(55, -3233, 0.16, 3189, -3197, 3189),
		},
		crew = {
			{15, "crsc_port_dockhand", "Engine Fitter", -3240, 0.16, 3187.4, 85},
			{16, "compnor_technician", "Coolant Specialist", -3237.4, 0.16, 3187.4, 265},
		},
		props = {
			{24, "item/item_hoth_cable_box_01.iff", -3240.3, 0.16, 3185.35},
			{25, "item/item_tool_droid_toolkit.iff", -3239.3, 0.16, 3185.35},
			{26, "item/item_chemical_container_sm.iff", -3238, 0.16, 3185.35},
			{27, "item/item_chemical_container_sm.iff", -3237.45, 0.16, 3185.35},
		},
	},
	-- South Venator, north hall
	{
		anchor = 1496994057, template = hallTemplate, cell = 0,
		lifters = {
			lifter(56, -2707, 0.16, 3799, -2675, 3799),
		},
		crew = {
			{17, "compnor_duty_staff", "Stores Officer", -2670, 0.16, 3800.6, 85},
			{18, "crsc_port_baggage_droid", "Inventory Droid", -2667.4, 0.16, 3800.6, 265},
		},
		props = {
			{28, "item/item_container_armor.iff", -2670.55, 0.16, 3802.65},
			{29, "item/item_items_container_lg.iff", -2668.8, 0.16, 3802.65},
			{30, "item/item_hoth_crate_03.iff", -2667.3, 0.16, 3802.65},
		},
	},
	-- Northwest tower, control room
	{
		anchor = 1496996100, template = towerTemplate, cell = 1496996102,
		crew = {
			{19, "crsc_port_rating", "Approach Controller", 3.45, 89.875, -10.65, 255},
			{20, "crsc_port_inspector", "Departure Controller", -3.55, 89.875, 10.65, 105},
		},
		props = {
			{31, "item/item_tool_radio.iff", 1.94, 90.748, -10.58},
		},
	},
	-- Southwest tower, control room
	{
		anchor = 1496996103, template = towerTemplate, cell = 1496996105,
		crew = {
			{21, "crsc_port_rating", "Approach Controller", 3.45, 89.875, 10.65, 285},
			{22, "crsc_port_inspector", "Departure Controller", -3.55, 89.875, -10.65, 75},
		},
		props = {
			{32, "item/item_tool_radio.iff", 1.94, 90.748, 10.58},
		},
	},
	-- Northeast tower, control room
	{
		anchor = 1496996106, template = towerTemplate, cell = 1496996108,
		crew = {
			{23, "crsc_port_rating", "Approach Controller", 3.45, 89.875, 10.65, 285},
			{24, "crsc_port_inspector", "Departure Controller", -3.55, 89.875, -10.65, 75},
		},
		props = {
			{33, "item/item_tool_radio.iff", 1.94, 90.748, 10.58},
		},
	},
	-- Southeast tower, control room
	{
		anchor = 1496996109, template = towerTemplate, cell = 1496996111,
		crew = {
			{25, "crsc_port_rating", "Approach Controller", 3.45, 89.875, -10.65, 255},
			{26, "crsc_port_inspector", "Departure Controller", -3.55, 89.875, 10.65, 105},
		},
		props = {
			{34, "item/item_tool_radio.iff", 1.94, 90.748, -10.58},
		},
	},
	-- HQ south apron. The eastern fighter has the maintenance crew and kit.
	{
		anchor = 1496994500, template = hqTemplate, cell = 0,
		crew = {
			{3, "crsc_port_astromech", "Maintenance Astromech", -4335.5, 0.25, 4386, 270},
		},
		props = {
			{3, "vehicle/static_tie_fighter.iff", -4342, 4.9345, 4386},
			{57, "vehicle/static_tie_fighter.iff", -4354, 4.9345, 4386},
			{58, "vehicle/static_tie_fighter.iff", -4366, 4.9345, 4386},
			{4, "item/item_hoth_standing_light.iff", -4337.5, 0.25, 4381.3},
			{5, "item/item_hoth_toolbox.iff", -4337, 0.25, 4383.6},
			{6, "item/item_hoth_cable_box_01.iff", -4337, 0.25, 4384.6},
		},
	},
	-- Bridge, memorial and HQ entrance
	{
		anchor = 1496994500, template = hqTemplate, cell = 0,
		crew = {
			{5, "compnor_security_detail", "Bridge Sentry", -4320, 0.25, 4430, 90},
			{6, "compnor_security_detail", "Bridge Sentry", -4320, 0.25, 4450, 90},
			{27, "compnor_security_detail", "Honor Guard", -4443, 0.25, 4432, 90},
			{29, "compnor_security_detail", "Honor Guard", -4443, 0.25, 4448, 90},
			{28, "compnor_security_detail", "Door Sentry", -4549, 0.25, 4431, 90},
			{30, "compnor_security_detail", "Door Sentry", -4549, 0.25, 4449, 90},
		},
		props = {
			{35, "vehicle/static_speeder_bike.iff", -4533, 0.25, 4475, 90},
			{36, "vehicle/static_speeder_bike.iff", -4533, 0.25, 4477.1, 90},
		},
	},
	-- HQ security
	{
		anchor = 1496994500, template = hqTemplate, cell = 1496994501,
		crew = {
			{31, "compnor_duty_staff", "Duty Sergeant", -66, 0, 9.7, 90},
			{32, "compnor_security_detail", "Intake Sentry", -58, 0, -9.7, 90},
			{33, "compnor_bureau_staff", "Credentials Clerk", -61.9, 0, -11.8, 90},
		},
		props = {
			{37, "item/item_tool_engineering_datapad.iff", -60, 1.18, 10.92},
			{38, "item/item_security_scanner.iff", -60, 1.18, -11},
			{39, "item/item_briefcase.iff", -60, 1.18, -13.28},
		},
	},
	-- Tribunal
	{
		anchor = 1496994500, template = hqTemplate, cell = 1496994503,
		crew = {
			{34, "compnor_bureau_staff", "Presiding Officer", -70, 8.36, 125.5, 180},
			{35, "compnor_security_detail", "Tribunal Guard", -75, 0, 87, 180},
		},
		props = {
			{40, "item/item_tool_engineering_datapad.iff", -72.8, 9.25, 123.72},
			{41, "item/item_briefcase.iff", -79.5, 1.18, 99.35},
		},
	},
	-- Fleet planning
	{
		anchor = 1496994500, template = hqTemplate, cell = 1496994507,
		crew = {
			{36, "compnor_duty_staff", "Naval Captain", -82.6, 16.8, -1, 90},
			{37, "crsc_port_rating", "Operations Lieutenant", -76, 16.8, -3, 305},
			{38, "compnor_bureau_staff", "Fleet Analyst", -76, 16.8, 1.5, 230},
			{39, "compnor_technician", "Signals Technician", -84, 16.8, 7.6, 0},
		},
		props = {
			{42, "item/item_hoth_crate_01.iff", -86.9, 16.8, 10.8},
			{43, "item/item_hoth_toolbox.iff", -87.8, 16.8, 10.8},
		},
	},
	-- Intelligence
	{
		anchor = 1496994500, template = hqTemplate, cell = 1496994508,
		crew = {
			{40, "compnor_bureau_staff", "Intelligence Analyst", -90.3, 0, 36, 90},
		},
		props = {
			{44, "item/item_tool_engineering_datapad.iff", -88, 1.18, 34.7},
			{45, "item/item_briefcase.iff", -88, 1.18, 37.3},
		},
	},
	-- Admiral's office
	{
		anchor = 1496994500, template = hqTemplate, cell = 1496994509,
		crew = {
			{41, "compnor_duty_staff", "Flag Officer", -90.4, 0, 61, 90},
		},
		props = {
			{46, "item/item_tool_radio.iff", -88, 1.18, 62.3},
		},
	},
	-- Detention
	{
		anchor = 1496994500, template = hqTemplate, cell = 1496994511,
		crew = {
			{42, "compnor_duty_staff", "Detention Officer", -77.05, 0, -57.55, 0},
			{43, "compnor_detainee", "Detainee", -91, 0, -66.8, 0},
		},
		props = {
			{47, "item/item_items_container_lg.iff", -76.95, 0, -53.5},
			{48, "item/item_hoth_crate_02.iff", -75.7, 0, -53.5},
		},
	},
	-- Barracks
	{
		anchor = 1496994500, template = hqTemplate, cell = 1496994510,
		crew = {
			{44, "compnor_security_detail", "Off-duty Trooper", -86, 0, -39, 180},
		},
		props = {
			{49, "item/item_container_plain_s03.iff", -91, 0, -40.25},
			{50, "item/item_container_plain_s03.iff", -83, 0, -31.75},
			{51, "item/item_container_plain_s03.iff", -79, 0, -40.25},
		},
	},
	-- Mess hall
	{
		anchor = 1496994500, template = hqTemplate, cell = 1496994505,
		crew = {
			{45, "compnor_technician", "Galley Attendant", -84.7, 0, -108.9, 145},
			{46, "crsc_port_baggage_droid", "Galley Droid", -55.1, 0, -108.9, 205},
			{47, "crsc_port_dispatch_pilot", "Off-duty Pilot", -76, 0, -107, 65},
			{48, "crsc_port_rating", "Deck Rating", -73.5, 0, -106, 245},
		},
		props = {
			{52, "item/item_con_ration_kit_lg.iff", -83.6, 1.2201, -110.5},
			{53, "item/item_con_ration_kit_lg.iff", -82.9, 1.2201, -110.6},
			{54, "item/item_glass_metal.iff", -56, 0.47, -110.5},
			{55, "item/item_glass_metal.iff", -56.4, 0.47, -110.5},
			{56, "item/item_con_ration_kit_m.iff", -57.1, 1.2194, -110.5},
		},
	},
}

-- Both spawn functions fall back to the world if a cell is missing.
local function ready(site)
	local anchor = getSceneObject(site.anchor)
	if not anchor or SceneObject(anchor):getZoneName() ~= zone
		or SceneObject(anchor):getTemplateObjectPath() ~= site.template then
		return false
	end
	if site.cell == 0 then return true end
	local cell = getSceneObject(site.cell)
	return cell and SceneObject(cell):isCellObject() and SceneObject(cell):getParentID() == site.anchor
end

local function existing(key, cell)
	local id = readData(key)
	if id == 0 then return end
	local p = getSceneObject(id)
	if p and SceneObject(p):getZoneName() == zone and SceneObject(p):getParentID() == cell then
		return p
	end
end

local function staff(row, cell)
	local key = prefix .. "crew:" .. row[1]
	local p = existing(key, cell)
	if p and SceneObject(p):isAiAgent() and AiAgent(p):getCreatureTemplateName() == row[2]
		and not CreatureObject(p):isDead() then return p end

	p = spawnMobile(zone, row[2], 0, row[4], row[5], row[6], row[7], cell)
	if not p then return end
	if not row.endX then AiAgent(p):addObjectFlag(AI_STATIONARY) end
	CreatureObject(p):setCustomObjectName(row[3])
	writeData(key, SceneObject(p):getObjectID())
	return p
end

local function haul(row)
	local p = staff(row, 0)
	if not p then return false end
	local ai = AiAgent(p)
	if ai:getPatrolPointsSize() > 0 then return true end

	-- cityPatrol consumes each destination. Resume at the opposite end
	-- on the next check, leaving an in-progress walk alone.
	local x, height, y = row[4], row[5], row[6]
	local endX, endY = row.endX, row.endY
	local px, py = SceneObject(p):getPositionX(), SceneObject(p):getPositionY()
	if (px - endX)^2 + (py - endY)^2 < (px - x)^2 + (py - y)^2 then
		endX, endY = x, y
	end
	ai:removeObjectFlag(AI_STATIONARY)
	ai:clearCurrentPath()
	ai:setMovementState(AI_PATROLLING)
	ai:setNextPosition(endX, height, endY, 0)
	ai:executeBehavior()
	return true
end

function CoruscantShipyard:moveLifters(_, run)
	if not isZoneEnabled(zone) or tonumber(run) ~= readData(prefix .. "run") then return 0 end
	local count = 0
	for _, site in ipairs(sites) do
		if site.lifters and ready(site) then
			for _, row in ipairs(site.lifters) do
				if haul(row) then count = count + 1 end
			end
		end
	end
	createEvent(5000, self.screenplayName, "moveLifters", nil, run)
	return count
end

local function place(row, cell)
	local key = prefix .. "prop:" .. row[1]
	local path = "object/static/" .. row[2]
	local p = existing(key, cell)
	if p and SceneObject(p):getTemplateObjectPath() == path then return true end

	p = spawnSceneObject(zone, path, row[3], row[4], row[5], cell, math.rad(row[6] or 0))
	if not p then return false end
	writeData(key, SceneObject(p):getObjectID())
	return true
end

function CoruscantShipyard:start()
	if not isZoneEnabled(zone) then return end
	local crew, props = 0, 0
	for _, site in ipairs(sites) do
		if ready(site) then
			for _, row in ipairs(site.props or {}) do
				if place(row, site.cell) then props = props + 1 end
			end
			for _, row in ipairs(site.crew) do
				if staff(row, site.cell) then crew = crew + 1 end
			end
		else
			print("[coruscant] Shipyard skipped unavailable anchor " .. site.anchor .. " or cell " .. site.cell)
		end
	end
	local run = readData(prefix .. "run") + 1
	writeData(prefix .. "run", run)
	crew = crew + self:moveLifters(nil, tostring(run))
	print("[coruscant] Shipyard on duty: " .. crew .. " NPCs, " .. props .. " props")
end
