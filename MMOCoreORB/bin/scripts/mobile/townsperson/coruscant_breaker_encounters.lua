-- Breaker's Yard local templates. Leave the original city and factory populations intact.
local function member(id, name, patrol)
    local unit = ragtag_thug:new {
        objectName = "", customName = name, randomNameType = NAME_TAG, randomNameTag = false,
        socialGroup = "crsc_copper_jacks", faction = "", creatureBitmask = NONE,
        pvpBitmask = patrol and NONE or ATTACKABLE, baseXp = patrol and 0 or ragtag_thug.baseXp,
        optionsBitmask = patrol and (INVULNERABLE + AIENABLED) or AIENABLED,
        customAiMap = patrol and "cityPatrol" or nil, conversationTemplate = "", lootGroups = {},
    }
    CreatureTemplates:addCreatureTemplate(unit, "crsc_jacks_" .. id)
end
member("lookout", "Copper Jacks Lookout", true)
member("sentry", "Copper Jacks Sentry", false)
member("boss", "Copper Jacks Receiver", false)
member("broker", "Copper Jacks Fence", false)

-- Rogue maintenance units use standard AI. No changes to the friendly test circuits.
local function rogue(id, name, appearances)
    CreatureTemplates:addCreatureTemplate(le_repair_droid:new {
        objectName = "", customName = name, randomNameType = NAME_TAG, randomNameTag = false,
        socialGroup = "", faction = "", creatureBitmask = NONE, optionsBitmask = AIENABLED,
        pvpBitmask = ATTACKABLE + AGGRESSIVE + ENEMY, templates = appearances,
        level = 30, baseHAM = 5200, baseHAMmax = 6400, baseXp = 1700,
        chanceHit = 0.34, damageMin = 190, damageMax = 265, lootGroups = {},
    }, "crsc_yard_fault_" .. id)
end
rogue("repair", "Runaway LE Repair Droid", le_repair_droid.templates)
rogue("loader", "Faulted CLL-8 Loader", cll8_binary_load_lifter.templates)
