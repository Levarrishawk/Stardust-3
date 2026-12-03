-- Permanent parishioners use existing appearances without their original NPC behavior.
local resident = commoner:new {
	objectName = "", randomNameType = NAME_TAG, randomNameTag = false, mobType = MOB_NPC,
	socialGroup = "", faction = "", pvpBitmask = NONE, optionsBitmask = INVULNERABLE + AIENABLED, customAiMap = "cityPatrol",
	creatureBitmask = NONE, conversationTemplate = "", baseXp = 0, lootGroups = {},
}
local function register(id, name, look)
	CreatureTemplates:addCreatureTemplate(resident:new {
		customName = name, templates = {"object/mobile/dressed_" .. look .. ".iff"},
	}, "naboo_parish_" .. id)
end

register("priest", "Father Elias Vale", "tatooine_dim_u_monk")
register("lector", "Mara Bell (Lector)", "noble_human_female_04")
register("acolyte", "Simon Reed (Acolyte)", "noble_human_male_02")
register("parish01", "Clara Ames", "commoner_old_human_female_01")
register("parish02", "Tomas Arden", "noble_human_male_01")
register("parish03", "Nella Venn", "noble_naboo_twilek_female_02")
register("parish04", "Edwin Hale", "commoner_old_human_male_02")
register("parish05", "Ada Wynn", "noble_human_female_01")
register("parish06", "Oren Pell", "commoner_old_twilek_male_01")
register("parish07", "Joan Ash", "commoner_old_human_female_02")
register("parish08", "Julian Moss", "noble_human_male_03")
register("parish09", "Ruth Dale", "noble_human_female_02")
register("parish10", "Jonas Ferris", "commoner_old_human_male_01")
register("parish11", "Cora May", "noble_human_female_03")
register("parish12", "Davin Hart", "noble_human_male_04")
