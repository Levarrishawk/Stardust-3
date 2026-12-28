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
local case, key = "BilbousaBlackList", "quest/bilbousa_black_list"
local world, data, cast, templates, props, conversations = {}, {}, {}, {}, {}, {}
local enabled, nextId, missing, retry = false, 100, true
local actor = {}
PACK = 32
local lokEnabled, tatooineEnabled = true, true
AGGRESSIVE, ENEMY, MOB_NPC, MOB_DROID = 8, 16, 32, 64
function actor:hasEffectiveSkill(skill)
	assert(skill == "combat_bountyhunter_master")
	return self.learned and self.active
end
function actor:getFirstName() return "Tess" end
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
	if name == "BilbousaTinFinch" then return p.finch[field] or "" end
	if name == "BilbousaMatterOfInterest" then return p.interest[field] or "" end
	if name == "BilbousaThirdBell" then return p.bell[field] or "" end
	if name == "BilbousaNothingToDeclare" then return p.customs[field] or "" end
	assert(name == case)
	return p.saved[field] or ""
end
function writeScreenPlayData(p, name, field, v) assert(name == case and type(v) == "string") p.saved[field] = v end
function deleteScreenPlayData(p, name, field) assert(name == case) p.saved[field] = nil end
function getHashCode(s) assert(s == key) return s end
function registerScreenPlay(n, active) assert(_G[n] and active) end
function isZoneEnabled(z) return enabled and (z == "hutta" or z == "lok" and lokEnabled or z == "tatooine" and tatooineEnabled) end
function getWorldFloor(x, y, z) assert(isZoneEnabled(z) and x and y) return z == "lok" and 12 or 80 end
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
	local route = {"cloner","registry","medic","probe","drekk","syla","korr","vaak",
		"skye","jora","warrant","tail","breach","cells","varrik","verdict"}
	state = state:gsub("^fight_", "")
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
	assert(k == key and not self.wp[k] and isZoneEnabled(z) and h == 0 and color == 7 and active and notify)
	self.wp[k] = {zone = z, x = x, y = y, text = label .. desc}
	return 1
end
function actor:addBankCredits(value, notify) assert(notify and self.saved.stage:match("^done_")) self.bank = self.bank + value end
function actor:addRadialMenuItem(id, kind, text) assert(kind == 3 and text ~= "") self[id] = text end
function actor:getConversationSession() return self end
function actor:getLastConversationScreen() return self.last end
function giveItem(p, path, quality)
	assert(path == "object/tangible/loot/misc/datadisk_corrupt.iff" and quality == -1 and not p.full)
	if p.fail then return end
	local item = make{}
	table.insert(p.items, item)
	return item
end
function spawnSceneObject(z, path, x, h, y, cell, a)
	assert(isZoneEnabled(z) and cell == 0 and h == getWorldFloor(x, y, z) and type(a) == "number")
	if missing and path:find("terminal") then return end
	local prop = make{zone = z, x = x, y = y, h = h, path = path}
	table.insert(props, prop)
	return prop
