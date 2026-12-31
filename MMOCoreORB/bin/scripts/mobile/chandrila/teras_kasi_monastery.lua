-- The watch fights only the individual intruders assigned by the monastery screenplay.
-- An empty PvP mask prevents attacks on monks and automatic target acquisition.
local function resident(key, name, female, scale, watch)
	local t = Creature:new {
		objectName = "", customName = name, randomNameType = NAME_TAG, randomNameTag = false,
		mobType = MOB_NPC, socialGroup = "", faction = "", level = 4,
		pvpBitmask = NONE, creatureBitmask = NONE, optionsBitmask = INVULNERABLE,
		baseHAM = 1000, baseHAMmax = 1000, baseXp = 0, lootGroups = {}, tauntable = false,
		templates = {female and "object/mobile/kaja_orzee.iff" or "object/mobile/bestine_museum_owner.iff"},
		outfit = "chandrila_monastery_" .. key, scale = scale,
		primaryWeapon = "none", secondaryWeapon = "none",
		primaryAttacks = {}, secondaryAttacks = {}, conversationTemplate = ""
	}

	if key == "veya" or key == "talla" or key == "daro" or key == "jori" or key == "rellan" then
		t.optionsBitmask = INVULNERABLE + CONVERSABLE + INTERESTING
		t.conversationTemplate = "chandrila_trial"
	end
	if watch then
		t.optionsBitmask = AIENABLED + INVULNERABLE
		t.customAiMap = "chandrilaMonk"
		t.level, t.chanceHit = 90, 0.95
		t.baseHAM, t.baseHAMmax = 120000, 120000
		t.armor, t.resists = 3, {90,90,90,90,90,90,90,90,90}
		t.damageMin, t.damageMax = 260, 330
		t.primaryWeapon = "unarmed_weapons"
		-- No spin attacks, pack assistance or killing blows.
		t.primaryAttacks = {
			{"unarmedhit3", ""}, {"unarmedbodyhit1", ""}, {"unarmedleghit1", ""},
			{"unarmedknockdown2", ""}, {"unarmeddizzy1", ""}
		}
	end
	CreatureTemplates:addCreatureTemplate(t, "chandrila_monastery_" .. key)
end

resident("brek", "Brek Tann (Teras Kasi Monk)", false, 1.06, true)
resident("rin", "Rin Osa (Teras Kasi Monk)", true, 1.01, true)
resident("kesh", "Kesh (Teras Kasi Monk)", false, 0.98, true)
resident("talren", "Talren (Teras Kasi Monk)", false, 1.09, true)
resident("iri", "Iri Ve (Teras Kasi Monk)", true, 0.96, true)
resident("nema", "Nema Dal (Teras Kasi Monk)", true, 1.04, true)

resident("daro", "Daro Pell (Challenger)", false, 1.01)
resident("tovin", "Tovin Sar (Instructor)", false, 1.03)
resident("lille", "Lille Nemm (Novice)", true, 0.96)
resident("talla", "Talla Ven (Keeper of the Gong)", true, 1.03)
resident("pog", "Pog Kel (Novice)", false, 0.94)
resident("jori", "Jori Den (Returning Finalist)", false, 1.04)
resident("tessu", "Tessu Mar (Healer)", true, 0.98)
resident("rellan", "Rellan Vann (Reigning Champion)", false, 1.08)
resident("kee", "Kee Lor (Second)", true, 1.01)
resident("ama", "Ama Sol (Monastery Cook)", true, 0.95)
resident("biri", "Biri Tep (Water Bearer)", false, 0.99)
resident("veya", "Veya Raan (Presiding Master)", false, 1.02)
resident("orren", "Orren Saat (Keeper of Names)", false, 1.00)
