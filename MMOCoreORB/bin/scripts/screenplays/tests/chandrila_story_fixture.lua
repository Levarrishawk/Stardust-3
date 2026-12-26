-- Standalone Lua 5.3 from the Stardust-3 root. Exercise the real option links,
-- conversation handler and Journal module with independent character records.
local root = "MMOCoreORB/bin/scripts/"
package.path = root .. "?.lua;" .. package.path
local function inherit(self, fields) return setmetatable(fields, {__index = self}) end
Object, ScreenPlay = {new = inherit}, {new = inherit}
local function identity(x) return x end
CreatureObject, SceneObject, AiAgent, PlayerObject = identity, identity, identity, identity
LuaConversationTemplate, LuaConversationScreen, LuaConversationSession = identity, identity, identity
local lift, route = "ChandrilaSecondLift", "quest/chandrila_second_lift"
local name, marker = "ChandrilaOutsideBoat", "quest/chandrila_outside_boat"
local keys = {"quest/chandrila_five_boats", "quest/chandrila_day_at_nayli", "quest/chandrila_harness",
	"quest/chandrila_somebody_elses_voice", marker}
local contacts, slots, screens, seen = {}, {}, {}, {}
local obj, template = {}, nil
local function contact(role, slot, x, y, cell)
	local npc = inherit(obj, {role = role, id = x, cell = cell or 0, x = x, y = y})
	contacts[role], slots["ChandrilaCivilianLife:" .. slot] = npc, npc.id
end
contact("sovel", "tea:1", 143, -3053)
contact("ilo", "pavilion:1", -5244, 317)
contact("visitor", "nursery:2", -5303, 309)
contact("dena", "survey:1", -5021, 4075)
contact("cala", "capitol:1", 600, -2937, 35791552)
contact("tem", "theater:2", 668, -3094, 35791775)
contact("keeper", "nursery:1", -5305, 311)
contact("len", "house:1", -5203, 314, 35792086)
contact("miri", "house:2", -5203, 314, 35792086)
contacts.miri.id = 110
slots["ChandrilaCivilianLife:house:2"] = 110
contact("apprentice", "survey:2", -5018, 4076)
function registerScreenPlay(id, active) assert((id == name and not active) or (id == lift and active)) end
function readData(k) return slots[k] or 0 end
function readScreenPlayData(p, id, k)
	if id == lift then return p.lift[k] or "" end
	assert(id == name and k == "stage") return p.stage or ""
end
function writeScreenPlayData(p, id, k, v)
	if id == lift then p.lift[k] = v return end
	assert(id == name and k == "stage") p.stage = v
end
function deleteScreenPlayData(p, id, k)
	if id == lift then p.lift[k] = nil return end
	assert(id == name and k == "stage") p.stage = nil
