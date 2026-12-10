-- Personal effects department, Orison
local function passenger(k,name,model)
	CreatureTemplates:addCreatureTemplate(commoner:new {
		objectName="",customName=name,randomNameType=NAME_TAG,randomNameTag=false,
		templates={"object/mobile/dressed_"..model..".iff"},
		pvpBitmask=NONE,creatureBitmask=NONE,socialGroup="",faction="",
		optionsBitmask=INVULNERABLE + AIENABLED,conversationTemplate="",
		baseXp=0,lootGroups={},primaryWeapon="none",secondaryWeapon="none",
		primaryAttacks={},secondaryAttacks={}
	},"crsc_rael_accounted_"..k)
end
passenger("tessa","Tessa Kord (Recording Clerk)","noble_human_female_01")
passenger("brann","Brann Tal","brigade_technician_human_male_01")
passenger("hand","Collection Crew","commoner_naboo_human_male_01")
passenger("miner","Mine Shift Forewoman","commoner_naboo_human_female_04")
passenger("mate","Lift Fitter","commoner_artisan_sullustan_male_01")
-- Local custody detail can engage Rebels on leave. No faction points or recurring loot.
CreatureTemplates:addCreatureTemplate(strong_mercenary:new {
	objectName="",customName="Imperial Custody Detail",randomNameType=NAME_TAG,randomNameTag=false,
	templates={"object/mobile/dressed_stormtrooper_m.iff"},
	socialGroup="",faction="",pvpBitmask=ATTACKABLE,creatureBitmask=NONE,
	optionsBitmask=AIENABLED,baseXp=0,lootGroups={},conversationTemplate=""
},"crsc_rael_accounted_detail")
