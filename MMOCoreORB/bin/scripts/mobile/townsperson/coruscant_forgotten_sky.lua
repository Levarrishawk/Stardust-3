-- Private instance only. No invulnerability or townsperson faction inherited by the machines.
local function municipal(key, fields)
    fields.objectName = ""
    fields.randomNameType = NAME_TAG
    fields.randomNameTag = false
    fields.mobType = MOB_DROID
    fields.socialGroup = "crsc_promenade"
    fields.faction = ""
    fields.aggroRadius = 13
    fields.optionsBitmask = AIENABLED
    fields.creatureBitmask = NONE
    fields.pvpBitmask = ATTACKABLE + AGGRESSIVE + ENEMY
    fields.lootGroups = {}
    fields.conversationTemplate = ""
    fields.tamingChance = 0
    CreatureTemplates:addCreatureTemplate(Creature:new(fields), "crsc_sky_" .. key)
end

municipal("attendant", {
    templates = {"object/mobile/le_repair_droid.iff"}, level = 31, armor = 0,
    baseHAM = 5010, baseHAMmax = 6090, baseXp = 1460, chanceHit = .35,
    damageMin = 175, damageMax = 224, resists = {10,10,5,0,0,0,5,-1,-1},
    primaryAttacks = {{"stunattack",""}},
})
municipal("custodian", {
    templates = {"object/mobile/cll8_binary_load_lifter.iff"}, level = 62, scale = 1.7, armor = 1,
    baseHAM = 35800, baseHAMmax = 37500, baseXp = 5860, chanceHit = .52,
    damageMin = 311, damageMax = 408, resists = {25,20,10,15,5,0,20,-1,-1},
    primaryAttacks = {{"posturedownattack",""},{"stunattack",""},{"intimidationattack",""}},
})

