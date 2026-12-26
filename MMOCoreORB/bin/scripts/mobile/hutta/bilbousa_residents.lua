-- Background roles use stock appearances only. None inherit pirate or slaver combat logic.
local witnesses = {
	clerk = true, rigger = true, scrapper = true, gunner = true, hunter = true,
	spotter = true, debtor = true, oddsman = true, fixer = true
}

local nightShift = {fitter = true, purser = true, loader = true, broker = true}

local bankers = {lender = true, buyer = true}

local function resident(role, skin, walks)
	local dialogue = witnesses[role] and "bilbousa_tin_finch" or nightShift[role] and "bilbousa_third_bell"
		or bankers[role] and "bilbousa_matter_of_interest"
		or role == "fence" and "bilbousa_nothing_to_declare"
		or role == "courier" and "bilbousa_the_price_of_spice"
		or (role == "slicer" or role == "seeker") and "bilbousa_black_list"
		or role == "morru" and "bilbousa_hutt_behind_the_curtain"
		or (role == "bookie" or role == "shill") and "bilbousa_house_always_wins"
		or (role == "hauler" or role == "hutt" or role == "dealer" or role == "raider"
			or role == "thief" or role == "lookout") and "bilbousa_city_stories" or ""
	local options = INVULNERABLE
	if walks then options = options + AIENABLED end
	if dialogue ~= "" then options = options + CONVERSABLE end
	if role == "clerk" or role == "fitter" or role == "debtor" or role == "bookie" or role == "hauler"
		or role == "buyer" or role == "scrapper" or role == "gunner" or role == "courier" then options = options + INTERESTING end
	CreatureTemplates:addCreatureTemplate(commoner:new {
		randomNameType = NAME_TAG, randomNameTag = false,
		templates = {"object/mobile/" .. skin .. ".iff"},
		socialGroup = "", faction = "", pvpBitmask = NONE, creatureBitmask = NONE,
		optionsBitmask = options,
		customAiMap = walks and "cityPatrol" or nil,
		baseXp = 0, lootGroups = {}, conversationTemplate = dialogue,
		primaryWeapon = "none", secondaryWeapon = "none", primaryAttacks = {}, secondaryAttacks = {}
	}, "bilbousa_" .. role)
end

resident("hutt", "borvo")
resident("morru", "borvo")
resident("broker", "borvo")
resident("lender", "borvo")
resident("buyer", "borvo")
resident("captain", "dressed_marooned_pirate_captain_wee_m", true)
resident("pilot", "dressed_marooned_pirate_rod_f", true)
resident("rigger", "dressed_marooned_pirate_engr_sull_m")
resident("raider", "dressed_marooned_pirate_nikto_m")
resident("purser", "dressed_marooned_pirate_first_mate_hum_f")
resident("clerk", "dressed_commoner_tatooine_bith_male_05")
resident("hauler", "dressed_commoner_tatooine_nikto_male_03")
resident("debtor", "dressed_spice_collective_workchief_twk_female_01")
resident("slaver", "dressed_tatooine_trandoshan_slaver", true)
resident("overseer", "dressed_tatooine_slaver", true)
resident("miner", "dressed_spice_collective_miner_human_female_01")
resident("mechanic", "dressed_commoner_artisan_sullustan_male_01", true)
resident("porter", "dressed_spice_collective_miner_human_male_01", true)
resident("driver", "dressed_commoner_tatooine_rodian_female_01")
resident("weaver", "dressed_commoner_naboo_twilek_female_02")
resident("cook", "dressed_commoner_tatooine_ishitib_male_01")
resident("hunter", "dressed_bounty_hunter_zabrak_female_01")
resident("tracker", "dressed_mercenary_strong_tran_m", true)
resident("spotter", "dressed_criminal_slicer_human_female_01")
resident("courier", "dressed_spice_collective_courier_rodian_male_01")
resident("fence", "dressed_criminal_thug_aqualish_male_01")
resident("thief", "dressed_binayre_thief_twk_male_01")
resident("bookie", "dressed_commoner_tatooine_trandoshan_male_02")
resident("shill", "dressed_criminal_thug_bothan_female_01")
resident("scrapper", "dressed_brigade_technician_human_female_01")
resident("lookout", "dressed_gran_thug_male_01")
resident("fixer", "dressed_criminal_slicer_human_male_01")
resident("gunner", "dressed_marooned_pirate_hum_f")
resident("seeker", "dressed_mercenary_destroyer_wee_m")
resident("oddsman", "dressed_commoner_tatooine_devaronian_male_01")
resident("boss", "dressed_tatooine_trandoshan_slavemaster")
resident("fitter", "dressed_commoner_tatooine_sullustan_male_01")
resident("loader", "dressed_commoner_tatooine_nikto_male_07")
resident("dealer", "dressed_criminal_thug_bothan_male_01")
resident("slicer", "dressed_spice_collective_workchief_twk_male_01")
resident("chaser", "dressed_mercenary_elite_hum_f", true)
