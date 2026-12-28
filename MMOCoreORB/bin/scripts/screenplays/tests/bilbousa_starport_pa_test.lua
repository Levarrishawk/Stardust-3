-- Run with Lua 5.3 from the Stardust-3 root.
local now, enabled = 1780000000000, false
local objects, memory, event, observer = {}, {}, nil, nil
local play = "sound/hutt_spaceport_pa.snd"
local stop = "sound/hutt_spaceport_pa_stop.snd"
ScreenPlay = { new = function(_, t) return t end }
function registerScreenPlay(name, active) assert(active and name == "BilbousaStarportPA" and _G[name]) end
function isZoneEnabled(name) return name == "hutta" and enabled end
function getTimestampMilli() return now end
function readData(k) return memory[k] or 0 end
function writeData(k, value) memory[k] = value end
function deleteData(k) memory[k] = nil end
function getSceneObject(id) return objects[id] end
function createEvent(ms, name, method, obj, arg)
	assert(ms == 300000 and not event and not obj and name == "BilbousaStarportPA" and method == "announce")
	event = {due = now + ms, token = arg}
end
EXITEDBUILDING = 1
function hasObserver(kind, name, method, p)
	assert(kind == EXITEDBUILDING and name == "BilbousaStarportPA" and method == "onExit")
	return observer == p
end
function createObserver(kind, name, method, p)
	assert(not hasObserver(kind, name, method, p) and p == objects[390000001])
	observer = p
end

local methods = {}
local function object(t) return setmetatable(t, {__index = methods}) end

-- Load Core3's real wrapper pool so repeated SceneObject calls rebind the same handle.
local function newHandle()
	local handle = {}
	function handle:_setObject(p) self.target = p end
	return setmetatable(handle, {__index = function(self, name)
		return function(_, ...) return self.target[name](self.target, ...) end
	end})
end
local previous = getmetatable(_G)
setmetatable(_G, {__index = function(_, name)
	if name:match("^Lua%u") then return newHandle end
end})
dofile("MMOCoreORB/bin/scripts/managers/object/object_manager.lua")
setmetatable(_G, previous)

function methods:isBuildingObject() return self.building end
function methods:isCellObject() return self.contents ~= nil end
function methods:getZoneName() return self.zone or "hutta" end
function methods:getObjectID() return self.id end
function methods:getParentID() return self.parent end
function methods:getContainerObjectsSize() return self.contents and #self.contents or 0 end
function methods:getContainerObject(i)
	assert(i >= 0 and i < self:getContainerObjectsSize(), "ArrayIndexOutOfBoundsException at " .. i)
	return self.contents[i + 1] or nil
end
function methods:isPlayerCreature() return self.messages ~= nil end
function methods:getPlayerObject() if not self.missing then return self end end
function methods:isOnline() return not self.offline end
function methods:playMusicMessage(path)
	table.insert(self.messages, path)
	if self.moveTo then self.parent = self.moveTo end
	if self.onPlay then self.onPlay() end
end
local function passenger(id, cell) return object{id = id, parent = cell, messages = {}} end
local function tick()
	local due = assert(event)
	event, now = nil, due.due
	BilbousaStarportPA:announce(nil, due.token)
	return due.token
end

dofile("MMOCoreORB/bin/scripts/screenplays/cities/bilbousa_starport_pa.lua")
local pa = BilbousaStarportPA
pa:start()
assert(not event)
enabled = true
pa:start()
pa:start()
local stale = tick() -- Missing building must not kill the timer.
pa:announce(nil, stale)
local port = object{id = 390000001, building = true}
objects[port.id] = port
local first, last, passengers = 390000002, 390000017, {}
for id = first, last do
	passengers[id] = passenger(10000000000 + id, id)
	objects[id] = object{id = id, parent = port.id, contents = {passengers[id]}}
end
local outside, other, offline, missing = passenger(1, 0), passenger(2, first), passenger(3, first), passenger(4, first)
other.zone, offline.offline, missing.missing = "tatooine", true, true
local mover = passengers[first]
mover.moveTo = last
-- A prop at index 0 has no children. Index 1 must still be read from the room.
objects[first].contents = {object{}, false, outside, other, offline, missing, mover}
table.insert(objects[last].contents, mover)
-- Another occupant leaves while the first message in this room is being sent.
local busyRoom = objects[first + 1].contents
local leaving = passenger(6, first + 1)
table.insert(busyRoom, leaving)
passengers[first + 1].onPlay = function()
	leaving.parent = 0
	table.remove(busyRoom)
end
stale = tick()
pa:announce(nil, stale)
assert(#leaving.messages == 0 and #busyRoom == 1)
assert(observer == port and #outside.messages + #other.messages + #offline.messages + #missing.messages == 0)
for _, p in pairs(passengers) do assert(#p.messages == 1 and p.messages[1] == play) end

now = now + 30000
local late = passenger(5, first)
objects[first].contents = {late}
objects[last].contents = {passengers[last]}
mover.parent = 0
assert(pa:onExit(port, mover) == 0 and mover.messages[2] == stop)
pa:onExit(port, mover)
pa:onExit(port, late)
assert(#mover.messages == 2 and #late.messages == 0)
passengers[last].offline = true
pa:onExit(port, passengers[last])
assert(#passengers[last].messages == 1)
now = now + 34279
pa:onExit(port, passengers[first + 1])
assert(#passengers[first + 1].messages == 1)
objects[first + 1].parent = 390000018
objects[first + 2] = nil
tick()
assert(late.messages[1] == play and #mover.messages == 2 and #passengers[last].messages == 1)
assert(#passengers[first + 1].messages == 1 and #passengers[first + 2].messages == 1)
assert(passengers[first + 3].messages[2] == play)
for id = first, last do objects[id] = nil end
tick()
assert(event and #late.messages == 1)
enabled = false
tick()
assert(not event)
print("Bilbousa starport PA passed: five-minute clock, 16 rooms, movement, exits, filtering and recovery")
