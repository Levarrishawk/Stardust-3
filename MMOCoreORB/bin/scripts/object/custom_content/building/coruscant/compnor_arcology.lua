local shared = SharedBuildingObjectTemplate:new {
	clientTemplateFileName = "object/building/coruscant/shared_compnor_arcology.iff"
}
ObjectTemplates:addClientTemplate(shared, "object/building/coruscant/shared_compnor_arcology.iff")

local building = shared:new {
	totalCellNumber = 24,
	publicStructure = 1,
	childObjects = {}
}
ObjectTemplates:addTemplate(building, "object/building/coruscant/compnor_arcology.iff")
