-- Broken Pump Tower. The snapshot owns the rooms and fixed props.
local shared = SharedBuildingObjectTemplate:new {
    clientTemplateFileName = "object/building/coruscant/shared_works_broken_pump_tower.iff"
}
ObjectTemplates:addClientTemplate(shared, shared.clientTemplateFileName)

ObjectTemplates:addTemplate(shared:new {
    totalCellNumber = 5,
    publicStructure = 1,
    childObjects = {
        { templateFile = "object/tangible/terminal/terminal_elevator_up.iff", cellid = 2, containmentType = -1,
          x = 0, z = 0.035 + 0.24, y = -4.12, ow = 1, ox = 0, oy = 0, oz = 0 },
        { templateFile = "object/tangible/terminal/terminal_elevator.iff", cellid = 2, containmentType = -1,
          x = 0, z = 16.0 + 0.24, y = -4.12, ow = 1, ox = 0, oy = 0, oz = 0 },
        { templateFile = "object/tangible/terminal/terminal_elevator.iff", cellid = 2, containmentType = -1,
          x = 0, z = 31.0 + 0.24, y = -4.12, ow = 1, ox = 0, oy = 0, oz = 0 },
        { templateFile = "object/tangible/terminal/terminal_elevator_down.iff", cellid = 2, containmentType = -1,
          x = 0, z = 48.0 + 0.24, y = -4.12, ow = 1, ox = 0, oy = 0, oz = 0 }
    }
}, "object/building/coruscant/works_broken_pump_tower.iff")
