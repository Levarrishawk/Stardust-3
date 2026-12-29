-- The snapshot supplies the interior cells. Counts exclude the exterior.
local directory = "object/building/coruscant/"

local function registerBuilding(name, cells)
    local shared = SharedBuildingObjectTemplate:new {
        clientTemplateFileName = directory .. "shared_" .. name .. ".iff"
    }
    ObjectTemplates:addClientTemplate(shared, shared.clientTemplateFileName)
    ObjectTemplates:addTemplate(shared:new {
        totalCellNumber = cells,
        publicStructure = 1,
        childObjects = {}
    }, directory .. name .. ".iff")
end

registerBuilding("crsc_inspectorate_hq", 11)
registerBuilding("crsc_shipyard_atc", 2)
