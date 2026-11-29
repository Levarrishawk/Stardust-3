-- Scheduled passenger craft at Coruscant's shuttleports.
local stockShuttle = "object/creature/npc/theme_park/player_shuttle.iff"
local shuttle = "object/creature/npc/theme_park/coruscant_port_shuttle.iff"
local sharedShuttle = "object/creature/npc/theme_park/shared_coruscant_port_shuttle.iff"

-- Core3 reads server fields with lua_next, which only visits keys on this table.
local function serverVariant(base, overrides)
    for field, value in pairs(base) do
        if field ~= "__index" and overrides[field] == nil then
            overrides[field] = value
        end
    end
    return base:new(overrides)
end

ObjectTemplates:addClientTemplate(object_creature_npc_theme_park_shared_player_shuttle:new {
    clientTemplateFileName = sharedShuttle
}, sharedShuttle)
ObjectTemplates:addTemplate(serverVariant(object_creature_npc_theme_park_player_shuttle, {
    clientTemplateFileName = sharedShuttle
}), shuttle)

local function registerPort(name, sharedBase, serverBase, height, ow, oy)
    local directory = "object/building/coruscant/"
    local clientPath = directory .. "shared_" .. name .. ".iff"
    local children = {}
    for i, child in ipairs(serverBase.childObjects) do
        if child.templateFile == stockShuttle then
            local craft = {}
            for k, v in pairs(child) do
                craft[k] = v
            end
            craft.templateFile = shuttle
            craft.z, craft.ow, craft.oy = height, ow, oy
            children[i] = craft
        else
            children[i] = child
        end
    end

    ObjectTemplates:addClientTemplate(sharedBase:new {
        clientTemplateFileName = clientPath
    }, clientPath)
    ObjectTemplates:addTemplate(serverVariant(serverBase, {
        clientTemplateFileName = clientPath,
        childObjects = children
    }), directory .. name .. ".iff")
end

-- The hatch faces the municipal terminal on -X and the Lower City apron on +Z.
registerPort("municipal_shuttleport", object_building_corellia_shared_shuttleport_corellia,
    object_building_corellia_shuttleport_corellia, 0.60, 0, 1)
registerPort("lower_city_shuttleport", object_building_player_city_shared_shuttleport_corellia,
    object_building_player_city_shuttleport_corellia, 0.912, math.sqrt(0.5), -math.sqrt(0.5))
