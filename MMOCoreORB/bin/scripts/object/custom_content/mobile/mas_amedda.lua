local path = "object/mobile/shared_mas_amedda.iff"
local shared = SharedCreatureObjectTemplate:new { clientTemplateFileName = path }
ObjectTemplates:addClientTemplate(shared, path)
ObjectTemplates:addTemplate(shared:new {}, "object/mobile/mas_amedda.iff")
