-- Each snapshot building has its own client template, portal layout and floor files.
local function registerValleyBuilding(name)
	local clientPath = "object/building/moraband/shared_" .. name .. ".iff"
	local shared = SharedBuildingObjectTemplate:new {
		clientTemplateFileName = clientPath
	}
	ObjectTemplates:addClientTemplate(shared, clientPath)
	ObjectTemplates:addTemplate(shared:new {}, "object/building/moraband/" .. name .. ".iff")
end

registerValleyBuilding("valley_blueleaf_sw") -- 42000001, 2 cells
registerValleyBuilding("valley_woolamander_east") -- 42000004, 10 cells
registerValleyBuilding("valley_woolamander_west") -- 42000015, 10 cells
registerValleyBuilding("valley_massassi") -- 42000027, 10 cells
registerValleyBuilding("valley_blueleaf_se") -- 42000038, 2 cells
registerValleyBuilding("valley_blueleaf_nw") -- 42000041, 2 cells
registerValleyBuilding("valley_blueleaf_ne") -- 42000044, 2 cells
registerValleyBuilding("valley_exar_kun") -- 42000203, 15 cells
