-- The Descent. A single numbered run owns all seven buildings and their shared roster.
-- Only QA instance 01 is installed. Add matching city, Undercroft, Warrens, Ossuary, Refuge and Great Nest roots with future distribution copies.
CoruscantDescent = ScreenPlay:new {
    screenplayName = "CoruscantDescent",
    copies = { 1493990500 },
    cities = { [1493990500] = 1494000500 },
    depths = { [1493990500] = 1494010500 },
    warrens = { [1493990500] = 1494020500 },
    ossuaries = { [1493990500] = 1494030500 },
    refuges = { [1493990500] = 1494040500 },
    nests = { [1493990500] = 1494050500 },
    hoist = 1493973222,
    capacity = 8,
    idleSeconds = 15 * 60,
    maxSeconds = 4 * 60 * 60,
}
registerScreenPlay("CoruscantDescent", true)

local D = CoruscantDescent
local zone = "coruscant"
local rooms = {"landing", "pump_hall", "west_intake", "east_intake", "relay"}
local cityRooms = {"freight_lobby", "viaduct", "flat_07", "exchange", "lower_platform"}
local lower = {}
for _, room in ipairs(cityRooms) do
    lower[room] = true
    rooms[#rooms + 1] = room
end
local depthRooms = {"line_684", "overlook", "salvage_hide", "tuning_hall", "drain_lock"}
local deep = {}
for _, room in ipairs(depthRooms) do
    deep[room] = true
    rooms[#rooms + 1] = room
end
local drainRooms = {"south_cage", "collector", "quiet_bend", "east_siphon", "settling_chamber", "spillway", "outfall"}
local drain = {}
for _, room in ipairs(drainRooms) do
    drain[room] = true
    rooms[#rooms + 1] = room
end
local stoneRooms = {"upper_seal", "aqueduct", "south_pier", "old_sounding", "last_cage"}
local stone = {}
for _, room in ipairs(stoneRooms) do
    stone[room] = true
    rooms[#rooms + 1] = room
end
local refugeRooms = {"refuge_cage", "air_trunk", "coach_home", "return_fans", "deep_lock"}
local refugeCells = {}
for _, room in ipairs(refugeRooms) do
    refugeCells[room] = true
    rooms[#rooms + 1] = room
end
local nestRooms = {"nest_lock", "call_throat", "lost_station", "great_cistern"}
local nestCells = {}
for _, room in ipairs(nestRooms) do
    nestCells[room] = true
    rooms[#rooms + 1] = room
end
local terminal = "object/tangible/dungeon/terminal_free_s1.iff"
local nest = "object/tangible/item/som/lava_beetle_nest.iff"
-- Named cell, x, height, y, degrees, template, target name, radial.
local entrance = {"hoist", 0, 2.36, 20.06, 0, terminal, "Deep Service Hoist", "Choose descent instance"}
local controls = {
    {"landing", 0, .035, 47.87, 180, terminal, "Surface Hoist", "Return to the Sump"},
    {"west_intake", -35, .035, -5, 0, nest, "Western Cthon Nest", "Destroy nest"},
    {"east_intake", 35, .035, -5, 0, nest, "Eastern Cthon Nest", "Destroy nest"},
    {"relay", 0, .035, -48.31, 0, terminal, "Freight Lift Relay", "Restore freight power"},
    {"relay", 6.68, .035, -48.25, 0, terminal, "Emergency Hoist", "Return to the Sump"},
    {"freight_lobby", 0, .035, 75.76, 180, terminal, "Freight Lift", "Return to Level 3286"},
    {"flat_07", -26.19, .035, 19, 90, terminal, "Apartment 07 - Message Unit", "Play last message"},
    {"exchange", 0, .035, -68.77, 0, terminal, "Transit Archive", "Trace the unscheduled ascents"},
    {"lower_platform", 0, .035, -96.7, 0, nest, "Cthon Transit Nest", "Clear the lift shaft"},
    {"lower_platform", 0, .035, -102.36, 0, terminal, "Lower Line Control", "Recover the destination log"},
    {"line_684", 0, .035, 65.75, 180, terminal, "Lower Line Lift", "Return to Level 2117"},
    {"overlook", -3, .035, 31.63, 0, terminal, "Survey Pickup", "Record the vibrations"},
    {"salvage_hide", 67.46, .035, 37, 270, terminal, "Salvager's Recorder", "Play the last entry"},
    {"tuning_hall", -64.41, .035, 14, 90, terminal, "Acoustic Repeater", "Isolate the incoming signal"},
    {"drain_lock", -63, .035, -43.54, 0, terminal, "South Drain Interlock", "Trace the incoming signal"},
    {"south_cage", 0, .035, 76.38, 180, terminal, "South Drain Lift", "Return to Level 684"},
    {"collector", 3.1, .035, 28, 180, terminal, "Flood Survey Unit", "Trace the twin cables"},
    {"quiet_bend", -32.45, .035, 22, 90, terminal, "Abandoned Field Recorder", "Listen to the hollow"},
    {"east_siphon", 48.46, .035, 26, 270, terminal, "East Caller", "Disconnect the east caller"},
    {"spillway", 25.67, .035, -52, 270, terminal, "South Caller", "Disconnect the south caller"},
    {"outfall", 20, .035, -77.36, 0, terminal, "Outfall Control", "Recover the transmission"},
    {"upper_seal", 0, .035, 86.9, 180, terminal, "Aqueduct Lift", "Return to Level 117"},
    {"south_pier", -0.65, .035, -106.2, 0, terminal, "Broken Survey Line", "Reconnect the cable"},
    {"old_sounding", -36.95, .035, -89, 90, terminal, "Sounding Recorder", "Play the last recording"},
    {"last_cage", 0, .035, -130.92, 0, terminal, "Last Cage Control", "Read the destination register"},
    {"refuge_cage", 0, .035, 59.16, 180, terminal, "Last Cage", "Return to Level 27"},
    {"air_trunk", -0.77, .035, 1.22, 0, terminal, "Coach Intercom", "Call the coach"},
    {"return_fans", 51.59, .035, 5.5, 270, terminal, "Return Fan Control", "Restore the air supply"},
    {"air_trunk", 10.74, .035, 1.15, 0, terminal, "Old Fare Box", "Replay the last stop"},
    {"deep_lock", -55.18, .035, 5.5, 90, terminal, "Deep Lock", "Open the channel to Level 4"},
    {"nest_lock", 0, .035, 63, 180, terminal, "Cistern Lift", "Return to Level 5"},
    {"call_throat", 0, .035, 11, 0, terminal, "Freight Relay", "Trace the transmission"},
    {"lost_station", 32, .035, 25, 270, terminal, "Recording Station", "Monitor the dry gallery"},
    {"great_cistern", 3, .035, -25, 0, terminal, "The Caller", "Listen to the woman"},
}
local guards = {
    {"pump_hall", "crsc_sump_cthon", 1, 17, 0, "Cthon Forager"},
    {"pump_hall", "crsc_sump_cthon", -11, 9, 60, "Cthon Stalker"},
    {"pump_hall", "crsc_sump_cthon", 11, -9, -60, "Cthon Stalker"},
    {"west_intake", "crsc_sump_cthon", -35, 4, 90, "Cthon Nest Guard"},
    {"west_intake", "crsc_sump_cthon", -32, -8, 0, "Cthon Broodling"},
    {"west_intake", "crsc_sump_cthon", -37, -13, 0, "Cthon Nest Guard"},
    {"east_intake", "crsc_sump_cthon", 35, 4, -90, "Cthon Nest Guard"},
    {"east_intake", "crsc_sump_cthon", 32, -8, 0, "Cthon Broodling"},
    {"east_intake", "crsc_sump_cthon", 37, -13, 0, "Cthon Nest Guard"},
    {"relay", "crsc_sump_brute", 0, -43, 0, "Cthon Matriarch"},
    {"relay", "crsc_sump_cthon", 12, -41, -78, "Cthon Stalker"},
    {"relay", "crsc_sump_cthon", -12, -41, 78, "Cthon Stalker"},
    {"viaduct", "crsc_sump_cthon", 4, -13, 0, "Cthon Scout"},
    {"viaduct", "crsc_sump_cthon", -1, -22, 27, "Cthon Scout"},
    {"viaduct", "crsc_sump_cthon", 6, -35, -8, "Cthon Scout"},
    {"exchange", "crsc_sump_cthon", -10, -69, 53, "Cthon Prowler"},
    {"exchange", "crsc_sump_cthon", 9, -65, -66, "Cthon Prowler"},
    {"exchange", "crsc_sump_brute", 0.8, -64, 0, "Cthon Linebreaker"},
    {"lower_platform", "crsc_sump_brute", 0, -92, 0, "Cthon Brood Warden"},
    {"lower_platform", "crsc_sump_cthon", -12, -93, 58, "Cthon Nest Guard"},
    {"lower_platform", "crsc_sump_cthon", -3, -98, 0, "Cthon Broodling"},
    {"lower_platform", "crsc_sump_cthon", 12, -93, -58, "Cthon Nest Guard"},
    {"lower_platform", "crsc_sump_cthon", 3, -98, 0, "Cthon Broodling"},
    {"tuning_hall", "crsc_sump_fault", -61.1, 26, 80, "Shorted Relay Tender"},
    {"tuning_hall", "crsc_sump_fault", -56.1, 11, 9, "Shorted Relay Tender"},
    {"tuning_hall", "crsc_sump_fault", -62, 1.5, 18, "Shorted Relay Tender"},
    {"east_siphon", "crsc_sump_cthon", 25, 25, -90, "Agitated Cthon"},
    {"east_siphon", "crsc_sump_cthon", 35, 28, -90, "Agitated Cthon"},
    {"east_siphon", "crsc_sump_cthon", 44, 24.6, -90, "Agitated Cthon"},
    {"spillway", "crsc_sump_cthon", 21, -26, 0, "Cthon Tunnel Guard"},
    {"spillway", "crsc_sump_cthon", 17, -34, 0, "Cthon Tunnel Guard"},
    {"spillway", "crsc_sump_cthon", 22, -42, 0, "Cthon Tunnel Guard"},
    {"spillway", "crsc_sump_cthon", 16, -50, 0, "Cthon Tunnel Guard"},
    {"spillway", "crsc_sump_brute", 21, -51, 0, "Cthon Den Warden"},
    -- Protected witnesses on the dry shelf. They are never checked by guarded().
    {"quiet_bend", "crsc_descent_traveler", -44.52, 26.24, 108, "a sheltering Cthon", .525, CROUCHED},
    {"quiet_bend", "crsc_descent_straggler", -43.53, 25.79, -6, "a sleeping Cthon youngling", .525, PRONE},
    {"south_pier", "crsc_sump_cthon", -3, -81, 12, "Cthon Echo Hunter"},
    {"south_pier", "crsc_sump_cthon", 3, -89, -36, "Cthon Echo Hunter"},
    {"south_pier", "crsc_sump_cthon", -2, -97, 38, "Cthon Echo Hunter"},
    {"south_pier", "crsc_sump_brute", -2.42, -104, 11, "Cthon Pier Warden"},
    -- Passive occupants share the run cleanup list. No hostile checks in the Refuge.
    {"coach_home", "crsc_refuge_keeper", -3.13, -1.03, 4, "Veya, keeper of the last coach"},
    {"coach_home", "crsc_refuge_fitter", -6.57, -3.34, 88, "Noll, air fitter"},
    {"coach_home", "crsc_refuge_child", -3.14, -3.55, -89, "Iri"},
    {"coach_home", "crsc_refuge_unit", -5.98, -1.16, 23, "Pell, a patched astromech"},
    -- The brood on the terraces stays protected in both endings.
    {"call_throat", "crsc_sump_cthon", -3, 36, 15, "Cthon Caller Guard"},
    {"call_throat", "crsc_sump_cthon", 4, 31, -27, "Cthon Caller Guard"},
    {"call_throat", "crsc_sump_cthon", -4, 21, 18, "Cthon Caller Guard"},
    {"call_throat", "crsc_sump_brute", 2, 16, -12, "Cthon Den Warden"},
    {"call_throat", "crsc_sump_cthon", -1, 14, 9, "Cthon Caller Guard"},
    {"great_cistern", "crsc_nest_exile", -1.22, -33.35, 42, "Sela Taris, a fallen Jedi", 0.655, POSTURESITTING},
    {"great_cistern", "crsc_nest_protector", -3.62, -35.89, 20, "Guardian of the Great Nest", 0.655, CROUCHED},
    {"great_cistern", "crsc_descent_straggler", 0.04, -33.02, -84, "a sleeping Cthon infant", 0.655, PRONE},
    {"great_cistern", "crsc_descent_traveler", -12.52, -34, 36, "a resting Cthon", 0.655, CROUCHED},
    {"great_cistern", "crsc_descent_straggler", -11.28, -33.54, -109, "a sleeping Cthon pup", 0.655, PRONE},
    {"great_cistern", "crsc_descent_traveler", 8.48, -35, 63, "a resting Cthon", 0.655, CROUCHED},
    {"great_cistern", "crsc_descent_traveler", 20.48, -33, 90, "a resting Cthon", 0.655, CROUCHED},
    {"great_cistern", "crsc_descent_straggler", 21.72, -32.54, -109, "a sleeping Cthon pup", 0.655, PRONE},
    {"great_cistern", "crsc_descent_traveler", -20.52, -36, 117, "a resting Cthon", 0.655, CROUCHED},
    {"great_cistern", "crsc_descent_traveler", -16.52, -46, 144, "a resting Cthon", 1.455, CROUCHED},
    {"great_cistern", "crsc_descent_straggler", -15.28, -45.54, -109, "a sleeping Cthon pup", 1.455, PRONE},
    {"great_cistern", "crsc_descent_traveler", 14.48, -46, 171, "a resting Cthon", 1.455, CROUCHED},
    {"great_cistern", "crsc_descent_traveler", 20.48, -46, 198, "a resting Cthon", 1.455, CROUCHED},
    {"great_cistern", "crsc_descent_straggler", 21.72, -45.54, -109, "a sleeping Cthon pup", 1.455, PRONE},
    {"great_cistern", "crsc_descent_traveler", -21.52, -58, 225, "a resting Cthon", 2.765, CROUCHED},
    {"great_cistern", "crsc_descent_traveler", -6.52, -58, 252, "a resting Cthon", 2.765, CROUCHED},
    {"great_cistern", "crsc_descent_straggler", -5.28, -57.54, -109, "a sleeping Cthon pup", 2.765, PRONE},
    {"great_cistern", "crsc_descent_traveler", 2.48, -56, 279, "a resting Cthon", 2.765, CROUCHED},
    {"great_cistern", "crsc_descent_traveler", 13.48, -60, 306, "a resting Cthon", 2.765, CROUCHED},
    {"great_cistern", "crsc_descent_straggler", 14.72, -59.54, -109, "a sleeping Cthon pup", 2.765, PRONE},
}

local function key(id, field) return "CoruscantDescent:" .. id .. ":" .. field end
local function oid(p) return SceneObject(p):getObjectID() end
local function tell(p, msg) CreatureObject(p):sendSystemMessage(msg) end
local function ref(k)
    local id = readData(k)
    if id ~= 0 then return getSceneObject(id) end
end

local function named(id, name)
    local tag = id == D.hoist and "hoist" or "distribution"
    if nestCells[name] then
        id = D.nests[id]
        if not id then return end
        tag = "great_nest"
    elseif refugeCells[name] then
        id = D.refuges[id]
        if not id then return end
        tag = "refuge"
    elseif stone[name] then
        id = D.ossuaries[id]
        if not id then return end
        tag = "ossuary"
    elseif drain[name] then
        id = D.warrens[id]
        if not id then return end
        tag = "warrens"
    elseif deep[name] then
        id = D.depths[id]
        if not id then return end
        tag = "undercroft"
    elseif lower[name] then
        id = D.cities[id]
        if not id then return end
        tag = "buried_city"
    end
    local b = getSceneObject(id)
    if not b or not SceneObject(b):isBuildingObject() or SceneObject(b):getZoneName() ~= zone
        or SceneObject(b):getTemplateObjectPath() ~= "object/building/coruscant/works_descent_" .. tag .. ".iff" then return end
    local c = BuildingObject(b):getNamedCell(name)
    if c and SceneObject(c):isCellObject() and SceneObject(c):getParentID() == id then return c end
end

local function ready(id)
    for _, root in ipairs(D.copies) do
        if id == root then
            for _, room in ipairs(rooms) do if not named(id, room) then return false end end
            return true
        end
    end
    return false
end

local function players(id)
    local result = {}
    for _, room in ipairs(id == D.hoist and {"hoist"} or rooms) do
        local c = named(id, room)
        if c then
            local cell = SceneObject1(c) -- SceneObject is rebound for each occupant.
            for j = 0, cell:getContainerObjectsSize() - 1 do
                local p = cell:getContainerObject(j)
                if p and SceneObject(p):isPlayerCreature() then result[#result+1] = p end
            end
        end
    end
    return result
end

local function permitted(id, p)
    if readData(key(id, "until")) <= os.time() then return false end
    for i = 1, D.capacity do
        if readData(key(id, "member" .. i)) == oid(p) then return true end
    end
    return false
end

local function roster(p)
    local party, seen = {oid(p)}, {[oid(p)] = true}
    local c = CreatureObject(p)
    if c:isGrouped() then
        for i = 0, c:getGroupSize() - 1 do
            local member = c:getGroupMember(i)
            if member and SceneObject(member):isPlayerCreature() and not seen[oid(member)] then
                party[#party+1] = oid(member)
                seen[oid(member)] = true
            end
        end
    end
    return party
end

local function travel(p, x, h, y, cell)
    if CreatureObject(p):isRidingMount() then CreatureObject(p):dismount() end
    SceneObject(p):switchZone(zone, x, h, y, cell)
end

local function surface(p)
    travel(p, 3935, 0, 2702, 0)
end

local function place(id, index, spec)
    local k = key(id, "control" .. index)
    local cell = named(id, spec[1])
    if not cell then return false end
    local item = ref(k)
    if item and SceneObject(item):getParentID() == oid(cell) and SceneObject(item):getTemplateObjectPath() == spec[6] then return true end
    item = spawnSceneObject(zone, spec[6], spec[2], spec[3], spec[4], oid(cell), math.rad(spec[5]))
    if not item then return false end
    if SceneObject(item):getParentID() ~= oid(cell) then
        SceneObject(item):destroyObjectFromWorld()
        return false
    end
    SceneObject(item):setCustomObjectName(spec[7])
    SceneObject(item):setObjectMenuComponent("CoruscantDescentMenu")
    writeData(k, oid(item))
    return true
end

local function remove(id, field)
    local k = key(id, field)
    local p = ref(k)
    deleteData(k)
    if p and not SceneObject(p):isPlayerCreature() then
        SceneObject(p):destroyObjectFromWorld()
    end
end

-- The broken skyway is a separate floor island within sight of the survey rail.
-- Local X decreases uphill. No path or combat link to the party's ledge.
local line = {{-24,-.3}, {-17,.82}, {-11,-.57}, {-4,.3}, {3,-1}, {8,.73}, {10.6,-.48}, {19,-.13}}
local function deck(x) return -4 - .68 * x end

local function disperse(id)
    for i in ipairs(line) do
        remove(id, "climber" .. i)
        deleteData(key(id, "step" .. i))
        deleteData(key(id, "retry" .. i))
    end
    deleteData(key(id, "crossing"))
end

local function climb(id, i, mob, cell, now)
    local x = SceneObject(mob):getPositionX()
    if x <= -40.8 or x > 44 or SceneObject(mob):getParentID() ~= cell then
        return remove(id, "climber" .. i)
    end
    local goal = readData(key(id, "step" .. i))
    if now < readData(key(id, "retry" .. i)) and (goal == 0 or x > 45 - goal + 1.3) then return end
    -- Store distance from the foot of the span in metres, reserving zero for a pause.
    local target = math.max(-43, math.floor(x - 12))
    local ai = AiAgent(mob)
    ai:removeObjectFlag(AI_STATIONARY)
    ai:clearPatrolPoints()
    ai:clearCurrentPath()
    ai:setMovementState(AI_PATROLLING)
    ai:setNextPosition(target, deck(target), line[i][2], cell)
    ai:executeBehavior()
    writeData(key(id, "step" .. i), 45 - target)
    writeData(key(id, "retry" .. i), now + 13)
end

local function migration(id, now)
    if readData(key(id, "recovered")) ~= 1 then return end
    local started = readData(key(id, "crossing"))
    if started == 0 and (readData(key(id, "silenced")) == 1 or now < readData(key(id, "nextWave"))) then return end
    local room = named(id, "overlook")
    if not room then return end
    local cell, watching = SceneObject1(room), false
    for j = 0, cell:getContainerObjectsSize() - 1 do
        local p = cell:getContainerObject(j)
        if p and SceneObject(p):isPlayerCreature() and permitted(id, p) then watching = true break end
    end
    if not watching or (started > 0 and now - started >= 120) then
        if started > 0 then disperse(id) end
        return
    end
    if started == 0 then
        writeData(key(id, "crossing"), now)
        for i, pos in ipairs(line) do
            local name = i == 7 and "crsc_descent_straggler" or "crsc_descent_traveler"
            local mob = spawnMobile(zone, name, 0, pos[1], deck(pos[1]), pos[2], i == 6 and 90 or -90, oid(room))
            if mob then
                writeData(key(id, "climber" .. i), oid(mob))
                if i == 6 then
                    -- One adult turns back until the juvenile catches up.
                    AiAgent(mob):addObjectFlag(AI_STATIONARY)
                    writeData(key(id, "retry" .. i), now + 3)
                end
            end
        end
    end
    local active = false
    for i in ipairs(line) do
        local mob = ref(key(id, "climber" .. i))
        if mob then
            active = true
            climb(id, i, mob, oid(room), now)
        end
    end
    if not active then
        disperse(id)
        writeData(key(id, "nextWave"), now + 15)
    end
end

local function reset(id)
    disperse(id)
    deleteData(key(id, "until"))
    for _, p in ipairs(players(id)) do surface(p) end
    for i in ipairs(controls) do remove(id, "control" .. i) end
    for i in ipairs(guards) do remove(id, "guard" .. i) end
    for i = 1, D.capacity do
        deleteData(key(id, "member" .. i))
        deleteData(key(id, "heard" .. i))
    end
    for _, field in ipairs({"last", "nest2", "nest3", "powered", "traced", "cleared", "recovered", "sample", "silenced", "decoded", "nextWave", "echo", "eastCut", "southCut", "outfall", "splice", "register", "knock", "airflow", "route4", "refuge",
        "signal", "response", "battle", "fallen1", "fallen2", "complete"}) do deleteData(key(id, field)) end
end

local function populate(id)
    for i, spec in ipairs(controls) do
        if not place(id, i, spec) then return false end
    end
    for i, row in ipairs(guards) do
        local c = named(id, row[1])
        if not c then return false end
        local mob = spawnMobile(zone, row[2], 0, row[3], row[7] or .035, row[4], row[5], oid(c))
        if not mob then return false end
        if SceneObject(mob):getParentID() ~= oid(c) then
            SceneObject(mob):destroyObjectFromWorld()
            return false
        end
        if row[8] then
            AiAgent(mob):addObjectFlag(AI_STATIONARY)
            CreatureObject(mob):setPosture(row[8])
        end
        CreatureObject(mob):setCustomObjectName(row[6])
        writeData(key(id, "guard" .. i), oid(mob))
    end
    return true
end

local function canUse(item, p)
    if not item or not p or not SceneObject(p):isPlayerCreature() then return false end
    local player = SceneObject1(p) -- Keep the player bound while inspecting the item.
    return player:getZoneName() == zone and SceneObject(item):getZoneName() == zone
        and player:getParentID() == SceneObject(item):getParentID() and player:getDistanceTo(item) <= 6
        and not CreatureObject(p):isDead() and not CreatureObject(p):isIncapacitated()
end

local function runFor(root)
    for _, id in ipairs(D.copies) do
        if root == id or root == D.cities[id] or root == D.depths[id] or root == D.warrens[id] or root == D.ossuaries[id] or root == D.refuges[id] or root == D.nests[id] then return id end
    end
end

local function identify(item)
    if not item then return end
    local root = SceneObject(item):getRootParent()
    if not root then return end
    local id = oid(root)
    if id == D.hoist and oid(item) == readData(key(id, "control0")) then return id, 0, entrance end
    id = runFor(id)
    if not id then return end
    for i, spec in ipairs(controls) do
        if oid(item) == readData(key(id, "control" .. i)) then return id, i, spec end
    end
end

function D:selectCopy(item, p)
    local sui = SuiListBox.new(self.screenplayName, "onCopySelected")
    sui.setTitle("The Descent - Select Zone Instance")
    sui.setPrompt("Levels 3286, 2117, 684, 117, 27, 5 and 4. Equip a rebreather from 117 down. Choose the same number as your party. The first arrival reserves all seven levels for the current group of up to eight.")
    sui.setStoredData("door", tostring(oid(item)))
    local count = 0
    for n, id in ipairs(self.copies) do
        if ready(id) then
            local label = "Available"
            if readData(key(id, "until")) ~= 0 then
                label = permitted(id, p) and "Your party" or "Occupied"
            end
            sui.add(string.format("Instance %02d - %s", n, label), tostring(id))
            count = count + 1
        end
    end
    if count > 0 then sui.sendTo(p) else tell(p, "The hoist is offline.") end
end

function D:onCopySelected(p, box, event, selected)
    local row = tonumber(selected)
    if not p or not box or tonumber(event) ~= 0 or not row or row < 0 or row >= #self.copies or row ~= math.floor(row) then return end
    local data = LuaSuiBoxPage(box):getSuiPageData()
    if not data then return end
    local page = LuaSuiPageData(data)
    local id = tonumber(page:getStoredData(tostring(math.floor(row))))
    local door = tonumber(page:getStoredData("door"))
    if not door or door ~= readData(key(self.hoist, "control0")) or not ready(id) then return end
    if not canUse(getSceneObject(door), p) then return end
    -- A single hoist tick handles every claim, even for simultaneous stale SUI replies.
    writeData(key(oid(p), "request"), id)
    writeData(key(oid(p), "requestUntil"), os.time() + 6)
    createEvent(8000, self.screenplayName, "expireRequest", p, "")
end

function D:expireRequest(p)
    if p and readData(key(oid(p), "requestUntil")) < os.time() then
        deleteData(key(oid(p), "request"))
        deleteData(key(oid(p), "requestUntil"))
    end
end

local function admit(id, p)
    if not ready(id) or not canUse(ref(key(D.hoist, "control0")), p) then return end
    if readData(key(id, "until")) == 0 then
        local team = roster(p)
        if #team > D.capacity then return tell(p, "This hoist takes up to eight players.") end
        for n, other in ipairs(D.copies) do
            if other ~= id and readData(key(other, "until")) > os.time() then
                for i = 1, D.capacity do
                    local member = readData(key(other, "member" .. i))
                    for _, candidate in ipairs(team) do
                        if candidate == member then
                            return tell(p, string.format("A party member is already assigned to instance %02d.", n))
                        end
                    end
                end
            end
        end
        if #players(id) > 0 then return tell(p, "The hoist is resetting. Please try again.") end
        if not populate(id) then
            reset(id)
            return tell(p, "The distribution level failed its startup check.")
        end
        for i, member in ipairs(team) do writeData(key(id, "member" .. i), member) end
        writeData(key(id, "until"), os.time() + D.maxSeconds)
    end
    if not permitted(id, p) then return tell(p, "Another party has reserved this instance.") end
    writeData(key(id, "last"), os.time())
    local c = named(id, "landing")
    if not c then return end
    travel(p, (oid(p) % 5 - 2) * .82, .035, 41, oid(c))
    if readData(key(id, "powered")) == 1 then
        writeScreenPlayData(p, D.screenplayName, "distribution", "1")
        tell(p, "Freight power restored. Use the relay at the far end of the hall to reach Level 2117.")
    else
        tell(p, "Level 3286. Cthon this high? Clear both intake nests, then restart the freight lift at the far end of the pump hall.")
    end
end


local function guarded(id, room)
    for i, row in ipairs(guards) do
        if row[1] == room then
            local mob = ref(key(id, "guard" .. i))
            if mob and not CreatureObject(mob):isDead() then return true end
        end
    end
    return false
end

local function broadcast(id, text)
    for _, member in ipairs(players(id)) do
        if permitted(id, member) then tell(member, text) end
    end
end

local function ride(id, p, down)
    local c = named(id, down and "freight_lobby" or "relay")
    if not c then return tell(p, "The freight car is offline. Try again in a moment.") end
    local x = (oid(p) % 5 - 2) * .82
    writeData(key(id, "last"), os.time())
    if not down then
        travel(p, x, .035, -45.6, oid(c))
        return tell(p, "Municipal Distribution. The emergency hoist beside the relay returns to the Sump.")
    end
    travel(p, x, .035, 70.3, oid(c))
    if readData(key(id, "recovered")) == 1 then
        tell(p, "Use Lower Line Control beyond the exchange to descend to Level 684.")
    elseif readData(key(id, "cleared")) == 1 then
        tell(p, "Recover the destination log at Lower Line Control.")
    elseif readData(key(id, "traced")) == 1 then
        tell(p, "Clear the nest on the lower platform beyond the transit exchange.")
    else
        tell(p, "Level 2117. Fresh tracks cross the old tramway. Follow them to the transit archive and trace the freight calls.")
    end
end

local function lowerLine(id, p, down)
    local c = named(id, down and "line_684" or "lower_platform")
    if not c then return tell(p, "The lower line is offline.") end
    writeData(key(id, "last"), os.time())
    travel(p, (oid(p) % 5 - 2) * .82, .035, down and 57.4 or -99.87, oid(c))
    if not down then
        tell(p, "Level 2117. Lower Line Control also has an express return to 3286.")
    elseif readData(key(id, "decoded")) == 1 then
        tell(p, "Use the South Drain interlock with a rebreather equipped to reach Level 117.")
    elseif readData(key(id, "silenced")) == 1 then
        tell(p, "Follow the repeater cables to the South Drain interlock.")
    elseif readData(key(id, "sample")) == 1 then
        tell(p, "Find the acoustic repeater at the uphill end of the overlook.")
    else
        tell(p, "Level 684. Something is shaking the rail. Take a reading at the survey pickup on the overlook.")
    end
end

-- The South Drain is the last breathable stop. Match equipped templates, never inventory or item names.
local function sealed(p)
    local gear = SceneObject(p):getSlottedObject("eyes")
    if not gear then return false end
    local path = SceneObject(gear):getTemplateObjectPath()
    return path == "object/tangible/wearables/goggles/rebreather.iff"
        or path == "object/tangible/wearables/armor/mandalorian/armor_mandalorian_helmet.iff"
end

local function drainLift(id, p, down)
    if down and not sealed(p) then
        return tell(p, "The lift will not open into that air. Equip a Death Watch rebreather or a sealed Mandalorian helmet.")
    end
    local c = named(id, down and "south_cage" or "drain_lock")
    if not c then
        if not down then return surface(p) end
        return tell(p, "The South Drain lift is offline.")
    end
    writeData(key(id, "last"), os.time())
    travel(p, (oid(p) % 5 - 2) * .82 + (down and 0 or -63), .035, down and 70 or -40.4, oid(c))
    if not down then
        return tell(p, "Level 684. The air is breathable here. The interlock can also take you up to 2117.")
    end
    if readData(key(id, "outfall")) == 1 then
        tell(p, "The outfall control leads to the Ossuary on Level 27.")
    elseif readData(key(id, "southCut")) == 1 then
        tell(p, "Read the gate memory at the end of the spillway.")
    elseif readData(key(id, "eastCut")) == 1 then
        tell(p, "Return to the collector. Follow it south through the settling chamber to the second caller.")
    elseif readData(key(id, "echo")) == 1 then
        tell(p, "The first caller is in the east siphon, off the main collector.")
    else
        tell(p, "Level 117. Keep your air seal on. Find the survey unit at the intersection of the flooded drains.")
    end
end

local function stoneLift(id, p, down)
    local c = named(id, down and "upper_seal" or "outfall")
    if not c then
        if not down then return drainLift(id, p, false) end
        return tell(p, "The Ossuary lift is offline.")
    end
    writeData(key(id, "last"), os.time())
    travel(p, (oid(p) % 5 - 2) * .82 + (down and 0 or 20), .035, down and 79 or -74.84, oid(c))
    if not down then return tell(p, "Level 117. The outfall control also has a return to Level 684.") end
    if readData(key(id, "splice")) == 1 then
        return tell(p, "The cable runs through the south pier to the last cage.")
    end
    tell(p, "Level 27. The Ossuary. Keep your air seal on. Follow the aqueduct to the cable drums on the far pier.")
end

local function refugeLift(id, p, down)
    local c = named(id, down and "refuge_cage" or "last_cage")
    if not c then
        if not down then return drainLift(id, p, false) end
        return tell(p, "No answer from the lower cage.")
    end
    writeData(key(id, "last"), os.time())
    travel(p, (oid(p) % 5 - 2) * .82, .035, down and 53 or -127.9, oid(c))
    if not down then return tell(p, "Level 27. Cross the aqueduct to return to the Warrens.") end
    if readData(key(id, "route4")) == 1 then
        return tell(p, "Veya sent the route to the lock on the right as you face the coach.")
    elseif readData(key(id, "airflow")) == 1 then
        return tell(p, "The fans are turning again. Answer Veya at the coach intercom.")
    elseif readData(key(id, "knock")) == 1 then
        return tell(p, "As you face the coach, take the left catwalk to the return fans.")
    end
    tell(p, "Level 5. Keep your mask on. Someone is wiping a circle in the mist on the window. Try the intercom by the hatch.")
end

local function nestLift(id, p, down)
    if not sealed(p) then return drainLift(id, p, false) end
    local c = named(id, down and "nest_lock" or "deep_lock")
    if not c then
        if not down then return surface(p) end
        return tell(p, "No answer from the cistern.")
    end
    local offset = (oid(p) % 5 - 2) * .82
    writeData(key(id, "last"), os.time())
    travel(p, down and offset or -52.18, .035, down and 55 or 5.5 + offset, oid(c))
    if not down then return tell(p, "Level 5. The return cage is across the long walk.") end
    if readData(key(id, "complete")) == 1 then return tell(p, "The caller is silent. The lift can take you directly to the Sump.") end
    tell(p, "Level 4. The Great Nest. Clear the guards and trace the patched cable to the relay. A recording station branches off the passage.")
end

local defenders = {}
for i, row in ipairs(guards) do
    if row[2] == "crsc_nest_exile" or row[2] == "crsc_nest_protector" then
        defenders[#defenders+1] = "guard" .. i
    end
end

local function finishNest(id, answer)
    if readData(key(id, "complete")) ~= 0 or readData(key(id, "until")) <= os.time() then return end
    writeData(key(id, "complete"), 1)
    local ending = answer and "Sela listens. A pup answers from the dry gallery. 'I thought there was nowhere left.' She disconnects the caller."
        or "The last call dies with Sela and the guardian. The young huddle together. For the first time, nothing answers from above."
    for _, member in ipairs(players(id)) do
        if permitted(id, member) then
            writeScreenPlayData(member, D.screenplayName, "greatNest", answer and "answer" or "sever")
            writeScreenPlayData(member, D.screenplayName, "complete", "1")
            tell(member, ending .. " The Descent complete. The migration has stopped. Keep exploring or take the Level 4 lift to the Sump.")
        end
    end
end

-- Only the two defenders in this run can satisfy the combat objective.
function D:nestFallen(mob)
    if not mob then return 1 end
    for _, id in ipairs(self.copies) do
        if readData(key(id, "battle")) == 1 and readData(key(id, "until")) > os.time() then
            for i, field in ipairs(defenders) do
                if readData(key(id, field)) == oid(mob) then
                    writeData(key(id, "fallen" .. i), 1)
                    if readData(key(id, "fallen1")) == 1 and readData(key(id, "fallen2")) == 1 then finishNest(id, false) end
                    return 1
                end
            end
        end
    end
    return 1
end

-- A second member's pending Listen command must never commit the party to combat.
local function listener(id, p)
    for i = 1, D.capacity do
        if readData(key(id, "member" .. i)) == oid(p) then return key(id, "heard" .. i) end
    end
end

local function finale(id, index, p, answer)
    if not permitted(id, p) or readData(key(id, "refuge")) ~= 1 then return surface(p) end
    if not sealed(p) then return drainLift(id, p, false) end
    if index == 31 then
        if answer and readData(key(id, "complete")) == 1 then return surface(p) end
        return nestLift(id, p, false)
    end
    if index == 33 then
        writeData(key(id, "response"), 1)
        writeScreenPlayData(p, D.screenplayName, "dryGallery", "1")
        return tell(p, "The new air from Veya's fans reaches a dry gallery below the coach. Three notes on the monitor. A pup answers. You patch the live feed through to the caller.")
    end
    if readData(key(id, "complete")) == 1 then return tell(p, "The line is quiet. The lift at the entrance can return you to the Sump.") end
    if index == 32 then
        if guarded(id, "call_throat") then return tell(p, "Clear the Cthon guarding the relay first.") end
        writeData(key(id, "signal"), 1)
        return broadcast(id, "Three notes. A pause. The same three notes, played up every freight line to the Sump. Follow the wire across the cistern to the caller.")
    end
    if index ~= 34 then return end
    if readData(key(id, "signal")) ~= 1 then return tell(p, "The caller is locked. Trace the relay in the passage first.") end
    if readData(key(id, "battle")) == 1 then
        for _, field in ipairs(defenders) do
            local mob = ref(key(id, field))
            if mob and CreatureObject(mob):isDead() then D:nestFallen(mob) end
        end
        if readData(key(id, "complete")) == 0 then tell(p, "Sela and the guardian still hold the line.") end
        return
    end
    local heard = listener(id, p)
    if not heard then return end
    if readData(heard) ~= 1 then
        writeData(heard, 1)
        return tell(p, "Sela draws a pup close. 'I fled the Temple during Order 66. These creatures fed me. Now the water is rising. I played the pups' cries up the freight lines. The adults cleared a path to the surface. I knew what it would cost.'")
    end
    if answer then
        if readData(key(id, "response")) == 1 then return finishNest(id, true) end
        return tell(p, "No return signal. Check the recording station off the passage.")
    end
    for _, field in ipairs(defenders) do
        local mob = ref(key(id, field))
        if not mob or CreatureObject(mob):isDead() then return tell(p, "The link to the nest has failed.") end
    end
    writeData(key(id, "battle"), 1)
    broadcast(id, "Sela rises. 'I left children behind once. I will never do that again.' The guardian moves to her side.")
    for _, field in ipairs(defenders) do
        local mob = ref(key(id, field))
        createObserver(OBJECTDESTRUCTION, D.screenplayName, "nestFallen", mob)
        AiAgent(mob):removeObjectFlag(AI_STATIONARY)
        local actor = CreatureObject(mob)
        actor:setPosture(UPRIGHT)
        actor:setOptionsBitmask(AIENABLED)
        actor:setPvpStatusBitmask(ATTACKABLE + AGGRESSIVE + ENEMY)
        actor:engageCombat(p)
    end
end

local function shelter(id, index, p)
    if readData(key(id, "register")) ~= 1 then return surface(p) end
    if index >= 31 then return finale(id, index, p, false) end
    if index == 26 then return refugeLift(id, p, false) end
    if index == 29 then
        writeScreenPlayData(p, D.screenplayName, "passenger", "1")
        return tell(p, "A child's voice on the old fare box. 'Pell, play the sound of the doors again.' Two notes. A little laugh. 'Now say our stop.'")
    end
    if index == 27 then
        if readData(key(id, "knock")) ~= 1 then
            writeData(key(id, "knock"), 1)
            return broadcast(id, "Veya presses a hand to the glass. 'Leave the hatch shut. The return fans stopped when the last cage came through. Can you start them? Take the left walk as you face us.'")
        end
        if readData(key(id, "airflow")) ~= 1 then return tell(p, "Veya points to the left catwalk. The return fans are at its far end.") end
        if readData(key(id, "route4")) == 1 then return tell(p, "Veya says, 'The other way now. Right at the window, to the deep lock.'") end
        writeData(key(id, "route4"), 1)
        return broadcast(id, "Veya says, 'I gave her my spare mask the night the Temple burned. She still calls up for filters. Lately I hear the little ones crying on her line.' She sends a lift code to the deep lock, right of the window.")
    end
    if index == 28 then
        if readData(key(id, "knock")) ~= 1 then return tell(p, "A handwritten repair tag asks you to call the coach intercom before switching the fans.") end
        if readData(key(id, "airflow")) == 1 then return tell(p, "Pressure steady. The coach intercom is live.") end
        writeData(key(id, "airflow"), 1)
        return broadcast(id, "The return line shudders. Air begins to move through the coach filter. Veya is calling on the intercom.")
    end
    if index ~= 30 then return end
    if readData(key(id, "route4")) ~= 1 then return tell(p, "The deep lock needs a code from the coach. Use the intercom beside the hatch.") end
    if readData(key(id, "refuge")) == 1 then return nestLift(id, p, true) end
    writeData(key(id, "refuge"), 1)
    for _, member in ipairs(players(id)) do
        if permitted(id, member) then
            writeScreenPlayData(member, D.screenplayName, "refuge", "1")
            tell(member, "The code opens a channel to Level 4. A woman whispers, 'Hush. They're at the door.' The Great Nest lies below. Use the deep lock again to descend.")
        end
    end
end

local function crossing(id, index, p)
    if readData(key(id, "outfall")) ~= 1 then return surface(p) end
    if index >= 26 then return shelter(id, index, p) end
    if index == 22 then return stoneLift(id, p, false) end
    if index == 24 then
        writeScreenPlayData(p, D.screenplayName, "sounding", "1")
        return tell(p, "Beneath the survey log, a woman's whispered count. She stops at sixty-six. The Cthon young settle to the sound of her breathing.")
    end
    if index == 23 then
        if readData(key(id, "splice")) == 1 then return tell(p, "The line is live. Follow it through the south arch to the cage.") end
        if guarded(id, "south_pier") then return tell(p, "The Cthon are guarding the cable drums. Clear the pier first.") end
        writeData(key(id, "splice"), 1)
        return broadcast(id, "You bridge the broken line. A lift bell answers, far below. Read the destination register in the cage beyond the south arch.")
    end
    if index ~= 25 then return end
    if readData(key(id, "splice")) ~= 1 then return tell(p, "No signal. Reconnect the cable beside the drums on the south pier.") end
    if readData(key(id, "register")) == 1 then return refugeLift(id, p, true) end
    writeData(key(id, "register"), 1)
    for _, member in ipairs(players(id)) do
        if permitted(id, member) then
            writeScreenPlayData(member, D.screenplayName, "ossuary", "1")
            tell(member, "One passenger went down to Level 5. No return logged. Every cage since has come up full of Cthon. Use the cage again to descend to the Last Refuge.")
        end
    end
end

local function wade(id, index, p)
    if readData(key(id, "decoded")) ~= 1 then return surface(p) end
    if index == 16 or not sealed(p) then return drainLift(id, p, false) end
    if index >= 22 then return crossing(id, index, p) end
    if index == 18 then
        writeScreenPlayData(p, D.screenplayName, "quietBend", "1")
        return tell(p, "A tiny call from the bedding. Three notes, a pause, three more. The adult answers. You heard that same call through sixty metres of pipe.")
    end
    if index == 17 then
        if readData(key(id, "echo")) == 1 then return tell(p, "The cables run east and south. Small tracks lead west to higher ground.") end
        writeData(key(id, "echo"), 1)
        return broadcast(id, "Two cables splice into the old survey line. Both carry the same cry. Disconnect the caller down the east siphon. Small tracks lead west, away from the sound.")
    end
    if readData(key(id, "echo")) ~= 1 then return tell(p, "Trace the cables at the collector intersection first.") end
    if index == 19 then
        if readData(key(id, "eastCut")) == 1 then return tell(p, "The east caller is silent. Follow the south line.") end
        if guarded(id, "east_siphon") then return tell(p, "The agitated Cthon crowd the east caller. Clear them first.") end
        writeData(key(id, "eastCut"), 1)
        return broadcast(id, "The cry cuts off in mid-note. It was a recording, set to repeat. Go back to the junction and follow the collector south through the settling chamber.")
    end
    if readData(key(id, "eastCut")) ~= 1 then return tell(p, "Disconnect the east caller first.") end
    if index == 20 then
        if readData(key(id, "southCut")) == 1 then return tell(p, "The outfall gate holds the last transmission.") end
        if guarded(id, "spillway") then return tell(p, "The den warden and its pack guard the south caller.") end
        writeData(key(id, "southCut"), 1)
        return broadcast(id, "The second caller goes quiet. Beneath the recording you hear a woman counting the pauses. Recover the original transmission at the outfall gate.")
    end
    if readData(key(id, "southCut")) ~= 1 then return tell(p, "Disconnect the caller in the spillway first.") end
    if readData(key(id, "outfall")) == 1 then return stoneLift(id, p, true) end
    writeData(key(id, "outfall"), 1)
    for _, member in ipairs(players(id)) do
        if permitted(id, member) then
            writeScreenPlayData(member, D.screenplayName, "warrens", "1")
            tell(member, "A woman's voice. 'Keep the little ones ahead of them. They will follow.' The carrier runs through the Ossuary on Level 27. Use the outfall control again to descend or return to 684.")
        end
    end
end

local function survey(id, index, p)
    if readData(key(id, "recovered")) ~= 1 then return surface(p) end
    if index >= 16 then return wade(id, index, p) end
    if index == 11 then return lowerLine(id, p, false) end
    if index == 13 then
        writeScreenPlayData(p, D.screenplayName, "salvager", "1")
        return tell(p, "A whisper on the recorder. 'One stopped for the little one. Looked right at me. Then the rail started singing again and they both climbed.'")
    end
    if index == 12 then
        if readData(key(id, "silenced")) == 1 then return tell(p, "The rail is quiet.") end
        if readData(key(id, "sample")) == 1 then return tell(p, "The repeater lies at the high end of the broken span. Stay on the ledge.") end
        writeData(key(id, "sample"), 1)
        return broadcast(id, "Three low pulses. A pause. Three more. The signal is climbing the supports ahead of the Cthon. Follow the ledge toward the high end of the span and isolate the repeater.")
    end
    if readData(key(id, "sample")) ~= 1 then return tell(p, "Record a reference signal at the survey pickup first.") end
    if index == 14 then
        if readData(key(id, "silenced")) == 1 then return tell(p, "The incoming line runs to the South Drain.") end
        if guarded(id, "tuning_hall") then return tell(p, "The relay tenders keep reconnecting the circuit. Disable all three.") end
        writeData(key(id, "silenced"), 1)
        return broadcast(id, "The diaphragms fall silent. A weaker pulse keeps coming up through the drain. Trace it at the interlock beyond the hall.")
    end
    if readData(key(id, "silenced")) ~= 1 then return tell(p, "Isolate the repeater in the tuning hall first.") end
    if readData(key(id, "decoded")) == 1 then return drainLift(id, p, true) end
    writeData(key(id, "decoded"), 1)
    for _, member in ipairs(players(id)) do
        if permitted(id, member) then
            writeScreenPlayData(member, D.screenplayName, "undercroft", "1")
            tell(member, "The pulses match the freight calls. Someone is drawing the Cthon upward from the Warrens, Level 117. Equip a rebreather and use this interlock again to descend.")
        end
    end
end

local function investigate(id, index, p)
    if readData(key(id, "powered")) ~= 1 then return surface(p) end
    if index >= 11 then return survey(id, index, p) end
    if index == 6 then return ride(id, p, false) end
    if index == 7 then
        writeScreenPlayData(p, D.screenplayName, "flat07", "1")
        return tell(p, "A voice crackles through the dust. 'Save me a plate, Venn. They have us shoring up the line again. I can see our window from the last car.'")
    end
    if index == 8 then
        if readData(key(id, "traced")) == 1 then return tell(p, "The calls came through the lower platform, behind the archive.") end
        if guarded(id, "exchange") then return tell(p, "Clear the Cthon from the exchange first.") end
        writeData(key(id, "traced"), 1)
        return broadcast(id, "The passenger line closed a century ago. Someone is still calling empty cars up from below. Clear the nest on the platform behind the archive.")
    end
    if readData(key(id, "traced")) ~= 1 then return tell(p, "Trace the freight calls at the transit archive first.") end
    if index == 9 then
        if guarded(id, "lower_platform") then return tell(p, "The brood warden and its pack guard the nest.") end
        if readData(key(id, "cleared")) == 1 then return end
        writeData(key(id, "cleared"), 1)
        remove(id, "control9")
        return broadcast(id, "The shaft is clear. Recover the destination log from Lower Line Control beside the shutter.")
    end
    if index == 10 then
        if readData(key(id, "cleared")) ~= 1 then return tell(p, "The nest is blocking the lower line.") end
        if readData(key(id, "recovered")) == 1 then return lowerLine(id, p, true) end
        writeData(key(id, "recovered"), 1)
        for _, member in ipairs(players(id)) do
            if permitted(id, member) then
                writeScreenPlayData(member, D.screenplayName, "buriedCity", "1")
                tell(member, "The last transfer came from the Undercroft, Level 684. A living operator ordered every ascent. Use Lower Line Control again to descend to 684.")
            end
        end
    end
end

local function operate(id, index, spec, p)
    if index == 0 then return D:selectCopy(ref(key(id, "control0")), p) end
    if index == 1 or index == 5 or not permitted(id, p) then return surface(p) end
    if index >= 6 then return investigate(id, index, p) end
    if index == 2 or index == 3 then
        if guarded(id, spec[1]) then return tell(p, "The Cthon are still guarding this nest.") end
        if readData(key(id, "nest" .. index)) ~= 0 then return end
        writeData(key(id, "nest" .. index), 1)
        remove(id, "control" .. index)
        if readData(key(id, "nest" .. (5-index))) == 0 then
            broadcast(id, "Nest destroyed. Clear the other intake gallery.")
        else
            broadcast(id, "Both nests destroyed. Clear the relay room and restore freight power.")
        end
    elseif index == 4 then
        if readData(key(id, "powered")) == 1 then return ride(id, p, true) end
        if readData(key(id, "nest2")) + readData(key(id, "nest3")) ~= 2 then
            return tell(p, "The intake sensors are blocked. Destroy both nests first.")
        end
        if guarded(id, "relay") then return tell(p, "Clear the Cthon from the relay room first.") end
        writeData(key(id, "powered"), 1)
        for _, member in ipairs(players(id)) do
            if permitted(id, member) then
                writeScreenPlayData(member, D.screenplayName, "distribution", "1")
                tell(member, "Level 3286 secured. The log shows hundreds of unscheduled ascents. Every override came from below. Use this relay again to descend to Level 2117.")
            end
        end
    end
end

CoruscantDescentMenu = {}
function CoruscantDescentMenu:fillObjectMenuResponse(item, menu, p)
    if not canUse(item, p) then return end
    local id, index, spec = identify(item)
    if not spec then return end
    local label = spec[8]
    if index == 4 and readData(key(id, "powered")) == 1 then label = "Descend to Level 2117" end
    if index == 10 and readData(key(id, "recovered")) == 1 then
        label = "Descend to Level 684"
        LuaObjectMenuResponse(menu):addRadialMenuItem(21, 3, "Return to Level 3286")
    end
    if index == 15 and readData(key(id, "decoded")) == 1 then
        label = "Descend to Level 117"
        LuaObjectMenuResponse(menu):addRadialMenuItem(21, 3, "Return to Level 2117")
    end
    if index == 21 and readData(key(id, "outfall")) == 1 then
        label = "Descend to Level 27"
        LuaObjectMenuResponse(menu):addRadialMenuItem(21, 3, "Return to Level 684")
    end
    if index == 25 and readData(key(id, "register")) == 1 then label = "Descend to Level 5" end
    if index == 27 and readData(key(id, "airflow")) == 1 then label = "Answer Veya" end
    if index == 30 and readData(key(id, "refuge")) == 1 then label = "Descend to Level 4" end
    if index == 31 and readData(key(id, "complete")) == 1 then
        LuaObjectMenuResponse(menu):addRadialMenuItem(21, 3, "Return to the Sump")
    end
    if index == 34 then
        if readData(key(id, "complete")) == 1 then label = "Check the silent line"
        elseif readData(key(id, "battle")) == 1 then label = "Check the caller"
        elseif listener(id, p) and readData(listener(id, p)) == 1 then
            label = "Sever the call (combat)"
            if readData(key(id, "response")) == 1 then
                LuaObjectMenuResponse(menu):addRadialMenuItem(21, 3, "Play the live answer from the dry gallery")
            end
        end
    end
    LuaObjectMenuResponse(menu):addRadialMenuItem(20, 3, label)
end

function CoruscantDescentMenu:handleObjectMenuSelect(item, p, option)
    if (option == 20 or option == 21) and canUse(item, p) then
        local id, index, spec = identify(item)
        if option == 21 then
            if (index == 31 or index == 34) and permitted(id, p) then finale(id, index, p, true) end
            if index == 21 and permitted(id, p) and readData(key(id, "outfall")) == 1 then drainLift(id, p, false) end
            if index == 15 and permitted(id, p) and readData(key(id, "decoded")) == 1 then lowerLine(id, p, false) end
            if index == 10 and permitted(id, p) and readData(key(id, "recovered")) == 1 then ride(id, p, false) end
        elseif spec then
            operate(id, index, spec, p)
        end
    end
    return 0
end

local function unlocked(id, root)
    if root == id then return true end
    if readData(key(id, "powered")) ~= 1 then return false end
    if root == D.cities[id] then return true end
    if readData(key(id, "recovered")) ~= 1 then return false end
    if root == D.depths[id] then return true end
    if readData(key(id, "decoded")) ~= 1 then return false end
    if root == D.warrens[id] then return true end
    if readData(key(id, "outfall")) ~= 1 then return false end
    if root == D.ossuaries[id] then return true end
    if readData(key(id, "register")) ~= 1 then return false end
    return root == D.refuges[id] or (root == D.nests[id] and readData(key(id, "refuge")) == 1)
end

function D:playerLoggedIn(p)
    if not p or SceneObject(p):getZoneName() ~= zone then return end
    local root = SceneObject(p):getRootParent()
    if not root then return end
    local id = runFor(oid(root))
    if not id then return end
    if not permitted(id, p) or not unlocked(id, oid(root)) then
        surface(p)
    elseif (oid(root) == D.warrens[id] or oid(root) == D.ossuaries[id] or oid(root) == D.refuges[id] or oid(root) == D.nests[id]) and not sealed(p) then
        drainLift(id, p, false)
    else
        writeData(key(id, "last"), os.time())
    end
end

local function service(id, now)
    local expiry = readData(key(id, "until"))
    if expiry == 0 then
        -- Recover a character restored to an old cell after a process restart.
        for _, p in ipairs(players(id)) do surface(p) end
        return
    end
    if now >= expiry then return reset(id) end
    local present = false
    for _, p in ipairs(players(id)) do
        local root = SceneObject(p):getRootParent()
        if permitted(id, p) and root and unlocked(id, oid(root)) then
            if (oid(root) == D.warrens[id] or oid(root) == D.ossuaries[id] or oid(root) == D.refuges[id] or oid(root) == D.nests[id]) and not sealed(p) then
                drainLift(id, p, false)
                tell(p, "Your air seal failed. Emergency lift to Level 684.")
            end
            present = true
        else
            surface(p)
        end
    end
    if present then
        writeData(key(id, "last"), now)
    elseif now - readData(key(id, "last")) >= D.idleSeconds or readData(key(id, "complete")) == 1 then
        reset(id)
    end
end

function D:pulse(_, run)
    if not isZoneEnabled(zone) or tonumber(run) ~= readData(key(self.hoist, "run")) then return end
    local now = os.time()
    if now >= readData(key(self.hoist, "service")) then
        if not place(self.hoist, 0, entrance) then
            print("CoruscantDescent: waiting for the Sump hoist cell or control")
        end
        for _, id in ipairs(self.copies) do service(id, now) end
        writeData(key(self.hoist, "service"), now + 10)
    end
    for _, id in ipairs(self.copies) do migration(id, now) end
    for _, p in ipairs(players(self.hoist)) do
        local request = key(oid(p), "request")
        local id = readData(request)
        if id ~= 0 then
            deleteData(request)
            if readData(key(oid(p), "requestUntil")) >= now then admit(id, p) end
            deleteData(key(oid(p), "requestUntil"))
        end
    end
    createEvent(1000, self.screenplayName, "pulse", nil, run)
end

function D:start()
    if not isZoneEnabled(zone) then return end
    local run = readData(key(self.hoist, "run")) + 1
    writeData(key(self.hoist, "run"), run)
    deleteData(key(self.hoist, "service"))
    self:pulse(nil, tostring(run))
end
