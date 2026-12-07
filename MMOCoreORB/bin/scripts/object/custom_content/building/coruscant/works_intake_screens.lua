-- Intake Screens. The snapshot owns the rooms and fixed props.
local shared = SharedBuildingObjectTemplate:new {
    clientTemplateFileName = "object/building/coruscant/shared_works_intake_screens.iff"
}
ObjectTemplates:addClientTemplate(shared, shared.clientTemplateFileName)

ObjectTemplates:addTemplate(shared:new {
    totalCellNumber = 3,
    publicStructure = 1,
    childObjects = {}
}, "object/building/coruscant/works_intake_screens.iff")
