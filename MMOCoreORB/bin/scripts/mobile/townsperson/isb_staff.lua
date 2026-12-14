-- Duty posts for the ISB campaign. Bureau rank is independent of faction rank.
local function post(key, name, model, outfit)
	CreatureTemplates:addCreatureTemplate(commoner:new {
		objectName = "", customName = name, randomNameType = NAME_TAG, randomNameTag = false,
		templates = {"object/mobile/" .. model .. ".iff"}, outfit = outfit or "",
		socialGroup = "", faction = "", creatureBitmask = NONE, pvpBitmask = NONE,
		optionsBitmask = AIENABLED + INVULNERABLE + CONVERSABLE + INTERESTING,
		conversationTemplate = "isb_missing_hour", baseXp = 0, lootGroups = {},
		primaryWeapon = "none", secondaryWeapon = "none", primaryAttacks = {}, secondaryAttacks = {},
	}, "isb_" .. key)
end

post("partagaz", "Captain Lio Partagaz (ISB Investigations)", "tatooine_npc/hedon_istee", "isb_outfit")
post("meero", "Corporal Dedra Meero (Junior Investigator)", "kaja_orzee", "isb_meero_outfit")
post("customs", "Inspector Vennor (Port Customs)", "dressed_imperial_officer_m_3")
post("tug_pilot", "Nera Dall (Tug Pilot)", "dressed_hiddendagger_pilot_f_01")

post("ralo", "Tebb Ralo (Freight Dispatcher)", "dressed_brigade_technician_human_male_01")
post("vennick", "Mara Vennick (Retired Personnel Administrator)", "dressed_commoner_old_human_female_02")
post("dorrin", "Vesk Dorrin (Records Broker)", "dressed_criminal_thug_bothan_male_01")
post("dask", "Orlan Dask (Retired Engineer)", "dressed_commoner_old_human_male_02")

post("pell", "Neris Pell (Clearing Clerk)", "dressed_commoner_naboo_human_female_02")
post("ossik", "Bram Ossik (Contractor)", "dressed_businessman_human_male_01")
post("var", "Ilyne Var (Civil Archivist)", "dressed_commoner_old_human_female_02")
post("talvik", "Lieutenant Renn Talvik (ISB Records)", "bestine_museum_owner", "isb_talvik_outfit")

post("ordis", "Supervisor Jalen Ordis (ISB Operations)", "bestine_museum_owner", "isb_registry_outfit")
post("marr", "Archivist Helda Marr (Dependent Benefits)", "dressed_commoner_old_human_female_01")

post("beli", "Beli Tor (Jubilee Room)", "dressed_commoner_naboo_human_female_04")
post("croupier", "Darin Esk (Private Tables)", "dressed_noble_human_male_02")
post("venn", "Sira Venn (Financier)", "dressed_noble_human_female_02")

-- Spawned only on accessing the Receiver's protected file.
CreatureTemplates:addCreatureTemplate(ragtag_thug:new {
	objectName = "", customName = "Copper Jacks Collector", randomNameType = NAME_TAG, randomNameTag = false,
	socialGroup = "crsc_copper_jacks", faction = "", creatureBitmask = NONE,
	pvpBitmask = ATTACKABLE + AGGRESSIVE + ENEMY, optionsBitmask = AIENABLED,
	aggroRadius = 12, conversationTemplate = "", lootGroups = {}, baseXp = 0,
}, "isb_jacks_collector")

post("vaul", "Major Cerys Vaul (ISB Internal Affairs)", "tatooine_npc/brea_tonnika", "isb_outfit")
post("neris", "Lieutenant Neris (Naval Intelligence)", "dressed_imperial_officer_m_6")
post("yularen", "Colonel Wullf Yularen (Imperial Security Bureau)", "bestine_museum_owner", "isb_yularen_outfit")

-- Annex 3, Talus. These posts have no faction standing or repeatable loot.
post("lerr", "Sergeant Jessa Lerr (Former Republic Judicial)", "dressed_corsec_officer_human_female_01")
post("otta", "Otta Kel (Quarters Registrar)", "dressed_commoner_old_human_female_02")
post("vale", "Edrin Vale (Administrator)", "dressed_commoner_old_human_male_02")
post("senn", "Lieutenant Senn (ISB Transfer Officer)", "bestine_museum_owner", "isb_senn_outfit")
post("fitter", "A displaced mill fitter", "dressed_brigade_technician_human_male_01")
post("mother", "A waiting parent", "dressed_commoner_naboo_human_female_02")
post("steward", "A night steward", "dressed_businessman_human_male_01")
post("porter", "An annex porter", "dressed_commoner_old_human_male_02")

