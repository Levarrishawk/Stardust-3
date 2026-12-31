-- Lua 5.3, from the Stardust-3 root. Exercise the real registrations with
-- mock world, clock, player and AI bindings. No live zone or database needed.
local root = "MMOCoreORB/bin/scripts/"
local templates, outfits, trees = {}, {}, {}
local prefix, mobile = "ChandrilaMonastery:", "chandrila_monastery_"
local name, hall = "ChandrilaMonastery", 149610302
local novice, master = "combat_unarmed_novice", "combat_unarmed_master"
local function count(t) local n = 0 for _ in pairs(t) do n = n + 1 end return n end
local function read(file)
	local f = assert(io.open(root .. file))
	local text = f:read("*a")
	f:close()
	return text
end
NONE, NAME_TAG, INVULNERABLE, AI_STATIC, AIENABLED, CONVERSABLE = 0, 1, 2, 4, 8, 32
AI_STATIONARY, AI_LEASHING, ENTEREDAREA, MOB_NPC, TARGET = 16, 7, 33, 1, 21
INTERESTING, NAME_GENERIC = 64, 2
function addTemplate(key, t) assert(not templates[key]) templates[key] = t end
function addOutfitGroup(key, t) assert(not outfits[key]) outfits[key] = t end
function addAiTemplate(key, t) assert(not trees[key]) trees[key] = t end
function includeFile(f)
	if f == "serverobjects.lua" or f == "chandrila/serverobjects.lua" or f == "outfits/serverobjects.lua"
			or f == "chandrila/teras_kasi_monastery.lua" or f == "outfits/chandrila_monastery_outfits.lua" then
		dofile(root .. "mobile/" .. f)
	elseif f == "chandrilaMonk.lua" then
		dofile(root .. "ai/" .. f)
	end
