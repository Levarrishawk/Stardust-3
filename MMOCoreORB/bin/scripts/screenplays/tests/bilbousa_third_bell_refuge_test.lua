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
local case = "BilbousaThirdBellRefuge"
local world, data, cast, templates, props, conversations = {}, {}, {}, {}, {}, {}
local enabled, nextId, missing, retry = false, 100, true, false
local actor = {}
ATTACKABLE, OBJECTDESTRUCTION, AGGRESSIVE, ENEMY, PACK, MOB_NPC, MOB_DROID, HERBIVORE = 1, 2, 4, 8, 16, 32, 64, 128
AI_STATIONARY, AI_NOAIAGGRO, AI_ESCORT, AI_FOLLOW, AI_FOLLOWING = 2, 4, 8, 16, 32
function actor:removeObjectFlag(f) assert(f == AI_STATIONARY) end
function actor:setFollowObject(p) self.follow = p end
function actor:setMovementState(f) assert(f == AI_FOLLOWING) end
function actor:setAITemplate() assert(self.follow) end
function actor:isRidingMount() return self.mounted end
function actor:isCreatureObject() return self.player or self.template or self.owner end
function actor:getOwner() return self.owner end
function actor:getWorldPositionX() return self.x end
function actor:getWorldPositionY() return self.y end
function actor:isGroupedWith(p) return self.party and self.party == p.party end
function actor:setDefender(p) self.defender = p end
function actor:teleport(x,h,y,c)
	assert(c == 0 and self.zone == "hutta" and not self.mounted)
	self.x, self.h, self.y = x,h,y
