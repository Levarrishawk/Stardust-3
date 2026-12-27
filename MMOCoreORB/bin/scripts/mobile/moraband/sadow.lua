-- Ivo Rusk answers on the expedition channel. Bray Terex stays at the outpost.
local function staff(key,name,base,model)
	CreatureTemplates:addCreatureTemplate(base:new {
		objectName="",customName=name,randomNameType=NAME_TAG,randomNameTag=false,
		templates={"object/mobile/"..model..".iff"},
		socialGroup="",faction="",pvpBitmask=NONE,creatureBitmask=NONE,
		optionsBitmask=INVULNERABLE+AIENABLED+CONVERSABLE+INTERESTING,
		conversationTemplate="mora_sadow",baseXp=0,lootGroups={},
		primaryWeapon="none",secondaryWeapon="none",primaryAttacks={},secondaryAttacks={}
	},"mora_sadow_"..key)
end

staff("vessa","Vessa Tern (Contract Illuminator)",commoner,"dressed_brigade_technician_human_female_01")
staff("pip","P7-F4 'Pip' (Survey Droid)",helper_r2_unit,"r4")
