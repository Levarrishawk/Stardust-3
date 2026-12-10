-- Private showing, Hanna City Hotel.
local function post(id,name,model)
	CreatureTemplates:addCreatureTemplate(commoner:new {
		objectName="", customName=name, randomNameType=NAME_TAG, randomNameTag=false,
		templates={"object/mobile/dressed_"..model..".iff"},
		pvpBitmask=NONE, creatureBitmask=NONE, socialGroup="", faction="",
		optionsBitmask=INVULNERABLE + AIENABLED + CONVERSABLE + INTERESTING,
		indoorConversationHeight=1.5, conversationTemplate="crsc_rael_listener",
		baseXp=0, lootGroups={}, primaryWeapon="none", secondaryWeapon="none",
		primaryAttacks={}, secondaryAttacks={}
	}, "crsc_rael_listener_"..id)
end
post("vey","Superintendent Orlan Vey (Office for the Return of Personal Effects)","diplomat_human_male_03")
post("usher","Lenn Ardo (Showing Usher)","commoner_naboo_human_male_04")
post("seller","Ila Senn (Stationer)","noble_human_female_04")
post("guest","Pellin Vos (Printer)","noble_human_male_01")
post("accompanist","The Accompanist","noble_human_female_01")
