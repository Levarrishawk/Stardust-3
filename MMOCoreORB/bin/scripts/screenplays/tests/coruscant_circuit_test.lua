-- From MMOCoreORB run lua bin/scripts/screenplays/tests/coruscant_circuit_test.lua
local function file(path) return dofile("bin/scripts/" .. path) end
file("object/object.lua")
package.loaded["managers.object.object_manager"] = Object
file("screenplays/screenplay.lua")
file("screenplays/conv_handler.lua")
package.loaded["screenplays.racetracks.racetrackengine"] = file("screenplays/racetracks/racetrackengine.lua")

package.loaded["screenplays.racetracks.mounted_circuit"] = file("screenplays/racetracks/mounted_circuit.lua")
BDG_RACING_HUTTA = 148
local tracks, objects, areas, mem, timers = {}, {}, {}, {}, {}
local now, active, failAt = 1800000000000, false, 3
BDG_RACING_AGRILAT_SWAMP, BDG_RACING_KEREN_CITY, BDG_RACING_MOS_ESPA = 1, 2, 3
BDG_RACING_NARMLE_MEMORIAL, BDG_RACING_LOK_MARATHON, BDG_RACING_NASHAL_RIVER, BDG_RACING_CORUSCANT = 4, 5, 6, 147
ENTEREDAREA, ZONESWITCHED, PARENTCHANGED, WAYPOINTRACETRACK = 1, 2, 3, 4
function registerScreenPlay(name, enabled) if enabled then tracks[name] = _G[name] end end
function includeFile(path)
	if path ~= "racetracks/mosespa_podracer_patrol.lua" then file("screenplays/" .. path) end
