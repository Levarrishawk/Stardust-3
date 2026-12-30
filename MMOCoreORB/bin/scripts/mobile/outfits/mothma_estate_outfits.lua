-- Fixed colours from wr_cloth_general, pc_skin_hum and pc_hair_hum.
local function wear(path, primary, secondary)
	local colors = {}
	if primary then table.insert(colors, {"/private/index_color_1", primary}) end
	if secondary then table.insert(colors, {"/private/index_color_2", secondary}) end
	return {objectTemplate = "object/tangible/" .. path .. ".iff", customizationVariables = colors}
end

addOutfitGroup("chandrila_perrin_outfit", {{
	creatureCustomizationVariables = {
		{"/shared_owner/index_color_skin", 19},
		{"/shared_owner/blend_skinny", 28},
		{"/private/index_age", 1},
		{"/private/index_style_beard", 5},
		{"/private/index_color_facial_hair", 0},
		{"/private/index_color_2", 1}
	},
	wear("wearables/robe/robe_s01", 219, 180),
	wear("wearables/pants/pants_s12", 180),
	wear("wearables/shoes/shoes_s01", 13),
	wear("hair/human/hair_human_male_s03", 0)
}})

addOutfitGroup("chandrila_leida_outfit", {{
	creatureCustomizationVariables = {
		{"/shared_owner/index_color_skin", 16},
		{"/private/index_age", 0},
		{"/private/index_color_facial_hair", 1},
		{"/private/index_color_2", 1},
		{"/private/index_style_eyeshadow", 0},
		{"/private/index_style_freckles", 0},
		{"/shared_owner/blend_cheeks_1", 64},
		{"/shared_owner/blend_jaw_0", 36},
		{"/shared_owner/blend_muscle", 0}
	},
	wear("wearables/dress/dress_s31", 244, 156),
	wear("wearables/shoes/shoes_s09", 13),
	wear("hair/human/hair_human_female_s11", 1)
}})

-- Match the two guards' vest and boots, with a gold facing for the captain.
addOutfitGroup("chandrila_maela_outfit", {{
	creatureCustomizationVariables = {
		{"/shared_owner/index_color_skin", 21},
		{"/private/index_color_facial_hair", 10},
		{"/private/index_age", 1}
	},
	wear("wearables/vest/vest_s15", nil, 219),
	wear("wearables/shirt/shirt_s08", 167),
	wear("wearables/gloves/gloves_s07", 83),
	wear("wearables/pants/pants_s09", 167, 167),
	wear("wearables/boots/boots_s19", 20, 15),
	wear("hair/human/hair_human_female_s21", 10)
}})
