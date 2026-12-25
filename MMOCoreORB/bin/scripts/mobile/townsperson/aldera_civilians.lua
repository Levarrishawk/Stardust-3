-- Ambient residents have no trainer, vendor, mission or faction behavior.
-- Only reuse the appearance lists. Names and seating belong to the city.
local function resident(role, looks)
	CreatureTemplates:addCreatureTemplate(commoner:new {
		randomNameType = NAME_TAG, randomNameTag = false,
		socialGroup = "", faction = "", pvpBitmask = NONE, creatureBitmask = NONE,
		optionsBitmask = INVULNERABLE, baseXp = 0, conversationTemplate = "",
		templates = looks, lootGroups = {}, primaryWeapon = "none", secondaryWeapon = "none",
		primaryAttacks = {}, secondaryAttacks = {}
	}, "aldera_civilian_" .. role)
end

resident("local", commoner.templates)
resident("elder", commoner_old.templates)
resident("student", commoner_naboo.templates)
resident("grower", farmer.templates)
resident("artisan", artisan.templates)
resident("guest", noble.templates)
resident("performer", entertainer.templates)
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

-- Familiar faces keep the same appearance after a restart.
resident("keeper", {"object/mobile/dressed_brigade_technician_human_female_01.iff"})
resident("envoy", {"object/mobile/dressed_diplomat_human_male_03.iff"})
resident("astronomer", {"object/mobile/dressed_noble_naboo_twilek_female_02.iff"})
resident("mechanic", {"object/mobile/dressed_commoner_artisan_sullustan_male_01.iff"})
resident("rancher", {"object/mobile/dressed_quest_farmer.iff"})
resident("reporter", {"object/mobile/dressed_commoner_naboo_human_female_02.iff"})
resident("critic", {"object/mobile/dressed_noble_rodian_male_01.iff"})
