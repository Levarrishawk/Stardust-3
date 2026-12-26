-- No respawns, social assists, harvesting or loot from replaying the locks.
local function contact(role, name, model)
	CreatureTemplates:addCreatureTemplate(commoner:new {
		customName=name, randomNameType=NAME_TAG, randomNameTag=false,
		templates={"object/mobile/" .. model .. ".iff"},
		socialGroup="", faction="", pvpBitmask=NONE, creatureBitmask=NONE,
		optionsBitmask=INVULNERABLE + CONVERSABLE, conversationTemplate="bilbousa_the_price_of_spice",
		baseXp=0, lootGroups={}, primaryWeapon="none", secondaryWeapon="none",
		primaryAttacks={}, secondaryAttacks={}
	}, "bilbousa_spice_" .. role)
end
contact("vendor", "Tova Rel (Tea Merchant)", "dressed_commoner_naboo_twilek_female_02")
contact("witness", "Iri Vale (Relief Driver)", "dressed_commoner_naboo_human_female_02")

local function defender(role, name, model, level, health, damage, spider)
	local parent = spider and hutta_marsh_spider or hutta_pirate_captain
	CreatureTemplates:addCreatureTemplate(parent:new {
		customName=name, randomNameType=NAME_TAG, randomNameTag=false,
		templates={"object/mobile/" .. model .. ".iff"},
		level=level, baseHAM=health, baseHAMmax=health+1000, armor=0,
		chanceHit=0.40, damageMin=damage, damageMax=damage+55,
		socialGroup="", faction="", pvpBitmask=ATTACKABLE, creatureBitmask=NONE,
		optionsBitmask=AIENABLED, baseXp=0, lootGroups={}, meatAmount=0,
		hideAmount=0, boneAmount=0, tamingChance=0, conversationTemplate=""
	}, "bilbousa_spice_" .. role)
end
defender("brood", "a Blue Wake brood mother", "hermit_spider_hue", 50, 14600, 295, true)
defender("skitter", "a sump skitterer", "hermit_spider_hue", 31, 6100, 180, true)
defender("captain", "a saltwater pirate captain", "dressed_mercenary_destroyer_wee_m", 55, 18200, 310)
defender("collector", "a cartel collector", "dressed_mercenary_elite_nikto_m", 43, 9600, 250)
defender("gunner", "a cartel sharpshooter", "dressed_mercenary_elite_rod_m", 38, 8100, 220)
