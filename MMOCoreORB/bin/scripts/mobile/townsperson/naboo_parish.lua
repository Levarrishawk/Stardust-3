-- Use only the appearance, without the original NPC's behavior. Check the CDF wearables
-- before changing these. For example, noble_human_female_04 resolves to a diva bodysuit.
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

register("priest", "Father Elias Vale", "tatooine_dim_u_preacher")
register("lector", "Mara Bell (Lector)", "diplomat_human_female_01")
register("acolyte", "Simon Reed (Acolyte)", "diplomat_human_male_01")
register("parish01", "Clara Ames", "commoner_old_human_female_01")
register("parish02", "Tomas Arden", "noble_human_male_01")
register("parish03", "Nella Venn", "noble_naboo_twilek_female_02")
register("parish04", "Edwin Hale", "commoner_old_human_male_02")
register("parish05", "Ada Wynn", "commoner_naboo_human_female_02")
register("parish06", "Oren Pell", "commoner_old_twilek_male_02")
register("parish07", "Joan Ash", "commoner_old_human_female_02")
register("parish08", "Julian Moss", "commoner_naboo_human_male_04")
register("parish09", "Ruth Dale", "diplomat_human_female_02")
register("parish10", "Jonas Ferris", "commoner_old_human_male_01")
register("parish11", "Cora May", "fed_dub_supporter_human_female_01")
register("parish12", "Davin Hart", "commoner_naboo_human_male_03")
