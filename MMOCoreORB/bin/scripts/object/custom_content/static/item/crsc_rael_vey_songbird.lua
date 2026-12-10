local shared = SharedStaticObjectTemplate:new {
	clientTemplateFileName = "object/static/item/shared_crsc_rael_vey_songbird.iff"
}
ObjectTemplates:addClientTemplate(shared, shared.clientTemplateFileName)
ObjectTemplates:addTemplate(shared:new {}, "object/static/item/crsc_rael_vey_songbird.iff")