local function detail(base, key, name, ham, model)
	CreatureTemplates:addCreatureTemplate(base:new {
		objectName = "", customName = name, randomNameType = NAME_TAG, randomNameTag = false,
		socialGroup = "", faction = "", creatureBitmask = NONE, optionsBitmask = AIENABLED,
		pvpBitmask = ATTACKABLE + AGGRESSIVE + ENEMY, aggroRadius = 12,
		templates = model and {"object/mobile/" .. model .. ".iff"} or base.templates,
		level = 35, baseHAM = ham, baseHAMmax = ham + 500, armor = 0,
		chanceHit = 0.35, damageMin = 185, damageMax = 245,
		baseXp = 0, lootGroups = {}, conversationTemplate = "",
	}, "isb_" .. key)
end
detail(union_sentry_droid, "annex_sentry", "Civil Supply Security Droid (Obsolete)", 4600)
detail(rogue_corsec_trooper, "judicial_guard", "Former Republic Judicial Guard", 3950)
detail(ragtag_thug, "brask", "Noll Brask (Cutters Underboss)", 6200, "dressed_criminal_thug_human_male_02")
detail(ragtag_thug, "cutter", "Cutters Runner", 3300, "dressed_criminal_thug_human_female_01")

-- The Old Republic. Coronet's former naval officers now hold civilian posts.
post("leth", "Tovan Leth (Retired Paymaster)", "dressed_commoner_old_human_male_01")
post("rys", "Niala Rys (Passenger Relief)", "dressed_commoner_old_human_female_01")
post("correll", "Commander Davin Correll (Retired)", "dressed_noble_human_male_03")

-- Obsolete Equipment. Tarnis staff and the two on-demand watches.
post("vossek", "Rella Vossek (Coil Winder)", "dressed_brigade_technician_human_female_01")
post("sill", "Arvo Sill (Tarnis Accounts)", "dressed_commoner_old_human_male_02")
detail(union_sentry_droid, "works_sentry", "Tarnis Industrial Security Droid", 5100)
detail(rogue_corsec_trooper, "works_guard", "Tarnis Company Guard", 4400, "dressed_corsec_officer_human_male_01")
detail(ragtag_thug, "works_hire", "Contract Mercenary", 4900, "dressed_criminal_thug_bothan_male_01")
detail(ragtag_thug, "works_loyalist", "Separatist Holdout", 5400, "dressed_trade_federation_loyalist")

-- The Other Six. The release index lists the last posts they held at LiMerge.
post("kehl", "Eli Kehl (Grid Control)", "dressed_brigade_technician_human_male_01")
post("sey", "Anren Sey (Thermal Plant)", "dressed_commoner_old_human_female_02")
post("nall", "Rul Nall (Power Routing)", "dressed_commoner_naboo_bothan_male_01")
post("dena", "Pava Dena (Containment)", "dressed_commoner_naboo_zabrak_female_01")
post("isk", "Vika Isk (Load Balancing)", "dressed_commoner_naboo_human_female_05")
post("voss", "Teral Voss (Chief Systems Engineer)", "dressed_commoner_old_human_male_01")

-- Matters of State. Committee staff work in the annex, outside the sitting chamber.
post("tevan", "Mira Tevan (ISB Accounts)", "dressed_imperial_officer_f")
post("dray", "Pellin Dray (Committee Clerk)", "dressed_businessman_human_male_01")
post("vane", "Ossa Vane (Committee Bursar)", "dressed_commoner_old_human_female_01")
post("sennor", "Adjutant Sennor (Directorate Registry)", "bestine_museum_owner", "isb_registry_outfit")

-- The Honorable Senator. Public staff remain on duty between sittings.
post("usher", "Nell Oris (Gallery Usher)", "dressed_commoner_old_human_female_02")
post("renn", "Eda Renn (Legislative Aide to Senator Veylor)", "dressed_commoner_naboo_human_female_05")
post("bel", "Tor Bel (Committee Secretary)", "dressed_businessman_human_male_01")

-- The Senator's Household. Guests are present between performances as well.
post("fen", "Lysa Fen (Household Clerk)", "dressed_commoner_naboo_human_female_04")
post("avel", "Soren Avel (Reception Secretary)", "dressed_businessman_human_male_01")
post("ithra", "Ithra Dane (Shipowner)", "dressed_noble_human_female_02")
post("carran", "Rel Carran (Foundry Delegate)", "dressed_noble_human_male_02")
post("dorr", "Meral Dorr (Veylor's Steward)", "dressed_commoner_old_human_female_01")
post("sorel", "Jan Sorel (Settlements)", "dressed_commoner_old_human_male_02")

-- The Man Upstairs. The Arcology shift seats Kest at the existing desk.
post("kest", "Deputy Director Aldren Kest", "bestine_museum_owner", "isb_kest_outfit")

-- Administrative Leave. The provost receives the warrant at the checkpoint.
post("provost", "Ensign Vell (Naval Provost)", "dressed_imperial_officer_m_5")
post("presiding", "ISB Director", "bestine_museum_owner", "isb_director_outfit")
