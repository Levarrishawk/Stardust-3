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
local case, key = "BilbousaMatterOfInterest", "quest/bilbousa_matter_of_interest"
local world, data, cast, templates, props, conversations = {}, {}, {}, {}, {}, {}
local enabled, nextId, missing, retry = false, 100, true
local actor = {}
PACK = 32
local clock, timers, failMob = 100, {}
ATTACKABLE, OBJECTDESTRUCTION = 6, 7
function getTimestamp() return clock end
function deleteData(k) data[k] = nil end
function actor:getWorldPositionX() return self.x end
function actor:getWorldPositionY() return self.y end
function actor:isRidingMount() return self.mounted end
function actor:isOnline() return not self.offline end
function actor:setDefender(p) self.target = p end
function actor:destroyObjectFromWorld() world[self.id] = nil end
function createObserver(event,name,method,npc)
	assert(event == OBJECTDESTRUCTION and name == case and method == "collectorDown")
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
	if name == "BilbousaTinFinch" then return p.finch[field] or "" end
	if name == "BilbousaThirdBell" then return p.bell[field] or "" end
	assert(name == case)
	return p.saved[field] or ""
end
function writeScreenPlayData(p, name, field, v) assert(name == case and type(v) == "string") p.saved[field] = v end
function deleteScreenPlayData(p, name, field) assert(name == case) p.saved[field] = nil end
function getHashCode(s) assert(s == key) return s end
function registerScreenPlay(n, active) assert(_G[n] and active) end
function isZoneEnabled(z) assert(z == "hutta") return enabled end
function getWorldFloor(x, y, z) assert(z == "hutta" and x and y) return 80 end
function createEvent(ms, name, method, p, args)
	if name == "BilbousaStreetLife" then return end
	if method == "checkFight" then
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
	local route = {"receipts", "book", "slicer", "witness", "writ", "defend", "testimony", "gate",
		"vault", "rider", "decision", "rival", "done_burn", "done_transfer", "done_blackmail", "done_collect"}
	local complete, active = 0, 0
	local done = state:match("^done_")
	for i, name in ipairs(route) do
		local b = 1 << (i-1)
		if name == state then
			if done then complete = complete | b else active = b end
			break
		end
		if (i <= 11 and (i ~= 6 or p.saved.protection == "fight")) or (i == 12 and state == "done_transfer") then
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
	assert(path == "object/tangible/loot/misc/ledger_s01.iff" and quality == -1 and not p.full)
	if p.fail then return end
	local item = make{}
	table.insert(p.items, item)
	return item
end
function spawnSceneObject(z, path, x, h, y, cell, a)
	assert(z == "hutta" and cell == 0 and h == 80 and type(a) == "number")
	if missing and path:find("terminal") then return end
	local prop = make{x = x, y = y, h = h, path = path}
	table.insert(props, prop)
	return prop
end
function spawnMobile(z, t, delay, x, h, y, a, cell)
	assert(z == "hutta" and delay == 0)
	if t == "bilbousa_collector" and failMob then
		failMob = failMob - 1
		if failMob == 0 then return end
	end
	local npc = make{template = t, x = x, y = y, h = h, cell = cell}
	local spec = assert(templates[t], t)
	if spec.conversationTemplate == "bilbousa_matter_of_interest" or t == "bilbousa_debtor" or t == "bilbousa_fixer" then
		local role = t:match("^bilbousa_(.+)$")
		assert(spec.optionsBitmask == INVULNERABLE + CONVERSABLE + ((role == "debtor" or role == "buyer") and INTERESTING or 0))
		assert(not cast[role] or cast[role].dead)
		cast[role] = npc
	end
	return npc
