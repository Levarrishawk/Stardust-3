-- One shift at the Imperial Archaeological Repository. These are civilian posts.
local function employee(key,name,model,background)
	local base=model and commoner or protocol_droid_3po
	CreatureTemplates:addCreatureTemplate(base:new {
		objectName="",customName=name,randomNameType=NAME_TAG,randomNameTag=false,
		templates=model and {"object/mobile/dressed_"..model..".iff"} or base.templates,
		socialGroup="",faction="",pvpBitmask=NONE,creatureBitmask=NONE,
		optionsBitmask=INVULNERABLE+AIENABLED+(background and 0 or CONVERSABLE)
			+((key=="iri" or key=="talla") and INTERESTING or 0),
		conversationTemplate=background and "" or "mora_repository",
		baseXp=0,lootGroups={},primaryWeapon="none",secondaryWeapon="none",
		primaryAttacks={},secondaryAttacks={}
	},"mora_repo_"..key)
end

employee("iri","Iri Dast (Intake Registrar)","commoner_naboo_human_female_04")
employee("q6","Q6-M (Repository Stores)")
employee("talla","Talla Dey (Conservator)","commoner_old_zabrak_female_02")
employee("holl","Holl Brenn (Galley Steward)","chef_trainer_devaronian_male_01")
employee("aide","Quarantine Aide","brigade_technician_human_female_01",true)
employee("pupil","Conservation Apprentice","commoner_artisan_trandoshan_male_01",true)
employee("aven","Aven Pellis (Epigrapher)","commoner_old_twilek_male_01")
employee("senna","Senna Rit (Field Surveyor)","commoner_naboo_moncal_female_01")
employee("runner","Returns Clerk","brigade_technician_human_male_01",true)
employee("nul","Sergeant Nul (Custody Officer)","imperial_officer_m_4")
employee("guard","Repository Records Guard","imperial_officer_f",true)
employee("orsen","Leth Orsen (Deputy Curator)","noble_old_human_female_01")
employee("mett","Mett Soro (Salvage Broker)","criminal_smuggler_human_male_01")
