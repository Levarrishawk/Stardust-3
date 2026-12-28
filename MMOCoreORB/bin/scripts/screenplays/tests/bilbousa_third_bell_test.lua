-- Standalone Lua 5.3 from Stardust-3 root. Exercise actual roster registration,
-- conversation links, event callbacks and datapad helper with a local fake world.
local root = "MMOCoreORB/bin/scripts/"
package.path = root .. "?.lua;" .. package.path
local function inherit(self, fields) return setmetatable(fields, {__index = self}) end
local function identity(p) return p end
Object, Creature, ScreenPlay = {new = inherit}, {new = inherit}, {new = inherit}
CreatureObject, SceneObject, AiAgent, PlayerObject = identity, identity, identity, identity
LuaConversationTemplate, LuaConversationScreen, LuaConversationSession, LuaObjectMenuResponse = identity, identity, identity, identity
NAME_TAG, NONE, AIENABLED, INVULNERABLE, CONVERSABLE, INTERESTING, AI_STATIC, WAYPOINT_YELLOW = 1, 0, 2, 4, 8, 16, 32, 7
local case, key = "BilbousaThirdBell", "quest/bilbousa_third_bell"
local world, data, cast, templates, props, pages = {}, {}, {}, {}, {}, {}
local enabled, nextId, missing, retry, convo = false, 100, true
local actor = {}
AGGRESSIVE, ENEMY, PACK, STALKER = 8, 16, 32, 64
local clock, timers, failMob = 100, {}
AI_STATIONARY, AI_NOAIAGGRO, AI_ESCORT, AI_FOLLOW, AI_FOLLOWING, ATTACKABLE, OBJECTDESTRUCTION = 1,2,3,4,5,6,7
function getTimestamp() return clock end
function deleteData(k) data[k] = nil end
function actor:getWorldPositionX() return self.x end
function actor:getWorldPositionY() return self.y end
function actor:isRidingMount() return self.mounted end
function actor:isOnline() return not self.offline end
function actor:setMovementState(state) assert(state == AI_FOLLOWING) end
function actor:setAITemplate() assert(self.follow) end
function actor:setFollowObject(p) self.follow = p end
function actor:setDefender(p) self.target = p end
function actor:removeObjectFlag(flag) assert(flag == AI_STATIONARY) end
function actor:destroyObjectFromWorld() assert(not self.follow) world[self.id] = nil end
function actor:sendQuestTaskTimer(k,n,label,seconds)
	assert(k == key and n >= 9 and n <= 11 and label and seconds >= 0 and seconds <= 900)
	self.remaining = seconds
end
function createObserver(event,name,method,npc)
	assert(event == OBJECTDESTRUCTION and name == case and method == "hunterDown")
	npc.observed = true
end

local function make(t)
	nextId = nextId + 1
	t.id = t.id or nextId
	world[t.id] = inherit(actor, t)
	return t
end
function getSceneObject(id) return world[id] end
function readData(k) return data[k] or 0 end
function writeData(k, v) data[k] = v end
function readScreenPlayData(p, name, field) assert(name == case) return p.saved[field] or "" end
function writeScreenPlayData(p, name, field, v) assert(name == case and type(v) == "string") p.saved[field] = v end
function deleteScreenPlayData(p, name, field) assert(name == case) p.saved[field] = nil end
function getHashCode(s) assert(s == key) return s end
function registerScreenPlay(n, active) assert(_G[n] and active) end
function isZoneEnabled(z) assert(z == "hutta") return enabled end
function getWorldFloor(x, y, z) assert(z == "hutta" and x and y) return 80 end
function createEvent(ms, name, method, p, args)
	if name == "BilbousaStreetLife" then return end
	if method == "checkEscape" then
		assert(name == case and ms == 3000 and not p)
		timers[tonumber(args:match("^%d+"))] = args
		return
	end
	assert(ms == 60000 and name == case and method == "start" and not p and args == "")
	retry = true
end
-- Match the two uint16 task fields used by PlayerQuestData. Quest activation
-- starts task 0, reactivating a completed task clears its old completion.
local function bit(k, n)
	assert(k == key and n >= 0 and n < 16)
	return 1 << n
