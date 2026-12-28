local function staff(key,name,base,model)
	CreatureTemplates:addCreatureTemplate(base:new {
		objectName="",customName=name,randomNameType=NAME_TAG,randomNameTag=false,
		templates={"object/mobile/"..model..".iff"},
		socialGroup="",faction="",pvpBitmask=NONE,creatureBitmask=NONE,
		optionsBitmask=INVULNERABLE+AIENABLED+CONVERSABLE+INTERESTING,
		conversationTemplate="mora_bane",baseXp=0,lootGroups={},
		primaryWeapon="none",secondaryWeapon="none",primaryAttacks={},secondaryAttacks={}
	},"mora_bane_"..key)
end

staff("orla","Orla Dask (Ministry Copyist)",commoner,"dressed_commoner_naboo_human_female_03")
staff("pecks","PX-6 'Pecks' (Registration Droid)",helper_r2_unit,"r4")
