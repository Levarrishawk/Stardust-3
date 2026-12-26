-- Standalone Lua 5.3, run from the Stardust-3 root. Executes both city startup paths.
local root = "MMOCoreORB/bin/scripts/"
local world, data, templates, events, listeners, said = {}, {}, {}, {}, {}, {}
local enabled, fail, now, spawned, walkers = false, true, 1000, 0, 0
local prefix = "ChandrilaCivilianLife:"
local function count(t) local n = 0 for _ in pairs(t) do n = n + 1 end return n end
os.time = function() return now end
math.randomseed(41)
NONE, NAME_TAG, INVULNERABLE, AI_STATIC, AIENABLED = 0, 1, 2, 4, 8
CONVERSABLE, INTERESTING = 16, 32
function addTemplate(key, npc) assert(not templates[key]) templates[key] = npc end
function includeFile(path)
	if path == "serverobjects.lua" or path == "townsperson/serverobjects.lua"
			or path == "townsperson/commoner.lua" or path == "townsperson/commoner_child.lua"
			or path == "chandrila/serverobjects.lua" or path == "chandrila/civilians.lua" then
		dofile(root .. "mobile/" .. path)
	end
end
dofile(root .. "mobile/creatures.lua")
local speakers = {sovel = true, tem = true, cala = true, ilo = true, visitor = true, dena = true,
	keeper = true, apprentice = true, len = true, miri = true}
local hearing = {meda = true, bessa = true, jann = true, nim = true, leth = true, viro = true,
	della = true, talla = true, kesh = true, oran = true}
