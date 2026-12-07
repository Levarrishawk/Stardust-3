-- Public Old Company Housing. The snapshot owns all five rooms and their furnishings.
local shared = SharedBuildingObjectTemplate:new {
    clientTemplateFileName = "object/building/coruscant/shared_works_old_company_housing.iff"
}
ObjectTemplates:addClientTemplate(shared, shared.clientTemplateFileName)

ObjectTemplates:addTemplate(shared:new {
    totalCellNumber = 5,
    publicStructure = 1,
    childObjects = {}
}, "object/building/coruscant/works_old_company_housing.iff")