end
function actor:isJournalQuestActive(k) assert(k == key) return self.journal and not self.journal.done end
function actor:isJournalQuestComplete(k) assert(k == key) return self.journal and self.journal.done end
function actor:activateJournalQuest(k)
	assert(k == key and not self.journal)
	self.journal = {active=1, complete=0}
end
function actor:clearJournalQuest(k) assert(k == key) self.journal = nil end
function actor:completeJournalQuest(k)
	assert(k == key and self.journal.active == 0)
	self.journal.done = true
end
function actor:isJournalQuestTaskActive(k, n) return self.journal.active & bit(k,n) ~= 0 end
function actor:isJournalQuestTaskComplete(k, n) return self.journal.complete & bit(k,n) ~= 0 end
function actor:activateJournalQuestTask(k, n)
	local j, b = self.journal, bit(k,n)
	j.active, j.complete = j.active | b, j.complete & ~b
end
function actor:completeJournalQuestTask(k, n)
	local j, b = self.journal, bit(k,n)
	assert(j.active & b ~= 0)
	j.active, j.complete = j.active & ~b, j.complete | b
end
function actor:clearJournalQuestTask(k, n)
	local j, b = self.journal, bit(k,n)
	j.active, j.complete = j.active & ~b, j.complete & ~b
end

local function checkJournal(p)
	local state = p.saved.stage
	if not state or state == "offer" then assert(not p.journal) return end
	local sold = state == "broker" or state == "done_sold"
	local route = {"pin", "fit", "hem", "load", "parcel", "roll", "broker", "power", "bell",
		"ford", "defend", "dock", "ashore", "done_home", "done_testify", "done_sold"}
	local complete, active = 0, 0
	local done = state:match("^done_")
	for i, name in ipairs(route) do
		local b = 1 << (i-1)
		if name == state then
			if done then complete = complete | b else active = b end
			break
		end
		if i <= 6 or (i == 7 and sold) or (not sold and i >= 8 and i <= 13 and (i ~= 11 or p.saved.method == "fight")) then
			complete = complete | b
		end
	end
	local j = assert(p.journal, state)
	assert(j.active == active and j.complete == complete and not j.done == not done, state)
end

