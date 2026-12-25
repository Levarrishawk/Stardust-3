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
local case, key = "BilbousaHouseAlwaysWins", "quest/bilbousa_house_always_wins"
local world, data, cast, templates, props, conversations = {}, {}, {}, {}, {}, {}
local enabled, nextId, missing, retry = false, 100, true
local actor = {}
local timers, gunners, failSpawn = {}, {}, nil
BDG_DIRTY_RACING, ATTACKABLE, AGGRESSIVE, ENEMY, PACK = 158, 16, 32, 64, 128
function actor:isOnline() return not self.offline end
function actor:hasBadge(id) return self.badge == id end
function actor:awardBadge(id)
	assert(id == 158 and not self.badge and (self.saved.heat == "prize" or self.saved.heat == "paid"))
	if not self.badgeFailure then self.badge = id end
end
function actor:setDefender(p) assert(p.mounted and p.car.rider == p) self.target = p end
function actor:executeBehavior() assert(self.target and self.template == "bilbousa_track_gunner") end
function actor:destroyObjectFromWorld() assert(self.template == "bilbousa_track_gunner") world[self.id] = nil end
local clock = 1800000000000
function getTimestampMilli() return clock end
function getTimestamp() return math.floor(clock / 1000) end
function actor:isRidingMount() return self.mounted end
function actor:getParent() return self.car end
function actor:isVehicleObject() return self.rider ~= nil end
function actor:getPositionX() return self.x end
function actor:getPositionY() return self.y end
function actor:playMusicMessage() end
function getTerrainHeight() return 80 end
function actor:hasEffectiveSkill() error("No mastery required") end
BDG_RACING_HUTTA, WAYPOINT_WHITE, WAYPOINTRACETRACK, PARENTCHANGED, ZONESWITCHED = 148, 3, 4, 5, 6
function createObserver(event, play, method, p) assert(not p[event]) p[event] = method end
function dropObserver(event, play, method, p) p[event] = nil end
function readSharedMemory(k)
	if k == "HUTTARACE.day" then return math.floor((getTimestamp() - 79800) / 86400) end
	return 1 -- A full board of unbeatable times.
end

local function make(t)
	nextId = nextId + 1
	t.id = t.id or nextId
	world[t.id] = inherit(actor, t)
	return t
end
function getSceneObject(id) return world[id] end
function deleteData(k) data[k] = nil end
function readData(k) return data[k] or 0 end
function writeData(k, v) data[k] = v end
function readScreenPlayData(p, name, field)
	if name == "HUTTARACE" or name == "HUTTARACE.STATS" then return p[name] and p[name][field] or "" end
	if name == "BilbousaCurtain" then return p.curtain[field] or "" end
	if name == "BilbousaBlackList" then return p.list[field] or "" end
	if name == "BilbousaTinFinch" then return p.finch[field] or "" end
	if name == "BilbousaMatterOfInterest" then return p.interest[field] or "" end
	if name == "BilbousaThirdBell" then return p.bell[field] or "" end
	if name == "BilbousaNothingToDeclare" then return p.customs[field] or "" end
	assert(name == case)
	return p.saved[field] or ""
end
function writeScreenPlayData(p, name, field, v)
	if name == "HUTTARACE" or name == "HUTTARACE.STATS" then
		p[name] = p[name] or {}
		p[name][field] = tostring(v)
		return
	end
	assert(name == case and type(v) == "string")
	p.saved[field] = v
end
function clearScreenPlayData(p, name)
	if name == "HUTTARACE" then p[name] = nil return end
	assert(name == case)
	p.saved = {}
