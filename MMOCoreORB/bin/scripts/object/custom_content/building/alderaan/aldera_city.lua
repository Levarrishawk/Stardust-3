local scheduledCraft = {
    shuttleport = {
        stock = "object/creature/npc/theme_park/player_shuttle.iff",
        replacement = "object/creature/npc/theme_park/coruscant_port_shuttle.iff"
    },
    starport = {
        stock = "object/mobile/player_transport.iff",
        replacement = "object/mobile/crsc_star_commuter_2000.iff"
    }
}

-- Aldera City keeps one building definition per original type.
-- Materialize the overrides because Core3 reads raw Lua fields.
local function register(name, source, prototype)
    local path = "object/building/alderaan/"
    local shared = (prototype or SharedBuildingObjectTemplate):new {
        clientTemplateFileName = path .. "shared_aldera_" .. name .. ".iff"
    }
    ObjectTemplates:addClientTemplate(shared, shared.clientTemplateFileName)

    local overrides = {}
    for key, value in pairs(source) do
        if key ~= "__index" and key ~= "clientTemplateFileName" then
            overrides[key] = value
        end
    end
    -- Keep the original pads, terminals and collectors. Other cities share the source tables.
    local flights = scheduledCraft[name]
    if flights then
        local children = {}
        for i, child in ipairs(source.childObjects) do
            if child.templateFile == flights.stock then
                local craft = {}
                for key, value in pairs(child) do
                    craft[key] = value
                end
                craft.templateFile = flights.replacement
                children[i] = craft
            else
                children[i] = child
            end
        end
        overrides.childObjects = children
    end
    if name == "grand_tower" then overrides.publicStructure = 1 end
    ObjectTemplates:addTemplate(shared:new(overrides), path .. "aldera_" .. name .. ".iff")
end

-- Interiors
register("association_hall", object_building_corellia_association_hall_civilian_corellia)
register("cantina", object_building_corellia_cantina_corellia)
register("capitol", object_building_corellia_capitol_corellia)
register("cloning", object_building_corellia_cloning_corellia)
register("grand_tower", object_building_player_bespin_house)
register("guild_combat", object_building_corellia_guild_combat_corellia_style_01)
register("guild_commerce", object_building_corellia_guild_commerce_corellia_style_01)
register("guild_theater", object_building_corellia_guild_theater_corellia_s01)
register("guild_university", object_building_corellia_guild_university_corellia_style_01)
register("hospital", object_building_corellia_hospital_corellia)
register("hospital_s02", object_building_corellia_hospital_corellia_s02)
register("hotel", object_building_corellia_hotel_corellia)
register("imperial_guardhouse", object_building_military_military_outpost_guard_house_imperial)
register("imperial_police_station", object_building_military_military_base_police_station_imperial_lok_otto)
register("outpost_starport", object_building_military_outpost_starport_nonworking)
register("salon", object_building_corellia_salon_corellia)
register("starport", object_building_corellia_starport_corellia)

-- Exteriors
register("bank", object_building_corellia_bank_corellia)
register("block_32x16_s01_white", object_building_corellia_filler_block_corellia_32x16_s01_white)
register("block_64x32_s01_white", object_building_corellia_filler_block_corellia_64x32_s01_white)
register("block_64x32_s02", object_building_corellia_filler_block_corellia_64x32_s02)
register("block_64x32_s02_white", object_building_corellia_filler_block_corellia_64x32_s02_white)
register("filler_01_white", object_building_corellia_filler_building_corellia_style_01_white)
register("filler_02_white", object_building_corellia_filler_building_corellia_style_02_white)
register("filler_03_white", object_building_corellia_filler_building_corellia_style_03_white)
register("filler_04_white", object_building_corellia_filler_building_corellia_style_04_white)
register("filler_05_white", object_building_corellia_filler_building_corellia_style_05_white)
register("filler_06_white", object_building_corellia_filler_building_corellia_style_06_white)
register("filler_07_white", object_building_corellia_filler_building_corellia_style_07_white)
register("garage", object_building_corellia_garage_corellia)
register("historic_24x16_s01", object_building_corellia_filler_historic_24x16_s01)
register("historic_32x16_s02", object_building_corellia_filler_historic_32x16_s02)
register("imperial_gatehouse", object_building_military_military_base_gate_house_imperial)
register("shuttleport", object_building_corellia_shuttleport_corellia)
register("skyscraper_01_white", object_building_corellia_skyscraper_corellia_style_01_white)
register("skyscraper_02_white", object_building_corellia_skyscraper_corellia_style_02_white)
register("skyscraper_03_white", object_building_corellia_skyscraper_corellia_style_03_white)
register("skyscraper_04_white", object_building_corellia_skyscraper_corellia_style_04_white)
register("skyscraper_05_white", object_building_corellia_skyscraper_corellia_style_05_white)

-- Gardens
register("garden_corellia_med_02", object_building_player_city_garden_corellia_med_02, SharedInstallationObjectTemplate)
register("garden_endor_med_01", object_building_player_city_garden_endor_med_01, SharedInstallationObjectTemplate)
register("garden_naboo_sml_05", object_building_player_city_garden_naboo_sml_05, SharedInstallationObjectTemplate)

-- The parked ship at Aldera is a static snapshot object.
local corvette = SharedStaticObjectTemplate:new {
    clientTemplateFileName = "object/static/space/ship/shared_aldera_tantive_iii.iff"
}
ObjectTemplates:addClientTemplate(corvette, corvette.clientTemplateFileName)
ObjectTemplates:addTemplate(corvette:new {}, "object/static/space/ship/aldera_tantive_iii.iff")

-- The basin is shared with the filtered snapshot. The apron and inset lamps are client-only.
local firstSnow = SharedStaticObjectTemplate:new {
    clientTemplateFileName = "object/static/structure/alderaan/shared_aldera_first_snow_fountain.iff"
}
ObjectTemplates:addClientTemplate(firstSnow, firstSnow.clientTemplateFileName)
ObjectTemplates:addTemplate(firstSnow:new {}, "object/static/structure/alderaan/aldera_first_snow_fountain.iff")

-- Screenplay-spawned props. Each signal phase is a single set of four
-- luminous faces, so all approaches change together.
local trafficPath = "object/tangible/alderaan/"
for _, name in ipairs({
    "junction", "lanes_west", "lanes_east", "lanes_north", "lanes_south",
    "signal_red", "signal_ew_green", "signal_ew_amber", "signal_ns_green", "signal_ns_amber"
}) do
    local shared = SharedTangibleObjectTemplate:new {
        clientTemplateFileName = trafficPath .. "shared_aldera_" .. name .. ".iff"
    }
    ObjectTemplates:addClientTemplate(shared, shared.clientTemplateFileName)
    ObjectTemplates:addTemplate(shared:new {}, trafficPath .. "aldera_" .. name .. ".iff")
end
