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
local case = "BilbousaGuildContracts"
local world, data, cast, templates, props, conversations = {}, {}, {}, {}, {}, {}
local enabled, nextId, missing, retry, lok = false, 100, true, false, false
local actor = {}
ATTACKABLE, OBJECTDESTRUCTION, AGGRESSIVE, ENEMY, PACK, MOB_NPC, MOB_DROID, HERBIVORE = 1, 2, 4, 8, 16, 32, 64, 128
local tatooine = false
function actor:hasEffectiveSkill(skill) return self.master and skill == "combat_bountyhunter_master" end
function actor:isRidingMount() return self.mounted end
function actor:isCreatureObject() return self.player or self.template or self.owner end
function actor:getOwner() return self.owner end
function actor:getWorldPositionX() return self.x end
function actor:getWorldPositionY() return self.y end
function actor:isGrouped() return self.party ~= nil end
function actor:getGroupSize() return #self.party end
function actor:getGroupMember(i) return self.party[i+1] end
function actor:isGroupedWith(p) return self.party and self.party == p.party end
function actor:setDefender(p) self.defender = p end
function actor:getHAM(i) assert(i == 0) return self.ham end
function actor:getMaxHAM(i) assert(i == 0) return 49000 end
function actor:setHAM(i, v) assert(i == 0 and v <= 49000) self.ham = v end
function actor:teleport(x,h,y,c) assert(c == 0 and self.zone == "lok") self.x, self.h, self.y = x,h,y end
function actor:setAppearance(s) assert(s:match("^object/mobile/shared_")) self.face = s end
function actor:getSlottedObject(s) assert(s == "inventory") return self end
function actor:isContainerFullRecursive() return self.full end
function giveItem(bag, path, quality)
	assert(path:match("^object/tangible/furniture/") and quality == -1 and not bag.full)
	if bag.fail then return end
	local item = inherit(actor, {path=path})
	table.insert(bag.items, item)
	return item
end
function createObserver(event,name,method,npc)
	assert(event == OBJECTDESTRUCTION and name == case and method == "targetDown")
	npc.observed = true
end
local clock, timers, failMob = 100, {}
function getTimestamp() return clock end
function deleteData(k) data[k] = nil end
function actor:isOnline() return not self.offline end
function actor:destroyObjectFromWorld() world[self.id] = nil end

local function make(t)
	nextId = nextId + 1
	t.id = t.id or nextId
	world[t.id] = inherit(actor, t)
	return t
end
function getSceneObject(id) return world[id] end
function readData(k) return data[k] or 0 end
function writeData(k, v) data[k] = v end
function readScreenPlayData(p, name, field)
	local record = name == case and p.saved or p.history[name]
	return record and record[field] or ""
end
function clearScreenPlayData(p, name) assert(name == case) p.saved = {} end
function writeScreenPlayData(p, name, field, v) assert(name == case and type(v) == "string") p.saved[field] = v end
function deleteScreenPlayData(p, name, field) assert(name == case) p.saved[field] = nil end
function getHashCode(s) assert(s:match("^quest/bilbousa_guild_")) return s end
function registerScreenPlay(n, active) assert(_G[n] and active) end
function isZoneEnabled(z) return enabled and (z == "hutta" or z == "lok" and lok or z == "tatooine" and tatooine) end
function getWorldFloor(x, y, z) assert(isZoneEnabled(z) and x and y) return 80 end
function createEvent(ms, name, method, p, args)
	assert(name == case and not p)
	if method == "checkHunt" then
		assert(ms == 2000)
		timers[tonumber(args:match(":(%d+)$"))] = args
	else
		assert(ms == 60000 and method == "start" and args == "")
		retry = true
	end
end
-- Match the two uint16 task fields used by PlayerQuestData. Quest activation
-- starts task 0, reactivating a completed task clears its old completion.
local function bit(k, n)
	assert(k ~= nil and n >= 0 and n < 16)
	return 1 << n
