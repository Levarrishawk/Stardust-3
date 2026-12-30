local path = "object/mobile/shared_speaker_droid.iff"
local shared = SharedCreatureObjectTemplate:new { clientTemplateFileName = path }
ObjectTemplates:addClientTemplate(shared, path)
ObjectTemplates:addTemplate(shared:new {}, "object/mobile/speaker_droid.iff")