end
function getHashCode(k) return k end
function obj:getObjectID() return self.id end
function obj:getParentID() return self.cell end
function obj:isAiAgent() return self.role ~= nil end
function obj:getZoneName() return self.zone or "chandrila" end
function obj:getCreatureTemplateName() return "chandrila_" .. self.role end
function obj:isPlayerCreature() return self.player end
function obj:getPlayerObject() if self.player and not self.offline then return self end end
function obj:isDead() return self.dead end
function obj:isIncapacitated() return self.incap end
function obj:isInCombat() return self.combat end
function obj:getDistanceTo3d() return self.distance or 2 end
function obj:getSlottedObject(slot) assert(slot == "inventory") return self.bag end
function obj:isContainerFullRecursive() return self.full end
function obj:setCustomObjectName(text) self.label = text end
function obj:sendSystemMessage(s) assert(#s > 0) self.message = s end
function giveItem(bag, path, slot)
	assert(not bag.full and slot == -1 and (path == "object/tangible/trophy/picture_handheld_s01.iff"
		or path == "object/tangible/item/con_drinking_glass_01.iff"))
	if bag.fail then return end
	bag[#bag + 1] = inherit(obj, {path = path})
	return bag[#bag]
end

-- Mirror the native task-0 grant. Seed a Moraband entry and marker to catch
-- accidental clearing of unrelated progress, including on withdrawal.
WAYPOINT_YELLOW = 7
local other = "quest/mora_water"
local function player()
	return inherit(obj, {player = true, lift = {}, cell = 0, book = {[other] = true}, wp = {[other] = true},
		bag = inherit(obj, {}), notices = 0})
end
function obj:removeWaypointBySpecialType(k) assert(k == marker or k == route) self.wp[k] = nil end
function obj:addWaypoint(zone, label, desc, x, h, y, color, active, notify, k)
	assert(zone == "chandrila" and h == 0 and label and desc and active and notify and color == WAYPOINT_YELLOW)
	assert((k == marker or k == route) and not self.wp[k])
	self.wp[k] = {x, y}
	return 101
end
function obj:isJournalQuestActive(k) return self.book[k] and not self.book[k].done end
function obj:isJournalQuestComplete(k) return self.book[k] and self.book[k].done end
function obj:activateJournalQuest(k, notify)
	assert(k:match("^quest/chandrila_") and not self.book[k])
	self.book[k] = {live = {[0] = true}, past = {}}
	if notify then self.notices = self.notices + 1 end
end
function obj:completeJournalQuest(k, notify)
	assert(self:isJournalQuestActive(k) and not next(self.book[k].live))
	self.book[k].done = true
	if notify then self.notices = self.notices + 1 end
end
function obj:clearJournalQuest(k) assert(self.book[k]) self.book[k] = nil end
function obj:isJournalQuestTaskActive(k, n) return self.book[k].live[n] end
function obj:isJournalQuestTaskComplete(k, n) return self.book[k].past[n] end
function obj:activateJournalQuestTask(k, n, notify)
	assert(self:isJournalQuestActive(k) and n >= 0 and n <= 15)
	if self.book[k].live[n] then return end
	self.book[k].live[n], self.book[k].past[n] = true, nil
	if notify then self.notices = self.notices + 1 end
end
function obj:clearJournalQuestTask(k, n)
	self.book[k].live[n], self.book[k].past[n] = nil, nil
end
function obj:completeJournalQuestTask(k, n)
	assert(self.book[k].live[n])
	self.book[k].live[n], self.book[k].past[n] = nil, true
end

dofile(root .. "mobile/conversation.lua")
dofile(root .. "screenplays/conv_handler.lua")
function addConversationTemplate(id, t)
	assert(id == "chandrila_outside_boat" and t.luaClassHandler == "ChandrilaBoatHandler")
	template = t
	for _, s in ipairs(t.screens) do
		assert(not screens[s.id] and #s.customDialogText > 0)
		assert((s.stopConversation == "true") == (#s.options == 0))
		screens[s.id] = s
	end
	for _, s in pairs(screens) do
		for _, link in ipairs(s.options) do assert(#link[1] > 0 and screens[link[2]], link[2]) end
	end
end
function ConvoTemplate:getScreen(id) return assert(screens[id], id) end
function ConvoScreen:getScreenID() return self.id end
function ConvoScreen:getOptionLink(i) return self.options[i + 1][2] end
function ConvoScreen:cloneScreen() return inherit(self, {}) end
function ConvoScreen:setCustomDialogText(s) assert(#s > 0) self.customDialogText = s end
function obj:getConversationSession() return self end
function obj:getLastConversationScreen() return self.last end
dofile(root .. "mobile/conversations/chandrila/outside_boat.lua")
dofile(root .. "screenplays/quests/chandrila_outside_boat.lua")
dofile(root .. "screenplays/quests/chandrila_second_lift.lua")
local handler = ChandrilaBoatHandler
local function run(p, npc, option, expected)
	local screen = handler:getNextConversationScreen(template, p, option, npc)
	local result = handler:runScreenHandlers(template, p, npc, option, screen)
	assert(result.id == expected, tostring(p.stage) .. " expected " .. expected .. ", got " .. result.id)
	seen[result.id] = true
	p.last = result
end
local function open(p, role, expected)
	p.npc, p.cell, p.last = contacts[role], contacts[role].cell, nil
	run(p, p.npc, -1, expected)
end
local function click(p, link, expect)
	for i, option in ipairs(p.last.options) do
		if option[2] == link then return run(p, p.npc, i - 1, expect or link) end
	end
	error("No " .. link .. " from " .. p.last.id)
end
local function choose(p, path)
	for id in path:gmatch("%S+") do click(p, id) end
end
local function reject(p, npc, action)
	local stage, items, course = p.stage, #p.bag, p.lift.stage
	local result = handler:runScreenHandlers(template, p, npc, 0, screens[action])
	assert(result.id == "away" and p.stage == stage and #p.bag == items and p.lift.stage == course)
	seen.away = true
end
return {
	obj = obj, slots = slots, contacts = contacts, screens = screens, seen = seen,
	player = player, open = open, click = click, choose = choose, reject = reject,
	keys = keys, marker = marker, other = other, route = route
}
