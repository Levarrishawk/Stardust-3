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
local case, key = "BilbousaPriceOfSpice", "quest/bilbousa_the_price_of_spice"
local world, data, cast, templates, props, conversations = {}, {}, {}, {}, {}, {}
local enabled, nextId, missing, retry = false, 100, true
local actor = {}
PACK, AGGRESSIVE, ENEMY, MOB_NPC, MOB_CARNIVORE, STALKER, CARNIVORE = 32, 8, 16, 32, 64, 128, 1
function actor:hasEffectiveSkill(skill) return self.master and skill == "combat_smuggler_master" end
function actor:isGrouped() return self.group ~= nil end
function actor:getGroupSize() return #self.group end
function actor:getGroupMember(i) return assert(self.group[i+1]) end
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
	if name == "BilbousaStreetLife" then return end
	if method == "checkBattle" then
		assert(name == case and ms == 3000 and not p)
		timers[tonumber(args:match("%d+$"))] = args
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
	local route = {"tea","seals","toll","wreck","water","intake","pump","witness","sump","guard","cargo","cut"}
	local j = assert(p.journal, state)
	if state:match("^done_") then
		local n = ({done_fleet=12, done_cartel=13, done_burn=14, done_compact=15})[state]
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
	assert(isZoneEnabled(z) and (cell == 0 and h == 80 or world[cell] and h < 0) and type(a) == "number")
	if missing and path:find("terminal") then return end
	local prop = make{zone = z, cell = cell, x = x, y = y, h = h, path = path}
	table.insert(props, prop)
	return prop
