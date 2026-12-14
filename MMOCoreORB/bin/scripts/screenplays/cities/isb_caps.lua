-- Both rewards use the standard Imperial cap. Store the update on each cap
-- so later dye choices survive relogs and trades.
local Caps = {
	officer = "ISB officer's cap",
	supervisor = "ISB Supervisor's cap",
}
local template = "object/tangible/wearables/hat/hat_imp_s01.iff"
local capCRC = getHashCode(template)
local marker = "isbBlackCap"
local storage = {"inventory", "back", "bank"}

function Caps.issue(item)
	local cap = TangibleObject(item)
	if cap:getLuaStringData(marker) == "1" then return end
	cap:setCustomizationVariable("/private/index_color_1", 25) -- imperial_officer.pal
	cap:setLuaStringData(marker, "1")
end

local function check(item)
	if not item or SceneObject(item):getServerObjectCRC() ~= capCRC then return end
	local name = SceneObject(item):getCustomObjectName()
	if name == Caps.officer or name == Caps.supervisor then Caps.issue(item) end
end

local function checkContents(bag)
	for i = 0, SceneObject(bag):getContainerObjectsSize() - 1 do
		local item = SceneObject(bag):getContainerObject(i)
		if item then
			check(item)
			if SceneObject(item):getContainerObjectsSize() > 0 then checkContents(item) end
		end
	end
end

function Caps.onLogin(p)
	check(SceneObject(p):getSlottedObject("hat"))
	for _, slot in ipairs(storage) do
		local bag = SceneObject(p):getSlottedObject(slot)
		-- The native lookup returns only the first cap. Both awards can be in the same bag.
		if bag and getContainerObjectByTemplate(bag, template, true) then checkContents(bag) end
	end
end

return Caps
