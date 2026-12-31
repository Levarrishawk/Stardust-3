-- Hanna City architecture. Keep existing service overrides local to the new templates.
-- Core3 reads raw fields with lua_next, so prototype inheritance alone loses the overrides.
local function register(name, source)
    local path = "object/building/chandrila/"
    local shared = SharedBuildingObjectTemplate:new {
        clientTemplateFileName = path .. "shared_hanna_" .. name .. ".iff"
    }
    ObjectTemplates:addClientTemplate(shared, shared.clientTemplateFileName)

    local overrides = {}
    for key, value in pairs(source) do
        if key ~= "__index" and key ~= "clientTemplateFileName" then
            overrides[key] = value
        end
    end
    ObjectTemplates:addTemplate(shared:new(overrides), path .. "hanna_" .. name .. ".iff")
end

-- Individual buildings with interiors
register("cantina", object_building_corellia_cantina_corellia) -- 35791441
register("capitol", object_building_general_capitol_general) -- 35791549
register("cloning", object_building_corellia_cloning_corellia) -- 35791464
register("guild_ne", object_building_corellia_guild_combat_corellia_style_01) -- 35791524
register("guild_nw", object_building_corellia_guild_combat_corellia_style_01) -- 35791534
register("guild_se", object_building_corellia_guild_combat_corellia_style_01) -- 35791504
register("guild_sw", object_building_corellia_guild_combat_corellia_style_01) -- 35791514
register("guild_theater", object_building_corellia_guild_theater_corellia_s01) -- 35791769
register("hospital", object_building_corellia_hospital_corellia) -- 35791489
register("hotel", object_building_corellia_hotel_corellia) -- 35791584
register("salon", object_building_corellia_salon_corellia) -- 35791664
register("starport", object_building_corellia_starport_corellia) -- 35791472
register("theater", object_building_player_city_theater_corellia) -- 35791582

-- Skyline
register("skyscraper_01", object_building_corellia_skyscraper_corellia_style_01)
register("skyscraper_02", object_building_corellia_skyscraper_corellia_style_02)
register("skyscraper_03", object_building_corellia_skyscraper_corellia_style_03)
register("skyscraper_05", object_building_corellia_skyscraper_corellia_style_05)

-- Filler buildings and blocks
register("block_32x16_s01", object_building_corellia_filler_block_corellia_32x16_s01)
register("block_64x32_s01", object_building_corellia_filler_block_corellia_64x32_s01)
register("block_64x32_s02", object_building_corellia_filler_block_corellia_64x32_s02)
register("filler_01", object_building_corellia_filler_building_corellia_style_01)
register("filler_02", object_building_corellia_filler_building_corellia_style_02)
register("filler_03", object_building_corellia_filler_building_corellia_style_03)
register("filler_04", object_building_corellia_filler_building_corellia_style_04)
register("filler_05", object_building_corellia_filler_building_corellia_style_05)
register("filler_06", object_building_corellia_filler_building_corellia_style_06)
register("historic_24x16_s01", object_building_corellia_filler_historic_24x16_s01)
register("historic_32x16_s01", object_building_corellia_filler_historic_32x16_s01)
register("historic_32x16_s02", object_building_corellia_filler_historic_32x16_s02)
register("slum_16x16_s01", object_building_corellia_filler_slum_16x16_s01)

-- Central-square garden, snapshot object 35791544.
local guildGarden = SharedInstallationObjectTemplate:new {
    clientTemplateFileName = "object/building/chandrila/shared_hanna_guild_garden.iff"
}
ObjectTemplates:addClientTemplate(guildGarden, guildGarden.clientTemplateFileName)
local guildGardenProperties = {}
for key, value in pairs(object_building_player_city_garden_corellia_lrg_04) do
    if key ~= "__index" and key ~= "clientTemplateFileName" then
        guildGardenProperties[key] = value
    end
end
guildGardenProperties.allowedZones = {"chandrila"}
ObjectTemplates:addTemplate(guildGarden:new(guildGardenProperties), "object/building/chandrila/hanna_guild_garden.iff")

-- Silver Steps waterfront, one exterior static with a walkable floor.
local silverSteps = SharedStaticObjectTemplate:new {
    clientTemplateFileName = "object/static/structure/chandrila/shared_hanna_silver_steps.iff"
}
ObjectTemplates:addClientTemplate(silverSteps, silverSteps.clientTemplateFileName)
ObjectTemplates:addTemplate(silverSteps:new {}, "object/static/structure/chandrila/hanna_silver_steps.iff")

-- Lake Sah'ot. The four cells belong to the existing exploration site.
local estate = SharedBuildingObjectTemplate:new {
    clientTemplateFileName = "object/building/chandrila/shared_mothma_estate.iff"
}
ObjectTemplates:addClientTemplate(estate, estate.clientTemplateFileName)

-- Keep the original site's map category and building skill modifiers.
local estateProperties = {}
for key, value in pairs(object_building_corellia_ply_corl_house_m_s01_fp1) do
    if key ~= "__index" and key ~= "clientTemplateFileName" then
        estateProperties[key] = value
    end
end
ObjectTemplates:addTemplate(estate:new(estateProperties), "object/building/chandrila/mothma_estate.iff")

-- Northern ridge, snapshot building 149610301 and Masters' Hall 149610302.
local monastery = SharedBuildingObjectTemplate:new {
    clientTemplateFileName = "object/building/chandrila/shared_teras_kasi_monastery.iff"
}
ObjectTemplates:addClientTemplate(monastery, monastery.clientTemplateFileName)
ObjectTemplates:addTemplate(monastery:new {
    gameObjectType = 525,
    planetMapCategory = "guild",
    planetMapSubCategory = "guild_combat"
}, "object/building/chandrila/teras_kasi_monastery.iff")
