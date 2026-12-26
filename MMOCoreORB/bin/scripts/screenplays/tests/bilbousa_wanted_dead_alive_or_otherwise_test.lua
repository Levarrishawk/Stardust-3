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
local case, key = "BilbousaWanted", "quest/bilbousa_wanted_dead_alive_or_otherwise"
local world, data, cast, templates, props, conversations = {}, {}, {}, {}, {}, {}
local enabled, nextId, missing, retry = false, 100, true
local actor = {}
PACK, AGGRESSIVE, ENEMY, MOB_NPC, MOB_CARNIVORE, STALKER, CARNIVORE = 32, 8, 16, 32, 64, 128, 1
function actor:hasEffectiveSkill(skill) return self.master and skill == "combat_bountyhunter_master" end
AI_PATROLLING = 13
function actor:isRidingMount() return self.mounted end
function actor:getWorldPositionX() return self.x end
function actor:clearPatrolPoints() end
function actor:clearCurrentPath() end
function actor:setMovementState(v) assert(v == AI_PATROLLING) end
function actor:setNextPosition(x, h, y, cell) self.dest = {x,h,y,cell} end
function actor:executeBehavior() assert(self.dest) end
function giveItem(bag, path, quality)
	assert(path == "object/tangible/quest/bounty_hunter_2_datapad.iff" and quality == -1 and not bag.full)
	if bag.fail then return end
	local obj = inherit(actor, {})
	table.insert(bag.items, obj)
	return obj
end
local clock, timers, failMob = 100, {}
ATTACKABLE, OBJECTDESTRUCTION = 6, 7
function getTimestamp() return clock end
function deleteData(k) data[k] = nil end
function actor:isOnline() return not self.offline end
function actor:setDefender(p) self.target = p end
function actor:destroyObjectFromWorld() world[self.id] = nil end
function createObserver(event,name,method,npc)
	assert(event == OBJECTDESTRUCTION and name == case and method == "targetDown")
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
function readScreenPlayData(p, name, field)
	local record = name == case and p.saved or p.history[name]
	return record and record[field] or ""
end
function clearScreenPlayData(p, name) assert(name == case) p.saved = {} end
function writeScreenPlayData(p, name, field, v) assert(name == case and type(v) == "string") p.saved[field] = v end
function deleteScreenPlayData(p, name, field) assert(name == case) p.saved[field] = nil end
function getHashCode(s) assert(s == key) return s end
function registerScreenPlay(n, active) assert(_G[n] and active) end
function isZoneEnabled(z) return enabled and z == "hutta" end
function getWorldFloor(x, y, z) assert(isZoneEnabled(z) and x and y) return 80 end
function createEvent(ms, name, method, p, args)
	if method == "watch" or method == "checkFight" then
		assert(name == case and ms == 2000 and not p)
		local n = tonumber(args:match("^%d+:(%d+):"))
		timers[n] = args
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
	local route = {"deaths","brace","kell","dispatch","impostor","wake","widow","imprint","doctor","trail","broker","ruling"}
	local j = assert(p.journal, state)
	if state:match("^done_") then
		local n = ({done_open=12, done_seal=13, done_sell=14, done_shelter=15})[state]
		assert(j.done and j.complete == 4095 + (1 << n) and j.active == 0 and not p.wp[key])
		return
	end
	for i, name in ipairs(route) do
		if name == state then
			local mask = 1 << (i-1)
			assert(not j.done and j.complete == mask-1 and j.active == mask, state)
			return
		end
	end
	error(state)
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
	assert(k == key and not self.wp[k] and isZoneEnabled(z) and h == 0 and color == 7 and active and notify)
	self.wp[k] = {zone = z, x = x, y = y, text = label .. desc}
	return 1
