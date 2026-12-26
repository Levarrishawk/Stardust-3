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
local case = "BilbousaStillwaterTrades"
local world, data, cast, templates, props, conversations = {}, {}, {}, {}, {}, {}
local enabled, nextId, missing, retry = false, 100, true, false
local actor = {}
ATTACKABLE, OBJECTDESTRUCTION, AGGRESSIVE, ENEMY, PACK, MOB_NPC, MOB_DROID, HERBIVORE = 1, 2, 4, 8, 16, 32, 64, 128
AI_STATIONARY, AI_NOAIAGGRO, AI_ESCORT, AI_FOLLOW, AI_FOLLOWING = 2, 4, 8, 16, 32
AI_PATROLLING, MOB_CARNIVORE, STALKER, CARNIVORE = 6,7,8,9
function actor:clearPatrolPoints() self.target = nil end
function actor:clearCurrentPath() end
function actor:setMovementState(f) assert(f == AI_PATROLLING) end
function actor:setNextPosition(x, h, y, c) assert(h == 80 and y == 5622 and c == 0) self.target = x end
function actor:executeBehavior() assert(self.target) end
function actor:isRidingMount() return self.mounted end
function actor:getWorldPositionX() return self.x end
function actor:hasEffectiveSkill(s) return self.skills[s] end
function actor:getSlottedObject(s) assert(s == "inventory") return self end
function actor:isContainerFullRecursive() return self.full end
function giveItem(bag, path, slot)
	assert(slot == -1 and not bag.full and path:match("^object/tangible/"))
	if bag.fail then return end
	local item = inherit(actor, {path=path})
	table.insert(bag.loot, item)
	return item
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
function getHashCode(s) assert(s:match("^quest/bilbousa_stillwater_")) return s end
function registerScreenPlay(n, active) assert(_G[n] and active) end
function isZoneEnabled(z) return enabled and (z == "hutta" ) end
function getWorldFloor(x, y, z) assert(isZoneEnabled(z) and x and y) return 80 end
function createEvent(ms, name, method, p, args)
	assert(name == case and not p)
	if method == "watch" then
		assert(ms == 2000)
		timers[tonumber(args:match("^%d+:(%d+):"))] = args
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
	assert(k:match('^quest/bilbousa_stillwater_') and not self.wp[k] and isZoneEnabled(z) and h == 0 and color == 7 and active and notify)
	self.wp[k] = {zone = z, x = x, y = y, text = label .. desc}
	return 1
