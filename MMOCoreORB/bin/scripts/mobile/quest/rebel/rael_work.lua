-- Only the walking double leaves its post. The recovery detail uses the
-- campaign's existing no-loot Cargo Recovery Agent from A Receipt.
local function actor(role,name,model)
	local follows=role=="escort"
	CreatureTemplates:addCreatureTemplate(commoner:new {
		objectName="",customName=name,randomNameType=NAME_TAG,randomNameTag=false,
		templates={"object/mobile/dressed_"..model..".iff"},
		socialGroup="",faction="",pvpBitmask=NONE,creatureBitmask=NONE,
		optionsBitmask=INVULNERABLE + AIENABLED + (follows and 0 or CONVERSABLE) + (role=="eri" and INTERESTING or 0),
		conversationTemplate=follows and "" or "crsc_rael_work",indoorConversationHeight=1.5,
		baseXp=0,lootGroups={},primaryWeapon="none",secondaryWeapon="none",primaryAttacks={},secondaryAttacks={}
	},"crsc_rael_work_"..role)
end
actor("eri","Eri (Off-Duty Porter)","commoner_naboo_twilek_female_02")
actor("pilot","Fen (Arriving Pilot)","commoner_old_human_male_01")
actor("cook","Orri (Ship's Cook)","commoner_artisan_bith_male_01")
actor("tailor","Tem (Clothier)","commoner_naboo_twilek_female_01")
actor("mender","Sivi (Laundry Mender)","commoner_old_human_female_02")
actor("son","Pell (Cable Fitter)","brigade_technician_human_male_01")
actor("tenant","Dena (Former Tenant)","commoner_old_human_female_01")
actor("rigger","Lio (Salvage Rigger)","commoner_naboo_human_male_01")
actor("buyer","Vala (Visiting Tutor)","noble_human_female_04")
actor("dealer","Seal Dealer","noble_rodian_male_01")
actor("loader","Jor (Night Loader)","commoner_naboo_human_male_01")
actor("escort","Jor (Catching the Shuttle)","commoner_naboo_human_male_01")
actor("agent","Shift Shuttle Boarding Agent","commoner_naboo_human_female_05")
actor("vendor","Lis (Market Vendor)","commoner_naboo_human_female_03")
actor("collector","Detention Fee Collector","businessman_human_male_01")
actor("runner","Market Runner","commoner_naboo_twilek_female_01")
actor("registrar","Relief Registrar","commoner_naboo_human_female_04")
actor("parent","Tal Renn (Traveler)","commoner_old_human_male_01")
actor("crew","Tal Renn (Galley Hand)","commoner_naboo_human_male_01")
actor("valuator","Ness (Brass Buyer)","commoner_artisan_bith_male_01")
