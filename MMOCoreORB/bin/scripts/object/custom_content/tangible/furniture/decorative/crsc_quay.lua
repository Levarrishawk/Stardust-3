-- Quay lantern and communal still pilot light.
do
    local shared = SharedTangibleObjectTemplate:new { clientTemplateFileName = "object/tangible/furniture/decorative/shared_crsc_quay_lantern.iff" }
    ObjectTemplates:addClientTemplate(shared, shared.clientTemplateFileName)
    ObjectTemplates:addTemplate(shared:new {}, "object/tangible/furniture/decorative/crsc_quay_lantern.iff")
end
do
    local shared = SharedTangibleObjectTemplate:new { clientTemplateFileName = "object/tangible/furniture/decorative/shared_crsc_quay_beacon.iff" }
    ObjectTemplates:addClientTemplate(shared, shared.clientTemplateFileName)
    ObjectTemplates:addTemplate(shared:new {}, "object/tangible/furniture/decorative/crsc_quay_beacon.iff")
end
