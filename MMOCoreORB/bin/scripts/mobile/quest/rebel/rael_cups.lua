-- Local variants keep the Last Shift's existing posts and seats. Do not change port NPCs.
local function regular(id, model)
	CreatureTemplates:addCreatureTemplate(commoner:new {
		objectName = "", randomNameType = NAME_TAG, randomNameTag = false,
		templates = {"object/mobile/dressed_" .. model .. ".iff"},
		socialGroup = "", faction = "", pvpBitmask = NONE, creatureBitmask = NONE,
		optionsBitmask = INVULNERABLE + AIENABLED + CONVERSABLE + INTERESTING,
		conversationTemplate = "crsc_rael_cups", indoorConversationHeight = 1.5,
		baseXp = 0, lootGroups = {}, primaryWeapon = "none", secondaryWeapon = "none",
		primaryAttacks = {}, secondaryAttacks = {},
	}, "crsc_rael_cups_" .. id)
end

regular("bar", "brigade_technician_human_female_01")
regular("mill", "kobola_miner_human_male_01")
regular("fitter", "commoner_artisan_sullustan_male_01")
regular("night", "commoner_naboo_human_male_01") -- the man at the taps
regular("relief", "commoner_naboo_human_female_02") -- the sale clerk
