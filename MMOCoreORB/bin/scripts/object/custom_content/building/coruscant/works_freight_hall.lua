-- Public freight office and bonded warehouse. The snapshot owns the room and all fittings.
local shared = SharedBuildingObjectTemplate:new {
    clientTemplateFileName = "object/building/coruscant/shared_works_freight_hall.iff"
}
ObjectTemplates:addClientTemplate(shared, shared.clientTemplateFileName)
ObjectTemplates:addTemplate(shared:new {
    totalCellNumber = 1,
    publicStructure = 1,
    childObjects = {}
}, "object/building/coruscant/works_freight_hall.iff")
