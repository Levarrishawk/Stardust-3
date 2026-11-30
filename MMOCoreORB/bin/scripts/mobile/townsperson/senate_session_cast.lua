-- Session actors use existing appearances without their quest, faction or conversation behavior.
local actor = commoner:new {
	randomNameType = NAME_TAG, randomNameTag = false, mobType = MOB_NPC,
	socialGroup = "", faction = "", pvpBitmask = NONE, optionsBitmask = INVULNERABLE,
	creatureBitmask = NONE, conversationTemplate = "", baseXp = 0, lootGroups = {},
}
local function register(role, label, looks)
	CreatureTemplates:addCreatureTemplate(actor:new {customName = label, templates = looks}, "senate_session_" .. role)
end

register("delegate", "Senate Delegate", noble.templates)
register("rodian_delegate", "Senator of Rodia", {
	"object/mobile/dressed_noble_rodian_female_01.iff", "object/mobile/dressed_noble_rodian_male_01.iff",
})
register("vizier", "Mas Amedda", {"object/mobile/mas_amedda.iff"})
register("announcer", "Senate Announcer", {"object/mobile/dressed_noble_human_male_02.iff"})
register("emperor", "Emperor Palpatine", {"object/mobile/palpatine.iff"})
register("guard", "Imperial Royal Guard", {"object/mobile/emperor_royal_guard.iff"})
