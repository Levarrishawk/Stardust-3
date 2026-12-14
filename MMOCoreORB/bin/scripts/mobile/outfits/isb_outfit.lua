local blackCap = 25 -- imperial_officer.pal
local capTemplate = "object/tangible/wearables/hat/hat_imp_s01.iff"

isb_outfit = {
  {
    creatureCustomizationVariables = {
   --   {"/private/index_style_beard", 5},
     -- {"/private/index_color_facial_hair", 21}
    },

    {objectTemplate = "object/tangible/wearables/jacket/jacket_s03.iff", customizationVariables = {{"/private/index_color_1", 24}} },
    {objectTemplate = "object/tangible/wearables/pants/pants_s15.iff", customizationVariables = {{"/private/index_color_1", 41}} },
    {objectTemplate = capTemplate, customizationVariables = {{"/private/index_color_1", blackCap}} },
    {objectTemplate = "object/tangible/wearables/boots/boots_s14.iff", customizationVariables = {{"/private/index_color_1", 31}} }   
  }
}

addOutfitGroup("isb_outfit", isb_outfit)

-- Senatorial detail wears the ISB uniform with the blue officer's coat.
local senate = {creatureCustomizationVariables = isb_outfit[1].creatureCustomizationVariables}
for _, item in ipairs(isb_outfit[1]) do
    if item.objectTemplate == "object/tangible/wearables/jacket/jacket_s03.iff" then
        table.insert(senate, {objectTemplate = item.objectTemplate, customizationVariables = {{"/private/index_color_1", 26}}})
    elseif item.objectTemplate == capTemplate then
        -- Senate Security keeps its white cap.
        table.insert(senate, {objectTemplate = capTemplate, customizationVariables = {{"/private/index_color_1", 24}}})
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
    if item.objectTemplate ~= capTemplate then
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
    if item.objectTemplate ~= capTemplate then
        table.insert(corporal, item)
    end
end
addOutfitGroup("isb_meero_outfit", {corporal})

-- The dressed models combine the cap and coat in one mesh. Keep the original
-- faces and hair, and put the individual Bureau garments on a plain human.
local function officer(name, face, hair, trousers)
    local uniform = {creatureCustomizationVariables = face}
    for _, item in ipairs(isb_outfit[1]) do
        if trousers and item.objectTemplate == "object/tangible/wearables/pants/pants_s15.iff" then
            table.insert(uniform, {objectTemplate = item.objectTemplate, customizationVariables = {{"/private/index_color_1", trousers}}})
        elseif item.objectTemplate == capTemplate then
            table.insert(uniform, {objectTemplate = capTemplate, customizationVariables = {
                {"/private/index_color_1", blackCap}, {"/private/index_color_2", hair},
            }})
        else
            table.insert(uniform, item)
        end
    end
    addOutfitGroup(name, {uniform})
end

local directorFace = {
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
}

officer("isb_director_outfit", directorFace, 11, 42)

officer("isb_kest_outfit", {
    {"/private/index_color_2", 24},
    {"/private/index_color_facial_hair", 12},
    {"/shared_owner/index_color_skin", 16},
    {"/private/index_style_beard", 14},
    {"/private/index_style_eyebrow", 3},
    {"/shared_owner/blend_chinsize_1", 230},
    {"/shared_owner/blend_ears_0", 255},
    {"/shared_owner/blend_eyedirection_0", 255},
    {"/shared_owner/blend_eyedirection_1", 236},
    {"/shared_owner/blend_eyeshape_0", 206},
    {"/shared_owner/blend_eyeshape_1", 255},
    {"/shared_owner/blend_eyesize_0", 51},
    {"/shared_owner/blend_eyesize_1", 255},
    {"/shared_owner/blend_jaw_1", 211},
    {"/shared_owner/blend_lipwidth_0", 255},
    {"/shared_owner/blend_muscle", 153},
}, 14)

local sennFace = {{"/private/index_color_2", 11}}
for _, entry in ipairs(directorFace) do table.insert(sennFace, entry) end
officer("isb_senn_outfit", sennFace, 19)

-- Ordis and Sennor both used dressed_imperial_officer_m_4.
officer("isb_registry_outfit", {
    {"/private/index_color_2", 6},
    {"/private/index_color_facial_hair", 9},
    {"/private/index_age", 2},
    {"/private/index_style_beard", 12},
    {"/private/index_style_eyebrow", 5},
}, 16)

officer("isb_talvik_outfit", {
    {"/private/index_color_2", 6},
    {"/private/index_color_facial_hair", 5},
    {"/private/index_age", 2},
    {"/private/index_style_beard", 6},
    {"/private/index_style_eyebrow", 7},
}, 6)
