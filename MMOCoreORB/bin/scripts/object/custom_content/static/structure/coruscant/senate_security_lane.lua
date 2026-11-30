local shared = SharedStaticObjectTemplate:new {
	clientTemplateFileName = "object/static/structure/coruscant/shared_senate_security_lane.iff",
}
ObjectTemplates:addClientTemplate(shared, shared.clientTemplateFileName)
ObjectTemplates:addTemplate(shared:new {}, "object/static/structure/coruscant/senate_security_lane.iff")
