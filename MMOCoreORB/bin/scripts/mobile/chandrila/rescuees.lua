-- Temporary park visitors. Only the owner of the current dispatch gets field actions.
local looks = {
	sketcher = "commoner_naboo_human_female_04",
	walker = "commoner_naboo_twilek_female_02",
	rider = "commoner_naboo_human_male_05",
	surveyor = "commoner_naboo_zabrak_male_01",
	grower = "commoner_tatooine_rodian_female_03",
	guide = "commoner_naboo_bothan_male_01"
}
for role, look in pairs(looks) do
	CreatureTemplates:addCreatureTemplate(commoner:new {
		objectName = "", randomNameType = NAME_TAG, randomNameTag = false, customName = "a park visitor",
		socialGroup = "", faction = "", pvpBitmask = NONE, creatureBitmask = NONE,
		optionsBitmask = INVULNERABLE + AIENABLED, baseXp = 0, conversationTemplate = "",
		templates = {"object/mobile/dressed_" .. look .. ".iff"},
		lootGroups = {}, primaryWeapon = "none", secondaryWeapon = "none",
		primaryAttacks = {}, secondaryAttacks = {}
	}, "chandrila_rescue_" .. role)
end
