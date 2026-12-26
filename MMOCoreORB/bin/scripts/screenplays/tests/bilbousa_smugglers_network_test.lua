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
local case = "BilbousaSmugglersNetwork"
local world, data, cast, templates, props, conversations = {}, {}, {}, {}, {}, {}
local enabled, nextId, missing, retry, lok = false, 100, true, false, false
local actor = {}
AI_STATIONARY, AI_NOAIAGGRO, AI_ESCORT, AI_FOLLOW, AI_FOLLOWING = 2, 4, 8, 16, 32
function actor:hasEffectiveSkill(skill) return self.master and skill == "combat_smuggler_master" end
function actor:isRidingMount() return self.mounted end
function actor:removeObjectFlag(f) assert(f == AI_STATIONARY) end
function actor:setFollowObject(p) self.follow = p end
function actor:setMovementState(s) assert(s == AI_FOLLOWING) end
function actor:setAITemplate() assert(self.follow) end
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
function getHashCode(s) assert(s:match("^quest/bilbousa_network_")) return s end
function registerScreenPlay(n, active) assert(_G[n] and active) end
function isZoneEnabled(z) return enabled and (z == "hutta" or z == "lok" and lok) end
function getWorldFloor(x, y, z) assert(isZoneEnabled(z) and x and y) return 80 end
function createEvent(ms, name, method, p, args)
	assert(name == case and not p)
	if method == "checkEscort" then
		assert(ms == 3000)
		timers[tonumber(args:match("^(%d+):"))] = args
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
	assert(k:match('^quest/bilbousa_network_') and not self.wp[k] and isZoneEnabled(z) and h == 0 and color == 7 and active and notify)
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
	if failMob and t == "bilbousa_network_lio" then return end
	assert(templates[t])
	local npc = make{zone=z, template=t, x=x, y=y, h=h, cell=cell}
	cast[t] = npc
	return npc
