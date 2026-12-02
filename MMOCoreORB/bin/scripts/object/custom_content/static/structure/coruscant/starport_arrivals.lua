local base = "object/static/structure/coruscant/"
for _, part in ipairs({"pickup", "pylon", "bench", "sled", "curb", "guide", "seal"}) do
	local path = base .. "shared_starport_arrivals_" .. part .. ".iff"
	local shared = SharedStaticObjectTemplate:new {clientTemplateFileName = path}
	ObjectTemplates:addClientTemplate(shared, path)
	ObjectTemplates:addTemplate(shared:new {}, base .. "starport_arrivals_" .. part .. ".iff")
end
