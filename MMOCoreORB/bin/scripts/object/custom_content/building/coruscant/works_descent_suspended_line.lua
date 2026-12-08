-- The Suspended Transit Line - Level 684. The snapshot owns the rooms and fixed props.
local shared = SharedBuildingObjectTemplate:new {
    clientTemplateFileName = "object/building/coruscant/shared_works_descent_suspended_line.iff"
}
ObjectTemplates:addClientTemplate(shared, shared.clientTemplateFileName)

ObjectTemplates:addTemplate(shared:new {
    totalCellNumber = 7,
    publicStructure = 1,
    childObjects = {}
}, "object/building/coruscant/works_descent_suspended_line.iff")
