-- The fence and Kett remain street-life actors. These five contacts are
-- owned by the quest, and only Vessa carries the offer marker.
local function contact(role, label, skin)
	CreatureTemplates:addCreatureTemplate(commoner:new {
		customName = label, randomNameType = NAME_TAG, randomNameTag = false,
		templates = {"object/mobile/" .. skin .. ".iff"},
		socialGroup = "", faction = "", pvpBitmask = NONE, creatureBitmask = NONE,
		optionsBitmask = INVULNERABLE + CONVERSABLE + (role == "vessa" and INTERESTING or 0),
		conversationTemplate = "bilbousa_nothing_to_declare",
		baseXp = 0, lootGroups = {}, primaryWeapon = "none", secondaryWeapon = "none",
		primaryAttacks = {}, secondaryAttacks = {}
	}, "bilbousa_" .. role)
end

contact("vessa", "Vessa Renn (Independent Smuggler)", "dressed_criminal_smuggler_human_female_01")
contact("pesk", "Pesk (Customs Inspector)", "dressed_corsec_officer_human_male_01")
contact("gambler", "Sola Dree (High Roller)", "dressed_noble_human_female_04")
contact("assessor", "Daro Ven (Customs Assessor)", "dressed_noble_human_male_04")
contact("doss", "Doss Karden (Retired Smuggler)", "dressed_commoner_tatooine_bith_male_06")

CreatureTemplates:addCreatureTemplate(hutta_spice_smuggler:new {
	customName = "a rival Kessel runner", randomNameType = NAME_TAG, randomNameTag = false,
	templates = {"object/mobile/dressed_criminal_smuggler_human_male_01.iff"},
	socialGroup = "", faction = "", pvpBitmask = ATTACKABLE, creatureBitmask = NONE,
	optionsBitmask = AIENABLED, baseXp = 0, lootGroups = {}
}, "bilbousa_kessel_runner")
