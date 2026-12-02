-- Palace attendants borrow appearances from stock mobiles. Each has an ambient role.
local function attendant(id, appearance, outfit)
	CreatureTemplates:addCreatureTemplate(commoner:new {
		randomNameType = NAME_TAG, randomNameTag = false, socialGroup = "", faction = "",
		pvpBitmask = NONE, creatureBitmask = NONE, optionsBitmask = INVULNERABLE,
		baseXp = 0, conversationTemplate = "", templates = appearance, outfit = outfit,
	}, id)
end

attendant("palace_chamberlain", {"object/mobile/dressed_theed_palace_chamberlain.iff"})
attendant("palace_scholar", {
	"object/mobile/dressed_architect_trainer_01.iff", "object/mobile/dressed_architect_trainer_02.iff",
	"object/mobile/dressed_artisan_trainer_03.iff",
})
attendant("palace_archive_inquisitor", jedi_containment_inquisitor.templates, jedi_containment_inquisitor.outfit)

local function archiveDroid(id, base, mobile)
	CreatureTemplates:addCreatureTemplate(base:new {
		randomNameType = NAME_TAG, randomNameTag = false, socialGroup = "", faction = "",
		pvpBitmask = NONE, creatureBitmask = NONE, conversationTemplate = "", baseXp = 0,
		optionsBitmask = mobile and (INVULNERABLE + AIENABLED) or INVULNERABLE,
		customAiMap = mobile and "cityPatrol" or "", primaryWeapon = "none",
	}, id)
end

archiveDroid("palace_archive_droid", protocol_droid_3po_silver, false)
archiveDroid("palace_retrieval_droid", r4, true)
