-- The Works. All landings use one multi-floor lift cell, with cell-local heights.
local shared = SharedBuildingObjectTemplate:new {
    clientTemplateFileName = "object/building/coruscant/shared_works_limerge.iff"
}
ObjectTemplates:addClientTemplate(shared, shared.clientTemplateFileName)

local function panel(suffix, height)
    return {
        templateFile = "object/tangible/terminal/terminal_elevator" .. suffix .. ".iff",
        cellid = 2, containmentType = -1,
        x = 7.2, z = height + 0.24, y = 9.19,
        ow = 0, ox = 0, oy = 1, oz = 0
    }
end
local building = shared:new {
    totalCellNumber = 8,
    publicStructure = 1,
    childObjects = {
        panel("_up", 0.48),   -- Concourse
        panel("", 14.4),      -- Hangar
        panel("", 87.1),      -- LiMerge offices
        panel("", 243.1),     -- Archives
        panel("_down", 327.16) -- Summit
    }
}
ObjectTemplates:addTemplate(building, "object/building/coruscant/works_limerge.iff")
