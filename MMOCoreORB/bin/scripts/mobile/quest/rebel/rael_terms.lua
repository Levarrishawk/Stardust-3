-- Only the auctioneer speaks. The three figures appear during playback.
local function post(id,name,model,recording)
	CreatureTemplates:addCreatureTemplate(commoner:new {
		objectName="", customName=name, randomNameType=NAME_TAG, randomNameTag=false,
		templates={"object/mobile/dressed_"..model..".iff"},
		pvpBitmask=NONE, creatureBitmask=NONE, socialGroup="", faction="",
		optionsBitmask=INVULNERABLE + AIENABLED + (recording and 0 or CONVERSABLE + INTERESTING),
		indoorConversationHeight=1.5, conversationTemplate=recording and "" or "crsc_rael_terms",
		baseXp=0, lootGroups={}, primaryWeapon="none", secondaryWeapon="none",
		primaryAttacks={}, secondaryAttacks={}
	}, "crsc_rael_terms_"..id)
end
post("cavo","Cavo Brin (After Hours)","noble_human_male_02")
post("bidder","Sale Recording - Losing Bidder","commoner_old_human_female_02",true)
post("porter","Sale Recording - Porter","commoner_naboo_twilek_female_02",true)
post("clerk","Sale Recording - Photographer","commoner_naboo_human_female_02",true)
