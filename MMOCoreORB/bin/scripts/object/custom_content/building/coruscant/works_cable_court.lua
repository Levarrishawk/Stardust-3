-- Public Cable Court. The snapshot owns all four rooms and their furnishings.
local shared = SharedBuildingObjectTemplate:new {
    clientTemplateFileName = "object/building/coruscant/shared_works_cable_court.iff"
}
ObjectTemplates:addClientTemplate(shared, shared.clientTemplateFileName)

ObjectTemplates:addTemplate(shared:new {
    totalCellNumber = 4,
    publicStructure = 1,
    childObjects = {}
}, "object/building/coruscant/works_cable_court.iff")
