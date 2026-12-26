-- The three quest givers are existing Stillwater residents. Only the
-- scent run spawns a mobile, with no ambient aggro, drops or pet controls.
CreatureTemplates:addCreatureTemplate(hutta_akk_dog:new {
	customName="Brindle (Convoy Tracker)", randomNameType=NAME_TAG, randomNameTag=false,
	socialGroup="", faction="", pvpBitmask=NONE, creatureBitmask=NONE,
	optionsBitmask=INVULNERABLE + AIENABLED, customAiMap="cityPatrol",
	baseXp=0, lootGroups={}, conversationTemplate="", tamingChance=0,
	meatAmount=0, hideAmount=0, boneAmount=0, controlDeviceTemplate="",
	primaryWeapon="none", secondaryWeapon="none", primaryAttacks={}, secondaryAttacks={}
}, "bilbousa_stillwater_tracker")
