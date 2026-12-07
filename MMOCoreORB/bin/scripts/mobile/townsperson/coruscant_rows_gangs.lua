-- Company Rows only. Use local social groups so the feud doesn't follow players off-world.
local function gangMember(role, name, gang, models, hostile)
    local member = ragtag_thug:new {
        objectName = "", customName = name, randomNameType = NAME_TAG, randomNameTag = false,
        socialGroup = "crsc_rows_" .. gang, faction = "", creatureBitmask = NONE,
        templates = models, optionsBitmask = AIENABLED, conversationTemplate = "", lootGroups = {},
        pvpBitmask = hostile and (ATTACKABLE + AGGRESSIVE + ENEMY) or ATTACKABLE,
        aggroRadius = 12, level = 12, baseHAM = 1050, baseHAMmax = 1350,
    }
    CreatureTemplates:addCreatureTemplate(member, "crsc_rows_" .. role)
end

local tally = ragtag_thug.templates
local dogs = ragtag_mercenary.templates
local crooks = ragtag_maniac.templates
local rats = {crooks[1], crooks[2], crooks[3], crooks[4]}

gangMember("collector", "Tally Men Collector", "tally_men", tally, false)
gangMember("fence", "Tally Men Fence", "tally_men", tally, false)
gangMember("lookout", "Tally Men Lookout", "tally_men", tally, false)
gangMember("picker", "Span Rats Picker", "span_rats", rats, false)
gangMember("scrapper", "Span Rats Scrapper", "span_rats", rats, false)
gangMember("raider", "Cinder Dogs Raider", "cinder_dogs", dogs, true)
gangMember("enforcer", "Cinder Dogs Enforcer", "cinder_dogs", dogs, true)
-- Claim jumpers contest salvage with the Rats. The toll crew and hideout guards attack passersby.
gangMember("jumper", "Cinder Dogs Claim Jumper", "cinder_dogs", dogs, false)
