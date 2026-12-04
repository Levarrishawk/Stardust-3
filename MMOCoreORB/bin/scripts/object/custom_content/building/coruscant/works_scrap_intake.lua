-- Public Foundry process hall. The snapshot owns the room and all fittings.
local shared = SharedBuildingObjectTemplate:new {
    clientTemplateFileName = "object/building/coruscant/shared_works_scrap_intake.iff"
}
ObjectTemplates:addClientTemplate(shared, shared.clientTemplateFileName)
ObjectTemplates:addTemplate(shared:new {
    totalCellNumber = 1,
    publicStructure = 1,
    childObjects = {}
}, "object/building/coruscant/works_scrap_intake.iff")
