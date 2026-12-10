-- The arrivals sale has its own cast. Cavo and Eri use their Level 1312 appearances.
local function sale(id,name,model)
	CreatureTemplates:addCreatureTemplate(commoner:new {
		objectName="", customName=name, randomNameType=NAME_TAG, randomNameTag=false,
		templates={"object/mobile/dressed_" .. model .. ".iff"},
		pvpBitmask=NONE, creatureBitmask=NONE, socialGroup="", faction="",
		optionsBitmask=INVULNERABLE + AIENABLED + CONVERSABLE + INTERESTING,
		conversationTemplate="crsc_rael_friends", indoorConversationHeight=1.5,
		baseXp=0, lootGroups={}, primaryWeapon="none", secondaryWeapon="none",
		primaryAttacks={}, secondaryAttacks={},
	}, "crsc_rael_friends_" .. id)
end

sale("brann","Brann Tal (Collection Booth)","brigade_technician_human_male_01")
sale("mira","Mira Sol (Seamstress)","commoner_tatooine_rodian_female_01")
sale("renn","Renn Daal (Music Tutor)","commoner_artisan_bith_male_01")
sale("eri","Eri (Courier)","commoner_naboo_twilek_female_02")
sale("cavo","Cavo Brin (Auctioneer)","noble_human_male_02")
sale("aide","Imperial Attendant","imperial_officer_f")
sale("buyer","A Commission Buyer","noble_rodian_male_01")
sale("mother","A Waiting Bidder","commoner_old_human_female_02")
sale("son","A Young Bidder","commoner_naboo_human_male_01")
sale("agent","A Shipping Agent","merchant_trainer_02")
