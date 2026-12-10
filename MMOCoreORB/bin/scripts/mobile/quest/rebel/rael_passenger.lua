-- Same apprentice as the gallery, with a separate conversation at the inspection gate.
CreatureTemplates:addCreatureTemplate(commoner:new {
	objectName="", customName="Kleya Marki", randomNameType=NAME_TAG, randomNameTag=false,
	scale=0.83, templates={"object/mobile/dressed_commoner_naboo_human_female_02.iff"},
	socialGroup="", faction="", pvpBitmask=NONE, creatureBitmask=NONE,
	optionsBitmask=INVULNERABLE + AIENABLED + CONVERSABLE + INTERESTING,
	conversationTemplate="crsc_rael_passenger", baseXp=0, lootGroups={},
	primaryWeapon="none", secondaryWeapon="none", primaryAttacks={}, secondaryAttacks={}
}, "crsc_rael_gate_kleya")