function actor:getObjectID() return self.id end
function actor:getZoneName() return self.zone or "hutta" end
function actor:getParentID() return self.cell or 0 end
function actor:isBuildingObject() return self.building end
function actor:isCellObject() return self.room end
function actor:isAiAgent() return self.template ~= nil end
function actor:isPlayerCreature() return self.player end
function actor:getCreatureTemplateName() return self.template end
function actor:isDead() return self.dead end
function actor:isIncapacitated() return self.down end
function actor:isInCombat() return self.combat end
function actor:getPlayerObject() if not self.offline then return self end end
function actor:getDistanceTo3d(o) return ((self.x-o.x)^2 + (self.y-o.y)^2 + (self.h-o.h)^2)^.5 end
function actor:setCustomObjectName(name) self.name = name end
function actor:setObjectMenuComponent(menu) self.menu = menu end
function actor:setMoodString(mood) self.mood = mood end
function actor:addObjectFlag(flag) self.flag = flag end
function actor:getSlottedObject(slot) assert(slot == "inventory") return self end
function actor:isContainerFullRecursive() return self.full end
function actor:sendSystemMessage(message) assert(#message > 0) self.message = message end
function actor:removeWaypointBySpecialType(k) self.wp[k] = nil end
function actor:addWaypoint(z, label, desc, x, h, y, color, active, notify, k)
	assert(k == key and not self.wp[k] and z == "hutta" and h == 0 and color == 7 and active and notify)
	self.wp[k] = {x = x, y = y, text = label .. desc}
	return 1
end
function actor:addBankCredits(value, notify) assert(notify and self.saved.stage:match("^done_")) self.bank = self.bank + value end
function actor:addRadialMenuItem(id, kind, text) assert(kind == 3 and text ~= "") self[id] = text end
function actor:getConversationSession() return self end
function actor:getLastConversationScreen() return self.last end
function giveItem(p, path, quality)
	assert(path == "object/tangible/furniture/decorative/tatooine_tapestry.iff" and quality == -1 and not p.full)
	if p.fail then return end
	local item = make{}
	table.insert(p.items, item)
	return item
end
function spawnSceneObject(z, path, x, h, y, cell, a)
	local heading = {[-776]=270, [-757]=90, [-1050]=90, [-1163]=90}
	assert(z == "hutta" and cell == 0 and h == 80 and a == math.rad(heading[x] or 0))
	if missing and path:find("terminal") then return end
	local prop = make{x = x, y = y, h = h, path = path}
	table.insert(props, prop)
	return prop
end
function spawnMobile(z, t, delay, x, h, y, a, cell)
	assert(z == "hutta" and delay == 0)
	if t == "bilbousa_bell_welder" then assert(x == -977 and y == 1669) end
	if t == "bilbousa_bell_miner" then assert(x == -983 and y == 1669) end
	if t == failMob then return end
	local npc = make{template = t, x = x, y = y, h = h, cell = cell}
	local spec = assert(templates[t], t)
	if spec.conversationTemplate == "bilbousa_third_bell" then
		local role = t:match("^bilbousa_(.+)$")
		assert(spec.optionsBitmask == INVULNERABLE + CONVERSABLE + (role == "fitter" and INTERESTING or 0))
		assert(not cast[role] or cast[role].dead)
		cast[role] = npc
	end
	return npc
end
CreatureTemplates = {}
function CreatureTemplates:addCreatureTemplate(t, k) templates[k] = t end
dofile(root .. "mobile/townsperson/commoner.lua")
dofile(root .. "mobile/hutta/bilbousa_residents.lua")
dofile(root .. "mobile/hutta/hutta_akk_dog.lua")
dofile(root .. "mobile/hutta/hutta_cartel_enforcer.lua")
dofile(root .. "mobile/hutta/bilbousa_escape.lua")
for _, role in ipairs({"handler","hound"}) do
	local spec = templates["bilbousa_bell_" .. role]
	assert(spec.level and spec.pvpBitmask == ATTACKABLE and spec.baseXp == 0 and #spec.lootGroups == 0)
end
dofile(root .. "mobile/conversation.lua")
function addConversationTemplate(n, template)
	assert(n == "bilbousa_third_bell" and template.luaClassHandler == "ThirdBellHandler")
	convo = template
	for _, s in ipairs(template.screens) do
		assert(not pages[s.id] and #s.customDialogText > 0 and #s.options <= 5)
		pages[s.id] = s
	end
end
function ConvoTemplate:getScreen(id) return assert(pages[id], id) end
function ConvoScreen:getScreenID() return self.id end
function ConvoScreen:getOptionLink(i) return assert(self.options[i+1])[2] end
function ConvoScreen:cloneScreen() return inherit(self, {}) end
function ConvoScreen:setCustomDialogText(text) self.customDialogText = text end
dofile(root .. "mobile/conversations/hutta/bilbousa_third_bell.lua")
for _, page in pairs(pages) do
	for _, option in ipairs(page.options) do assert(pages[option[2]], option[2]) end
end
dofile(root .. "screenplays/conv_handler.lua")
dofile(root .. "screenplays/cities/bilbousa_street_life.lua")
dofile(root .. "screenplays/quests/bilbousa_third_bell.lua")
local quest, dialog = BilbousaThirdBell, ThirdBellHandler
quest:start()
assert(#props == 0)
enabled = true
for building, cell in pairs({[390000018]=390000021, [390000074]=390000080}) do
	make{id=building, building=true}
	make{id=cell, room=true, cell=building}
end
BilbousaStreetLife:start()
local count = 0
for _, npc in pairs(cast) do count = count + 1 assert(npc.flag == AI_STATIC) end
assert(count == 4)
quest:start()
assert(#props == 3 and retry)
missing = false
quest:start()
quest:start()
assert(#props == 6 and cast.bell_pilot.flag == AI_STATIC)
local function site(name)
	local item = assert(world[readData(case .. ":site:" .. name)])
	assert(item.menu == "ThirdBellMenu" and item.name)
	return item
end

local function player(saved)
	return make{player=true, saved=saved or {}, wp={other=true}, bank=0, items={}}
end
local function move(p, o)
	p.x, p.h, p.y, p.cell = o.x, o.h, o.y, o.cell
end
local function say(p, role, opening, ...)
	local npc = assert(cast[role], role)
	move(p, npc)
	p.last = nil
	local function show(i, expected)
		local s = dialog:getNextConversationScreen(convo, p, i, npc)
		p.last = dialog:runScreenHandlers(convo, p, npc, i, s)
		assert(p.last.id == expected, role .. " expected " .. expected .. " got " .. p.last.id)
	end
	show(-1, opening)
	for _, target in ipairs({...}) do
		local index
		for i, option in ipairs(p.last.options) do if option[2] == target then index = i-1 end end
		local expected = target
		if (target == "home" or target == "sold" or target == "testify") and (p.full or p.fail) then expected = "full" end
		show(assert(index, target), expected)
	end
	checkJournal(p)
	return p.last.customDialogText
end
local function use(p, name, id, expected)
	local o = site(name)
	move(p, o)
	assert(p.wp[key].x == o.x and p.wp[key].y == o.y)
	local menu = inherit(actor, {})
	ThirdBellMenu:fillObjectMenuResponse(o, menu, p)
	assert(menu[id])
	assert(ThirdBellMenu:handleObjectMenuSelect(o, p, id) == 0 and p.saved.stage == expected)
	checkJournal(p)
end

local function member(p, name)
	return world[readData(case .. ":escape:" .. p.id .. ":" .. name)]
end
local function catchUp(p, where)
	local here = site(where)
	move(p, here)
	for _, name in ipairs({"miner", "welder"}) do
		local npc = member(p, name)
		assert(npc.follow == p)
		move(npc, here)
	end
end
local function tick(p)
	quest:checkEscape(nil, assert(timers[p.id]))
	checkJournal(p)
end
local function kill(p, name, attacker)
	local npc = member(p, name)
	assert(npc.observed and npc.target == p)
	npc.dead = true
	assert(quest:hunterDown(npc, attacker) == 1)
	world[npc.id] = nil
end

-- The quest also works before any other case is open.
local function prepare(p, supply)
	say(p, "fitter", "offer", "ramp", "reason", "accept")
	local wp = p.wp[key]
	assert(wp.text:match("1/7") and not quest:getCase(p))
	say(p, "fitter", "working", "directions")
	assert(p.wp[key].x == wp.x and p.wp.other)
	move(p, cast.purser)
	local text = dialog:runScreenHandlers(convo, p, cast.purser, -1, pages.pin).customDialogText
	assert(not p.finch or text:find("Tin Finch"))
	say(p, "purser", "pin", "stamp", "take_pin")
	say(p, "fitter", "fit", "weaver")
	assert(p.wp[key].text:match("2/7"))
	ThirdBellMenu:handleObjectMenuSelect(site("hem"), p, 20)
	assert(p.saved.stage == "hem")
	use(p, "hem", 20, "load")
	assert(p.saved.map:find("M%-77") and p.wp[key].text:match("3/7"))
	say(p, "loader", "load", "kit", supply)
	assert(p.saved.supply == supply)
	move(p, site("hem"))
	ThirdBellMenu:handleObjectMenuSelect(site("hem"), p, 20)
	assert(p.saved.stage == "parcel")
	use(p, "hem", 21, "roll")
	assert(p.wp[key].text:match("4/7"))
end

local function launch(p)
	use(p, "roll", 22, "power")
	use(p, "power", 24, "power")
	use(p, "power", 25, "bell")
	p.mounted = true
	use(p, "bell", 26, "bell")
	p.mounted = false
	use(p, "bell", 26, "ford")
	assert(p.remaining == 900 and p.wp[key].text:match("6/7"))
	tick(p)
end

local function finish(p, ending)
	local sold = ending == "sold"
	local role, opening = sold and "broker" or "bell_pilot", sold and "broker" or "ashore"
	local function choose()
		if sold then say(p, role, opening, "price", "terms", ending)
		else say(p, role, opening, "account", ending) end
	end
	p.full = true
	choose()
	p.full, p.fail = false, true
	choose()
	assert(#p.items == 0 and p.bank == 0 and p.saved.stage == opening)
	p.fail = false
	choose()
	dialog:runScreenHandlers(convo, p, cast[role], 0, pages[ending])
	assert(p.bank == (sold and 4000 or 3000) and #p.items == 1 and p.items[1].name:find("Nima"))
	assert(not p.wp[key] and p.wp.other and p.saved.stage == "done_" .. ending)
	p.items, p.journal = {}, nil
	quest:playerLoggedIn(p)
	checkJournal(p)
	local outcome, supply, method, map = quest:getCase(p)
	assert(outcome == ending and supply == p.saved.supply and method == p.saved.method and map:find("Seven Suns"))
	local recap = say(p, "fitter", "lead", "record")
	assert(recap:find("west intake") and (not p.finch or recap:find("M%-77/6")))
	say(p, "bell_pilot", sold and "empty" or "safe")
end

local sold = player()
prepare(sold, "papers")
use(sold, "roll", 23, "broker")
finish(sold, "sold")
assert(sold.saved.method == "betrayal")

BilbousaTinFinch = {getCase = function(_, p) if p.finch then return p.finch, "sealed", "M-77/6" end end}
for i, other in ipairs({"workers", "hutt", "self", "guild", "pirates"}) do
	local p, supply = player(), i % 2 == 1 and "papers" or "whistle"
	p.finch = other
	prepare(p, supply)
	use(p, "roll", 23, "broker")
	say(p, "broker", "broker", "terms", "retract")
	launch(p)
	catchUp(p, "ford")
	member(p, "miner").x = p.x + 20
	local id = supply == "papers" and 27 or 28
	use(p, "ford", id, "ford")
	catchUp(p, "ford")
	ThirdBellMenu:handleObjectMenuSelect(site("ford"), p, id == 27 and 28 or 27)
	assert(p.saved.stage == "ford")
	clock = clock + 60
	use(p, "ford", id, "dock")
	assert(p.saved.method == supply and p.remaining == 840 and not member(p, "handler"))
	catchUp(p, "dock")
	use(p, "dock", 30, "ashore")
	assert(not member(p, "miner") and p.remaining == 0 and p.wp[key].text:match("7/7"))
	tick(p)
	finish(p, i % 2 == 1 and "home" or "testify")
end

-- Concurrent groups, shared kills, missing actors, stale timers and logout.
local a, b = player(), player()
for _, p in ipairs({a,b}) do
	prepare(p, "papers")
	launch(p)
	catchUp(p, "ford")
	use(p, "ford", 29, "defend")
end
kill(a, "handler", b)
kill(b, "hound", a)
tick(a)
tick(b)
assert(a.saved.stage == "defend" and b.saved.stage == "defend")
kill(a, "hound", a)
tick(a)
assert(a.saved.stage == "dock" and a.saved.method == "fight")
catchUp(a, "dock")
use(a, "dock", 30, "ashore")
finish(a, "testify")

local old = timers[b.id]
b.offline = true
quest:checkEscape(nil, old)
assert(not member(b, "handler") and not member(b, "welder"))
b.offline = false
quest:playerLoggedIn(b)
assert(b.saved.stage == "bell" and b.saved.map and not b.saved.method)
failMob = "bilbousa_bell_miner"
use(b, "bell", 26, "bell")
assert(not member(b, "welder"))
failMob = nil
use(b, "bell", 26, "ford")
quest:checkEscape(nil, old)
assert(b.saved.stage == "ford" and member(b, "miner"))
clock = clock + 900
tick(b)
assert(b.saved.stage == "bell" and b.remaining == 0)
use(b, "bell", 26, "ford")
catchUp(b, "ford")
failMob = "bilbousa_bell_hound"
use(b, "ford", 29, "bell")
assert(not member(b, "handler"))
failMob = nil
use(b, "bell", 26, "ford")
member(b, "miner").x = b.x + 65
tick(b)
assert(b.saved.stage == "bell")
use(b, "bell", 26, "ford")
say(b, "fitter", "working", "confirm", "withdraw")
assert(not b.saved.map and not b.saved.supply and not b.wp[key] and b.wp.other and not member(b, "miner"))
tick(b)
say(b, "fitter", "offer", "accept")
print("PASS The Third Bell - both supplies, combat, three outcomes, Tin Finch links, concurrent escorts, journal and recovery")
