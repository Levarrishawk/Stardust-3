-- Bilbousa City keeps one building definition per original type.
-- Materialize the overrides because Core3 reads raw Lua fields.
local function register(name, source, folder)
    local path = "object/" .. (folder or "building") .. "/hutta/"
    local prototype = folder and SharedStaticObjectTemplate or SharedBuildingObjectTemplate
    local shared = prototype:new {
        clientTemplateFileName = path .. "shared_bilbousa_" .. name .. ".iff"
    }
    ObjectTemplates:addClientTemplate(shared, shared.clientTemplateFileName)

    local overrides = {}
    for key, value in pairs(source) do
        if key ~= "__index" and key ~= "clientTemplateFileName" then
            overrides[key] = value
        end
    end
    ObjectTemplates:addTemplate(shared:new(overrides), path .. "bilbousa_" .. name .. ".iff")
end

-- Interiors
register("cantina", object_building_tatooine_cantina_tatooine)
register("capitol", object_building_tatooine_capitol_tatooine)
register("cloning", object_building_tatooine_cloning_facility_tatooine)
register("hotel", object_building_tatooine_hotel_tatooine_style_01)
register("merchant_tent", object_building_general_merchant_tent_all_s01)
register("palace", object_building_tatooine_palace_tatooine_jabba)
register("salon", object_building_tatooine_salon_tatooine)
register("starport", object_building_tatooine_starport_tatooine)
register("stronghold", object_building_lok_nym_stronghold)

-- Exteriors
register("bank", object_building_tatooine_bank_tatooine)
register("block_64x16_s01", object_building_tatooine_filler_building_block_64x16_style_01)
register("block_64x16_s02", object_building_tatooine_filler_building_block_64x16_style_02)
register("block_64x32_s01", object_building_tatooine_filler_building_block_64x32_style_01)
register("block_64x32_s02", object_building_tatooine_filler_building_block_64x32_style_02)
register("filler_02", object_building_tatooine_filler_building_tatt_style01_02)
register("filler_03", object_building_tatooine_filler_building_tatt_style01_03)
register("filler_04", object_building_tatooine_filler_building_tatt_style01_04)
register("filler_05", object_building_tatooine_filler_building_tatt_style01_05)
register("filler_06", object_building_tatooine_filler_building_tatt_style01_06)
register("filler_07", object_building_tatooine_filler_building_tatt_style01_07)
register("filler_08", object_building_tatooine_filler_building_tatt_style01_08)
register("filler_09", object_building_tatooine_filler_building_tatt_style01_09)
register("garage", object_building_tatooine_parking_garage_tatooine_style_1)
register("palace_tower", object_building_tatooine_tower_jabbas_palace)
register("slave_quarters", object_building_tatooine_filler_building_slave_quarters_style_01)

-- Static structures
register("market_canopy", object_static_structure_tatooine_jawa_tent_jawa_01_large, "static/structure")
register("organic_factory", object_static_installation_mockup_factory_organic_style_1, "static/installation")

-- Reusable civic banners
local nalHuttaBanner = SharedStaticObjectTemplate:new {
    clientTemplateFileName = "object/static/structure/hutta/shared_banner_nal_hutta.iff"
}
ObjectTemplates:addClientTemplate(nalHuttaBanner, "object/static/structure/hutta/shared_banner_nal_hutta.iff")
ObjectTemplates:addTemplate(nalHuttaBanner:new {}, "object/static/structure/hutta/banner_nal_hutta.iff")

local narShaddaaBanner = SharedStaticObjectTemplate:new {
    clientTemplateFileName = "object/static/structure/hutta/shared_banner_nar_shaddaa.iff"
}
ObjectTemplates:addClientTemplate(narShaddaaBanner, "object/static/structure/hutta/shared_banner_nar_shaddaa.iff")
ObjectTemplates:addTemplate(narShaddaaBanner:new {}, "object/static/structure/hutta/banner_nar_shaddaa.iff")

-- Bilbousa street structures
register("archway", object_static_structure_tatooine_wall_archway_tatooine_wide_style_01, "static/structure")
register("wall_high", object_static_structure_tatooine_wall_pristine_tatooine_large_style_01, "static/structure")
register("wall_long", object_static_structure_tatooine_wall_pristine_tatooine_large_style_02, "static/structure")
register("wall_short", object_static_structure_tatooine_wall_pristine_tatooine_small_style_01, "static/structure")
register("pillar", object_static_structure_tatooine_pillar_pristine_large_style_01, "static/structure")
register("standard", object_static_structure_tatooine_guild_banner_free_style_01, "static/structure")
register("orchard", object_static_structure_tatooine_orchard_tatooine_style_01, "static/structure")
register("aerial_01", object_static_structure_tatooine_antenna_tatt_style_1, "static/structure")
register("aerial_02", object_static_structure_tatooine_antenna_tatt_style_2, "static/structure")

-- The city region sends this effect to visitors throughout Bilbousa.
local freightTraffic = SharedStaticObjectTemplate:new {
    clientTemplateFileName = "object/static/particle/shared_bilbousa_freight_traffic.iff"
}
ObjectTemplates:addClientTemplate(freightTraffic, freightTraffic.clientTemplateFileName)
ObjectTemplates:addTemplate(freightTraffic:new {}, "object/static/particle/bilbousa_freight_traffic.iff")
