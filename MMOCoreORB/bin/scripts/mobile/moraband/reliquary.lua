-- Visiting staff, independent of the Ministry's outdoor survey.
local function visitor(key,name,model)
	local base=model and commoner or cll8_binary_load_lifter
	CreatureTemplates:addCreatureTemplate(base:new {
		objectName="",customName=name,randomNameType=NAME_TAG,randomNameTag=false,
		templates=model and {"object/mobile/dressed_"..model..".iff"} or base.templates,
		socialGroup="",faction="",pvpBitmask=NONE,creatureBitmask=NONE,
		optionsBitmask=INVULNERABLE+AIENABLED+CONVERSABLE+(key=="p4" and 0 or INTERESTING),
		conversationTemplate="mora_reliquary",
		baseXp=0,lootGroups={},primaryWeapon="none",secondaryWeapon="none",
		primaryAttacks={},secondaryAttacks={}
	},"mora_reliq_"..key)
end

visitor("sera","Sera Venn (Ministry Registrar)","commoner_naboo_human_female_08")
visitor("tavi","Tavi Orl (Ferry Engineer)","brigade_technician_human_female_01")
visitor("p4","P4-K (Freight Droid)")
