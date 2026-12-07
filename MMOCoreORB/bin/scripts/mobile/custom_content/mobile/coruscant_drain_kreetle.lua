-- The Works. Reuse the stock Kreetle appearance, harvest data and level 3 stats.
local drainKreetle = kreetle:new {
    objectName = "", customName = "a Coruscant drain kreetle",
    randomNameType = NAME_TAG, randomNameTag = false,
    socialGroup = "crsc_drain_kreetle", creatureBitmask = NONE,
    pvpBitmask = ATTACKABLE + AGGRESSIVE + ENEMY,
    aggroRadius = 9, tamingChance = 0,
    scale = 0.82, hues = { 1, 3, 5, 7 },
}

CreatureTemplates:addCreatureTemplate(drainKreetle, "coruscant_drain_kreetle")
