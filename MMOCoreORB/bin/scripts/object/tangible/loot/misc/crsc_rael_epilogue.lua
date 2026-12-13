-- The gallery equipment stays in the shop. Osa's two copies are placeable gifts.
for _,part in ipairs({"bell","tray","wind","key"}) do
	local path="object/static/item/shared_crsc_rael_"..part..".iff"
	local shared=SharedStaticObjectTemplate:new {clientTemplateFileName=path}
	ObjectTemplates:addClientTemplate(shared,path)
	ObjectTemplates:addTemplate(shared:new {},"object/static/item/crsc_rael_"..part..".iff")
end

-- Give the five gallery interactions their own identities. The auction cup remains scenery.
for _,part in ipairs({"bell","tray","cup","wind","key"}) do
	local stem="crsc_rael_gallery_"..part..".iff"
	local path="object/tangible/loot/misc/shared_"..stem
	local shared=SharedTangibleObjectTemplate:new {clientTemplateFileName=path}
	ObjectTemplates:addClientTemplate(shared,path)
	local model=part=="cup" and "going_cup" or part
	-- Core3 can use the existing gallery meshes even without the new client TRE.
	ObjectTemplates:addTemplate(shared:new {
		gameObjectType=8211, clientGameObjectType=8211, -- GENERICITEM
		appearanceFilename="appearance/mesh/crsc_rael_"..model..".msh",
		targetable=1, snapToTerrain=0, noTrade=1
	},"object/tangible/loot/misc/"..stem)
end

for _,part in ipairs({"first","answer"}) do
	local path="object/tangible/loot/misc/shared_crsc_rael_silver_"..part..".iff"
	local shared=SharedTangibleObjectTemplate:new {clientTemplateFileName=path}
	ObjectTemplates:addClientTemplate(shared,path)
	ObjectTemplates:addTemplate(shared:new {noTrade=1,objectMenuComponent="RaelSilverBirdMenu"},"object/tangible/loot/misc/crsc_rael_silver_"..part..".iff")
end