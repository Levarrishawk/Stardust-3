local shared = SharedStaticObjectTemplate:new {
	clientTemplateFileName = "object/static/structure/coruscant/shared_senate_security_lane.iff",
}
ObjectTemplates:addClientTemplate(shared, shared.clientTemplateFileName)
ObjectTemplates:addTemplate(shared:new {}, "object/static/structure/coruscant/senate_security_lane.iff")

local fence = SharedStaticObjectTemplate:new {
	clientTemplateFileName = "object/static/structure/coruscant/shared_senate_checkpoint_fence.iff",
}
ObjectTemplates:addClientTemplate(fence, fence.clientTemplateFileName)
ObjectTemplates:addTemplate(fence:new {}, "object/static/structure/coruscant/senate_checkpoint_fence.iff")
