-- Public Founders Court Community School. The snapshot owns all three rooms and their furnishings.
local shared = SharedBuildingObjectTemplate:new {
    clientTemplateFileName = "object/building/coruscant/shared_works_founders_school.iff"
}
ObjectTemplates:addClientTemplate(shared, shared.clientTemplateFileName)

ObjectTemplates:addTemplate(shared:new {
    totalCellNumber = 3,
    publicStructure = 1,
    childObjects = {}
}, "object/building/coruscant/works_founders_school.iff")
