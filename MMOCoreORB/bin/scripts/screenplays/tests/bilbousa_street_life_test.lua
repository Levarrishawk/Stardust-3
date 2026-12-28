-- Standalone Lua 5.3, from the Stardust-3 root. No server or client writes.
local root = "MMOCoreORB/bin/scripts/"
local function inherit(self, t) return setmetatable(t, {__index = self}) end
ScreenPlay, Creature = {new = inherit}, {new = inherit}
NAME_TAG, NONE, INVULNERABLE, AI_STATIC = 1, 0, 2, 4
AIENABLED, AI_PATROLLING = 8, 16
CONVERSABLE, INTERESTING = 32, 64
local templates, objects, events, data, listeners = {}, {}, {}, {}, {}
local now, enabled, nextId, fail = 1000, false, 0, true
local street, city, props, said, gestures = {}, {}, {}, {}, 0
local speakers = {}
local front, vestibule, hall = 390000019, 390000020, 390000021
local cellIndex = {[0] = 0, [front] = 1, [vestibule] = 2, [hall] = 3}
local prefix = "BilbousaStreetLife:"
local function count(t) local n = 0 for _ in pairs(t) do n = n + 1 end return n end
os.time = function() return now end
math.randomseed(41)
package.loaded["managers.object.object_manager"] = {}
function registerScreenPlay(k, active) assert(_G[k] and active) end
function getSceneObject(id) return objects[id] end
function isZoneEnabled(zone) return enabled and zone == "hutta" end
function readData(k) return data[k] or 0 end
function writeData(k, v) data[k] = v end
function createEvent(ms, name, fn, p, args)
	assert(name == "BilbousaStreetLife" and fn == "visit" and not p)
	local key = assert(args:match("^%d+:(%a+):%d+:%d+$"))
	assert(not events[key], "duplicate event for " .. key)
	events[key] = {ms = ms, args = args}
end
CreatureTemplates = {}
function CreatureTemplates:addCreatureTemplate(t, k)
	assert(not templates[k])
	templates[k] = t
end
dofile(root .. "mobile/townsperson/commoner.lua")
dofile(root .. "mobile/hutta/bilbousa_residents.lua")
function includeFile(file) dofile(root .. "screenplays/" .. file) end
dofile(root .. "screenplays/cities/hutta_bilbousa_city.lua")

local actor = {}
local function object(t) return setmetatable(t, {__index = actor}) end
function SceneObject(p) return assert(p) end
CreatureObject, AiAgent = SceneObject, SceneObject
function actor:getObjectID() return self.id end
function actor:getParentID() return self.cell end
function actor:isBuildingObject() return self.building end
function actor:isCellObject() return self.room end
function actor:isAiAgent() return self.template ~= nil end
function actor:getZoneName() return self.zone or "hutta" end
function actor:getCreatureTemplateName() return self.template end
function actor:isDead() return self.dead end
function actor:isInCombat() return self.fighting end
function actor:setCustomObjectName(s) self.name = s end
function actor:setMoodString(s)
	self.homeMood = self.homeMood or s
	self.mood = s
end
function actor:getPositionX() return self.x end
function actor:getPositionY() return self.y end
function actor:updateDirection(angle) self.heading = angle self.facing = nil end
function actor:getDirectionAngle() return self.heading and math.deg(self.heading) or self.a end
function actor:faceObject(other, notify)
	assert(notify and self.cell == other.cell and self ~= other and self:getDistanceTo3d(other) <= 7)
	assert(not self.fighting and not other.fighting and not self.goal and not other.goal)
	self.facing = other
end
function actor:clearPatrolPoints() self.goal = nil end
function actor:clearCurrentPath() self.cleared = true end
function actor:setMovementState(state) assert(state == AI_PATROLLING) self.patrol = true end
function actor:setNextPosition(x, h, y, cell)
	assert(self.walks and self.patrol and self.cleared and not self.fixed and not self.goal)
	assert(not self.fighting and math.abs(cellIndex[self.cell] - cellIndex[cell]) <= 1)
	if cell == 0 then
		assert(h == 80 and x < -600)
	else
		assert(objects[cell].cell == 390000018 and self.walks and math.abs(x) < 50 and math.abs(y) < 10)
		assert(h == (cell == hall and (x == 26.8 and -0.162 or -0.895) or 0.105))
	end
	self.goal = {x = x, y = y, h = h, cell = cell}
	self.cleared = false
