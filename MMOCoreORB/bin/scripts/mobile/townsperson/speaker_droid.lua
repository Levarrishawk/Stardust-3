local speakerDroid = Creature:new {
	objectName = "@chand_speaker_droid:name",
	randomNameType = NAME_TAG,
	randomNameTag = false,
	mobType = MOB_DROID,
	level = 1,
	baseHAM = 100,
	baseHAMmax = 100,
	baseXp = 0,
	pvpBitmask = NONE,
	creatureBitmask = NONE,
	optionsBitmask = AIENABLED + INVULNERABLE,
	tauntable = false,
	customAiMap = "cityPatrol",
	templates = {"object/mobile/speaker_droid.iff"},
	lootGroups = {},
	primaryWeapon = "none",
	secondaryWeapon = "none",
	primaryAttacks = {},
	secondaryAttacks = {}
}

CreatureTemplates:addCreatureTemplate(speakerDroid, "speaker_droid")
