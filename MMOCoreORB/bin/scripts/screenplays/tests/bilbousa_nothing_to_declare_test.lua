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
local case, key = "BilbousaNothingToDeclare", "quest/bilbousa_nothing_to_declare"
local world, data, cast, templates, props, conversations = {}, {}, {}, {}, {}, {}
local enabled, nextId, missing, retry = false, 100, true
local actor = {}
PACK = 32
local alarms, lokEnabled = {}, true
function actor:hasEffectiveSkill(skill)
	assert(skill == "combat_smuggler_master")
	return self.learned and self.active
end
function actor:getCashCredits() return self.cash end
function actor:subtractCashCredits(value) assert(value == 250 and self.cash >= value) self.cash = self.cash - value end
function actor:sendQuestTaskTimer(k, n, label, seconds)
	assert(k == key and (n == 10 or n == 11) and label and seconds >= 0 and seconds <= 120)
	self.timer = seconds
end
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
	assert(event == OBJECTDESTRUCTION and name == case and method == "runnerDown")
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
	if name == "BilbousaMatterOfInterest" then return p.interest[field] or "" end
	if name == "BilbousaThirdBell" then return p.bell[field] or "" end
	assert(name == case)
	return p.saved[field] or ""
end
function writeScreenPlayData(p, name, field, v) assert(name == case and type(v) == "string") p.saved[field] = v end
function deleteScreenPlayData(p, name, field) assert(name == case) p.saved[field] = nil end
function getHashCode(s) assert(s == key) return s end
function registerScreenPlay(n, active) assert(_G[n] and active) end
function isZoneEnabled(z) return enabled and (z == "hutta" or z == "lok" and lokEnabled) end
function getWorldFloor(x, y, z) assert(isZoneEnabled(z) and x and y) return z == "lok" and 12 or 80 end
function createEvent(ms, name, method, p, args)
	if name == "BilbousaStreetLife" then return end
	if method == "alarm" then
		assert(name == case and (ms == 120000 or ms == 1000) and not p)
		alarms[tonumber(args:match("^%d+"))] = args
		return
	end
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
	local route = {"inspect","fence","blend","sola","daro","kett","manifest","plant",
		"seize","breach","archive","escape","partner","reckoning","lok","deal"}
	if state == "ambush" or state == "recover" then state = "lok" end
	local j = assert(p.journal, state)
	if state:match("^done_") then
		assert(j.done and j.complete == 65535 and j.active == 0)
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
	assert(k == key and not self.wp[k] and (z == "hutta" or z == "lok") and h == 0 and color == 7 and active and notify)
	self.wp[k] = {zone = z, x = x, y = y, text = label .. desc}
	return 1
end
function actor:addBankCredits(value, notify) assert(notify and self.saved.stage:match("^done_")) self.bank = self.bank + value end
function actor:addRadialMenuItem(id, kind, text) assert(kind == 3 and text ~= "") self[id] = text end
function actor:getConversationSession() return self end
function actor:getLastConversationScreen() return self.last end
function giveItem(p, path, quality)
	assert(path == "object/tangible/holiday/empire_day/component/rank_code_cylinder.iff" and quality == -1 and not p.full)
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
	assert(isZoneEnabled(z) and delay == 0)
	if t == "bilbousa_kessel_runner" and failMob then
		failMob = failMob - 1
		if failMob == 0 then return end
	end
	local npc = make{zone = z, template = t, x = x, y = y, h = h, cell = cell}
	local spec = assert(templates[t], t)
	if spec.conversationTemplate == "bilbousa_nothing_to_declare" or t == "bilbousa_purser" then
		local role = t:match("^bilbousa_(.+)$")
		assert(spec.optionsBitmask == INVULNERABLE + CONVERSABLE + (role == "vessa" and INTERESTING or 0))
		assert(not cast[role] or cast[role].dead)
		cast[role] = npc
	end
	return npc
