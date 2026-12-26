local function expedition(key,name,model)
	CreatureTemplates:addCreatureTemplate(commoner:new {
		objectName="",customName=name,randomNameType=NAME_TAG,randomNameTag=false,
		templates={"object/mobile/dressed_"..model..".iff"},
		socialGroup="",faction="",pvpBitmask=NONE,creatureBitmask=NONE,
		optionsBitmask=INVULNERABLE+AIENABLED+CONVERSABLE+INTERESTING,
		conversationTemplate="mora_xoxaan",
		baseXp=0,lootGroups={},primaryWeapon="none",secondaryWeapon="none",
		primaryAttacks={},secondaryAttacks={}
	},"mora_xoxaan_"..key)
end

expedition("seln","Dr. Niva Seln (Field Physician)","doctor_trainer_human_female_01")
expedition("ves","Ves Ard (Survey Rigger)","commoner_artisan_sullustan_male_01")