end
function actor:getPatrolPointsSize() return self.goal and 1 or 0 end
function actor:executeBehavior() assert(self.goal) end
function actor:addObjectFlag(f) assert(f == AI_STATIC) self.fixed = true end
function actor:getDistanceTo3d(p)
	return math.sqrt((self.x-p.x)^2 + (self.y-p.y)^2 + (self.h-p.h)^2)
end
function actor:getPlayersInRange(r)
	assert(r == 14 and (self.building or self.cell == 0))
	return listeners
end
function actor:doAnimation(s) assert(#s > 0) gestures = gestures + 1 end
function ScreenPlay:setMoodString(p, m) p:setMoodString(m) end
function spawnSceneObject(z, t, x, h, y, c, a)
	assert(z == "hutta")
	props[#props+1] = {t, x, h, y, c, a}
end
function spawnMobile(z, t, timer, x, h, y, a, c)
	assert(z == "hutta")
	local p = object{template = t, timer = timer, x = x, h = h, y = y, a = a, cell = c}
	if not t:match("^bilbousa_") then
		p.id = 10000 + #city
		city[#city+1], objects[p.id] = p, p
		return p
	end
	local spec = assert(templates[t], t)
	assert(timer == 0 and spec.pvpBitmask == NONE and spec.creatureBitmask == NONE)
	p.walks = spec.customAiMap == "cityPatrol"
	p.homeX, p.homeY = x, y
	local talks = spec.conversationTemplate == "bilbousa_tin_finch" or spec.conversationTemplate == "bilbousa_third_bell"
		or spec.conversationTemplate == "bilbousa_matter_of_interest" or spec.conversationTemplate == "bilbousa_nothing_to_declare"
		or spec.conversationTemplate == "bilbousa_black_list" or spec.conversationTemplate == "bilbousa_hutt_behind_the_curtain"
		or spec.conversationTemplate == "bilbousa_house_always_wins"
		or spec.conversationTemplate == "bilbousa_city_stories"
		or spec.conversationTemplate == "bilbousa_the_price_of_spice"
	assert(not talks or not p.walks)
	local flags = (talks and CONVERSABLE or 0) + ((t == "bilbousa_clerk" or t == "bilbousa_fitter" or t == "bilbousa_debtor" or t == "bilbousa_bookie" or t == "bilbousa_hauler"
		or t == "bilbousa_buyer" or t == "bilbousa_scrapper" or t == "bilbousa_gunner" or t == "bilbousa_courier") and INTERESTING or 0)
	assert(spec.optionsBitmask == INVULNERABLE + (p.walks and AIENABLED or 0) + flags)
	assert(spec.baseXp == 0 and #spec.lootGroups == 0)
	assert((talks or spec.conversationTemplate == "") and spec.faction == "" and spec.socialGroup == "")
	assert(spec.primaryWeapon == "none" and spec.secondaryWeapon == "none")
	assert(c == 0 or objects[c].room)
	if fail and t == "bilbousa_captain" then return nil end
	nextId = nextId + 1
	p.id, objects[nextId], street[nextId] = nextId, p, p
	return p
end
function spatialChat(p, line)
	assert(p.cell == 0 and line ~= "" and not p.goal and not p.fighting)
	speakers[#said+1] = p
	said[#said+1] = line
end
function spatialChatInCell(p, line, verb)
	assert(p.cell ~= 0 and p.cell == listeners[1].cell and verb == "say" and not p.goal)
	speakers[#said+1] = p
	said[#said+1] = line
end

local function advance(key)
	local event = assert(events[key])
	events[key] = nil
	BilbousaStreetLife:visit(nil, event.args)
	return assert(events[key])
end
local function member(key, i) return objects[data[prefix .. key .. ":" .. i]] end
local function attend(key)
	local p = assert(member(key, 1))
	listeners = {object{x = p.x, h = p.h, y = p.y, cell = p.cell}}
end

BilbousaCityScreenPlay:start()
BilbousaStreetLife:start()
assert(#city == 0 and #street == 0 and not next(events))
enabled = true
BilbousaCityScreenPlay:start()
assert(#city == 202 and #props == 93)
local function contact(name) return assert(objects[readData(prefix .. name)]) end
assert(contact("witness").x == -677.4 and contact("eastVendor").y == 1482 and contact("westVendor").y == 1443.3)
BilbousaStreetLife:start()
assert(#street == 35 and count(events) == 15)
for key in pairs(events) do advance(key) end
assert(#street == 35 and #said == 0)
fail = false
for cell, building in pairs({[front] = 390000018, [vestibule] = 390000018, [hall] = 390000018, [390000080] = 390000074}) do
	objects[cell] = object{room = true, cell = building}
	objects[building] = object{building = true}
end
advance("cantina")
advance("hotel")
advance("cargo")
assert(#street == 41 and #said == 0)
local names, walkers, initial = {}, 0, {}
for _, p in ipairs(street) do
	if p.walks then walkers = walkers + 1 end
	assert((not p.fixed) == p.walks and p.mood and p.name and not names[p.name])
	names[p.name] = true
	initial[p.id] = {}
	for k, v in pairs(p) do initial[p.id][k] = v end
end

assert(walkers == 8)

-- Partners should be within speaking range and looking at each other at spawn.
-- Core3 headings are degrees clockwise from positive Y.
for _, key in ipairs({"salvage", "hotel", "alley", "bazaar", "garage", "foodcart"}) do
	local a, b = member(key, 1), member(key, 2)
	local dx, dy = b.x - a.x, b.y - a.y
	local distance = math.sqrt(dx * dx + dy * dy)
	assert(a.cell == b.cell and a.h == b.h and distance > 1 and distance < 6, key)
	local function facing(p, sign)
		local angle = math.rad(p.a)
		return sign * (dx * math.sin(angle) + dy * math.cos(angle)) / distance
	end
	assert(facing(a, 1) > 0.95 and facing(b, -1) > 0.95, key)
end

-- A second start must reuse the roster and retire any outstanding dialogue.
attend("cargo")
local stale = advance("cargo")
assert(#said == 1)
events = {}
BilbousaStreetLife:start()
BilbousaStreetLife:visit(nil, stale.args)
assert(count(events) == 15 and #street == 41 and #said == 1)
attend("tolls")
advance("tolls")
assert(#said == 1)
now = now + 60
local function keepHome(key) data[prefix .. key .. ":wait"] = now + 60 end
keepHome("cargo")
keepHome("guild")
attend("cantina")
listeners[1].cell = 390000020
advance("cantina")
attend("cargo")
listeners[1].y = listeners[1].y + 25
advance("cargo")
attend("cargo")
listeners[1].dead = true
advance("cargo")
attend("cargo")
member("cargo", 1).fighting = true
advance("cargo")
member("cargo", 1).fighting = false
assert(#said == 1)
attend("guild")
advance("guild")
listeners = {}
assert(advance("guild").ms >= 8000 and #said == 2 and data[prefix .. "guild:nextChat"] > now)

-- Exercise every exchange, including continuations, inside the real screenplay.
local observed = 0
for key in pairs(events) do
	local seen, prev = {}, nil
	attend(key)
	for visit = 1, 50 do
		now = now + 250
		keepHome(key)
		local first = #said
		local event = advance(key)
		local chosen = data[prefix .. key .. ":last"]
		assert(chosen and chosen ~= prev and #said == first + 1)
		prev, seen[chosen] = chosen, true
		while event.ms < 8000 do
			assert(event.ms >= 3600 and event.ms <= 4600 and #said-first < 3)
			event = advance(key)
		end
		local cooldown = event.ms / 1000
		if data[prefix .. key .. ":nextChat"] then
			assert(cooldown >= 8 and cooldown <= 12)
			cooldown = data[prefix .. key .. ":nextChat"] - now
		end
		assert(cooldown >= 140 and cooldown <= 220 and #said-first >= 2)
	end
	observed = observed + count(seen)
end
assert(observed == 41 and gestures > 0 and #street == 41)
-- Advance from actual AI targets. Only the simulated engine moves a character.
local function reach(p)
	local goal = assert(p.goal)
	p.x, p.y, p.h, p.cell, p.goal = goal.x, goal.y, goal.h, goal.cell, nil
end
local function startWalk(key)
	listeners = {}
	now = now + 250
	assert(advance(key).ms == 1000)
	assert(data[prefix .. key .. ":leg"] == 1)
end

-- A walker in another cell or zone must not receive a destination or be duplicated.
listeners = {}
now = now + 250
local guard = member("auction", 3)
guard.cell = 390000021
assert(advance("auction").ms == 5000 and not member("auction", 2).goal)
guard.cell, guard.zone = 0, "talus"
assert(advance("auction").ms == 5000 and not guard.goal and #street == 41)
guard.zone = nil

-- Model a delayed escort, an AI path failure, and a reload in mid-stride.
startWalk("auction")
local lead, rear = member("auction", 2), member("auction", 3)
local left, right = member("auction", 4), member("auction", 5)
assert(lead.goal.x > left.goal.x and left.goal.x > rear.goal.x and left.goal.y > right.goal.y)
local target = rear.goal
reach(lead)
reach(left)
reach(right)
advance("auction")
assert(not lead.goal and rear.goal == target)
now = now + 31
advance("auction")
assert(rear.goal ~= target and rear.goal.x == target.x and not lead.goal)
rear.goal = nil
advance("auction")
assert(rear.goal.x == target.x)
rear.fighting = true
reach(rear)
assert(advance("auction").ms == 5000 and not lead.goal)
rear.fighting = false
local previous = events.auction
events = {}
BilbousaStreetLife:start()
BilbousaStreetLife:visit(nil, previous.args)
assert(#street == 41 and not lead.goal and count(events) == 15)
advance("auction")
assert(data[prefix .. "auction:leg"] == 2 and lead.goal and rear.goal)

-- Run actual visit timers at stops. Every line has to come from the right speaker.
local stops = {
	cargo = {
		[7] = {"door", 1, "cargo:2", 23}, [17] = {"entrance", 1, "regular", 15},
		[23] = {"floor", 2, "dancer", 15}, [28] = {"bar", 1, "barkeep", 25},
		[35] = {"gunner", 1, "cantina:1", 18}
	},
	guild = {
		[7] = {"tip", 1, "foodcart:2", 15}, [25] = {"manifest", 1, "dockhand", 23},
		[26] = {"receiver", 1, "cantina:3", 23}
	},
	alley = {
		[21] = {"eyewitness", 1, "dockhand", 23}, [22] = {"rival", 1, "cantina:2", 23},
		[39] = {"witness", 1, "witness", 15}
	},
	auction = {[3] = {"east", 3, "eastVendor", 15}, [13] = {"west", 2, "westVendor", 15}}
}
local heard = {}
local function conversation(key, stop, first)
	local name, i, tag, duration = table.unpack(stop)
	local actor, other = member(key, i), contact(tag)
	local seated = other.mood == "npc_sitting_chair"
	assert(actor.facing == other and (seated or other.facing == actor))
	if seated then assert(not other.facing) end
	if actor.cell == hall and key ~= "cargo" then advance("cantina") end
	if key == "cargo" and name ~= "door" then
		assert(actor.cell == hall and other.cell == hall and member("cargo", 3).cell == 0)
		for slot = 1, 2 do
			assert(member("cargo", slot).mood == (name == "bar" and "npc_standing_drinking" or "neutral"))
		end
		advance("cantina")
	end
	local untilTime = now + duration
	local previous = heard[name] or {}
	local choice = data[prefix .. "stop:" .. name]
	assert(choice and choice ~= previous.last)
	previous.last, previous[choice], heard[name] = choice, true, previous
	for line = 1, 3 do
		assert(#said == first + line and #said[first+line] < 110)
		local speaker = speakers[first+line]
		assert(speaker == actor or speaker == other)
		if line > 1 then assert(speaker ~= speakers[first+line-1]) end
		local ms = events[key].ms
		if line < 3 then
			assert(ms >= 3600 and ms <= 4600)
		else
			assert(now + ms / 1000 == untilTime)
		end
		now = now + math.ceil(ms / 1000)
		advance(key)
	end
	assert(now == untilTime and #said == first + 3)
	assert(data[prefix .. key .. ":reply"] == 0 and not other.facing)
	if not other.walks then assert(math.abs(math.sin(math.rad(other:getDirectionAngle() - other.a))) < 0.001) end
end

local function complete(key, slots, expected, pauses)
	local base = prefix .. key
	local pauseCount = 0
	while readData(base .. ":leg") > 0 do
		local leg = data[base .. ":leg"]
		assert(leg <= expected)
		for _, i in ipairs(slots) do
			local p = member(key, i)
			assert(p.mood == "neutral")
			reach(p)
		end
		now = now + 10
		local stop = stops[key][leg]
		if stop then
			local speaker = member(key, stop[2])
			listeners = {object{x = speaker.x, h = speaker.h, y = speaker.y, cell = speaker.cell}}
		elseif leg == expected then listeners = {} else attend(key) end
		local first = #said
		local nextEvent = advance(key)
		if data[base .. ":leg"] == leg then
			pauseCount = pauseCount + 1
			if key == "cargo" and leg == 7 then
				local captain = member(key, 1)
				assert(math.abs(captain.x + 702) < 1 and math.abs(captain.y - 1574) < 2)
			end
			if stop then
				conversation(key, stop, first)
			else
				assert(nextEvent.ms >= 5000 and nextEvent.ms <= 8000)
				now = now + nextEvent.ms / 1000
				advance(key)
			end
		end
		assert(data[base .. ":leg"] == (leg == expected and 0 or leg + 1))
		assert(#said == first + (stop and 3 or 0))
	end
	assert(pauseCount == pauses and data[base .. ":wait"] > now)
	for _, i in ipairs(slots) do
		local p = member(key, i)
		assert(not p.goal and p.cell == 0 and p.h == 80 and p.x == p.homeX and p.y == p.homeY and p.mood == p.homeMood)
		assert(math.abs(p.heading - math.rad(p.a)) < 0.001)
	end
end
complete("auction", {2, 3, 4, 5}, 18, 3)
for lap = 1, 24 do
	for _, test in ipairs({{"cargo", {1, 2}, 56, 5}, {"guild", {1}, 53, 4},
			{"alley", {1}, 43, 5}, {"auction", {2, 3, 4, 5}, 18, 3}}) do
		startWalk(test[1])
		complete(table.unpack(test))
	end
end
assert(count(heard) == 13)
for _, variants in pairs(heard) do assert(count(variants) == 4) end

-- Interrupted dialogue must not restart on the same pause or strand the walkers.
local function approach(key, slots, index)
	startWalk(key)
	for leg = 1, index do
		for _, i in ipairs(slots) do reach(member(key, i)) end
		assert(data[prefix .. key .. ":leg"] == leg)
		if leg < index then
			local event = advance(key)
			while data[prefix .. key .. ":leg"] == leg do
				now = now + event.ms / 1000
				event = advance(key)
			end
		end
	end
end
-- Drive each group through its real route up to the last bend by the booth.
-- Force both outcomes of the single encounter roll, leaving scene choices random.
local function confrontation(key, mode)
	local watch = key == "guild" and 26 or 22
	local hunter, taro, rissa = member(key, 1), member("cargo", 1), member("cargo", 2)
	approach("cargo", {1, 2}, 17)
	approach(key, {1}, watch)
	advance(key)
	now = now + 23
	assert(advance(key).ms == 3000 and not hunter.goal)
	if mode == "timeout" then
		now = now + 136
		advance(key)
		assert(hunter.goal)
	end
	for _ = 1, 60 do
		local event = advance("cargo")
		if taro.goal then reach(taro) reach(rissa) end
		if data[prefix .. "cargo:leg"] == 36 then break end
		now = now + math.ceil(event.ms / 1000)
	end
	assert(data[prefix .. "cargo:leg"] == 36 and taro.cell == hall and rissa.cell == hall)
	local before = #said
	attend("cargo")
	if mode == "absent" then listeners[1].cell = vestibule end
	if mode == "busy" then hunter.fighting = true end
	if mode == "cooldown" then data[prefix .. "warrant:next"] = now + 1 end
	local random = math.random
	math.random = function(n, m)
		if n == 2 and not m then return mode == "pass" and 2 or 1 end
		if m then return random(n, m) end
		return random(n)
	end
	local event = advance("cargo")
	math.random = random
	hunter.fighting = nil
	if mode == "talk" or mode == "interrupt" then
		assert(#said == before + 1 and speakers[#said] == hunter)
		assert(taro.facing == hunter and rissa.facing == hunter and not hunter.goal)
		assert(data[prefix .. "warrant:next"] == now + 300)
		if mode == "interrupt" then listeners = {} end
		local deadline = now + 18
		for _ = 1, 5 do
			now = now + math.ceil(event.ms / 1000)
			assert(advance(key).ms == 3000 and not hunter.goal)
			event = advance("cargo")
			if taro.goal then break end
		end
		assert(now == deadline and #said == before + (mode == "talk" and 4 or 1))
		if mode == "talk" then
			assert(speakers[before+4] == hunter)
			assert((speakers[before+2] == taro and speakers[before+3] == rissa)
				or (speakers[before+2] == rissa and speakers[before+3] == taro))
		end
	else
		assert(#said == before)
	end
	assert(taro.goal and rissa.goal and data[prefix .. "cargo:leg"] == 37)
	complete("cargo", {1, 2}, 56, 0)
	if not hunter.goal then advance(key) end
	assert(hunter.goal)
	complete(key, {1}, key == "guild" and 53 or 43, 1)
end
for _, mode in ipairs({"talk", "pass", "absent", "interrupt", "busy", "timeout", "cooldown"}) do
	confrontation("guild", mode)
	confrontation("alley", mode)
end

-- The second hunter skips a busy doorway. A missing foyer never blocks a lap.
approach("guild", {1}, 26)
advance("guild")
approach("alley", {1}, 11)
advance("alley")
assert(data[prefix .. "alley:leg"] == 34 and member("alley", 1).goal.cell == 0)
complete("alley", {1}, 43, 1)
advance("guild")
complete("guild", {1}, 53, 1)
approach("guild", {1}, 15)
local unavailable = objects[front]
objects[front] = nil
advance("guild")
assert(data[prefix .. "guild:leg"] == 38 and member("guild", 1).goal.cell == 0)
objects[front] = unavailable
complete("guild", {1}, 53, 1)
approach("alley", {1}, 12)
objects[front] = nil
advance("alley")
assert(data[prefix .. "alley:leg"] == 33 and member("alley", 1).goal.cell == 0)
objects[front] = unavailable
complete("alley", {1}, 43, 1)

local first = #said
approach("auction", {2, 3, 4, 5}, 3)
local vendor = contact("eastVendor")
listeners = {object{x = vendor.x, h = vendor.h, y = vendor.y, cell = 0}}
vendor.zone = "talus"
assert(advance("auction").ms == 15000 and #said == first)
vendor.zone = nil
now = now + 15
advance("auction")
assert(lead.goal and rear.goal and not vendor.facing)
approach("alley", {1}, 39)
attend("alley")
local witness = contact("witness")
advance("alley")
assert(#said == first + 1 and witness.facing == member("alley", 1))
objects[witness.id] = nil
now = now + 4
assert(advance("alley").ms == 11000 and #said == first + 1)
now = now + 11
advance("alley")
assert(member("alley", 1).goal and data[prefix .. "alley:reply"] == 0)
objects[witness.id] = witness
first = #said
approach("guild", {1}, 7)
attend("guild")
data[prefix .. "quiet:bank"] = now + 2
assert(advance("guild").ms == 2000 and #said == first)
now = now + 2
advance("guild")
assert(#said == first + 1)
attend("foodcart")
advance("foodcart")
assert(#said == first + 1)
listeners = {}
now = now + 4
assert(advance("guild").ms == 9000 and #said == first + 1)
now = now + 9
advance("guild")
assert(member("guild", 1).goal and not contact("foodcart:2").facing)
approach("cargo", {1, 2}, 7)
assert(advance("cargo").ms == 3000 and #said == first + 1)
now = now + 3
attend("cargo")
local callback = advance("cargo")
assert(#said == first + 2)
events = {}
BilbousaStreetLife:start()
BilbousaStreetLife:visit(nil, callback.args)
assert(count(events) == 15 and #street == 41 and #said == first + 2)
now = now + 4
assert(advance("cargo").ms == 16000 and #said == first + 2)
now = now + 16
advance("cargo")
assert(member("cargo", 1).goal and not member("cargo", 2).facing)
-- Reload between street and foyer. One pirate is still outside.
local skipper, mate = member("cargo", 1), member("cargo", 2)
reach(skipper)
reach(mate)
advance("cargo")
assert(skipper.goal.cell == front and mate.goal.cell == 0)
reach(skipper)
local pending = events.cargo
events = {}
BilbousaStreetLife:start()
BilbousaStreetLife:visit(nil, pending.args)
assert(count(events) == 15 and #street == 41 and skipper.cell == front and mate.cell == 0)
advance("cargo")
assert(not skipper.goal and mate.goal.cell == 0)
reach(mate)
advance("cargo")
assert(skipper.goal.cell == front and mate.goal.cell == front)
complete("cargo", {1, 2}, 56, 4)

-- Missing vestibule, then no audience in the hall. Either way the crew returns.
approach("cargo", {1, 2}, 7)
local missing = objects[vestibule]
objects[vestibule] = nil
advance("cargo")
now = now + 24
advance("cargo")
assert(data[prefix .. "cargo:leg"] == 50)
complete("cargo", {1, 2}, 56, 0)
objects[vestibule] = missing
startWalk("cargo")
local beforeTrip = #said
local sipped = false
for tick = 1, 130 do
	for _, p in ipairs({skipper, mate}) do if p.goal then reach(p) end end
	local cell = skipper.cell == hall and vestibule or hall
	listeners = {object{x = skipper.x, h = skipper.h, y = skipper.y, cell = cell}}
	local event = advance("cargo")
	if skipper.mood == "npc_standing_drinking" then
		assert(skipper.cell == hall and mate.mood == skipper.mood)
		sipped = true
	end
	if data[prefix .. "cargo:leg"] == 0 then break end
	now = now + math.ceil(event.ms / 1000)
end
assert(sipped and #said == beforeTrip and skipper.cell == 0 and mate.cell == 0 and not skipper.goal and not mate.goal)
assert(skipper.mood == skipper.homeMood and mate.mood == mate.homeMood)

-- A replacement joins at the previous bend and cannot send its partner ahead alone.
startWalk("cargo")
local captain, pilot = member("cargo", 1), member("cargo", 2)
reach(captain)
reach(pilot)
local px, py = pilot.x, pilot.y
advance("cargo")
local goal = pilot.goal
objects[pilot.id] = nil
reach(captain)
advance("cargo")
local replacement = member("cargo", 2)
assert(#street == 42 and replacement.x == px and replacement.y == py)
assert(not captain.goal and replacement.goal.x == goal.x and replacement.goal.y == goal.y)

local old = member("garage", 1)
objects[old.id] = nil
listeners = {}
now = now + 250
advance("garage")
advance("garage")
assert(#street == 43 and member("garage", 1).name == old.name)
enabled = false
for _, e in pairs(events) do BilbousaStreetLife:visit(nil, e.args) end
assert(#street == 43)
print("PASS Bilbousa: 202 retained, 41 ambient, 15 groups, 41 home, 39 route and 3 confrontation exchanges, 93 props, 8 walkers on 4 routes")
return city, initial, props, templates
