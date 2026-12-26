-- Noncombat cast of the Ministry's Moraband expedition. Keep the old dungeon contacts dormant.
local function staff(key, name, model, base, silent)
	base = base or commoner
	CreatureTemplates:addCreatureTemplate(base:new {
		objectName = "", customName = name, randomNameType = NAME_TAG, randomNameTag = false,
		templates = model and {"object/mobile/dressed_" .. model .. ".iff"} or base.templates,
		customAiMap = (key=="loader" or key=="mouse") and "cityPatrol" or nil,
		pvpBitmask = NONE, creatureBitmask = NONE, socialGroup = "", faction = "",
		optionsBitmask = INVULNERABLE + AIENABLED + (silent and 0 or CONVERSABLE)
			+ ((key=="kess" or key=="ct") and INTERESTING or 0),
		conversationTemplate = silent and "" or "mora_ministry",
		baseXp = 0, lootGroups = {}, primaryWeapon = "none", secondaryWeapon = "none",
		primaryAttacks = {}, secondaryAttacks = {}
	}, "mora_ministry_" .. key)
end

staff("kess", "Kess Varo (Mould Maker)", "kobola_miner_human_female_01")
staff("ct", "CT-212 (Ministry Records)", nil, protocol_droid_3po_silver)
staff("eleth", "Eleth Kor (Director, Imperial Ministry of Archaeology)", "doctor_trainer_human_female_01")
staff("bray", "Bray Terex (Archaeologist)", "commoner_artisan_bith_male_01")
staff("taelan", "Taelan Delar (Route Surveyor)", "kobola_miner_human_male_01")
staff("bex", "Bex Delata (Structural Surveyor)", "combatmedic_trainer_human_male_01")
staff("omor", "Omor Rikan (Epigrapher)", "businessman_human_male_01")
staff("reltha", "Reltha Aiden (Conservator)", "commoner_old_human_female_02")
staff("clerk", "Ministry Stores Clerk", "commoner_naboo_human_female_05")
staff("loader", "Freight Loader", "commoner_naboo_twilek_female_02")
staff("orderly", "Expedition Orderly", "brigade_technician_human_male_01")
staff("tech", "Dust Technician", "commoner_artisan_sullustan_male_01", nil, true)
staff("mouse", "Records Courier", nil, mouse_droid, true)
staff("power", "Freight Power Droid", nil, eg6_power_droid, true)