end
function spawnMobile(z, t, delay, x, h, y, a, cell)
	assert(isZoneEnabled(z) and delay == 0)
	if t == "bilbousa_list_varrik" then assert(x == -244 and y == 2080) end
	if t == "bilbousa_list_tracker_droid" and y > 2070 then assert(x == -260 and y == 2080) end
	if t:match("^bilbousa_list_") and failMob then
		failMob = failMob - 1
		if failMob == 0 then return end
	end
	local npc = make{zone = z, template = t, x = x, y = y, h = h, cell = cell}
	local spec = assert(templates[t], t)
	if t:match("^bilbousa_list_") then
		assert(spec.pvpBitmask == ATTACKABLE and spec.baseXp == 0 and #spec.lootGroups == 0)
	elseif t:match("^bilbousa_") then
		cast[t:sub(10)] = npc
	end
	return npc
end
CreatureTemplates = {}
function CreatureTemplates:addCreatureTemplate(t, k) templates[k] = t end
dofile(root .. "mobile/townsperson/commoner.lua")
dofile(root .. "mobile/hutta/bilbousa_residents.lua")
function merge() return {} end
dofile(root .. "mobile/hutta/hutta_pirate_captain.lua")
dofile(root .. "mobile/hutta/zirta_the_hutt.lua")
dofile(root .. "mobile/hutta/bilbousa_warrants.lua")
assert(templates.bilbousa_list_tracker_droid.mobType == MOB_DROID)
assert(templates.bilbousa_list_varrik.level > templates.bilbousa_list_rival.level)
assert(templates.zirta_the_hutt.optionsBitmask == CONVERSABLE + AIENABLED + INTERESTING + INVULNERABLE)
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
dofile(root .. "mobile/conversations/hutta/bilbousa_black_list.lua")
dofile(root .. "mobile/conversations/hutta/bilbousa_matter_of_interest.lua")
dofile(root .. "mobile/conversations/hutta/bilbousa_tin_finch.lua")
dofile(root .. "screenplays/conv_handler.lua")
dofile(root .. "screenplays/cities/bilbousa_street_life.lua")
dofile(root .. "screenplays/quests/bilbousa_tin_finch.lua")
dofile(root .. "screenplays/quests/bilbousa_third_bell.lua")
dofile(root .. "screenplays/quests/bilbousa_matter_of_interest.lua")
dofile(root .. "screenplays/quests/bilbousa_nothing_to_declare.lua")
dofile(root .. "screenplays/quests/bilbousa_black_list.lua")
local quest = BilbousaBlackList
quest:start()
assert(#props == 0)
enabled = true
make{id=390000018, building=true}
make{id=390000021, room=true, cell=390000018}
BilbousaStreetLife:start()
assert(cast.gunner and cast.hunter and cast.slicer and cast.seeker)
cast.zirta = make{template="zirta_the_hutt", x=0.2, h=8.9, y=-30.9, cell=390000049}
cast.medic = make{template="hutta_guild_medic", x=21.2, h=4.2, y=-31.5, cell=390000057}
quest:start()
assert(#props == 13 and retry)
missing = false
quest:start()
quest:start()
assert(#props == 18)
local active = 0
for _, o in ipairs(props) do if o.menu then active = active + 1 end end
assert(active == 10)
local function site(name)
	local item = assert(world[readData(case .. ":site:" .. name)])
	assert(item.menu == "BlackListMenu" and item.name)
	return item
end

local function player(saved)
	return make{player=true, learned=true, active=true, customs={}, finch={}, bell={}, interest={}, saved=saved or {}, wp={other=true}, bank=0, items={}}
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
		local link = target:match("^bl_") and not p.last.id:match("^bl_") and target ~= "bl_later" and "bl_open" or target
		for i, option in ipairs(p.last.options) do if option[2] == link then index = i-1 end end
		local expected = target
		if (target == "bl_guild" or target == "bl_sealed" or target == "bl_blackmail" or target == "bl_hunters")
			and (p.full or p.fail) then expected = "bl_full" end
		if target == "bl_accept" and not (lokEnabled and tatooineEnabled) then expected = "bl_closed" end
		show(assert(index, target), expected)
	end
	checkJournal(p)
	return p.last.customDialogText
end
local function use(p, name, id, expected)
	local o = site(name)
	move(p, o)
	assert(p.wp[key].zone == o.zone and p.wp[key].x == o.x and p.wp[key].y == o.y)
	local menu = inherit(actor, {})
	BlackListMenu:fillObjectMenuResponse(o, menu, p)
	assert(menu[id])
	assert(BlackListMenu:handleObjectMenuSelect(o, p, id) == 0 and p.saved.stage == expected)
	checkJournal(p)
end

local convo = conversations.bilbousa_black_list
local function replay(p, role, action)
	return BlackListHandler:runScreenHandlers(convo, p, cast[role], 0, convo:getScreen("bl_" .. action)).id
end
local function squad(p, n)
	local prefix = case .. ":hunt:" .. p.id .. ":"
	assert(readData(prefix .. "count") == n)
	local team = {}
	for i=1,n do
		team[i] = assert(world[readData(prefix .. i)])
		assert(team[i].zone == p.zone and team[i].target == p and team[i].observed)
	end
	return team
end
local function poll(p) quest:checkFight(nil, assert(timers[p.id])) end
local function finish(p, n, expected)
	local team = squad(p, n)
	local before = p.saved.stage
	poll(p)
	assert(p.saved.stage == before)
	for i, npc in ipairs(team) do
		npc.dead = true
		assert(quest:targetDown(npc, p) == 1)
		world[npc.id] = nil
		if i == n then p.down = true end
		poll(p)
		assert(p.saved.stage == before)
	end
	p.down = false
	poll(p)
	assert(p.saved.stage == expected, p.saved.stage)
	squad(p, 0)
	checkJournal(p)
end

local function prepare(p)
	p.learned = false
	say(p, "zirta", "bl_locked")
	p.learned, p.active = true, false
	say(p, "zirta", "bl_locked")
	assert(replay(p, "zirta", "accept") == "bl_locked" and not p.saved.stage)
	p.active = true
	p.cell = 0
	assert(replay(p, "zirta", "accept") == "bl_away")
	lokEnabled = false
	say(p, "zirta", "bl_offer", "bl_bodies", "bl_accept")
	lokEnabled, tatooineEnabled = true, false
	say(p, "zirta", "bl_offer", "bl_bodies", "bl_accept")
	assert(not p.saved.stage)
	tatooineEnabled = true
	say(p, "zirta", "bl_offer", "bl_bodies", "bl_accept")
	assert(p.wp[key].text:match("1/8") and not quest:getCase(p))
	say(p, "zirta", "bl_working", "bl_mark")
	say(p, "slicer", "bl_cloner", "bl_venn", "bl_compare")
	use(p, "registry", 20, "registry")
	p.active = false
	BlackListMenu:handleObjectMenuSelect(site("registry"), p, 21)
	assert(p.saved.stage == "registry")
	p.active = true
	p.x = p.x + 7
	BlackListMenu:handleObjectMenuSelect(site("registry"), p, 21)
	assert(p.saved.stage == "registry")
	use(p, "registry", 21, "medic")
	say(p, "medic", "bl_medic", "bl_informant", "bl_sample")
	use(p, "probe", 22, "drekk")
end

local credits = {guild=12000, sealed=10000, blackmail=15000, hunters=9000}
for _, ending in ipairs({"guild","sealed","blackmail","hunters"}) do
	local p = player()
	local alert = ending == "guild" or ending == "hunters"
	local prior = ending == "sealed" or ending == "hunters"
	local rescue = ending == "blackmail" or ending == "hunters"
	if prior then
		p.finch = {stage="done_guild", witness=alert and "sealed" or "named", black_chit="M-77/6"}
		p.bell = {stage="done_home"}
		p.interest = {stage="done_collect", assignment="kept"}
		p.customs = {stage="done_network", cylinder="M-77"}
	end
	prepare(p)
	use(p, "drekk", alert and 23 or 24, "fight_drekk")
	finish(p, alert and 2 or 1, "syla")
	use(p, "syla", alert and 26 or 25, "fight_syla")
	finish(p, alert and 1 or 2, "korr")
	failMob = 3
	use(p, "korr", 27, "korr")
	squad(p, 0)
	failMob = nil
	use(p, "korr", 27, "fight_korr")
	finish(p, 3, "vaak")
	assert(p.wp[key].zone == "hutta")
	say(p, "seeker", "bl_vaak", "bl_buyer", "bl_receipt")
	local booth = prior and (alert and "trust" or "exposed") or "idle_gunner"
	if prior then
		local reaction = say(p, "gunner", booth, "bl_skye", "bl_order")
		assert(reaction:find(alert and "kept me off" or "Last time"))
	end
	say(p, "gunner", booth, "bl_skye", "bl_order", "bl_copy")
	local warning = alert and "warn" or "quiet"
	say(p, "hunter", prior and "puck" or "idle_hunter", "bl_jora", "bl_kessk", "bl_" .. warning)
	assert(p.saved.warning == warning)
	move(p, site("warrant"))
	if not prior then
		BlackListMenu:handleObjectMenuSelect(site("warrant"), p, 29)
		assert(p.saved.stage == "warrant")
	end
	use(p, "warrant", prior and 29 or 28, "tail")
	assert(p.message:find("Tess"))
	local tail = alert and 31 or (prior and 32 or 30)
	move(p, site("tail"))
	if not alert then BlackListMenu:handleObjectMenuSelect(site("tail"), p, 31) end
	if not prior then BlackListMenu:handleObjectMenuSelect(site("tail"), p, 32) end
	assert(p.saved.stage == "tail")
	use(p, "tail", tail, "fight_tail")
	finish(p, tail == 30 and 2 or 1, "breach")
	use(p, "breach", 33, "fight_breach")
	finish(p, 2, "cells")
	use(p, "cells", rescue and 34 or 35, "varrik")
	use(p, "varrik", 36, "varrik")
	use(p, "varrik", 37, "fight_varrik")
	finish(p, rescue and 2 or 1, "verdict")
	assert(not quest:getCase(p))
	p.journal = nil
	quest:playerLoggedIn(p)
	checkJournal(p)
	assert(say(p, "zirta", "bl_verdict", "bl_read_puck"):find("Tess"))
	if prior then
		assert(say(p, "zirta", "bl_verdict", "bl_read_puck", "bl_decide", "bl_terms_blackmail"):find("signed blank"))
	end
	local function handoff()
		say(p, "zirta", "bl_verdict", "bl_read_puck", "bl_compare_files", "bl_decide", "bl_terms_" .. ending, "bl_" .. ending)
	end
	p.full = true
	handoff()
	p.full, p.fail = false, true
	handoff()
	p.fail = false
	p.active = false
	assert(replay(p,"zirta",ending) == "bl_locked" and not quest:getCase(p) and p.bank == 0 and #p.items == 0)
	p.active = true
	handoff()
	assert(p.bank == credits[ending] and #p.items == 1 and p.items[1].name:find("Tess") and not p.wp[key] and p.wp.other)
	assert(replay(p,"zirta",ending) == "bl_away" and p.bank == credits[ending] and #p.items == 1)
	p.items, p.learned, p.journal = {}, false, nil
	quest:playerLoggedIn(p)
	quest:playerLoggedIn(p)
	checkJournal(p)
	local verdict, warned, pursuit, cells, seal = quest:getCase(p)
	assert(verdict == ending and warned == warning and pursuit == (tail == 30 and "bait" or "reverse"))
	assert(cells == (rescue and "free" or "cut") and seal:find("Seven Suns"))
	local copy = say(p, "zirta", "bl_lead", "bl_record")
	for _, target in ipairs({"Vek Taro", "Rissa", "Skye", "Seli", "Vessa Renn", "Kessk", "Venn", "Jora Tann", "Gorru", "Tess"}) do
		assert(copy:find(target))
	end
	assert(say(p, "zirta", "bl_lead", "bl_result"):find(rescue and "escaped" or "missing"))
	local links = say(p, "zirta", "bl_lead", "bl_links")
	assert((links:find("Five exhibits") ~= nil) == prior)
	assert(#p.items == 0 and p.bank == credits[ending])
end

-- Original Tin Finch options remain available on both shared NPCs.
local p = player()
p.finch.stage = "booth"
say(p, "gunner", "booth", "round")
say(p, "gunner", "booth", "bl_idle")
p.finch.stage = "warrant"
say(p, "hunter", "warrant", "times")
say(p, "hunter", "warrant", "bl_idle")
p.finch.stage = "guild"
say(p, "hunter", "guild", "bl_idle")
say(p, "hunter", "guild", "later")

-- Two identical encounters at one fix must never credit one another.
local a, b = player(), player()
prepare(a)
prepare(b)
a.mounted = true
use(a, "drekk", 23, "drekk")
a.mounted = false
use(a, "drekk", 23, "fight_drekk")
use(b, "drekk", 24, "fight_drekk")
local first, stale = squad(a, 2), timers[a.id]
finish(b, 1, "syla")
poll(a)
assert(a.saved.stage == "fight_drekk")
a.active = false
poll(a)
assert(a.saved.stage == "drekk" and not world[first[1].id] and not world[first[2].id])
a.active = true
for _, reason in ipairs({"dead","range","timeout","missing","logout","restart"}) do
	use(a, "drekk", 23, "fight_drekk")
	quest:checkFight(nil, stale)
	local team = squad(a, 2)
	if reason == "dead" then a.dead = true
	elseif reason == "range" then a.x = a.x + 68
	elseif reason == "timeout" then clock = clock + 601
	elseif reason == "missing" then world[team[2].id] = nil
	elseif reason == "logout" then a.offline = true
	elseif reason == "restart" then
		world[team[1].id], world[team[2].id] = nil, nil
		timers[a.id] = nil
		for k in pairs(data) do if k:find(case .. ":hunt:") or k:find(case .. ":target:") then data[k] = nil end end
	end
	if reason ~= "restart" then poll(a) end
	a.dead, a.offline = false, false
	quest:playerLoggedIn(a)
	assert(a.saved.stage == "drekk" and not world[team[1].id] and not world[team[2].id])
	checkJournal(a)
end
a.saved.warning = "quiet"
say(a, "zirta", "bl_working", "bl_confirm", "bl_withdraw")
assert(not a.wp[key] and not a.saved.warning and not a.journal and b.saved.stage == "syla")
print("PASS The Black List - active mastery, four endings, shared witnesses, three planets, six encounters, retries, isolation, journal and respec")
