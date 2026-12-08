-- Window Court evacuation souvenir.
do
    local shared = SharedTangibleObjectTemplate:new { clientTemplateFileName = "object/tangible/furniture/decorative/shared_crsc_window_court_dish.iff" }
    ObjectTemplates:addClientTemplate(shared, shared.clientTemplateFileName)
    ObjectTemplates:addTemplate(shared:new {}, "object/tangible/furniture/decorative/crsc_window_court_dish.iff")
end
