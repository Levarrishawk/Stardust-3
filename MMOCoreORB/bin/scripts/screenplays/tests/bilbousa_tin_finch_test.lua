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
local case, key = "BilbousaTinFinch", "quest/bilbousa_tin_finch"
local world, data, cast, templates, props, pages = {}, {}, {}, {}, {}, {}
local enabled, nextId, missing, retry, convo = false, 100, true
local actor = {}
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
	local route = {"teb","paint","booth","warrant","forger","hull","log","safe","compare","decision"}
	local indices = {0,1,2,3,p.saved.witness == "named" and 5 or 4,6,7,8,9,10}
	local complete, active = 0, 0
	for i, name in ipairs(route) do
		local mask = 1 << indices[i]
		if name == state then active = mask break end
		complete = complete | mask
	end
	local done = state:match("^done_(%a+)$")
	if active == 0 then
		local last = ({pirates=11, guild=12, workers=13, hutt=14, self=15})[done or state]
		if done then complete = complete | (1 << last) else active = 1 << last end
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
	assert(path == "object/tangible/loot/misc/datadisk_corrupt.iff" and quality == -1 and not p.full)
	if p.fail then return end
	local item = make{}
	table.insert(p.items, item)
	return item
end
function spawnSceneObject(z, path, x, h, y, cell, a)
	assert(z == "hutta" and cell == 0 and h == 80 and a == math.rad(x == -1137 and 90 or 0))
	if missing and path:find("terminal") then return end
	local prop = make{x = x, y = y, h = h, path = path}
	table.insert(props, prop)
	return prop
end
function spawnMobile(z, t, delay, x, h, y, a, cell)
	assert(z == "hutta" and delay == 0)
	local npc = make{template = t, x = x, y = y, h = h, cell = cell}
	local spec = assert(templates[t], t)
	if spec.conversationTemplate == "bilbousa_tin_finch" then
		local role = t:match("^bilbousa_(.+)$")
		assert(spec.optionsBitmask == INVULNERABLE + CONVERSABLE + ((role == "clerk" or role == "debtor" or role == "scrapper" or role == "gunner") and INTERESTING or 0))
		assert(not cast[role] or cast[role].dead)
		cast[role] = npc
	end
	return npc
end
CreatureTemplates = {}
function CreatureTemplates:addCreatureTemplate(t, k) templates[k] = t end
dofile(root .. "mobile/townsperson/commoner.lua")
dofile(root .. "mobile/hutta/bilbousa_residents.lua")
dofile(root .. "mobile/conversation.lua")
function addConversationTemplate(n, template)
	assert(n == "bilbousa_tin_finch" and template.luaClassHandler == "TinFinchHandler")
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
dofile(root .. "mobile/conversations/hutta/bilbousa_tin_finch.lua")
for _, page in pairs(pages) do
	for _, option in ipairs(page.options) do assert(pages[option[2]], option[2]) end
