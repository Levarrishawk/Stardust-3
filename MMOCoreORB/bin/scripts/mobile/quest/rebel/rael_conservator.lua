-- Hessa's public practice in Hanna City. Her condition depends on the visitor's return case.
local function post(id,name,model)
	CreatureTemplates:addCreatureTemplate(commoner:new {
		objectName="", customName=name, randomNameType=NAME_TAG, randomNameTag=false,
		templates={"object/mobile/dressed_"..model..".iff"},
		pvpBitmask=NONE, creatureBitmask=NONE, socialGroup="", faction="",
		optionsBitmask=INVULNERABLE + AIENABLED + CONVERSABLE + INTERESTING,
		conversationTemplate="crsc_rael_conservator",
		baseXp=0, lootGroups={}, primaryWeapon="none", secondaryWeapon="none",
		primaryAttacks={}, secondaryAttacks={}
	}, "crsc_rael_conservator_"..id)
end
post("hessa","Hessa Marrin (Conservator)","commoner_naboo_human_female_04")
post("apprentice","Neli Orra (Apprentice)","commoner_naboo_twilek_female_01")