end
CreatureTemplates = {}
function CreatureTemplates:addCreatureTemplate(t, k) templates[k] = t end
dofile(root .. "mobile/townsperson/commoner.lua")
dofile(root .. "mobile/hutta/bilbousa_smugglers_network.lua")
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
dofile(root .. "mobile/conversations/hutta/bilbousa_smugglers_network.lua")
dofile(root .. "screenplays/conv_handler.lua")
dofile(root .. "screenplays/quests/bilbousa_nothing_to_declare.lua")
dofile(root .. "screenplays/quests/bilbousa_smugglers_network.lua")
local quest, menu = BilbousaSmugglersNetwork, BilbousaNetworkMenu
quest:start()
assert(#props == 0)
enabled = true
quest:start()
assert(retry)
missing = false
quest:start()
local broker = cast.bilbousa_network_broker
assert(#props == 9 and broker.flag == AI_STATIC)
local convo = assert(conversations[templates[broker.template].conversationTemplate])
local dialog = assert(_G[convo.luaClassHandler])
local function site(name)
	local o = assert(world[readData(case .. ":site:" .. name)])
	assert(o.menu == "BilbousaNetworkMenu" and o.name)
	return o
end
local function player(ending)
	local history = {BilbousaNothingToDeclare={stage=ending}}
	local p = make{player=true, saved={}, wp={other=true}, log={}, bank=0, history=history, master=true}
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
local function follower(p)
	return world[data[case .. ":escort:" .. p.id]]
end
local function tick(p)
	quest:checkEscort(nil, timers[p.id])
end
local routes = {
	contraband = {"cargo", 5600, 45, "cargo", "bench", "band"},
	impound = {"field", 3100, 30, "customs", "cage", "freight"},
	safe = {"field", 3900, 40, "freight", "safe", "cargo"},
	freight = {"cargo", 2200, 15, "cage", "cargo", "bench"},
	spice = {"cargo", 3400, 35, "pantry", "bench", "bench", "pantry"},
	informant = {"field", 4700, 50, "customs", "signal", "skiff"},
	imperial = {"cargo", 5200, 60, "safe", "pantry", "customs", "skiff"}
}
local function key(job) return "quest/bilbousa_network_" .. job end
local function active(p, job, step)
	local j = assert(p.log[key(job)], job)
	local mask = 1 << (step-1)
	assert(not j.done and j.complete == mask-1 and j.active == mask)
	assert(p.saved.job == job and tonumber(p.saved.step) == step)
	local destination = routes[job][step+3]
	local o = destination and site(destination) or broker
	local at = assert(p.wp[key(job)])
	assert(at.zone == o.zone and at.x == o.x and at.y == o.y and p.wp.other)
end
local function take(p, job)
	local offer = say(p, "offer", routes[job][1], "brief_" .. job)
	assert(offer:find(tostring(routes[job][2])) and offer:find(routes[job][3] .. "%", 1, true))
	say(p, "offer", routes[job][1], "brief_" .. job, "take_" .. job)
	active(p, job, 1)
	assert(replay(p, "take_safe") == "away" and replay(p, "cash_" .. job) == "away")
	assert(p.saved.job == job)
end
local function drop(p)
	say(p, "working", "cancel", "drop")
	assert(not p.saved.job and next(p.wp) == "other")
end

local p = player("deal")
say(p, "customs")
assert(replay(p, "take_safe") == "customs" and not p.saved.job)
p.history.BilbousaNothingToDeclare.stage = "done_network"
p.master = false
say(p, "skill")
assert(replay(p, "take_safe") == "skill" and not p.saved.job)
p.master = true
say(p, "offer", "cargo", {"brief_contraband","closed"})
assert(replay(p, "take_contraband") == "closed" and not p.saved.job)
lok = true
quest:start()
quest:start()
assert(#props == 10 and broker == cast.bilbousa_network_broker)
p.x = p.x + 7
assert(replay(p, "take_safe") == "away")
take(p, "safe")
local roll = assert(p.saved.roll_safe)
click(p, "cargo", 22, false)
local o = site("freight")
move(p, o)
for _, condition in ipairs({"dead","down","combat"}) do
	p[condition] = true
	click(p, "freight", 22, false)
	p[condition] = false
end
for _, condition in ipairs({"cell","zone","h","x"}) do
	local old = p[condition]
	p[condition] = condition == "zone" and "lok" or 900
	menu:handleObjectMenuSelect(o, p, 22)
	p[condition] = old
end
p.master = false
click(p, "freight", 22, false)
quest:playerLoggedIn(p)
assert(not p.wp[key("safe")] and p.saved.step == "1")
p.master = true
p.history.BilbousaNothingToDeclare.stage = "deal"
click(p, "freight", 22, false)
p.history.BilbousaNothingToDeclare.stage = "done_network"
quest:playerLoggedIn(p)
active(p, "safe", 1)
drop(p)
assert(not p.log[key("safe")])
take(p, "safe")
assert(p.saved.roll_safe == roll)
drop(p)

-- Verify all three independent receipts, both covers and the exact risk
-- boundary. Rebuild the journal from durable state at every stage.
local function run(p, job, outcome, cover, buy)
	local route, id = routes[job], key(job)
	local old, runs = p.bank, tonumber(p.saved["runs_" .. job]) or 0
	take(p, job)
	p.saved["roll_" .. job] = tostring(route[3] + (outcome == "clear" and 1 or 0))
	p.saved["cover_" .. job] = tostring(cover)
	local last = #route - 3
	for i = 1, last do
		p.log = {}
		quest:playerLoggedIn(p)
		active(p, job, i)
		local name, choice = route[i+3], 20 + 2*i
		if i == 2 and job ~= "informant" or job == "spice" and i == 3 then
			click(p, name, choice+1)
			active(p, job, i)
		end
		if i == last and outcome ~= "clear" then
			assert(p.wp[id].text:find("Customs hail"))
			click(p, name, choice, false)
			click(p, name, 43)
			assert(p.message:find("Customs hail"))
			active(p, job, i)
			choice = buy and 42 or 39 + (outcome == "cut" and 3-cover or cover)
		end
		if name == "band" then
			lok = false
			click(p, name, choice, false)
			say(p, "working", "remind")
			assert(not p.wp[id])
			lok = true
			say(p, "working", "remind")
			active(p, job, i)
		end
		if name == "skiff" and job == "informant" then
			local lio = assert(follower(p))
			assert(lio.follow == p)
			move(lio, site(name))
			lio.x = lio.x + 15
			click(p, name, choice)
			active(p, job, i)
			move(lio, site(name))
		end
		click(p, name, choice)
		click(p, name, choice, false)
		active(p, job, i+1)
	end
	assert(p.saved.result == outcome and not follower(p))
	local pay, collect = "pay_" .. job, "cash_" .. job
	say(p, pay, "later")
	p.master = false
	assert(replay(p, collect) == "skill")
	p.master = true
	local record = p.history.BilbousaNothingToDeclare
	local stage = record.stage
	record.stage = "deal"
	assert(replay(p, collect) == "customs")
	record.stage = stage
	assert(p.bank == old and p.saved.job == job)
	say(p, pay, collect)
	assert(replay(p, collect) == "away")
	local expected = old + (outcome == "cut" and route[2]*3/4 or route[2])
	assert(p.bank == expected and not p.saved.job and not p.wp[id] and p.wp.other)
	assert(tonumber(p.saved["runs_" .. job]) == runs+1 and not p.saved["roll_" .. job])
	assert(tonumber(p.saved["due_" .. job]) == clock+1800)
	assert(replay(p, "take_" .. job) == "closed")
	local mask = (1 << (last+1)) - 1
	local bitIndex = last + ({clear=1, bluff=2, cut=3})[outcome]
	for i = 1, 2 do
		local j = assert(p.log[id])
		assert(j.done and j.active == 0 and j.complete == mask + (1 << bitIndex))
		p.log = {}
		quest:playerLoggedIn(p)
	end
	assert(p.bank == expected and record.stage == stage)
end
for ending, word in pairs({network="vote", independent="codes", cartel="Hutt"}) do
	local a = player("done_" .. ending)
	assert(say(a, "offer"):find(word))
	for _, result in ipairs({"clear","bluff","cut"}) do
		for job in pairs(routes) do
			run(a, job, result, ending == "network" and 1 or 2, ending == "cartel" and result == "cut")
		end
		for job in pairs(routes) do assert(a.log[key(job)].done) end
		assert(say(a, "offer", "ledger"):find("imperial"))
		clock = clock + 1799
		assert(replay(a, "take_safe") == "closed")
		clock = clock + 1
		local before, earned = a.log[key("safe")].complete, a.bank
		take(a, "safe")
		drop(a)
		assert(a.log[key("safe")].complete == before and a.bank == earned)
	end
end

-- Two players can signal independently. Timeouts, old events, a restart,
-- loss of mastery and a failed spawn must never remove the other clerk.
local a, b = player("done_cartel"), player("done_independent")
for _, x in ipairs({a,b}) do
	take(x, "informant")
	click(x, "customs", 22)
	failMob = true
	click(x, "signal", 24)
	failMob, x.mounted = false, true
	click(x, "signal", 24)
	x.mounted = false
	active(x, "informant", 2)
	click(x, "signal", 24)
	tick(x)
end
local old, other = timers[a.id], follower(b)
assert(other and follower(a) ~= other)
a.x = a.x - 55
tick(a)
active(a, "informant", 2)
click(a, "signal", 24)
quest:checkEscort(nil, old)
assert(follower(a))
a.master = false
tick(a)
assert(not follower(a) and a.saved.step == "2")
a.master = true
click(a, "signal", 24)
a.offline = true
tick(a)
a.offline = false
quest:playerLoggedIn(a)
active(a, "informant", 2)
click(a, "signal", 24)
clock = clock + 300
tick(a)
active(a, "informant", 2)
assert(other == follower(b))
click(a, "signal", 24)
drop(a)
assert(not follower(a) and other == follower(b))
tick(b)
assert(not follower(b))
print("PASS The Smuggler's Network - 63 runs, three prior deals, seven repeatable journals, gated rewards, customs, cooldowns, Lok and concurrent escort recovery.")
