-- Company Rows. Local civilian appearance pools for street scenes.
CreatureTemplates:addCreatureTemplate(commoner:new {
    randomNameType = NAME_TAG, randomNameTag = false, scale = 0.57,
    templates = {
        "object/mobile/dressed_commoner_naboo_human_female_02.iff",
        "object/mobile/dressed_commoner_naboo_human_male_01.iff",
        "object/mobile/dressed_commoner_naboo_twilek_female_02.iff",
        "object/mobile/dressed_commoner_naboo_bothan_male_02.iff"
    },
    socialGroup = "", faction = "", pvpBitmask = NONE, creatureBitmask = NONE,
    optionsBitmask = INVULNERABLE + AIENABLED, customAiMap = "cityPatrol",
    conversationTemplate = "", baseXp = 0, primaryWeapon = "none", secondaryWeapon = "none",
    primaryAttacks = {}, secondaryAttacks = {}
}, "crsc_rows_child")
CreatureTemplates:addCreatureTemplate(commoner:new {
    randomNameType = NAME_TAG, randomNameTag = false, scale = 1,
    templates = {
        "object/mobile/dressed_commoner_old_human_male_01.iff",
        "object/mobile/dressed_commoner_old_human_female_02.iff",
        "object/mobile/dressed_commoner_old_twilek_female_02.iff",
        "object/mobile/dressed_commoner_old_human_male_02.iff"
    },
    socialGroup = "", faction = "", pvpBitmask = NONE, creatureBitmask = NONE,
    optionsBitmask = INVULNERABLE + AIENABLED, customAiMap = "cityPatrol",
    conversationTemplate = "", baseXp = 0, primaryWeapon = "none", secondaryWeapon = "none",
    primaryAttacks = {}, secondaryAttacks = {}
}, "crsc_rows_retiree")
