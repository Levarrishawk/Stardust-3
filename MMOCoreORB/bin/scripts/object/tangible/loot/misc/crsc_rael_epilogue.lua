-- The gallery equipment stays in the shop. Osa's two copies are placeable gifts.
for _,part in ipairs({"bell","tray","wind","key"}) do
	local path="object/static/item/shared_crsc_rael_"..part..".iff"
	local shared=SharedStaticObjectTemplate:new {clientTemplateFileName=path}
	ObjectTemplates:addClientTemplate(shared,path)
	ObjectTemplates:addTemplate(shared:new {},"object/static/item/crsc_rael_"..part..".iff")
end
for _,part in ipairs({"first","answer"}) do
	local path="object/tangible/loot/misc/shared_crsc_rael_silver_"..part..".iff"
	local shared=SharedTangibleObjectTemplate:new {clientTemplateFileName=path}
	ObjectTemplates:addClientTemplate(shared,path)
	ObjectTemplates:addTemplate(shared:new {noTrade=1,objectMenuComponent="RaelSilverBirdMenu"},"object/tangible/loot/misc/crsc_rael_silver_"..part..".iff")
end