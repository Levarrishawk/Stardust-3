-- Permanent non-combatants. Shared witnesses keep their original conversations.
local function contact(role, name, appearance, witness)
	CreatureTemplates:addCreatureTemplate(commoner:new {
		customName = name, randomNameType = NAME_TAG, randomNameTag = false,
		templates = {"object/mobile/" .. appearance .. ".iff"},
		socialGroup = "", faction = "", pvpBitmask = NONE, creatureBitmask = NONE,
		optionsBitmask = INVULNERABLE + CONVERSABLE + (witness and 0 or INTERESTING),
		conversationTemplate = "bilbousa_city_stories",
		baseXp = 0, lootGroups = {}, primaryWeapon = "none", secondaryWeapon = "none",
		primaryAttacks = {}, secondaryAttacks = {}
	}, "bilbousa_" .. role)
end

contact("bar_cashier", "Talla Vey (Cantina Cashier)", "dressed_criminal_smuggler_human_female_01")
contact("clone_customer", "Olo Tev (Disputed Account)", "dressed_commoner_tatooine_bith_male_06")
contact("customs_witness", "C4-L (Customs Observer)", "3po_protocol_droid_silver")
contact("speeder_owner", "Miri Daal (Stranded Courier)", "dressed_commoner_naboo_twilek_female_02", true)
contact("pay_runner", "Drenn Pavo (Bazaar Pay Runner)", "dressed_commoner_tatooine_nikto_male_07")
contact("changer", "Mava Noll (Bazaar Moneychanger)", "dressed_commoner_tatooine_rodian_female_01")
contact("cellarman", "Bilo (Cantina Cellarman)", "dressed_commoner_artisan_sullustan_male_01", true)
contact("steward", "Ossu (Hotel Room Service)", "dressed_commoner_tatooine_bith_male_06")
contact("old_cook", "Sava (Hotel Guest)", "dressed_noble_human_female_04", true)
contact("concierge", "Teni (Hotel Concierge)", "dressed_commoner_naboo_human_female_02")
contact("palace_chef", "Chef Tesk (Palace Kitchen)", "dressed_commoner_tatooine_ishitib_male_01")
contact("banquet_host", "Vurgo the Hutt (Banquet Host)", "borvo")
contact("banquet_recorder", "P7-R (Banquet Recorder)", "3po_protocol_droid_red")
