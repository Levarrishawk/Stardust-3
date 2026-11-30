-- Ambient employees inherit appearance only. Their duties are handled by the arcology screenplay.
local staff = commoner:new {
	randomNameType = NAME_TAG, randomNameTag = false, socialGroup = "", faction = "",
	creatureBitmask = NONE, pvpBitmask = NONE, optionsBitmask = INVULNERABLE,
	conversationTemplate = "", baseXp = 0,
}
local function role(id, looks, outfit)
	CreatureTemplates:addCreatureTemplate(staff:new {templates = looks, outfit = outfit}, "compnor_" .. id)
end

role("bureau_staff", {"object/mobile/human_female.iff", "object/mobile/human_male.iff"}, isb_officer.outfit)
role("duty_staff", imperial_officer.templates)
role("security_detail", stormtrooper.templates)
role("technician", {
	"object/mobile/dressed_brigade_technician_human_male_01.iff",
	"object/mobile/dressed_brigade_technician_human_female_01.iff",
})
role("visitor", {
	"object/mobile/dressed_noble_human_female_02.iff", "object/mobile/dressed_noble_human_male_01.iff",
})
role("detainee", {
	"object/mobile/dressed_dathomir_prisoner_01.iff", "object/mobile/dressed_dathomir_prisoner_02.iff",
})
CreatureTemplates:addCreatureTemplate(staff:new {
	templates = {"object/mobile/dressed_businessman_human_male_01.iff", "object/mobile/dressed_noble_human_female_03.iff"},
	customAiMap = "cityPatrol", optionsBitmask = INVULNERABLE + AIENABLED,
}, "compnor_dispatch_courier")
CreatureTemplates:addCreatureTemplate(mouse_droid:new {
	randomNameType = NAME_TAG, randomNameTag = false, faction = "", socialGroup = "",
	pvpBitmask = NONE, creatureBitmask = NONE, conversationTemplate = "",
	customAiMap = "cityPatrol", optionsBitmask = INVULNERABLE + AIENABLED, primaryWeapon = "none", baseXp = 0,
}, "compnor_concourse_droid")
