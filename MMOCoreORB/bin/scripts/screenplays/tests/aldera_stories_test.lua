-- Run from the repository root with Lua 5.3. Loads the production conversation,
-- civilian cast, quest scripts and journal helper against a small fake world.
local root = "MMOCoreORB/bin/scripts/"
package.path = root .. "?.lua;" .. package.path
local function inherit(self, fields) return setmetatable(fields, {__index = self}) end
Object, Creature, ScreenPlay = {new = inherit}, {new = inherit}, {new = inherit}
local function identity(x) return x end
CreatureObject, SceneObject, AiAgent, PlayerObject = identity, identity, identity, identity
LuaConversationTemplate, LuaConversationScreen, LuaConversationSession, LuaObjectMenuResponse = identity, identity, identity, identity
NONE, AIENABLED, INVULNERABLE, CONVERSABLE, INTERESTING, ATTACKABLE, AGGRESSIVE, ENEMY = 0, 1, 2, 4, 8, 16, 32, 64
AI_STATIC, AI_STATIONARY, AI_NOAIAGGRO, AI_ESCORT, AI_FOLLOW, AI_FOLLOWING = 1, 2, 3, 4, 5, 6
WAYPOINT_YELLOW, OBJECTDESTRUCTION = 7, 8
local world, data, events, templates, cast = {}, {}, {}, {}, {}
local enabled, nextID, screens, failTiger, failReward = false, 100, {}, false, false
local obj = {}
local function make(t)
	nextID = nextID + 1
	t.id = t.id or nextID
	world[t.id] = setmetatable(t, {__index = obj})
	return t
end
function getSceneObject(id) return world[id] end
function readData(k) return data[k] or 0 end
function writeData(k, v) data[k] = v end
function deleteData(k) data[k] = nil end
function readScreenPlayData(p, name, k) assert(name == "AlderaStories") return p.saved[k] or "" end
function writeScreenPlayData(p, name, k, v) assert(name == "AlderaStories") p.saved[k] = v end
function deleteScreenPlayData(p, name, k) assert(name == "AlderaStories") p.saved[k] = nil end
function registerScreenPlay(_, active) assert(active) end
function isZoneEnabled(zone) return enabled and zone == "alderaan" end
function includeFile(path) dofile(root .. "screenplays/" .. path) end
function getTerrainHeight(p, x, y) assert(p.player and x < 480 and y < -1300) return 25 end
function getWorldFloor(x, y, zone) assert(zone == "alderaan" and x and y) return 26 end
function getHashCode(s) return s end
function createEvent(ms, play, fn, p, args)
	if play == "AlderaCivilianLife" then return end
	assert(not p and play == "AlderaStories")
	if fn == "checkShelter" or fn == "checkWind" or fn == "fadeFigure" then
		assert(ms == (fn == "checkWind" and 3000 or 1000))
		events[fn .. args:match("^%d+")] = args
	elseif fn == "checkTrail" then
		assert(ms == 3000)
		local owner = tonumber(args:match("^%d+"))
		events[owner] = args
	else
		assert(fn == "start" and ms == 60000)
		events.retry = true
	end
end
function createObserver(event, play, fn, mob)
	assert(event == OBJECTDESTRUCTION and play == "AlderaStories" and (fn == "tigerDown" or fn == "poacherDown") and not mob.observer)
	mob.observer = fn
end

function obj:getObjectID() return self.id end
function obj:getZoneName() return self.zone or "alderaan" end
function obj:getParentID() return self.cell or 0 end
function obj:isPlayerCreature() return self.player end
function obj:isCellObject() return self.room end
function obj:isBuildingObject() return self.building end
function obj:isAiAgent() return self.template ~= nil end
function obj:getCreatureTemplateName() return self.template end
function obj:getPositionZ() return self.h end
function obj:getWorldPositionX() return self.x end
function obj:getWorldPositionY() return self.y end
function obj:getDistanceTo3d(b) return math.sqrt((self.x-b.x)^2 + (self.h-b.h)^2 + (self.y-b.y)^2) end
function obj:isInCombat() return self.combat end
function obj:isDead() return self.dead end
function obj:isOnline() return not self.offline end
function obj:isIncapacitated() return self.incap end
function obj:isRidingMount() return self.mount end
function obj:getPlayerObject() if self.player then return self end end
function obj:getSlottedObject(k) assert(k == "inventory") return self end
function obj:isContainerFullRecursive() return self.full end
function obj:getForceSensitiveSkillCount() return self.sensitive and 1 or 0 end
function obj:isJedi() return false end
function obj:hasSkill(skill)
	if skill == "outdoors_creaturehandler_novice" then return self.handler end
	if skill == "social_entertainer_novice" then return self.entertainer end
	if skill == "crafting_droidengineer_novice" then return self.engineer end
	assert(skill == "crafting_artisan_novice")
	return self.artisan
