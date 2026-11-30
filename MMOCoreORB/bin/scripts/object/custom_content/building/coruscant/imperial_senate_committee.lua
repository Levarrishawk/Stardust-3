local shared = SharedBuildingObjectTemplate:new {
	clientTemplateFileName = "object/building/coruscant/shared_imperial_senate_committee.iff"
}
ObjectTemplates:addClientTemplate(shared, "object/building/coruscant/shared_imperial_senate_committee.iff")

local building = shared:new {
	totalCellNumber = 14,
	publicStructure = 1,
	childObjects = {}
}
ObjectTemplates:addTemplate(building, "object/building/coruscant/imperial_senate_committee.iff")
