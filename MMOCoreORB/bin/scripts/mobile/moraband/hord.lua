-- Only the instructor is in the foyer. The trapped crew answer over the field set.
CreatureTemplates:addCreatureTemplate(commoner:new {
	objectName="",customName="Brek Talo (Fencing Instructor)",randomNameType=NAME_TAG,randomNameTag=false,
	templates={"object/mobile/dressed_brigade_captain_human_male_01.iff"},
	socialGroup="",faction="",pvpBitmask=NONE,creatureBitmask=NONE,
	optionsBitmask=INVULNERABLE+AIENABLED+CONVERSABLE+INTERESTING,
	conversationTemplate="mora_hord",baseXp=0,lootGroups={},
	primaryWeapon="none",secondaryWeapon="none",primaryAttacks={},secondaryAttacks={}
},"mora_hord_brek")
