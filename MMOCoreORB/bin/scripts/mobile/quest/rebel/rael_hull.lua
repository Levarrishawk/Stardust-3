-- The former shift crew on Lok.
local function post(id,name,model)
	CreatureTemplates:addCreatureTemplate(commoner:new {
		objectName="", customName=name, randomNameType=NAME_TAG, randomNameTag=false,
		templates={"object/mobile/dressed_"..model..".iff"},
		pvpBitmask=NONE, creatureBitmask=NONE, socialGroup="", faction="",
		optionsBitmask=INVULNERABLE + AIENABLED + CONVERSABLE + INTERESTING,
		indoorConversationHeight=1.5, conversationTemplate="crsc_rael_hull",
		baseXp=0, lootGroups={}, primaryWeapon="none", secondaryWeapon="none",
		primaryAttacks={}, secondaryAttacks={}
	}, "crsc_rael_hull_"..id)
end
post("mate","Daro Fenn (Former Deckhand)","commoner_artisan_sullustan_male_01")
post("guide","Ina Pell (Former Purser)","commoner_naboo_human_female_04")

local function salvager(id,name,base)
	CreatureTemplates:addCreatureTemplate(base:new {
		objectName="", customName=name, randomNameType=NAME_TAG, randomNameTag=false,
		socialGroup="", faction="", pvpBitmask=ATTACKABLE, creatureBitmask=NONE,
		baseXp=0, lootGroups={}, conversationTemplate=""
	}, "crsc_rael_hull_"..id)
end
salvager("breaker","Hull Stripper",strong_mercenary)
salvager("boss","Salvage Gang Boss",mercenary_elite)
