-- Public Company Rows clinic. The snapshot owns all four rooms and their furnishings.
local shared = SharedBuildingObjectTemplate:new {
    clientTemplateFileName = "object/building/coruscant/shared_works_community_clinic.iff"
}
ObjectTemplates:addClientTemplate(shared, shared.clientTemplateFileName)

-- Use the standard public Corellian hospital modifiers.
ObjectTemplates:addTemplate(shared:new {
    totalCellNumber = 4,
    publicStructure = 1,
    planetMapCategory = "medicalcenter",
    skillMods = {
        {"private_medical_rating", 100},
        {"private_med_wound_health", 100},
        {"private_med_wound_action", 100},
        {"private_safe_logout", 1}
    },
    childObjects = {}
}, "object/building/coruscant/works_community_clinic.iff")
