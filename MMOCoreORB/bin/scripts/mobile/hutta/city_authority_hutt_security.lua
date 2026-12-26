city_authority_hutt_security = city_authority_stormtrooper:new {
	objectName = "",
	customName = "Hutt Cartel Security Force",
	randomNameType = NAME_GENERIC,
	randomNameTag = true,
	socialGroup = "jabba",
	faction = "jabba",
	templates = hutt_compound_guard.templates,
	reactionStf = hutt_compound_guard.reactionStf,
	personalityStf = "",
}

CreatureTemplates:addCreatureTemplate(city_authority_hutt_security, "city_authority_hutt_security")
