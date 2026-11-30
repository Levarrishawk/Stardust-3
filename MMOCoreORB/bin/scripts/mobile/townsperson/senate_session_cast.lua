-- Session actors use existing appearances without their quest, faction or conversation behavior.
local actor = commoner:new {
	randomNameType = NAME_TAG, randomNameTag = false, mobType = MOB_NPC,
	socialGroup = "", faction = "", pvpBitmask = NONE, optionsBitmask = INVULNERABLE,
	creatureBitmask = NONE, conversationTemplate = "", baseXp = 0, lootGroups = {},
}
local function register(role, label, looks, outfit)
	CreatureTemplates:addCreatureTemplate(actor:new {customName = label, templates = looks, outfit = outfit}, "senate_session_" .. role)
end

register("delegate", "Senate Delegate", noble.templates)
register("rodian_delegate", "Senator Tivva Rinn (Rodia)", {
	"object/mobile/dressed_noble_rodian_female_01.iff",
})
-- Reuse the quest NPCs' appearance data on the independent session actors.
register("mon_mothma", "Senator Mon Mothma (Chandrila)", mon_mothma.templates, mon_mothma.outfit)
register("bail_organa", "Senator Bail Organa (Alderaan)", bail_organa.templates, bail_organa.outfit)
register("garm_bel_iblis", "Senator Garm Bel Iblis (Corellia)", garm_bel_iblis.templates, garm_bel_iblis.outfit)
register("zafiel_snopps", "Senator Zafiel Snopps (Corulag)", {"object/mobile/dressed_noble_human_male_01.iff"})
register("darven_kelis", "Senator Darven Kelis (Kuat)", {"object/mobile/dressed_noble_human_male_02.iff"})
register("shayla_paige_tarkin", "Senator Shayla Paige-Tarkin (Eriadu)", {"object/mobile/dressed_noble_human_female_01.iff"})
register("gebnerret_vibrion", "Senator Gebnerret Vibrion (Ghorman)", {"object/mobile/dressed_noble_human_male_03.iff"})
register("vizier", "Mas Amedda", {"object/mobile/mas_amedda.iff"})
register("announcer", "Senate Announcer", {"object/mobile/dressed_noble_human_male_02.iff"})
register("emperor", "Emperor Palpatine", {"object/mobile/palpatine.iff"})
register("guard", "Imperial Royal Guard", {"object/mobile/emperor_royal_guard.iff"})