end
function createObserver(event,name,method,npc)
	assert(event == OBJECTDESTRUCTION and name == case and method == "raiderDown")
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
function getHashCode(s) assert(s:match("^quest/bilbousa_refuge_")) return s end
function registerScreenPlay(n, active) assert(_G[n] and active) end
function isZoneEnabled(z) return enabled and (z == "hutta" ) end
function getWorldFloor(x, y, z) assert(isZoneEnabled(z) and x and y) return 80 end
function createEvent(ms, name, method, p, args)
	assert(name == case and not p)
	if method == "watch" then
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
	assert(k:match('^quest/bilbousa_refuge_') and not self.wp[k] and isZoneEnabled(z) and h == 0 and color == 7 and active and notify)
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
	if t:match("_catcher$") or t:match("_captain$") then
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
dofile(root .. "mobile/hutta/bilbousa_third_bell_refuge.lua")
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
dofile(root .. "mobile/conversations/hutta/bilbousa_third_bell_refuge.lua")
dofile(root .. "screenplays/conv_handler.lua")
dofile(root .. "screenplays/quests/bilbousa_third_bell.lua")
dofile(root .. "screenplays/quests/bilbousa_hutt_behind_the_curtain.lua")
dofile(root .. "screenplays/quests/bilbousa_third_bell_refuge.lua")
local quest, menu = BilbousaThirdBellRefuge, BilbousaRefugeMenu
quest:start()
assert(#props == 0)
enabled = true
quest:start()
assert(retry)
missing = false
quest:start()
local function role(name)
	return assert(cast["bilbousa_refuge_" .. name], name)
end
local tev = role("tev")
quest:start()
assert(#props == 55 and tev == role("tev") and tev.flag == AI_STATIC)
local convo = assert(conversations[templates[tev.template].conversationTemplate])
local dialog = assert(_G[convo.luaClassHandler])
local function site(name)
	local o = assert(world[readData(case .. ":site:" .. name)])
	assert(o.menu == "BilbousaRefugeMenu" and o.name)
	return o
end
local function player(ending, city)
	local history = {
		BilbousaThirdBell={stage=ending and "done_" .. ending or "ashore", map="original"},
		BilbousaCurtain={stage=city and "done_" .. city or "vault", archive="original"}
	}
	local p = make{player=true, saved={}, wp={other=true}, log={}, bank=0, history=history}
	quest:playerLoggedIn(p)
	return p
end
local function move(p, o)
	p.x, p.h, p.y, p.cell, p.zone = o.x, o.h, o.y, o.cell, o.zone
end

local function replay(p, name, action)
	local broker = role(name)
	return dialog:runScreenHandlers(convo, p, broker, 0, convo:getScreen(action)).id
end
local function say(p, name, ...)
	local broker = role(name)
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
local function journal(job) return "quest/bilbousa_refuge_" .. job end
local function group(p) return case .. ":attempt:" .. p.id .. ":" end
local function member(p, i) return world[data[group(p) .. i]] end
local function tick(p)
	quest:watch(nil, assert(timers[assert(data[group(p) .. 1])]))
end
local function active(p, job, step)
	local key, bit = journal(job), 1 << (step-1)
	assert(p.saved.job == job and tonumber(p.saved.step) == step, job .. " " .. step)
	for i=1,2 do
		local j = assert(p.log[key])
		assert(not j.done and j.active == bit and j.complete == bit-1 and p.wp[key] and p.wp.other)
		if i == 1 then p.log = {} quest:playerLoggedIn(p) end
	end
end
local function done(p, job, mask, total)
	local key = journal(job)
	assert(not p.saved.job and not p.wp[key] and p.wp.other and p.bank == total)
	for i=1,2 do
		local j = assert(p.log[key], job)
		assert(j.done and j.complete == mask and j.active == 0, job)
		p.log = {}
		quest:playerLoggedIn(p)
		assert(p.bank == total)
	end
end
local function take(p, job, name)
	say(p, name, "offer_" .. job, "take_" .. job)
	active(p, job, 1)
	assert(replay(p, name, "take_" .. job) == "away")
end
local function cancel(p, name)
	say(p, name, "working", "cancel", "drop")
	assert(not p.saved.job and not member(p,1) and next(p.wp) == "other")
end
local function passengers(p)
	for i = 1,2 do
		local npc = assert(member(p,i))
		assert(npc.follow == p)
		move(npc, site("landing"))
	end
end
local function wave(p, killer)
	for i = 1, data[group(p) .. "count"] do
		local npc = member(p,i)
		assert(npc.observed and npc.defender == p)
		npc.dead = true
		assert(quest:raiderDown(npc, killer) == 1)
	end
	tick(p)
end

-- No map or passenger access before completing the first story.
local novice = player()
say(novice, "tev", "locked")
say(novice, "ola", "stranger")
assert(replay(novice, "ola", "take_hands") == "stranger")
click(novice, "landing", 40, false)
click(novice, "yard", 43, false)
click(novice, "lamp", 21, false)
assert(not next(novice.log) and not next(novice.saved))
local visitor = player("testify")
say(visitor, "ola", "stranger")
assert(replay(visitor, "vori", "take_medicine") == "away")
say(visitor, "vori", "stranger")
assert(replay(visitor, "vori", "take_medicine") == "stranger")
click(visitor, "winch", 41, false)
assert(not visitor.saved.job)
local late = player("home")
late.saved = {done_crossing="neighbors",done_medicine="clinic",done_hands="doctor",done_chain="cut",done_passage="running",job="hold",step="1"}
late.history.BilbousaCurtain.stage = "done_eighth"
quest:afterCurtain(late)
click(late, "radio", 34)
assert(late.saved.support == "eighth")
assert(late.saved.step == "2")
click(late, "radio", 34, false)
assert(late.saved.step == "2")

local support = {pending="Marda", free="Seli", thieves="Rissa", guild="Zirta", cartel="Morru", eighth="M%-77"}
local function journey(ending, city, choices)
	local a = player(ending, city ~= "pending" and city or nil)
	local sold = ending == "sold"
	local clinic, medic, cut = choices & 1 == 1, choices & 2 == 2, choices & 4 == 4
	local fight, open = choices & 8 == 8, choices & 16 == 16
	local intro = say(a,"tev","offer_crossing")
	assert(intro:find(({home="blank",testify="testimony",sold="lien"})[ending]))
	take(a, "crossing", "tev")
	click(a, "landing", 40, false)
	click(a, "lamp", 21, false)
	click(a, "lien", 20)
	active(a, "crossing", 2)
	click(a, "lamp", 21)
	tick(a)
	active(a, "crossing", 3)
	assert(member(a,1).template == (sold and "bilbousa_refuge_welder" or "bilbousa_refuge_packer"))
	assert(member(a,2).template == (sold and "bilbousa_refuge_miner" or "bilbousa_refuge_sorter"))
	passengers(a)
	member(a,2).x = member(a,2).x + 14
	click(a, "landing", 22)
	assert(a.saved.step == "3" and a.x < 0)
	passengers(a)
	click(a, "landing", 22)
	assert(a.x == 5317 and a.y == 5662 and not member(a,1))
	active(a, "crossing", 4)
	click(a, "winch", 41)
	assert(a.x == -1154 and a.y == 1724)
	click(a, "landing", 40)
	say(a, "ola", "welcome", "bowls")
	assert(replay(a,"ola","bowls") == "away")
	done(a, "crossing", sold and 47 or 31, 3500)
	say(a, "renn", "hint")
	click(a,"yard",43,false)
	take(a,"medicine","vori")
	click(a, "winch", 41)
	click(a, "stores", 24)
	active(a,"medicine",1)
	click(a,"stores",23)
	click(a,"landing",40)
	click(a,"filter",26,false)
	click(a,"filter",25)
	active(a,"medicine",2)
	click(a,"filter",25,false)
	click(a,"filter",26)
	say(a,"vori","treat",clinic and "clinic" or "boat")
	done(a,"medicine",clinic and 15 or 23,6000)
	take(a,"hands","ola")
	click(a,"winch",41)
	say(a,"mechanic","hint")
	assert(replay(a,"mechanic","fixed") == "away")
	assert(say(a,"physician","doctor"):find(clinic and "dressing" or "boat"))
	say(a,"physician","doctor","signed")
	active(a,"hands",2)
	say(a,"mechanic","repair","fixed")
	click(a,"landing",40)
	say(a,"ola","roster",medic and "medic" or "engineer")
	done(a,"hands",medic and 15 or 23,8800)
	take(a,"chain","renn")
	click(a,"collar",27)
	click(a,"relay",30)
	active(a,"chain",2)
	click(a,"relay",cut and 28 or 29)
	say(a,"renn","orders","warned")
	done(a,"chain",cut and 15 or 23,12000)
	take(a,"passage","ida")
	click(a,"winch",31)
	click(a,"winch",41)
	click(a,"yard",33)
	active(a,"passage",2)
	a.mounted = true
	click(a,"yard",32)
	assert(a.saved.step == "2" and a.x < 0)
	a.mounted = false
	click(a,"yard",32)
	assert(a.x == 5317)
	click(a,"winch",42,false)
	say(a,"ida","route","running")
	done(a,"passage",7,15000)
	click(a,"winch",42)
	assert(a.x == -802 and a.y == 1661)
	click(a,"yard",43)
	assert(a.x == 5317 and a.y == 5662)
	assert(say(a,"renn","offer_hold"):find(support[city]))
	take(a,"hold","renn")
	click(a,"radio",34)
	assert(a.saved.support == city)
	active(a,"hold",2)
	if fight then
		click(a,"alarm",35)
		tick(a)
		assert(data[group(a) .. "count"] == ((cut or not medic) and 1 or 2))
		click(a,"alarm",36,false)
		local old = timers[member(a,1).id]
		wave(a,a)
		quest:watch(nil,old)
		assert(data[group(a) .. "count"] == (city == "pending" and 2 or 1))
		assert(member(a,1).template == "bilbousa_refuge_captain")
		wave(a, make{owner=a})
		assert(a.saved.defense == "stand" and not member(a,1))
	else
		click(a,"alarm",36)
		assert(a.saved.defense == "decoy" and not member(a,1))
	end
	click(a,"sluice",cut and 38 or 37)
	active(a,"hold",3)
	click(a,"sluice",cut and 37 or 38)
	active(a,"hold",4)
	say(a,"ola","bell",open and "open" or "quiet")
	assert(replay(a,"ola","open") == "away")
	done(a,"hold",open and 31 or 47,21000)
	assert(say(a,"ola","after"):find(open and "new crews" or "alone"))
	assert(a.history.BilbousaThirdBell.map == "original" and BilbousaThirdBell:getCase(a) == ending)
	assert(a.history.BilbousaCurtain.archive == "original" and (BilbousaCurtain:getCase(a) or "pending") == city)
	if city == "pending" then
		a.history.BilbousaCurtain.stage = "done_free"
		quest:afterCurtain(a)
		assert(a.message:find("Ola") and say(a, "ola", "after"):find("Seli"))
	end
	assert(a.bank == 21000)
end
for _, ending in ipairs({"home","testify","sold"}) do
	for city in pairs(support) do
		for choices = 0,31 do journey(ending, city, choices) end
	end
end

-- Lost followers, unavailable landing, stale events, skill-free access,
-- cross-player isolation and failed waves must not affect the other boat.
local a,b = player("home"),player("sold","cartel")
for _, p in ipairs({a,b}) do
	take(p,"crossing","tev")
	local ledger = site("lien")
	move(p,ledger)
	for field, value in pairs({x=0,h=10,zone="lok",cell=51,combat=true,down=true,dead=true}) do
		local prior = p[field]
		p[field] = value
		menu:handleObjectMenuSelect(ledger,p,20)
		p[field] = prior
	end
	p.history.BilbousaThirdBell.stage = "ashore"
	click(p,"lien",20,false)
	p.history.BilbousaThirdBell.stage = p == a and "done_home" or "done_sold"
	active(p,"crossing",1)
	click(p,"lien",20)
	failMob = 2
	click(p,"lamp",21)
	assert(not member(p,1) and p.saved.step == "2")
	click(p,"lamp",21)
end
local other = member(b,1)
local old = timers[member(a,1).id]
a.x = a.x - 60
tick(a)
active(a,"crossing",2)
click(a,"lamp",21)
quest:watch(nil,old)
assert(member(a,1) and member(b,1) == other)
a.offline = true
tick(a)
a.offline = false
quest:playerLoggedIn(a)
active(a,"crossing",2)
click(a,"lamp",21)
passengers(a)
local winch = site("winch")
world[winch.id] = nil
click(a,"landing",22)
assert(a.saved.step == "3" and member(a,2))
world[winch.id] = winch
clock = clock + 300
tick(a)
tick(b)
active(a,"crossing",2)
active(b,"crossing",2)
click(a,"lamp",21)
cancel(a,"tev")
assert(not a.log[journal("crossing")])
for _,p in ipairs({a,b}) do
	p.saved={done_crossing="neighbors",done_medicine="clinic",done_hands="doctor",done_chain="echo",done_passage="running",job="hold",step="2",support="pending"}
	quest:playerLoggedIn(p)
	click(p,"alarm",35)
end
local second = member(b,1)
wave(a,b)
assert(not member(a,1) and member(b,1) == second)
active(a,"hold",2)
click(a,"alarm",35)
failMob = 2
wave(a,a)
assert(not member(a,1))
click(a,"alarm",35)
a.x = a.x + 60
tick(a)
active(a,"hold",2)
b.offline = true
tick(b)
b.offline = false
quest:playerLoggedIn(b)
active(b,"hold",2)
cancel(a,"renn")
assert(a.log[journal("chain")].done and not a.log[journal("hold")])
for key in pairs(data) do assert(key:find(":site:"), key) end
print("PASS Stillwater - 576 journeys, all three Bell decisions, five charters plus unfinished, six journals, both ferries, isolated escorts and raids, recovery and single rewards.")
