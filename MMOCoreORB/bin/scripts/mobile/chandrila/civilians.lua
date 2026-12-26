-- Local appearances only. Shared townspeople and Nature Authority rangers retain their own options.
local speakers = {sovel = true, ilo = true, visitor = true, dena = true, cala = true, tem = true,
	keeper = true, apprentice = true, len = true, miri = true}
local hearing = {meda = true, bessa = true, jann = true, nim = true, leth = true, viro = true,
	della = true, talla = true, kesh = true, oran = true}

local function resident(key, name, look, scale)
	local options = INVULNERABLE
	if speakers[key] or hearing[key] then options = options + CONVERSABLE end
	if key == "sovel" or key == "meda" then options = options + INTERESTING end
	CreatureTemplates:addCreatureTemplate(commoner:new {
		objectName = "", customName = name, randomNameType = NAME_TAG, randomNameTag = false,
		socialGroup = "", faction = "", pvpBitmask = NONE, creatureBitmask = NONE,
		optionsBitmask = options, baseXp = 0,
		conversationTemplate = hearing[key] and "chandrila_no_objection" or speakers[key] and "chandrila_outside_boat" or "",
		templates = {"object/mobile/dressed_" .. look .. ".iff"}, scale = scale or 1,
		lootGroups = {}, primaryWeapon = "none", secondaryWeapon = "none",
		primaryAttacks = {}, secondaryAttacks = {}
	}, "chandrila_" .. key)
end

-- Hanna City
resident("talla", "Talla Orro (Retired Purser)", "commoner_old_human_female_02")
resident("kesh", "Kesh Varo (Night Porter)", "commoner_naboo_zabrak_male_01")
resident("oran", "Oran Liss (Growers' Captain)", "commoner_naboo_human_male_03")
resident("della", "Della Orro (Ticket Clerk)", "commoner_naboo_human_female_05")
resident("meda", "Meda Tir (Garden Convener)", "commoner_old_human_female_01")
resident("bessa", "Bessa Rul (Shuttle Pilot)", "commoner_naboo_human_female_08")
resident("jann", "Jann Tovel (Hiring Steward)", "commoner_naboo_twilek_male_02")
resident("nim", "Nim Corra (Theater Student)", "commoner_naboo_zabrak_female_01")
resident("leth", "Leth Aro (Deputy Clerk)", "commoner_naboo_human_female_02")
resident("viro", "Viro Senn (Port Contracts)", "commoner_naboo_human_male_07")
resident("sovel", "Sovel Kett (Model Builder)", "commoner_artisan_sullustan_male_01")
resident("grandfather", "a Chandrilan grandfather", "commoner_old_human_male_01")
resident("spectator", "a young spectator", "commoner_naboo_human_female_04", commoner_child.scale)
resident("tem", "Tem Koda (Debate Coach)", "diplomat_human_male_02")
resident("cala", "Cala Nor (Excursion Skipper)", "commoner_naboo_twilek_female_02")

-- Gladean State Parks
resident("ilo", "Ilo Tann (Park Rescue Volunteer)", "commoner_naboo_human_female_06")
resident("keeper", "Neri Venn (Nursery Keeper)", "commoner_tatooine_rodian_female_03")
resident("visitor", "a park visitor", "commoner_naboo_bothan_male_01")
resident("dena", "Dena Oss (Field Technician)", "brigade_technician_human_female_01")
resident("apprentice", "Kes Daro (Survey Apprentice)", "commoner_naboo_zabrak_male_01")
resident("len", "Len Arvo (Deckhand)", "commoner_naboo_human_male_05")
resident("miri", "Miri Renn (Clinic Medic)", "commoner_naboo_human_female_03")
