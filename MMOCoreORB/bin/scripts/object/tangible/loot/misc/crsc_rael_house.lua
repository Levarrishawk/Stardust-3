-- A reassigned claim case and the original answering bird. Neither can be traded.
ObjectTemplates:addTemplate(object_tangible_loot_misc_shared_briefcase_s01:new {
	noTrade = 1
}, "object/tangible/loot/misc/crsc_rael_toolcase.iff")

local shared = SharedTangibleObjectTemplate:new {
	clientTemplateFileName = "object/tangible/loot/misc/shared_crsc_rael_mate.iff"
}
ObjectTemplates:addClientTemplate(shared, shared.clientTemplateFileName)
ObjectTemplates:addTemplate(shared:new {noTrade = 1}, "object/tangible/loot/misc/crsc_rael_mate.iff")
