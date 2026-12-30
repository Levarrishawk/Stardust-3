-- The household has no quest, combat or faction duties. Use fixed appearances and names.
local function household(key, name, look, outfit, scale, kind)
	CreatureTemplates:addCreatureTemplate(commoner:new {
		objectName = "", customName = name, randomNameType = NAME_TAG, randomNameTag = false,
		mobType = kind or MOB_NPC, socialGroup = "", faction = "",
		pvpBitmask = NONE, creatureBitmask = NONE, optionsBitmask = INVULNERABLE,
		templates = {"object/mobile/" .. look .. ".iff"}, outfit = outfit or "", scale = scale or 1,
		baseXp = 0, lootGroups = {}, conversationTemplate = "",
		primaryWeapon = "none", secondaryWeapon = "none", primaryAttacks = {}, secondaryAttacks = {}
	}, "chandrila_estate_" .. key)
end

-- The two undressed human bases use the same outfit system as the Senate and Lars family.
household("perrin", "Perrin Fertha", "bestine_museum_owner", "chandrila_perrin_outfit")
-- Four years old, roughly 1.06 m including the braids.
household("leida", "Leida Mothma", "kaja_orzee", "chandrila_leida_outfit", 0.58)
household("nella", "Nella Vey (Nurse)", "dressed_commoner_old_human_female_02")
household("sila", "Sila Brin (House Steward)", "dressed_noble_human_female_02")
household("vee", "V4-L0 (Protocol Droid)", "3po_protocol_droid_silver", nil, nil, MOB_DROID)
household("edren", "Edren Pell (Household Secretary)", "dressed_herald_servant_naboo_human_male")
household("valis", "Valis Neh (Tea Attendant)", "dressed_commoner_naboo_zabrak_female_02")
household("luro", "Luro Padd (Groundskeeper)", "dressed_commoner_artisan_sullustan_male_01")
household("beni", "Beni Faal (Boatkeeper)", "dressed_commoner_naboo_bothan_male_01")
household("olan", "Olan Brey (House Guard)", "dressed_royal_security_human_male_01")
household("maela", "Maela Vorr (Captain of the House Guard)", "kaja_orzee", "chandrila_maela_outfit")
household("tessa", "Tessa Noll (Landing Guard)", "dressed_royal_security_human_female_01")
