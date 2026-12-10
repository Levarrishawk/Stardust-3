-- Public queue staff and passengers share the hall. The courier follows only her porter.
local function passenger(id,name,model)
	local talks = id == "clerk" or id == "transfer" or id == "usher"
	CreatureTemplates:addCreatureTemplate(commoner:new {
		objectName="", customName=name, randomNameType=NAME_TAG, randomNameTag=false,
		templates={"object/mobile/dressed_" .. model .. ".iff"},
		pvpBitmask=NONE, creatureBitmask=NONE, socialGroup="", faction="",
		optionsBitmask=INVULNERABLE + AIENABLED + (talks and CONVERSABLE + INTERESTING or 0),
		conversationTemplate=talks and "crsc_rael_bidder" or "", indoorConversationHeight=1.5,
		baseXp=0, lootGroups={}, primaryWeapon="none", secondaryWeapon="none",
		primaryAttacks={}, secondaryAttacks={},
	}, "crsc_rael_bidder_" .. id)
end
passenger("clerk","Baggage Clerk","brigade_technician_human_male_01")
passenger("transfer","Transfer Attendant","commoner_naboo_human_female_02")
passenger("usher","Foyer Usher","noble_rodian_male_01")
passenger("aunt","A Passenger","commoner_old_human_female_02")
passenger("student","A Passenger","commoner_naboo_human_male_01")
passenger("visitor","A Passenger","commoner_artisan_bith_male_01")
passenger("escort","A Transit Passenger","commoner_naboo_twilek_female_02")