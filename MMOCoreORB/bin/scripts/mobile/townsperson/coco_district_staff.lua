local staff = commoner:new {
	randomNameType = NAME_TAG, randomNameTag = false,
	socialGroup = "", faction = "", pvpBitmask = NONE, creatureBitmask = NONE,
	optionsBitmask = INVULNERABLE, conversationTemplate = "",
}

CreatureTemplates:addCreatureTemplate(staff:new {
	templates = {"object/mobile/dressed_noble_human_male_04.iff", "object/mobile/dressed_noble_naboo_twilek_female_02.iff",
		"object/mobile/dressed_noble_naboo_twilek_male_01.iff"},
	indoorConversationHeight = 1.5,
}, "coco_front_of_house")

CreatureTemplates:addCreatureTemplate(staff:new {
	templates = {"object/mobile/dressed_doctor_trainer_moncal_male_01.iff", "object/mobile/dressed_combatmedic_trainer_human_female_01.iff"},
}, "coco_collections_staff")

CreatureTemplates:addCreatureTemplate(staff:new {
	templates = {"object/mobile/dressed_commoner_artisan_sullustan_male_01.iff", "object/mobile/dressed_commoner_artisan_bith_male_01.iff",
		"object/mobile/dressed_commoner_artisan_trandoshan_male_01.iff"},
}, "coco_workshop_staff")

CreatureTemplates:addCreatureTemplate(staff:new {
	templates = {"object/mobile/dressed_noble_naboo_twilek_female_02.iff"},
	customAiMap = "cityPatrol", optionsBitmask = INVULNERABLE + AIENABLED + CONVERSABLE + INTERESTING,
	conversationTemplate = "cocoMuseumTour",
}, "coco_museum_guide")
