-- The Forgotten Residential District - Level 2117. The snapshot owns the rooms and fixed props.
local shared = SharedBuildingObjectTemplate:new {
    clientTemplateFileName = "object/building/coruscant/shared_works_descent_residential_district.iff"
}
ObjectTemplates:addClientTemplate(shared, shared.clientTemplateFileName)

ObjectTemplates:addTemplate(shared:new {
    totalCellNumber = 9,
    publicStructure = 1,
    childObjects = {}
}, "object/building/coruscant/works_descent_residential_district.iff")