end
function getTimestampMilli() return now end
function getTimestamp() return math.floor(now / 1000) end
function writeSharedMemory(k, v) mem[k] = v end
function readSharedMemory(k) return mem[k] or 0 end
function readStringSharedMemory(k) return mem[k] or "" end
function deleteSharedMemory(k) mem[k] = nil end
writeStringSharedMemory, deleteStringSharedMemory = writeSharedMemory, deleteSharedMemory
function writeScreenPlayData(p, t, k, v) p[t] = p[t] or {} p[t][k] = tostring(v) end
function readScreenPlayData(p, t, k) return p[t] and p[t][k] or "" end
function clearScreenPlayData(p, t) p[t] = nil end
function isZoneEnabled(zone) return active and zone == "coruscant" end
function createObserver(event, play, method, p) assert(not p[event]) p[event] = method end
function dropObserver(event, play, method, p) p[event] = nil end
function createEvent(delay, play, method, p, token) timers[#timers + 1] = {method, p, token} end

local actor = Object:new {}
function actor:getObjectID() return self.id end
function actor:getPositionX() return self.x end
function actor:getPositionY() return self.y end
function actor:isPlayerCreature() return self.player end
function actor:getPlayerObject() return self.player and self end
function actor:getWorldPositionZ() return self.z or 0 end
function actor:getZoneName() return "coruscant" end
function actor:getDistanceTo() return self.distance or 1 end
function actor:isDead() return false end
function actor:isIncapacitated() return false end
function actor:getFirstName() return "Driver" .. self.id end
function actor:sendSystemMessage(text) self.last = text end
function actor:playMusicMessage() end
function actor:isRidingMount() return self.mounted end
function actor:getParent() return self.vehicle end
function actor:isVehicleObject() return self.rider ~= nil end
function actor:getSlottedObject(key) return key == "inventory" and self or self[key] end
function actor:isContainerFullRecursive() return self.full end
function actor:hasBadge(id) return self.badges[id] == true end
function actor:awardBadge(id) assert(not self.badges[id]) self.badges[id] = true end
function actor:addWaypoint(zone, name, desc, x, z, y, color, active, notify, kind, persist)
	assert(kind == WAYPOINTRACETRACK and active and notify)
	if zone == "coruscant" then assert(persist == 0 and z == 0) end
	if zone == "hutta" then assert(persist == 0 and z == 89) self.wx, self.wy = x, y end
	self.marker = (self.marker or 0) + 1
	return self.marker
end
function actor:removeWaypoint(id) assert(self.marker == id) self.marker = nil end
function actor:removeWaypointBySpecialType(kind) self.marker = nil end
function createLoot(p, group, level, maxCondition)
	assert(level == 0 and maxCondition and not p.full)
	if p.failed then return 0 end
	p.loot[#p.loot + 1] = group
	return 123
end
local function player(id)
	local p = actor:new {id = id, player = true, badges = {}, loot = {}}
	p.vehicle = actor:new {id = 200 + id, rider = p}
	return p
end
function SceneObject(p) return assert(p) end
CreatureObject, PlayerObject, LuaConversationScreen, LuaConversationTemplate = SceneObject, SceneObject, SceneObject, SceneObject
function getSceneObject(id) return objects[id] end
function spawnActiveArea(zone, template, x, z, y, radius)
	local id = #areas + 1
	if id == failAt then failAt = nil return end
	assert(zone == "coruscant" and radius == 10)
	objects[id] = actor:new {id = id, x = x, y = y}
	areas[id] = objects[id]
	return objects[id]
end
function spawnMobile(zone, name, respawn, x, z, y)
	assert(name == "coruscant_race_coordinator" and x == -5749 and y == -5039 and not objects[20])
	objects[20] = actor:new {id = 20}
	return objects[20]
end
local template, droid, huttaTemplate, huttaDroid
function addConversationTemplate(name, t)
	if name == "hutta_conversationtemplate" then assert(not huttaTemplate) huttaTemplate = t return end
	assert(name == "coruscant_conversationtemplate")
	template = t
end
function addTemplate(name, t)
	if name == "hutta_race_coordinator" then assert(not huttaDroid) huttaDroid = t return end
	assert(name == "coruscant_race_coordinator")
	droid = t
end
local loadScreenplay = includeFile
function includeFile(path)
	if path == "conversation.lua" or path == "serverobjects.lua" or path == "misc/serverobjects.lua"
		or path == "conversations.lua" or path:match("coruscantracecoordinator.lua$") or path:match("/coruscantconversation.lua$")
		or path:match("huttaracecoordinator.lua$") or path:match("/huttaconversation.lua$") then
		file("mobile/" .. path)
	end
end
INVULNERABLE, CONVERSABLE, INTERESTING = 1, 2, 4
file("mobile/creatures.lua")
assert(droid.optionsBitmask == 7 and droid.conversationTemplate == "coruscant_conversationtemplate")
includeFile = loadScreenplay
function ConvoTemplate:getScreen(id)
	for _, screen in ipairs(self.screens) do if screen.id == id then return screen end end
	error("Missing race conversation " .. id)
end
function ConvoScreen:getScreenID() return self.id end
for _, screen in ipairs(template.screens) do
	for _, choice in ipairs(screen.options) do template:getScreen(choice[2]) end
end
file("screenplays/racetracks/racetracks.lua")
local c, h = assert(tracks.coruscant_racetrack_screenplay), assert(_G[template.luaClassHandler])
c:start()
assert(#areas == 0)
active = true
c.trackConfig.badgeToAward = nil
c:start()
assert(#areas == 0)
c.trackConfig.badgeToAward = 147
c:start()
assert(#areas == 2 and timers[1][1] == "start" and not objects[20])
c:start()
c:start()
assert(#areas == 5 and objects[20])
local function talk(p, action)
	return h:runScreenHandlers(template, p, objects[20], 0, template:getScreen(action)).id
end
local function gate(p, i)
	now = now + 5000
	assert(c:enteredWaypoint(areas[i], p) == 0)
end
local function start(p)
	assert(talk(p, "ready") == "ready")
	p.mounted = true
	gate(p, 5)
	assert(p.CORURACE.waypoint == "1")
end
local function finish(p)
	for i = 1, 5 do gate(p, i) end
	assert(not p.marker and not p.CORURACE and not p[PARENTCHANGED] and not p[ZONESWITCHED])
end
local p, q = player(31), player(32)
assert(h:getInitialScreen(p, objects[20], template).id == "hello")
assert(h:getInitialScreen(p, areas[1], template).id == "closed")
p.distance = 15
assert(talk(p, "ready") == "closed")
p.distance = 2
talk(p, "ready")
gate(p, 5)
p.mounted = true
p.vehicle.rider = q
gate(p, 5)
assert(p.CORURACE.waypoint == "0" and talk(p, "ready") == "waiting")
p.vehicle.rider = p
talk(p, "cancelled")
assert(not p.marker)
start(p)
local timeout = p.CORURACE.deadline
gate(p, 2)
p.z = 15
gate(p, 1)
p.z = 0
assert(p.CORURACE.waypoint == "1")
c:leftVehicle(p)
start(p)
c:expire(p, timeout)
assert(p.marker)
p.vehicle.id = 888
gate(p, 1)
assert(not p.marker)
start(p)
c:leftZone(p)
start(p)
c:endSession(p)
start(p)
now = now + 3600000
c:expire(p, p.CORURACE.deadline)
assert(not p.marker)
start(p)
start(q)
assert(c:enteredWaypoint(areas[5], p.vehicle) == 0)
q.full = true
finish(q)
finish(p)
assert(q.badges[147] and #q.loot == 0 and not p.badges[147])
q.full, q.failed = false, true
talk(q, "personal")
assert(#q.loot == 0)
q.failed = false
talk(q, "personal")
talk(q, "personal")
assert(#q.loot == 1 and q.loot[1] == "coruscant_lower")
start(p)
finish(p)
assert(#p.loot == 0 and mem["CORURACE.recordtime.1"] == 25000)
now = (math.floor((getTimestamp() - 79800) / 86400) * 86400 + 79800 + 86400) * 1000 - 1000
talk(p, "board")
assert(mem["CORURACE.recordtime.1"] == 25000)
now = now + 1000
talk(p, "board")
assert(not mem["CORURACE.recordtime.1"] and not mem["CORURACE.recordholder.1"])
start(p)
finish(p)
assert(#p.loot == 1 and p.loot[1] == "coruscant_lower")
assert(p["CORURACE.STATS"].PersonalRecordTime == "25000")

for name, group in pairs({agrilatswamp = "agrilatswamp", keren = "keren_track", mosespa = "mos_espa",
	narmle = "narmle_track", lok = "lok_track", nashal = "nashal_track"}) do
	local t = assert(tracks[name .. "_racetrack_screenplay"])
	local r = player(33)
	t:startRacing(r)
	now = now + 30000
	t:finalWaypoint(nil, r)
	assert(r.badges[t.trackConfig.badgeToAward] and #r.loot == 1 and r.loot[1] == group)
	t:checkServerRecordTime(r, 20000)
	assert(#r.loot == 1)
	local veteran = player(34)
	veteran.badges[t.trackConfig.badgeToAward] = true
	t:checkServerRecordTime(veteran, 19000)
	assert(#veteran.loot == 0)
end
local items, groups = {}, {}
function addLootItemTemplate(name, item) assert(not items[name]) items[name] = item end
function addLootGroupTemplate(name, group) assert(not groups[name]) groups[name] = group end
function includeFile(path)
	if path:match("^groups/race_tracks/") or path:match("^items/deed/vehicle_deed/") then
		file("loot/" .. path)
	end
end
file("loot/items.lua")
file("loot/groups.lua")
local expected = {
	bilbousa = "landspeeder_desert_skiff_deed",
	agrilatswamp = "swamp_speeder_deed", keren_track = "speeder_ric_920_deed",
	mos_espa = "podracer_anakin_deed", narmle_track = "hover_chair_deed",
	lok_track = "speeder_stap_deed", nashal_track = "hoverlifter_speeder", coruscant_lower = "flare_s_swoop",
}
for name, deed in pairs(expected) do
	local entries = assert(groups[name]).lootItems
	assert(#entries == 1 and entries[1].weight == 10000000)
	local item = assert(items[entries[1].itemTemplate])
	assert(item.directObjectTemplate == "object/tangible/deed/vehicle_deed/" .. deed .. ".iff")
	-- VehicleDeed reads hit_points. LootAttributeType::UNIFORM is 1.
	local hp = item.craftingValues[1]
	assert(hp[1] == "hit_points" and hp[2] == 10000 and hp[3] == 25000 and hp[4] == 0 and hp[6] == 1)
end

-- The Bilbousa coordinator stands inside the finish. The first mount must not cancel the lap.
local b = assert(tracks.bilbousa_circuit_screenplay)
local bh = assert(_G[huttaTemplate.luaClassHandler])
assert(huttaDroid.optionsBitmask == 7 and huttaDroid.conversationTemplate == "hutta_conversationtemplate")
for _, screen in ipairs(huttaTemplate.screens) do
	for _, choice in ipairs(screen.options) do huttaTemplate:getScreen(choice[2]) end
end
local route = {{1271,1363}, {-2,1985}, {-563,996}, {-3,643}, {380,627}}
local gates = {}
function spawnActiveArea(zone, path, x, z, y, radius)
	local i = #gates + 1
	assert(zone == "hutta" and radius == 20 and x == route[i][1] and y == route[i][2])
	gates[i] = actor:new {id = 100 + i, x = x, y = y}
	objects[100 + i] = gates[i]
	return gates[i]
end
function spawnMobile(zone, name, respawn, x, z, y, heading)
	assert(zone == "hutta" and name == "hutta_race_coordinator" and not objects[120])
	assert(x == 380 and z == 83 and y == 627 and heading == 35)
	objects[120] = actor:new {id = 120}
	return objects[120]
end
AiAgent = SceneObject
function getTerrainHeight(obj, x, y) return 89 end
function actor:teleport(x, z, y, cell) assert(x == 380 and y == 627 and cell == 0) self.z = z end
function actor:setHomeLocation(x, z, y, cell) assert(x == 380 and y == 627 and not cell) self.homeZ = z end
b:start()
assert(#gates == 0)
function isZoneEnabled(zone) return zone == "hutta" end
function actor:getZoneName() return "hutta" end
b:start()
b:start()
assert(#gates == 5 and objects[120].z == 89 and objects[120].homeZ == 89)
local function enter(r, action)
	return bh:runScreenHandlers(huttaTemplate, r, objects[120], 0, huttaTemplate:getScreen(action)).id
end
local function pass(r, i)
	now = now + 5000
	assert(b:enteredWaypoint(gates[i], r) == 0)
end
local function signUp(r)
	r.mounted = false
	assert(enter(r, "ready") == "ready")
	assert(tonumber(r.HUTTARACE.starttime) == now and r.HUTTARACE.waypoint == "1")
	assert(r.wx == 1271 and r.wy == 1363 and r[PARENTCHANGED] and r[ZONESWITCHED])
	assert(enter(r, "ready") == "waiting")
	assert(b:leftVehicle(r, r.vehicle) == 0)
	r.mounted = true
	assert(tonumber(r.HUTTARACE.vehicle) == r.vehicle.id)
end
local function done(r)
	assert(not r.marker and not r.HUTTARACE and not r[PARENTCHANGED] and not r[ZONESWITCHED])
end
local function lap(r)
	for i = 1, 5 do
		assert(r.wx == route[i][1] and r.wy == route[i][2])
		pass(r, i)
	end
	done(r)
end
local r = player(40)
r.z = 89
assert(bh:getInitialScreen(r, objects[120], huttaTemplate).id == "hello")
assert(bh:getInitialScreen(r, objects[20], huttaTemplate).id == "closed")
assert(enter(r, "ready") == "ready")
pass(r, 1)
done(r)
signUp(r)
pass(r, 5)
pass(r, 2)
assert(r.HUTTARACE.waypoint == "1" and not r.badges[148])
b:leftVehicle(r)
done(r)
signUp(r)
enter(r, "cancelled")
done(r)
signUp(r)
b:leftZone(r)
done(r)
signUp(r)
b:endSession(r)
done(r)
signUp(r)
now = now + 3600000
b:expire(r, r.HUTTARACE.deadline)
done(r)
signUp(r)
r.full = true
lap(r)
assert(r.badges[148] and #r.loot == 0 and mem["HUTTARACE.recordtime.1"] == 25000)
assert(r["HUTTARACE.STATS"].PersonalRecordTime == "25000")
r.full = false
enter(r, "personal")
enter(r, "personal")
assert(#r.loot == 1 and r.loot[1] == "bilbousa")
-- A previous 1312 winner must be able to win Hutta, but a tie does not pay.
signUp(p)
lap(p)
assert(not p.badges[148] and #p.loot == 1)
now = now + 86400000
enter(p, "board")
assert(not mem["HUTTARACE.recordtime.1"] and mem["CORURACE.recordtime.1"] == 25000)
signUp(p)
lap(p)
assert(p.badges[147] and p.badges[148] and #p.loot == 2 and p.loot[2] == "bilbousa")
b:checkServerRecordTime(p, 24000)
assert(#p.loot == 2)
print("Level 1312, Bilbousa Circuit and eight record rewards passed")