end
dofile(root .. "screenplays/conv_handler.lua")
dofile(root .. "screenplays/cities/bilbousa_street_life.lua")
dofile(root .. "screenplays/quests/bilbousa_tin_finch.lua")
local quest, dialog = BilbousaTinFinch, TinFinchHandler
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
assert(count == 9)
quest:start()
assert(#props == 2 and retry)
missing = false
quest:start()
quest:start()
assert(#props == 3)
local function site(name)
	local item = assert(world[readData(case .. ":site:" .. name)])
	assert(item.menu == "TinFinchMenu" and item.name)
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
		if target:match("^finish_") and (p.full or p.fail) then expected = "full" end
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
	TinFinchMenu:fillObjectMenuResponse(o, menu, p)
	assert(menu[id])
	assert(TinFinchMenu:handleObjectMenuSelect(o, p, id) == 0 and p.saved.stage == expected)
	checkJournal(p)
end

-- Drive every branch through actual dialogue links, including abandoning an
-- investigation, a fresh character handle and a replacement NPC.
local function investigate(p, named)
	say(p, "clerk", "offer", "missing", "sign")
	assert(p.wp[key].text:match("1/7") and not quest:getCase(p))
	say(p, "rigger", "teb", "deck", "bill")
	assert(p.wp[key].text:match("2/7"))
	say(p, "scrapper", "paint", named and "signal" or "undercoat", "primer")
	assert(p.wp[key].text:match("3/7"))
	say(p, "gunner", "booth", named and "round" or "sun", "keys")
	assert(p.wp[key].text:match("4/7"))
	say(p, "hunter", "warrant", "times", named and "name" or "seal")
	assert(p.saved.witness == (named and "named" or "sealed"))
	say(p, "gunner", named and "exposed" or "trust")
	say(p, "spotter", p.saved.witness, "match")
	assert(p.wp[key].text:match("5/7"))
end

local function recover(p)
	move(p, site("safe"))
	TinFinchMenu:handleObjectMenuSelect(site("safe"), p, 24)
	assert(p.saved.stage == "hull")
	use(p, "hull", 20, "log")
	use(p, "log", 21, "log")
	assert(not p.saved.black_chit)
	use(p, "log", 22, "safe")
	assert(p.saved.black_chit == "M-77/6")
	use(p, "safe", 23, "safe")
	use(p, "safe", 24, "compare")
	assert(p.wp[key].text:match("6/7"))
end

local a, b = player(), player()
say(a, "clerk", "offer", "later")
assert(not a.saved.stage and not a.wp[key])
quest:playerLoggedIn(a)
checkJournal(a)
investigate(a, false)
assert(not b.saved.witness and not b.wp[key])
investigate(b, true)
recover(a)
say(a, "clerk", "working", "confirm", "withdraw")
assert(a.saved.stage == "offer" and not a.saved.witness and not a.saved.black_chit and not a.wp[key])
assert(b.saved.stage == "hull" and b.saved.witness == "named")
checkJournal(b)
investigate(a, true)
checkJournal(a)
move(b, site("hull"))
b.x = b.x + 10
TinFinchMenu:handleObjectMenuSelect(site("hull"), b, 20)
assert(b.saved.stage == "hull")
local old = cast.clerk
old.dead = true
BilbousaStreetLife:start()
old.dead = false
move(b, old)
assert(dialog:getInitialScreen(b, old, convo).id == "away")
assert(cast.clerk ~= old)
for _, field in ipairs({"combat", "down", "dead", "offline"}) do
	b[field] = true
	assert(dialog:getInitialScreen(b, cast.clerk, convo).id == "away")
	b[field] = nil
end
b.cell = 390000021
assert(dialog:getInitialScreen(b, cast.clerk, convo).id == "away")
recover(b)
say(b, "debtor", "compare", "ledger", "file")
assert(not quest:getCase(b))
local targets = {
	pirates={"rigger",3000}, guild={"hunter",3000}, workers={"debtor",3000}, hutt={"oddsman",4000}, self={"fixer",5000}
}
for ending, row in pairs(targets) do
	for _, named in ipairs({true,false}) do
		local p = player()
		investigate(p, named)
		recover(p)
		local saved = p.saved
		p = player(saved)
		quest:playerLoggedIn(p)
		checkJournal(p)
		assert(not p.wp[key] and p.bank == 0)
		say(p, "clerk", "working", "directions")
		assert(p.wp[key].text:match("6/7"))
		say(p, "debtor", "compare", "ledger", "freight", "file")
		assert(p.wp[key].text:match("7/7"))
		say(p, "clerk", "decision", "route_pirates")
		say(p, "clerk", "issued", "reconsider")
		say(p, "clerk", "decision", "route_" .. ending)
		say(p, "clerk", "issued", "directions")
		say(p, row[1], ending, "later")
		local finish = "finish_" .. ending
		local wrong = ending == "pirates" and "finish_guild" or "finish_pirates"
		assert(dialog:runScreenHandlers(convo, p, cast[row[1]], 0, pages[wrong]).id == "away")
		local other = ending == "guild" and cast.spotter or cast.hunter
		move(p, other)
		assert(dialog:runScreenHandlers(convo, p, other, 0, pages[finish]).id == "away")
		p.full = true
		say(p, row[1], ending, finish)
		p.full, p.fail = false, true
		say(p, row[1], ending, finish)
		assert(p.saved.stage == ending and #p.items == 0 and p.bank == 0 and p.wp[key])
		p.fail = false
		say(p, row[1], ending, finish)
		assert(p.saved.stage == "done_" .. ending and not p.wp[key] and p.wp.other)
		assert(dialog:runScreenHandlers(convo, p, cast[row[1]], 0, pages[finish]).id == "away")
		local returns = {pirates="gone", guild="puck", workers="paid", hutt="flowers", self="charged"}
		say(p, row[1], returns[ending])
		assert(#p.items == 1 and p.items[1].name:find("Black credit chit") and p.bank == row[2])
		say(p, "debtor", ending == "workers" and "paid" or ending == "guild" and "held" or "unpaid")
		say(p, "gunner", named and "exposed" or "trust")
		local again = player(p.saved)
		quest:playerLoggedIn(again)
		quest:playerLoggedIn(again)
		checkJournal(again)
		local result, witness, chip = quest:getCase(again)
		assert(result == ending and witness == (named and "named" or "sealed") and chip == "M-77/6")
		local text = say(again, "clerk", "lead", "record")
		assert(text:find("M-77/6",1,true) and text:find(named and "named" or "sealed"))
		assert(#again.items == 0 and again.bank == 0 and not again.wp[key])
	end
end
assert(b.saved.stage == "decision" and not quest:getCase(b))
print("PASS Tin Finch: 7 chapters, 9 contacts, 3 sites, 2 witness decisions x 5 endings, retries, isolation, evidence and payouts, 16 journal rows and login recovery")
