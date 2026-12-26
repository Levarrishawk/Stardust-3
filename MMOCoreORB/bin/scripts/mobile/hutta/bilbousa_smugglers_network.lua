-- Only the broker is permanent. Each crossing spawns a separate clerk.
local function contact(role, name, skin, broker)
	CreatureTemplates:addCreatureTemplate(commoner:new {
		customName=name, randomNameType=NAME_TAG, randomNameTag=false,
		templates={"object/mobile/" .. skin .. ".iff"},
		socialGroup="", faction="", pvpBitmask=NONE, creatureBitmask=NONE,
		optionsBitmask=INVULNERABLE + (broker and CONVERSABLE + INTERESTING or AIENABLED),
		conversationTemplate=broker and "bilbousa_smugglers_network" or "",
		baseXp=0, lootGroups={}, primaryWeapon="none", secondaryWeapon="none",
		primaryAttacks={}, secondaryAttacks={}
	}, "bilbousa_network_" .. role)
end

contact("broker", "Tessik Ro (Network Broker)", "dressed_spice_collective_courier_rodian_male_01", true)
contact("lio", "Lio (Tally Clerk)", "dressed_spice_collective_miner_human_male_01", false)
