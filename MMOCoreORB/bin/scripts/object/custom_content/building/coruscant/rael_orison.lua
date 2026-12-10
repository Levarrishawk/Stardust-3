-- The four snapshot copies share the same collar, inspection room and viewing room.
local shared = SharedBuildingObjectTemplate:new {
	clientTemplateFileName = "object/building/coruscant/shared_rael_orison.iff"
}
ObjectTemplates:addClientTemplate(shared, shared.clientTemplateFileName)
ObjectTemplates:addTemplate(shared:new {
	totalCellNumber = 10, publicStructure = 1, childObjects = {}
}, "object/building/coruscant/rael_orison.iff")