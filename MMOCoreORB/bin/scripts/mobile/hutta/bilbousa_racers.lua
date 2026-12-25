-- Niri owns the red skiff. The other five contacts keep their street-life roles.
CreatureTemplates:addCreatureTemplate(commoner:new {
	customName = "Niri Palk (Red Skiff Pilot)", randomNameType = NAME_TAG, randomNameTag = false,
	templates = {"object/mobile/dressed_commoner_tatooine_rodian_female_01.iff"},
	socialGroup = "", faction = "", pvpBitmask = NONE, creatureBitmask = NONE,
	optionsBitmask = INVULNERABLE + CONVERSABLE, conversationTemplate = "bilbousa_house_always_wins",
	baseXp = 0, lootGroups = {}, primaryWeapon = "none", secondaryWeapon = "none",
	primaryAttacks = {}, secondaryAttacks = {}
}, "bilbousa_niri")

-- No ambient hostility, faction assistance, pack calls or farmable drops.
-- Only the screenplay gives these gunners a target.
CreatureTemplates:addCreatureTemplate(hutta_pirate:new {
	customName = "an after-hours gunner", randomNameType = NAME_TAG, randomNameTag = false,
	socialGroup = "", faction = "", pvpBitmask = ATTACKABLE, creatureBitmask = NONE,
	optionsBitmask = AIENABLED, baseXp = 0, lootGroups = {},
	primaryWeapon = "ranged_weapons", secondaryWeapon = "none",
	primaryAttacks = {}, secondaryAttacks = {}, damageMin = 45, damageMax = 65
}, "bilbousa_track_gunner")
