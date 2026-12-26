local function crew(key, name, model)
	CreatureTemplates:addCreatureTemplate(commoner:new {
		objectName="", customName=name, randomNameType=NAME_TAG, randomNameTag=false,
		templates={"object/mobile/"..model..".iff"},
		pvpBitmask=NONE, creatureBitmask=NONE, socialGroup="", faction="",
		optionsBitmask=INVULNERABLE + AIENABLED + CONVERSABLE + (key=="lysa" and INTERESTING or 0),
		conversationTemplate="mora_cave_crew",
		baseXp=0, lootGroups={}, primaryWeapon="none", secondaryWeapon="none",
		primaryAttacks={}, secondaryAttacks={}
	}, "mora_cave_"..key)
end

crew("lysa", "Lysa Dren (Ministry Field Naturalist)", "dressed_commoner_naboo_human_female_06")
crew("bren", "Bren Kord (Quarry Rigger)", "dressed_kobola_miner_human_male_01")
