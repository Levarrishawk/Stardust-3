-- The Sump, exterior only. Keep aggression and social groups local to each species.
local function inhabitant(key, base, name, fields)
    fields.objectName = ""
    fields.customName = name
    fields.randomNameType = NAME_TAG
    fields.randomNameTag = false
    fields.socialGroup = "crsc_sump_" .. (key == "brute" and "cthon" or key)
    fields.faction = ""
    fields.creatureBitmask = NONE
    fields.tamingChance = 0
    fields.conversationTemplate = ""
    fields.optionsBitmask = fields.optionsBitmask or AIENABLED
    fields.pvpBitmask = fields.pvpBitmask or (ATTACKABLE + AGGRESSIVE + ENEMY)
    CreatureTemplates:addCreatureTemplate(base:new(fields), "crsc_sump_" .. key)
end

inhabitant("rat", lesser_desert_womp_rat, "a sump rat", {
    aggroRadius = 8, scale = 0.77,
})
inhabitant("crawler", nightspider_aggressor, "a sewer crawler", {
    aggroRadius = 10, scale = 0.62, hues = { 8, 10, 13 },
})
inhabitant("bat", gackle_bat, "a Coruscant gackle bat", {
    aggroRadius = 12, scale = 0.94, hues = { 1, 3, 5 },
})
inhabitant("mutant", mutant_bark_mite_worker, "a mutated sump mite", {
    aggroRadius = 12, scale = 1.46, hues = { 17, 20, 23 },
    level = 18, chanceHit = 0.31, damageMin = 148, damageMax = 185,
    baseHAM = 2450, baseHAMmax = 2900, baseXp = 860,
})

local cthonBody = { "object/mobile/crsc_cthon.iff" }
inhabitant("cthon", Creature, "a Cthon", {
    templates = cthonBody, mobType = MOB_NPC, aggroRadius = 14,
    level = 25, chanceHit = 0.34, damageMin = 173, damageMax = 220,
    baseHAM = 3700, baseHAMmax = 4600, baseXp = 1340, scale = 1.03,
    resists = { 10, 5, 0, 0, 0, 0, 15, -1, -1 },
    primaryAttacks = { { "intimidationattack", "" } },
})
inhabitant("brute", Creature, "a Cthon brute", {
    templates = cthonBody, mobType = MOB_NPC, aggroRadius = 15,
    level = 36, chanceHit = 0.38, damageMin = 230, damageMax = 295,
    baseHAM = 6900, baseHAMmax = 8100, baseXp = 2160, scale = 1.24,
    resists = { 20, 15, 0, 0, 0, 0, 25, -1, -1 },
    primaryAttacks = { { "stunattack", "" }, { "posturedownattack", "" } },
})
inhabitant("fault", le_repair_droid, "a malfunctioning drain tender", {
    aggroRadius = 11, level = 16, chanceHit = 0.30, damageMin = 120, damageMax = 168,
    baseHAM = 1720, baseHAMmax = 2100, baseXp = 730,
})
inhabitant("dumper", Creature, "an illegal waste dumper", {
    templates = { "object/mobile/dressed_kobola_miner_human_male_01.iff",
        "object/mobile/dressed_brigade_technician_human_female_01.iff",
        "object/mobile/dressed_commoner_artisan_trandoshan_male_01.iff" },
    mobType = MOB_NPC, pvpBitmask = ATTACKABLE,
    level = 12, chanceHit = 0.28, damageMin = 97, damageMax = 133,
    baseHAM = 910, baseHAMmax = 1180, baseXp = 565,
})

local function patrol(role, base, name, models)
    inhabitant(role, base, name, {
        templates = models, baseXp = 0, optionsBitmask = INVULNERABLE + AIENABLED,
        pvpBitmask = NONE, customAiMap = "cityPatrol", lootGroups = {},
        primaryWeapon = "none", secondaryWeapon = "none", primaryAttacks = {}, secondaryAttacks = {},
    })
end
patrol("scavenger", commoner, "a drain scavenger", {
    "object/mobile/dressed_tatooine_scavenger.iff",
    "object/mobile/dressed_commoner_artisan_sullustan_male_01.iff",
})
patrol("picker", commoner, "a filter picker", { "object/mobile/dressed_kobola_miner_human_female_01.iff" })
patrol("sweeper", mouse_droid, "Municipal Grate Sweeper", mouse_droid.templates)
patrol("sanitation", r2, "Municipal Sanitation Unit", r2.templates)