end
function obj:isDancing() return self.dance end
function obj:isPlayingMusic() return self.music end
function obj:setCustomObjectName(name) self.name = name end
function obj:setObjectMenuComponent(v) assert(v == "AlderaStoryMenu") self.menu = v end
function obj:setMoodString(m) self.mood = m end
function obj:addObjectFlag(v) self[v] = true end
function obj:removeObjectFlag(v) self[v] = nil end
function obj:setFollowObject(p) self.follow = p end
function obj:setMovementState(v) assert(v == AI_FOLLOWING) end
function obj:setAITemplate() assert(self[AI_ESCORT] and self[AI_FOLLOW] and self.follow) end
function obj:setDefender(p) self.target = p end
function obj:destroyObjectFromWorld() world[self.id] = nil end
function obj:sendSystemMessage(s) assert(#s > 0) self.message = s end
function obj:removeWaypointBySpecialType(k) self.wp[k] = nil end
function obj:addWaypoint(zone, name, desc, x, h, y, color, active, notify, k)
	assert(zone == "alderaan" and name and desc and x and y and h == 0 and color == WAYPOINT_YELLOW and active and notify)
	assert(not self.wp[k], "stacked waypoint")
	self.wp[k] = name
	return 101
end
-- Exercise the real Journal helper against Core3's task-0 grant and 16-bit masks.
local keys = {
	spirit="quest/aldera_spirit_of_appenza", photo="quest/aldera_photograph_that_never_was", wind="quest/aldera_wind_riders",
	old="quest/aldera_old_ways", star="quest/aldera_star_out_of_place", encore="quest/aldera_empty_encore",
	waters="quest/aldera_still_waters", record="quest/aldera_off_the_record",
	machine="quest/aldera_machine_that_said_no", seating="quest/aldera_matter_of_seating"
}
local clock = 1000
function getTimestamp() return clock end
function obj:isJournalQuestActive(k) return self.book[k] and not self.book[k].done or false end
function obj:isJournalQuestComplete(k) return self.book[k] and self.book[k].done or false end
function obj:activateJournalQuest(k, notify)
	assert(not self.book[k] and k:match("^quest/aldera_"))
	self.book[k] = {live={[0]=true}, history={}, timers={}}
	self:journalUpdate(notify)
end
function obj:journalUpdate(notify)
	self.writes = self.writes + 1
	if notify then self.notices = self.notices + 1 end
end
function obj:completeJournalQuest(k, notify)
	assert(self:isJournalQuestActive(k) and not next(self.book[k].live))
	self.book[k].done = true
	self:journalUpdate(notify)
end
function obj:clearJournalQuest(k, notify)
	assert(self.book[k])
	self.book[k] = nil
	self:journalUpdate(notify)
end
function obj:isJournalQuestTaskActive(k, n) return self.book[k].live[n] == true end
function obj:isJournalQuestTaskComplete(k, n) return self.book[k].history[n] == true end
function obj:activateJournalQuestTask(k, n, notify)
	assert(n >= 0 and n <= 15 and self:isJournalQuestActive(k))
	if self.book[k].live[n] then return end
	self.book[k].live[n], self.book[k].history[n] = true, nil
	self:journalUpdate(notify)
end
function obj:completeJournalQuestTask(k, n, notify)
	assert(self.book[k].live[n])
	self.book[k].live[n], self.book[k].history[n] = nil, true
	self:journalUpdate(notify)
end
function obj:clearJournalQuestTask(k, n, notify)
	assert(self.book[k].live[n] or self.book[k].history[n])
	self.book[k].live[n], self.book[k].history[n] = nil, nil
	self:journalUpdate(notify)
end
function obj:setQuestCounter(k, n) self.book[k].counter = n end
function obj:sendQuestTaskCounter(k, n, label, current, maximum)
	assert(self:isJournalQuestActive(k) and current == self.book[k].counter and current >= 0 and current <= maximum)
	assert((k == keys.old and n == 3 and maximum == 2 and label == "@quest/ground/aldera_city:defend_count")
		or (k == keys.photo and n == 2 and maximum == 3 and label == "@quest/ground/aldera_wilderness:detail_count")
		or (k == keys.wind and n == 7 and maximum == 2 and label == "@quest/ground/aldera_wilderness:poachers_count")
		or (k == keys.seating and n == 5 and maximum == 4 and label == "@quest/ground/aldera_city:cards_count"))
	self.book[k].shown = current
	self.hud[k] = current
end
function obj:sendQuestTaskTimer(k, n, label, seconds)
	assert(self.book[k].live[n] and (((k == keys.old or (k == keys.wind and n >= 4 and n <= 9)) and label == "@quest/ground/aldera_city:escort_time")
		or (k == keys.spirit and n == 4 and label == "@quest/ground/aldera_wilderness:shelter_time")))
	assert(seconds >= 0 and seconds <= 900)
	self.book[k].timers[n] = seconds
end

local function checkObject(path)
	local custom = {
		["object/tangible/furniture/decorative/crsc_descent_prize_bell.iff"] = "decorative/crsc_descent_prizes.lua",
		["object/tangible/furniture/decorative/crsc_sky_projector.iff"] = "decorative/crsc_sky.lua"
	}
	local srcPath = custom[path] and "object/custom_content/tangible/furniture/" .. custom[path] or path:gsub("%.iff$", ".lua")
	local file = io.open(root .. srcPath, "r") or assert(io.open(root .. srcPath:gsub("^object/", "object/custom_content/"), "r"))
	local src = file:read("*a")
	file:close()
	assert(src:find('"' .. path .. '"', 1, true), path)
end
function giveItem(bag, path, slot)
	assert(slot == -1 and not bag.full)
	checkObject(path)
	if failReward then return nil end
	local art = make{path = path}
	table.insert(bag.items, art)
	return art
end
local failSupport
function spawnSceneObject(zone, path, x, h, y, cell, dir)
	checkObject(path)
	assert(zone == "alderaan" and x and h and y and dir and (cell == 0 or world[cell].room))
	if failSupport and path:find("rock_forestriverrock_lg", 1, true) then return nil end
	return make{x=x,h=h,y=y,cell=cell,path=path,dir=dir}
end
function spawnMobile(zone, template, timer, x, h, y, dir, cell)
	assert(zone == "alderaan" and timer == 0 and dir and x and h and y and templates[template], template)
	if failTiger and template == "aldera_trail_tiger" and x == 222 then return end
	local npc = make{template=template,x=x,h=h,y=y,cell=cell}
	local role = template:match("^aldera_civilian_(.+)")
	if role and templates[template].conversationTemplate == "aldera_stories" then cast[role] = npc end
	return npc
end
CreatureTemplates = {}
function CreatureTemplates:addCreatureTemplate(t, k) templates[k] = t end
for _, base in ipairs({"commoner","commoner_old","commoner_naboo","farmer","artisan","noble","entertainer",
	"businessman","commoner_technician","aldera_civilians"}) do
	dofile(root .. "mobile/townsperson/" .. base .. ".lua")
end
for _, mob in ipairs({"nerf","thranta","great_thranta","vorn_tiger","aldera_story_animals"}) do
	dofile(root .. "mobile/alderaan/" .. mob .. ".lua")
end
assert(templates.aldera_trail_tiger.level == 39 and templates.aldera_trail_tiger.baseXp == 0 and vorn_tiger.baseXp > 0)
assert(templates.aldera_trail_nerf.pvpBitmask == NONE and nerf.pvpBitmask == ATTACKABLE)

dofile(root .. "mobile/conversation.lua")
local convo
function addConversationTemplate(name, template)
	assert(name == "aldera_stories" and template.luaClassHandler == "AlderaStoryHandler")
	convo = template
	for _, page in ipairs(template.screens) do
		assert(not screens[page.id] and #page.customDialogText > 0)
		screens[page.id] = page
	end
end
function ConvoTemplate:getScreen(k) return assert(screens[k], k) end
function ConvoScreen:getScreenID() return self.id end
function ConvoScreen:cloneScreen() return inherit(self, {}) end
function ConvoScreen:setCustomDialogText(s) self.customDialogText = s end
function ConvoScreen:getOptionLink(i) return assert(self.options[i+1])[2] end
function obj:getConversationSession() return self end
function obj:getLastConversationScreen() return self.last end
dofile(root .. "mobile/conversations/alderaan/aldera_stories.lua")
for _, page in pairs(screens) do
	for _, choice in ipairs(page.options) do assert(screens[choice[2]], choice[2]) end
end
includeFile("conv_handler.lua")
includeFile("cities/aldera_civilians.lua")
includeFile("quests/aldera_stories.lua")
local play, handler = AlderaStories, AlderaStoryHandler
local function site(k) return assert(world[readData("AlderaStories:site:" .. k)], k) end
local function field(p, k) return world[readData("AlderaStories:trail:" .. p.id .. ":" .. k)] end
local function count(t) local n = 0 for _ in pairs(t) do n = n + 1 end return n end
play:start()
assert(not next(world))
enabled = true
for building, rooms in pairs({
	[81]={82,87},[153]={154},[343]={353},[832]={833},[18]={27,29},[31]={32,36},
	[110]={114},[120]={129},[289]={291,299},[319]={329}
}) do
	make{id=610000000+building,building=true}
	for _, cell in ipairs(rooms) do make{id=610000000+cell,cell=610000000+building,room=true} end
end
AlderaCivilianLife:start()
assert(count(cast) == 34)
assert(cast.holographer.h == 28 and cast.visitor.h == 28 and cast.pilgrim.h == 28)
for role, npc in pairs(cast) do
	assert(handler:getInitialScreen(nil, npc, convo).id == "away", role)
end
play:start()
assert(events.retry and not data["AlderaStories:site:tower"])
make{id=610000834,cell=610000832,room=true}
play:start()
local size = count(world)
play:start()
assert(size == count(world) and site("tower").cell == 610000834 and site("nest")[AI_STATIC])
assert(site("sight").x == 1239 and site("sight").y == -1418)
assert(site("debut").cell == 610000087 and site("debut").h == 2.1)
assert(site("double").dir == math.rad(-15) and site("detail").dir == math.rad(-10))
assert(site("projector").path:find("crsc_sky_projector") and site("projector").h < 26)
assert(site("leaf").path:find("wod_themepark_herb_01") and site("willow").path:find("wod_themepark_herb_06"))
assert(site("bell").path:find("prize_bell") and site("chimes").path:find("windchime"))
for _, name in ipairs({"bell", "orchard", "beacon", "chimes", "refuge"}) do
	assert(site(name).menu == "AlderaStoryMenu" and not site(name .. ":support").menu)
end
do
	-- Retry the backstop alone, then rebuild a missing target beneath a standing arch.
	local fire, arch, h = site("refuge"), site("chimes:support"), site("chimes").h
	site("refuge:support"):destroyObjectFromWorld()
	failSupport, events.retry = true, nil
	play:start()
	assert(events.retry and site("refuge") == fire and count(world) == size - 1)
	failSupport, events.retry = false, nil
	site("chimes"):destroyObjectFromWorld()
	play:start()
	assert(not events.retry and count(world) == size and site("refuge") == fire)
	assert(site("refuge:support").y > fire.y and site("chimes:support") == arch)
	assert(math.abs(site("chimes").h - h) < 0.001 and site("chimes").menu == "AlderaStoryMenu")
end

local function journal(who, story, live, ...)
	local row = assert(who.book[keys[story]], story)
	assert((row.done or false) == (live == nil), story)
	assert(live and row.live[live] and count(row.live) == 1 or not live and not next(row.live), story)
	local history = {...}
	assert(count(row.history) == #history, story)
	for _, n in ipairs(history) do assert(row.history[n], story .. " missing task " .. n) end
	return row
end
local function player() return make{player=true, saved={}, wp={}, items={}, book={}, hud={}, writes=0, notices=0} end
local function move(p, target)
	p.x, p.h, p.y, p.cell = target.x, target.h, target.y, target.cell
end
local function say(p, role, expected, ...)
	local npc = assert(cast[role], role)
	move(p, npc)
	p.last = nil
	local function show(i)
		local screen = handler:getNextConversationScreen(convo, p, i, npc)
		p.last = handler:runScreenHandlers(convo, p, npc, i, screen)
		return p.last.id
	end
	local opened = show(-1)
	assert(opened == expected, role .. " opened " .. opened .. " instead of " .. expected)
	for _, action in ipairs({...}) do
		local index
		for i, choice in ipairs(p.last.options) do if choice[2] == action then index = i-1 end end
		assert(index, p.last.id .. " cannot reach " .. action)
		show(index)
	end
	return p.last.id
end
local function menu(p, name)
	local options = {}
	function options:addRadialMenuItem(i, kind, text)
		assert(kind == 3 and not self[i] and #text > 0)
		self[i] = text
	end
	AlderaStoryMenu:fillObjectMenuResponse(site(name), options, p)
	return options
end
local function use(p, name, choice)
	move(p, site(name))
	choice = choice or 20
	assert(menu(p, name)[choice], "missing action at " .. name .. " (" .. choice .. ")")
	assert(AlderaStoryMenu:handleObjectMenuSelect(site(name), p, choice) == 0)
end
local function tick(p)
	local args = assert(events[p.id])
	events[p.id] = nil
	play:checkTrail(nil, args)
end

local p, q = player(), player()
local function acceptOld(who) say(who, "rancher", "old", "gate", "bells", "take_old") end
say(p, "rancher", "old", "later")
assert(not next(p.saved))
assert(not next(p.book))
acceptOld(p)
say(p, "astronomer", "star", "take_star")
say(p, "critic", "encore", "take_encore")
assert(count(p.wp) == 3 and not next(q.wp))
assert(count(p.book) == 3 and not next(q.book) and p.notices == 3)
journal(p,"old",0)
journal(p,"star",0)
journal(p,"encore",0)
local firstWrites = p.writes
say(p, "astronomer", "working", "directions")
assert(count(p.wp) == 3)
say(p, "critic", "working", "confirm", "withdraw")
assert(p.writes == firstWrites + 1 and not p.book[keys.encore])
assert(p.saved.encore == "encore" and count(p.wp) == 2)
say(p, "critic", "encore", "take_encore")
say(q, "mechanic", "machine", "later")
move(q, cast.rancher)
q.zone = "tatooine"
assert(handler:getInitialScreen(q, cast.rancher, convo).id == "away")
q.zone = nil
acceptOld(q)
use(p, "orchard")
use(q, "orchard")
assert(field(q,"nerf").follow == q and field(p,"nerf").follow == p)
local stale = events[q.id]
assert(journal(p,"old",1,0).timers[1] == 900)
clock = clock + 18
q.mount = true
tick(q)
q.mount = false
journal(q,"old",0)
assert(q.saved.old == "orchard" and not field(q,"nerf"))
use(q, "orchard")
play:checkTrail(nil, stale)
assert(field(q,"nerf") and q.saved.old == "station")
use(p, "station")
assert(p.saved.old == "station", "skipped the escort")
local function walk(who, step)
	move(field(who,"nerf"), site(step))
	use(who, step)
end
walk(q, "station")
failTiger = true
walk(q, "bell")
failTiger = false
assert(not field(q,1) and not field(q,"nerf") and q.saved.old == "orchard")
use(q, "orchard")
walk(q, "station")
walk(q, "bell")
walk(p, "station")
walk(p, "bell")
local protect = journal(p,"old",3,0,1,2)
assert(protect.shown == 0 and protect.timers[1] == 0 and protect.timers[2] == 0 and protect.timers[3] == 882)
assert(p.saved.old == "defend" and field(p,1).target == p and field(q,1).target == q)
local function defeat(owner, i, helper)
	local tiger = assert(field(owner,i))
	tiger.dead = true
	assert(play[tiger.observer](play, tiger, helper or owner) == 1)
end
defeat(p, 1)
tick(p)
assert(protect.shown == 1 and q.book[keys.old].shown == 0)
assert(p.saved.old == "defend")
defeat(p, 2, q)
defeat(q, 1)
tick(q)
assert(q.hud[keys.old] == 1)
tick(p)
assert(p.saved.old == "charter" and q.saved.old == "defend" and not field(p,"nerf"))
assert(protect.shown == 2 and protect.timers[3] == 0)
journal(p,"old",4,0,1,2,3)
q.offline = true
tick(q)
q.offline = false
assert(not field(q,1) and not field(q,"nerf"))
use(q, "bell")
assert(q.saved.old == "orchard" and q.hud[keys.old] == 0)
use(p, "charter")
say(p, "envoy", "envoy_topics", "hearing", "lease")
p.full = true
assert(say(p, "rancher", "lease_report", "old_reward") == "full" and #p.items == 0)
journal(p,"old",6,0,1,2,3,4,5)
p.full = false
say(p, "rancher", "lease_report", "old_reward")
say(p, "rancher", "done_lease")
handler:runScreenHandlers(convo, p, cast.rancher, 0, screens.old_reward)
assert(p.saved.old == "done_lease" and #p.items == 1 and count(p.wp) == 2)
journal(p,"old",nil,0,1,2,3,4,5,6,7)
for _, branch in ipairs({{"bypass","bypass_report","done_bypass"},{"gate_right","gate_report","done_gate"}}) do
	local other = player()
	other.saved.old = "hearing"
	say(other,"envoy","envoy_topics","hearing",branch[1])
	say(other,"rancher",branch[2],"old_reward")
	say(other,"rancher",branch[3])
	assert(#other.items == 1)
end

-- Drop the in-memory trail between interactions, as on a server restart.
use(q, "orchard")
play:clearTrail(q.id)
say(q, "rancher", "working", "directions")
assert(q.saved.old == "orchard" and count(q.wp) == 1)
use(q, "orchard")
q.x = q.x + 80
tick(q)
assert(q.saved.old == "orchard" and not field(q,"nerf"))
use(q, "orchard")
walk(q, "station")
walk(q, "bell")
q.dead = true
tick(q)
q.dead = false
assert(q.saved.old == "orchard" and not field(q,1) and not field(q,2))
use(q, "orchard")
play:checkTrail(nil, (events[q.id]:gsub(":0$", ":300")))
assert(q.saved.old == "orchard" and not field(q,"nerf"))
move(p, site("sight"))
p.x = p.x + 7
AlderaStoryMenu:handleObjectMenuSelect(site("sight"), p, 20)
assert(p.saved.star == "sight")
move(p, site("grove"))
AlderaStoryMenu:handleObjectMenuSelect(site("grove"), p, 21)
assert(p.saved.star == "sight")
use(p, "sight")
move(p, site("tower"))
p.cell = 610000833
assert(not menu(p, "tower")[20])
AlderaStoryMenu:handleObjectMenuSelect(site("tower"), p, 20)
assert(p.saved.star == "tower")
use(p, "tower")
use(p, "grove", 20)
use(p, "grove", 22)
assert(p.saved.star == "grove")
journal(p,"star",2,0,1)
use(p, "grove", 21)
use(p, "beacon")
say(p, "mechanic", "mechanic_topics", "recorder", "power", "recover")
failReward = true
assert(say(p, "astronomer", "findings", "star_reward") == "full" and #p.items == 1)
journal(p,"star",5,0,1,2,3,4)
failReward = false
say(p, "astronomer", "findings", "star_reward")
say(p, "astronomer", "done_star")
assert(#p.items == 2 and count(p.wp) == 1)
local function show(who, performer)
	say(who, "understudy", "interview", "ask_patron")
	say(who, "subscriber", "patron", "get_cloak")
	say(who, "stylist", "cloak", "wrong_cloak", "collect")
	say(who, "musician", "timing", "consult")
	say(who, "director", "cut", "short", "persuade")
	say(who, "lead", "speech", "faster", "return_cloak")
	who.entertainer = performer
	if performer then
		say(who, "understudy", "rehearse_artist", "guest")
		use(who, "debut")
		assert(who.saved.encore == "debut")
		who.dance = true
		use(who, "debut")
		who.dance = false
		say(who, "critic", "artist_review", "encore_reward")
		say(who, "critic", "done_artist")
	else
		say(who, "understudy", "rehearse")
		handler:runScreenHandlers(convo, who, cast.understudy, 0, screens.guest)
		assert(who.saved.encore == "rehearse")
		say(who, "understudy", "rehearse", "backstage")
		use(who, "lights", 20)
		assert(who.saved.encore == "lights")
		use(who, "lights", 21)
		say(who, "critic", "review", "encore_reward")
		say(who, "critic", "done_encore")
	end
end
show(p, false)
say(q, "critic", "encore", "take_encore")
show(q, true)
journal(p,"encore",nil,0,1,2,3,4,5,6,7,8,9)
journal(q,"encore",nil,0,1,2,3,4,5,6,10,11,12)
assert(#p.items == 3 and not next(p.wp) and #q.items == 1 and count(q.wp) == 1)
local musician = player()
musician.saved.encore, musician.entertainer, musician.music = "debut", true, true
use(musician, "debut")
assert(musician.saved.encore == "artist_review")
local backup = player()
backup.saved.encore = "debut"
play:playerLoggedIn(backup)
journal(backup,"encore",10,0,1,2,3,4,5,6)
use(backup, "debut", 21)
assert(backup.saved.encore == "lights")
journal(backup,"encore",7,0,1,2,3,4,5,6)
assert(p.items[1].name:find("Berren") and p.items[2].name:find("Stargazer") and p.items[3].name:find("Patron"))

-- All seven can run concurrently. Pell and Orin can open their own quest
-- and finish an earlier one in either order without sharing progress.
local all = player()
acceptOld(all)
say(all, "astronomer", "star", "take_star")
say(all, "critic", "encore", "take_encore")
say(all, "keeper", "waters", "take_waters")
say(all, "reporter", "record", "take_record")
play:advance(all, "star", "recorder")
play:advance(all, "old", "hearing")
say(all, "mechanic", "mechanic_topics", "own_topic", "take_machine")
say(all, "envoy", "envoy_topics", "own_topic", "take_seating")
assert(count(all.wp) == 7 and all.saved.machine == "wake" and all.saved.seating == "dairy")
assert(count(all.book) == 7)
local beforeLogin = all.writes
play:playerLoggedIn(all)
assert(all.writes == beforeLogin and count(all.book) == 7)
say(all, "mechanic", "mechanic_topics", "own_topic", "directions")
say(all, "envoy", "envoy_topics", "own_topic", "confirm", "withdraw")
assert(count(all.wp) == 6 and all.saved.old == "hearing" and all.saved.star == "recorder")
assert(not all.book[keys.seating] and count(all.book) == 6)
say(all, "envoy", "envoy_topics", "own_topic", "take_seating")
say(all, "envoy", "envoy_topics", "hearing", "lease")
say(all, "mechanic", "mechanic_topics", "recorder", "recover")
assert(count(all.wp) == 7 and all.saved.old == "lease_report" and all.saved.star == "findings")
assert(all.saved.machine == "wake" and all.saved.seating == "dairy")

-- Still Waters. Check both retry paths and repeat award protection.
use(all, "filter", 20)
use(all, "filter", 22)
assert(all.saved.waters == "filter")
use(all, "filter", 21)
say(all, "painter", "sketch", "borrow_sketch")
say(all, "historian", "ledger", "ask_archive")
say(all, "archivist", "names", "take_names")
use(all, "mosaic", 20)
use(all, "mosaic", 21)
assert(all.saved.waters == "mosaic")
use(all, "mosaic", 22)
all.full = true
assert(say(all, "keeper", "dedication", "waters_reward") == "full")
assert(all.saved.waters == "dedication" and #all.items == 0)
all.full = false
say(all, "keeper", "dedication", "check_names", "waters_reward")
say(all, "painter", "painted")
say(q, "painter", "idle_painter")
say(all, "keeper", "done_waters")
handler:runScreenHandlers(convo, all, cast.keeper, 0, screens.waters_reward)
assert(#all.items == 1 and all.items[1].path:find("painting_waterfall") and count(all.wp) == 6)

-- Off the Record. Public corroboration takes an extra trip to the council.
local function investigate(who)
	say(who, "driver", "witness", "get_times")
	say(who, "registrar", "intake", "inspect_case")
	move(who, site("cooler"))
	who.cell = 610000032
	AlderaStoryMenu:handleObjectMenuSelect(site("cooler"), who, 21)
	assert(who.saved.record == "cooler")
	use(who, "cooler", 20)
	use(who, "cooler", 21)
	say(who, "coldstore", "audit", "blame_driver", "proof")
end
investigate(all)
say(all, "reporter", "edition", "unredacted", "verify")
say(all, "recorder", "invoice", "wrong_invoice", "certify")
say(all, "reporter", "redacted", "protected_reward")
say(all, "reporter", "done_protected")
local public = player()
say(public, "reporter", "record", "take_record")
investigate(public)
say(public, "reporter", "edition", "unredacted", "exposed_reward")
say(public, "reporter", "done_exposed")
journal(public,"record",nil,0,1,2,3,4,5)
journal(all,"record",nil,0,1,2,3,4,6,7,8)
say(all, "driver", "breakfast")
say(public, "driver", "grounded")
say(q, "driver", "idle_driver")
assert(#public.items == 1 and public.items[1].name ~= all.items[2].name and count(all.wp) == 5)

-- The Machine That Said No. Hide and reject unavailable repair skills.
say(all, "labdroid", "wake", "refuse", "permission")
move(all, site("bench"))
assert(not menu(all, "bench")[21] and not menu(all, "bench")[22])
AlderaStoryMenu:handleObjectMenuSelect(site("bench"), all, 22)
assert(all.saved.machine == "bench")
use(all, "bench")
say(all, "labtech", "repair", "sparks", "isolate")
play:playerLoggedIn(all)
journal(all,"machine",3,0,1,2)
use(all, "bench", 23)
use(all, "bench", 25)
assert(all.saved.machine == "playback")
use(all, "bench", 24)
say(all, "injured", "patient", "testimony")
say(all, "labdroid", "consent", "monitor")
say(all, "mechanic", "lab_report", "lab_reward")
say(all, "mechanic", "done_lab")
journal(all,"machine",nil,0,1,2,3,4,5,6,7)
say(all, "labdroid", "examiner")
assert(all.items[3].path:find("toolchest") and count(all.wp) == 4)
for _, skill in ipairs({"artisan", "engineer"}) do
	local worker = player()
	worker[skill] = true
	say(worker, "mechanic", "machine", "take_machine")
	say(worker, "labdroid", "wake", "permission")
	use(worker, "bench", skill == "artisan" and 21 or 22)
	assert(worker.saved.machine == "playback")
	AlderaStoryMenu:handleObjectMenuSelect(site("bench"), worker, 21)
	assert(worker.saved.machine == "playback")
	use(worker, "bench", 24)
	say(worker, "injured", "patient", "testimony")
	say(worker, "labdroid", "consent", "apprentice")
	play:advance(worker, "star", "recorder")
	say(worker, "mechanic", "mechanic_topics", "own_topic", "shop_reward")
	assert(worker.saved.star == "recorder" and #worker.items == 1)
	say(worker, "mechanic", "mechanic_topics", "recorder", "recover")
	say(worker, "mechanic", "done_shop")
	journal(worker,"machine",nil,0,1,3,4,5,8,9)
	say(worker, "labdroid", "inspector")
end

-- A Matter of Seating. A draft belongs to one character and survives a
-- waypoint refresh. Even a stale menu cannot place the same guest twice.
say(all, "delegate", "dairy", "meet_mara")
say(all, "orchardist", "sister", "meet_tal")
say(all, "hill", "brother", "palace")
say(all, "attache", "mediator", "get_cards")
say(all, "secretary", "briefing", "take_cards")
use(all, "cards", 20)
AlderaStoryMenu:handleObjectMenuSelect(site("cards"), all, 20)
AlderaStoryMenu:handleObjectMenuSelect(site("cards"), all, 26)
assert(all.saved.places == "M" and not menu(all, "cards")[20] and all.saved.seating == "cards")
say(all, "envoy", "working", "directions")
assert(all.saved.places == "M")
assert(journal(all,"seating",5,0,1,2,3,4).shown == 1)
all.book[keys.seating].shown = nil
play:playerLoggedIn(all)
assert(all.book[keys.seating].shown == 1)
local alternate = player()
alternate.saved.seating = "cards"
play:playerLoggedIn(alternate)
use(alternate, "cards", 22)
say(alternate, "envoy", "working", "confirm", "withdraw")
assert(not alternate.saved.places and all.saved.places == "M")
assert(not alternate.book[keys.seating] and alternate.hud[keys.seating] == 1)
say(alternate, "envoy", "seating", "take_seating")
assert(alternate.hud[keys.seating] == 0 and all.hud[keys.seating] == 1)
use(all, "cards", 21)
use(all, "cards", 23)
use(all, "cards", 22)
use(all, "cards", 24)
assert(all.book[keys.seating].shown == 4)
use(all, "cards", 26)
assert(not all.saved.places and all.saved.seating == "family_report")
say(all, "envoy", "family_report", "family_reward")
say(all, "envoy", "done_family")
say(all, "orchardist", "reunion")
say(all, "hill", "honey")
assert(all.items[4].path:find("dining_table") and count(all.wp) == 3)
local plans = {cards=0, family_report=0, trade_report=0}
local function seat(order)
	if #order == 4 then
		local guest = player()
		guest.saved.seating = "cards"
		play:playerLoggedIn(guest)
		for i = 1, 4 do use(guest, "cards", 19 + tonumber(order:sub(i,i))) end
		use(guest, "cards", 26)
		local state = guest.saved.seating
		plans[state] = plans[state] + 1
		if order == "1243" then
			assert(state == "family_report")
		elseif order == "1342" then
			assert(state == "trade_report")
			play:advance(guest, "old", "hearing")
			say(guest, "envoy", "envoy_topics", "own_topic", "trade_reward")
			assert(guest.saved.old == "hearing" and guest.saved.seating == "done_trade")
			say(guest, "delegate", "freight")
			say(guest, "orchardist", "shared_cart")
		else
			assert(state == "cards")
			use(guest, "cards", 25)
			assert(not guest.saved.places)
			assert(guest.hud[keys.seating] == 0)
		end
		return
	end
	for index = 1, 4 do
		if not order:find(tostring(index)) then seat(order .. index) end
	end
end
seat("")
assert(plans.cards == 22 and plans.family_report == 1 and plans.trade_report == 1)
-- Simulate pre-journal saves, including every distinct ending. No inventory,
-- conversation, draft or waypoint writes should occur during a normal backfill.
local legacy = player()
legacy.saved = {old="gate_report", star="done_star", encore="done_artist", waters="names",
	record="invoice", machine="playback", seating="cards", places="MV"}
play:playerLoggedIn(nil)
play:playerLoggedIn(legacy)
assert(journal(legacy,"old",10,0,1,2,3,4,5).shown == 2)
journal(legacy,"star",nil,0,1,2,3,4,5,6)
journal(legacy,"encore",nil,0,1,2,3,4,5,6,10,11,12)
journal(legacy,"waters",3,0,1,2)
journal(legacy,"record",6,0,1,2,3,4)
journal(legacy,"machine",3,0,1)
assert(journal(legacy,"seating",5,0,1,2,3,4).shown == 2)
assert(not next(legacy.wp) and #legacy.items == 0 and legacy.saved.places == "MV" and legacy.notices == 0)
local writes = legacy.writes
play:playerLoggedIn(legacy)
assert(legacy.writes == writes)
local lost = player()
lost.saved.old = "defend"
play:playerLoggedIn(lost)
journal(lost,"old",0)
assert(lost.saved.old == "orchard" and count(lost.wp) == 1)
local fresh = player()
play:playerLoggedIn(fresh)
assert(not next(fresh.book) and not next(fresh.saved))
local ends = {
	old={done_lease={6,7},done_bypass={8,9},done_gate={10,11}},
	star={done_star={6}},encore={done_encore={7,8,9},done_artist={10,11,12}},
	waters={done_waters={6}},record={done_exposed={5},done_protected={6,7,8}},
	machine={done_lab={6,7},done_shop={8,9}},seating={done_family={6,7},done_trade={8,9}}
}
local common = {old={0,1,2,3,4,5},star={0,1,2,3,4,5},encore={0,1,2,3,4,5,6},
	waters={0,1,2,3,4,5},record={0,1,2,3,4},machine={0,1,3,4,5},seating={0,1,2,3,4,5}}
for story, variants in pairs(ends) do
	for ending, tail in pairs(variants) do
		local veteran, expected = player(), {}
		veteran.saved[story] = ending
		for _, n in ipairs(common[story]) do table.insert(expected,n) end
		for _, n in ipairs(tail) do table.insert(expected,n) end
		play:playerLoggedIn(veteran)
		journal(veteran,story,nil,(table.unpack or unpack)(expected))
		local before = veteran.writes
		play:playerLoggedIn(veteran)
		assert(veteran.writes == before and #veteran.items == 0 and veteran.notices == 0)
	end
end
print("Aldera journal passed: 7 concurrent entries, 13 outcomes, login recovery, counters and escort timer")
print("Aldera stories passed: seven concurrent quests, all endings, 24 seating orders, profession routes and recovery")

-- The same character can hold all ten quests without losing any waypoints.
local expedition = player()
for story, first in pairs({old="orchard", star="sight", encore="interview", waters="filter",
	record="witness", machine="wake", seating="dairy"}) do play:advance(expedition, story, first) end
local function beginSpirit(who) say(who, "pilgrim", "spirit", "pilgrimage", "take_spirit") end
local function beginPhoto(who) say(who, "holographer", "photo", "take_photo") end
local function beginWind(who) say(who, "handler", "wind", "field_kit", "take_wind") end
beginSpirit(expedition)
beginPhoto(expedition)
beginWind(expedition)
play:playerLoggedIn(expedition)
assert(count(expedition.wp) == 10 and count(expedition.book) == 10)
for story in pairs(keys) do journal(expedition, story, 0) end
local function fire(fn, id)
	local k = fn .. id
	local args = assert(events[k], k)
	events[k] = nil
	play[fn](play, nil, args)
end

for i, ending in ipairs({"wonder", "reason"}) do
	local who = player()
	who.sensitive = i == 2
	beginSpirit(who)
	use(who, "ribbons")
	local figure = readData("AlderaStories:figure:1748")
	assert(world[figure])
	for n=1,11 do fire("fadeFigure", 1748) end
	assert(not world[figure])
	use(who, "echo")
	journal(who, "spirit", 1, 0)
	use(who, "echo", 21)
	use(who, "chimes")
	use(who, "refuge", 21)
	assert(journal(who, "spirit", 4, 0,1,2,3).timers[4] == 9)
	who.x = who.x + 12
	fire("checkShelter", who.id)
	journal(who, "spirit", 3, 0,1,2)
	use(who, "refuge", 21)
	who.offline = true
	fire("checkShelter", who.id)
	who.offline = false
	play:playerLoggedIn(who)
	journal(who, "spirit", 3, 0,1,2)
	use(who, "refuge", 21)
	for n=1,9 do clock = clock+1 fire("checkShelter", who.id) end
	journal(who, "spirit", 5, 0,1,2,3,4)
	local ridge = assert(world[readData("AlderaStories:figure:2220")])
	assert(ridge.x == 2220 and ridge.y == -1402 and ridge:getDistanceTo3d(site("refuge")) > 7)
	for n=1,11 do fire("fadeFigure", 2220) end
	assert(not world[ridge.id])
	use(who, "cairn")
	say(who, "child", "found", "beacon_reply", i == 1 and "keep_story" or "compare_tracks")
	who.full = true
	assert(say(who, "pilgrim", ending, ending.."_reward") == "full" and #who.items == 0)
	who.full = false
	say(who, "pilgrim", ending, ending.."_reward")
	journal(who, "spirit", nil, 0,1,2,3,4,5,6,5+2*i,6+2*i)
	assert(#who.items == 1 and not next(who.wp))
end

for i, ending in ipairs({"restore", "return_plate", "leave"}) do
	local who = player()
	beginPhoto(who)
	use(who, "wide")
	assert(who.hud[keys.photo] == 0)
	use(who, "wide", 21)
	use(who, "double")
	play:playerLoggedIn(who)
	assert(journal(who, "photo", 2, 0,1).shown == 2)
	use(who, "detail", 21)
	assert(who.hud[keys.photo] == 3)
	say(who, "regular", "regular", "glass")
	say(who, "visitor", "visitor", "tea")
	use(who, "campsite")
	use(who, "projector", 19+i)
	say(who, "holographer", ending, i == 2 and "plate_reward" or ending.."_reward")
	journal(who, "photo", nil, 0,1,2,3,4,5,6,5+2*i,6+2*i)
	say(who, "visitor", ({"still_here","at_home","anniversary"})[i])
	assert(#who.items == 1 and not next(who.wp))
end

local function rescueMob(who, part) return world[readData("AlderaStories:wind:"..who.id..":"..part)] end
local function findNet(who)
	beginWind(who)
	use(who, "tracks")
	use(who, "leaf", 21)
	use(who, "willow")
	use(who, "net")
end
local function dress(who)
	if who.handler then
		use(who, "net", 23)
	else
		assert(not menu(who, "net")[23])
		use(who, "net", 22)
		use(who, "net", 24)
		journal(who, "wind", 5, 0,1,2,3,4)
		use(who, "net", 25)
	end
	use(who, "net", 26)
	assert(who.saved.wind == "poachers" and who.hud[keys.wind] == 0)
	assert(who.book[keys.wind].timers[7] == 900)
end
local guests = {player(), player()}
guests[2].handler = true
for _, who in ipairs(guests) do findNet(who) dress(who) end
clock = clock + 15
play:playerLoggedIn(guests[2])
assert(guests[2].book[keys.wind].timers[7] == 885)
local first = guests[1]
local abandoned = events["checkWind"..first.id]
local lost = rescueMob(first,"beast")
first.mount = true
fire("checkWind",first.id)
first.mount = false
assert(not world[lost.id] and not rescueMob(first,1) and rescueMob(guests[2],1))
journal(first, "wind", 3, 0,1,2)
use(first,"net")
play:checkWind(nil, abandoned)
assert(rescueMob(first,"beast"))
first.offline = true
fire("checkWind",first.id)
first.offline = false
play:playerLoggedIn(first)
journal(first,"wind",3,0,1,2)
use(first, "net")
dress(first)
for _, who in ipairs(guests) do
	local beast = rescueMob(who,"beast")
	for n=1,2 do
		local hunter = assert(rescueMob(who,n))
		assert(hunter.target == who)
		hunter.dead = true
		play:poacherDown(hunter, who)
		fire("checkWind",who.id)
		assert(who.hud[keys.wind] == n)
	end
	assert(beast.follow == who and beast[AI_NOAIAGGRO])
	assert(who.book[keys.wind].timers[7] == 0 and who.book[keys.wind].timers[8] > 0)
	use(who, "saddle")
	assert(who.saved.wind == "saddle")
	move(beast, site("saddle"))
	use(who, "saddle")
	move(beast, site("release"))
	use(who, "release")
	assert(not world[beast.id])
	say(who, "handler", "flight", "flight_reward")
	if who.handler then journal(who, "wind", nil, 0,1,2,3,4,6,7,8,9,10,11)
	else journal(who, "wind", nil, 0,1,2,3,4,5,6,7,8,9,10,11) end
	assert(#who.items == 1 and not next(who.wp))
end
local quitter = player()
findNet(quitter)
clock = clock + 900
fire("checkWind",quitter.id)
journal(quitter, "wind", 3, 0,1,2)
assert(not rescueMob(quitter,"beast") and quitter.book[keys.wind].timers[4] == 0)
use(quitter,"net")
dress(quitter)
say(quitter,"handler","working","confirm","withdraw")
assert(not rescueMob(quitter,"beast") and not rescueMob(quitter,1) and not rescueMob(quitter,2))
assert(not next(quitter.book) and not next(quitter.wp))
print("Aldera wilderness passed: ten concurrent quests, six new endings, timed shelter, plates, simultaneous rescues and recovery")
