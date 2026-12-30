local function registerStatic(directory, name)
    local shared = SharedStaticObjectTemplate:new {
        clientTemplateFileName = directory .. "shared_" .. name .. ".iff"
    }
    ObjectTemplates:addClientTemplate(shared, shared.clientTemplateFileName)
    ObjectTemplates:addTemplate(shared:new {}, directory .. name .. ".iff")
end

local structures = {
    "crsc_chasm_west_mesa_east_0",
    "crsc_chasm_west_mesa_east_1",
    "crsc_chasm_west_mesa_east_2",
    "crsc_chasm_west_mesa_east_3",
    "crsc_chasm_west_mesa_ne",
    "crsc_chasm_west_mesa_nw",
    "crsc_chasm_west_mesa_se",
    "crsc_chasm_west_mesa_sw",
    "crsc_chasm_west_mesa_west",
    "crsc_fleet_works_assembly",
    "crsc_fleet_works_cargo",
    "crsc_fleet_works_control",
    "crsc_fleet_works_cooling",
    "crsc_fleet_works_hangar",
    "crsc_fleet_works_stores",
    "crsc_isd_chasm_arm_a",
    "crsc_isd_chasm_arm_b",
    "crsc_isd_chasm_arm_mouth",
    "crsc_isd_chasm_arm_west",
    "crsc_isd_chasm_east_bank",
    "crsc_isd_chasm_ns_north",
    "crsc_isd_chasm_ns_south",
    "crsc_isd_chasm_west_bank",
    "crsc_isd_chasm_west_north",
    "crsc_isd_chasm_west_south",
    "crsc_outer_chasm_berth_mouth",
    "crsc_outer_chasm_run",
    "crsc_outer_chasm_turn_north",
    "crsc_outer_chasm_turn_south",
    "crsc_outer_chasm_west_turn_north",
    "crsc_outer_chasm_west_turn_south",
    "crsc_shipyard_derrick_loaded",
    "crsc_shipyard_derrick_empty",
    "crsc_shipyard_freight_a",
    "crsc_shipyard_freight_b",
    "crsc_shipyard_freight_c",
    "crsc_shipyard_freight_d",
    "crsc_shipyard_floodlight",
    "crsc_shipyard_south_hall",
    "crsc_venator_chasm_a",
    "crsc_venator_chasm_b",
    "crsc_venator_chasm_west",
    "crsc_west_chasm_avenue",
    "crsc_west_chasm_service",
}

for _, name in ipairs(structures) do
    registerStatic("object/static/structure/coruscant/", name)
end

-- Berthed ships use static scenery templates, separate from flyable ships.
registerStatic("object/static/space/ship/", "imperial_star_destroyer_canonical")
registerStatic("object/static/space/ship/", "venator_canonical")
