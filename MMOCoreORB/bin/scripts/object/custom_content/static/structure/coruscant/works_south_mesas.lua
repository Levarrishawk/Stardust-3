-- Exterior structures on the southern Works mesas.
local directory = "object/static/structure/coruscant/"
local buildings = {
    "works_rows_avenue",
    "works_rows_memorial",
    "works_rows_tower",
    "works_rows_court",
    "works_rows_steps",
    "works_rows_market",
    "works_rows_clinic",
    "works_rows_canteen",
    "works_rows_repairs",
    "works_rows_gardens",
    "works_rows_water",
    "works_rows_west",
    "works_rows_east",
    "works_sump_walk",
    "works_sump_barrier",
    "works_sump_basin",
    "works_sump_spire",
    "works_sump_wash",
    "works_sump_channel",
    "works_sump_filters",
    "works_sump_lab",
    "works_sump_outfalls",
    "works_sump_shaft",
    "works_sump_lagoon",
    "works_sump_return",
    "works_sump_screens",
}
for _, name in ipairs(buildings) do
    local shared = SharedStaticObjectTemplate:new {
        clientTemplateFileName = directory .. "shared_" .. name .. ".iff"
    }
    ObjectTemplates:addClientTemplate(shared, shared.clientTemplateFileName)
    ObjectTemplates:addTemplate(shared:new {}, directory .. name .. ".iff")
end
