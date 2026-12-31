-- Daro waits outside the circle. The referee replaces each resident with
-- one temporary mobile while fighting. Only the monk guards use knucklers.
local function fighter(id, name, suit, scale, level, health, damage, moves)
	local attacks = {}
	for _, move in ipairs(moves) do table.insert(attacks, {move, ""}) end
	CreatureTemplates:addCreatureTemplate(Creature:new {
		objectName = "", customName = name, randomNameType = NAME_TAG, randomNameTag = false,
		mobType = MOB_NPC, socialGroup = "", faction = "", level = level, chanceHit = 0.8,
		pvpBitmask = NONE, creatureBitmask = NONE, optionsBitmask = AIENABLED + INTERESTING,
		customAiMap = "chandrilaMonk", armor = 0, resists = {0,0,0,0,0,0,0,0,0},
		damageMin = damage, damageMax = damage + 32, baseHAM = health, baseHAMmax = health,
		baseXp = 0, lootGroups = {}, tauntable = false, conversationTemplate = "",
		templates = {"object/mobile/bestine_museum_owner.iff"},
		outfit = "chandrila_monastery_" .. suit, scale = scale,
		primaryWeapon = "unarmed", secondaryWeapon = "none",
		primaryAttacks = attacks, secondaryAttacks = {}
	}, "chandrila_trial_" .. id)
end
fighter("daro", "Daro Pell", "daro", 1.01, 55, 14500, 68, {"unarmedhit1", "unarmedhit2", "unarmedleghit1"})
fighter("jori", "Jori Den", "jori", 1.04, 64, 19000, 85, {"unarmedhit2", "unarmedcombo1", "unarmedstun1"})
fighter("rellan", "Rellan Vann", "rellan", 1.08, 72, 23500, 99, {"unarmedhit3", "unarmedbodyhit1", "unarmedcombo2"})
