-- Run from MMOCoreORB with luajit bin/scripts/screenplays/tests/coruscant_shuttleport_test.lua
local root = "bin/scripts/object/"
dofile(root .. "object.lua")

local server, client = {}, {}
ObjectTemplates = {
	addTemplate = function(_, t, path) server[path] = t end,
	addClientTemplate = function(_, t, path) client[path] = t end,
}

-- Load the production server definitions against their respective shared parents.
local function loadParent(folder, name, kind)
	local sharedPath = "object/" .. folder .. "/shared_" .. name .. ".iff"
	local global = sharedPath:gsub("/", "_"):gsub("%.iff$", "")
	_G[global] = Object:new { clientTemplateFileName = sharedPath, templateType = kind }
	dofile(root .. folder .. "/" .. name .. ".lua")
	return server["object/" .. folder .. "/" .. name .. ".iff"]
end

local stockCraft = loadParent("creature/npc/theme_park", "player_shuttle", "creature")
local municipal = loadParent("building/corellia", "shuttleport_corellia", "building")
local lowerCity = loadParent("building/player/city", "shuttleport_corellia", "installation")
dofile(root .. "custom_content/building/coruscant/coruscant_shuttleports.lua")

local craftPath = "object/creature/npc/theme_park/coruscant_port_shuttle.iff"
local craft = assert(server[craftPath])
-- SharedObjectTemplate::readObject traverses raw Lua keys during registration.
-- A normal t[key] here would pass even when the scheduler never receives the component.
assert(rawget(craft, "groundZoneComponent") == "ShuttleZoneComponent")
assert(rawget(craft, "species") == stockCraft.species)
assert(rawget(craft, "optionsBitmask") == stockCraft.optionsBitmask)
assert(client[rawget(craft, "clientTemplateFileName")])

local function checkPort(stock, name)
	local port = assert(server["object/building/coruscant/" .. name .. ".iff"])
	assert(client[rawget(port, "clientTemplateFileName")])
	for key, value in pairs(stock) do
		if key ~= "__index" and key ~= "childObjects" and key ~= "clientTemplateFileName" then
			assert(rawget(port, key) == value, key)
		end
	end
	local children = assert(rawget(port, "childObjects"))
	assert(#children == #stock.childObjects)
	local ships = 0
	for slot, original in ipairs(stock.childObjects) do
		if original.templateFile == "object/creature/npc/theme_park/player_shuttle.iff" then
			assert(children[slot].templateFile == craftPath)
			ships = ships + 1
		else
			assert(children[slot] == original)
		end
	end
	assert(ships == 1)
end

checkPort(municipal, "municipal_shuttleport")
checkPort(lowerCity, "lower_city_shuttleport")
print("Coruscant shuttleport registrations passed.")
