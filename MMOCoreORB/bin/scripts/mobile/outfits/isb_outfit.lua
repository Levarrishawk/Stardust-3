isb_outfit = {
  {
    creatureCustomizationVariables = {
   --   {"/private/index_style_beard", 5},
     -- {"/private/index_color_facial_hair", 21}
    },

    {objectTemplate = "object/tangible/wearables/jacket/jacket_s03.iff", customizationVariables = {{"/private/index_color_1", 24}} },
    {objectTemplate = "object/tangible/wearables/pants/pants_s15.iff", customizationVariables = {{"/private/index_color_1", 41}} },
    {objectTemplate = "object/tangible/wearables/hat/hat_imp_s01.iff", customizationVariables = {{"/private/index_color_1", 24}} },
    {objectTemplate = "object/tangible/wearables/boots/boots_s14.iff", customizationVariables = {{"/private/index_color_1", 31}} }   
  }
}

addOutfitGroup("isb_outfit", isb_outfit)

-- Senatorial detail wears the ISB uniform with the blue officer's coat.
local senate = {creatureCustomizationVariables = isb_outfit[1].creatureCustomizationVariables}
for _, item in ipairs(isb_outfit[1]) do
    if item.objectTemplate == "object/tangible/wearables/jacket/jacket_s03.iff" then
        table.insert(senate, {objectTemplate = item.objectTemplate, customizationVariables = {{"/private/index_color_1", 26}}})
    else
        table.insert(senate, item)
    end
end
addOutfitGroup("imperial_senate_security", {senate})

-- Yularen is meeting the field officer indoors. Keep his hair and face local
-- to this outfit and retain the existing Bureau coat, trousers and boots.
local colonel = {
    creatureCustomizationVariables = {
        {"/shared_owner/index_color_skin", 12},
        {"/shared_owner/blend_skinny", 42},
        {"/private/index_style_beard", 12},
        {"/private/index_color_facial_hair", 12},
        {"/private/index_style_eyebrow", 0},
    },
    {objectTemplate = "object/tangible/hair/human/hair_human_male_s07.iff", customizationVariables = {{"/private/index_color_1", 12}}},
}
for _, item in ipairs(isb_outfit[1]) do
    if item.objectTemplate ~= "object/tangible/wearables/hat/hat_imp_s01.iff" then
        table.insert(colonel, item)
    end
end
addOutfitGroup("isb_yularen_outfit", {colonel})

-- Meero wears the indoor Bureau uniform at all three duty posts.
local corporal = {
    creatureCustomizationVariables = {
        {"/private/index_age", 0},
        {"/shared_owner/index_color_skin", 12},
        {"/private/index_color_facial_hair", 17},
    },
    {objectTemplate = "object/tangible/hair/human/hair_human_female_s31.iff", customizationVariables = {
        {"/private/index_color_1", 221}, -- pale blonde
        {"/private/index_color_2", 6},   -- dark hair tie
    }},
}
for _, item in ipairs(isb_outfit[1]) do
    if item.objectTemplate ~= "object/tangible/wearables/hat/hat_imp_s01.iff" then
        table.insert(corporal, item)
    end
end
addOutfitGroup("isb_meero_outfit", {corporal})

-- Keep the Director's face, without the gray uniform built into his former model.
local director = {
    creatureCustomizationVariables = {
        {"/private/index_color_facial_hair", 19},
        {"/shared_owner/index_color_skin", 41},
        {"/private/index_style_beard", 11},
        {"/private/index_style_eyebrow", 3},
        {"/shared_owner/blend_chinsize_1", 128},
        {"/shared_owner/blend_ears_0", 153},
        {"/shared_owner/blend_eyedirection_0", 102},
        {"/shared_owner/blend_eyedirection_1", 134},
        {"/shared_owner/blend_eyeshape_0", 155},
        {"/shared_owner/blend_eyeshape_1", 102},
        {"/shared_owner/blend_eyesize_0", 153},
        {"/shared_owner/blend_eyesize_1", 102},
        {"/shared_owner/blend_jaw_1", 109},
        {"/shared_owner/blend_muscle", 51},
        {"/shared_owner/blend_skinny", 61},
    },
}
for _, item in ipairs(isb_outfit[1]) do
    if item.objectTemplate == "object/tangible/wearables/pants/pants_s15.iff" then
        -- Lightest neutral in the cloth palette. The coat and cap use officer white.
        table.insert(director, {objectTemplate = item.objectTemplate, customizationVariables = {{"/private/index_color_1", 42}}})
    elseif item.objectTemplate == "object/tangible/wearables/hat/hat_imp_s01.iff" then
        table.insert(director, {objectTemplate = item.objectTemplate, customizationVariables = {
            {"/private/index_color_1", 24}, {"/private/index_color_2", 11},
        }})
    else
        table.insert(director, item)
    end
end
addOutfitGroup("isb_director_outfit", {director})
