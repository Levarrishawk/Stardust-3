-- Background cast. Movement uses explicit, local destinations from the port screenplay.
local function role(id, base, appearance, walking)
	CreatureTemplates:addCreatureTemplate(base:new {
		randomNameType = NAME_TAG, randomNameTag = false,
		templates = appearance, socialGroup = "", faction = "", pvpBitmask = NONE, creatureBitmask = NONE,
		optionsBitmask = walking and (INVULNERABLE + AIENABLED) or INVULNERABLE,
		customAiMap = walking and "cityPatrol" or nil, conversationTemplate = "",
		baseXp = 0, primaryWeapon = "none", secondaryWeapon = "none", primaryAttacks = {}, secondaryAttacks = {},
	}, "crsc_port_" .. id)
end

role("agent", commoner, {"object/mobile/dressed_businessman_human_male_01.iff", "object/mobile/dressed_commoner_naboo_human_female_02.iff"})
role("traveler", commoner, {"object/mobile/dressed_commoner_artisan_sullustan_male_01.iff"}, true)
role("arrival", commoner, {"object/mobile/dressed_commoner_tatooine_rodian_female_01.iff"}, true)
role("relative", commoner, {"object/mobile/dressed_noble_rodian_male_01.iff"})
role("dockhand", commoner, {"object/mobile/dressed_brigade_technician_human_female_01.iff", "object/mobile/dressed_commoner_artisan_sullustan_male_01.iff", "object/mobile/dressed_brigade_technician_human_male_01.iff"})
role("rating", commoner, {"object/mobile/dressed_imperial_officer_m_5.iff"})
role("courier", commoner, {"object/mobile/dressed_mercenary_messanger_hum_f.iff"})
role("astromech", r2, r2.templates, true)
role("lifter", cll8_binary_load_lifter, cll8_binary_load_lifter.templates, true)
role("dispatch_officer", commoner, {"object/mobile/dressed_imperial_officer_m_5.iff"}, true)
role("dispatch_pilot", commoner, {"object/mobile/dressed_stranded_imperial_pilot.iff"})
role("berth_trooper", commoner, {"object/mobile/dressed_stormtrooper_m.iff"})
role("baggage_droid", le_repair_droid, le_repair_droid.templates)
role("interpreter", protocol_droid_3po, {"object/mobile/3po_protocol_droid.iff"})
role("inspector", commoner, {"object/mobile/dressed_imperial_officer_f.iff"})
role("factor", commoner, {"object/mobile/dressed_merchant_trainer_02.iff"})
role("skipper", commoner, {"object/mobile/dressed_hiddendagger_pilot_f_01.iff"})

role("shift_hand", commoner, {
	"object/mobile/dressed_brigade_technician_human_female_01.iff",
	"object/mobile/dressed_brigade_technician_human_male_01.iff",
	"object/mobile/dressed_commoner_artisan_bith_male_01.iff",
	"object/mobile/dressed_commoner_artisan_sullustan_male_01.iff",
	"object/mobile/dressed_commoner_artisan_trandoshan_male_01.iff",
	"object/mobile/dressed_kobola_miner_human_female_01.iff",
	"object/mobile/dressed_kobola_miner_human_male_01.iff",
}, true)
