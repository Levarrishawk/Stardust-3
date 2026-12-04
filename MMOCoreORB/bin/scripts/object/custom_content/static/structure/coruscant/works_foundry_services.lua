-- Outdoor structures on the northwest Works mesa.
local directory = "object/static/structure/coruscant/"
local buildings = {
    "works_freight_yard",
    "works_reclamation",
    "works_cooling_plant",
    "works_repair_bays",
    "works_limerge_services",
    "works_haul_west",
    "works_haul_north",
    "works_service_lanes",
}
for _, name in ipairs(buildings) do
    local shared = SharedStaticObjectTemplate:new {
        clientTemplateFileName = directory .. "shared_" .. name .. ".iff"
    }
    ObjectTemplates:addClientTemplate(shared, shared.clientTemplateFileName)
    ObjectTemplates:addTemplate(shared:new {}, directory .. name .. ".iff")
end
