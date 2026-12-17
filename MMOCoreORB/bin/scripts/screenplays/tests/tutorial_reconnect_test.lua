-- Run from MMOCoreORB with luajit bin/scripts/screenplays/tests/tutorial_reconnect_test.lua
package.loaded["managers.object.object_manager"] = {}
ScreenPlay = { new = function(_, screenplay) return screenplay end }
function registerScreenPlay() end
function SceneObject(object) return object end
BuildingObject, CreatureObject, PlayerObject = SceneObject, SceneObject, SceneObject
OPEN, MOVEOUT = 1, 2
EXITEDBUILDING, PARENTCHANGED, CHAT, NEWBIETUTORIALHOLOCRON, NEWBIEOPENINVENTORY, NEWBIECLOSEINVENTORY = 1, 2, 3, 4, 5, 6

local data = {}
function readData(key) return data[key] or 0 end
function writeData(key, value) data[key] = value end
function deleteData(key) data[key] = nil end
function readStringVectorSharedMemory(key) return data[key] or {} end
writeStringVectorSharedMemory, deleteStringVectorSharedMemory = writeData, deleteData
function readScreenPlayData(player, _, key) return player[key] or "" end
function hasObserver(event, _, name, object) return object.observers[event] == name end
function createObserver(event, _, name, object)
	assert(not object.observers[event], "Duplicate observer " .. name)
	object.observers[event] = name
end
function cancelEvent(_, name, object) object.events[name] = nil end
function createEvent(delay, _, name, object, _)
	assert(not object.events[name], "Duplicate event " .. name)
	object.events[name] = delay
end

local player = { observers = {}, events = {}, novice = true }
function player:getObjectID() return 10 end
function player:isPlayerCreature() return true end
function player:getParentID() return self.hall and 11 or 0 end
function player:getRootParent() return self.hall end
function player:getPlayerObject() return self end
function player:getStarterProfession() return "science_medic" end
function player:hasSkill(name) return self.novice and name == "science_medic_novice" end
function player:surrenderSkill(name) assert(self:hasSkill(name)) self.novice = false end
function player:sendNewbieTutorialEnableHudElement() end
function player:sendNewbieTutorialRequest(name) self.request = name end
local objects = { [player:getObjectID()] = player }
function getSceneObject(id) return objects[id] end

local hall = {}
function hall:getObjectID() return self.id end
function hall:isBuildingObject() return true end
function hall:getServerObjectCRC() return 3369536646 end
function hall:getNamedCell(room) if room == "r2" or room == "r9" then return self end end
function hall:getZoneName() return "tutorial" end
function hall:getTotalCellNumber() self.checked = true return 0 end
function hall:destroyObjectFromWorld() assert(not self.destroyed) self.destroyed = true end
local function newHall(id)
	return setmetatable({ id = id, events = {}, observers = {} }, { __index = hall })
end

local drums, kits, trainers, drum = 0, 0, {}, {}
function drum:getObjectID() return self.id end
function drum:getRootParent() return self.hall end
function drum:getContainerObjectsSize() return #self.items end
function drum:getContainerObject(i) return self.items[i + 1] end
function drum:clearContainerDefaultAllowPermission() end
function drum:setContainerAllowPermission() end
function drum:setContainerInheritPermissionsFromParent() end
function drum:setContainerComponent() end
function spawnSceneObject()
	drums = drums + 1
	local obj = setmetatable({ id = drums + 100, hall = player.hall, items = {} }, { __index = drum })
	objects[obj.id] = obj
	return obj
end
function giveItem(container, template, slot)
	assert(slot == -1)
	local id = container.id * 10 + #container.items
	table.insert(container.items, {
		getObjectID = function() return id end,
		getTemplateObjectPath = function() return template end,
	})
end
function addStartingItemsInto(_, container)
	kits = kits + 1
	giveItem(container, "first", -1)
	giveItem(container, "second", -1)
end
function spawnMobile(_, name)
	if name:match("^trainer_") then table.insert(trainers, name) end
end

dofile("bin/scripts/screenplays/tutorial/tutorial.lua")
local tutorial, first = TutorialScreenPlay, newHall(20)
player.hall = first
tutorial:start(player)
assert(not player.novice and kits == 1 and trainers[1] == "trainer_medic")
assert(player.events.handleRoomOne == 2000)
player.events.handleRoomOne = nil
tutorial:start(player)
assert(player.events.handleRoomOne == 2000)
player.events.handleRoomOne = nil
player.observers[CHAT] = "chatEvent"

-- The cell is restored before clientReady, possibly while cleanup is already running.
player.hall = nil
assert(tutorial:onExitTutorial(first, player) == 0)
assert(first.events.clearPlayers == 10000 and first.events.destroyTutorial == 20000)
player.hall = first
tutorial:clearPlayers(first)
tutorial:destroyTutorial(first)
assert(not first.checked and not first.destroyed)
player.observers[PARENTCHANGED] = nil
tutorial:start(player)
tutorial:start(player)
assert(next(first.events) == nil and drums == 1 and kits == 1 and #trainers == 1)
assert(player.observers[PARENTCHANGED] == "changedRoomEvent" and player.request == "chatbox")
assert(not player.events.handleRoomOne)
player.observers[CHAT], player.r1Complete = nil, "1"
player.observers[NEWBIEOPENINVENTORY] = "openInventoryEvent"
tutorial:start(player)
assert(player.request == "openInventory")
player.observers[NEWBIEOPENINVENTORY] = nil

-- Leave one issued item and an unrelated object in the drum.
local original = objects[readData("10:tutorial:roomTwoDrum")]
giveItem(original, "unrelated", -1)
table.remove(original.items, 1)

-- A subsequent logout can still clean up. An expired hall must be repopulated.
player.hall = nil
tutorial:onExitTutorial(first, player)
assert(first.events.destroyTutorial == 20000)
tutorial:clearPlayers(first)
tutorial:destroyTutorial(first)
tutorial:destroyTutorial(first)
assert(first.checked and first.destroyed and readData("20:ownerID") == 0)
player.hall = newHall(21)
tutorial:start(player)
assert(drums == 2 and kits == 1 and trainers[2] == "trainer_medic")
local restored = objects[readData("10:tutorial:roomTwoDrum")]
assert(#restored.items == 1 and restored.items[1]:getTemplateObjectPath() == "second")

-- Preserve a novice skill already trained after the pirate encounter.
restored.items = {}
player.r2Complete = "1"
local second = player.hall
player.hall = nil
tutorial:destroyTutorial(second)
player.r8Complete, player.novice, player.hall = "1", true, newHall(22)
tutorial:start(player)
assert(player.novice and kits == 1 and trainers[3] == "trainer_medic")
assert(#objects[readData("10:tutorial:roomTwoDrum")].items == 0)

-- With only persisted room data left, completed rooms do not issue a fresh kit.
data, player.observers, player.hall = {}, {}, newHall(23)
tutorial:start(player)
assert(player.novice and kits == 1 and not player.events.handleRoomOne)
print("Tutorial reconnect checks passed")
