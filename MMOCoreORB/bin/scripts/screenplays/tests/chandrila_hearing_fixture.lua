-- Standalone Lua 5.3 from the Stardust-3 root. Drive the actual conversation
-- options and Journal module. The shared fixture also seeds a Moraband entry.
local root = "MMOCoreORB/bin/scripts/"
local f = dofile(root .. "screenplays/tests/chandrila_story_fixture.lua")
local obj, name = f.obj, "ChandrilaFloor"
local desk, deskRoute = "ChandrilaDesk", "quest/chandrila_desk_whistle"
local claims, claimsRoute = "ChandrilaClaims", "quest/chandrila_claims_full"
local berth, berthRoute = "ChandrilaBerth", "quest/chandrila_berth_door"
local keys = {"impression", "receipt", "canvass", "courtesy", "order", "objections"}
for i, suffix in ipairs(keys) do keys[i] = "quest/chandrila_floor_" .. suffix end
local route, rescue = keys[6], "quest/chandrila_rescue_rock"
local screens, contacts, template = {}, {}, nil
local read, write, clear = readScreenPlayData, writeScreenPlayData, deleteScreenPlayData
function readScreenPlayData(p, id, key)
	if id == desk then assert(key == "book") return p.desk or "" end
	if id == claims then return p.claims[key] or "" end
	if id == berth then return p.berth[key] or "" end
	if id == name then return p.floor[key] or "" end
	if id == "ChandrilaKettle" then assert(key == "last") return p.lastRescue end
	return read(p, id, key)
end
function writeScreenPlayData(p, id, key, value)
	if id == desk then assert(key == "book" and type(value) == "string") p.desk = value return end
	if id == claims then assert(type(value) == "string") p.claims[key] = value return end
	if id == berth then assert(type(value) == "string") p.berth[key] = value return end
	if id == name then p.floor[key] = value return end
	write(p, id, key, value)
end
function deleteScreenPlayData(p, id, key)
	if id == claims then p.claims[key] = nil return end
	if id == berth then p.berth[key] = nil return end
	if id == name then p.floor[key] = nil return end
	clear(p, id, key)