end
function getHashCode(s) assert(s == key) return s end
function registerScreenPlay(n, active) assert(_G[n] and active) end
function isZoneEnabled(z) return enabled and z == "hutta" end
function getWorldFloor(x, y, z) assert(isZoneEnabled(z) and x and y) return 80 end
function createEvent(ms, name, method, p, args)
	if name == "BilbousaStreetLife" then return end
	if method == "watchRoad" then
		assert(ms == 1000 and name == case and not p)
		table.insert(timers, args)
		return
	end
	if method == "expire" and name == "bilbousa_circuit_screenplay" then return end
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
	local route = {"slips","window","tip","driver","bench","mechanic","relay","seal",
		"lap","compare","audit","partner","witness","ledger","decision","settle"}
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
actor.getDistanceTo = actor.getDistanceTo3d
function actor:setCustomObjectName(name) self.name = name end
function actor:setObjectMenuComponent(menu) self.menu = menu end
function actor:setMoodString(mood) self.mood = mood end
function actor:addObjectFlag(flag) self.flag = flag end
function actor:getSlottedObject(slot) if slot == "rider" then return self.rider end assert(slot == "inventory") return self end
function actor:isContainerFullRecursive() return self.full end
function actor:sendSystemMessage(message) assert(#message > 0) self.message = message end
function actor:removeWaypointBySpecialType(k) self.wp[k] = nil end
function actor:removeWaypoint(id) assert(self.marker == id) self.marker = nil end
function actor:addWaypoint(z, label, desc, x, h, y, color, active, notify, k)
	if k == WAYPOINTRACETRACK then self.marker = 1234 return 1234 end
	assert(k == key and not self.wp[k] and isZoneEnabled(z) and h == 0 and color == 7 and active and notify)
	self.wp[k] = {zone = z, x = x, y = y, text = label .. desc}
	return 1
end
function actor:addBankCredits(value, notify) assert(notify and self.saved.stage:match("^done_")) self.bank = self.bank + value end
function actor:addRadialMenuItem(id, kind, text) assert(kind == 3 and text ~= "") self[id] = text end
function actor:getConversationSession() return self end
function actor:getLastConversationScreen() return self.last end
function giveItem(p, path, quality)
	assert(path:match("^object/tangible/wearables/goggles/goggles_s0[34]%.iff$") and quality == -1 and not p.full)
	if p.fail then return end
	local item = make{path=path}
	table.insert(p.items, item)
	return item
end
function spawnSceneObject(z, path, x, h, y, cell, a)
	assert(isZoneEnabled(z) and (cell == 0 and h == 80 or world[cell] and h < 0) and type(a) == "number")
	if missing and path:find("terminal") then return end
	local prop = make{zone = z, cell = cell, x = x, y = y, h = h, path = path}
	table.insert(props, prop)
	return prop
end
function spawnMobile(z, t, delay, x, h, y, a, cell)
	assert(isZoneEnabled(z) and delay == 0)
	if t == "bilbousa_track_gunner" and failSpawn then
		failSpawn = failSpawn - 1
		if failSpawn == 0 then failSpawn = nil return end
	end
	local npc = make{zone = z, template = t, x = x, y = y, h = h, cell = cell}
	assert(templates[t], t)
	if t == "bilbousa_track_gunner" then
		assert(cell == 0 and (x+746)^2 + (y-1645)^2 > 800^2)
		table.insert(gunners, npc)
	end
	if t:match("^bilbousa_") then
		cast[t:sub(10)] = npc
	end
	return npc
end
CreatureTemplates = {}
function CreatureTemplates:addCreatureTemplate(t, k) templates[k] = t end
dofile(root .. "mobile/townsperson/commoner.lua")
dofile(root .. "mobile/hutta/bilbousa_residents.lua")
function merge() return {} end
dofile(root .. "mobile/hutta/hutta_pirate.lua")
dofile(root .. "mobile/hutta/bilbousa_racers.lua")
local gunner = templates.bilbousa_track_gunner
assert(gunner.pvpBitmask == ATTACKABLE and gunner.creatureBitmask == NONE and gunner.socialGroup == "")
assert(gunner.baseXp == 0 and next(gunner.lootGroups) == nil and gunner.primaryWeapon == "ranged_weapons")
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
dofile(root .. "mobile/conversations/hutta/bilbousa_house_always_wins.lua")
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
dofile(root .. "screenplays/quests/bilbousa_house_always_wins.lua")
local quest = BilbousaHouseAlwaysWins
package.loaded["managers.object.object_manager"] = Object
package.loaded["screenplays.racetracks.racetrackengine"] = dofile(root .. "screenplays/racetracks/racetrackengine.lua")
package.loaded["screenplays.racetracks.mounted_circuit"] = dofile(root .. "screenplays/racetracks/mounted_circuit.lua")
dofile(root .. "screenplays/racetracks/bilbousa_circuit.lua")
local circuit = bilbousa_circuit_screenplay
local droid = make{x=380, y=627, h=83}
writeData("HUTTARACE.droid", droid.id)
local gates = {}
for i, at in ipairs(circuit.trackConfig.waypoints) do gates[i] = make{x=at.x, y=at.y, h=80} end
quest:start()
assert(#props == 0)
enabled = true
for b, cell in pairs({[390000018]=390000021, [390000074]=390000080}) do
	make{id=b, building=true}
	make{id=cell, room=true, cell=b}
end
BilbousaStreetLife:start()
assert(cast.gunner and cast.scrapper and cast.oddsman and cast.morru)
quest:start()
assert(retry and cast.niri)
local pilot = cast.niri
missing = false
quest:start()
quest:start()
assert(#props == 4 and cast.niri == pilot and pilot.flag == AI_STATIC)
for _, who in ipairs({"bookie", "shill", "niri"}) do
	local spec = templates[cast[who].template]
	assert(spec.optionsBitmask & CONVERSABLE ~= 0 and spec.conversationTemplate == "bilbousa_house_always_wins")
end
local function site(name)
	local item = assert(world[readData(case .. ":site:" .. name)])
	assert(item.menu == "BilbousaHouseMenu" and item.name)
	return item
end
local function player(state)
	return make{player=true, saved={stage=state}, wp={other=true}, bank=0, items={},
		finch={}, bell={}, interest={}, customs={}, list={}, curtain={}, ["HUTTARACE.STATS"]={PersonalRecordTime="1"}}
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
		local link = target:match("^hw_") and not p.last.id:match("^hw_") and target ~= "hw_later" and "hw_open" or target
		if target == "hc_book" then link = "hc_open" end
		for i, option in ipairs(p.last.options) do if option[2] == link then index = i-1 end end
		local expected = target
		if (p.full or p.fail) and (target:match("^hw_close_") or target == "hw_collect") then expected = "hw_full" end
		if (target == "hw_enter" or target == "hw_pause" or target == "hw_resume") and p.HUTTARACE then expected = "hw_busy" end
		show(assert(index, target), expected)
	end
	checkJournal(p)
	return p.last.customDialogText
end
local function use(p, name, id, expected)
	local o = site(name)
	move(p, o)
	local menu = inherit(actor, {})
	BilbousaHouseMenu:fillObjectMenuResponse(o, menu, p)
	assert(menu[id], name .. " selection " .. id)
	assert(BilbousaHouseMenu:handleObjectMenuSelect(o, p, id) == 0 and p.saved.stage == expected)
	checkJournal(p)
end
local function replay(p, role, action)
	local c = conversations[templates[cast[role].template].conversationTemplate]
	return HouseWinsHandler:runScreenHandlers(c, p, cast[role], 0, c:getScreen("hw_" .. action)).id
end

local raceTemplate = {getScreen=function(_, action) return inherit(ConvoScreen, {id=action}) end}
local function begin(p)
	move(p, droid)
	clock = clock + 100
	p.car, p.mounted = make{rider=p}, true
	local h = bilbousa_circuit_convo_handler
	assert(h:runScreenHandlers(raceTemplate, p, droid, 0, raceTemplate:getScreen("ready")).id == "ready")
	assert(p.HUTTARACE.waypoint == "1" and p.marker)
end
local function gate(p, i, ms)
	clock = clock + (ms or 60000)
	move(p, gates[i])
	move(p.car, gates[i])
	assert(circuit:enteredWaypoint(gates[i], p) == 0)
end
local function lap(p, ms)
	begin(p)
	for i = 1, 5 do gate(p, i, ms) end
	assert(not p.marker and not p.HUTTARACE and p["HUTTARACE.STATS"].PersonalRecordTime == "1")
	p.mounted = nil
	checkJournal(p)
end
-- A normal lap neither starts the case nor pre-qualifies a driver.
local p, q = player(), player()
lap(p)
assert(not next(p.saved))
say(p, "bookie", "hw_offer", "hw_pitch", "hw_accept")
move(p, cast.shill)
p.x = p.x + 8
assert(replay(p, "shill", "copy") == "hw_away")
move(p, cast.shill)
p.combat = true
assert(replay(p, "shill", "copy") == "hw_away" and p.saved.stage == "slips")
p.combat = nil
say(p, "bookie", "hw_working", "hw_mark")
assert(p.wp[key] and p.wp.other)
begin(p)
say(p, "bookie", "hw_working", "hw_quit", "hw_abort")
assert(not p.wp[key] and p.wp.other and not p.journal and not next(p.saved) and p.HUTTARACE)
circuit:endSession(p)
p.mounted = nil

local function prepare(r, ticket, wire)
	say(r, "bookie", "hw_offer", "hw_pitch", "hw_accept")
	say(r, "shill", "hw_slips", "hw_" .. ticket)
	say(r, "oddsman", "idle_oddsman", "hw_window", "hw_punch")
	say(r, "shill", "hw_tip", "hw_find")
	say(r, "niri", "hw_driver", "hw_crash")
	local wrong = site("relay")
	move(r, wrong)
	BilbousaHouseMenu:handleObjectMenuSelect(wrong, r, 100)
	assert(r.saved.stage == "bench")
	use(r, "bench", 100, "mechanic")
	say(r, "scrapper", "idle_scrapper", "hw_mechanic", "hw_cut")
	use(r, "relay", 100, "seal")
	begin(r)
	use(r, "relay", wire, "seal")
	assert(not r.saved.armed)
	circuit:endSession(r)
	r.mounted = nil
	writeData("HUTTARACE.droid", 0)
	use(r, "relay", wire, "seal")
	writeData("HUTTARACE.droid", droid.id)
	use(r, "relay", wire, "lap")
	assert(r.wp[key].x == 380 and r.wp[key].y == 627)
end
prepare(p, "copy", 101)
prepare(q, "clean", 100)
begin(p)
gate(p, 3)
gate(p, 5)
assert(not tonumber(p.saved.split) and p.saved.stage == "lap")
for i = 1, 3 do gate(p, i) end
assert(tonumber(p.saved.split) == 300000 and not tonumber(q.saved.split))
p.car = make{rider=p}
gate(p, 4)
assert(not p.marker and p.saved.stage == "lap")
begin(p)
gate(p, 1, 3600000)
assert(not p.HUTTARACE and p.saved.stage == "lap")
begin(p)
for i = 1, 3 do gate(p, i) end
circuit:endSession(p)
p.journal = nil
quest:playerLoggedIn(p)
checkJournal(p)
assert(p.saved.stage == "lap" and not p.HUTTARACE)
lap(q)
assert(q.saved.stage == "compare" and p.saved.stage == "lap")
lap(p, 58000)
assert(p.saved.stage == "compare" and p.saved.time == "290000" and p.wp[key].x == 354)
-- The post-race comparison must remain tied to the evidence lap.
lap(p)
assert(p.saved.time == "290000" and p.saved.split == "174000")
local function settle(r, claim, ending, price)
	use(r, "compare", 100, "audit")
	say(r, "oddsman", "idle_oddsman", "hw_audit", "hw_owner")
	say(r, "morru", "hc_locked", "hw_partner", "hw_release")
	say(r, "niri", "hw_witness", "hw_" .. claim)
	use(r, "ledger", 100, "decision")
	say(r, "bookie", "hw_decision", "hw_terms_join", "hw_decision")
	local quote = say(r, "bookie", "hw_decision", "hw_terms_" .. ending)
	assert(quote:find(tostring(price)))
	assert(replay(r, "bookie", ending == "own" and "close_join" or "close_own") == "hw_away")
	r.full = true
	say(r, "bookie", "hw_terms_" .. ending, "hw_close_" .. ending)
	r.full, r.fail = false, true
	say(r, "bookie", "hw_terms_" .. ending, "hw_close_" .. ending)
	assert(r.bank == 0 and #r.items == 0 and r.saved.stage == "settle")
	r.fail = false
	say(r, "bookie", "hw_terms_" .. ending, "hw_close_" .. ending)
	assert(replay(r, "bookie", "close_" .. ending) == "hw_away")
	assert(#r.items == 1 and r.items[1].path:match("s04") and r.bank == price and not r.wp[key] and r.wp.other)
	local result, ticket, wire, release, elapsed = quest:getCase(r)
	assert(result == ending and ticket == r.saved.ticket and wire == r.saved.wire and release == claim and elapsed == tonumber(r.saved.time))
	assert(say(r, "niri", "hw_after"):find(claim == "signed" and "seat" or "Blue Three"))
	r.journal = nil
	quest:playerLoggedIn(r)
	checkJournal(r)
	assert(not r.finch.stage and not r.curtain.stage)
end
settle(p, "signed", "own", 12000)
settle(q, "hidden", "expose", 9000)
local a = player()
prepare(a, "clean", 101)
lap(a)
settle(a, "signed", "join", 13000)
-- All five prior settlements change Morru's greeting without becoming a gate.
for ending, line in pairs({guild="detention", free="cooperative", thieves="captains", cartel="hand", eighth="Seven Suns"}) do
	local r = player("partner")
	r.curtain.stage = "done_" .. ending
	r.finch.stage, r.bell.stage, r.interest.stage = "done_workers", "done_home", "done_burn"
	r.list.stage, r.customs.stage = "done_hunters", "done_independent"
	quest:playerLoggedIn(r)
	assert(say(r, "morru", "hc_after", "hw_partner"):find(line))
end
-- In the other direction each result changes the bookmaker in the finale.
for ending, line in pairs({own="boss", expose="refunded", join="cut"}) do
	local playerCase = player("done_" .. ending)
	playerCase.curtain.stage = "book"
	playerCase.finch.stage, playerCase.bell.stage, playerCase.interest.stage = "done_workers", "done_home", "done_burn"
	playerCase.list.stage, playerCase.customs.stage = "done_hunters", "done_independent"
	quest:playerLoggedIn(playerCase)
	assert(say(playerCase, "oddsman", "idle_oddsman", "hc_book"):find(line))
	assert(playerCase.curtain.stage == "book")
end
local r = player("partner")
r.finch.stage = "done_hutt"
quest:playerLoggedIn(r)
assert(say(r, "morru", "hc_locked", "hw_partner"):find("two books"))
-- Check both shared subjects while a competing story is on the same contact.
r.saved.stage = "window"
quest:playerLoggedIn(r)
say(r, "oddsman", "flowers", "hw_window", "hw_punch")
r.finch.stage, r.saved.stage = "paint", "mechanic"
quest:playerLoggedIn(r)
say(r, "scrapper", "paint", "hw_mechanic", "hw_cut")
assert(r.finch.stage == "paint")

-- Ordinary runs, evidence laps and the baseline heat are safe.
assert(#gunners == 0 and not p.badge and not q.badge)
local roll = 3
local random = math.random
math.random = function(sides) assert(sides == 3) return roll end
-- Entering and resetting during another race cannot repurpose it.
begin(p)
say(p, "bookie", "hw_series", "hw_enter")
assert(not p.saved.heat)
circuit:endSession(p)
say(p, "bookie", "hw_series", "hw_enter")
lap(p)
assert(p.saved.heat == "stretch" and p.saved.targetLeg == "120000")
say(p, "bookie", "hw_heating", "hw_reset", "hw_enter")
assert(p.saved.heat == "pace")
lap(p)
assert(#gunners == 0)
say(p, "bookie", "hw_heating", "hw_pause")
lap(p)
assert(p.saved.paused == "yes" and p.saved.heat == "stretch" and #gunners == 0)
say(p, "bookie", "hw_resting", "hw_resume")
assert(p.saved.paused == "no")
lap(p, 61000)
assert(#gunners == 2 and not world[gunners[1].id] and not world[gunners[2].id])
assert(p.saved.heat == "stretch" and not q.saved.heat)
lap(p)
assert(p.saved.heat == "final")
lap(p, 61000)
assert(p.saved.heat == "final" and not p.badge and #gunners == 2)
roll = 1
lap(p, 59000)
assert(p.saved.heat == "prize" and p.badge == 158 and #gunners == 4)
assert(gunners[3].x == -25 and not world[gunners[3].id] and not world[gunners[4].id])
p.full = true
say(p, "bookie", "hw_prize", "hw_collect")
assert(#p.items == 1 and p.saved.heat == "prize")
p.full = false
say(p, "bookie", "hw_prize", "hw_collect")
assert(replay(p, "bookie", "collect") == "hw_away" and replay(p, "bookie", "enter") == "hw_away")
assert(p.saved.heat == "paid" and #p.items == 2 and p.items[2].path:match("s03") and p.bank == 12000)
assert(p.saved.time == "290000" and p.saved.evidenceSplit == "174000")
-- Simultaneous drivers have separate attackers. Losing a shooter, leaving
-- the vehicle or reconnecting can never recycle an older wave's callback.
local function racer(ending, heat)
	local driver = player("done_" .. ending)
	driver.saved.heat = heat or "stretch"
	driver.saved.targetLap, driver.saved.targetLeg = "300000", "120000"
	driver.saved.armed = tostring(clock)
	quest:playerLoggedIn(driver)
	return driver
end
local function firstTurn(driver)
	local n = #gunners
	begin(driver)
	gate(driver, 4, 100)
	assert(#gunners == n)
	gate(driver, 1, 500)
	assert(#gunners == n+2 and gunners[n+1].target == driver and gunners[n+2].target == driver)
	return timers[#timers], gunners[n+1], gunners[n+2]
end
local one, two = racer("expose"), racer("join")
local old, a1, a2 = firstTurn(one)
local other, b1, b2 = firstTurn(two)
assert(one.message:find("dealers") and two.message:find("share"))
quest:watchRoad(nil, old)
assert(timers[#timers] == old and world[a1.id] and world[a2.id])
one.mounted = false
circuit:leftVehicle(one, nil)
quest:watchRoad(nil, old)
assert(not world[a1.id] and not world[a2.id] and world[b1.id] and world[b2.id])
assert(one.saved.heat == "stretch" and not one.badge)
two.car.x = two.car.x + 200
quest:watchRoad(nil, other)
assert(not world[b1.id] and not world[b2.id])
circuit:endSession(two)
-- A quick restart cannot cause another wave, even with a winning roll.
local count = #gunners
begin(one)
for i=1,4 do gate(one, i, 1000) end
assert(#gunners == count)
circuit:endSession(one)
clock = clock + 90000
begin(one)
for i=1,4 do gate(one, i, 1000) end
assert(#gunners == count+2)
local later = timers[#timers]
quest:watchRoad(nil, old)
assert(world[gunners[count+1].id] and world[gunners[count+2].id])
clock = clock + 12000
quest:watchRoad(nil, later)
assert(not world[gunners[count+1].id] and not world[gunners[count+2].id])
circuit:endSession(one)
for _, reason in ipairs({"dead", "down", "offline", "zone", "cancel", "changed"}) do
	local driver = racer("own")
	local tick, a, b = firstTurn(driver)
	if reason == "cancel" then circuit:endSession(driver)
	elseif reason == "zone" then driver.zone = "lok"
	elseif reason == "changed" then driver.car = make{rider=driver}
	else driver[reason] = true end
	quest:watchRoad(nil, tick)
	assert(not world[a.id] and not world[b.id] and not driver.badge)
	circuit:endSession(driver)
end
local driver = racer("own")
begin(driver)
failSpawn, roll = 2, 3
gate(driver, 1)
assert(not driver.saved.lastRaid and not world[gunners[#gunners].id])
for i=2,5 do gate(driver, i) end
assert(driver.saved.heat == "final" and not driver.badge)
-- A full length race cannot draw both waves even if the cooldown expires.
local once = racer("own")
count, roll = #gunners, 1
lap(once)
assert(#gunners == count+2 and once.saved.heat == "final")
-- A missing map, a failed grant and old paid saves all recover without
-- making drivers repeat the series or handing out extra goggles or credits.
BDG_DIRTY_RACING = nil
lap(driver)
assert(driver.saved.heat == "prize" and not driver.badge)
BDG_DIRTY_RACING = 158
driver.badgeFailure = true
quest:playerLoggedIn(driver)
assert(not driver.badge)
driver.badgeFailure = false
say(driver, "bookie", "hw_prize", "hw_later")
assert(driver.badge == 158 and #driver.items == 0 and driver.bank == 0)
local legacy = racer("join", "paid")
quest:playerLoggedIn(legacy)
say(legacy, "bookie", "hw_after")
assert(legacy.badge == 158 and #legacy.items == 0 and legacy.bank == 0)
local invalid = player("lap")
invalid.saved.heat = "paid"
quest:playerLoggedIn(invalid)
assert(not invalid.badge)
math.random = random
print("PASS Dirty Racing - ambush scope, vehicle, cooldown, cleanup, isolation, opt-out, badge and recovery.")
print("PASS The House Always Wins - shared dialogue, 16 objectives, validated laps, 3 endings, 5 callbacks, 3 heats and one-time rewards.")
