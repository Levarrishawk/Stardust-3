-- Run from the Stardust-3 root with Lua 5.1 or newer.
local root = "MMOCoreORB/bin/scripts/"
local function inherit(self, value) return setmetatable(value, { __index = self }) end
ScreenPlay, Creature, conv_handler = { new = inherit }, { new = inherit }, { new = inherit }
NAME_GENERIC, NAME_STORMTROOPER, NAME_TAG = 1, 2, 0
NONE, ATTACKABLE, PACK, AIENABLED, CONVERSABLE, UPRIGHT = 0, 1, 2, 4, 8, 0

local objects, shared, events, templates = {}, {}, {}, {}
local enabled, now, nextID, mobileSpawns = { hutta = true }, 1000, 500000000, 0
local assertions = 0
local function check(value, message)
	assert(value, message)
	assertions = assertions + 1
end

function registerScreenPlay() end
function includeFile(file) dofile(root .. "screenplays/" .. file) end
function isZoneEnabled(zone) return enabled[zone] or false end
function getTimestamp() return now end
function getSceneObject(id) return objects[id] end
function readData(key) return shared[key] or 0 end
function writeData(key, value) shared[key] = value end
function printLuaError(message) error(message) end
function readScreenPlayData(player, screenplay, key) return player.data[screenplay .. ":" .. key] or "" end
function writeScreenPlayData(player, screenplay, key, value) player.data[screenplay .. ":" .. key] = value end
function deleteScreenPlayData(player, screenplay, key) player.data[screenplay .. ":" .. key] = nil end
function createEvent(delay, screenplay, callback, player, args)
	events[#events + 1] = { delay = delay, screenplay = screenplay, callback = callback, player = player, args = args }
end
SceneObject, CreatureObject, LuaObjectMenuResponse = function(object) return object end,
		function(object) return object end, function(object) return object end

local objectMethods = {}
function objectMethods:isPlayerCreature() return self.player == true end
function objectMethods:isCellObject() return self.cell == true end
function objectMethods:getZoneName() return self.zone end
function objectMethods:getParentID() return self.parent end
function objectMethods:getObjectID() return self.id end
function objectMethods:getTemplateObjectPath() return self.template end
function objectMethods:getPlayersInRange(range)
	local players = {}
	for _, object in pairs(objects) do
		if object.player and object.zone == self.zone then players[#players + 1] = object end
	end
	return players
end
function objectMethods:isInRangeWithObject(other, range) return not self.far and range == 4 end
function objectMethods:isDead() return self.dead == true end
function objectMethods:isIncapacitated() return self.incapacitated == true end
function objectMethods:getHAM(attribute) return self.ham[attribute] or 0 end
function objectMethods:setHAM(attribute, value) self.ham[attribute] = value end
function objectMethods:setPosture(value) self.posture, self.incapacitated = value, false end
function objectMethods:setDirectionalHeading(value) self.heading = value end
function objectMethods:setCustomObjectName(value) self.name = value end
function objectMethods:setObjectMenuComponent(value) self.menu = value end
function objectMethods:setMoodString(value) self.mood = value end
function objectMethods:sendSystemMessage(message) self.messages[#self.messages + 1] = message end
function objectMethods:getCashCredits() return self.cash end
function objectMethods:getBankCredits() return self.bank end
function objectMethods:subtractCashCredits(value) self.cash = self.cash - value end
function objectMethods:subtractBankCredits(value) self.bank = self.bank - value end
function objectMethods:addCashCredits(value) self.cash = self.cash + value end
function objectMethods:addBankCredits(value) self.bank = self.bank + value end
function objectMethods:switchZone(zone, x, z, y, parent)
	if self.failTransfer then return end
	local oldCell = objects[self.parent]
	if oldCell then
		for index = #oldCell.contents, 1, -1 do
			if oldCell.contents[index] == self then table.remove(oldCell.contents, index) end
		end
	end
	self.zone, self.x, self.z, self.y, self.parent = zone, x, z, y, parent
	local newCell = objects[parent]
	if newCell then newCell.contents[#newCell.contents + 1] = self end
end
local function newObject(zone, parent)
	nextID = nextID + 1
	local object = setmetatable({ id = nextID, zone = zone, parent = parent or 0, contents = {},
			data = {}, ham = {}, messages = {}, cash = 10000, bank = 200000 }, { __index = objectMethods })
	objects[object.id] = object
	return object
end
local function newPlayer(zone)
	local player = newObject(zone or "hutta")
	player.player = true
	return player
end
function spawnSceneObject(zone, template, x, z, y, parent, heading)
	local object = newObject(zone, parent)
	object.template, object.x, object.z, object.y, object.heading = template, x, z, y, heading
	objects[parent].contents[#objects[parent].contents + 1] = object
	return object
end
function spawnMobile(zone)
	mobileSpawns = mobileSpawns + 1
	return newObject(zone)
end
CreatureTemplates = {}
function CreatureTemplates:addCreatureTemplate(template, name) templates[name] = template end

dofile(root .. "mobile/faction/imperial/stormtrooper.lua")
dofile(root .. "mobile/faction/imperial/city_authority_stormtrooper.lua")
dofile(root .. "mobile/tatooine/hutt_compound_guard.lua")
dofile(root .. "mobile/hutta/city_authority_hutt_security.lua")
local security = templates.city_authority_hutt_security
check(security.templates == hutt_compound_guard.templates, "compound guard appearance")
for _, field in ipairs({ "level", "chanceHit", "damageMin", "damageMax", "baseHAM", "baseHAMmax", "armor" }) do
	check(security[field] == city_authority_stormtrooper[field], field .. " matches response trooper")
end
for index = 1, 9 do check(security.resists[index] == 95, "response resistance") end

dofile(root .. "screenplays/cities/city_authority.lua")
dofile(root .. "screenplays/cities/city_authority_warden_conv_handler.lua")
local authority = CityAuthorityScreenPlay
check(#authority.huttaPrison.cells == 8, "eight cells")
local building = newObject("hutta")
objects[building.id] = nil
building.id = authority.huttaPrison.buildingID
objects[building.id] = building
for _, spec in ipairs(authority.huttaPrison.cells) do
	local cell = newObject("hutta", authority.huttaPrison.buildingID)
	objects[cell.id] = nil
	cell.id, cell.cell = spec.cellID, true
	objects[cell.id] = cell
end
authority:start()
check(mobileSpawns == 0, "Hutta intercoms work with Coruscant disabled")
local intercoms = {}
for _, spec in ipairs(authority.huttaPrison.cells) do
	local intercom = objects[readData(authority.screenplayName .. ":huttaIntercom:" .. spec.cellID)]
	check(intercom and intercom.parent == spec.cellID and intercom.menu == "CityAuthorityHuttaIntercom", "cell intercom")
	intercoms[#intercoms + 1] = intercom
end
local priorID = nextID
authority:start()
check(nextID == priorID, "restarting screenplay does not duplicate intercoms")

local inmates, usedCells = {}, {}
for index = 1, 8 do
	local player = newPlayer()
	authority:completeArrest(player, "surrender", true, "hutta")
	check(player.parent >= 390000181 and player.parent <= 390000188 and not usedCells[player.parent], "empty cells fill first")
	usedCells[player.parent] = true
	check(authority:getReleaseFine(player) == 30000 and authority:getRemainingSentence(player) == 86400, "Hutt surrender terms")
	check(authority:getCustodyZone(player) == "hutta" and player.ham[0] == 1 and player.posture == UPRIGHT, "stored custody and restored HAM")
	inmates[index] = player
end
local overflow = newPlayer()
authority:completeArrest(overflow, "murder", true, "hutta")
check(overflow.parent == inmates[1].parent and overflow.x ~= inmates[1].x, "full prison uses verified overflow spot")
check(authority:getReleaseFine(overflow) == 150000 and authority:getRemainingSentence(overflow) == 604800, "Hutt murder terms")

local incapacitated = newPlayer()
incapacitated.incapacitated = true
authority:arrestPlayer(incapacitated, "escalation", false, "hutta")
local event = events[#events]
check(event.delay == 1000 and event.args == "escalation|hutta", "delayed arrest carries original jurisdiction")
incapacitated.zone = "coruscant"
authority[event.callback](authority, incapacitated, event.args)
check(incapacitated.zone == "hutta" and authority:getReleaseFine(incapacitated) == 75000, "Hutta routing survives delayed source change")
check(authority:getRemainingSentence(incapacitated) == 172800, "Hutt escalation duration")

local inmate, intercom = inmates[1], intercoms[1]
check(authority:canUseHuttaIntercom(intercom, inmate), "inmate can use own cell intercom")
check(not authority:canUseHuttaIntercom(intercoms[2], inmate), "other cell intercom rejected")
inmate.far = true
check(not authority:canUseHuttaIntercom(intercom, inmate), "remote intercom use rejected")
inmate.far = false
local menu = { rows = {} }
function menu:addRadialMenuItem(id, parent, label) self.rows[id] = label end
CityAuthorityHuttaIntercom:fillObjectMenuResponse(intercom, menu, inmate)
check(menu.rows[20] and not menu.rows[21], "serving sentence only offers information")
CityAuthorityHuttaIntercom:handleObjectMenuSelect(intercom, inmate, 20)
check(inmate.messages[#inmate.messages]:find("30000", 1, true), "intercom reports fine")
local cash, bank = inmate.cash, inmate.bank
CityAuthorityHuttaIntercom:handleObjectMenuSelect(intercom, inmate, 21)
check(inmate.cash == cash and inmate.bank == bank and inmate.parent == intercom.parent, "forged early release does not charge or release")

-- Emulate reloading the screenplay while the persisted sentence remains on the character.
dofile(root .. "screenplays/cities/city_authority.lua")
authority = CityAuthorityScreenPlay
now = now + 86400
menu.rows = {}
CityAuthorityHuttaIntercom:fillObjectMenuResponse(intercom, menu, inmate)
check(menu.rows[21] and authority:getCustodyZone(inmate) == "hutta", "release state survives screenplay reload")
inmate.cash, inmate.bank = 1000, 1000
local released = authority:releasePlayer(inmate)
check(not released and inmate.cash == 1000 and inmate.bank == 1000, "insufficient credits preserve sentence")
inmate.cash, inmate.bank, inmate.failTransfer = 10000, 20000, true
released = authority:releasePlayer(inmate)
check(not released and inmate.cash == 10000 and inmate.bank == 20000 and authority:getSentenceEnd(inmate) > 0,
		"failed release refunds both accounts and preserves sentence")
inmate.failTransfer = false
CityAuthorityHuttaIntercom:handleObjectMenuSelect(intercom, inmate, 21)
check(inmate.zone == "hutta" and inmate.parent == 0 and inmate.x == -767 and inmate.y == 1418, "release reaches palace frontage")
check(inmate.cash == 0 and inmate.bank == 0 and authority:getSentenceEnd(inmate) == 0, "fine paid once and sentence cleared")
CityAuthorityHuttaIntercom:handleObjectMenuSelect(intercom, inmate, 21)
check(inmate.cash == 0 and inmate.bank == 0, "stale release action cannot charge twice")

enabled.coruscant = true
local imperialCapture = newPlayer("hutta")
imperialCapture.incapacitated = true
authority:arrestPlayer(imperialCapture, "escalation", false, "coruscant")
event = events[#events]
authority[event.callback](authority, imperialCapture, event.args)
check(imperialCapture.zone == "coruscant" and imperialCapture.parent == 37002253,
		"Imperial containment captures on Hutta reach Coruscant")
check(authority:getReleaseFine(imperialCapture) == 50000 and authority:getRemainingSentence(imperialCapture) == 172800,
		"Imperial containment uses standard escalation terms")
local imperialMurderCapture = newPlayer("hutta")
imperialMurderCapture.incapacitated = true
authority:arrestPlayer(imperialMurderCapture, "murder", false, "coruscant")
event = events[#events]
authority[event.callback](authority, imperialMurderCapture, event.args)
check(authority:getCustodyZone(imperialMurderCapture) == "coruscant" and
		authority:getReleaseFine(imperialMurderCapture) == 100000 and
		authority:getRemainingSentence(imperialMurderCapture) == 604800,
		"Imperial containment preserves murder charges with Coruscant fines")

local legacy = newPlayer("coruscant")
authority:completeArrest(legacy, "surrender", true)
check(legacy.parent == 37002253 and authority:getReleaseFine(legacy) == 20000, "legacy arrest defaults to Coruscant")
deleteScreenPlayData(legacy, authority.screenplayName, "sentenceZone")
now = now + 86400
released = authority:releasePlayer(legacy)
check(released and legacy.zone == "coruscant" and legacy.parent == 0 and legacy.x == -121,
		"preexisting sentence without jurisdiction still releases on Coruscant")

local failed = newPlayer()
failed.failTransfer = true
authority:completeArrest(failed, "murder", true, "hutta")
check(authority:getSentenceEnd(failed) == 0, "failed admission never writes a sentence")
print("City authority Hutta regression passed (" .. assertions .. " checks).")
