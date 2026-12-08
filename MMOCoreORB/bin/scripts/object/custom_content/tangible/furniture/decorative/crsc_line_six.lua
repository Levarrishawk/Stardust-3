-- Line Six carriage miniature and emergency signal.
do
    local shared = SharedTangibleObjectTemplate:new { clientTemplateFileName = "object/tangible/furniture/decorative/shared_crsc_line_six_model.iff" }
    ObjectTemplates:addClientTemplate(shared, shared.clientTemplateFileName)
    ObjectTemplates:addTemplate(shared:new {}, "object/tangible/furniture/decorative/crsc_line_six_model.iff")
end
do
    local shared = SharedTangibleObjectTemplate:new { clientTemplateFileName = "object/tangible/furniture/decorative/shared_crsc_line_six_beacon.iff" }
    ObjectTemplates:addClientTemplate(shared, shared.clientTemplateFileName)
    ObjectTemplates:addTemplate(shared:new {}, "object/tangible/furniture/decorative/crsc_line_six_beacon.iff")
end
