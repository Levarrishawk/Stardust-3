-- Public Company Rows water station. The snapshot owns all three rooms and their furnishings.
local shared = SharedBuildingObjectTemplate:new {
    clientTemplateFileName = "object/building/coruscant/shared_works_community_water.iff"
}
ObjectTemplates:addClientTemplate(shared, shared.clientTemplateFileName)

ObjectTemplates:addTemplate(shared:new {
    totalCellNumber = 3,
    publicStructure = 1,
    childObjects = {}
}, "object/building/coruscant/works_community_water.iff")
