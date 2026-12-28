-- Ordinary work clothes and public names. No armed or factional combatant spawns.
local function worker(key,name,model)
	CreatureTemplates:addCreatureTemplate(commoner:new{
		objectName="",customName=name,randomNameType=NAME_TAG,randomNameTag=false,
		templates={"object/mobile/dressed_"..model..".iff"},
		socialGroup="",faction="",pvpBitmask=NONE,creatureBitmask=NONE,
		optionsBitmask=INVULNERABLE+AIENABLED+CONVERSABLE,
		conversationTemplate="mora_restricted",baseXp=0,lootGroups={},
		primaryWeapon="none",secondaryWeapon="none",primaryAttacks={},secondaryAttacks={}
	},"mora_restricted_"..key)
end

worker("dera","Dera Salk (Transport Clerk)","commoner_naboo_human_female_06")
worker("marda","Marda Ceth (Cut Forewoman)","kobola_miner_human_female_01")
worker("ralo","Ralo Veyr (Sledge Driver)","commoner_naboo_human_male_04")
worker("ista","Ista Vern (Lift Fitter)","commoner_naboo_twilek_female_01")
