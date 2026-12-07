-- These Cthon are crossing an inaccessible span in the Undercroft.
local function migrant(key, title, size)
    CreatureTemplates:addCreatureTemplate(Creature:new {
        objectName = "", customName = title, randomNameType = NAME_TAG, randomNameTag = false,
        socialGroup = "", faction = "", creatureBitmask = NONE, tamingChance = 0,
        conversationTemplate = "", optionsBitmask = INVULNERABLE + AIENABLED,
        pvpBitmask = NONE, customAiMap = "cityPatrol", lootGroups = {},
        templates = {"object/mobile/crsc_cthon.iff"}, mobType = MOB_NPC, aggroRadius = 0,
        level = 1, baseHAM = 500, baseHAMmax = 500, baseXp = 0, scale = size,
        primaryWeapon = "none", secondaryWeapon = "none", primaryAttacks = {}, secondaryAttacks = {},
    }, "crsc_descent_" .. key)
end
migrant("traveler", "a migrating Cthon", 1.17)
migrant("straggler", "a young Cthon", 0.76)
