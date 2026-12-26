-- Keep these separate from the wild population, especially the hunt and harvest tables.
CreatureTemplates:addCreatureTemplate(nerf:new {
	customName = "Mallow (Berren's Elder Nerf)", socialGroup = "", pvpBitmask = NONE,
	optionsBitmask = INVULNERABLE + AIENABLED, creatureBitmask = NONE,
	baseXp = 0, meatAmount = 0, hideAmount = 0, boneAmount = 0
}, "aldera_trail_nerf")

CreatureTemplates:addCreatureTemplate(vorn_tiger:new {
	customName = "a prowling vorn tiger", socialGroup = "", pvpBitmask = ATTACKABLE,
	creatureBitmask = NONE, baseXp = 0, meatAmount = 0, hideAmount = 0, boneAmount = 0
}, "aldera_trail_tiger")

CreatureTemplates:addCreatureTemplate(thranta:new {
	customName = "a nesting thranta", socialGroup = "", pvpBitmask = NONE,
	optionsBitmask = INVULNERABLE, creatureBitmask = NONE,
	baseXp = 0, meatAmount = 0, hideAmount = 0, boneAmount = 0
}, "aldera_nesting_thranta")

CreatureTemplates:addCreatureTemplate(great_thranta:new {
	customName = "an injured great thranta", socialGroup = "", pvpBitmask = NONE,
	optionsBitmask = INVULNERABLE + AIENABLED, creatureBitmask = NONE,
	baseXp = 0, meatAmount = 0, hideAmount = 0, boneAmount = 0
}, "aldera_wind_injured")

CreatureTemplates:addCreatureTemplate(great_thranta:new {
	customName = "a circling great thranta", socialGroup = "", pvpBitmask = NONE,
	optionsBitmask = INVULNERABLE, creatureBitmask = NONE,
	baseXp = 0, meatAmount = 0, hideAmount = 0, boneAmount = 0
}, "aldera_wind_herd")

CreatureTemplates:addCreatureTemplate(Creature:new {
	mobType = MOB_NPC, armor = 0, resists = {15,15,15,15,15,15,15,-1,-1},
	meatAmount = 0, hideAmount = 0, boneAmount = 0, milk = 0, tamingChance = 0, ferocity = 0, diet = HERBIVORE,
	conversationTemplate = "",
	customName = "a thranta poacher", randomNameType = NAME_TAG, randomNameTag = false,
	templates = {"object/mobile/dressed_bounty_hunter_zabrak_female_01.iff", "object/mobile/dressed_quest_farmer.iff"},
	socialGroup = "", faction = "", pvpBitmask = ATTACKABLE, optionsBitmask = AIENABLED, creatureBitmask = NONE,
	level = 36, baseHAM = 6400, baseHAMmax = 7000, damageMin = 220, damageMax = 280, chanceHit = 0.43,
	baseXp = 0, lootGroups = {}, primaryWeapon = "pirate_weapons_heavy", secondaryWeapon = "unarmed",
	primaryAttacks = {}, secondaryAttacks = {}
}, "aldera_wind_poacher")
