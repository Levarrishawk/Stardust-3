-- Standalone Lua 5.3, run from the Stardust-3 root. No server or TRE writes.
local root = "MMOCoreORB/bin/scripts/"
local function inherit(self, fields) return setmetatable(fields, {__index = self}) end
ScreenPlay, Creature = {new = inherit}, {new = inherit}
NONE, INVULNERABLE, AIENABLED, CONVERSABLE, INTERESTING, NAME_TAG, AI_STATIC = 0, 1, 2, 4, 8, 16, 32
local templates, world, data, events = {}, {}, {}, {}
local enabled, fail, nextId, outdoor, seated = false, true, 0, 0, 0
local listeners, lines, gestures = {}, {}, 0
function registerScreenPlay(k, active) assert(k == "AlderaCivilianLife" and active) end
function isZoneEnabled(z) return enabled and z == "alderaan" end
function getSceneObject(id) return world[id] end
function readData(k) return data[k] or 0 end
function writeData(k, v) data[k] = v end
function createEvent(ms, play, fn, p, args)
	assert(play == "AlderaCivilianLife" and fn == "visit" and p == nil)
	local key = assert(args:match("^%d+:(%a+):%d+:%d+$"))
	assert(not events[key], "two event chains for " .. key)
	events[key] = {ms = ms, args = args}
end

CreatureTemplates = {}
function CreatureTemplates:addCreatureTemplate(t, name) templates[name] = t end
for _, base in ipairs({"commoner", "commoner_old", "commoner_naboo", "farmer", "artisan",
	"noble", "entertainer", "businessman", "commoner_technician", "aldera_civilians"}) do
	dofile(root .. "mobile/townsperson/" .. base .. ".lua")
end

local actor = {}
local function object(fields) return setmetatable(fields, {__index = actor}) end
function actor:getObjectID() return self.id end
function actor:getZoneName() return self.zone or "alderaan" end
function actor:getParentID() return self.parent end
function actor:isBuildingObject() return self.building end
function actor:isCellObject() return self.room end
function actor:isAiAgent() return self.template ~= nil end
function actor:getCreatureTemplateName() return self.template end
function actor:isDead() return self.dead end
function actor:isInCombat() return self.combat end
function actor:setCustomObjectName(n) self.name = n end
function actor:setMoodString(m)
	self.mood = m
	if m == "npc_sitting_chair" then seated = seated + 1 end
end
function actor:addObjectFlag(flag) assert(flag == AI_STATIC) self.static = true end
function actor:getPlayersInRange(r)
	assert((self.building or self.parent == 0) and r == 16)
	return listeners
end
function actor:getDistanceTo3d(o)
	return math.sqrt((self.x-o.x)^2 + (self.h-o.h)^2 + (self.y-o.y)^2)