end
function actor:addBankCredits(value, notify) assert(notify and self.saved.stage:match("^done_")) self.bank = self.bank + value end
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
	if (t == "bilbousa_wanted_runner" or t == "bilbousa_wanted_hask") and failMob then
		failMob = failMob - 1
		if failMob == 0 then failMob = nil return end
	end
	local npc = make{zone = z, template = t, x = x, y = y, h = h, cell = cell}
	local spec = assert(templates[t], t)
	if t == "bilbousa_wanted_hask" then
		assert(spec.pvpBitmask == ATTACKABLE and spec.baseXp == 0 and #spec.lootGroups == 0)
	elseif t:match("^bilbousa_") then
		cast[t:sub(10)] = npc
	end
	return npc
end
CreatureTemplates = {}
function CreatureTemplates:addCreatureTemplate(t, k) templates[k] = t end
dofile(root .. "mobile/townsperson/commoner.lua")
function merge() return {} end
dofile(root .. "mobile/hutta/hutta_pirate_captain.lua")
dofile(root .. "mobile/hutta/bilbousa_wanted_dead_alive_or_otherwise.lua")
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
dofile(root .. "mobile/conversations/hutta/bilbousa_wanted_dead_alive_or_otherwise.lua")
dofile(root .. "screenplays/conv_handler.lua")
dofile(root .. "screenplays/quests/bilbousa_black_list.lua")
dofile(root .. "screenplays/quests/bilbousa_city_stories.lua")
dofile(root .. "screenplays/quests/bilbousa_wanted_dead_alive_or_otherwise.lua")
local quest, menu = BilbousaWanted, BilbousaWantedMenu
quest:start()
assert(#props == 0)
enabled = true
quest:start()
assert(retry and not cast.wanted_examiner)
for b, cells in pairs({[390000035]={390000048}, [390000066]={390000068,390000070,390000071}, [390000074]={390000079}}) do
	make{id=b, building=true}
	for _, cell in ipairs(cells) do make{id=cell, room=true, cell=b} end
end
missing = false
quest:start()
local examiner = cast.wanted_examiner
quest:start()
assert(#props == 9 and examiner == cast.wanted_examiner and examiner.cell == 390000048 and examiner.flag == AI_STATIC)
assert(templates[examiner.template].optionsBitmask & INTERESTING ~= 0)
for _, name in ipairs({"urn","votiveLeft","votiveRight"}) do
	local o = assert(world[readData(case .. ":site:" .. name)])
	assert(o.name and not o.menu and o.cell == cast.wanted_widow.cell)
end
local function site(name)
	local o = assert(world[readData(case .. ":site:" .. name)])
	assert(o.menu == "BilbousaWantedMenu" and o.name)
	return o
end
local function player(state)
	local p = make{player=true, saved={stage=state}, wp={other=true}, bank=0, history={}, items={}}
	quest:playerLoggedIn(p)
	return p
end
local function move(p, o)
	p.x, p.h, p.y, p.cell, p.zone = o.x, o.h, o.y, o.cell, o.zone
end
local function say(p, role, opening, ...)
	local npc = assert(cast["wanted_" .. role], role)
	local convo = assert(conversations[templates[npc.template].conversationTemplate])
	local dialog = assert(_G[convo.luaClassHandler])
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
		local link = target
		for i, option in ipairs(p.last.options) do if option[2] == link then index = i-1 end end
		local dest = target
		if role == "examiner" and (p.full or p.fail) then dest = "full" end
		if target == "attack" and (failMob or p.mounted) then dest = "retry" end
		show(assert(index, target), dest)
	end
	checkJournal(p)
	return p.last.customDialogText
end
local function use(p, name, id, expected)
	local o = site(name)
	move(p, o)
	local menu = inherit(actor, {})
	BilbousaWantedMenu:fillObjectMenuResponse(o, menu, p)
	assert(menu[id], name .. " selection " .. id)
	assert(BilbousaWantedMenu:handleObjectMenuSelect(o, p, id) == 0 and p.saved.stage == expected)
	checkJournal(p)
end

local function replay(p, role, action)
	local c = conversations[templates[cast["wanted_" .. role].template].conversationTemplate]
	return _G[c.luaClassHandler]:runScreenHandlers(c, p, cast["wanted_" .. role], 0, c:getScreen(action)).id
end
local function deny(p, name, n)
	local o, list = site(name), inherit(actor, {})
	move(p, o)
	menu:fillObjectMenuResponse(o, list, p)
	assert(not list[n])
	local old, bank = p.saved.stage, p.bank
	menu:handleObjectMenuSelect(o, p, n)
	assert(p.saved.stage == old and p.bank == bank)
end

local function field(p) return readData(case .. ":field:" .. p.id) end
local function tail(p)
	use(p, "trail", 32, "trail")
	local token = field(p)
	local npc = assert(world[token])
	assert(npc.dest[1] == -1148 and npc.template == "bilbousa_wanted_runner")
	for _, x in ipairs({-1148,-1178,-1199}) do
		npc.x, p.x = x, x + 18
		quest:watch(nil, timers[token])
	end
	assert(p.saved.stage == "broker" and not world[token] and field(p) == 0)
	checkJournal(p)
end
local function finishFight(p)
	local token = field(p)
	local hask = assert(world[token])
	assert(hask.observed and hask.target == p)
	hask.dead = true
	quest:targetDown(hask, p)
	quest:checkFight(nil, timers[token])
	assert(p.saved.stage == "ruling" and p.saved.hask == "dead" and field(p) == 0)
	quest:checkFight(nil, timers[token])
	checkJournal(p)
end

local paths = 0
for _, old in ipairs({"none","erase","report","resell"}) do
	for _, list in ipairs({"none","guild","sealed","blackmail","hunters"}) do
		for _, kell in ipairs({"book","cover"}) do
			for _, widow in ipairs({"promise","detain"}) do
				for _, names in ipairs({"redact","seize"}) do
					local safe = kell == "cover" and widow == "promise" and names == "redact"
					for _, live in ipairs({true,false}) do
						for verdict, base in pairs({open=8600,seal=7400,sell=10600,shelter=9400}) do
							if safe or verdict ~= "shelter" then
								local p = player()
								local invoice = {stage=old == "none" and "bill" or "done_" .. old}
								local blacklist = {stage=list == "none" and "verdict" or "done_" .. list, warning="warn", prisoners="free"}
								p.history.BilbousaRefund, p.history.BilbousaBlackList = invoice, blacklist
								local offer = say(p, "examiner", "offer")
								assert((offer:find("Kessk") ~= nil) == (list ~= "none"))
								say(p, "examiner", "offer", "accept")
								use(p, "deaths", 20, "deaths")
								use(p, "deaths", 21, "brace")
								use(p, "brace", 22, "brace")
								if old == "none" then deny(p, "brace", 24) end
								use(p, "brace", old == "none" and 23 or 24, "kell")
								if old ~= "none" then
									assert(p.saved.invoice == old)
									assert(say(p, "kell", "kell"):find(({erase="Olo",report="Guild board",resell="sold"})[old]))
								end
								say(p, "kell", "kell", kell)
								if list == "none" then deny(p, "dispatch", 26) end
								deny(p, "dispatch", 27)
								use(p, "dispatch", list == "none" and 25 or 26, "impostor")
								if list ~= "none" then
									assert(p.saved.file == list and say(p, "impostor", "impostor"):find("freed"))
								end
								say(p, "impostor", "impostor", "boots")
								say(p, "impostor", "impostor", "clock")
								use(p, "wake", 28, "wake")
								use(p, "wake", 29, "widow")
								say(p, "widow", "widow", widow)
								use(p, "imprint", 30, "imprint")
								use(p, "imprint", 31, "doctor")
								say(p, "doctor", "doctor", names)
								assert(p.wp[key].x == -1100 and p.wp[key].y == 1270)
								deny(p, "trail", 33)
								tail(p)
								say(p, "broker", "broker", "face")
								if live then say(p, "broker", "broker", "arrest")
								else
									say(p, "broker", "broker", "attack")
									assert(replay(p, "broker", "arrest") == "away")
									finishFight(p)
								end
								p.journal = nil
								quest:playerLoggedIn(p)
								local page = safe and "protected" or "ruling"
								say(p, "examiner", page)
								if not safe then assert(replay(p, "examiner", "shelter") == "away") end
								p.full = true
								say(p, "examiner", page, verdict)
								p.full, p.fail = false, true
								say(p, "examiner", page, verdict)
								assert(#p.items == 0 and p.bank == 0 and p.saved.stage == "ruling")
								p.fail = false
								say(p, "examiner", page, verdict)
								assert(replay(p, "examiner", verdict) == "away")
								assert(replay(p, "examiner", "withdraw") == "away")
								p.journal = nil
								quest:playerLoggedIn(p)
								quest:playerLoggedIn(p)
								say(p, "examiner", "after")
								local ending, witness, assassin, ledger, killer = quest:getCase(p)
								assert(ending == verdict and witness == kell and assassin == widow and ledger == names)
								assert(killer == (live and "alive" or "dead"))
								assert(p.bank == base + (old ~= "none" and 300 or 0) + (list ~= "none" and 400 or 0) + (live and 500 or 0))
								assert(#p.items == 1 and p.items[1].name:find("Hunter of the Dead") and p.wp.other)
								assert(invoice == p.history.BilbousaRefund and blacklist == p.history.BilbousaBlackList)
								paths = paths + 1
							end
						end
					end
				end
			end
		end
	end
end
assert(paths == 1000, paths)

-- A completed case still counts after a respec. A cached Master action does not.
local probe = player("dispatch")
probe.master = true
move(probe, site("dispatch"))
local list = inherit(actor, {})
menu:fillObjectMenuResponse(site("dispatch"), list, probe)
assert(list[27])
probe.master = false
menu:handleObjectMenuSelect(site("dispatch"), probe, 27)
assert(probe.saved.stage == "dispatch")
probe.master = true
use(probe, "dispatch", 27, "impostor")
assert(probe.saved.file == "probe")
local seek = player("trail")
seek.master = true
use(seek, "trail", 33, "broker")
assert(field(seek) == 0)

local other = player("deaths")
move(other, site("deaths"))
other.cell = 390000071
menu:handleObjectMenuSelect(site("deaths"), other, 21)
assert(other.saved.stage == "deaths")
other.cell, other.x = 390000068, other.x + 12
menu:handleObjectMenuSelect(site("deaths"), other, 21)
assert(other.saved.stage == "deaths")
local a, b = player("trail"), player("trail")
a.mounted = true
use(a, "trail", 32, "trail")
assert(field(a) == 0)
a.mounted = false
failMob = 1
use(a, "trail", 32, "trail")
assert(field(a) == 0)
use(a, "trail", 32, "trail")
use(b, "trail", 32, "trail")
local first, second = field(a), field(b)
assert(first ~= second)
deny(a, "trail", 32)
a.x = -1117
quest:watch(nil, timers[first])
assert(not world[first] and world[second] and not quest:getCase(a))
use(a, "trail", 32, "trail")
local retryId = field(a)
quest:watch(nil, timers[first])
assert(retryId == field(a))
a.offline = true
quest:watch(nil, timers[retryId])
assert(not world[retryId])
for i = 1, 10 do quest:watch(nil, timers[second]) end
assert(b.saved.stage == "broker" and not world[second])
failMob = 1
say(b, "broker", "broker", "attack")
assert(field(b) == 0)
say(b, "broker", "broker", "attack")
local expired = field(b)
clock = clock + 601
quest:checkFight(nil, timers[expired])
assert(not world[expired] and b.saved.stage == "broker")
say(b, "broker", "broker", "attack")
local missingMob = field(b)
world[missingMob] = nil
quest:checkFight(nil, timers[missingMob])
assert(field(b) == 0 and b.saved.stage == "broker")
say(b, "broker", "broker", "attack")
quest:checkFight(nil, timers[expired])
finishFight(b)
say(b, "examiner", "ruling", "manage", "withdraw")
assert(not b.journal and not b.wp[key] and not b.saved.hask and b.bank == 0)
local cancel = player("trail")
use(cancel, "trail", 32, "trail")
local abandoned = field(cancel)
say(cancel, "examiner", "working", "mark")
say(cancel, "examiner", "working", "manage", "withdraw")
quest:watch(nil, timers[abandoned])
assert(not world[abandoned] and not cancel.journal and not cancel.wp[key])
say(cancel, "examiner", "offer", "accept")
assert(cancel.saved.stage == "deaths")
print("PASS Wanted - 1,000 paths, earlier cases, respec, pursuits, capture and combat, cancellation, relog and single awards.")
