local shared = SharedBuildingObjectTemplate:new {
	clientTemplateFileName = "object/building/coruscant/shared_spaceport_bank.iff"
}
ObjectTemplates:addClientTemplate(shared, "object/building/coruscant/shared_spaceport_bank.iff")

local bank = shared:new {
	planetMapCategory = "bank",
	childObjects = {
			{templateFile = "object/tangible/terminal/terminal_bank.iff", x = 0, z = 0.5, y = 4.2, ox = 0, oy = 0, oz = 0, ow = 1, cellid = -1, containmentType = -1},
			{templateFile = "object/tangible/terminal/terminal_bank.iff", x = 4.2, z = 0.5, y = 0, ox = 0, oy = 0.707107, oz = 0, ow = 0.707107, cellid = -1, containmentType = -1},
			{templateFile = "object/tangible/terminal/terminal_bank.iff", x = 0, z = 0.5, y = -4.2, ox = 0, oy = 1, oz = 0, ow = 0, cellid = -1, containmentType = -1},
			{templateFile = "object/tangible/terminal/terminal_bank.iff", x = -4.2, z = 0.5, y = 0, ox = 0, oy = -0.707107, oz = 0, ow = 0.707107, cellid = -1, containmentType = -1}
	}
}
ObjectTemplates:addTemplate(bank, "object/building/coruscant/spaceport_bank.iff")
