-- Venn's patrol and the original claims and Guild contacts retain their
-- own conversations. Only the payment courier moves during this case.
local function contact(role, name, model, walks)
	CreatureTemplates:addCreatureTemplate(commoner:new {
		customName=name, randomNameType=NAME_TAG, randomNameTag=false,
		templates={"object/mobile/" .. model .. ".iff"},
		socialGroup="", faction="", pvpBitmask=NONE, creatureBitmask=NONE,
		optionsBitmask=INVULNERABLE + (walks and AIENABLED or CONVERSABLE) + (role == "examiner" and INTERESTING or 0),
		conversationTemplate=walks and "" or "bilbousa_wanted_dead_alive_or_otherwise",
		customAiMap=walks and "cityPatrol" or nil,
		baseXp=0, lootGroups={}, primaryWeapon="none", secondaryWeapon="none",
		primaryAttacks={}, secondaryAttacks={}
	}, "bilbousa_wanted_" .. role)
end
contact("examiner", "Nera Vos (Guild Claims Examiner)", "dressed_mercenary_elite_hum_f")
contact("kell", "Kell (Dockhand)", "dressed_spice_collective_miner_human_male_01")
contact("impostor", "Deputy Rusk (Claims Deputy)", "dressed_mercenary_destroyer_hum_m")
contact("widow", "A Quiet Mourner", "dressed_noble_human_female_04")
contact("doctor", "Dr. Ardo (Reconstruction Surgeon)", "dressed_doctor_trainer_human_female_01")
contact("broker", "Vallo Salk (Identity Broker)", "dressed_commoner_tatooine_bith_male_06")
contact("runner", "Q-17 Payment Courier", "dressed_spice_collective_courier_rodian_male_01", true)

CreatureTemplates:addCreatureTemplate(hutta_pirate_captain:new {
	customName="Bren Hask (Three Times Deceased)", randomNameType=NAME_TAG, randomNameTag=false,
	templates={"object/mobile/dressed_mercenary_elite_nikto_m.iff"},
	level=53, baseHAM=14600, baseHAMmax=15600, armor=0, chanceHit=0.42, damageMin=290, damageMax=360,
	socialGroup="", faction="", pvpBitmask=ATTACKABLE, creatureBitmask=NONE,
	optionsBitmask=AIENABLED, baseXp=0, lootGroups={}, conversationTemplate=""
}, "bilbousa_wanted_hask")