end
dofile(root .. "mobile/creatures.lua")
dofile(root .. "ai/templates.lua")
local tree
for _, pair in ipairs(customMap) do
	if pair[1] == "chandrilaMonk" then
		assert(#pair[2] == 1 and pair[2][1][1] == TARGET)
		tree = assert(trees[pair[2][1][2]])
	end
end
assert(tree and tree[2].name == "GetProspectFromDefenders" and tree[4].name == "CheckTargetIsValid")
assert(tree[5].name == "SetDefenderFromProspect" and #tree == 5)
local guards, contacts = 0, 0
for key, t in pairs(templates) do
	assert(t.outfit == key and outfits[key] and #outfits[key] == 1 and #outfits[key][1] >= 3)
	assert(t.pvpBitmask == NONE and t.creatureBitmask == NONE and t.faction == "" and t.socialGroup == "")
	assert(t.baseXp == 0 and not next(t.lootGroups) and not next(t.secondaryAttacks))
	local speaks = key == mobile .. "veya" or key == mobile .. "talla" or key == mobile .. "daro"
		or key == mobile .. "jori" or key == mobile .. "rellan"
	assert(t.conversationTemplate == (speaks and "chandrila_trial" or "") and t.randomNameType == NAME_TAG and #t.templates == 1)
	if t.customAiMap then
		guards = guards + 1
		assert(t.customAiMap == "chandrilaMonk" and t.optionsBitmask == AIENABLED + INVULNERABLE)
		assert(t.primaryWeapon == "unarmed_weapons" and t.baseHAM >= 100000 and #t.primaryAttacks == 5)
		for _, move in ipairs(t.primaryAttacks) do
			assert(move[1]:match("^unarmed") and not move[1]:find("spin"))
		end
	else
		if speaks then contacts = contacts + 1 end
		assert(t.optionsBitmask == INVULNERABLE + (speaks and CONVERSABLE + INTERESTING or 0) and not next(t.primaryAttacks))
	end
end
assert(guards == 6 and contacts == 5 and count(templates) == 19 and count(outfits) == 19)
dofile(root .. "mobile/chandrila/trial_of_eight.lua")
for _, fighter in ipairs({"daro", "jori", "rellan"}) do
	local t = assert(templates["chandrila_trial_" .. fighter])
	assert(t.optionsBitmask == AIENABLED + INTERESTING and t.conversationTemplate == "")
end
dofile(root .. "mobile/trainer/trainer_unarmed.lua")
dofile(root .. "screenplays/trainers/trainerData.lua")
local trainer = assert(templates.trainer_unarmed)
assert(trainer.optionsBitmask == INVULNERABLE + CONVERSABLE and trainer.conversationTemplate == "unarmedTrainerConvoTemplate")
assert(read("mobile/conversations/trainer/trainer_conv.lua"):find('createTrainerConversationTemplate("unarmedTrainerConvoTemplate", "trainer_unarmed")', 1, true))
assert(#trainerSkills.trainer_unarmed == 18 and trainerSkills.trainer_unarmed[1] == novice and trainerSkills.trainer_unarmed[2] == master)
assert(read("screenplays/screenplays.lua"):find('includeFile("cities/chandrila_monastery.lua")', 1, true))

local now, nextID, enabled, spawns, areas = 1000, 5000000000, false, 0, 0
local world, data, roster, visitors, speech = {}, {}, {}, {}, {}
local pending, area, observer
os.time = function() return now end
math.randomseed(19)
ScreenPlay = {}
function ScreenPlay:new(t) return setmetatable(t, {__index = self}) end
function registerScreenPlay(key, active) assert(key == name and active) end
function isZoneEnabled(zone) assert(zone == "chandrila") return enabled end
function readData(k) return data[k] or 0 end
function readStringData(k) return data[k] or "" end
function writeData(k, v) data[k] = v end
writeStringData = writeData
function deleteData(k) data[k] = nil end
function getSceneObject(id) return world[id] end
function SceneObject(p) assert(p) return p end
CreatureObject, PlayerObject, AiAgent = SceneObject, SceneObject, SceneObject
function createEvent(ms, key, method, p, args)
	assert(key == name and method == "tick" and not p and ms >= 1000)
	pending = {ms / 1000, args}
end
local function tick(seconds)
	local ev = assert(pending)
	pending = nil
	now = now + (seconds or ev[1])
	ChandrilaMonastery:tick(nil, ev[2])
	assert(pending)
end

local O = {}
local function object(kind, x, y, cell, id)
	nextID = nextID + 1
	local p = setmetatable({kind = kind, x = x, y = y, cell = cell or 0, id = id or nextID, zone = "chandrila",
		messages = {}, skills = {}, cooldown = {}, online = true}, {__index = O})
	world[p.id] = p
	return p
end
function O:getObjectID() return self.id end
function O:getParentID() return self.cell end
function O:getZoneName() return self.zone end
function O:getWorldPositionX() return self.x + (self.cell == hall and 6860 or 0) end
function O:getWorldPositionY() return self.y + (self.cell == hall and 5734 or 0) end
function O:isBuildingObject() return self.kind == "building" end
function O:isCellObject() return self.kind == "cell" end
function O:isPlayerCreature() return self.kind == "player" end
function O:isAiAgent() return self.kind == "npc" end
function O:isActiveArea() return self.kind == "area" end
function O:getTemplateObjectPath() return self.path end
function O:getCreatureTemplateName() return self.key end
function O:getPlayerObject() return self end
function O:isOnline() return self.online end
function O:isDead() return self.dead end
function O:isIncapacitated() return self.down end
function O:isInvisible() return self.hidden end
function O:isRidingMount() return self.riding end
function O:isInCombat() return self.defender ~= nil or self.fighting end
function O:hasSkill(skill) return self.skills[skill] end
function O:getPlayersInRange(r) assert(self:isBuildingObject() and r >= 120) return visitors end
function O:checkCooldownRecovery(key) return now >= (self.cooldown[key] or 0) end
function O:addCooldown(key, ms) self.cooldown[key] = now + ms / 1000 end
function O:sendSystemMessage(text) table.insert(self.messages, text) end
function O:addObjectFlag(flag) assert(flag == (templates[self.key].customAiMap and AI_STATIONARY or AI_STATIC)) end
function O:setMoodString(m) self.mood = m end
function O:getDistanceTo3d(p) return math.sqrt((self.x - p.x)^2 + (self.y - p.y)^2) end
function O:isInRangeOfHome() return true end
function O:getMovementState() return self.state or 0 end
function O:getMainDefender() return self.defender end
function O:getFollowObject() return self.defender end
function O:validateTarget(p) return p:isPlayerCreature() and not p.immune end
function O:checkLineOfSight(p) return self.blocked ~= p end
function O:setDefender(p)
	assert(templates[self.key].customAiMap and not p:hasSkill(novice) and not self.defender)
	assert(p.cell == self.cell or p.riding)
	self.defender = p
end
function O:stopWaiting() self.awake = true end
function O:executeBehavior() assert(self.awake) end
function O:leash(force) assert(force and self:isAiAgent()) self.defender = nil end
function O:updateDirection(angle) self.angle, self.looking = angle, nil end
function O:faceObject(p) self.looking = p end
function O:doAnimation(animation) self.animation = animation end

function spawnMobile(zone, key, respawn, x, h, y, yaw, cell)
	assert(zone == "chandrila" and templates[key] and respawn == 0)
	assert(cell == 0 and (x - 6860)^2 + (y - 5730)^2 > 16^2 or cell == hall and h == 1.92)
	local p = object("npc", x, y, cell)
	p.key, p.h, p.yaw = key, h, yaw
	if key ~= "trainer_unarmed" then roster[key:sub(#mobile + 1)] = p end
	spawns = spawns + 1
	return p
end
function spawnActiveArea(zone, template, x, h, y, radius, cell)
	assert(zone == "chandrila" and template == "object/active_area.iff" and radius == 120)
	assert(x == 6860 and h == 562 and y == 5734 and cell == 0)
	area, areas = object("area", x, y), areas + 1
	return area
end
function createObserver(event, key, method, p)
	assert(event == ENTEREDAREA and key == name and p == area)
	observer = function(obj) assert(ChandrilaMonastery[method](ChandrilaMonastery, p, obj) == 0) end
end
function spatialChat(p, text)
	assert(p.cell == 0 and p.looking)
	table.insert(speech, {p, text, now})
end
function spatialChatInCell(p, text, mode)
	assert(p.cell == hall and mode == "say" and p.looking)
	table.insert(speech, {p, text, now})
end

dofile(root .. "screenplays/cities/chandrila_monastery.lua")
local monastery = ChandrilaMonastery
monastery:start()
assert(not pending and areas == 0)
enabled = true
monastery:start()
assert(spawns == 0 and areas == 0)
local building = object("building", 6860, 5734, 0, hall - 1)
local room = object("cell", 0, 0, hall - 1, hall)
building.path = "object/building/chandrila/mothma_estate.iff"
tick()
assert(spawns == 0 and areas == 0)
building.path = "object/building/chandrila/teras_kasi_monastery.iff"
room.cell = 100
tick()
assert(spawns == 0)
room.cell = hall - 1
tick()
local stale = pending[2]
monastery:start()
local current = pending
monastery:tick(nil, stale)
assert(pending == current and areas == 1 and spawns == 22 and count(roster) == 19)
local function instructor(post, cell)
	local p = assert(world[readData(prefix .. "trainer_" .. post)])
	assert(p.key == "trainer_unarmed" and p.cell == cell)
	return p
end
local west, east, inside = instructor("west", 0), instructor("east", 0), instructor("hall", hall)
assert(west.x < 6860 and east.x > 6860 and west.h == 563.2 and east.h == 563.2)
tick(40)
assert(#speech == 0 and spawns == 22)
world[east.id] = nil
monastery:restaff()
assert(spawns == 23 and instructor("east", 0) ~= east)
assert(instructor("west", 0) == west and instructor("hall", hall) == inside)
local function attackers(p)
	local n = 0
	for _, monk in pairs(roster) do if monk.defender == p then n = n + 1 end end
	return n
end
local guest = object("player", 6857, 5615)
local healer = object("player", 6858, 5696)
local champ = object("player", 6863, 5696)
healer.skills[novice], champ.skills[novice], champ.skills[master] = true, true, true
visitors = {guest, healer, champ}
observer(roster.ama)
observer(object("pet", 6860, 5700))
observer(healer)
observer(guest)
observer(guest)
tick(1)
assert(#guest.messages == 1 and guest.messages[1]:find("Only those initiated"))
assert(healer.messages[1]:find("Welcome, initiate") and champ.messages[1] == "Master. Veya Raan is in the hall.")
tick(20)
observer(guest)
assert(#guest.messages == 1 and #healer.messages == 1 and attackers(guest) == 0)
guest.y = 5674
tick()
assert(attackers(guest) == 0)
guest.y = 5675
tick()
assert(roster.brek.defender == guest and attackers(guest) == 1 and #guest.messages == 2)
assert(attackers(healer) == 0 and attackers(champ) == 0)
-- A clear sight line with no route should not leave the first monk stuck.
tick(8)
assert(roster.rin.defender == guest and attackers(guest) == 1)
roster.rin.y = 5683
tick(8)
assert(roster.rin.defender == guest)
roster.rin.x, roster.rin.y = 6858, 5677
tick(8)
tick(8)
assert(roster.rin.defender == guest and attackers(guest) == 1)
roster.rin.x, roster.rin.y = 6863.1, 5697.2
local east = object("player", 6900, 5734)
table.insert(visitors, east)
tick()
assert(#east.messages == 1 and attackers(east) == 0)
tick(4)
assert(attackers(east) == 0)
tick()
assert(roster.talren.defender == east and attackers(guest) == 1)
guest.y = 5673
east.skills[novice] = true
tick()
assert(attackers(east) == 0 and attackers(guest) == 0)
guest.x, guest.y, guest.cell = 0, 33, hall
tick()
assert(roster.nema.defender == guest and attackers(guest) == 1)
guest.down = true
tick()
assert(not roster.nema.defender)
guest.down = false
tick(16)
assert(attackers(guest) == 0)
tick(5)
assert(roster.nema.defender == guest)
guest.online = false
tick()
assert(attackers(guest) == 0)
local arrival = object("player", 1, 27, hall)
arrival.skills[master] = true -- Master alone must not bypass the actual novice gate.
visitors = {arrival}
tick()
assert(#arrival.messages == 1 and attackers(arrival) == 0)
tick(5)
assert(roster.nema.defender == arrival)
arrival.zone = "naboo"
tick()
assert(attackers(arrival) == 0)
local rider = object("player", 6820, 5734, 12345)
rider.riding, rider.skills[novice] = true, true
visitors = {rider}
tick()
rider.skills[novice] = nil
tick()
assert(#rider.messages == 1 and attackers(rider) == 0)
roster.kesh.blocked = rider
tick(5)
assert(not roster.kesh.defender and attackers(rider) == 1)
rider.dead = true
tick()
assert(attackers(rider) == 0)
rider.dead, rider.hidden = false, true
tick(30)
assert(#rider.messages == 2 and attackers(rider) == 0)
visitors, speech = {}, {}
tick(150)
local lost = roster.lille
world[lost.id], world[area.id] = nil, nil
tick(31)
assert(areas == 2 and spawns == 24 and roster.lille ~= lost and #speech == 0)
local reader = object("player", 5, 35, hall)
reader.skills[novice] = true
visitors = {reader, healer}
writeData(prefix .. "bout", 1)
tick()
assert(#speech == 0)
deleteData(prefix .. "bout")
tick()
assert(#speech == 2 and speech[1][1].cell == 0 and speech[2][1].cell == hall)
tick(2)
assert(#speech == 2)
visitors = {reader}
tick(2)
assert(#speech == 3 and speech[3][1].cell == hall and not roster.brek.looking)
visitors = {}
tick(4)
assert(#speech == 3 and not roster.veya.looking)
-- Isolate each pair to exercise all scenes, pauses and original headings.
local seen, lines = {}, 0
for _, post in ipairs({{"brek", 0}, {"tovin", 8}, {"talla", -6}, {"jori", 0}, {"rellan", 6}, {"ama", -8}, {"veya", 0}}) do
	local first = post[1]
	local a = roster[first]
	local p = object("player", a.x + post[2], a.y, a.cell)
	p.skills[novice] = true
	visitors = {p}
	local last, choices = nil, {}
	for i = 1, 40 do
		speech = {}
		tick(150)
		assert(#speech == 1 and a.looking)
		local firstLine = speech[1][2]
		assert(firstLine ~= last)
		last, choices[firstLine] = firstLine, true
		for j = 1, 6 do tick(4) end
		assert(not a.looking and a.angle == math.rad(a.yaw))
		assert(#speech >= 3 and #speech <= 5)
		for j, line in ipairs(speech) do
			assert(line[1].cell == a.cell and (j == 1 or (line[1] ~= speech[j-1][1] and line[3] - speech[j-1][3] == 4)))
		end
		if not seen[firstLine] then seen[firstLine], lines = true, lines + #speech end
		if count(choices) == 3 then break end
	end
	assert(count(choices) == 3)
end
assert(count(seen) == 21 and lines == 82)
print("Chandrila monastery passed: 19 residents including 6 guards, 3 trainers, 5 marked contacts, 3 marked fighters, warning and access, recovery, 21 exchanges, 82 lines")
return roster, templates, outfits
