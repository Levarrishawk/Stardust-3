-- The camp is shared. Only the two crossing passengers and the raiders
-- belong to an individual attempt.
local function resident(role, label, skin, kind)
	local talk = kind == "contact" or kind == "trade"
	CreatureTemplates:addCreatureTemplate(commoner:new {
		customName=label, randomNameType=NAME_TAG, randomNameTag=false,
		templates={"object/mobile/" .. skin .. ".iff"},
		socialGroup="", faction="", pvpBitmask=NONE, creatureBitmask=NONE,
		optionsBitmask=INVULNERABLE + (talk and CONVERSABLE + INTERESTING or kind == "escort" and AIENABLED or 0),
		conversationTemplate=kind == "trade" and "bilbousa_stillwater_trades" or talk and "bilbousa_third_bell_refuge" or "",
		baseXp=0, lootGroups={}, primaryWeapon="none", secondaryWeapon="none", primaryAttacks={}, secondaryAttacks={}
	}, "bilbousa_refuge_" .. role)
end
resident("tev", "Tev Anlo (Ferry Hand)", "dressed_commoner_naboo_bothan_male_01", "contact")
resident("ola", "Ola Ves (Stillwater Steward)", "dressed_commoner_naboo_twilek_female_02", "contact")
resident("vori", "Vori Deen (Clinic Keeper)", "dressed_doctor_trainer_moncal_female_01", "contact")
resident("renn", "Renno (Night Watch)", "dressed_mercenary_elite_rod_m", "contact")
resident("ida", "Ida Ro (Freight Pilot)", "dressed_spice_collective_workchief_twk_female_01", "contact")
resident("physician", "Dr. Neral (Relief Surgeon)", "dressed_doctor_trainer_human_female_01", "contact")
resident("mechanic", "Mek Lann (Lift Mechanic)", "dressed_spice_collective_miner_human_male_01", "contact")

resident("cook", "Sona (Mess Cook)", "dressed_commoner_naboo_bothan_female_01")
resident("porter", "Dekh (Water Carrier)", "dressed_commoner_naboo_bothan_male_02")
resident("patient", "Tari (Mill Worker)", "dressed_commoner_naboo_human_female_03", "trade")
resident("seam", "Olee (Net Mender)", "dressed_commoner_naboo_human_female_02", "trade")
resident("loader", "Jenno (Deckhand)", "dressed_spice_collective_courier_rodian_male_01")
resident("lookout", "Sav (Reed Watch)", "dressed_mercenary_elite_nikto_m", "trade")
resident("welder", "Siv (Night Shift Welder)", "dressed_commoner_naboo_twilek_female_02", "escort")
resident("miner", "Bran (Night Shift Miner)", "dressed_spice_collective_miner_human_male_01", "escort")
resident("packer", "Teya (Mill Packer)", "dressed_commoner_naboo_human_female_01", "escort")
resident("sorter", "Kas (Ore Sorter)", "dressed_commoner_naboo_bothan_male_02", "escort")

local function raider(role, label, skin, health, damage, level)
	CreatureTemplates:addCreatureTemplate(hutta_pirate_captain:new {
		customName=label, randomNameType=NAME_TAG, randomNameTag=false,
		templates={"object/mobile/" .. skin .. ".iff"},
		level=level, baseHAM=health, baseHAMmax=health+600,
		chanceHit=0.4, damageMin=damage, damageMax=damage+45,
		socialGroup="", faction="", pvpBitmask=ATTACKABLE, creatureBitmask=NONE,
		optionsBitmask=AIENABLED, baseXp=0, lootGroups={}, conversationTemplate=""
	}, "bilbousa_refuge_" .. role)
end
raider("catcher", "a hired slave catcher", "dressed_mercenary_elite_rod_m", 5400, 185, 31)
raider("captain", "Haskel Vorn (Recovery Captain)", "dressed_mercenary_destroyer_hum_m", 13200, 310, 51)
