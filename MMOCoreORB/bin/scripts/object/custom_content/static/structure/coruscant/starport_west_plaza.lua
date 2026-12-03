local base = "object/static/structure/coruscant/"
for _, name in ipairs({"starport_west_customs", "starport_west_exchange", "starport_west_orrery", "starport_west_garden", "starport_west_cases", "starport_west_inlay", "starport_west_globe", "starport_west_traffic"}) do
	local path = base .. "shared_" .. name .. ".iff"
	local shared = SharedStaticObjectTemplate:new {clientTemplateFileName = path}
	ObjectTemplates:addClientTemplate(shared, path)
	ObjectTemplates:addTemplate(shared:new {}, base .. name .. ".iff")
end
