local staff = commoner:new {
	socialGroup = "", faction = "", pvpBitmask = NONE, creatureBitmask = NONE,
	optionsBitmask = INVULNERABLE, conversationTemplate = "",
	templates = {
		"object/mobile/dressed_noble_human_male_04.iff",
		"object/mobile/dressed_noble_naboo_twilek_female_02.iff",
	},
}
CreatureTemplates:addCreatureTemplate(staff, "dewback_inn_staff")
