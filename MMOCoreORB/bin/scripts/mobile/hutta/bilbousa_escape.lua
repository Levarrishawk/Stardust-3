-- Only the river pilot is permanent. Never move the shared bazaar cast.
local function civilian(role, name, skin, pilot)
	CreatureTemplates:addCreatureTemplate(commoner:new {
		customName = name, randomNameType = NAME_TAG, randomNameTag = false,
		templates = {"object/mobile/" .. skin .. ".iff"},
		socialGroup = "", faction = "", pvpBitmask = NONE, creatureBitmask = NONE,
		optionsBitmask = INVULNERABLE + (pilot and CONVERSABLE or AIENABLED),
		conversationTemplate = pilot and "bilbousa_third_bell" or "",
		baseXp = 0, lootGroups = {},
		primaryWeapon = "none", secondaryWeapon = "none", primaryAttacks = {}, secondaryAttacks = {}
	}, "bilbousa_bell_" .. role)
end

civilian("pilot", "Marda (River Pilot)", "dressed_spice_collective_workchief_twk_female_01", true)
civilian("welder", "Siv (Night Shift Welder)", "dressed_commoner_naboo_twilek_female_02")
civilian("miner", "Bran (Night Shift Miner)", "dressed_spice_collective_miner_human_male_01")

-- Keep the local combat profiles, without an ambient pack, faction or harvest.
local function pursuer(base, role, name)
	CreatureTemplates:addCreatureTemplate(base:new {
		customName = name, randomNameType = NAME_TAG, randomNameTag = false,
		socialGroup = "", faction = "", pvpBitmask = ATTACKABLE, creatureBitmask = NONE,
		optionsBitmask = AIENABLED, baseXp = 0, lootGroups = {},
		meatAmount = 0, boneAmount = 0, hideAmount = 0, tamingChance = 0, controlDeviceTemplate = ""
	}, "bilbousa_bell_" .. role)
end

pursuer(hutta_cartel_enforcer, "handler", "Kavru's slave catcher")
pursuer(hutta_akk_dog, "hound", "a collared akk dog")
