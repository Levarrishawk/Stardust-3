local path = "object/tangible/wearables/jacket/shared_isb_sup_01.iff"
local shared = SharedTangibleObjectTemplate:new { clientTemplateFileName = path }
ObjectTemplates:addClientTemplate(shared, path)
local tunic = object_tangible_wearables_jacket_jacket_s03:new { clientTemplateFileName = path }
ObjectTemplates:addTemplate(tunic, "object/tangible/wearables/jacket/isb_sup_01.iff")