end
function registerScreenPlay(id, active) assert((id == name or id == berth or id == claims or id == desk) and not active) end
function obj:removeWaypointBySpecialType(k) assert(k == route or k == berthRoute or k == claimsRoute or k == deskRoute or k == f.marker) self.wp[k] = nil end
function obj:addWaypoint(zone, title, hint, x, h, y, color, active, notify, key)
	assert(not self.wp[key] and (key == route or key == berthRoute or key == claimsRoute or key == deskRoute or key == f.marker) and zone == "chandrila" and h == 0 and color == WAYPOINT_YELLOW)
	assert(active and notify and #title > 0 and #hint > 0)
	self.wp[key] = {x, y, title}
	return 200
end
function obj:sendSystemMessage(line) self.messages = self.messages .. "\n" .. line end
function giveItem(bag, path, slot)
	assert(not bag.full and slot == -1 and (path == "object/tangible/furniture/decorative/microphone_s01.iff"
		or path == "object/tangible/furniture/cheap/chair_s01.iff"
		or path == "object/tangible/furniture/all/frn_all_lamp_desk_s01_lit.iff"
		or path == "object/tangible/furniture/all/frn_all_potted_plants_sml_s01.iff"))
	if bag.fail then return end
	bag[#bag + 1] = setmetatable({path = path}, {__index = obj})
	return bag[#bag]
end
function addConversationTemplate(id, t)
	assert(id == "chandrila_no_objection" and t.luaClassHandler == "ChandrilaFloorHandler")
	template = t
	for _, s in ipairs(t.screens) do
		assert(not screens[s.id] and #s.customDialogText > 0)
		assert((s.stopConversation == "true") == (#s.options == 0))
		screens[s.id] = s
	end
	for _, s in pairs(screens) do
		for _, option in ipairs(s.options) do assert(#option[1] > 0 and screens[option[2]], option[2]) end
	end
end
dofile(root .. "mobile/conversations/chandrila/no_objection.lua")
function template:getScreen(id) return assert(screens[id], id) end
function ConvoScreen:removeAllOptions()
	assert(self ~= screens[self.id])
	self.options = {}
end
function obj:addBankCredits(amount, notify)
	assert((amount == 150 or amount == 250) and notify)
	self.bank = (self.bank or 0) + amount
end
function ConvoScreen:getOptionCount() return #self.options end
function ConvoScreen:cloneScreen()
	local options = {}
	for i, pair in ipairs(self.options) do options[i] = pair end
	return setmetatable({options = options}, {__index = self})
end
function ConvoScreen:addOption(label, link)
	assert(#label > 0 and screens[link] and self ~= screens[self.id])
	table.insert(self.options, {label, link})
end
dofile(root .. "screenplays/quests/chandrila_floor.lua")
dofile(root .. "screenplays/quests/chandrila_berth.lua")
dofile(root .. "screenplays/quests/chandrila_claims.lua")
dofile(root .. "screenplays/quests/chandrila_desk.lua")
local handler = ChandrilaFloorHandler
local journal = require("screenplays.quests.chandrila_floor_journal")
local debate = require("screenplays.quests.chandrila_floor_ballots")
local count = 0
local function addContacts(residents)
	for role, c in pairs(residents) do
		count = count + 1
		contacts[role] = setmetatable({cell = c.cell, role = role, id = 500 + count}, {__index = obj})
		f.slots["ChandrilaCivilianLife:" .. c.slot] = contacts[role].id
	end
end
addContacts(journal.contacts)
assert(count == 6)
addContacts(ChandrilaBerth.contacts)
assert(count == 10)
local function new(history)
	local p = f.player()
	p.floor, p.berth, p.claims, p.messages, p.stage = {}, {}, {}, "", history
	if history then p.lift.stage, p.lastRescue = "done", "4" end
	p.wp[f.marker], p.wp[f.route], p.wp[rescue] = true, true, true
	p.book[f.marker], p.book[f.route], p.book[rescue] = true, true, true
	return p
end
local function check(p, i, expected)
	local nextScreen = handler:getNextConversationScreen(template, p, i, p.npc)
	local result = handler:runScreenHandlers(template, p, p.npc, i, nextScreen)
	assert(result.id == expected, (p.claims.stage or p.berth.stage or p.floor.stage or "new") .. ": expected " .. expected .. ", got " .. result.id)
	p.last = result
	return result.customDialogText
end
local function open(p, role, expected)
	p.npc, p.cell, p.last = contacts[role], contacts[role].cell, nil
	return check(p, -1, expected)
end
local function click(p, id, expected)
	for i, option in ipairs(p.last.options) do
		if option[2] == id then return check(p, i - 1, expected or id) end
	end
	error("Missing " .. id .. " from " .. p.last.id)
end
local function steps(p, path)
	for id in path:gmatch("%S+") do click(p, id) end
end
local function reject(p, role, action)
	local stage, items, rule = p.floor.stage, #p.bag, p.floor.rule
	local phase, signed = p.berth.stage, p.berth.signed
	local step, seal = p.claims.stage, p.claims.signed
	local result = handler:runScreenHandlers(template, p, contacts[role], 0, screens[action])
	assert(result.id == "away" and stage == p.floor.stage and items == #p.bag and rule == p.floor.rule)
	assert(phase == p.berth.stage and signed == p.berth.signed)
	assert(step == p.claims.stage and seal == p.claims.signed)
end
local function preserved(p)
	for _, k in ipairs({f.other, f.marker, f.route, rescue}) do assert(p.wp[k] and p.book[k]) end
end
return {
	boat = f, contacts = contacts, keys = keys, route = route, screens = screens, debate = debate,
	new = new, open = open, click = click, steps = steps, reject = reject, preserved = preserved
}
