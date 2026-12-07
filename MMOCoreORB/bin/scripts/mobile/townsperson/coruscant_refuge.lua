-- The Last Refuge. Passive occupants stay on the pressurized side of the coach glass.
local function resident(id, base, appearances, size)
    CreatureTemplates:addCreatureTemplate(base:new {
        randomNameType = NAME_TAG, randomNameTag = false, scale = size,
        templates = appearances, socialGroup = "", faction = "",
        pvpBitmask = NONE, creatureBitmask = NONE, optionsBitmask = INVULNERABLE,
        conversationTemplate = "", baseXp = 0, aggroRadius = 0,
        primaryWeapon = "none", secondaryWeapon = "none", primaryAttacks = {}, secondaryAttacks = {},
    }, "crsc_refuge_" .. id)
end

resident("keeper", commoner, {"object/mobile/dressed_commoner_old_human_female_02.iff"}, 1)
resident("fitter", commoner, {"object/mobile/dressed_brigade_technician_human_male_01.iff"}, 1)
resident("child", commoner, {"object/mobile/dressed_commoner_naboo_human_female_02.iff"}, 0.63)
resident("unit", r2, r2.templates, 1)
