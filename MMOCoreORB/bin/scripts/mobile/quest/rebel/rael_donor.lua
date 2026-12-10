-- Foundation supper, Hanna City Hotel.
local function post(id,name,model)
	CreatureTemplates:addCreatureTemplate(commoner:new {
		objectName="", customName=name, randomNameType=NAME_TAG, randomNameTag=false,
		templates={"object/mobile/dressed_"..model..".iff"},
		pvpBitmask=NONE, creatureBitmask=NONE, socialGroup="", faction="",
		optionsBitmask=INVULNERABLE + AIENABLED + CONVERSABLE + INTERESTING,
		indoorConversationHeight=1.5, conversationTemplate="crsc_rael_donor",
		baseXp=0, lootGroups={}, primaryWeapon="none", secondaryWeapon="none",
		primaryAttacks={}, secondaryAttacks={}
	}, "crsc_rael_donor_"..id)
end
post("host","Tavi Noll (Supper Steward)","noble_twilek_female_01")
post("patron","Daro Venn (Foundation Patron)","noble_human_male_03")
post("clerk","Meret Dorn (Settlement Clerk)","commoner_naboo_human_female_05")
post("guest","Kel Onn (Silversmith)","noble_bothan_male_01")
post("singer","Sila Ren (Contralto)","noble_human_female_02")
