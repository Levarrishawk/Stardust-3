-- Existing creature appearances, separate from trainers and tameable wildlife.
local function contact(role, name, skin)
	CreatureTemplates:addCreatureTemplate(commoner:new {
		customName=name, randomNameType=NAME_TAG, randomNameTag=false,
		templates={"object/mobile/" .. skin .. ".iff"},
		socialGroup="", faction="", pvpBitmask=NONE, creatureBitmask=NONE,
		optionsBitmask=INVULNERABLE + CONVERSABLE + INTERESTING,
		conversationTemplate="bilbousa_menagerie",
		baseXp=0, lootGroups={}, primaryWeapon="none", secondaryWeapon="none",
		primaryAttacks={}, secondaryAttacks={}
	}, "bilbousa_menagerie_" .. role)
end
contact("armorer", "Orra Senn (Guild Armorer)", "dressed_weaponsmith_trainer_02")
contact("keeper", "Vela Ralo (Palace Keeper)", "dressed_creaturehandler_trainer_rodian_female_01")
contact("factor", "Tebb Nox (Salvage Factor)", "dressed_spice_collective_courier_rodian_male_01")

CreatureTemplates:addCreatureTemplate(hutta_anooba:new {
	customName="Nix (Missing Anooba)", randomNameType=NAME_TAG, randomNameTag=false,
	socialGroup="", faction="", pvpBitmask=NONE, creatureBitmask=NONE,
	optionsBitmask=INVULNERABLE + AIENABLED + CONVERSABLE,
	conversationTemplate="bilbousa_menagerie", controlDeviceTemplate="", tamingChance=0,
	baseXp=0, lootGroups={}, meatAmount=0, hideAmount=0, boneAmount=0,
	primaryWeapon="none", secondaryWeapon="none", primaryAttacks={}, secondaryAttacks={}
}, "bilbousa_menagerie_nix")
