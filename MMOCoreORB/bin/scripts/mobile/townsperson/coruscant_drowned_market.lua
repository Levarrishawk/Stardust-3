-- Private Drowned Market encounters. Shared models, local social groups and no ambient respawns.
local function inhabitant(key, name, fields)
    fields.objectName = ""
    fields.customName = name
    fields.randomNameType = NAME_TAG
    fields.randomNameTag = false
    fields.faction = ""
    fields.socialGroup = key == "keeper" and "crsc_sump_cthon" or "crsc_market_chuba"
    fields.mobType = key == "keeper" and MOB_NPC or MOB_CARNIVORE
    fields.templates = {key == "keeper" and "object/mobile/crsc_cthon.iff" or "object/mobile/chuba_hue.iff"}
    fields.aggroRadius = 12
    fields.optionsBitmask = AIENABLED
    fields.creatureBitmask = NONE
    fields.pvpBitmask = ATTACKABLE + AGGRESSIVE + ENEMY
    fields.lootGroups = {}
    fields.conversationTemplate = ""
    fields.tamingChance = 0
    CreatureTemplates:addCreatureTemplate(Creature:new(fields), "crsc_market_" .. key)
end

inhabitant("chuba", "a gutter chuba", {
    level = 29, scale = 1.18, armor = 0, hues = {24,25,26,27,28},
    chanceHit = .34, damageMin = 173, damageMax = 214,
    baseHAM = 3810, baseHAMmax = 4500, baseXp = 1240,
    resists = {5,5,0,0,0,0,10,-1,-1},
})
inhabitant("matron", "the Gutting Floor Matron", {
    level = 48, scale = 1.86, armor = 1, hues = {30},
    chanceHit = .44, damageMin = 252, damageMax = 322,
    baseHAM = 16200, baseHAMmax = 18900, baseXp = 3220,
    resists = {15,15,0,0,5,0,15,-1,-1},
    primaryAttacks = {{"posturedownattack",""}},
})
inhabitant("keeper", "the Throat of the Sluice", {
    level = 60, scale = 1.47, armor = 1,
    chanceHit = .5, damageMin = 302, damageMax = 388,
    baseHAM = 33200, baseHAMmax = 36800, baseXp = 5290,
    resists = {20,15,5,10,5,0,20,-1,-1},
    primaryAttacks = {{"stunattack",""},{"intimidationattack",""},{"posturedownattack",""}},
})
