-- Shrine in the Depths. The seal also serves as a personal keepsake.
do
    local shared = SharedTangibleObjectTemplate:new { clientTemplateFileName = "object/tangible/furniture/decorative/shared_crsc_shrine_depths_holocron.iff" }
    ObjectTemplates:addClientTemplate(shared, shared.clientTemplateFileName)
    ObjectTemplates:addTemplate(shared:new {}, "object/tangible/furniture/decorative/crsc_shrine_depths_holocron.iff")
end
do
    local shared = SharedTangibleObjectTemplate:new { clientTemplateFileName = "object/tangible/furniture/decorative/shared_crsc_shrine_depths_rubbing.iff" }
    ObjectTemplates:addClientTemplate(shared, shared.clientTemplateFileName)
    ObjectTemplates:addTemplate(shared:new {}, "object/tangible/furniture/decorative/crsc_shrine_depths_rubbing.iff")
end
