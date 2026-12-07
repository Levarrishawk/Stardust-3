-- Public Droid Assembly Works in the Breaker's Yard. Snapshot owns the four rooms.
local shared = SharedBuildingObjectTemplate:new {
    clientTemplateFileName = "object/building/coruscant/shared_works_droid_assembly.iff"
}
ObjectTemplates:addClientTemplate(shared, shared.clientTemplateFileName)
ObjectTemplates:addTemplate(shared:new {
    totalCellNumber = 4,
    publicStructure = 1,
    childObjects = {}
}, "object/building/coruscant/works_droid_assembly.iff")
