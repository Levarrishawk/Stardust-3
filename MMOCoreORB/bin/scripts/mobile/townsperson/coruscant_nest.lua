-- The instance arms Sela after binding both encounter observers.
addOutfitGroup("crsc_nest_exile", {{
    creatureCustomizationVariables = {
        {"/private/index_age", 2}, {"/shared_owner/index_color_skin", 9},
        {"/shared_owner/blend_skinny", 68}, {"/shared_owner/blend_cheeks_1", 40},
    },
    {objectTemplate = "object/tangible/wearables/robe/robe_jedi_light_s04.iff", customizationVariables = {}},
    {objectTemplate = "object/tangible/wearables/goggles/rebreather.iff", customizationVariables = {}},
    {objectTemplate = "object/tangible/hair/human/hair_human_female_s08.iff", customizationVariables = {{"/private/index_color_1",12}}},
}})

local function defender(key, fields)
    fields.mobType = MOB_NPC
    fields.objectName = ""
    fields.randomNameType = NAME_TAG
    fields.randomNameTag = false
    fields.socialGroup = ""
    fields.faction = ""
    fields.creatureBitmask = NONE
    fields.optionsBitmask = INVULNERABLE + AIENABLED
    fields.pvpBitmask = NONE
    fields.aggroRadius = 16
    fields.tamingChance = 0
    local trophy = key == "exile" and "crsc_descent_recorder" or "crsc_descent_fang"
    fields.lootGroups = {
        {groups = {{group = trophy, chance = 10000000}}, lootChance = 10000000},
    }
    fields.conversationTemplate = ""
    CreatureTemplates:addCreatureTemplate(Creature:new(fields), "crsc_nest_" .. key)
end

defender("exile", {
    customName = "Sela Taris, a fallen Jedi", templates = {"object/mobile/human_female.iff"}, outfit = "crsc_nest_exile",
    level = 65, armor = 1, baseHAM = 32000, baseHAMmax = 34500, baseXp = 6200, chanceHit = .53,
    damageMin = 338, damageMax = 411, resists = {30,25,10,10,15,0,30,5,-1},
    primaryAttacks = {{"mindblast2",""}, {"forceweaken1",""}, {"forceknockdown1",""}},
})
defender("protector", {
    customName = "Guardian of the Great Nest", templates = {"object/mobile/crsc_cthon.iff"}, scale = 1.44,
    level = 53, armor = 1, baseHAM = 19300, baseHAMmax = 21000, baseXp = 3900, chanceHit = .46,
    damageMin = 284, damageMax = 358, resists = {25,15,5,0,5,0,25,-1,-1},
    primaryAttacks = {{"intimidationattack",""}, {"posturedownattack",""}},
})
