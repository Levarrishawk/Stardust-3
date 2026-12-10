-- Former employees waiting for private interviews in Mira Tane's relief office.
local function post(id,name,model)
	CreatureTemplates:addCreatureTemplate(commoner:new {
		objectName="", customName=name, randomNameType=NAME_TAG, randomNameTag=false,
		templates={"object/mobile/dressed_"..model..".iff"},
		pvpBitmask=NONE, creatureBitmask=NONE, socialGroup="", faction="",
		optionsBitmask=INVULNERABLE + AIENABLED + CONVERSABLE + INTERESTING,
		indoorConversationHeight=1.5, conversationTemplate="crsc_rael_character",
		baseXp=0, lootGroups={}, primaryWeapon="none", secondaryWeapon="none",
		primaryAttacks={}, secondaryAttacks={}
	}, "crsc_rael_character_"..id)
end
post("intake","Lysa Venn (Former Intake Clerk)","commoner_naboo_human_female_03")
post("release","Corren Daal (Former Release Officer)","noble_human_male_03")
post("pay","Seni Vaal (Former Pay Clerk)","commoner_naboo_twilek_female_01")