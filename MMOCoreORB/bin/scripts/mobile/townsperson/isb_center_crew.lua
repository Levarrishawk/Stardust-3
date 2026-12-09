-- Assignment 22. These private templates are spawned only inside the Continuity Center.
local function defender(base, key, title, model, ham, damage, rank)
	CreatureTemplates:addCreatureTemplate(base:new {
		objectName = "", customName = title, randomNameType = NAME_TAG, randomNameTag = false,
		socialGroup = "", faction = "", creatureBitmask = NONE, optionsBitmask = AIENABLED,
		pvpBitmask = ATTACKABLE + AGGRESSIVE + ENEMY, aggroRadius = 12,
		templates = model and {"object/mobile/" .. model .. ".iff"} or base.templates,
		level = rank, baseHAM = ham, baseHAMmax = ham + 500, armor = rank >= 90 and 2 or 1,
		chanceHit = rank / 100, damageMin = damage, damageMax = math.floor(damage * 1.42),
		baseXp = 0, lootGroups = {}, conversationTemplate = "",
	}, "isb_center_" .. key)
end
defender(union_sentry_droid, "usher", "Evacuation Register Custodian", nil, 9200, 295, 58)
defender(union_sentry_droid, "index", "Index Nine (Archive Guardian)", nil, 42000, 510, 92)
defender(rogue_corsec_trooper, "watch", "Republic Judicial Watch", "dressed_corsec_officer_human_male_01", 11400, 350, 64)
defender(rogue_corsec_trooper, "sarlo", "Brenn Sarlo (Judicial Captain)", "dressed_commoner_old_human_male_02", 51000, 540, 94)
defender(union_sentry_droid, "relay", "Tarnis Relay Attendant", "le_repair_droid", 12900, 380, 69)
defender(ragtag_thug, "director", "Tarnis Technical Director", "dressed_brigade_technician_human_male_01", 47400, 520, 94)
defender(rogue_corsec_trooper, "loyal", "Continuity Detail", "dressed_corsec_officer_human_male_01", 15500, 401, 75)
defender(rogue_corsec_trooper, "kest", "Aldren Kest (Deputy Director)", "dressed_imperial_officer_m_2", 66500, 596, 99)
local function attendant(key, name, model)
	CreatureTemplates:addCreatureTemplate(commoner:new {
		objectName = "", customName = name, randomNameType = NAME_TAG, randomNameTag = false,
		templates = {"object/mobile/" .. model .. ".iff"}, socialGroup = "", faction = "",
		pvpBitmask = NONE, creatureBitmask = NONE, optionsBitmask = AIENABLED + INVULNERABLE,
		baseXp = 0, lootGroups = {}, conversationTemplate = "",
	}, "isb_center_" .. key)
end
attendant("protocol", "AC-11 (Office of Accreditation)", "3po_protocol_droid")
attendant("witness", "Civil Supply Clerk", "dressed_brigade_technician_human_male_01")
attendant("speaker", "Aldren Kest (Deputy Director)", "dressed_imperial_officer_m_2")

