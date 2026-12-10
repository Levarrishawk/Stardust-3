-- A House Call. Public posts never move. Each walking tenant has one escort owner.
local function post(id,name,model,walking)
	CreatureTemplates:addCreatureTemplate(commoner:new {
		objectName="", customName=name, randomNameType=NAME_TAG, randomNameTag=false,
		templates={"object/mobile/dressed_"..model..".iff"},
		pvpBitmask=NONE, creatureBitmask=NONE, socialGroup="", faction="",
		optionsBitmask=INVULNERABLE + AIENABLED + (walking and 0 or CONVERSABLE + INTERESTING),
		indoorConversationHeight=1.5, conversationTemplate=walking and "" or "crsc_rael_house",
		baseXp=0, lootGroups={}, primaryWeapon="none", secondaryWeapon="none",
		primaryAttacks={}, secondaryAttacks={}
	}, "crsc_rael_house_"..id)
end
post("clerk","Personal Effects Clerk","commoner_naboo_human_female_05")
post("eri","Eri (Delivery Porter)","commoner_naboo_twilek_female_02")
post("inspector","Delivery Inspector","imperial_officer_f")
post("witness","Office Witness","noble_human_male_03")
post("agent","Relief Clerk","businessman_human_male_01")
post("school","School Volunteer","commoner_naboo_twilek_female_01")
post("wash","Laundry Porter","commoner_naboo_human_male_01")
post("osa","Osa Kord (Silversmith)","commoner_old_human_female_02")
post("vela","A Tenant","commoner_naboo_human_female_03",true)
post("jori","A Tenant","commoner_old_human_female_01",true)
post("senn","A Tenant","commoner_naboo_human_female_04",true)