end
CreatureTemplates = {}
function CreatureTemplates:addCreatureTemplate(t, k) templates[k] = t end
dofile(root .. "mobile/townsperson/commoner.lua")
dofile(root .. "mobile/hutta/bilbousa_residents.lua")
dofile(root .. "mobile/hutta/hutta_cartel_enforcer.lua")
dofile(root .. "mobile/hutta/bilbousa_accounts.lua")
local spec = templates.bilbousa_collector
assert(spec.level == 16 and spec.pvpBitmask == ATTACKABLE and spec.baseXp == 0 and #spec.lootGroups == 0)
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
dofile(root .. "mobile/conversations/hutta/bilbousa_matter_of_interest.lua")
dofile(root .. "mobile/conversations/hutta/bilbousa_tin_finch.lua")
dofile(root .. "screenplays/conv_handler.lua")
dofile(root .. "screenplays/cities/bilbousa_street_life.lua")
dofile(root .. "screenplays/quests/bilbousa_tin_finch.lua")
dofile(root .. "screenplays/quests/bilbousa_third_bell.lua")
dofile(root .. "screenplays/quests/bilbousa_matter_of_interest.lua")
local quest = BilbousaMatterOfInterest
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
assert(#props == 12 and retry)
missing = false
quest:start()
quest:start()
assert(#props == 14 and cast.cashier.flag == AI_STATIC)
local active = 0
for _, o in ipairs(props) do if o.menu then active = active + 1 end end
assert(active == 6)
local function site(name)
	local item = assert(world[readData(case .. ":site:" .. name)])
	assert(item.menu == "BilbousaInterestMenu" and item.name)
	return item
end

local function player(saved)
	return make{player=true, finch={}, bell={}, saved=saved or {}, wp={other=true}, bank=0, items={}}
end
local function move(p, o)
	p.x, p.h, p.y, p.cell = o.x, o.h, o.y, o.cell
end
local function say(p, role, opening, ...)
	local npc = assert(cast[role], role)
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
		local link = target:match("^mi_") and not p.last.id:match("^mi_") and target ~= "mi_later" and "mi_open" or target
		for i, option in ipairs(p.last.options) do if option[2] == link then index = i-1 end end
		local expected = target
		if (target == "mi_burn" or target == "mi_transfer" or target == "mi_collect" or target == "mi_blackmail")
			and (p.full or p.fail) then expected = "mi_full" end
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
	BilbousaInterestMenu:fillObjectMenuResponse(o, menu, p)
	assert(menu[id])
	assert(BilbousaInterestMenu:handleObjectMenuSelect(o, p, id) == 0 and p.saved.stage == expected)
	checkJournal(p)
end

local function seli(p, ...)
	local state = p.finch.stage
	local opener = ({done_workers="paid", done_guild="held", workers="workers", compare="compare"})[state]
	if not opener then opener = state and state:match("^done_") and "unpaid" or "idle_debtor" end
	return say(p, "debtor", opener, ...)
end

local function prepare(p, deal)
	seli(p, "mi_offer", "mi_dawn", "mi_accept")
	assert(p.wp[key].text:match("1/6") and not quest:getCase(p))
	local wp = p.wp[key]
	seli(p, "mi_working", "mi_directions")
	assert(p.wp[key].x == wp.x and p.wp.other)
	BilbousaInterestMenu:handleObjectMenuSelect(site("receipts"), p, 20)
	assert(p.saved.stage == "receipts")
	use(p, "receipts", 20, "book")
	use(p, "book", 21, "book")
	use(p, "book", 22, "slicer")
	local intro = ({self="self", done_self="charged"})[p.finch.stage] or "idle_fixer"
	say(p, "fixer", intro, "mi_slicer", "mi_courtesy", "mi_" .. deal)
	assert(p.saved.slicer == deal)
	say(p, "cashier", "mi_witness", "mi_warn")
	move(p, site("writ"))
	BilbousaInterestMenu:handleObjectMenuSelect(site("writ"), p, deal == "seal" and 24 or 23)
	assert(p.saved.stage == "writ")
end

local function archive(p, keep)
	say(p, "cashier", "mi_testimony", "mi_debt", "mi_key")
	use(p, "gate", 26, "gate")
	if not p.bell.map then
		BilbousaInterestMenu:handleObjectMenuSelect(site("gate"), p, 28)
		assert(p.saved.stage == "gate")
	end
	use(p, "gate", p.bell.map and 28 or 27, "vault")
	use(p, "vault", 29, "vault")
	if not p.finch.black_chit then
		BilbousaInterestMenu:handleObjectMenuSelect(site("vault"), p, 31)
		assert(p.saved.stage == "vault")
	end
	use(p, "vault", p.finch.black_chit and 31 or 30, "rider")
	assert(p.saved.agreement:find("Seven Suns"))
	use(p, "rider", keep and 33 or 32, "decision")
	assert(p.saved.assignment == (keep and "kept" or "void") and p.wp[key].text:match("6/6"))
	assert(not quest:getCase(p))
end

local function finish(p, ending)
	local sale = ending == "transfer"
	local function bring()
		say(p, "lender", "mi_decision", "mi_call", "mi_offer_sale", "mi_carry")
	end
	bring()
	say(p, "buyer", "mi_rival", "mi_return")
	bring()
	say(p, "lender", "mi_carrying", "mi_return")
	if sale then bring() end
	local function choose()
		if sale then
			say(p, "buyer", "mi_rival", "mi_transfer")
		else
			local offer = ({burn="mi_fires", blackmail="mi_ransom", collect="mi_job"})[ending]
			say(p, "lender", "mi_decision", "mi_call", offer, "mi_" .. ending)
		end
	end
	p.full = true
	choose()
	p.full, p.fail = false, true
	choose()
	assert(not quest:getCase(p) and #p.items == 0 and p.bank == 0)
	p.fail = false
	choose()
	local convo = conversations.bilbousa_matter_of_interest
	local replay = BilbousaInterestHandler:runScreenHandlers(convo, p, sale and cast.buyer or cast.lender, 0, convo:getScreen("mi_" .. ending))
	assert(replay.id == "mi_away")
	assert(p.bank == ({burn=3000,transfer=4000,blackmail=5000,collect=6000})[ending])
	assert(#p.items == 1 and p.items[1].name:find("Sealed Investment Agreement"))
	assert(not p.wp[key] and p.wp.other and p.saved.stage == "done_" .. ending)
	p.items, p.journal = {}, nil
	quest:playerLoggedIn(p)
	checkJournal(p)
	local result, deal, protection, rider, proof = quest:getCase(p)
	assert(result == ending and deal == p.saved.slicer and protection == p.saved.protection)
	assert(rider == p.saved.assignment and proof:find("Seven Suns Trading Consortium"))
	local notes = seli(p, "mi_lead", "mi_record")
	assert(notes:find("Seven Suns") and (not p.finch.black_chit or notes:find("M%-77/6")))
	assert(not p.bell.map or notes:find("Nima"))
	say(p, "lender", "mi_after")
end

-- Play with the other quests unstarted, complete or waiting at the same NPC.
for i, state in ipairs({"none","done_self","done_workers","done_hutt","done_guild","done_pirates","compare","workers","self"}) do
	local p = player()
	if state ~= "none" then p.finch.stage = state end
	if state:match("^done_") then p.finch.black_chit = "M-77/6" end
	if i >= 3 and i <= 5 then
		p.bell.stage = ({"done_home","done_testify","done_sold"})[i-2]
		p.bell.map = "Seven Suns"
	end
	local seal = i % 2 == 0
	prepare(p, seal and "seal" or "force")
	use(p, "writ", seal and 23 or 24, "testimony")
	assert(p.saved.protection == (seal and "decoy" or "recall"))
	archive(p, seal)
	finish(p, ({"burn","transfer","blackmail","collect"})[1 + (i-1)%4])
	if state == "compare" then say(p, "debtor", "compare", "ledger", "freight") end
	if state == "workers" or state == "self" then say(p, state == "workers" and "debtor" or "fixer", state, "later") end
	if state == "none" then
		p.finch, p.bell = {stage="done_workers", black_chit="M-77/6"}, {stage="done_home", map="Seven Suns"}
		local notes = seli(p, "mi_lead", "mi_record")
		assert(notes:find("M%-77/6") and notes:find("Nima"))
	end
end

local function collector(p, n)
	return world[readData(case .. ":order:" .. p.id .. ":" .. n)]
end
local function kill(p, n, helper)
	local npc = collector(p, n)
	assert(npc.target == p and npc.observed)
	npc.dead = true
	assert(quest:collectorDown(npc, helper) == 1)
	world[npc.id] = nil
end
local function tick(p)
	quest:checkFight(nil, timers[p.id])
	checkJournal(p)
end
local a,b = player(),player()
for _, p in ipairs({a,b}) do
	prepare(p, "seal")
	p.mounted = true
	use(p, "writ", 25, "writ")
	p.mounted = false
	use(p, "writ", 25, "defend")
	tick(p)
end
kill(a, 1, b)
kill(b, 2, a)
tick(a)
tick(b)
assert(a.saved.stage == "defend" and b.saved.stage == "defend")
kill(a, 2, a)
tick(a)
assert(a.saved.stage == "testimony" and a.saved.protection == "fight")
archive(a, true)
finish(a, "burn")

local stale = timers[b.id]
b.offline = true
tick(b)
b.offline = false
quest:playerLoggedIn(b)
assert(b.saved.stage == "writ" and not collector(b, 1))
failMob = 2
use(b, "writ", 25, "writ")
assert(not collector(b, 1))
failMob = nil
use(b, "writ", 25, "defend")
quest:checkFight(nil, stale)
assert(b.saved.stage == "defend" and collector(b, 1))
clock = clock + 600
tick(b)
assert(b.saved.stage == "writ")
use(b, "writ", 25, "defend")
b.x = b.x - 66
tick(b)
assert(b.saved.stage == "writ" and b.saved.slicer == "seal")
use(b, "writ", 25, "defend")
seli(b, "mi_working", "mi_confirm", "mi_withdraw")
assert(not collector(b, 1) and not collector(b, 2))
tick(b)
prepare(b, "force")
use(b, "writ", 24, "testimony")
archive(b, true)
seli(b, "mi_working", "mi_confirm", "mi_withdraw")
assert(not b.saved.agreement and not b.saved.assignment and not b.saved.protection and not b.saved.slicer and not b.wp[key])
print("PASS A Matter of Interest - 4 endings, bank topics, two evidence routes, diversions, paired fights, journal and recovery")
