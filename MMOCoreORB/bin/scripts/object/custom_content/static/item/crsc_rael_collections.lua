local function fixture(key)
	local path = "object/static/item/shared_crsc_rael_"..key..".iff"
	local shared = SharedStaticObjectTemplate:new {clientTemplateFileName=path}
	ObjectTemplates:addClientTemplate(shared,path)
	ObjectTemplates:addTemplate(shared:new {}, "object/static/item/crsc_rael_"..key..".iff")
end
fixture("service_lift")
fixture("collection_cage")
