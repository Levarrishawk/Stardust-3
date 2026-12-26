-- Standalone Lua 5.3 from the Stardust-3 root. Exercise both real menus, the
-- story contacts and Journal against two players sharing the same terrain.
local root = "MMOCoreORB/bin/scripts/"
local f = dofile(root .. "screenplays/tests/chandrila_story_fixture.lua")
local obj, world, templates, events = f.obj, {}, {}, {}
local name, nextId, now = "ChandrilaKettle", 1000, 10000
local blocked, failSpawn, failFloor, flooded
local oldRead, oldWrite = readScreenPlayData, writeScreenPlayData
function readScreenPlayData(p, id, key)
	if id == name then return p.k[key] or "" end
	return oldRead(p, id, key)
end
function writeScreenPlayData(p, id, key, value)
	if id == name then p.k[key] = value return end
	oldWrite(p, id, key, value)
end
function registerScreenPlay(id, auto) assert(id == name and not auto) end
function getTimestamp() return now end
function writeData(k, v) f.slots[k] = v end
function deleteData(k) f.slots[k] = nil end
function getSceneObject(id) return world[id] end
function isZoneEnabled(zone) return zone == "chandrila" end
function LuaObjectMenuResponse(menu) return menu end
function getWorldFloor(x, y, zone) assert(zone == "chandrila") return failFloor and 0 or 15 end
function getSpawnArea(z, x, y, lo, hi, size, slope, force)
	assert(z == "chandrila" and (size == 20 or size == 1) and slope == 8 and force == false)
	if size == 1 and flooded then return {0, 0, 0} end
	if blocked then return {0, 0, 0} end
	if lo == 0 then assert(hi == 0) return {x, 15, y} end
	assert((lo == 175 and hi == 425) or (lo == 725 and hi == 1275))
	return {x - lo - 10, 15, y}
