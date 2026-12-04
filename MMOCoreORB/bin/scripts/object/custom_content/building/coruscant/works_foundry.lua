-- The Works, northwest mesa. Local +Y runs down Shift Walk, Z is deck height.
local base = "object/building/coruscant/"
local name = "works_foundry_shuttleport.iff"
local shared = base .. "shared_" .. name
ObjectTemplates:addClientTemplate(object_building_corellia_shared_shuttleport_corellia:new {
    clientTemplateFileName = shared
}, shared)

local function child(template, x, y, ow, oy)
    return {
        templateFile = template, x = x, z = 6, y = y,
        ox = 0, oy = oy, oz = 0, ow = ow,
        cellid = -1, containmentType = -1
    }
end

local quarter = math.sqrt(0.5)
local port = {
    clientTemplateFileName = shared,
    planetMapCategory = "shuttleport",
    childObjects = {
        child("object/tangible/terminal/terminal_travel.iff", -8, 20, quarter, quarter),
        child("object/tangible/travel/ticket_collector/ticket_collector.iff", -8, 12, quarter, quarter),
        child("object/creature/npc/theme_park/coruscant_port_shuttle.iff", 8, 8, 0, 1)
    }
}
-- Core3 reads the raw server fields with lua_next.
local parent = object_building_corellia_shuttleport_corellia
for key, value in pairs(parent) do
    if key ~= "__index" and port[key] == nil then
        port[key] = value
    end
end
ObjectTemplates:addTemplate(parent:new(port), base .. name)

local street = "object/static/structure/coruscant/"
for _, part in ipairs({ "works_shift_walk", "works_shift_square", "works_shift_approach" }) do
    local template = SharedStaticObjectTemplate:new {
        clientTemplateFileName = street .. "shared_" .. part .. ".iff"
    }
    ObjectTemplates:addClientTemplate(template, template.clientTemplateFileName)
    ObjectTemplates:addTemplate(template:new {}, street .. part .. ".iff")
end
