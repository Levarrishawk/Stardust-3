-- Ground crew and a survivor at Neral's auxiliary landing site.
local function post(id,name,model,talks)
	CreatureTemplates:addCreatureTemplate(commoner:new {
		objectName="", customName=name, randomNameType=NAME_TAG, randomNameTag=false,
		templates={"object/mobile/dressed_"..model..".iff"},
		pvpBitmask=NONE, creatureBitmask=NONE, socialGroup="", faction="",
		optionsBitmask=INVULNERABLE + AIENABLED + (talks and CONVERSABLE + INTERESTING or 0),
		conversationTemplate=talks and "crsc_rael_receipt" or "",
		baseXp=0, lootGroups={}, primaryWeapon="none", secondaryWeapon="none",
		primaryAttacks={}, secondaryAttacks={}
	}, "crsc_rael_receipt_"..id)
end
post("chief","Vela Niss (Ground Chief)","rebel_crewman_human_female_01",true)
post("loader","Convoy Loader","rebel_crewman_human_male_02",false)
post("medic","Ground Medic","rebel_medic1_bothan_male_01",false)
post("survivor","A Passenger","commoner_naboo_human_female_04",true)

-- Use the existing combat profiles without Lok faction changes or repeatable loot.
local function collector(id,name,base)
	CreatureTemplates:addCreatureTemplate(base:new {
		objectName="", customName=name, randomNameType=NAME_TAG, randomNameTag=false,
		socialGroup="", faction="", pvpBitmask=ATTACKABLE, creatureBitmask=NONE,
		baseXp=0, lootGroups={}, conversationTemplate=""
	}, "crsc_rael_receipt_"..id)
end
collector("agent","Cargo Recovery Agent",strong_mercenary)
collector("foreman","Cargo Recovery Foreman",mercenary_elite)