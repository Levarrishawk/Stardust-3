-- Replace only the generic medic in the Guild. Keep the other clinics,
-- informants, mission terminals and street patrols available as before.
CreatureTemplates:addCreatureTemplate(commoner:new {
	customName = "Iri Daal (Guild Medic)", randomNameType = NAME_TAG, randomNameTag = false,
	templates = {"object/mobile/dressed_doctor_trainer_human_female_01.iff"},
	socialGroup = "", faction = "", pvpBitmask = NONE, creatureBitmask = NONE,
	optionsBitmask = INVULNERABLE + CONVERSABLE, conversationTemplate = "bilbousa_black_list",
	baseXp = 0, lootGroups = {}, primaryWeapon = "none", secondaryWeapon = "none",
	primaryAttacks = {}, secondaryAttacks = {}
}, "hutta_guild_medic")

-- Use existing weapons and appearances. Only the screenplay assigns
-- defenders. Reinforcements do not call nearby pirates or drop farmable loot.
local function target(role, label, skin, level, health, damage)
	local droid = role == "tracker_droid"
	CreatureTemplates:addCreatureTemplate(hutta_pirate_captain:new {
		customName = label, randomNameType = NAME_TAG, randomNameTag = false,
		templates = {"object/mobile/" .. skin .. ".iff"}, mobType = droid and MOB_DROID or MOB_NPC,
		level = level, baseHAM = health, baseHAMmax = health + 600,
		chanceHit = 0.4, damageMin = damage, damageMax = damage + 55,
		socialGroup = "", faction = "", pvpBitmask = ATTACKABLE, creatureBitmask = NONE,
		optionsBitmask = AIENABLED, baseXp = 0, lootGroups = {},
		primaryWeapon = droid and "droid_probot_ranged" or "pirate_weapons_heavy",
		primaryAttacks = droid and {} or hutta_pirate_captain.primaryAttacks
	}, "bilbousa_list_" .. role)
end
target("drekk", "Drekk Voss", "dressed_mercenary_elite_nikto_m", 38, 9000, 255)
target("syla", "Syla Vennik", "dressed_mercenary_elite_hum_f", 40, 9500, 265)
target("echo", "Syla Vennik", "dressed_mercenary_elite_hum_f", 20, 3100, 150)
target("korr", "Korr Malvek", "dressed_mercenary_destroyer_wee_m", 42, 10400, 280)
target("guard", "a Black List mercenary", "dressed_mercenary_elite_rod_m", 23, 4300, 170)
target("tracker_droid", "a Black List tracker", "probot", 26, 4700, 180)
target("rival", "Ona Vell (Contract Hunter)", "dressed_mercenary_destroyer_hum_f", 50, 12100, 335)
target("varrik", "Varrik Sorn (The Undertaker)", "dressed_mercenary_destroyer_hum_m", 65, 18500, 420)
