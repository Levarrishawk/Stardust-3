-- Eri has her original arrivals appearance at the outside turn of belt 01.
CreatureTemplates:addCreatureTemplate(commoner:new {
	objectName="", customName="Eri (Baggage Porter)", randomNameType=NAME_TAG, randomNameTag=false,
	templates={"object/mobile/dressed_commoner_naboo_twilek_female_02.iff"},
	pvpBitmask=NONE, creatureBitmask=NONE, socialGroup="", faction="",
	optionsBitmask=INVULNERABLE + AIENABLED + CONVERSABLE + INTERESTING,
	conversationTemplate="crsc_rael_going",
	baseXp=0, lootGroups={}, primaryWeapon="none", secondaryWeapon="none",
	primaryAttacks={}, secondaryAttacks={}
}, "crsc_rael_last_bid_eri")