-- Only the individual story roles have dialogue. Shared extras stay ambient.
local givers = {
	pilgrim = true, holographer = true, handler = true,
	rancher = true, astronomer = true, critic = true, keeper = true, reporter = true, mechanic = true, envoy = true
}
local speakers = {
	visitor = true, regular = true, child = true,
	understudy = true, stylist = true, subscriber = true, musician = true, director = true, lead = true,
	painter = true, historian = true, archivist = true, driver = true, registrar = true, coldstore = true,
	recorder = true, labtech = true, injured = true, labdroid = true,
	delegate = true, orchardist = true, hill = true, attache = true, secretary = true
}

local function resident(role, looks)
	local options = INVULNERABLE
	local speaks = givers[role] or speakers[role]
	if speaks then options = options + CONVERSABLE end
	if givers[role] then options = options + INTERESTING end
	CreatureTemplates:addCreatureTemplate(commoner:new {
		randomNameType = NAME_TAG, randomNameTag = false,
		socialGroup = "", faction = "", pvpBitmask = NONE, creatureBitmask = NONE,
		optionsBitmask = options, baseXp = 0, conversationTemplate = speaks and "aldera_stories" or "",
		templates = looks, lootGroups = {}, primaryWeapon = "none", secondaryWeapon = "none",
		primaryAttacks = {}, secondaryAttacks = {}
	}, "aldera_civilian_" .. role)
end

resident("pilgrim", {"object/mobile/dressed_commoner_old_human_female_01.iff"})
resident("holographer", {"object/mobile/dressed_commoner_naboo_human_male_06.iff"})
resident("visitor", {"object/mobile/dressed_commoner_naboo_human_female_05.iff"})
resident("regular", {"object/mobile/dressed_commoner_old_human_male_02.iff"})
resident("handler", {"object/mobile/dressed_bounty_hunter_zabrak_female_01.iff"})
resident("child", {"object/mobile/dressed_quest_farmer_child.iff"})
resident("pale_figure", {"object/mobile/dressed_commoner_old_human_female_02.iff"})

resident("local", commoner.templates)
resident("elder", commoner_old.templates)
resident("student", commoner_naboo.templates)
resident("grower", farmer.templates)
resident("artisan", artisan.templates)
resident("guest", noble.templates)
resident("performer", entertainer.templates)
resident("understudy", entertainer.templates)
resident("stylist", entertainer.templates)
resident("subscriber", noble.templates)
resident("musician", entertainer.templates)
resident("director", businessman.templates)
resident("lead", noble.templates)
resident("clerk", businessman.templates)
resident("technician", commoner_technician.templates)
resident("nurse", {
	"object/mobile/dressed_combatmedic_trainer_human_female_01.iff",
	"object/mobile/dressed_combatmedic_trainer_human_male_01.iff",
	"object/mobile/dressed_combatmedic_trainer_rodian_male_01.iff"
})
resident("doctor", {
	"object/mobile/dressed_doctor_trainer_human_female_01.iff",
	"object/mobile/dressed_doctor_trainer_moncal_male_01.iff"
})

resident("painter", {"object/mobile/dressed_commoner_naboo_human_female_05.iff"})
resident("historian", commoner_old.templates)
resident("archivist", {"object/mobile/dressed_commoner_naboo_human_female_03.iff"})
resident("driver", {"object/mobile/dressed_commoner_naboo_human_male_06.iff"})
resident("registrar", businessman.templates)
resident("coldstore", artisan.templates)
resident("recorder", businessman.templates)
resident("labtech", artisan.templates)
resident("injured", commoner_technician.templates)
resident("delegate", {"object/mobile/dressed_diplomat_human_male_02.iff"})
resident("orchardist", {"object/mobile/dressed_commoner_naboo_zabrak_female_01.iff"})
resident("hill", {"object/mobile/dressed_commoner_naboo_zabrak_male_02.iff"})
resident("attache", {"object/mobile/dressed_diplomat_human_female_01.iff"})
resident("secretary", businessman.templates)
resident("labdroid", {"object/mobile/3po_protocol_droid_silver.iff"})

-- Familiar faces keep the same appearance after a restart.
resident("keeper", {"object/mobile/dressed_brigade_technician_human_female_01.iff"})
resident("envoy", {"object/mobile/dressed_diplomat_human_male_03.iff"})
resident("astronomer", {"object/mobile/dressed_noble_naboo_twilek_female_02.iff"})
resident("mechanic", {"object/mobile/dressed_commoner_artisan_sullustan_male_01.iff"})
resident("rancher", {"object/mobile/dressed_quest_farmer.iff"})
resident("reporter", {"object/mobile/dressed_commoner_naboo_human_female_02.iff"})
resident("critic", {"object/mobile/dressed_noble_rodian_male_01.iff"})
