-- Cavo is the original auctioneer. These three figures appear only during playback.
local function post(id,name,model)
	CreatureTemplates:addCreatureTemplate(commoner:new {
		objectName="", customName=name, randomNameType=NAME_TAG, randomNameTag=false,
		templates={"object/mobile/dressed_"..model..".iff"},
		pvpBitmask=NONE, creatureBitmask=NONE, socialGroup="", faction="",
		optionsBitmask=INVULNERABLE + AIENABLED,
		conversationTemplate="",
		baseXp=0, lootGroups={}, primaryWeapon="none", secondaryWeapon="none",
		primaryAttacks={}, secondaryAttacks={}
	}, "crsc_rael_terms_"..id)
end
post("bidder","Sale Recording - Losing Bidder","commoner_old_human_female_02")
post("porter","Sale Recording - Porter","commoner_naboo_twilek_female_02")
post("clerk","Sale Recording - Photographer","commoner_naboo_human_female_02")
