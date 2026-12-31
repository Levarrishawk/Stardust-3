-- Kaas world snapshot. One independent definition for each placed object type.
-- Original gameplay overrides are local to these copies. Keep interior prop templates shared.

do
	local shared_kaas_temple_blueleaf = SharedBuildingObjectTemplate:new {
		clientTemplateFileName = "object/building/kaas/shared_kaas_temple_blueleaf.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_temple_blueleaf, "object/building/kaas/shared_kaas_temple_blueleaf.iff")

	local kaas_temple_blueleaf = shared_kaas_temple_blueleaf:new {}
	ObjectTemplates:addTemplate(kaas_temple_blueleaf, "object/building/kaas/kaas_temple_blueleaf.iff")
end

do
	local shared_kaas_dark_enclave = SharedBuildingObjectTemplate:new {
		clientTemplateFileName = "object/building/kaas/shared_kaas_dark_enclave.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_dark_enclave, "object/building/kaas/shared_kaas_dark_enclave.iff")

	local kaas_dark_enclave = shared_kaas_dark_enclave:new {
		containerComponent = "EnclaveContainerComponent",
		planetMapCategory = "cloningfacility",
		templateType = CLONINGBUILDING,
		facilityType = CLONER_DARK_JEDI_ONLY,

		spawningPoints = {
			{ x = -39, z = -43, y = -31, ow = -0.706572, ox = 0, oz = 0, oy = 0.707641, cellid = 9 }
		},

		childObjects = {
			{templateFile = "object/tangible/terminal/terminal_dark_enclave_voting.iff", x = -2.5, z = -43.42, y = -56.14, ow = 1, ox = 0, oy = 0, oz = 0, cellid = 17, containmentType = -1},
			{templateFile = "object/tangible/terminal/terminal_dark_enclave_challenge.iff", x = 2.5, z = -43.42, y = -56.14, ow = 1, ox = 0, oy = 0, oz = 0, cellid = 17, containmentType = -1},
		},
	}
	ObjectTemplates:addTemplate(kaas_dark_enclave, "object/building/kaas/kaas_dark_enclave.iff")
end

do
	local shared_kaas_imperial_police_station = SharedBuildingObjectTemplate:new {
		clientTemplateFileName = "object/building/kaas/shared_kaas_imperial_police_station.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_imperial_police_station, "object/building/kaas/shared_kaas_imperial_police_station.iff")

	local kaas_imperial_police_station = shared_kaas_imperial_police_station:new {}
	ObjectTemplates:addTemplate(kaas_imperial_police_station, "object/building/kaas/kaas_imperial_police_station.iff")
end

do
	local shared_kaas_imperial_cloner = SharedBuildingObjectTemplate:new {
		clientTemplateFileName = "object/building/kaas/shared_kaas_imperial_cloner.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_imperial_cloner, "object/building/kaas/shared_kaas_imperial_cloner.iff")

	local kaas_imperial_cloner = shared_kaas_imperial_cloner:new {
		planetMapCategory = "cloningfacility",

		skillMods = {
			{"private_medical_rating", 100}
		},

		childObjects = {
			{templateFile = "object/tangible/terminal/terminal_insurance.iff", x = -5.44277, z = 0.125266, y = -3.60645, ox = 0, oy = 0.709055, oz = 0, ow = 0.705153, cellid = 6, containmentType = -1},
			{templateFile = "object/tangible/terminal/terminal_cloning.iff", x = -0.0543332, z = 0.125265, y = -5.83956, ox = 0, oy = -0.0252584, oz = 0, ow = 0.999681, cellid = 3, containmentType = -1}
		},

		spawningPoints = {
			{ x = 3.61815, z = 0.125266, y = -3.75189, ow = -0.705876, ox = 0, oz = 0, oy = 0.708336, cellid = 5 },
			{ x = 3.21398, z = 0.125266, y = 1.75308, ow = 0.717618, ox = 0, oz = 0, oy = -0.696437, cellid = 4 }
		},
		templateType = CLONINGBUILDING
	}
	ObjectTemplates:addTemplate(kaas_imperial_cloner, "object/building/kaas/kaas_imperial_cloner.iff")
end

do
	local shared_kaas_detachment_hq = SharedBuildingObjectTemplate:new {
		clientTemplateFileName = "object/building/kaas/shared_kaas_detachment_hq.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_detachment_hq, "object/building/kaas/shared_kaas_detachment_hq.iff")

	local kaas_detachment_hq = shared_kaas_detachment_hq:new {}
	ObjectTemplates:addTemplate(kaas_detachment_hq, "object/building/kaas/kaas_detachment_hq.iff")
end

do
	local shared_kaas_weapons_research_bunker = SharedBuildingObjectTemplate:new {
		clientTemplateFileName = "object/building/kaas/shared_kaas_weapons_research_bunker.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_weapons_research_bunker, "object/building/kaas/shared_kaas_weapons_research_bunker.iff")

	local kaas_weapons_research_bunker = shared_kaas_weapons_research_bunker:new {
		gameObjectType = 515,
		pvpStatusBitmask = 0,
		dataObjectComponent = "DestructibleBuildingDataComponent",
		alwaysPublic = 1,
		factionBaseType = 2,
	}
	ObjectTemplates:addTemplate(kaas_weapons_research_bunker, "object/building/kaas/kaas_weapons_research_bunker.iff")
end

do
	local shared_kaas_temple_exar_kun = SharedBuildingObjectTemplate:new {
		clientTemplateFileName = "object/building/kaas/shared_kaas_temple_exar_kun.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_temple_exar_kun, "object/building/kaas/shared_kaas_temple_exar_kun.iff")

	local kaas_temple_exar_kun = shared_kaas_temple_exar_kun:new {}
	ObjectTemplates:addTemplate(kaas_temple_exar_kun, "object/building/kaas/kaas_temple_exar_kun.iff")
end

do
	local shared_kaas_bunker_mad_bio = SharedBuildingObjectTemplate:new {
		clientTemplateFileName = "object/building/kaas/shared_kaas_bunker_mad_bio.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_bunker_mad_bio, "object/building/kaas/shared_kaas_bunker_mad_bio.iff")

	local kaas_bunker_mad_bio = shared_kaas_bunker_mad_bio:new {
		ejectionPoint = {-66, -23}
	}
	ObjectTemplates:addTemplate(kaas_bunker_mad_bio, "object/building/kaas/kaas_bunker_mad_bio.iff")
end

do
	local shared_kaas_cave_01 = SharedBuildingObjectTemplate:new {
		clientTemplateFileName = "object/building/kaas/shared_kaas_cave_01.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_cave_01, "object/building/kaas/shared_kaas_cave_01.iff")

	local kaas_cave_01 = shared_kaas_cave_01:new {}
	ObjectTemplates:addTemplate(kaas_cave_01, "object/building/kaas/kaas_cave_01.iff")
end

do
	local shared_kaas_outpost_starport = SharedBuildingObjectTemplate:new {
		clientTemplateFileName = "object/building/kaas/shared_kaas_outpost_starport.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_outpost_starport, "object/building/kaas/shared_kaas_outpost_starport.iff")

	local kaas_outpost_starport = shared_kaas_outpost_starport:new {
		gameObjectType = 521,
		planetMapCategory = "starport",
		childObjects = {
			{templateFile = "object/tangible/terminal/terminal_travel.iff", x = -3.12, z = 0.14659503, y = -17.57, ox = 0, oy = 0.707107, oz = 0, ow = -0.707107, cellid = 1, containmentType = -1},
			{templateFile = "object/tangible/travel/ticket_collector/ticket_collector.iff", x = 1, z = 0, y = -10, ox = 0, oy = 0, oz = 0, ow = 1, cellid = -1, containmentType = -1},
			{templateFile = "object/mobile/player_transport.iff", x = 0, z = 7, y = 0, ox = 0, oy = 0.707107, oz = 0, ow = 0.707107, cellid = -1, containmentType = -1}
		}
	}
	ObjectTemplates:addTemplate(kaas_outpost_starport, "object/building/kaas/kaas_outpost_starport.iff")
end

do
	local shared_kaas_skyscraper_corellia_style_02 = SharedBuildingObjectTemplate:new {
		clientTemplateFileName = "object/building/kaas/shared_kaas_skyscraper_corellia_style_02.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_skyscraper_corellia_style_02, "object/building/kaas/shared_kaas_skyscraper_corellia_style_02.iff")

	local kaas_skyscraper_corellia_style_02 = shared_kaas_skyscraper_corellia_style_02:new {}
	ObjectTemplates:addTemplate(kaas_skyscraper_corellia_style_02, "object/building/kaas/kaas_skyscraper_corellia_style_02.iff")
end

do
	local shared_kaas_skyscraper_corellia_style_03 = SharedBuildingObjectTemplate:new {
		clientTemplateFileName = "object/building/kaas/shared_kaas_skyscraper_corellia_style_03.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_skyscraper_corellia_style_03, "object/building/kaas/shared_kaas_skyscraper_corellia_style_03.iff")

	local kaas_skyscraper_corellia_style_03 = shared_kaas_skyscraper_corellia_style_03:new {}
	ObjectTemplates:addTemplate(kaas_skyscraper_corellia_style_03, "object/building/kaas/kaas_skyscraper_corellia_style_03.iff")
end

do
	local shared_kaas_temple_ancient_ruined = SharedStaticObjectTemplate:new {
		clientTemplateFileName = "object/static/kaas/shared_kaas_temple_ancient_ruined.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_temple_ancient_ruined, "object/static/kaas/shared_kaas_temple_ancient_ruined.iff")

	local kaas_temple_ancient_ruined = shared_kaas_temple_ancient_ruined:new {}
	ObjectTemplates:addTemplate(kaas_temple_ancient_ruined, "object/static/kaas/kaas_temple_ancient_ruined.iff")
end

do
	local shared_kaas_obelisk_s01 = SharedStaticObjectTemplate:new {
		clientTemplateFileName = "object/static/kaas/shared_kaas_obelisk_s01.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_obelisk_s01, "object/static/kaas/shared_kaas_obelisk_s01.iff")

	local kaas_obelisk_s01 = shared_kaas_obelisk_s01:new {}
	ObjectTemplates:addTemplate(kaas_obelisk_s01, "object/static/kaas/kaas_obelisk_s01.iff")
end

do
	local shared_kaas_jedi_temple_pillar_med = SharedStaticObjectTemplate:new {
		clientTemplateFileName = "object/static/kaas/shared_kaas_jedi_temple_pillar_med.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_jedi_temple_pillar_med, "object/static/kaas/shared_kaas_jedi_temple_pillar_med.iff")

	local kaas_jedi_temple_pillar_med = shared_kaas_jedi_temple_pillar_med:new {}
	ObjectTemplates:addTemplate(kaas_jedi_temple_pillar_med, "object/static/kaas/kaas_jedi_temple_pillar_med.iff")
end

do
	local shared_kaas_jedi_temple_pillar_base = SharedStaticObjectTemplate:new {
		clientTemplateFileName = "object/static/kaas/shared_kaas_jedi_temple_pillar_base.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_jedi_temple_pillar_base, "object/static/kaas/shared_kaas_jedi_temple_pillar_base.iff")

	local kaas_jedi_temple_pillar_base = shared_kaas_jedi_temple_pillar_base:new {}
	ObjectTemplates:addTemplate(kaas_jedi_temple_pillar_base, "object/static/kaas/kaas_jedi_temple_pillar_base.iff")
end

do
	local shared_kaas_jedi_temple_altar = SharedStaticObjectTemplate:new {
		clientTemplateFileName = "object/static/kaas/shared_kaas_jedi_temple_altar.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_jedi_temple_altar, "object/static/kaas/shared_kaas_jedi_temple_altar.iff")

	local kaas_jedi_temple_altar = shared_kaas_jedi_temple_altar:new {}
	ObjectTemplates:addTemplate(kaas_jedi_temple_altar, "object/static/kaas/kaas_jedi_temple_altar.iff")
end

do
	local shared_kaas_jedi_temple_pillar_fallen = SharedStaticObjectTemplate:new {
		clientTemplateFileName = "object/static/kaas/shared_kaas_jedi_temple_pillar_fallen.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_jedi_temple_pillar_fallen, "object/static/kaas/shared_kaas_jedi_temple_pillar_fallen.iff")

	local kaas_jedi_temple_pillar_fallen = shared_kaas_jedi_temple_pillar_fallen:new {}
	ObjectTemplates:addTemplate(kaas_jedi_temple_pillar_fallen, "object/static/kaas/kaas_jedi_temple_pillar_fallen.iff")
end

do
	local shared_kaas_jedi_temple_pillar = SharedStaticObjectTemplate:new {
		clientTemplateFileName = "object/static/kaas/shared_kaas_jedi_temple_pillar.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_jedi_temple_pillar, "object/static/kaas/shared_kaas_jedi_temple_pillar.iff")

	local kaas_jedi_temple_pillar = shared_kaas_jedi_temple_pillar:new {}
	ObjectTemplates:addTemplate(kaas_jedi_temple_pillar, "object/static/kaas/kaas_jedi_temple_pillar.iff")
end

do
	local shared_kaas_jedi_temple_pillar_sm = SharedStaticObjectTemplate:new {
		clientTemplateFileName = "object/static/kaas/shared_kaas_jedi_temple_pillar_sm.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_jedi_temple_pillar_sm, "object/static/kaas/shared_kaas_jedi_temple_pillar_sm.iff")

	local kaas_jedi_temple_pillar_sm = shared_kaas_jedi_temple_pillar_sm:new {}
	ObjectTemplates:addTemplate(kaas_jedi_temple_pillar_sm, "object/static/kaas/kaas_jedi_temple_pillar_sm.iff")
end

do
	local shared_kaas_jedi_wall_1 = SharedStaticObjectTemplate:new {
		clientTemplateFileName = "object/static/kaas/shared_kaas_jedi_wall_1.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_jedi_wall_1, "object/static/kaas/shared_kaas_jedi_wall_1.iff")

	local kaas_jedi_wall_1 = shared_kaas_jedi_wall_1:new {}
	ObjectTemplates:addTemplate(kaas_jedi_wall_1, "object/static/kaas/kaas_jedi_wall_1.iff")
end

do
	local shared_kaas_jedi_wall_2 = SharedStaticObjectTemplate:new {
		clientTemplateFileName = "object/static/kaas/shared_kaas_jedi_wall_2.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_jedi_wall_2, "object/static/kaas/shared_kaas_jedi_wall_2.iff")

	local kaas_jedi_wall_2 = shared_kaas_jedi_wall_2:new {}
	ObjectTemplates:addTemplate(kaas_jedi_wall_2, "object/static/kaas/kaas_jedi_wall_2.iff")
end

do
	local shared_kaas_debris_deathstar_conduit = SharedStaticObjectTemplate:new {
		clientTemplateFileName = "object/static/kaas/shared_kaas_debris_deathstar_conduit.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_debris_deathstar_conduit, "object/static/kaas/shared_kaas_debris_deathstar_conduit.iff")

	local kaas_debris_deathstar_conduit = shared_kaas_debris_deathstar_conduit:new {}
	ObjectTemplates:addTemplate(kaas_debris_deathstar_conduit, "object/static/kaas/kaas_debris_deathstar_conduit.iff")
end

do
	local shared_kaas_ruined_bank = SharedBuildingObjectTemplate:new {
		clientTemplateFileName = "object/static/kaas/shared_kaas_ruined_bank.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_ruined_bank, "object/static/kaas/shared_kaas_ruined_bank.iff")

	local kaas_ruined_bank = shared_kaas_ruined_bank:new {}
	ObjectTemplates:addTemplate(kaas_ruined_bank, "object/static/kaas/kaas_ruined_bank.iff")
end

do
	local shared_kaas_ruined_cloning_facility = SharedBuildingObjectTemplate:new {
		clientTemplateFileName = "object/static/kaas/shared_kaas_ruined_cloning_facility.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_ruined_cloning_facility, "object/static/kaas/shared_kaas_ruined_cloning_facility.iff")

	local kaas_ruined_cloning_facility = shared_kaas_ruined_cloning_facility:new {}
	ObjectTemplates:addTemplate(kaas_ruined_cloning_facility, "object/static/kaas/kaas_ruined_cloning_facility.iff")
end

do
	local shared_kaas_ruined_hospital = SharedBuildingObjectTemplate:new {
		clientTemplateFileName = "object/static/kaas/shared_kaas_ruined_hospital.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_ruined_hospital, "object/static/kaas/shared_kaas_ruined_hospital.iff")

	local kaas_ruined_hospital = shared_kaas_ruined_hospital:new {}
	ObjectTemplates:addTemplate(kaas_ruined_hospital, "object/static/kaas/kaas_ruined_hospital.iff")
end

do
	local shared_kaas_ruined_theater = SharedBuildingObjectTemplate:new {
		clientTemplateFileName = "object/static/kaas/shared_kaas_ruined_theater.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_ruined_theater, "object/static/kaas/shared_kaas_ruined_theater.iff")

	local kaas_ruined_theater = shared_kaas_ruined_theater:new {}
	ObjectTemplates:addTemplate(kaas_ruined_theater, "object/static/kaas/kaas_ruined_theater.iff")
end

do
	local shared_kaas_ruined_shuttleport = SharedBuildingObjectTemplate:new {
		clientTemplateFileName = "object/static/kaas/shared_kaas_ruined_shuttleport.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_ruined_shuttleport, "object/static/kaas/shared_kaas_ruined_shuttleport.iff")

	local kaas_ruined_shuttleport = shared_kaas_ruined_shuttleport:new {}
	ObjectTemplates:addTemplate(kaas_ruined_shuttleport, "object/static/kaas/kaas_ruined_shuttleport.iff")
end

do
	local shared_kaas_ruined_garage = SharedBuildingObjectTemplate:new {
		clientTemplateFileName = "object/static/kaas/shared_kaas_ruined_garage.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_ruined_garage, "object/static/kaas/shared_kaas_ruined_garage.iff")

	local kaas_ruined_garage = shared_kaas_ruined_garage:new {}
	ObjectTemplates:addTemplate(kaas_ruined_garage, "object/static/kaas/kaas_ruined_garage.iff")
end

do
	local shared_kaas_ruined_starport = SharedBuildingObjectTemplate:new {
		clientTemplateFileName = "object/static/kaas/shared_kaas_ruined_starport.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_ruined_starport, "object/static/kaas/shared_kaas_ruined_starport.iff")

	local kaas_ruined_starport = shared_kaas_ruined_starport:new {}
	ObjectTemplates:addTemplate(kaas_ruined_starport, "object/static/kaas/kaas_ruined_starport.iff")
end

do
	local shared_kaas_ruined_capitol = SharedBuildingObjectTemplate:new {
		clientTemplateFileName = "object/static/kaas/shared_kaas_ruined_capitol.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_ruined_capitol, "object/static/kaas/shared_kaas_ruined_capitol.iff")

	local kaas_ruined_capitol = shared_kaas_ruined_capitol:new {}
	ObjectTemplates:addTemplate(kaas_ruined_capitol, "object/static/kaas/kaas_ruined_capitol.iff")
end

do
	local shared_kaas_ruined_block_building_64x32_01 = SharedBuildingObjectTemplate:new {
		clientTemplateFileName = "object/static/kaas/shared_kaas_ruined_block_building_64x32_01.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_ruined_block_building_64x32_01, "object/static/kaas/shared_kaas_ruined_block_building_64x32_01.iff")

	local kaas_ruined_block_building_64x32_01 = shared_kaas_ruined_block_building_64x32_01:new {}
	ObjectTemplates:addTemplate(kaas_ruined_block_building_64x32_01, "object/static/kaas/kaas_ruined_block_building_64x32_01.iff")
end

do
	local shared_kaas_ruined_guild_commerce = SharedBuildingObjectTemplate:new {
		clientTemplateFileName = "object/static/kaas/shared_kaas_ruined_guild_commerce.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_ruined_guild_commerce, "object/static/kaas/shared_kaas_ruined_guild_commerce.iff")

	local kaas_ruined_guild_commerce = shared_kaas_ruined_guild_commerce:new {}
	ObjectTemplates:addTemplate(kaas_ruined_guild_commerce, "object/static/kaas/kaas_ruined_guild_commerce.iff")
end

do
	local shared_kaas_ruined_chunk_01 = SharedBuildingObjectTemplate:new {
		clientTemplateFileName = "object/static/kaas/shared_kaas_ruined_chunk_01.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_ruined_chunk_01, "object/static/kaas/shared_kaas_ruined_chunk_01.iff")

	local kaas_ruined_chunk_01 = shared_kaas_ruined_chunk_01:new {}
	ObjectTemplates:addTemplate(kaas_ruined_chunk_01, "object/static/kaas/kaas_ruined_chunk_01.iff")
end

do
	local shared_kaas_ruined_chunk_02 = SharedBuildingObjectTemplate:new {
		clientTemplateFileName = "object/static/kaas/shared_kaas_ruined_chunk_02.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_ruined_chunk_02, "object/static/kaas/shared_kaas_ruined_chunk_02.iff")

	local kaas_ruined_chunk_02 = shared_kaas_ruined_chunk_02:new {}
	ObjectTemplates:addTemplate(kaas_ruined_chunk_02, "object/static/kaas/kaas_ruined_chunk_02.iff")
end

do
	local shared_kaas_ruined_chunk_03 = SharedBuildingObjectTemplate:new {
		clientTemplateFileName = "object/static/kaas/shared_kaas_ruined_chunk_03.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_ruined_chunk_03, "object/static/kaas/shared_kaas_ruined_chunk_03.iff")

	local kaas_ruined_chunk_03 = shared_kaas_ruined_chunk_03:new {}
	ObjectTemplates:addTemplate(kaas_ruined_chunk_03, "object/static/kaas/kaas_ruined_chunk_03.iff")
end

do
	local shared_kaas_ruined_chunk_05 = SharedBuildingObjectTemplate:new {
		clientTemplateFileName = "object/static/kaas/shared_kaas_ruined_chunk_05.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_ruined_chunk_05, "object/static/kaas/shared_kaas_ruined_chunk_05.iff")

	local kaas_ruined_chunk_05 = shared_kaas_ruined_chunk_05:new {}
	ObjectTemplates:addTemplate(kaas_ruined_chunk_05, "object/static/kaas/kaas_ruined_chunk_05.iff")
end

do
	local shared_kaas_ruined_block_building_64x32_02 = SharedBuildingObjectTemplate:new {
		clientTemplateFileName = "object/static/kaas/shared_kaas_ruined_block_building_64x32_02.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_ruined_block_building_64x32_02, "object/static/kaas/shared_kaas_ruined_block_building_64x32_02.iff")

	local kaas_ruined_block_building_64x32_02 = shared_kaas_ruined_block_building_64x32_02:new {}
	ObjectTemplates:addTemplate(kaas_ruined_block_building_64x32_02, "object/static/kaas/kaas_ruined_block_building_64x32_02.iff")
end

do
	local shared_kaas_ruined_block_building_32x16_02 = SharedBuildingObjectTemplate:new {
		clientTemplateFileName = "object/static/kaas/shared_kaas_ruined_block_building_32x16_02.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_ruined_block_building_32x16_02, "object/static/kaas/shared_kaas_ruined_block_building_32x16_02.iff")

	local kaas_ruined_block_building_32x16_02 = shared_kaas_ruined_block_building_32x16_02:new {}
	ObjectTemplates:addTemplate(kaas_ruined_block_building_32x16_02, "object/static/kaas/kaas_ruined_block_building_32x16_02.iff")
end

do
	local shared_kaas_ruined_block_building_32x16_s03 = SharedBuildingObjectTemplate:new {
		clientTemplateFileName = "object/static/kaas/shared_kaas_ruined_block_building_32x16_s03.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_ruined_block_building_32x16_s03, "object/static/kaas/shared_kaas_ruined_block_building_32x16_s03.iff")

	local kaas_ruined_block_building_32x16_s03 = shared_kaas_ruined_block_building_32x16_s03:new {}
	ObjectTemplates:addTemplate(kaas_ruined_block_building_32x16_s03, "object/static/kaas/kaas_ruined_block_building_32x16_s03.iff")
end

do
	local shared_kaas_ruined_hotel = SharedBuildingObjectTemplate:new {
		clientTemplateFileName = "object/static/kaas/shared_kaas_ruined_hotel.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_ruined_hotel, "object/static/kaas/shared_kaas_ruined_hotel.iff")

	local kaas_ruined_hotel = shared_kaas_ruined_hotel:new {}
	ObjectTemplates:addTemplate(kaas_ruined_hotel, "object/static/kaas/kaas_ruined_hotel.iff")
end

do
	local shared_kaas_ruined_guild_university = SharedBuildingObjectTemplate:new {
		clientTemplateFileName = "object/static/kaas/shared_kaas_ruined_guild_university.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_ruined_guild_university, "object/static/kaas/shared_kaas_ruined_guild_university.iff")

	local kaas_ruined_guild_university = shared_kaas_ruined_guild_university:new {}
	ObjectTemplates:addTemplate(kaas_ruined_guild_university, "object/static/kaas/kaas_ruined_guild_university.iff")
end

do
	local shared_kaas_ruined_guild_combat = SharedBuildingObjectTemplate:new {
		clientTemplateFileName = "object/static/kaas/shared_kaas_ruined_guild_combat.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_ruined_guild_combat, "object/static/kaas/shared_kaas_ruined_guild_combat.iff")

	local kaas_ruined_guild_combat = shared_kaas_ruined_guild_combat:new {}
	ObjectTemplates:addTemplate(kaas_ruined_guild_combat, "object/static/kaas/kaas_ruined_guild_combat.iff")
end

do
	local shared_kaas_ruined_chunk_06 = SharedBuildingObjectTemplate:new {
		clientTemplateFileName = "object/static/kaas/shared_kaas_ruined_chunk_06.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_ruined_chunk_06, "object/static/kaas/shared_kaas_ruined_chunk_06.iff")

	local kaas_ruined_chunk_06 = shared_kaas_ruined_chunk_06:new {}
	ObjectTemplates:addTemplate(kaas_ruined_chunk_06, "object/static/kaas/kaas_ruined_chunk_06.iff")
end

do
	local shared_kaas_ruined_chunk_07 = SharedBuildingObjectTemplate:new {
		clientTemplateFileName = "object/static/kaas/shared_kaas_ruined_chunk_07.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_ruined_chunk_07, "object/static/kaas/shared_kaas_ruined_chunk_07.iff")

	local kaas_ruined_chunk_07 = shared_kaas_ruined_chunk_07:new {}
	ObjectTemplates:addTemplate(kaas_ruined_chunk_07, "object/static/kaas/kaas_ruined_chunk_07.iff")
end

do
	local shared_kaas_ruined_chunk_08 = SharedBuildingObjectTemplate:new {
		clientTemplateFileName = "object/static/kaas/shared_kaas_ruined_chunk_08.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_ruined_chunk_08, "object/static/kaas/shared_kaas_ruined_chunk_08.iff")

	local kaas_ruined_chunk_08 = shared_kaas_ruined_chunk_08:new {}
	ObjectTemplates:addTemplate(kaas_ruined_chunk_08, "object/static/kaas/kaas_ruined_chunk_08.iff")
end

do
	local shared_kaas_ruined_chunk_09 = SharedBuildingObjectTemplate:new {
		clientTemplateFileName = "object/static/kaas/shared_kaas_ruined_chunk_09.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_ruined_chunk_09, "object/static/kaas/shared_kaas_ruined_chunk_09.iff")

	local kaas_ruined_chunk_09 = shared_kaas_ruined_chunk_09:new {}
	ObjectTemplates:addTemplate(kaas_ruined_chunk_09, "object/static/kaas/kaas_ruined_chunk_09.iff")
end

do
	local shared_kaas_ruined_chunk_10 = SharedBuildingObjectTemplate:new {
		clientTemplateFileName = "object/static/kaas/shared_kaas_ruined_chunk_10.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_ruined_chunk_10, "object/static/kaas/shared_kaas_ruined_chunk_10.iff")

	local kaas_ruined_chunk_10 = shared_kaas_ruined_chunk_10:new {}
	ObjectTemplates:addTemplate(kaas_ruined_chunk_10, "object/static/kaas/kaas_ruined_chunk_10.iff")
end

do
	local shared_kaas_endor_tiki_torch = SharedBuildingObjectTemplate:new {
		clientTemplateFileName = "object/building/kaas/shared_kaas_endor_tiki_torch.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_endor_tiki_torch, "object/building/kaas/shared_kaas_endor_tiki_torch.iff")

	local kaas_endor_tiki_torch = shared_kaas_endor_tiki_torch:new {}
	ObjectTemplates:addTemplate(kaas_endor_tiki_torch, "object/building/kaas/kaas_endor_tiki_torch.iff")
end

do
	local shared_kaas_poi_all_monolith_s01 = SharedStaticObjectTemplate:new {
		clientTemplateFileName = "object/static/kaas/shared_kaas_poi_all_monolith_s01.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_poi_all_monolith_s01, "object/static/kaas/shared_kaas_poi_all_monolith_s01.iff")

	local kaas_poi_all_monolith_s01 = shared_kaas_poi_all_monolith_s01:new {}
	ObjectTemplates:addTemplate(kaas_poi_all_monolith_s01, "object/static/kaas/kaas_poi_all_monolith_s01.iff")
end

do
	local shared_kaas_fruit_stand = SharedTangibleObjectTemplate:new {
		clientTemplateFileName = "object/tangible/kaas/shared_kaas_fruit_stand.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_fruit_stand, "object/tangible/kaas/shared_kaas_fruit_stand.iff")

	local kaas_fruit_stand = shared_kaas_fruit_stand:new {}
	ObjectTemplates:addTemplate(kaas_fruit_stand, "object/tangible/kaas/kaas_fruit_stand.iff")
end

do
	local shared_kaas_trash_pile_s01 = SharedStaticObjectTemplate:new {
		clientTemplateFileName = "object/static/kaas/shared_kaas_trash_pile_s01.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_trash_pile_s01, "object/static/kaas/shared_kaas_trash_pile_s01.iff")

	local kaas_trash_pile_s01 = shared_kaas_trash_pile_s01:new {}
	ObjectTemplates:addTemplate(kaas_trash_pile_s01, "object/static/kaas/kaas_trash_pile_s01.iff")
end

do
	local shared_kaas_debris_drum_storage_1 = SharedStaticObjectTemplate:new {
		clientTemplateFileName = "object/static/kaas/shared_kaas_debris_drum_storage_1.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_debris_drum_storage_1, "object/static/kaas/shared_kaas_debris_drum_storage_1.iff")

	local kaas_debris_drum_storage_1 = shared_kaas_debris_drum_storage_1:new {}
	ObjectTemplates:addTemplate(kaas_debris_drum_storage_1, "object/static/kaas/kaas_debris_drum_storage_1.iff")
end

do
	local shared_kaas_prp_junk_s1 = SharedStaticObjectTemplate:new {
		clientTemplateFileName = "object/static/kaas/shared_kaas_prp_junk_s1.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_prp_junk_s1, "object/static/kaas/shared_kaas_prp_junk_s1.iff")

	local kaas_prp_junk_s1 = shared_kaas_prp_junk_s1:new {}
	ObjectTemplates:addTemplate(kaas_prp_junk_s1, "object/static/kaas/kaas_prp_junk_s1.iff")
end

do
	local shared_kaas_ruined_block_building_32x16_01 = SharedBuildingObjectTemplate:new {
		clientTemplateFileName = "object/static/kaas/shared_kaas_ruined_block_building_32x16_01.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_ruined_block_building_32x16_01, "object/static/kaas/shared_kaas_ruined_block_building_32x16_01.iff")

	local kaas_ruined_block_building_32x16_01 = shared_kaas_ruined_block_building_32x16_01:new {}
	ObjectTemplates:addTemplate(kaas_ruined_block_building_32x16_01, "object/static/kaas/kaas_ruined_block_building_32x16_01.iff")
end

do
	local shared_kaas_lucky_despot_debris_sm_engine = SharedStaticObjectTemplate:new {
		clientTemplateFileName = "object/static/kaas/shared_kaas_lucky_despot_debris_sm_engine.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_lucky_despot_debris_sm_engine, "object/static/kaas/shared_kaas_lucky_despot_debris_sm_engine.iff")

	local kaas_lucky_despot_debris_sm_engine = shared_kaas_lucky_despot_debris_sm_engine:new {}
	ObjectTemplates:addTemplate(kaas_lucky_despot_debris_sm_engine, "object/static/kaas/kaas_lucky_despot_debris_sm_engine.iff")
end

do
	local shared_kaas_palette_supply_04 = SharedStaticObjectTemplate:new {
		clientTemplateFileName = "object/static/kaas/shared_kaas_palette_supply_04.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_palette_supply_04, "object/static/kaas/shared_kaas_palette_supply_04.iff")

	local kaas_palette_supply_04 = shared_kaas_palette_supply_04:new {}
	ObjectTemplates:addTemplate(kaas_palette_supply_04, "object/static/kaas/kaas_palette_supply_04.iff")
end

do
	local shared_kaas_tent_jawa_01_med = SharedStaticObjectTemplate:new {
		clientTemplateFileName = "object/static/kaas/shared_kaas_tent_jawa_01_med.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_tent_jawa_01_med, "object/static/kaas/shared_kaas_tent_jawa_01_med.iff")

	local kaas_tent_jawa_01_med = shared_kaas_tent_jawa_01_med:new {}
	ObjectTemplates:addTemplate(kaas_tent_jawa_01_med, "object/static/kaas/kaas_tent_jawa_01_med.iff")
end

do
	local shared_kaas_camp_cot_s2 = SharedTangibleObjectTemplate:new {
		clientTemplateFileName = "object/tangible/kaas/shared_kaas_camp_cot_s2.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_camp_cot_s2, "object/tangible/kaas/shared_kaas_camp_cot_s2.iff")

	local kaas_camp_cot_s2 = shared_kaas_camp_cot_s2:new {}
	ObjectTemplates:addTemplate(kaas_camp_cot_s2, "object/tangible/kaas/kaas_camp_cot_s2.iff")
end

do
	local shared_kaas_wall_weak_imperial_16 = SharedStaticObjectTemplate:new {
		clientTemplateFileName = "object/static/kaas/shared_kaas_wall_weak_imperial_16.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_wall_weak_imperial_16, "object/static/kaas/shared_kaas_wall_weak_imperial_16.iff")

	local kaas_wall_weak_imperial_16 = shared_kaas_wall_weak_imperial_16:new {}
	ObjectTemplates:addTemplate(kaas_wall_weak_imperial_16, "object/static/kaas/kaas_wall_weak_imperial_16.iff")
end

do
	local shared_kaas_column_strong_imperial = SharedStaticObjectTemplate:new {
		clientTemplateFileName = "object/static/kaas/shared_kaas_column_strong_imperial.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_column_strong_imperial, "object/static/kaas/shared_kaas_column_strong_imperial.iff")

	local kaas_column_strong_imperial = shared_kaas_column_strong_imperial:new {}
	ObjectTemplates:addTemplate(kaas_column_strong_imperial, "object/static/kaas/kaas_column_strong_imperial.iff")
end

do
	local shared_kaas_ruined_chunk_11 = SharedBuildingObjectTemplate:new {
		clientTemplateFileName = "object/static/kaas/shared_kaas_ruined_chunk_11.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_ruined_chunk_11, "object/static/kaas/shared_kaas_ruined_chunk_11.iff")

	local kaas_ruined_chunk_11 = shared_kaas_ruined_chunk_11:new {}
	ObjectTemplates:addTemplate(kaas_ruined_chunk_11, "object/static/kaas/kaas_ruined_chunk_11.iff")
end

do
	local shared_kaas_ruined_chunk_04 = SharedBuildingObjectTemplate:new {
		clientTemplateFileName = "object/static/kaas/shared_kaas_ruined_chunk_04.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_ruined_chunk_04, "object/static/kaas/shared_kaas_ruined_chunk_04.iff")

	local kaas_ruined_chunk_04 = shared_kaas_ruined_chunk_04:new {}
	ObjectTemplates:addTemplate(kaas_ruined_chunk_04, "object/static/kaas/kaas_ruined_chunk_04.iff")
end

do
	local shared_kaas_ruined_chunk_12 = SharedBuildingObjectTemplate:new {
		clientTemplateFileName = "object/static/kaas/shared_kaas_ruined_chunk_12.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_ruined_chunk_12, "object/static/kaas/shared_kaas_ruined_chunk_12.iff")

	local kaas_ruined_chunk_12 = shared_kaas_ruined_chunk_12:new {}
	ObjectTemplates:addTemplate(kaas_ruined_chunk_12, "object/static/kaas/kaas_ruined_chunk_12.iff")
end

do
	local shared_kaas_ruined_chunk_13 = SharedBuildingObjectTemplate:new {
		clientTemplateFileName = "object/static/kaas/shared_kaas_ruined_chunk_13.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_ruined_chunk_13, "object/static/kaas/shared_kaas_ruined_chunk_13.iff")

	local kaas_ruined_chunk_13 = shared_kaas_ruined_chunk_13:new {}
	ObjectTemplates:addTemplate(kaas_ruined_chunk_13, "object/static/kaas/kaas_ruined_chunk_13.iff")
end

do
	local shared_kaas_transport_debris_01 = SharedStaticObjectTemplate:new {
		clientTemplateFileName = "object/static/kaas/shared_kaas_transport_debris_01.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_transport_debris_01, "object/static/kaas/shared_kaas_transport_debris_01.iff")

	local kaas_transport_debris_01 = shared_kaas_transport_debris_01:new {}
	ObjectTemplates:addTemplate(kaas_transport_debris_01, "object/static/kaas/kaas_transport_debris_01.iff")
end

do
	local shared_kaas_transport_debris_02 = SharedStaticObjectTemplate:new {
		clientTemplateFileName = "object/static/kaas/shared_kaas_transport_debris_02.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_transport_debris_02, "object/static/kaas/shared_kaas_transport_debris_02.iff")

	local kaas_transport_debris_02 = shared_kaas_transport_debris_02:new {}
	ObjectTemplates:addTemplate(kaas_transport_debris_02, "object/static/kaas/kaas_transport_debris_02.iff")
end

do
	local shared_kaas_streetlamp_large_blue_on = SharedStaticObjectTemplate:new {
		clientTemplateFileName = "object/static/kaas/shared_kaas_streetlamp_large_blue_on.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_streetlamp_large_blue_on, "object/static/kaas/shared_kaas_streetlamp_large_blue_on.iff")

	local kaas_streetlamp_large_blue_on = shared_kaas_streetlamp_large_blue_on:new {}
	ObjectTemplates:addTemplate(kaas_streetlamp_large_blue_on, "object/static/kaas/kaas_streetlamp_large_blue_on.iff")
end

do
	local shared_kaas_base_gate_house_imperial = SharedBuildingObjectTemplate:new {
		clientTemplateFileName = "object/building/kaas/shared_kaas_base_gate_house_imperial.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_base_gate_house_imperial, "object/building/kaas/shared_kaas_base_gate_house_imperial.iff")

	local kaas_base_gate_house_imperial = shared_kaas_base_gate_house_imperial:new {}
	ObjectTemplates:addTemplate(kaas_base_gate_house_imperial, "object/building/kaas/kaas_base_gate_house_imperial.iff")
end

do
	local shared_kaas_static_lambda_shuttle = SharedStaticObjectTemplate:new {
		clientTemplateFileName = "object/static/kaas/shared_kaas_static_lambda_shuttle.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_static_lambda_shuttle, "object/static/kaas/shared_kaas_static_lambda_shuttle.iff")

	local kaas_static_lambda_shuttle = shared_kaas_static_lambda_shuttle:new {}
	ObjectTemplates:addTemplate(kaas_static_lambda_shuttle, "object/static/kaas/kaas_static_lambda_shuttle.iff")
end

do
	local shared_kaas_must_dark_jedi_lair = SharedStaticObjectTemplate:new {
		clientTemplateFileName = "object/building/kaas/shared_kaas_must_dark_jedi_lair.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_must_dark_jedi_lair, "object/building/kaas/shared_kaas_must_dark_jedi_lair.iff")

	local kaas_must_dark_jedi_lair = shared_kaas_must_dark_jedi_lair:new {}
	ObjectTemplates:addTemplate(kaas_must_dark_jedi_lair, "object/building/kaas/kaas_must_dark_jedi_lair.iff")
end

do
	local shared_kaas_power_generator_fusion_style_1 = SharedStaticObjectTemplate:new {
		clientTemplateFileName = "object/static/kaas/shared_kaas_power_generator_fusion_style_1.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_power_generator_fusion_style_1, "object/static/kaas/shared_kaas_power_generator_fusion_style_1.iff")

	local kaas_power_generator_fusion_style_1 = shared_kaas_power_generator_fusion_style_1:new {}
	ObjectTemplates:addTemplate(kaas_power_generator_fusion_style_1, "object/static/kaas/kaas_power_generator_fusion_style_1.iff")
end

do
	local shared_kaas_antenna_style_1 = SharedStaticObjectTemplate:new {
		clientTemplateFileName = "object/static/kaas/shared_kaas_antenna_style_1.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_antenna_style_1, "object/static/kaas/shared_kaas_antenna_style_1.iff")

	local kaas_antenna_style_1 = shared_kaas_antenna_style_1:new {}
	ObjectTemplates:addTemplate(kaas_antenna_style_1, "object/static/kaas/kaas_antenna_style_1.iff")
end

do
	local shared_kaas_jedi_main_structure = SharedStaticObjectTemplate:new {
		clientTemplateFileName = "object/static/kaas/shared_kaas_jedi_main_structure.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_jedi_main_structure, "object/static/kaas/shared_kaas_jedi_main_structure.iff")

	local kaas_jedi_main_structure = shared_kaas_jedi_main_structure:new {}
	ObjectTemplates:addTemplate(kaas_jedi_main_structure, "object/static/kaas/kaas_jedi_main_structure.iff")
end

do
	local shared_kaas_factory_machine_style_1 = SharedStaticObjectTemplate:new {
		clientTemplateFileName = "object/static/kaas/shared_kaas_factory_machine_style_1.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_factory_machine_style_1, "object/static/kaas/shared_kaas_factory_machine_style_1.iff")

	local kaas_factory_machine_style_1 = shared_kaas_factory_machine_style_1:new {}
	ObjectTemplates:addTemplate(kaas_factory_machine_style_1, "object/static/kaas/kaas_factory_machine_style_1.iff")
end

do
	local shared_kaas_pt_miasma_of_fog_red = SharedStaticObjectTemplate:new {
		clientTemplateFileName = "object/static/kaas/shared_kaas_pt_miasma_of_fog_red.iff"
	}
	ObjectTemplates:addClientTemplate(shared_kaas_pt_miasma_of_fog_red, "object/static/kaas/shared_kaas_pt_miasma_of_fog_red.iff")

	local kaas_pt_miasma_of_fog_red = shared_kaas_pt_miasma_of_fog_red:new {}
	ObjectTemplates:addTemplate(kaas_pt_miasma_of_fog_red, "object/static/kaas/kaas_pt_miasma_of_fog_red.iff")
end