end
function actor:isJournalQuestActive(k) assert(k ~= nil) return self.log[k] and not self.log[k].done end
function actor:isJournalQuestComplete(k) assert(k ~= nil) return self.log[k] and self.log[k].done end
function actor:activateJournalQuest(k)
	assert(k ~= nil and not self.log[k])
	self.log[k] = {active=1, complete=0}
end
function actor:clearJournalQuest(k) assert(k ~= nil) self.log[k] = nil end
function actor:completeJournalQuest(k)
	assert(k ~= nil and self.log[k].active == 0)
	self.log[k].done = true
end
function actor:isJournalQuestTaskActive(k, n) return self.log[k].active & bit(k,n) ~= 0 end
function actor:isJournalQuestTaskComplete(k, n) return self.log[k].complete & bit(k,n) ~= 0 end
function actor:activateJournalQuestTask(k, n)
	local j, b = self.log[k], bit(k,n)
	j.active, j.complete = j.active | b, j.complete & ~b
end
function actor:completeJournalQuestTask(k, n)
	local j, b = self.log[k], bit(k,n)
	assert(j.active & b ~= 0)
	j.active, j.complete = j.active & ~b, j.complete | b
end
function actor:clearJournalQuestTask(k, n)
	local j, b = self.log[k], bit(k,n)
	j.active, j.complete = j.active & ~b, j.complete & ~b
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
function actor:sendSystemMessage(message) assert(#message > 0) self.message = message end
function actor:removeWaypointBySpecialType(k) self.wp[k] = nil end
function actor:addWaypoint(z, label, desc, x, h, y, color, active, notify, k)
	assert(k:match('^quest/bilbousa_guild_') and not self.wp[k] and isZoneEnabled(z) and h == 0 and color == 7 and active and notify)
	self.wp[k] = {zone = z, x = x, y = y, text = label .. desc}
	return 1
end
function actor:addBankCredits(value, notify)
	assert(notify and not self.saved.job)
	self.bank = self.bank + value
end
function actor:addRadialMenuItem(id, kind, text) assert(kind == 3 and text ~= "") self[id] = text end
function actor:getConversationSession() return self end
function actor:getLastConversationScreen() return self.last end
function spawnSceneObject(z, path, x, h, y, cell, a)
	assert(isZoneEnabled(z) and (cell == 0 and h == 80 or world[cell] and type(h) == "number") and type(a) == "number")
	if missing and path:find("terminal") then return end
	local prop = make{zone = z, cell = cell, x = x, y = y, h = h, path = path}
	table.insert(props, prop)
	return prop
end
function spawnMobile(z, t, delay, x, h, y, a, cell)
	assert(isZoneEnabled(z) and delay == 0)
	if failMob then failMob = failMob-1 if failMob == 0 then failMob = nil return end end
	local spec = assert(templates[t], t)
	if t ~= "bilbousa_guild_broker" then
		assert(spec.pvpBitmask == ATTACKABLE and spec.baseXp == 0 and #spec.lootGroups == 0)
	end
	local npc = make{zone=z, ham=5000, template=t, x=x, y=y, h=h, cell=cell}
	cast[t] = npc
	return npc
end
CreatureTemplates = {}
function CreatureTemplates:addCreatureTemplate(t, k) templates[k] = t end
dofile(root .. "mobile/townsperson/commoner.lua")
function merge() return {} end
dofile(root .. "mobile/hutta/hutta_pirate_captain.lua")
dofile(root .. "mobile/hutta/bilbousa_guild_contracts.lua")
dofile(root .. "mobile/conversation.lua")
function addConversationTemplate(n, template)
	conversations[n] = template
	local pages = {}
	for _, s in ipairs(template.screens) do
		assert(not pages[s.id] and #s.customDialogText > 0 and #s.options <= 5)
		assert((s.stopConversation == "true") == (#s.options == 0))
		pages[s.id] = s
	end
	for _, page in pairs(pages) do
		for _, option in ipairs(page.options) do assert(pages[option[2]], option[2]) end
	end
	template.pages = pages
end
function ConvoTemplate:getScreen(id) return assert(self.pages[id], id) end
function ConvoScreen:getScreenID() return self.id end
function ConvoScreen:getOptionLink(i) return assert(self.options[i+1])[2] end
function ConvoScreen:cloneScreen() return inherit(self, {}) end
function ConvoScreen:setCustomDialogText(text) self.customDialogText = text end
dofile(root .. "mobile/conversations/hutta/bilbousa_guild_contracts.lua")
dofile(root .. "screenplays/conv_handler.lua")
dofile(root .. "screenplays/quests/bilbousa_black_list.lua")
dofile(root .. "screenplays/quests/bilbousa_guild_contracts.lua")
local quest, menu = BilbousaGuildContracts, BilbousaGuildMenu
quest:start()
assert(#props == 0)
enabled = true
quest:start()
assert(retry and not cast.bilbousa_guild_broker)
make{id=390000049, room=true, cell=390000035}
missing = false
quest:start()
local broker = cast.bilbousa_guild_broker
assert(#props == 11 and broker.flag == AI_STATIC and broker.cell == 390000049)
local convo = assert(conversations[templates[broker.template].conversationTemplate])
local dialog = assert(_G[convo.luaClassHandler])
local function site(name)
	local o = assert(world[readData(case .. ":site:" .. name)])
	assert(o.menu == "BilbousaGuildMenu" and o.name)
	return o
end
local function player(ending)
	local history = {BilbousaBlackList={stage=ending}}
	local p = make{player=true, saved={}, wp={other=true}, log={}, bank=0, history=history, master=true, items={}}
	quest:playerLoggedIn(p)
	return p
end
local function move(p, o)
	p.x, p.h, p.y, p.cell, p.zone = o.x, o.h, o.y, o.cell, o.zone
end

local function replay(p, action)
	return dialog:runScreenHandlers(convo, p, broker, 0, convo:getScreen(action)).id
end
local function say(p, ...)
	move(p, broker)
	p.last = nil
	for n, target in ipairs({...}) do
		local index = -1
		local link, expected = target, target
		if type(target) == "table" then link, expected = target[1], target[2] end
		if n > 1 then
			for i, opt in ipairs(p.last.options) do if opt[2] == link then index = i-1 end end
			assert(index >= 0, link)
		end
		local s = dialog:getNextConversationScreen(convo, p, index, broker)
		p.last = dialog:runScreenHandlers(convo, p, broker, index, s)
		assert(p.last.id == expected, "expected " .. expected .. " got " .. p.last.id)
	end
	return p.last.customDialogText
end
local function click(p, name, which, show)
	local list, obj = inherit(actor, {}), site(name)
	move(p, obj)
	menu:fillObjectMenuResponse(obj, list, p)
	assert((list[which] ~= nil) == (show ~= false), name .. " selection " .. which)
	assert(menu:handleObjectMenuSelect(obj, p, which) == 0)
end
local routes = {
	ghost={"pursuit", "freight", 6500, 1}, collector={"pursuit", "clinic", 6100, 2},
	surgeon={"pursuit", "clinic", 5200, 1}, witness={"pursuit", "relay", 6200, 2, 1},
	widow={"siege", "clinic", 5500, 2, 1}, apostle={"siege", "relay", 6800, 3},
	king={"siege", "freight", 5900, 2, 2}, butcher={"siege", "relay", 12000, 3, 3}
}
local function key(job) return "quest/bilbousa_guild_" .. job end
local function ticket(p) return data[case .. ":hunter:" .. p.id] end
local function group(token) return case .. ":hunt:" .. token .. ":" end
local function mob(token, i)
	local id = assert(data[group(token) .. "mob" .. i])
	local npc = assert(world[id])
	assert(npc.observed and npc.defender)
	return npc
end
local function tick(token)
	quest:checkHunt(nil, assert(timers[token]))
end
local function kill(npc, killer)
	npc.dead = true
	assert(quest:targetDown(npc, killer) == 1)
end
local function clear(token, killer)
	for i = 1, data[group(token) .. "size"] do
		local npc = mob(token,i)
		if not npc.dead then kill(npc, killer) end
	end
	tick(token)
end
local function active(p, job, n)
	local j, mask = assert(p.log[key(job)]), 1 << (n-1)
	assert(p.saved.job == job and tonumber(p.saved.step) == n)
	assert(not j.done and j.active == mask and j.complete == mask-1)
	local at = assert(p.wp[key(job)])
	if n == 4 then
		assert(at.zone == "hutta" and at.x == -925 and at.y == 1571)
	else
		local obj = site(n == 1 and routes[job][2] or job)
		assert(at.zone == obj.zone and at.x == obj.x and at.y == obj.y)
	end
end
local function take(p, job)
	local offer = say(p, "offer", routes[job][1], "brief_" .. job)
	assert(offer:find(tostring(routes[job][3])))
	say(p, "offer", routes[job][1], "brief_" .. job, "take_" .. job)
	active(p, job, 1)
	assert(replay(p, "take_widow") == "away" and replay(p, "cash_" .. job) == "away")
end
local function ready(p, job, noisy)
	take(p, job)
	click(p, routes[job][2], noisy and 22 or 21)
	active(p, job, 2)
	assert((p.saved.alarm == "yes") == noisy)
end
local function drop(p)
	say(p, "working", "cancel", "drop")
	assert(not p.saved.job and next(p.wp) == "other")
end
local p = player("verdict")
say(p, "list")
assert(replay(p, "take_widow") == "list" and not p.saved.job)
p.history.BilbousaBlackList.stage = "done_guild"
p.master = false
say(p, "skill")
assert(replay(p, "take_widow") == "skill" and not p.saved.job)
p.master = true
say(p, "offer", "pursuit", {"brief_ghost", "closed"})
assert(replay(p, "take_collector") == "closed")
lok, tatooine = true, true
quest:start()
quest:start()
assert(#props == 13 and broker == cast.bilbousa_guild_broker)
p.cell = 390000048
assert(replay(p, "take_king") == "away")
move(p, broker)
p.h = p.h + 7
assert(replay(p, "take_king") == "away")
take(p, "king")
click(p, "clinic", 21, false)
local o = site("freight")
move(p, o)
for _, f in ipairs({"dead", "down", "combat"}) do
	p[f] = true
	click(p, "freight", 21, false)
	p[f] = false
end
p.x = p.x + 7
menu:handleObjectMenuSelect(o, p, 21)
p.master = false
click(p, "freight", 21, false)
quest:playerLoggedIn(p)
assert(not p.wp[key("king")] and p.saved.step == "1")
p.master = true
p.history.BilbousaBlackList.stage = "verdict"
click(p, "freight", 21, false)
p.history.BilbousaBlackList.stage = "done_guild"
quest:playerLoggedIn(p)
active(p, "king", 1)
drop(p)
assert(not p.log[key("king")])
say(p, "offer", "store", {"trophy","short"})

local function run(a, job, noisy, protect)
	local route, id = routes[job], key(job)
	local bank, tokens = a.bank, tonumber(a.saved.tokens) or 0
	local runs = tonumber(a.saved["runs_" .. job]) or 0
	ready(a, job, noisy)
	a.log = {}
	quest:playerLoggedIn(a)
	active(a, job, 2)
	if job == "ghost" then
		lok = false
		click(a, job, 23, false)
		say(a, "working", "remind")
		assert(not a.wp[id])
		lok = true
		say(a, "working", "remind")
	end
	click(a, job, 23)
	local token = assert(ticket(a))
	click(a, job, 23, false)
	assert(data[group(token) .. "size"] == route[4] + (noisy and 1 or 0))
	local first = mob(token, 1)
	local firstX = first.x
	for i = 1, 4 do tick(token) end
	if job == "ghost" then
		assert(first.x ~= firstX)
		local x = first.x
		for i = 1, 4 do tick(token) end
		assert(first.x ~= x)
	elseif job == "surgeon" then
		local face = assert(first.face)
		for i = 1, 4 do tick(token) end
		assert(first.face ~= face)
	elseif job == "apostle" then
		assert(first.ham == 7200)
		kill(mob(token, 2), a)
		for i = 1, 4 do tick(token) end
		assert(first.ham == 8300)
		kill(mob(token, 3), a)
		for i = 1, 4 do tick(token) end
		assert(first.ham == 8300)
	end
	clear(token, a)
	if route[5] then
		active(a, job, 2)
		assert(ticket(a) == token and data[group(token) .. "size"] == route[5])
		if job == "butcher" then
			for i = 1, 4 do tick(token) end
			assert(mob(token, 1).ham == 6100)
		end
		clear(token, a)
	end
	assert(not ticket(a))
	tick(token)
	active(a, job, 3)
	click(a, job, 23, false)
	a.master = false
	click(a, job, 24, false)
	a.master = true
	if job ~= "witness" then click(a, job, 25, false) end
	click(a, job, job == "witness" and not protect and 25 or 24)
	a.log = {}
	quest:playerLoggedIn(a)
	active(a, job, 4)
	local pay, cash = "pay_" .. job, "cash_" .. job
	say(a, pay, "later")
	a.master = false
	assert(replay(a, cash) == "skill")
	a.master = true
	local record = a.history.BilbousaBlackList
	local state = record.stage
	record.stage = "verdict"
	assert(replay(a, cash) == "list")
	record.stage = state
	assert(a.bank == bank and a.saved.job == job)
	say(a, pay, cash)
	assert(replay(a, cash) == "away" and a.bank == bank+route[3])
	assert(not a.saved.job and not a.wp[id] and a.wp.other)
	assert(tonumber(a.saved.tokens) == tokens + (job == "butcher" and 2 or 1))
	assert(tonumber(a.saved["runs_" .. job]) == runs+1 and tonumber(a.saved["due_" .. job]) == clock+1800)
	assert(replay(a, "take_" .. job) == "closed")
	local mask = 15 + (job == "witness" and (protect and 16 or 32) or 0)
	for i = 1, 2 do
		local j = assert(a.log[id])
		assert(j.done and j.active == 0 and j.complete == mask)
		a.log = {}
		quest:playerLoggedIn(a)
	end
	assert(a.bank == bank+route[3] and record.stage == state)
end
for ending, word in pairs({guild="dispatch", sealed="financier", blackmail="silence", hunters="Kessk"}) do
	local a = player("done_" .. ending)
	assert(say(a, "offer"):find(word))
	for _, noisy in ipairs({false,true}) do
		for job in pairs(routes) do run(a, job, noisy, not noisy) end
		for job in pairs(routes) do assert(a.log[key(job)].done) end
		assert(say(a, "offer", "ledger"):find("butcher"))
		clock = clock + 1799
		assert(replay(a, "take_witness") == "closed")
		clock = clock + 1
		local before = a.log[key("witness")].complete
		take(a, "witness")
		drop(a)
		assert(a.log[key("witness")].complete == before)
	end
	assert(a.saved.tokens == "18")
	a.full = true
	say(a, "offer", "store", {"rack", "full"})
	a.full, a.fail = false, true
	say(a, "offer", "store", {"rack", "full"})
	a.fail, a.master = false, false
	assert(replay(a, "trophy") == "skill" and #a.items == 0 and a.saved.tokens == "18")
	a.master = true
	say(a, "offer", "store", {"rack", "issued"})
	say(a, "offer", "store", {"trophy", "issued"})
	assert(a.saved.tokens == "9" and #a.items == 2 and a.items[1].name:find("Rack") and a.items[2].name:find("Trophy"))
end

-- Ensure only the registered hunters can recover proof. A group member
-- on another step can help, but cannot collect. Isolate concurrent teams.
local a, b, c, d = player("done_guild"), player("done_hunters"), player("done_sealed"), player("done_blackmail")
for _, x in ipairs({a,b,c}) do ready(x, "butcher", false) move(x, site("butcher")) end
take(d, "butcher")
move(d, site("butcher"))
local party = {a,b,d}
a.party, b.party, d.party = party, party, party
click(a, "butcher", 23)
click(c, "butcher", 23)
local t, other = assert(ticket(a)), assert(ticket(c))
assert(ticket(b) == t and t ~= other and not ticket(d))
clear(t, d)
clear(t, make{owner=b})
active(a, "butcher", 3)
active(b, "butcher", 3)
active(d, "butcher", 1)
assert(ticket(c) == other)
clear(other, a)
assert(not ticket(c))
active(c, "butcher", 2)
drop(a)
drop(b)
drop(d)
a.party, b.party, d.party = nil, nil, nil
c.mounted = true
click(c, "butcher", 23)
assert(not ticket(c))
c.mounted = false
failMob = 2
click(c, "butcher", 23)
assert(not ticket(c) and not world[cast.bilbousa_guild_warden.id])
click(c, "butcher", 23)
local second = ticket(c)
failMob = 2
clear(second, c)
assert(not ticket(c) and not world[cast.bilbousa_guild_butcher.id])
for _, failure in ipairs({"away","dead","down","mounted","offline","master","timeout","lost","verdict"}) do
	click(c, "butcher", 23)
	local token = assert(ticket(c))
	tick(other)
	assert(ticket(c) == token)
	if failure == "away" then c.x = c.x + 76
	elseif failure == "timeout" then clock = clock + 600
	elseif failure == "lost" then world[mob(token, 1).id] = nil
	elseif failure == "verdict" then c.history.BilbousaBlackList.stage = "verdict"
	elseif failure == "master" then c.master = false
	else c[failure] = true end
	tick(token)
	assert(not ticket(c))
	c.master, c.dead, c.mounted, c.offline, c.down = true, false, false, false, false
	c.history.BilbousaBlackList.stage = "done_sealed"
	quest:playerLoggedIn(c)
	active(c, "butcher", 2)
end
-- Distance, skill and completion are rechecked for every candidate.
for _, x in ipairs({a,b,d}) do ready(x, "butcher", false) move(x, site("butcher")) end
move(c, site("butcher"))
local crew = {a,b,c,d}
a.party, b.party, c.party, d.party = crew, crew, crew, crew
b.master, c.x, d.history.BilbousaBlackList.stage = false, c.x + 33, "verdict"
click(a, "butcher", 23)
assert(ticket(a) and not ticket(b) and not ticket(c) and not ticket(d))
a.master = false
tick(ticket(a))
assert(not ticket(a) and a.saved.step == "2")
a.master, b.master, d.history.BilbousaBlackList.stage = true, true, "done_blackmail"
move(c, site("butcher"))
click(a, "butcher", 23)
local shared = ticket(a)
assert(ticket(b) == shared and ticket(c) == shared and ticket(d) == shared)
b.master, c.offline = false, true
tick(shared)
assert(ticket(a) == shared and ticket(d) == shared and not ticket(b) and not ticket(c))
clear(shared, a)
clear(shared, d)
active(a, "butcher", 3)
active(d, "butcher", 3)
assert(b.saved.step == "2" and c.saved.step == "2")
for k in pairs(data) do assert(k:find(":site:"), k) end
assert(c.bank == 0)
print("PASS Guild contracts - 64 paid hunts, four verdicts, eight repeats, tactics, witness decisions, isolation, groups, retries and both token rewards.")
