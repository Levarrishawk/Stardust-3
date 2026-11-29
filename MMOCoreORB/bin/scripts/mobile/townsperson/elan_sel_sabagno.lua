local elan = commoner:new {
    objectName = "@elan_sel_sabagno:name",
    customName = "Elan Sel'Sabagno",
    randomNameType = NAME_TAG,
    randomNameTag = false,
    socialGroup = "",
    faction = "",
    creatureBitmask = NONE,
    pvpBitmask = NONE,
    optionsBitmask = INVULNERABLE + CONVERSABLE + INTERESTING,
    conversationTemplate = "elanOutlanderClub",
    templates = {"object/mobile/elan_sel_sabagno.iff"}
}
CreatureTemplates:addCreatureTemplate(elan, "elan_sel_sabagno")
