-- Public Company Rows cantina. The snapshot owns the room and its furnishings.
local shared = SharedBuildingObjectTemplate:new {
    clientTemplateFileName = "object/building/coruscant/shared_works_last_shift_cantina.iff"
}
ObjectTemplates:addClientTemplate(shared, shared.clientTemplateFileName)

-- Use the standard public Corellian cantina entertainer modifiers.
ObjectTemplates:addTemplate(shared:new {
    totalCellNumber = 1,
    publicStructure = 1,
    planetMapCategory = "cantina",
    skillMods = {
        {"private_med_wound_mind", 20},
        {"private_buff_mind", 100},
        {"private_med_battle_fatigue", 5}
    },
    childObjects = {}
}, "object/building/coruscant/works_last_shift_cantina.iff")
