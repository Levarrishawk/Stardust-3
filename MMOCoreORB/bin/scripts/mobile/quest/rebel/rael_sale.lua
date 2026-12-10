-- Public faces at the inn, sale and taps. No shared auction or faction state.
local function person(role, name, model, contact)
	CreatureTemplates:addCreatureTemplate(commoner:new {
		objectName = "", customName = name, randomNameType = NAME_TAG, randomNameTag = false,
		templates = {"object/mobile/dressed_" .. model .. ".iff"},
		socialGroup = "", faction = "", pvpBitmask = NONE, creatureBitmask = NONE,
		optionsBitmask = INVULNERABLE + AIENABLED + CONVERSABLE + (contact and INTERESTING or 0),
		conversationTemplate = "crsc_rael_sale", baseXp = 0, lootGroups = {},
		primaryWeapon = "none", secondaryWeapon = "none", primaryAttacks = {}, secondaryAttacks = {},
	}, "crsc_rael_" .. role)
end

person("pevo", "Pevo Linn (Itinerant Buyer)", "businessman_human_male_01", true)
person("tavi", "Tavi (Buyer's Assistant)", "commoner_naboo_human_female_04", true)
person("brin", "Cavo Brin (Auctioneer)", "noble_human_male_02", true)
person("nima", "Sale Clerk", "commoner_naboo_human_female_02", true)
person("eri", "Twi'lek Porter", "commoner_naboo_twilek_female_02")
person("bidder", "Secondhand Dealer", "commoner_old_human_male_01")
person("osa", "A Woman in the Water Queue", "commoner_old_human_female_02", true)
person("watcher", "A Man with a Datapad", "commoner_naboo_human_male_01")
