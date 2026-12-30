CoruscantShipyard = ScreenPlay:new {screenplayName = "CoruscantShipyard", numberOfActs = 1}
registerScreenPlay("CoruscantShipyard", true)

local zone = "coruscant"
local prefix = "CoruscantShipyard:"

-- Stable roster numbers keep repeated starts independent of row order.
-- Crew: number, mobile, title, x, height, y, heading in degrees.
-- Props: number, path below object/static, x, height, y. All face north.
-- Coordinates are local to the cell when one is specified.
local sites = {
	-- Shuttleport and west promenade
	{
		anchor = 1496996200, template = "object/building/coruscant/municipal_shuttleport.iff", cell = 0,
		crew = {
			{1, "crsc_port_inspector", "Manifest Inspector", -4186, 0, 4425, 25},
			{2, "crsc_port_berth_trooper", "Port Sentry", -4186, 0, 4455, 150},
			{3, "crsc_port_astromech", "Maintenance Astromech", -4183, 0, 4480, 270},
			{4, "crsc_port_dispatch_officer", "Dispatch Officer", -4182, 0, 4400, 90},
		},
		props = {
			{1, "item/item_hoth_terminal_01.iff", -4187.5, 0, 4424},
			{2, "item/item_hoth_crate_01.iff", -4187.5, 0, 4422.95},
			{3, "vehicle/static_tie_fighter.iff", -4189.5, 4.6845, 4480},
			{4, "item/item_hoth_standing_light.iff", -4185, 0, 4475.3},
			{5, "item/item_hoth_toolbox.iff", -4184.5, 0, 4477.6},
			{6, "item/item_hoth_cable_box_01.iff", -4184.5, 0, 4478.6},
			{7, "vehicle/static_hoverlifter.iff", -4176, 0, 4400},
			{8, "item/item_hoth_crate_03.iff", -4179, 0, 4398},
			{9, "item/item_hoth_crate_02.iff", -4180.25, 0, 4398},
			{10, "item/item_hoth_crate_01.iff", -4179.55, 0, 4399.1},
		},
	},
	-- ISD berth, south hall
	{
		anchor = 1496993000, template = "object/static/structure/coruscant/crsc_shipyard_south_hall.iff", cell = 0,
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
	-- Northwest tower, control room
	{
		anchor = 1496996100, template = "object/building/coruscant/crsc_shipyard_atc.iff", cell = 1496996102,
		crew = {
			{19, "crsc_port_rating", "Approach Controller", 3.45, 89.875, -10.65, 255},
			{20, "crsc_port_inspector", "Departure Controller", -3.55, 89.875, 10.65, 105},
		},
		props = {
			{31, "item/item_tool_radio.iff", 1.94, 90.748, -10.58},
		},
	},
	-- Bridge, memorial and HQ entrance
	{
		anchor = 1496994500, template = "object/building/coruscant/crsc_inspectorate_hq.iff", cell = 0,
		crew = {
			{5, "compnor_security_detail", "Bridge Sentry", -4320, 0.25, 4430, 90},
			{6, "compnor_security_detail", "Bridge Sentry", -4320, 0.25, 4450, 90},
			{27, "compnor_security_detail", "Honor Guard", -4443, 0.25, 4432, 90},
			{29, "compnor_security_detail", "Honor Guard", -4443, 0.25, 4448, 90},
			{28, "compnor_security_detail", "Door Sentry", -4549, 0.25, 4431, 90},
			{30, "compnor_security_detail", "Door Sentry", -4549, 0.25, 4449, 90},
		},
	},
	-- HQ security
	{
		anchor = 1496994500, template = "object/building/coruscant/crsc_inspectorate_hq.iff", cell = 1496994501,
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
		and not CreatureObject(p):isDead() then return true end

	p = spawnMobile(zone, row[2], 0, row[4], row[5], row[6], row[7], cell)
	if not p then return false end
	AiAgent(p):addObjectFlag(AI_STATIONARY)
	CreatureObject(p):setCustomObjectName(row[3])
	writeData(key, SceneObject(p):getObjectID())
	return true
end

local function place(row, cell)
	local key = prefix .. "prop:" .. row[1]
	local path = "object/static/" .. row[2]
	local p = existing(key, cell)
	if p and SceneObject(p):getTemplateObjectPath() == path then return true end

	p = spawnSceneObject(zone, path, row[3], row[4], row[5], cell, 0)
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
	print("[coruscant] Shipyard on duty: " .. crew .. " NPCs, " .. props .. " props")
end