end
function actor:doAnimation(a) assert(#a > 0) gestures = gestures + 1 end
function spatialChat(o, s) assert(o.parent == 0) table.insert(lines, s) end
function spatialChatInCell(o, s, verb)
	assert(o.parent ~= 0 and verb == "say")
	table.insert(lines, s)
end
SceneObject = function(p) return p end
AiAgent, CreatureObject = SceneObject, SceneObject

for b, rooms in pairs({
	[110]={111,114}, [120]={121,124,129}, [343]={345,353}, [289]={291,299}, [319]={321,329},
	[420]={421,422,423}, [31]={32,36,39,41}, [18]={20,27}, [153]={154}, [81]={82,87}
}) do
	world[610000000 + b] = object{building = true}
	for _, room in ipairs(rooms) do world[610000000 + room] = object{room = true, parent = 610000000 + b} end
end
function getWorldFloor(x,y,zone) assert(x == 2328 and y == -1320 and zone == "alderaan") return 459.74 end
function spawnMobile(zone, name, timer, x, h, y, dir, parent)
	assert(zone == "alderaan" and timer == 0 and (parent == 0 or world[parent].room))
	local t = assert(templates[name], name)
	assert(name:match("^aldera_civilian_") and #t.templates > 0 and t.faction == "" and t.socialGroup == "")
	assert(t.pvpBitmask == NONE and t.baseXp == 0)
	local role = name:match("^aldera_civilian_(.*)")
	local giver = ({pilgrim=true, holographer=true, handler=true, rancher=true, astronomer=true, critic=true, envoy=true, mechanic=true, keeper=true, reporter=true})[role]
	local contact = giver or ({visitor=true, regular=true, child=true, understudy=true, stylist=true, subscriber=true, musician=true, director=true, lead=true,
		painter=true, historian=true, archivist=true, driver=true, registrar=true, coldstore=true, recorder=true,
		labtech=true, injured=true, labdroid=true, delegate=true, orchardist=true, hill=true, attache=true, secretary=true})[role]
	assert(t.conversationTemplate == (contact and "aldera_stories" or ""))
	assert(t.optionsBitmask == INVULNERABLE + (contact and CONVERSABLE or 0) + (giver and INTERESTING or 0))
	if fail and name == "aldera_civilian_keeper" then fail = false return nil end
	if parent == 0 then outdoor = outdoor + 1 end
	nextId = nextId + 1
	local p = object{id = nextId, template = name, parent = parent, x = x, h = h, y = y}
	world[nextId] = p
	return p
end

dofile(root .. "screenplays/cities/aldera_civilians.lua")
local play = AlderaCivilianLife
local function advance(key)
	local event = assert(events[key], key)
	events[key] = nil
	play:visit(nil, event.args)
	return events[key] and events[key].ms
end
local function member(key, i) return world[data["AlderaCivilianLife:" .. key .. ":" .. i]] end
local function attend(key)
	listeners = {}
	for i = 1, 6 do
		local p = member(key, i)
		if p then table.insert(listeners, object{parent = p.parent, x = p.x, h = p.h, y = p.y}) end
	end
end

play:start()
assert(not next(events) and nextId == 0)
enabled = true
local foyer = world[610000082]
foyer.parent = 610000031
play:start()
assert(nextId == 76 and not member("theater", 1))
foyer.parent = 610000081
advance("theater")
advance("springs")
assert(nextId == 79 and outdoor == 22 and seated == 28 and #lines == 0)
for i = 1, nextId do assert(world[i].name and world[i].mood and world[i].static) end
local stale = events.theater.args
events = {}
play:start()
play:visit(nil, stale)
assert(nextId == 79 and #lines == 0, "duplicate population on restart")

local keys = {}
for key in pairs(events) do table.insert(keys, key) end
assert(#keys == 30)
for _, key in ipairs(keys) do advance(key) end
assert(#lines == 0, "unsolicited speech")
attend("theater")
for _, p in ipairs(listeners) do p.parent = 610000083 end
advance("theater")
attend("theater")
for _, p in ipairs(listeners) do p.x = p.x + 40 end
advance("theater")
assert(#lines == 0, "wrong room or outside listening range")
attend("theater")
advance("theater")
assert(#lines == 1)
listeners = {}
advance("theater")
assert(#lines == 1, "continued after departure")
attend("garage")
advance("garage")
local mechanic = member("garage", 1)
world[mechanic.id] = nil
advance("garage")
assert(#lines == 2 and nextId == 79, "continued with missing partner")
listeners = {}
advance("garage")
assert(nextId == 80 and member("garage", 1) ~= mechanic)
attend("workshop")
member("workshop", 1).combat = true
advance("workshop")
assert(#lines == 2)
member("workshop", 1).combat = false

-- Walk through the real event chains. Check every exchange, room and cooldown.
local seen, total = {}, 0
math.randomseed(724)
for _, key in ipairs(keys) do
	attend(key)
	local last
	for n = 1, 40 do
		lines = {}
		local delay = advance(key)
		if #lines == 0 then
			assert(key == "clinic" or key == "family" or key == "wings" or key == "flight" or key == "summit")
			break
		end
		assert(lines[1] ~= last, "immediate repeat in " .. key)
		last = lines[1]
		if not seen[last] then seen[last] = true total = total + 1 end
		while delay < 60000 do
			assert(delay >= 3600 and delay <= 4800 and #lines < 4)
			delay = advance(key)
		end
		assert(#lines >= 2 and delay >= 120000 and delay <= 210000, key)
	end
end
assert(total == 53 and gestures > 0 and nextId == 80)
enabled = false
for _, key in ipairs(keys) do assert(not advance(key)) end
print("Aldera civilian life passed: 78 residents and one lab droid, 28 seats, 53 exchanges, restart, interruption and recovery")
