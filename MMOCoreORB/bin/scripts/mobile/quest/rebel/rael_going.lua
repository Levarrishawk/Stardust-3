-- West Departures. The audience watches the caller.
local function post(id,name,model,audience)
	CreatureTemplates:addCreatureTemplate(commoner:new {
		objectName="", customName=name, randomNameType=NAME_TAG, randomNameTag=false,
		templates={"object/mobile/dressed_"..model..".iff"},
		pvpBitmask=NONE, creatureBitmask=NONE, socialGroup="", faction="",
		optionsBitmask=INVULNERABLE + AIENABLED + (audience and 0 or CONVERSABLE + INTERESTING),
		indoorConversationHeight=1.5, conversationTemplate=audience and "" or "crsc_rael_going",
		baseXp=0, lootGroups={}, primaryWeapon="none", secondaryWeapon="none",
		primaryAttacks={}, secondaryAttacks={}
	}, "crsc_rael_going_"..id)
end
post("cavo","Cavo Brin (Sale Clerk)","noble_human_male_02")
post("vey","Superintendent Orlan Vey (Office of Returns)","diplomat_human_male_03")
post("buyer","A Commission Buyer","noble_rodian_male_01",true)
post("porter","An Off-Duty Porter","commoner_naboo_human_male_01",true)
post("dealer","A Silver Dealer","noble_human_female_04",true)
post("witness","A Woman with a Claim Ticket","commoner_old_human_female_02",true)
