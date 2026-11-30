local civilian = commoner:new {
	randomNameType = NAME_TAG, randomNameTag = false, mobType = MOB_NPC,
	socialGroup = "", faction = "", pvpBitmask = NONE, creatureBitmask = NONE,
	optionsBitmask = INVULNERABLE, conversationTemplate = "",
}

CreatureTemplates:addCreatureTemplate(civilian:new {
	customName = "Imperial Senator", templates = noble.templates,
	optionsBitmask = INVULNERABLE + CONVERSABLE,
	conversationTemplate = "senateGroundsDelegate",
}, "imperial_senate_grounds_senator")

local aide = civilian:new {
	customName = "Delegation Aide",
	templates = {"object/mobile/dressed_commoner_naboo_twilek_female_02.iff",
		"object/mobile/dressed_noble_human_male_02.iff", "object/mobile/dressed_noble_bothan_female_01.iff"},
}
CreatureTemplates:addCreatureTemplate(aide, "imperial_senate_grounds_staff")
CreatureTemplates:addCreatureTemplate(aide:new {
	customName = "Senate Registry Clerk", optionsBitmask = INVULNERABLE + CONVERSABLE,
	conversationTemplate = "senateGroundsRegistry",
}, "imperial_senate_grounds_clerk")

CreatureTemplates:addCreatureTemplate(civilian:new {
	customName = "Senate Visitor",
}, "imperial_senate_grounds_visitor")

local officer = isb_officer:new {
	socialGroup = "", faction = "", lootGroups = {}, baseXp = 0,
	randomNameType = NAME_TAG, randomNameTag = false,
	customName = "Imperial Senate Security", templates = isb_officer.templates, outfit = "imperial_senate_security",
}
CreatureTemplates:addCreatureTemplate(officer, "imperial_senate_grounds_security")
CreatureTemplates:addCreatureTemplate(officer:new {
	customName = "Senate Security (Document Control)", optionsBitmask = AIENABLED + CONVERSABLE,
	conversationTemplate = "senateGroundsScreening",
}, "imperial_senate_grounds_document_officer")

-- Concourse senators keep their own dress and identity between sittings.
local function concourseSenator(key, name, appearance)
	CreatureTemplates:addCreatureTemplate(civilian:new {
		customName = name, templates = {"object/mobile/" .. appearance .. ".iff"},
	}, "senate_concourse_" .. key)
end

concourseSenator("pamlo", "Senator Tynnra Pamlo (Taris)", "dressed_noble_human_female_02")
concourseSenator("breemu", "Senator Bana Breemu (Humbarine)", "dressed_noble_human_female_04")
concourseSenator("greyshade", "Senator Simon Greyshade (Vorzyd V)", "dressed_noble_human_male_04")
concourseSenator("marroi", "Senator Lud Marroi (Cerberon)", "dressed_noble_human_male_02")
