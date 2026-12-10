local function part(name)
	local path="object/static/item/shared_crsc_rael_orison_"..name..".iff"
	local shared=SharedStaticObjectTemplate:new {clientTemplateFileName=path}
	ObjectTemplates:addClientTemplate(shared,path)
	ObjectTemplates:addTemplate(shared:new {},"object/static/item/crsc_rael_orison_"..name..".iff")
end
for _,name in ipairs({"rack","coat","mask1","mask2","mask3","mask4"}) do part(name) end
