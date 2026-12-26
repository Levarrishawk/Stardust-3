local function resident(key, name, model, base, silent)
	base = base or commoner
	CreatureTemplates:addCreatureTemplate(base:new {
		objectName = "", customName = name, randomNameType = NAME_TAG, randomNameTag = false,
		templates = model and {"object/mobile/" .. model .. ".iff"} or base.templates,
		pvpBitmask = NONE, creatureBitmask = NONE, socialGroup = "", faction = "",
		optionsBitmask = INVULNERABLE + AIENABLED + (silent and 0 or CONVERSABLE)
			+ (key=="eda" and INTERESTING or 0),
		conversationTemplate = silent and "" or "mora_dreshdae",
		baseXp = 0, lootGroups = {}, primaryWeapon = "none", secondaryWeapon = "none",
		primaryAttacks = {}, secondaryAttacks = {}
	}, "dreshdae_" .. key)
end

resident("eda", "Eda Noll (Water Steward)", "dressed_commoner_naboo_human_female_04")
resident("tovan", "Tovan Varo (Quarry Foreman)", "dressed_commoner_old_human_male_01")
resident("siv", "Siv Drell (The Seventh Cup)", "dressed_commoner_naboo_twilek_female_01")
resident("pell", "Pell Orro (Pump Mechanic)", "dressed_commoner_artisan_sullustan_male_01")
resident("miren", "Miren Sol (Imperial Supply Registrar)", "dressed_doctor_trainer_human_female_01")
resident("jessa", "Jessa Rinn (Freight Runner)", "dressed_commoner_tatooine_rodian_female_02")
resident("ula", "Ula Fen (Retired Cook)", "dressed_commoner_old_human_female_01")
resident("nemi", "Nemi Fen (Radio Operator)", "dressed_commoner_naboo_human_female_07")
resident("dorun", "Dorun Bek (Provisioner)", "ithorian_male")
resident("vossik", "Vossik (Antiquities)", "dressed_commoner_tatooine_devaronian_male_04")
resident("apprentice", "Stonecutting Apprentice", "dressed_kobola_miner_human_male_01")
resident("porter", "Freight Porter", "dressed_commoner_naboo_human_male_03")
resident("power", "Battered Power Droid", nil, eg6_power_droid, true)
resident("house", "Household Service Droid", nil, protocol_droid_3po, true)
-- Temporary walking companion. The public contact in the Cup stays available.
resident("walker", "Ula Fen", "dressed_commoner_old_human_female_01", nil, true)
