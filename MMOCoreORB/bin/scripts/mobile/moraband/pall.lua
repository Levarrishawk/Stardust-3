-- The copyist keeps his existing post. Ilin speaks on the survey channel.
local function staff(key,name,base,model)
	CreatureTemplates:addCreatureTemplate(base:new {
		objectName="",customName=name,randomNameType=NAME_TAG,randomNameTag=false,
		templates={"object/mobile/"..model..".iff"},
		socialGroup="",faction="",pvpBitmask=NONE,creatureBitmask=NONE,
		optionsBitmask=INVULNERABLE+AIENABLED+CONVERSABLE+INTERESTING,
		conversationTemplate="mora_pall",baseXp=0,lootGroups={},
		primaryWeapon="none",secondaryWeapon="none",primaryAttacks={},secondaryAttacks={}
	},"mora_pall_"..key)
end

staff("dessa","Dessa Marrin (Architectural Modeller)",commoner,"dressed_commoner_naboo_human_female_05")
staff("pat","P4-T 'Pat' (Survey Crawler)",helper_r2_unit,"r2")
