local path = "object/mobile/shared_elan_sel_sabagno.iff"
local shared = SharedCreatureObjectTemplate:new { clientTemplateFileName = path }
ObjectTemplates:addClientTemplate(shared, path)
ObjectTemplates:addTemplate(shared:new {}, "object/mobile/elan_sel_sabagno.iff")
