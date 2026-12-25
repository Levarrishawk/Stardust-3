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
