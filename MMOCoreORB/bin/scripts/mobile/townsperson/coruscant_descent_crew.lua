-- The five gate encounters use existing, surveyed spawn points.
local function foreman(key, name, level, ham, damage, size, attacks)
    local tender = key == "relay"
    local base = tender and le_repair_droid or Creature
    CreatureTemplates:addCreatureTemplate(base:new {
        objectName = "", customName = name, randomNameType = NAME_TAG, randomNameTag = false,
        templates = tender and le_repair_droid.templates or {"object/mobile/crsc_cthon.iff"},
        mobType = MOB_NPC, socialGroup = tender and "crsc_sump_fault" or "crsc_sump_cthon", faction = "",
        optionsBitmask = AIENABLED, pvpBitmask = ATTACKABLE + AGGRESSIVE + ENEMY,
        creatureBitmask = NONE, conversationTemplate = "", tamingChance = 0, aggroRadius = 14,
        level = level, baseHAM = ham, baseHAMmax = ham + 1000, damageMin = damage, damageMax = damage + 55,
        scale = size, chanceHit = .42, baseXp = level * 70, armor = 1,
        resists = {20, 15, 5, 5, 5, 0, 20, -1, -1}, primaryAttacks = attacks,
        lootGroups = tender and {} or {
            {groups = {{group = "crsc_descent_claws", chance = 10000000}}, lootChance = 1250000},
        },
    }, "crsc_line_boss_" .. key)
end
foreman("intake", "The Intake Matriarch", 39, 10800, 235, 1.29, {{"intimidationattack",""}})
foreman("brood", "The Shaft Broodmother", 43, 13100, 247, 1.32, {{"posturedownattack",""}})
foreman("relay", "RT-9, the Last Line Tender", 46, 14800, 253, 1.18, {{"stunattack",""}})
foreman("den", "The Spillway Howler", 49, 16300, 267, 1.32, {{"intimidationattack",""},{"stunattack",""}})
foreman("pier", "The Blind Listener", 52, 18500, 285, 1.37, {{"posturedownattack",""},{"intimidationattack",""}})

CreatureTemplates:addCreatureTemplate(commoner:new {
    objectName = "", customName = "Nemi Sorn, shift engineer", randomNameType = NAME_TAG, randomNameTag = false,
    templates = {"object/mobile/dressed_brigade_technician_human_female_01.iff"},
    socialGroup = "", faction = "", pvpBitmask = NONE, creatureBitmask = NONE,
    optionsBitmask = INVULNERABLE + CONVERSABLE + AIENABLED + INTERESTING, conversationTemplate = "crsc_descent_venn",
    baseXp = 0, aggroRadius = 0, primaryWeapon = "none", secondaryWeapon = "none",
    primaryAttacks = {}, secondaryAttacks = {}, lootGroups = {},
}, "crsc_shift_venn")