end
function createEvent(ms, script, fn, target, args)
	assert(ms == 60000 and script == name and fn == "checkSite" and not target)
	events[#events + 1] = args
end
function obj:getTemplateObjectPath() return self.path end
function obj:setObjectMenuComponent(c) self.menu = assert(_G[c]) end
function obj:getWorldPositionX() return self.x end
function obj:getWorldPositionY() return self.y end
function obj:hasSkill(k) return self.skill == k end
function obj:addBankCredits(n, notify) assert(notify) self.bank = self.bank + n end
function obj:setFollowObject(p) self.follow = p end
function obj:addObjectFlag(k) self.flags[k] = true end
function obj:removeObjectFlag(k) self.flags[k] = nil end
function obj:setMovementState(k) assert(k == AI_FOLLOWING) end
function obj:setAITemplate() assert(self.flags[AI_NOAIAGGRO]) end
function obj:destroyObjectFromWorld() assert(world[self.id] and not self.follow) world[self.id] = nil end
function obj:removeWaypointBySpecialType(k) self.wp[k] = nil end
function obj:addWaypoint(z, label, desc, x, h, y, color, active, notify, k)
	assert(k == "quest/chandrila_rescue_rock" and not self.wp[k] and z == "chandrila" and h == 0)
	assert(active and notify and label and desc and color == WAYPOINT_YELLOW)
	self.wp[k] = {x, y}
	return 1
end
function giveItem(bag, path, slot)
	assert(not bag.full and slot == -1 and path == "object/tangible/furniture/decorative/portable_stove.iff")
	if bag.fail then return end
	bag[#bag + 1] = setmetatable({path = path}, {__index = obj})
	return bag[#bag]
end
AI_NOAIAGGRO, AI_STATIONARY, AI_ESCORT, AI_FOLLOW, AI_FOLLOWING = 1, 2, 3, 4, 5
NAME_TAG, NONE, INVULNERABLE, AIENABLED = 1, 0, 2, 4
commoner, CreatureTemplates = Object, {}
function CreatureTemplates:addCreatureTemplate(mob, id)
	assert(mob.pvpBitmask == 0 and mob.optionsBitmask == 6 and mob.baseXp == 0 and not templates[id])
	assert(mob.templates[1]:match("^object/mobile/dressed_commoner_"))
	templates[id] = mob
end
dofile(root .. "mobile/chandrila/rescuees.lua")
local function place(x, y, h, cell)
	assert(h == 15 and cell == 0)
	nextId = nextId + 1
	local o = setmetatable({id = nextId, cell = cell, x = x, y = y, flags = {}}, {__index = obj})
	world[nextId] = o
	return o
end
function spawnSceneObject(zone, path, x, h, y, cell)
	assert(zone == "chandrila")
	assert(io.open(root .. path:gsub("%.iff$", ".lua"))):close()
	if failSpawn then return end
	local o = place(x, y, h, cell)
	o.path = path
	return o
end
function spawnMobile(zone, id, delay, x, h, y, heading, cell)
	assert(zone == "chandrila" and templates[id] and delay == 0)
	if failSpawn then return end
	local o = place(x, y, h, cell)
	o.role = id:sub(#"chandrila_" + 1)
	return o
end

dofile(root .. "screenplays/quests/chandrila_kettle.lua")
local jobs = require("screenplays.quests.chandrila_rescue_calls")
local duty, route = ChandrilaKettle, jobs[1].key
ChandrilaSecondLift:start()
local function receiver(site) return assert(world[readData("ChandrilaSecondLift:site:" .. site)]) end
local south, north = receiver("south"), receiver("north")
local function player(id, method)
	local p = f.player()
	p.stage, p.lift = method == "word" and "done_short" or "done_long", {stage = "done", method = method}
	p.id, p.k, p.bank, p.x, p.y = id, {}, 0, 0, 0
	p.book[f.marker], p.book[f.route] = {done = true}, {done = true}
	world[id] = p
	return p
end
local function object(p, slot)
	return world[readData(name .. ":" .. p.id .. ":" .. p.k.serial .. ":" .. slot)]
end
local function menu(p, o)
	local list = {}
	function list:addRadialMenuItem(n, kind, label)
		assert(not self[n] and kind == 3 and #label > 0)
		self[n] = label
	end
	o.menu:fillObjectMenuResponse(o, list, p)
	return list
end
local function selectOption(p, o, n, stale)
	if not stale then assert(menu(p, o)[n], o.label .. " missing " .. n) end
	assert(o.menu:handleObjectMenuSelect(o, p, n) == 0)
end
local function take(p, post, i)
	selectOption(p, post, 90 + i)
	assert(not menu(p, post == north and south or north)[100 + i])
	selectOption(p, post, 100 + i)
end
local function transfer(p, post)
	selectOption(p, post, 83)
	selectOption(p, post, 84)
	assert(p.k.active == "0" and not p.wp[route])
end
local a, b = player(401, "word"), player(402, "tag")
a.lift.stage = "home"
assert(not menu(a, south)[80] and not menu(a, north)[91])
selectOption(a, south, 91, true)
selectOption(a, south, 101, true)
assert(not a.k.active)
a.lift.stage = "done"
assert(menu(a, north)[70] and menu(a, north)[94] and menu(b, north)[72])
assert(not menu(a, receiver("kit"))[80])
f.open(a, "ilo", "lift_after")
f.reject(a, f.contacts.ilo, "rescue_stove")
f.click(a, "rescue_guide")
assert(a.wp[route][1] == south.x)
local function stove(p, expected)
	f.open(p, "miri", "lift_after_miri")
	f.click(p, "rescue_stove", expected)
	p.cell = 0
end
stove(a, "rescue_round")
selectOption(a, south, 101, true)
assert(not a.k.active)
blocked = true
take(a, south, 1)
blocked, flooded = false, true
take(a, south, 1)
assert(not a.k.active)
flooded, failFloor = false, true
take(a, south, 1)
failFloor, failSpawn = false, true
take(a, south, 1)
assert(not a.k.active and not a.book[route])
failSpawn = false
take(a, south, 1)
take(b, south, 1)
assert(a.k.x == b.k.x and a.k.y == b.k.y and object(a, "start") ~= object(b, "start"))
local start = object(a, "start")
selectOption(b, start, 27, true)
assert(not menu(b, start)[27] and b.k.step == "1" and not object(a, "guest"))
assert(not menu(a, north)[94] and not menu(a, south)[91])
selectOption(a, north, 104, true)
assert(a.k.active == "1")
for k, v in pairs({zone = "naboo", cell = 99, combat = true, incap = true, dead = true, distance = 7}) do
	a[k] = v
	selectOption(a, start, 27, true)
	assert(a.k.step == "1" and not menu(a, south)[80])
	a[k] = nil
	a.cell = 0
end
selectOption(a, south, 83)
assert(not menu(a, north)[84])
selectOption(a, south, 85)
selectOption(a, south, 84, true)
assert(a.k.active == "1")
transfer(a, north)
assert(not a.book[route] and a.bank == 0 and not world[start.id] and object(b, "start"))
transfer(b, south)
local skills = {scout = "outdoors_scout_novice", artisan = "crafting_artisan_novice",
	medic = "science_medic_novice", pilot = "pilot_rebel_navy_novice"}
local function resume(p, job)
	local key, step, x, y, serial, version = job.key, p.k.step, p.k.x, p.k.y, p.k.serial, p.k.version
	local old = events[#events]
	duty:playerLoggedOut(p)
	assert(not object(p, "guest"))
	p.book[key], p.wp[route] = nil, nil
	duty:playerLoggedIn(p)
	duty:checkSite(nil, old)
	assert(p.k.x == x and p.k.y == y and p.k.step == step and p.k.serial == serial and p.k.version == version)
	assert(p.wp[route] and p.book[key].live[tonumber(step)-1])
end
local function complete(p, post, i, version)
	local job, bank = jobs[i], p.bank
	take(p, post, i)
	assert(tonumber(p.k.active) == i and tonumber(p.k.version) == version and p.k.step == "1")
	assert(p.k.method == p.lift.method and tonumber(p.k.y) == post.y)
	local distance = post.x - tonumber(p.k.x)
	assert(distance == (i <= 3 and 185 or 735))
	selectOption(p, north, 81)
	selectOption(p, north, 82)
	if i == 1 then
		local old = events[#events]
		local scene = object(p, "start")
		now = now + 1801
		duty:checkSite(nil, old)
		assert(not p.wp[route] and not world[scene.id] and p.k.active == "1")
		selectOption(p, north, 82)
		duty:checkSite(nil, old)
		assert(object(p, "start") and p.wp[route])
		object(p, "a"):destroyObjectFromWorld()
		selectOption(p, north, 82)
		assert(object(p, "a"))
		selectOption(p, north, p.lift.method == "word" and 70 or 72)
		assert(p.lift.replay == "1" and menu(p, north)[81])
		p.lift.replay = "0"
	end
	local v = job.variants[version]
	local right = v[1] == 1 and "a" or "b"
	for step, task in ipairs(job.tasks) do
		local op, slot, base = task[6], task[4], 20 + step * 7
		local either = slot == "either"
		if slot == "right" or either then slot = right end
		assert(tonumber(p.k.step) == step and p.book[job.key].live[step-1] and p.wp[route])
		assert(p.bank == bank and not p.book[job.key].done)
		if op == "escort" and version == 2 then
			resume(p, job)
			local walker = object(p, "guest")
			if task[1] == "shelter" then assert(walker.y == object(p, "mid").y + 2) end
			selectOption(p, walker, base + 2)
			assert(walker.follow == p and tonumber(p.k.step) == step and not menu(p, walker)[base + 2])
		end
		local item = assert(object(p, slot), slot)
		if not either then assert(p.wp[route][1] == item.x and p.wp[route][2] == item.y) end
		local option = base
		if op == "choose" then
			local wrong = either and object(p, right == "a" and "b" or "a") or item
			selectOption(p, wrong, either and base or base + 2 - v[1])
			assert(tonumber(p.k.step) == step and p.message:find(job.wrong, 1, true))
			selectOption(p, item, base + 2)
			assert(p.message == v[2] and not menu(p, item)[base + 4])
			selectOption(p, item, base + 3)
			assert(p.message == v[p.lift.method == "word" and 3 or 4])
			p.skill = skills[job.skill]
			selectOption(p, item, base + 4)
			p.skill = nil
			assert(p.message == v[3] or p.message == v[4])
			option = either and base or base + v[1] - 1
			if i == 4 and version == 1 then failSpawn = true end
		elseif op == "escort" and version == 2 then
			function p:getDistanceTo3d(o) return o.role and 45 or 2 end
			selectOption(p, item, base)
			assert(tonumber(p.k.step) == step)
			option = base + 1
		elseif op == "ride" and version == 2 then
			option = base + 1
		elseif op == "report" then
			assert(not menu(p, item)[base + 1])
		end
		selectOption(p, item, option)
		p.getDistanceTo3d = nil
		selectOption(p, item, option, true)
		if failSpawn then
			assert(not p.wp[route] and not object(p, "east"))
			failSpawn = false
			selectOption(p, south, 82)
		end
		if op == "follow" then
			assert(item.follow == p and item.flags[AI_ESCORT])
			if version == 2 then
				p.x, p.y = 0, 0
				duty:checkSite(nil, events[#events])
				assert(not item.follow)
			end
		end
		if step == 2 then resume(p, job) end
		assert(p.book[job.key].past[step-1])
	end
	assert(p.k.active == "0" and tonumber(p.k["closed" .. i]) == version)
	assert(p.bank == bank + (i <= 3 and 150 or 400) and p.book[job.key].done)
	for slot in pairs(job.sites) do assert(not object(p, slot)) end
	assert(not p.wp[route] and p.wp[f.other] and p.book[f.other] and p.book[f.marker].done and p.book[f.route].done)
end

for _, i in ipairs({1, 4, 2, 5, 3, 6}) do
	complete(a, i % 2 == 1 and south or north, i, 1)
	if i == 3 then stove(a, "rescue_round") end
end
assert(a.bank == 1650)
a.bag.full = true
stove(a, "rescue_full")
a.bag.full, a.bag.fail = false, true
stove(a, "rescue_full")
assert(#a.bag == 0 and not a.k.stove)
a.bag.fail = false
take(a, south, 1)
assert(a.k.version == "2")
stove(a, "rescue_stove")
stove(a, "rescue_thanks")
assert(a.k.stove == "1" and #a.bag == 1 and a.bag[1].label:find("Field Stove"))
transfer(a, north)
assert(a.book[route].done and a.bank == 1650 and a.k.closed1 == "1")
for _, i in ipairs({4, 5, 6, 1, 2, 3}) do
	complete(a, i % 2 == 1 and north or south, i, 2)
end
stove(a, "rescue_thanks")
assert(#a.bag == 1 and a.bank == 3300)
local messages = {}
function a:sendSystemMessage(message) table.insert(messages, message) end
selectOption(a, north, 80)
assert(messages[1]:find("20 people returned") and messages[2] == jobs[3].thanks)
complete(b, north, 1, 1)
assert(b.bank == 150 and not b.k.stove)
for _, o in pairs(world) do assert(o.player or o.menu == ChandrilaLiftMenu) end
for k in pairs(f.slots) do assert(not k:find(name, 1, true)) end
print("Leave the Kettle On passed: 6 calls, 12 variants, both receivers, hints, handoff, isolation, recovery, rewards and replay")
