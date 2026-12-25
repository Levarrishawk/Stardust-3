-- The mine's other rooms stay available. None of the defenders can
-- respawn or recruit the wandering cartel population.
local function droid(role, name, model, patrol)
	CreatureTemplates:addCreatureTemplate(commoner:new {
		customName = name, randomNameType = NAME_TAG, randomNameTag = false,
		templates = {"object/mobile/" .. model .. ".iff"}, mobType = MOB_DROID,
		socialGroup = "", faction = "", pvpBitmask = NONE, creatureBitmask = NONE,
		optionsBitmask = INVULNERABLE + (patrol and AIENABLED or CONVERSABLE),
		conversationTemplate = patrol and "" or "bilbousa_hutt_behind_the_curtain",
		customAiMap = patrol and "cityPatrol" or nil, baseXp = 0, lootGroups = {},
		primaryWeapon = "none", secondaryWeapon = "none", primaryAttacks = {}, secondaryAttacks = {}
	}, "bilbousa_suns_" .. role)
end
droid("loader", "Seven Suns (Tagged Freight Loader)", "cll8_binary_load_lifter", true)
droid("receiver", "M-77 (Receiving Officer)", "3po_protocol_droid", false)

local function defender(role, name, model, level, health, damage, armor, machine)
	CreatureTemplates:addCreatureTemplate(hutta_pirate_captain:new {
		customName = name, randomNameType = NAME_TAG, randomNameTag = false,
		templates = {"object/mobile/" .. model .. ".iff"}, mobType = machine and MOB_DROID or MOB_NPC,
		level = level, baseHAM = health, baseHAMmax = health + 1500, armor = armor,
		chanceHit = 0.45, damageMin = damage, damageMax = damage + 70,
		socialGroup = "", faction = "", pvpBitmask = ATTACKABLE, creatureBitmask = NONE,
		optionsBitmask = AIENABLED, baseXp = 0, lootGroups = {},
		primaryWeapon = machine and "droid_probot_ranged" or "pirate_weapons_heavy",
		primaryAttacks = machine and {} or hutta_pirate_captain.primaryAttacks
	}, "bilbousa_suns_" .. role)
end
defender("drazk", "Captain Drazk", "dressed_mercenary_destroyer_wee_m", 75, 38000, 520, 1)
defender("enforcer", "a Seven Suns enforcer", "dressed_mercenary_elite_nikto_m", 46, 10500, 295, 0)
defender("sentry", "a Seven Suns sentry", "probot", 45, 9300, 290, 0, true)
defender("overseer", "The Overseer", "super_battle_droid", 82, 52000, 640, 1, true)
defender("marksman", "Black List marksman", "dressed_mercenary_elite_rod_m", 66, 17600, 475, 0)
defender("assault", "Black List assault specialist", "dressed_mercenary_destroyer_hum_f", 69, 20500, 415, 1)
defender("tracker", "Black List tracker", "dressed_mercenary_elite_hum_f", 60, 17000, 390, 0)
defender("kharvek", "Kharvek (Morru's Hand)", "dressed_mercenary_destroyer_hum_m", 90, 62000, 720, 1)
