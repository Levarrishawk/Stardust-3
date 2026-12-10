-- The First Bell. Both dormitories use the same lift at different heights.
local shared = SharedBuildingObjectTemplate:new {
	clientTemplateFileName = "object/building/lok/shared_rael_first_bell.iff"
}
ObjectTemplates:addClientTemplate(shared, shared.clientTemplateFileName)
ObjectTemplates:addTemplate(shared:new {
	totalCellNumber = 5,
	publicStructure = 1,
	childObjects = {}
}, "object/building/lok/rael_first_bell.iff")