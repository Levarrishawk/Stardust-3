-- Sivra runs a separate book. Leave the public mission terminals alone.
CreatureTemplates:addCreatureTemplate(commoner:new {
	customName="Sivra Pell (Guild Contract Broker)", randomNameType=NAME_TAG, randomNameTag=false,
	templates={"object/mobile/dressed_mercenary_destroyer_hum_f.iff"},
	socialGroup="", faction="", pvpBitmask=NONE, creatureBitmask=NONE,
	optionsBitmask=INVULNERABLE + CONVERSABLE + INTERESTING,
	conversationTemplate="bilbousa_guild_contracts",
	baseXp=0, lootGroups={}, primaryWeapon="none", secondaryWeapon="none",
	primaryAttacks={}, secondaryAttacks={}
}, "bilbousa_guild_broker")

-- The screenplay assigns defenders, marks and payment. No ambient aggro,
-- XP or loot on waves which can be retried without turning in the contract.
local function mark(role, name, skin, level, health, damage, droid)
	local weapon = droid and "droid_probot_ranged" or "pirate_weapons_heavy"
	if role == "ghost" then weapon = "st_sniper_weapons" end
	CreatureTemplates:addCreatureTemplate(hutta_pirate_captain:new {
		customName=name, randomNameType=NAME_TAG, randomNameTag=false,
		templates={"object/mobile/" .. skin .. ".iff"}, mobType=droid and MOB_DROID or MOB_NPC,
		level=level, baseHAM=health, baseHAMmax=health+650,
		chanceHit=0.42, damageMin=damage, damageMax=damage+65,
		socialGroup="", faction="", pvpBitmask=ATTACKABLE, creatureBitmask=NONE,
		optionsBitmask=AIENABLED, baseXp=0, lootGroups={}, conversationTemplate="",
		primaryWeapon=weapon, primaryAttacks=droid and {} or hutta_pirate_captain.primaryAttacks
	}, "bilbousa_guild_" .. role)
end
mark("ghost", "Ril Kavos (The Ghost of Lok)", "dressed_mercenary_elite_rod_m", 58, 16800, 370)
mark("widow", "Sella Vey (The Spice Widow)", "dressed_mercenary_elite_hum_f", 55, 15900, 345)
mark("collector", "Gorrask (The Collector)", "dressed_marooned_pirate_captain_tran_m", 60, 17400, 390)
mark("surgeon", "Dr. Hem (The Surgeon)", "dressed_doctor_trainer_moncal_male_01", 56, 17000, 350)
mark("apostle", "The Iron Apostle", "super_battle_droid", 67, 20800, 405, true)
mark("king", "Orek (The Swamp King)", "dressed_marooned_pirate_captain_nikto_m", 61, 17800, 365)
mark("butcher", "Krail Voss (The Butcher of Bilbousa)", "dressed_mercenary_destroyer_wee_m", 85, 49000, 600)
mark("gun", "a bonded mercenary", "dressed_mercenary_elite_nikto_m", 36, 6700, 210)
mark("tracker", "a stolen Guild tracker", "probot", 28, 4700, 165, true)
mark("repair", "a repair attendant", "probot", 33, 6500, 170, true)
mark("pirate", "a toll pirate", "dressed_marooned_pirate_captain_hum_m", 36, 6400, 200)
mark("rival", "a rival contract hunter", "dressed_mercenary_destroyer_hum_f", 42, 8000, 245)
mark("lead", "Denna Vaal (Rival Hunter)", "dressed_mercenary_elite_hum_f", 59, 16300, 350)
mark("warden", "a north ward enforcer", "dressed_mercenary_destroyer_hum_m", 58, 17200, 345)
