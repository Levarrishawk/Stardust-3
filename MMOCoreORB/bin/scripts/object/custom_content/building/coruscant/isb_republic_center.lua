-- Republic Continuity Center. The snapshot owns the rooms and fixed props.
local shared = SharedBuildingObjectTemplate:new {
    clientTemplateFileName = "object/building/coruscant/shared_isb_republic_center.iff"
}
ObjectTemplates:addClientTemplate(shared, shared.clientTemplateFileName)

ObjectTemplates:addTemplate(shared:new {
    totalCellNumber = 32,
    publicStructure = 1,
    childObjects = {}
}, "object/building/coruscant/isb_republic_center.iff")
