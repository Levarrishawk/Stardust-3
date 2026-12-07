local path = "object/mobile/shared_crsc_cthon.iff"
local shared = SharedCreatureObjectTemplate:new { clientTemplateFileName = path }
ObjectTemplates:addClientTemplate(shared, path)
ObjectTemplates:addTemplate(shared:new {}, "object/mobile/crsc_cthon.iff")
