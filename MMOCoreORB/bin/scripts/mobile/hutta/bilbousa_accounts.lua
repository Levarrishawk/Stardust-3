CreatureTemplates:addCreatureTemplate(commoner:new {
	customName = "Vela Tor (Former Cashier)", randomNameType = NAME_TAG, randomNameTag = false,
	templates = {"object/mobile/dressed_commoner_naboo_human_female_02.iff"},
	socialGroup = "", faction = "", pvpBitmask = NONE, creatureBitmask = NONE,
	optionsBitmask = INVULNERABLE + CONVERSABLE, conversationTemplate = "bilbousa_matter_of_interest",
	baseXp = 0, lootGroups = {}, primaryWeapon = "none", secondaryWeapon = "none",
	primaryAttacks = {}, secondaryAttacks = {}
}, "bilbousa_cashier")

-- A pair is spawned only if the player elects to confront them.
CreatureTemplates:addCreatureTemplate(hutta_cartel_enforcer:new {
	customName = "a contract collector", randomNameType = NAME_TAG, randomNameTag = false,
	socialGroup = "", faction = "", pvpBitmask = ATTACKABLE, creatureBitmask = NONE,
	optionsBitmask = AIENABLED, baseXp = 0, lootGroups = {}
}, "bilbousa_collector")