end
function spawnMobile(z, t, delay, x, h, y, a, cell)
	assert(isZoneEnabled(z) and delay == 0)
	if t:match("^bilbousa_spice_") and t ~= "bilbousa_spice_vendor" and t ~= "bilbousa_spice_witness" and failMob then
		failMob = failMob - 1
		if failMob == 0 then return end
	end
	local npc = make{zone = z, template = t, x = x, y = y, h = h, cell = cell}
	local spec = assert(templates[t], t)
	if t:match("^bilbousa_spice_") and t ~= "bilbousa_spice_vendor" and t ~= "bilbousa_spice_witness" then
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
dofile(root .. "mobile/hutta/hutta_marsh_spider.lua")
dofile(root .. "mobile/hutta/bilbousa_the_price_of_spice.lua")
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
dofile(root .. "mobile/conversations/hutta/bilbousa_city_stories.lua")
dofile(root .. "mobile/conversations/hutta/bilbousa_the_price_of_spice.lua")
dofile(root .. "mobile/conversations/hutta/bilbousa_black_list.lua")
dofile(root .. "mobile/conversations/hutta/bilbousa_matter_of_interest.lua")
dofile(root .. "mobile/conversations/hutta/bilbousa_hutt_behind_the_curtain.lua")
dofile(root .. "mobile/conversations/hutta/bilbousa_tin_finch.lua")
dofile(root .. "screenplays/conv_handler.lua")
dofile(root .. "screenplays/cities/bilbousa_street_life.lua")
dofile(root .. "screenplays/quests/bilbousa_tin_finch.lua")
dofile(root .. "screenplays/quests/bilbousa_third_bell.lua")
dofile(root .. "screenplays/quests/bilbousa_matter_of_interest.lua")
dofile(root .. "screenplays/quests/bilbousa_nothing_to_declare.lua")
dofile(root .. "screenplays/quests/bilbousa_black_list.lua")
dofile(root .. "screenplays/quests/bilbousa_hutt_behind_the_curtain.lua")
dofile(root .. "screenplays/quests/bilbousa_city_stories.lua")
dofile(root .. "screenplays/quests/bilbousa_the_price_of_spice.lua")
local quest, menu = BilbousaPriceOfSpice, BilbousaSpiceMenu
quest:start()
assert(#props == 0)
enabled = true
for b, cell in pairs({[390000018]=390000021, [390000074]=390000080}) do
	make{id=b, building=true}
	make{id=cell, room=true, cell=b}
end
BilbousaStreetLife:start()
assert(cast.courier and cast.clerk and templates[cast.courier.template].optionsBitmask & INTERESTING ~= 0)
quest:start()
assert(retry and not cast.spice_witness)
local mine = 390000449
make{id=mine,building=true}
for _, i in ipairs({4,6,10,14,15}) do make{id=mine+i,room=true,cell=mine} end
missing = false
quest:start()
local vendor = cast.spice_vendor
quest:start()
assert(#props == 11 and cast.spice_witness.cell == mine+10 and cast.spice_witness.flag == AI_STATIC and cast.spice_vendor == vendor)
local function site(name)
	local o = assert(world[readData(case .. ":site:" .. name)])
	assert(o.menu == "BilbousaSpiceMenu" and o.name)
	return o
end
local function player(state)
	local p = make{player=true, saved={stage=state}, wp={other=true}, bank=0, history={}}
	quest:playerLoggedIn(p)
	return p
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
		local link = target
		if target == "bs_clerk" or target == "offer" then link = p.last.id == "bs_clerk" and "bs_resume" or "sp_other" end
		for i, option in ipairs(p.last.options) do if option[2] == link then index = i-1 end end
		show(assert(index, target), target)
	end
	checkJournal(p)
	return p.last.customDialogText
end
local function use(p, name, id, expected)
	local o = site(name)
	move(p, o)
	local menu = inherit(actor, {})
	BilbousaSpiceMenu:fillObjectMenuResponse(o, menu, p)
	assert(menu[id], name .. " selection " .. id)
	assert(BilbousaSpiceMenu:handleObjectMenuSelect(o, p, id) == 0 and p.saved.stage == expected)
	checkJournal(p)
end

local function replay(p, role, action)
	local c = conversations[templates[cast[role].template].conversationTemplate]
	return _G[c.luaClassHandler]:runScreenHandlers(c, p, cast[role], 0, c:getScreen("sp_" .. action)).id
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
-- Existing clerk topics remain accessible. The runner's scene is
-- personal, and vice versa. No inactive permit or borrowed pass can advance it.
local first = player()
say(first, "courier", "sp_offer", "sp_accept")
say(first, "spice_vendor", "sp_tea", "sp_ticket")
deny(first, "seals", 21)
deny(first, "seals", 22)
use(first, "seals", 20, "toll")
say(first, "clerk", "sp_toll", "offer", "later")
first.history.BilbousaBerth = {stage="clerk"}
say(first, "clerk", "sp_toll", "bs_clerk", "offer", "later")
assert(first.saved.stage == "toll" and first.history.BilbousaBerth.stage == "clerk")
assert(replay(first, "clerk", "escrow") == "sp_away")
say(first, "clerk", "sp_toll", "sp_private")
say(first, "clerk", "bs_clerk")
assert(first.wp[key].x == 1382 and first.wp[key].y == 4206)
say(first, "courier", "sp_working", "sp_mark")
say(first, "courier", "sp_working", "sp_manage", "sp_withdraw")
assert(not first.wp[key] and not first.journal and not first.saved.permit and first.wp.other)
local skilled = player("seals")
skilled.master = true
use(skilled, "seals", 22, "toll")
skilled.master = false
say(skilled, "clerk", "sp_bond", "sp_escrow")
local changed = player("seals")
changed.master = true
move(changed, site("seals"))
local preview = inherit(actor, {})
menu:fillObjectMenuResponse(site("seals"), preview, changed)
assert(preview[22])
changed.master = false
menu:handleObjectMenuSelect(site("seals"), changed, 22)
assert(changed.saved.stage == "seals" and not changed.saved.seal)
local missed = player("guard")
deny(missed, "guard", 37)
missed.master = true
use(missed, "guard", 37, "cargo")
local loc = player("intake")
deny(loc, "intake", 28)
move(loc, site("intake"))
for _, field in ipairs({"combat","dead","down","offline"}) do
	loc[field] = true
	menu:handleObjectMenuSelect(site("intake"), loc, 27)
	loc[field] = nil
	assert(loc.saved.stage == "intake")
end
loc.cell = mine + 5
menu:handleObjectMenuSelect(site("intake"), loc, 27)
assert(loc.saved.stage == "intake")

-- Play all non-combat paths. Include no prior cases, every distribution
-- deal, all five Seven Suns outcomes and a respec after the seal was issued.
local paths = 0
for _, deal in ipairs({"none","network","independent","cartel"}) do
	for _, city in ipairs({"none","free","thieves","guild","cartel","eighth"}) do
		for _, permit in ipairs({"public","private","escrow"}) do
			for _, pump in ipairs({"alarm","pressure"}) do
				local joint = permit ~= "private" and pump == "alarm"
				for ending, amount in pairs({fleet=7200,cartel=9200,burn=5800,compact=8400}) do
					if (permit ~= "escrow" or deal ~= "none") and (joint or ending ~= "compact") then
						local p = player()
						if deal ~= "none" then p.history.BilbousaNothingToDeclare = {stage="done_" .. deal, rell="cover"} end
						if city ~= "none" then
							p.history.BilbousaCurtain = {stage="done_" .. city, archive="shutdown", port="saved"}
						end
						local intro = say(p, "courier", "sp_offer")
						if deal ~= "none" then
							assert(intro:find(({network="Vessa",independent="codes",cartel="Hutts"})[deal]))
						end
						say(p, "courier", "sp_offer", "sp_accept")
						if deal ~= "none" then assert(say(p, "spice_vendor", "sp_tea"):find("Rell")) end
						say(p, "spice_vendor", "sp_tea", "sp_ticket")
						use(p, "seals", deal == "none" and 20 or 21, "toll")
						say(p, "clerk", deal == "none" and "sp_toll" or "sp_bond", "sp_" .. permit)
						use(p, "wreck", 23, "water")
						use(p, "water", 24, "water")
						use(p, "water", 25, "intake")
						assert(p.wp[key].x == 1519 and p.wp[key].y == 4285)
						use(p, "intake", 26, "intake")
						use(p, "intake", city == "none" and 27 or 28, "pump")
						assert(p.saved.entry == (city == "none" and "manual" or city))
						use(p, "pump", pump == "alarm" and 29 or 30, "witness")
						if city ~= "none" then assert(say(p, "spice_witness", "sp_witness"):find("Rissa")) end
						say(p, "spice_witness", "sp_witness", "sp_engine")
						deny(p, "sump", pump == "alarm" and 32 or 33)
						use(p, "sump", pump == "alarm" and 33 or 32, "guard")
						use(p, "guard", 35, "guard")
						use(p, "guard", 36, "cargo")
						use(p, "cargo", 38, "cut")
						p.journal = nil
						quest:playerLoggedIn(p)
						checkJournal(p)
						local page = joint and "sp_deed" or "sp_cut"
						local bonus = (permit == "escrow" and 300 or 0) + (city ~= "none" and 500 or 0)
						local offer = say(p, "courier", page)
						assert(bonus == 0 and not offer:find(" Add ") or bonus > 0 and offer:find(tostring(bonus)))
						if not joint then assert(replay(p, "courier", "compact") == "sp_away") end
						p.x = p.x + 9
						assert(replay(p, "courier", ending) == "sp_away" and p.bank == 0)
						say(p, "courier", page, "sp_" .. ending)
						assert(replay(p, "courier", ending) == "sp_away")
						assert(replay(p, "courier", "withdraw") == "sp_away")
						p.journal = nil
						quest:playerLoggedIn(p)
						quest:playerLoggedIn(p)
						say(p, "courier", "sp_after", "sp_salvage")
						local verdict, seal, license, water = quest:getCase(p)
						assert(verdict == ending and seal == (deal == "none" and "freight" or deal))
						assert(license == permit and water == pump and p.bank == amount+bonus and p.wp.other)
						paths = paths+1
					end
				end
			end
		end
	end
end
assert(paths == 438, paths)

-- Exercise the real destruction observer, generation keys and timeout.
local function ticket(p) return readData(case .. ":fight:" .. p.id) end
local function win(p, count)
	local token = ticket(p)
	local k = case .. ":battle:" .. token .. ":"
	assert(token ~= 0 and readData(k .. "size") == count)
	local args = assert(timers[token])
	for i = 1, count do
		local mob = assert(world[readData(k .. "mob" .. i)])
		assert(mob.observed and mob.target and mob.cell == p.cell)
		mob.dead = true
		assert(quest:targetDown(mob, p) == 1)
		quest:checkBattle(nil, args)
		if i < count then assert(ticket(p) == token) end
	end
	assert(ticket(p) == 0)
	quest:checkBattle(nil, args)
	checkJournal(p)
end
local absent = player("sump")
use(absent, "sump", 31, "sump")
local abandoned = ticket(absent)
absent.offline = true
quest:checkBattle(nil, timers[abandoned])
assert(ticket(absent) == 0 and not world[abandoned] and absent.saved.stage == "sump")
local lead, ally, lost, stranger = player("sump"), player("sump"), player("sump"), player("guard")
lead.group = {lead, ally, lost, stranger}
for _, p in ipairs(lead.group) do move(p, site("sump")) end
failMob = 2
use(lead, "sump", 31, "sump")
assert(ticket(lead) == 0)
for _, o in pairs(world) do assert(not o.observed) end
use(lead, "sump", 31, "sump")
assert(ticket(lead) == ticket(ally) and ticket(lead) == ticket(lost) and ticket(stranger) == 0)
deny(ally, "sump", 33)
lost.cell = 0
win(lead, 3)
assert(lead.saved.stage == "guard" and ally.saved.stage == "guard" and lost.saved.stage == "sump" and ticket(lost) == 0)
move(ally, site("guard"))
use(lead, "guard", 34, "guard")
local old = ticket(lead)
clock = clock + 601
quest:checkBattle(nil, timers[old])
assert(ticket(lead) == 0 and ticket(ally) == 0 and not world[old])
use(lead, "guard", 34, "guard")
quest:checkBattle(nil, timers[old])
win(lead, 2)
assert(ally.saved.stage == "cargo" and lead.saved.stage == "cargo")
use(lead, "cargo", 38, "cut")
say(lead, "courier", "sp_cut", "sp_burn")
use(ally, "cargo", 38, "cut")
say(ally, "courier", "sp_cut", "sp_cartel")
lead.group = {lead,ally,lost}
move(lost, site("sump"))
use(lead, "sump", 50, "done_burn")
use(ally, "sump", 50, "done_cartel")
use(lead, "sump", 52, "done_burn")
assert(ticket(lost) == 0)
win(lead, 3)
assert(lead.saved.run == "guard" and ally.saved.run == "guard")
quest:playerLoggedIn(lead)
assert(say(lead, "courier", "sp_after", "sp_salvage"):find("bonded store"))
move(ally, site("guard"))
use(lead, "guard", 52, "done_burn")
win(lead, 3)
assert(lead.bank == 8200 and ally.bank == 11600 and lead.saved.run == "" and lost.bank == 0)
assert(say(lead, "courier", "sp_after", "sp_salvage"):find("unloading"))
deny(lead, "sump", 50)
use(lead, "sump", 51, "done_burn")
clock = clock + 3600
use(lead, "sump", 50, "done_burn")
assert(lead.bank == 8200 and lead.saved.run == "sump")
print("PASS The Price of Spice - " .. paths .. " routes, mastery, clerk topics, journal recovery, two fights, timeouts and veteran salvage.")
