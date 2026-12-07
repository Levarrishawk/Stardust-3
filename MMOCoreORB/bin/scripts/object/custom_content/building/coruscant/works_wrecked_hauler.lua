-- Public Wrecked Freight Hauler in the Breaker's Yard. Snapshot owns the three rooms.
local shared = SharedBuildingObjectTemplate:new {
    clientTemplateFileName = "object/building/coruscant/shared_works_wrecked_hauler.iff"
}
ObjectTemplates:addClientTemplate(shared, shared.clientTemplateFileName)
ObjectTemplates:addTemplate(shared:new {
    totalCellNumber = 3,
    publicStructure = 1,
    childObjects = {}
}, "object/building/coruscant/works_wrecked_hauler.iff")
