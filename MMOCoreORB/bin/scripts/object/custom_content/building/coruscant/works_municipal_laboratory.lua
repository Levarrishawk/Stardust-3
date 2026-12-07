-- Municipal Laboratory. The snapshot owns the rooms and fixed props.
local shared = SharedBuildingObjectTemplate:new {
    clientTemplateFileName = "object/building/coruscant/shared_works_municipal_laboratory.iff"
}
ObjectTemplates:addClientTemplate(shared, shared.clientTemplateFileName)

ObjectTemplates:addTemplate(shared:new {
    totalCellNumber = 4,
    publicStructure = 1,
    childObjects = {}
}, "object/building/coruscant/works_municipal_laboratory.iff")
