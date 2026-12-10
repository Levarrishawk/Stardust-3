-- Office of Returns, Orison
local function passenger(k,name,model)
	CreatureTemplates:addCreatureTemplate(commoner:new {
		objectName="",customName=name,randomNameType=NAME_TAG,randomNameTag=false,
		templates={"object/mobile/dressed_"..model..".iff"},
		pvpBitmask=NONE,creatureBitmask=NONE,socialGroup="",faction="",
		optionsBitmask=INVULNERABLE + AIENABLED,conversationTemplate="",
		baseXp=0,lootGroups={},primaryWeapon="none",secondaryWeapon="none",
		primaryAttacks={},secondaryAttacks={}
	},"crsc_rael_returns_"..k)
end
passenger("vey","Superintendent Orlan Vey","diplomat_human_male_03")
passenger("venn","Venn (Passenger)","commoner_naboo_human_male_01")
passenger("dal","Dal (Passenger)","commoner_naboo_human_female_04")
passenger("escort","Relief Crew","commoner_artisan_sullustan_male_01")
-- Local custody detail can engage Rebels on leave. No faction points or recurring loot.
CreatureTemplates:addCreatureTemplate(strong_mercenary:new {
	objectName="",customName="Orison Ship Guard",randomNameType=NAME_TAG,randomNameTag=false,
	templates={"object/mobile/dressed_stormtrooper_m.iff"},
	socialGroup="",faction="",pvpBitmask=ATTACKABLE,creatureBitmask=NONE,
	optionsBitmask=AIENABLED,baseXp=0,lootGroups={},conversationTemplate=""
},"crsc_rael_returns_guard")

CreatureTemplates:addCreatureTemplate(mercenary_elite:new {
	objectName="",customName="Orison Guard Captain",randomNameType=NAME_TAG,randomNameTag=false,
	templates={"object/mobile/dressed_imperial_officer_m_5.iff"},
	socialGroup="",faction="",pvpBitmask=ATTACKABLE,creatureBitmask=NONE,
	optionsBitmask=AIENABLED,baseXp=0,lootGroups={},conversationTemplate=""
},"crsc_rael_returns_captain")
