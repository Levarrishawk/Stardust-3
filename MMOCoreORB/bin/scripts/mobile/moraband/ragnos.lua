-- Bex remains at her Ministry post. Otta answers the survey channel.
local function staff(key,name,base,model)
	CreatureTemplates:addCreatureTemplate(base:new {
		objectName="",customName=name,randomNameType=NAME_TAG,randomNameTag=false,
		templates={"object/mobile/"..model..".iff"},
		socialGroup="",faction="",pvpBitmask=NONE,creatureBitmask=NONE,
		optionsBitmask=INVULNERABLE+AIENABLED+CONVERSABLE+INTERESTING,
		conversationTemplate="mora_ragnos",baseXp=0,lootGroups={},
		primaryWeapon="none",secondaryWeapon="none",primaryAttacks={},secondaryAttacks={}
	},"mora_ragnos_"..key)
end

staff("tallis","Tallis Ruun (Civilian Herald)",commoner,"dressed_commoner_naboo_human_male_07")
staff("later","L8-R 'Later' (Freight Coordinator)",helper_r2_unit,"r5")
