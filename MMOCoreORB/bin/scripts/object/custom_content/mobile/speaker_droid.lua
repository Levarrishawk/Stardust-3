local path = "object/mobile/shared_speaker_droid.iff"
local shared = SharedCreatureObjectTemplate:new { clientTemplateFileName = path }
ObjectTemplates:addClientTemplate(shared, path)
-- Keep the orb's run speed and match the speaker droid's walk animation.
ObjectTemplates:addTemplate(shared:new { speed = {6, 0.875} }, "object/mobile/speaker_droid.iff")
