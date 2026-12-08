-- The Drowned Market - Level 117. The snapshot owns the rooms and fixed props.
local shared = SharedBuildingObjectTemplate:new {
    clientTemplateFileName = "object/building/coruscant/shared_works_descent_drowned_market.iff"
}
ObjectTemplates:addClientTemplate(shared, shared.clientTemplateFileName)

ObjectTemplates:addTemplate(shared:new {
    totalCellNumber = 8,
    publicStructure = 1,
    childObjects = {}
}, "object/building/coruscant/works_descent_drowned_market.iff")
