-- Public Stripping Sheds in the Breaker's Yard. Snapshot owns the five rooms.
local shared = SharedBuildingObjectTemplate:new {
    clientTemplateFileName = "object/building/coruscant/shared_works_stripping_sheds.iff"
}
ObjectTemplates:addClientTemplate(shared, shared.clientTemplateFileName)
ObjectTemplates:addTemplate(shared:new {
    totalCellNumber = 5,
    publicStructure = 1,
    childObjects = {}
}, "object/building/coruscant/works_stripping_sheds.iff")