end
function actor:addBankCredits(value, notify)
	assert(notify and value > 0)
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
	if t == "bilbousa_stillwater_tracker" then
		assert(spec.pvpBitmask == NONE and spec.baseXp == 0 and #spec.lootGroups == 0 and spec.tamingChance == 0)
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
dofile(root .. "mobile/hutta/hutta_akk_dog.lua")
dofile(root .. "mobile/hutta/bilbousa_stillwater_trades.lua")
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
dofile(root .. "mobile/conversations/hutta/bilbousa_stillwater_trades.lua")
dofile(root .. "screenplays/conv_handler.lua")
dofile(root .. "screenplays/quests/bilbousa_third_bell.lua")
dofile(root .. "screenplays/quests/bilbousa_hutt_behind_the_curtain.lua")
dofile(root .. "screenplays/quests/bilbousa_third_bell_refuge.lua")
dofile(root .. "screenplays/quests/bilbousa_stillwater_trades.lua")
local quest, menu = BilbousaStillwaterTrades, BilbousaTradeMenu
quest:start()
assert(#props == 0)
enabled = true
quest:start()
assert(retry)
missing = false
quest:start()
assert(#props == 16)
BilbousaThirdBellRefuge:start()
local function role(name)
	return assert(cast["bilbousa_refuge_" .. name], name)
end
local tari = role("patient")
quest:start()
assert(#props == 71 and tari == role("patient") and tari.flag == AI_STATIC)
local convo = assert(conversations[templates[tari.template].conversationTemplate])
local dialog = assert(_G[convo.luaClassHandler])
local function site(name)
	local o = assert(world[readData(case .. ":site:" .. name)])
	assert(o.menu == "BilbousaTradeMenu" and o.name)
	return o
end
local function player(ending, supply)
	local history = {
		BilbousaThirdBell={stage=ending and "done_" .. ending or "ashore", map="original", supply=supply},
		BilbousaThirdBellRefuge={done_crossing=ending == "sold" and "amends" or "neighbors"}
	}
	local p = make{player=true, saved={}, wp={other=true}, log={}, bank=0, history=history, loot={},
		skills={science_medic_novice=true, outdoors_ranger_novice=true, crafting_tailor_novice=true}}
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

local giver = {medic="patient",ranger="lookout",tailor="seam"}
local key = {}
for job, name in pairs(giver) do
	key[job] = "quest/bilbousa_stillwater_" .. job
	local spec = templates[role(name).template]
	assert(spec.conversationTemplate == "bilbousa_stillwater_trades" and spec.optionsBitmask == INVULNERABLE+CONVERSABLE+INTERESTING)
end
local function accept(p, job)
	say(p,giver[job],"offer_" .. job,"take_" .. job)
	assert(p.saved[job] == "1" and p.wp[key[job]] and p.log[key[job]].active == 1)
end
local function check(p, job, n, dest)
	p.log,p.wp = {},{other=true}
	quest:playerLoggedIn(p)
	quest:playerLoggedIn(p)
	local j,w = p.log[key[job]],p.wp[key[job]]
	assert(j.active == 1 << (n-1) and j.complete == j.active-1 and w and p.wp.other)
	if dest then assert(w.x == site(dest).x and w.y == site(dest).y) end
	return w.text
end
local function drop(p, job)
	say(p,giver[job],"working","cancel","drop")
	assert(not p.saved[job] and not p.wp[key[job]] and not p.log[key[job]] and p.wp.other)
end
local function settle(p, job, page, choice, mask, fee)
	local prev, count = p.bank, #p.loot
	local name = giver[job]
	p.full = true
	say(p,name,page,{choice,"full"})
	p.full, p.fail = false,true
	say(p,name,page,{choice,"full"})
	assert(p.bank == prev and #p.loot == count and not p.saved[job .. "_result"] and p.wp[key[job]])
	p.fail = false
	say(p,name,page,choice)
	assert(p.saved[job .. "_result"] == choice and not p.saved[job] and not p.wp[key[job]])
	assert(p.log[key[job]].done and p.log[key[job]].complete == mask)
	assert(replay(p,name,choice) == "after")
	p.log = {}
	quest:playerLoggedIn(p)
	quest:playerLoggedIn(p)
	local j = p.log[key[job]]
	assert(j.done and j.active == 0 and j.complete == mask and p.wp.other and not p.wp[key[job]])
	assert(#p.loot == count+1 and p.loot[count+1].name and p.bank == prev+fee)
end
local function medic(p, final, alt)
	check(p,"medic",1,"reader")
	click(p,"reader",21)
	click(p,"reader",20)
	click(p,"reader",20,false)
	say(p,"patient","exam","later")
	say(p,"patient","exam","remove")
	check(p,"medic",3,"records")
	click(p,"records",22)
	click(p,"records",23)
	click(p,"assay",25)
	click(p,"assay",26,p.saved.tailor_result ~= nil)
	if not p.saved.tailor_result then click(p,"assay",p.saved.ranger_result and 27 or 24) end
	check(p,"medic",5,"reader")
	click(p,"reader",28)
	click(p,"reader",alt and 30 or 29)
	say(p,"patient","care","treat")
	check(p,"medic",7)
	settle(p,"medic","file",final,final == "report" and 255 or 383,4800)
end
local function ranger(p, final, alt, expected)
	click(p,"harness",32)
	click(p,"harness",31)
	click(p,"scent",34)
	check(p,"ranger",2,"burrs")
	click(p,"scent",33,false)
	click(p,"burrs",35)
	click(p,"burrs",36)
	check(p,"ranger",2,"reeds")
	click(p,"reeds",38)
	click(p,"reeds",37)
	assert(not p.saved.sign)
	click(p,"wagon",40)
	click(p,"wagon",41)
	click(p,"snare",43)
	click(p,"snare",({report=44,erase=45})[p.saved.medic_result] or 42)
	assert(check(p,"ranger",5,"signal"):find(expected,1,true))
	click(p,"signal",46)
	click(p,"signal",48,alt)
	if not alt then click(p,"signal",47) end
	settle(p,"ranger","watch",final,final == "barge" and 127 or 191,5200)
end
local function tailor(p, final, long)
	click(p,"frame",49)
	click(p,"frame",50)
	click(p,"sample",52)
	click(p,"sample",51)
	click(p,"spools",53)
	click(p,"spools",({barge=55,sweep=56})[p.saved.ranger_result] or 54)
	click(p,"frame",57)
	local first = long == 1 and 59 or 58
	click(p,"frame",first)
	click(p,"frame",first,false)
	click(p,"frame",long == 2 and 60 or 61)
	assert(not p.saved.stitches and p.saved.tailor == "4")
	for i=1,3 do
		assert(check(p,"tailor",4,"frame"):find("Next stitch " .. i))
		click(p,"frame",56 + 2*i + (long == i and 1 or 0))
	end
	assert(not p.saved.stitches)
	click(p,"mirror",65)
	click(p,"mirror",p.saved.medic_result and 66 or 64)
	settle(p,"tailor","pattern",final,final == "lining" and 127 or 191,4600)
end

-- Cover all combinations of the Bell outcome, signal, trade order and endings.
local jobs = {"medic","ranger","tailor"}
local runs = 0
for long, ending in ipairs({"home","testify","sold"}) do
	for _, supply in ipairs({"papers","whistle"}) do
		for order=1,6 do
			for i=0,7 do
				local p = player(ending,supply)
				local alt = i%2 == 1
				if alt then
					p.history.BilbousaThirdBellRefuge.done_passage = "running"
					p.skills.science_medic_novice,p.skills.science_doctor_master = nil,true
				elseif order%2 == 0 then
					p.skills.science_medic_novice,p.skills.science_doctor_novice = nil,true
				end
				for _,job in ipairs(jobs) do accept(p,job) end
				for n=0,2 do
					local job = jobs[(order + (order > 3 and -n or n)) % 3 + 1]
					if job == "medic" then medic(p,alt and "erase" or "report",alt)
					elseif job == "ranger" then
						ranger(p,i%4 < 2 and "barge" or "sweep",alt,
							ending=="sold" and "cancelled lien" or supply=="papers" and "freight passes" or "two short blasts")
					else tailor(p,i<4 and "lining" or "decoy",long) end
				end
				assert(p.bank == 14600 and #p.loot == 3 and p.history.BilbousaThirdBell.stage == "done_" .. ending)
				runs = runs+1
			end
		end
	end
end
assert(runs == 288)

-- Access, interrupted training, stale selections, withdrawal and isolation.
local p = player()
say(p,"patient","hidden")
p.history.BilbousaThirdBell.stage = "done_home"
p.history.BilbousaThirdBellRefuge.done_crossing = nil
say(p,"lookout","hidden")
p.history.BilbousaThirdBellRefuge.done_crossing = "neighbors"
for job, name in pairs(giver) do
	local old = p.skills
	p.skills = {}
	say(p,name,"locked")
	assert(replay(p,name,"take_" .. job) == "locked")
	p.skills = old
	accept(p,job)
	assert(replay(p,name,"report") == "away")
end
p.combat = true
click(p,"reader",20,false)
p.combat = false
p.x = p.x+10
menu:handleObjectMenuSelect(site("reader"),p,20)
assert(p.saved.medic == "1")
p.skills.science_medic_novice = nil
quest:playerLoggedIn(p)
assert(not p.wp[key.medic] and p.wp[key.tailor] and p.wp[key.ranger])
click(p,"reader",20,false)
p.skills.science_doctor_novice = true
say(p,"patient","working","remind")
assert(p.wp[key.medic])
click(p,"frame",50)
click(p,"sample",51)
click(p,"spools",54)
click(p,"frame",59)
assert(p.saved.stitches == "1")
drop(p,"tailor")
assert(not p.saved.stitches and p.wp[key.medic] and p.wp[key.ranger])
drop(p,"medic")

local function tracker(a) return world[readData(case .. ":tracker:" .. a.id)] end
local function tick(dog)
	clock = clock+2
	quest:watch(nil,assert(timers[dog.id]))
end
local q = player("sold","papers")
accept(q,"ranger")
for _, a in ipairs({p,q}) do
	click(a,"harness",31)
	a.mounted = true
	click(a,"scent",33)
	a.mounted, failMob = false,1
	click(a,"scent",33)
	assert(not tracker(a))
	click(a,"scent",33)
	click(a,"scent",33,false)
end
local first, other = tracker(p),tracker(q)
assert(first and other and first ~= other)
p.x = first.x
tick(first)
assert(not tracker(p) and tracker(q) == other)
click(p,"scent",33)
local dog = tracker(p)
tick(first)
assert(tracker(p) == dog)
for _=1,10 do tick(dog) end
assert(not tracker(p))
click(p,"scent",33)
p.offline = true
tick(tracker(p))
p.offline = false
assert(not tracker(p))
click(p,"scent",33)
clock = clock+180
tick(tracker(p))
assert(not tracker(p))
click(p,"scent",33)
click(p,"scent",39)
assert(not tracker(p))
click(p,"scent",33)
drop(p,"ranger")
assert(not tracker(p))
tick(other)
assert(not tracker(q))
click(q,"scent",33)
dog = tracker(q)
for _, goal in ipairs({5316,5350,5384}) do
	assert(dog.target == goal)
	dog.x, q.x = goal,goal-10
	tick(dog)
end
assert(not tracker(q) and q.saved.ranger=="3" and not p.saved.ranger)
tick(dog)
check(q,"ranger",3,"wagon")
print("PASS Stillwater trades - 288 runs, both medical professions, all six orders, six outcomes, shared jobs, skill loss, inventory retries, tracking, stale actions and journal restore.")
