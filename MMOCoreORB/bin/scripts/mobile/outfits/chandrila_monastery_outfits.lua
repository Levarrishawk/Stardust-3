-- The guards wear charcoal and a copper cuff. Only Talla wears the gong keeper's red sash.
local function item(path, first, second)
	local colors = {}
	if first then table.insert(colors, {"/private/index_color_1", first}) end
	if second then table.insert(colors, {"/private/index_color_2", second}) end
	return {objectTemplate = "object/tangible/" .. path .. ".iff", customizationVariables = colors}
end

local function dress(key, sex, skin, hair, color, age, top, cloth, trim, pants, belt, cuff)
	local outfit = {
		creatureCustomizationVariables = {
			{"/shared_owner/index_color_skin", skin}, {"/private/index_age", age},
			{"/private/index_color_facial_hair", color}, {"/private/index_color_2", color}
		},
		item("wearables/" .. top, cloth, trim),
		item("wearables/pants/pants_s12", pants),
		item("wearables/shoes/shoes_s01", 13)
	}
	if hair then table.insert(outfit, item("hair/human/hair_human_" .. sex .. "_s" .. hair, color)) end
	if belt then table.insert(outfit, item("wearables/belt/belt_s12", belt, belt)) end
	if cuff then table.insert(outfit, item("wearables/bracelet/bracelet_s05_l", 221)) end
	addOutfitGroup("chandrila_monastery_" .. key, {outfit})
end

local wrap, tunic, robe = "shirt/shirt_s07", "shirt/shirt_s08", "robe/robe_s01"
dress("brek",   "male",   21, nil,  0,  1, wrap,  90, 13,  6, 13, true)
dress("rin",    "female", 16, "21", 2,  0, wrap,  90, 13,  6, 13, true)
dress("kesh",   "male",   13, "07", 1,  0, wrap,  90, 13,  6, 13, true)
dress("talren", "male",   19, "16", 4,  0, wrap,  90, 13,  6, 13, true)
dress("iri",    "female", 22, "07", 0,  1, wrap,  90, 13,  6, 13, true)
dress("nema",   "female", 18, "14", 10, 1, wrap,  90, 13,  6, 13, true)

dress("daro",   "male",   12, "04", 3,  1, wrap,  91, 13, 90, 20)
dress("tovin", "male",   18, "03", 10, 1, robe,   20,  91,  13)
dress("lille", "female", 15, "11", 3,  0, robe,   91,  57,  20)
dress("talla", "female", 19, "03", 0,  1, wrap,   57,  13,  13, 216)
dress("pog",   "male",   20, "14", 0,  0, robe,   91,  57,  20)
dress("jori",  "male",   14, "21", 2,  0, tunic, 118, nil,  90, 180)
dress("tessu", "female", 20, "16", 4,  1, robe,   64, 118,  41)
dress("rellan", "male",   23, "11", 0,  0, wrap,  118, 180,  90, 180)
dress("kee",   "female", 13, "25", 1,  1, robe,  118,  90,  90)
dress("ama",   "female", 17, "16", 10, 1, tunic,  91, nil, 180,  20)
dress("biri",  "male",   16, "25", 1,  0, wrap,   20,  57,  41,  13)
dress("veya",  "male",   21, nil,  0,  1, robe,   57,  57,  57)
dress("orren", "male",   17, "07", 10, 1, robe,   41,  91,  20)
