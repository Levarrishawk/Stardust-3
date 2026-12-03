local base = "object/static/structure/coruscant/"
local path = base .. "shared_starport_baggage_claim_02.iff"
local shared = SharedStaticObjectTemplate:new {clientTemplateFileName = path}
ObjectTemplates:addClientTemplate(shared, path)
ObjectTemplates:addTemplate(shared:new {}, base .. "starport_baggage_claim_02.iff")