local looks = 0
for key, t in pairs(templates) do
	if key:match("^chandrila_") then
		local floor = hearing[key:sub(11)]
		local speaker = speakers[key:sub(11)] or floor
		local flags = INVULNERABLE + (speaker and CONVERSABLE or 0) + ((key == "chandrila_sovel" or key == "chandrila_meda") and INTERESTING or 0)
		assert(t.optionsBitmask == flags and t.pvpBitmask == NONE)
		assert(t.conversationTemplate == (floor and "chandrila_no_objection" or speaker and "chandrila_outside_boat" or ""))
		assert(t.socialGroup == "" and t.faction == "" and t.baseXp == 0 and not next(t.lootGroups))
		assert(t.randomNameType == NAME_TAG and #t.customName > 0 and #t.templates == 1)
		local f = assert(io.open(root .. t.templates[1]:gsub("%.iff$", ".lua")))
		f:close()
		looks = looks + 1
	end
end
assert(looks == 22 and templates.chandrila_spectator.scale == 0.5 and commoner.optionsBitmask == AIENABLED)

ScreenPlay = {}
function ScreenPlay:new(t) return setmetatable(t, {__index = self}) end
function ScreenPlay:setMoodString(p, m) if p then p:setMoodString(m) end end
package.loaded["managers.object.object_manager"] = {}
local registered = {}
function registerScreenPlay(k, active) assert(active and not registered[k]) registered[k] = true end
function includeFile(path) dofile(root .. "screenplays/" .. path) end
includeFile("cities/chandrila_hanna_city.lua")
includeFile("cities/chandrila_nayli_outpost.lua")
assert(registered.ChandrilaCivilianLife and registered.HannaCityScreenPlay and registered.NayliOutpostScreenPlay)
local life = ChandrilaCivilianLife
function isZoneEnabled(zone) return enabled and zone == "chandrila" end
function readData(k) return data[k] or 0 end
function writeData(k, v) data[k] = v end
function getSceneObject(id) return world[id] end
function getRandomNumber(n) return n end
function getWorldFloor(x, y, zone)
	assert(zone == "chandrila" and x < -5000)
	return y > 4000 and 9.6 or 17.8
end
function createEvent(ms, name, fn, p, args)
	if name == "HannaCityScreenPlay" then
		assert(fn == "walkSilverSteps" and ms == 12000)
		return
	end
	assert(name == life.screenplayName and fn == "visit" and not p)
	local area = assert(args:match("^%d+:(%a+):%d+:%d+:%d+$"))
	assert(not events[area], "duplicate chain for " .. area)
	events[area] = {ms = ms, args = args}
end

local object = {}
local function obj(fields) return setmetatable(fields, {__index = object}) end
function SceneObject(p) return assert(p) end
AiAgent, CreatureObject = SceneObject, SceneObject
function object:getObjectID() return self.id end
function object:getZoneName() return self.zone or "chandrila" end
function object:getParentID() return self.cell end
function object:isBuildingObject() return self.building end
function object:isCellObject() return self.room end
function object:isAiAgent() return self.template ~= nil end
function object:getCreatureTemplateName() return self.template end
function object:isDead() return self.dead end
function object:isIncapacitated() return self.incap end
function object:isInCombat() return self.combat end
function object:getPvpStatusBitmask() return 0 end
function object:clearOptionBit() end
function object:addObjectFlag(flag) assert(flag == AI_STATIC) self.static = true end
function object:setCustomObjectName(n) self.name = n end
function object:setMoodString(m) self.mood = m end
function object:removeObjectFlag() end
function object:setMovementState() end
function object:getPatrolPointsSize() return self.points or 0 end
function object:addPatrolPoint() self.points = self:getPatrolPointsSize() + 1 end
function object:executeBehavior() assert(self.points > 0) walkers = walkers + 1 end
function object:getPlayersInRange(radius) assert((self.building or self.cell == 0) and radius == 16) return listeners end
function object:getDistanceTo3d(p) return math.sqrt((self.x-p.x)^2 + (self.y-p.y)^2 + (self.h-p.h)^2) end
function object:doAnimation(a) assert(#a > 0 and self.mood ~= "npc_sitting_chair") end
function object:updateDirection(rad) self.heading = math.deg(rad) end
function spatialChat(p, s) assert(p.cell == 0) table.insert(said, {p, s}) end
function spatialChatInCell(p, s, verb) assert(p.cell ~= 0 and verb == "say") table.insert(said, {p, s}) end
function spawnSceneObject(zone) assert(zone == "chandrila") end
function spawnMobile(zone, name, timer, x, h, y, heading, cell)
	assert(zone == "chandrila")
	if fail and name == "chandrila_keeper" then fail = false return nil end
	if name:match("^chandrila_") and name ~= "chandrila_park_ranger" then
		assert(templates[name], name)
		if timer == 0 then assert(cell == 0 and h == getWorldFloor(x, y, zone)) end
	end
	spawned = spawned + 1
	local p = obj{id = spawned, template = name, timer = timer, x = x, h = h, y = y, heading = heading, cell = cell}
	world[p.id] = p
	return p
end
for cell, building in pairs({[35791482]=35791472,[35791444]=35791441,[35791775]=35791769,
		[35791552]=35791549,[35792086]=35792085}) do
	world[cell] = obj{room = true, cell = building}
	world[building] = obj{building = true}
end

local function advance(area)
	local event = assert(events[area])
	events[area] = nil
	now = now + math.ceil(event.ms / 1000)
	life:visit(nil, event.args)
	return assert(events[area]).ms
end
local function member(key, i) return world[data[prefix .. key .. ":" .. i]] end
local function attend(key)
	local p = assert(member(key, 1))
	listeners = {obj{cell=p.cell,x=p.x,y=p.y,h=p.h}, obj{cell=p.cell,x=p.x,y=p.y,h=p.h}}
end
life:start()
HannaCityScreenPlay:start()
NayliOutpostScreenPlay:start()
assert(spawned == 0 and not next(events))
enabled = true
life:start()
assert(spawned == 3 and count(events) == 10)
HannaCityScreenPlay:start()
NayliOutpostScreenPlay:start()
assert(spawned == 209 and walkers == 3)
advance("nayli")
assert(spawned == 210 and member("nursery", 1).static)
local stale = events.steps.args
for _, row in ipairs({{"garden", 2, "meda"}, {"theater", 1, "nim"}, {"capitol", 2, "bessa"},
		{"floor", 1, "jann"}, {"floor", 2, "leth"}, {"floor", 3, "viro"},
		{"tickets", 1, "della"}, {"berth", 1, "talla"}, {"berth", 2, "kesh"}, {"berth", 3, "oran"}}) do
	local actor = member(row[1], row[2])
	assert(actor.template == "chandrila_" .. row[3] and actor.static)
	if row[1] == "berth" then
		assert(actor.mood == "npc_sitting_chair" and actor.cell == (row[2] == 3 and 35791481 or 35791479))
	elseif row[1] == "tickets" then
		assert(actor.mood == "conversation" and actor.cell == 35791482)
	end
end
events = {}
life:start()
life:visit(nil, stale)
HannaCityScreenPlay:walkSilverSteps(nil, "1")
assert(spawned == 210 and walkers == 3 and count(events) == 10)
local types = {}
for i = 1, spawned do
	local p = world[i]
	types[p.template] = (types[p.template] or 0) + 1
	if templates[p.template] and p.template:match("^chandrila_") then assert(p.static and p.mood) end
end
assert(types.stormtrooper == 20 and types.chandrila_park_ranger == 8 and types.squall == 19)
assert(types.scientist == 5 and types.waiter_astromech_greeter == 1)
for _, name in ipairs({"sovel", "tem", "cala", "ilo", "dena", "keeper", "apprentice", "len", "miri"}) do assert(types["chandrila_" .. name] == 1) end

-- A room in the same building, a distant listener and a dead listener must all stay quiet.
for area in pairs(events) do advance(area) end
attend("tickets")
listeners[1].cell = 35791481
listeners[2].x = listeners[2].x + 40
advance("port")
listeners[2].x = listeners[1].x
listeners[2].dead = true
advance("port")
attend("tickets")
world[35791482].cell = 35791441
advance("port")
world[35791482].cell = 35791472
assert(#said == 0)
advance("port")
assert(#said == 1, "duplicate speech with two listeners")
listeners = {}
advance("port")
assert(#said == 1, "continued after departure")

-- Do not replace a borrowed combat actor. Stop immediately if either partner becomes unavailable.
now = now + 300
attend("rangers")
local guard = member("rangers", 2)
guard.combat = true
advance("nayli")
guard.combat = false
assert(#said == 1)
advance("nayli")
guard.dead = true
advance("nayli")
guard.dead = false
assert(#said == 2 and spawned == 210 and guard.timer == 60)
attend("survey")
advance("north")
local apprentice = member("survey", 2)
world[apprentice.id] = nil
advance("north")
assert(#said == 3 and spawned == 210)
listeners = {}
now = now + 300
advance("north")
assert(spawned == 211 and member("survey", 2) ~= apprentice)
attend("tea")
advance("steps")
assert(math.abs(member("tea", 2).heading - 155) < 0.01)
listeners = {}
advance("steps")
assert(math.abs(member("tea", 2).heading - 125) < 0.01)

-- Walk each real area chain twice at each pair with two listeners.
local areas = {port={"tickets"},steps={"basin","tea","pilots"},shore={"fishing"},guilds={"garden","audience"},
	bar={"cantina"},stage={"theater"},lobby={"capitol"},nayli={"rangers","pavilion","nursery"},house={"house"},north={"survey"}}
local total, spoken = 0, 0
for area, keys in pairs(areas) do
	for _, key in ipairs(keys) do
		local a, b = member(key, 1), member(key, 2)
		assert(a and b and a ~= b and a.cell == b.cell and a:getDistanceTo3d(b) < 7, key)
		attend(key)
		local last
		for n = 1, 2 do
			said = {}
			now = now + 300
			local delay = advance(area)
			while delay < 7000 do
				assert(#said > 0 and #said < 6, key)
				delay = advance(area)
			end
			assert(#said >= 2 and delay >= 30000, key)
			assert(last ~= said[1][2], "repeated scene at " .. key)
			last = said[1][2]
			for _, line in ipairs(said) do
				assert((line[1] == a or line[1] == b) and #line[2] > 0, key)
			end
			total, spoken = total + 1, spoken + #said
			said = {}
			advance(area)
			assert(#said == 0, "missing cooldown at " .. key)
		end
	end
end
assert(total == 30 and spoken == 90 and count(events) == 10 and spawned == 211)

-- The two Silver Steps crowds can both hear a player standing between them.
-- Only one exchange may play. Its neighbor can speak once the area goes quiet.
now = now + 300
local tea, child = member("tea", 1), member("basin", 1)
listeners = {obj{cell=0, x=(tea.x+child.x)/2, y=(tea.y+child.y)/2, h=tea.h}}
local delay = advance("steps")
local first = said[1][1]
while delay < 7000 do delay = advance("steps") end
assert(delay == 30000 and (first == tea or first == child))
said = {}
advance("steps")
assert(#said == 1 and said[1][1] ~= first)
enabled = false
local pending = events
events = {}
for _, event in pairs(pending) do life:visit(nil, event.args) end
assert(not next(events) and #said == 1)
print("Chandrila civilians passed: 210 placements, 15 pairs, " .. total .. " scenes, " .. spoken .. " lines")
