-- Hotel collections, Hanna City Hotel.
local function post(id,name,model)
	CreatureTemplates:addCreatureTemplate(commoner:new {
		objectName="", customName=name, randomNameType=NAME_TAG, randomNameTag=false,
		templates={"object/mobile/dressed_"..model..".iff"},
		pvpBitmask=NONE, creatureBitmask=NONE, socialGroup="", faction="",
		optionsBitmask=INVULNERABLE + AIENABLED + CONVERSABLE + INTERESTING,
		indoorConversationHeight=1.5, conversationTemplate="crsc_rael_chair",
		baseXp=0, lootGroups={}, primaryWeapon="none", secondaryWeapon="none",
		primaryAttacks={}, secondaryAttacks={}
	}, "crsc_rael_chair_"..id)
end
post("mover","Vennik Pell (Hotel Mover)","commoner_artisan_sullustan_male_01")
post("porter","Nola Brek (Hotel Porter)","commoner_naboo_human_female_02")
post("tessa","Collections Clerk","noble_human_female_01")
