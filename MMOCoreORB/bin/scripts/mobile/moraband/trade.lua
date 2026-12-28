local function contact(key,name,model)
	CreatureTemplates:addCreatureTemplate(commoner:new {
		objectName="",customName=name,randomNameType=NAME_TAG,randomNameTag=false,
		templates={"object/mobile/"..model..".iff"},
		socialGroup="",faction="",pvpBitmask=NONE,creatureBitmask=NONE,
		optionsBitmask=INVULNERABLE+AIENABLED+CONVERSABLE,
		conversationTemplate="mora_trade",baseXp=0,lootGroups={},
		primaryWeapon="none",secondaryWeapon="none",primaryAttacks={},secondaryAttacks={}
	},"mora_trade_"..key)
end

contact("malk","Brin Malk (Factor)","dressed_commoner_naboo_human_male_07")
contact("pevra","Pevra (Packer)","dressed_commoner_naboo_twilek_female_01")
contact("dela","Dela Henn (Carrier)","dressed_commoner_naboo_human_female_03")

-- Only the optional challenge at the weigh post uses these two hires.
local function guard(i,model)
	CreatureTemplates:addCreatureTemplate(model:new {
		customName="a hired freight guard",randomNameType=NAME_TAG,randomNameTag=false,
		socialGroup="",faction="",pvpBitmask=ATTACKABLE,creatureBitmask=NONE,
		optionsBitmask=AIENABLED,baseXp=0,lootGroups={},
		conversationTemplate=""
	},"mora_trade_guard"..i)
end
guard(1,moraband_tomb_robber)
guard(2,moraband_relic_smuggler)