end
CreatureTemplates = {}
function CreatureTemplates:addCreatureTemplate(t, k) templates[k] = t end
dofile(root .. "mobile/townsperson/commoner.lua")
dofile(root .. "mobile/hutta/bilbousa_residents.lua")
function merge() return {} end
dofile(root .. "mobile/hutta/hutta_spice_smuggler.lua")
dofile(root .. "mobile/hutta/bilbousa_customs.lua")
local spec = templates.bilbousa_kessel_runner
assert(spec.level == 14 and spec.pvpBitmask == ATTACKABLE and spec.baseXp == 0 and #spec.lootGroups == 0)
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
dofile(root .. "mobile/conversations/hutta/bilbousa_nothing_to_declare.lua")
dofile(root .. "mobile/conversations/hutta/bilbousa_third_bell.lua")
dofile(root .. "screenplays/conv_handler.lua")
dofile(root .. "screenplays/cities/bilbousa_street_life.lua")
dofile(root .. "screenplays/quests/bilbousa_tin_finch.lua")
dofile(root .. "screenplays/quests/bilbousa_third_bell.lua")
dofile(root .. "screenplays/quests/bilbousa_matter_of_interest.lua")
dofile(root .. "screenplays/quests/bilbousa_nothing_to_declare.lua")
local quest = BilbousaNothingToDeclare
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
assert(count == 2)
quest:start()
assert(#props == 11 and retry)
missing = false
quest:start()
quest:start()
assert(#props == 13 and cast.doss.flag == AI_STATIC)
assert(cast.vessa.cell == 390000021 and cast.gambler.cell == 390000080 and cast.doss.zone == "lok")
local active = 0
for _, o in ipairs(props) do if o.menu then active = active + 1 end end
assert(active == 5)
local function site(name)
	local item = assert(world[readData(case .. ":site:" .. name)])
	assert(item.menu == "NothingToDeclareMenu" and item.name)
	return item
end

local function player(saved)
	return make{player=true, learned=true, active=true, cash=300, finch={}, bell={}, interest={}, saved=saved or {}, wp={other=true}, bank=0, items={}}
end
local function move(p, o)
	p.x, p.h, p.y, p.cell, p.zone = o.x, o.h, o.y, o.cell, o.zone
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
		local link = target:match("^nd_") and not p.last.id:match("^nd_") and target ~= "nd_later" and "nd_open" or target
		for i, option in ipairs(p.last.options) do if option[2] == link then index = i-1 end end
		local expected = target
		if (target == "nd_network" or target == "nd_cartel" or target == "nd_independent")
			and (p.full or p.fail) then expected = "nd_full" end
		if target == "nd_bribe" and p.cash < 250 then expected = "nd_poor" end
		if target == "nd_engage" and p.mounted then expected = "nd_foot" end
		if target == "nd_engage" and failMob then expected = "nd_busy" end
		if target == "nd_travel" and not lokEnabled then expected = "nd_closed" end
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
	NothingToDeclareMenu:fillObjectMenuResponse(o, menu, p)
	assert(menu[id])
	assert(NothingToDeclareMenu:handleObjectMenuSelect(o, p, id) == 0 and p.saved.stage == expected)
	checkJournal(p)
end

local convo = conversations.bilbousa_nothing_to_declare
local function replay(p, role, action)
	return NothingToDeclareHandler:runScreenHandlers(convo, p, cast[role], 0, convo:getScreen("nd_" .. action)).id
end
local function prepare(p, method)
	p.learned = false
	say(p, "vessa", "nd_locked")
	p.learned, p.active = true, false
	say(p, "vessa", "nd_locked")
	assert(replay(p, "vessa", "accept") == "nd_locked" and not p.saved.stage)
	p.active = true
	p.cell = 0
	assert(replay(p, "vessa", "accept") == "nd_away")
	say(p, "vessa", "nd_offer", "nd_missing", "nd_accept")
	assert(p.wp[key].text:match("1/8") and not quest:getCase(p))
	say(p, "vessa", "nd_working", "nd_mark")
	p.cash = 249
	say(p, "pesk", "nd_inspect", "nd_bribe")
	assert(p.cash == 249 and p.saved.stage == "inspect")
	p.cash = 300
	say(p, "pesk", "nd_inspect", "nd_" .. method)
	replay(p, "pesk", "bribe")
	assert(p.cash == (method == "bribe" and 50 or 300) and p.saved.inspection == method)
	say(p, "fence", "nd_fence", "nd_test", "nd_recipe")
	use(p, "blend", 20, "blend")
	p.active = false
	NothingToDeclareMenu:handleObjectMenuSelect(site("blend"), p, 21)
	assert(p.saved.stage == "blend")
	p.active = true
	use(p, "blend", 21, "sola")
	say(p, "gambler", "nd_sola", "nd_white")
	say(p, "assessor", "nd_daro", "nd_blue")
	local opener = p.bell.stage == "pin" and "pin" or "idle_purser"
	say(p, "purser", opener, "nd_kett", "nd_red")
	if opener == "pin" then say(p, "purser", "pin", "stamp", "later") end
	use(p, "manifest", 22, "manifest")
	NothingToDeclareMenu:handleObjectMenuSelect(site("manifest"), p, 26)
	assert(not p.saved.cylinder)
	use(p, "manifest", 24, "manifest")
	use(p, "manifest", 25, "manifest")
	if not p.finch.black_chit then
		NothingToDeclareMenu:handleObjectMenuSelect(site("manifest"), p, 32)
		assert(not p.saved.tap)
	end
	use(p, "manifest", p.finch.black_chit and 32 or 24, "manifest")
	quest:playerLoggedIn(p)
	use(p, "manifest", 26, "plant")
	assert(p.saved.cylinder:find("M%-77"))
	move(p, site("blend"))
	NothingToDeclareMenu:handleObjectMenuSelect(site("blend"), p, 21)
	assert(p.saved.stage == "plant")
	use(p, "blend", 27, "seize")
	say(p, "pesk", "nd_seize", "nd_public")
	say(p, "pesk", "nd_seize", "nd_wave")
	say(p, "pesk", "nd_seize", "nd_bond")
	assert(p.wp[key].text:match("5/8"))
end

local function shed(p, choice)
	use(p, "breach", 28, "breach")
	local help = p.bell.stage == "done_home" or p.bell.stage == "done_testify"
	if not help then
		NothingToDeclareMenu:handleObjectMenuSelect(site("breach"), p, 33)
		assert(p.saved.stage == "breach")
	end
	use(p, "breach", help and 33 or 29, "archive")
	assert(p.timer == 120)
	clock = clock + 30
	quest:playerLoggedIn(p)
	assert(p.timer == 90)
	use(p, "archive", 30, "escape")
	assert(p.timer == 90)
	use(p, "escape", 31, "partner")
	assert(p.timer == 0)
	quest:alarm(nil, alarms[p.id])
	say(p, "fence", "nd_partner", "nd_confess", "nd_" .. choice)
	assert(p.saved.rell == choice)
	lokEnabled = false
	say(p, "vessa", "nd_reckoning", "nd_names", "nd_travel")
	assert(p.saved.stage == "reckoning")
	lokEnabled = true
	say(p, "vessa", "nd_reckoning", "nd_names", "nd_travel")
	assert(p.wp[key].zone == "lok" and p.wp[key].text:match("7/8"))
end

local function finish(p, ending)
	assert(p.saved.ledger == "original" and p.wp[key].zone == "hutta")
	if ending == "independent" then
		assert(say(p, "vessa", "nd_deal", "nd_terms_independent"):find("signed blank"))
	end
	local function choose()
		say(p, "vessa", "nd_deal", "nd_terms_" .. ending, "nd_" .. ending)
	end
	p.full = true
	choose()
	p.full, p.fail = false, true
	choose()
	p.fail, p.active = false, false
	assert(replay(p, "vessa", ending) == "nd_locked")
	assert(p.bank == 0 and not quest:getCase(p) and #p.items == 0)
	p.active = true
	choose()
	assert(replay(p, "vessa", ending) == "nd_away")
	assert(p.bank == ({network=7500,independent=9000,cartel=12000})[ending])
	assert(#p.items == 1 and p.items[1].name:find("M%-77") and not p.wp[key] and p.wp.other)
	p.learned, p.active, p.items, p.journal = false, false, {}, nil
	quest:playerLoggedIn(p)
	checkJournal(p)
	local result, method, contact, runners, proof = quest:getCase(p)
	assert(result == ending and method == p.saved.inspection and contact == p.saved.rell)
	assert(runners == p.saved.runners and proof:find("Seven Suns Industrial Facility"))
	local notes = say(p, "vessa", "nd_lead", "nd_record")
	assert(notes:find("M%-77"))
	p.finch = {stage="done_workers",black_chit="M-77/6"}
	p.bell = {stage="done_sold",map="Seven Suns"}
	p.interest = {stage="done_collect",agreement="Seven Suns"}
	notes = say(p, "vessa", "nd_lead", "nd_record")
	assert(notes:find("Taro") and notes:find("Nima") and notes:find("Gorru"))
end

local p = player()
p.bell.stage = "pin"
prepare(p, "bribe")
use(p, "breach", 29, "archive")
local stale = alarms[p.id]
clock = clock + 120
use(p, "archive", 30, "breach")
assert(p.timer == 0 and p.saved.cylinder)
use(p, "breach", 29, "archive")
quest:alarm(nil, stale)
assert(p.saved.stage == "archive")
use(p, "archive", 30, "escape")
clock = clock + 120
quest:alarm(nil, alarms[p.id])
assert(p.saved.stage == "breach" and p.timer == 0)
use(p, "breach", 29, "archive")
deleteData(case .. ":alarm:" .. p.id)
quest:playerLoggedIn(p)
assert(p.saved.stage == "breach")
shed(p, "cover")
say(p, "doss", "nd_signal", "nd_divert")
assert(p.saved.runners == "divert")
finish(p, "network")

local function runner(p, n) return world[readData(case .. ":order:" .. p.id .. ":" .. n)] end
local function kill(p, n, helper)
	local npc = runner(p, n)
	assert(npc.target == p and npc.observed)
	npc.dead = true
	assert(quest:runnerDown(npc, helper) == 1)
	world[npc.id] = nil
end
local function tick(p)
	quest:checkFight(nil, timers[p.id])
	checkJournal(p)
end
local a,b = player(), player()
a.finch = {stage="done_pirates", black_chit="M-77/6"}
a.bell = {stage="done_testify", map="Seven Suns"}
a.interest = {stage="done_transfer", assignment="kept"}
b.bell = {stage="done_sold", map="Seven Suns"}
for _, who in ipairs({a,b}) do
	prepare(who, who == a and "favor" or "bluff")
	shed(who, "expose")
	say(who, "doss", "nd_lok")
	assert(replay(who, "doss", "divert") == "nd_away")
	who.mounted = true
	say(who, "doss", "nd_lok", "nd_engage")
	who.mounted = false
	failMob = 2
	say(who, "doss", "nd_lok", "nd_engage")
	assert(not runner(who, 1))
	failMob = nil
	say(who, "doss", "nd_lok", "nd_engage")
	tick(who)
end
kill(a, 1, b)
kill(b, 2, a)
tick(a)
tick(b)
assert(a.saved.stage == "ambush" and b.saved.stage == "ambush")
kill(a, 2, a)
tick(a)
say(a, "doss", "nd_recover", "nd_take")
finish(a, "independent")
local old = timers[b.id]
b.offline = true
tick(b)
b.offline = false
quest:playerLoggedIn(b)
assert(b.saved.stage == "lok" and not runner(b, 1))
say(b, "doss", "nd_lok", "nd_engage")
quest:checkFight(nil, old)
assert(b.saved.stage == "ambush" and runner(b, 1))
b.active = false
tick(b)
assert(b.saved.stage == "lok" and not runner(b, 1))
b.active = true
say(b, "doss", "nd_lok", "nd_engage")
kill(b, 1, b)
kill(b, 2, b)
tick(b)
say(b, "doss", "nd_recover", "nd_take")
finish(b, "cartel")

local cancel = player()
prepare(cancel, "favor")
use(cancel, "breach", 29, "archive")
say(cancel, "vessa", "nd_working", "nd_confirm", "nd_withdraw")
quest:alarm(nil, alarms[cancel.id])
assert(not cancel.wp[key] and cancel.wp.other and not cancel.saved.cylinder and not cancel.saved.inspection)
say(cancel, "vessa", "nd_offer", "nd_accept")
print("PASS Nothing to Declare - active mastery, cash, three deals, two planets, shared Kett, clock, rival pairs and durable evidence")
