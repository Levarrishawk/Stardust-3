-- Foundry shift traffic. The yard crew and their haul clock remain independent.
CoruscantFoundryTraffic = ScreenPlay:new { screenplayName = "CoruscantFoundryTraffic", numberOfActs = 1 }
registerScreenPlay("CoruscantFoundryTraffic", true)

local prefix = "CoruscantFoundryTraffic:"
local hand = "crsc_port_shift_hand"
local driver = "crsc_port_dispatch_pilot"
-- The TCG deed pairs the PCD with this mount. Its saddle supplies the enclosed hull.
local transport = "object/mobile/vehicle/tcg_military_transport.iff"
local function street(offset, distance)
    return { 3131 + (distance-offset)/math.sqrt(2), 3250 - (distance+offset)/math.sqrt(2) }
end

local jobs = { "Mill Hand", "Furnace Tender", "Reclamation Sorter", "Pipefitter", "Coolant Technician",
    "Freight Handler", "Shift Laborer", "Droid Mechanic", "Casting Operator", "Maintenance Fitter" }
local walkers = {}
-- A loop per sidewalk. Stagger the starting groups and their turnarounds so
-- nobody crosses the vehicle lane, even at the shuttle ramp and service gate.
local function sidewalk(side, first, last, starts)
    for lane = 1, 2 do
        for i, distance in ipairs(starts) do
            local id = #walkers + 1
            local outward = (lane == 1) == (side == 1)
            local inner = (5.37 + (i%3)*.21) * side
            local outer = (6.77 + (i%4)*.14) * side
            local near = first + (i*3+lane)%6
            local far = last - (i*5+lane)%7
            local a, b = inner, outer
            if side < 0 then a, b = b, a end
            local along = outward and distance or first+last-distance
            local spawn = street(outward and a or b, along + (side < 0 and 3.4 or 0))
            walkers[id] = {
                key = prefix .. "hand" .. id, spawn = spawn, name = jobs[1+(id*7+lane)%#jobs],
                route = { street(a,far), street(b,far), street(b,near), street(a,near) },
                initial = outward and 1 or 3,
            }
        end
    end
end
for _, side in ipairs({-1,1}) do
    sidewalk(side,110,365,{123,128,166,192,198,231,263,288,295,342})
    sidewalk(side,395,457,{409,438})
end

local function onDuty(p, template, parent)
    return p and SceneObject(p):isAiAgent() and SceneObject(p):getZoneName() == "coruscant"
        and SceneObject(p):getParentID() == parent and AiAgent(p):getCreatureTemplateName() == template
        and not CreatureObject(p):isDead()
end

local function walk(spec)
    local p = getSceneObject(readData(spec.key))
    if not onDuty(p, hand, 0) then
        p = spawnMobile("coruscant", hand, 0, spec.spawn[1], 0, spec.spawn[2], spec.initial == 1 and 135 or -45, 0)
        if not p then return end
        CreatureObject(p):setCustomObjectName(spec.name)
        writeData(spec.key, SceneObject(p):getObjectID())
    elseif AiAgent(p):getPatrolPointsSize() > 0 then
        return
    end
    -- Queue a circuit in the native cityPatrol walker. Never reset a route in progress.
    local ai = AiAgent(p)
    ai:removeObjectFlag(AI_STATIONARY)
    ai:clearCurrentPath()
    ai:setMovementState(AI_PATROLLING)
    local x,y = SceneObject(p):getPositionX(),SceneObject(p):getPositionY()
    for step = 0, 3 do
        local point = spec.route[1+(spec.initial-1+step)%4]
        local dx,dy = point[1]-x,point[2]-y
        local legs = math.ceil(math.sqrt(dx*dx+dy*dy)/44)
        for i = 1, legs do
            ai:addPatrolPoint(x+dx*i/legs, 0, y+dy*i/legs, nil)
        end
        x,y = point[1],point[2]
    end
    ai:executeBehavior()
end

-- Each transport has its own straight and an unobstructed hover turn at either end.
local roads = {
    { street(0,96), street(0,380), speed = 6.3, start = .63 },
    { {3065,2998}, {3065,3298}, speed = 7.8, start = .28 },
    { {3091,3316}, {3380,3316}, speed = 7.2, start = .74 },
}
local interval = 125
local turnTicks = 32
local heading = math.atan2 or math.atan

-- Theed / Coronet use an event on the vehicle. Core3 locks that object for
-- the callback. The mounted driver is contained, not an outdoor pedestrian.
local function schedule(p, index, run)
    local id = SceneObject(p):getObjectID()
    if readData(id .. ":foundryRun") == tonumber(run) then return end
    writeData(id .. ":foundryRun", tonumber(run))
    writeData(id .. ":foundryRoad", index)
    createEvent(interval + (index-1)*20, "CoruscantFoundryTraffic", "moveTransport", p, run)
end

local function assign(index, road, run)
    local key = prefix .. "road" .. index
    local p = getSceneObject(readData(key))
    if p and SceneObject(p):isVehicleObject() and SceneObject(p):getZoneName() == "coruscant" then
        local seated = SceneObject(p):getSlottedObject("rider")
        if seated then
            if SceneObject(seated):getObjectID() == readData(key .. ":driver") then
                schedule(p, index, run)
            end
            return
        end
        SceneObject(p):destroyObjectFromWorld()
    end
    local rider = getSceneObject(readData(key .. ":driver"))
    if onDuty(rider, driver, 0) then SceneObject(rider):destroyObjectFromWorld() end
    local dx, dy = road[2][1]-road[1][1], road[2][2]-road[1][2]
    local x, y = road[1][1]+dx*road.start, road[1][2]+dy*road.start
    local angle = heading(dx,dy)
    p = spawnSceneObject("coruscant", transport, x, 0, y, 0, angle)
    if not p then return end
    rider = spawnMobile("coruscant", driver, 0, x+2, 0, y, math.deg(angle), 0)
    if rider then
        CreatureObject(rider):clearOptionBit(AIENABLED)
        CreatureObject(rider):setCustomObjectName("Works Patrol Driver")
        AiAgent(rider):addObjectFlag(AI_STATIONARY)
        AiAgent(rider):clearPatrolPoints()
        AiAgent(rider):clearCurrentPath()
    end
    if not rider or not mountNpc(rider,p) then
        if rider then SceneObject(rider):destroyObjectFromWorld() end
        SceneObject(p):destroyObjectFromWorld()
        return
    end
    writeData(key, SceneObject(p):getObjectID())
    writeData(key .. ":driver", SceneObject(rider):getObjectID())
    writeData(key .. ":target", 2)
    writeData(key .. ":turn", 0)
    schedule(p, index, run)
end

local function drive(p, vehicle, key, road)
    local target = readData(key .. ":target")
    local goal, start = road[target], road[3-target]
    if not goal then return end
    local turn = readData(key .. ":turn")
    if turn > 0 then
        local angle = heading(goal[1]-start[1],goal[2]-start[2])
        vehicle:updateDirection(angle + math.pi*(turnTicks+1-turn)/turnTicks)
        if turn == 1 then writeData(key .. ":target",3-target) end
        writeData(key .. ":turn", turn-1)
        return
    end
    local x,y = vehicle:getPositionX(),vehicle:getPositionY()
    local dx,dy = goal[1]-x,goal[2]-y
    local distance = math.sqrt(dx*dx+dy*dy)
    if distance < .1 then
        writeData(key .. ":turn",turnTicks)
        return
    end
    local speed = math.min(road.speed, math.max(1.6,distance*.95))
    local fraction = math.min(1,speed*interval/1000/distance)
    local nx,ny = x+dx*fraction,y+dy*fraction
    local nz = getTerrainHeight(p,nx,ny)
    local ok,sx,sz,sy = canMoveVehiclePatrol(p,nx,nz,ny,speed,interval)
    if not ok then
        -- Wait for temporary obstructions. Only accept native detours inside this lane.
        if not sx or math.abs(sz-nz) > .25 then return end
        local vx,vy = goal[1]-start[1],goal[2]-start[2]
        local cross = (sx-start[1])*vy-(sy-start[2])*vx
        if cross*cross > 1.44*(vx*vx+vy*vy) then return end
        nx,nz,ny = sx,sz,sy
    end
    vehicle:setDirectionalHeading(heading(nx-x,ny-y))
    vehicle:teleport(nx,nz,ny,0)
end

local function active(run)
    return isZoneEnabled("coruscant") and tonumber(run) == readData(prefix .. "run")
end

function CoruscantFoundryTraffic:roster(_,run)
    if not active(run) then return end
    for _,spec in ipairs(walkers) do walk(spec) end
    for i,road in ipairs(roads) do assign(i,road,run) end
    createEvent(10000,self.screenplayName,"roster",nil,run)
end

function CoruscantFoundryTraffic:moveTransport(p,run)
    if not p or not active(run) then return end
    local vehicle = SceneObject(p)
    if vehicle:getZoneName() ~= "coruscant" then return end
    local id = vehicle:getObjectID()
    local index = readData(id .. ":foundryRoad")
    local key = prefix .. "road" .. index
    if not roads[index] or readData(key) ~= id then return end
    drive(p,vehicle,key,roads[index])
    createEvent(interval,self.screenplayName,"moveTransport",p,run)
end

function CoruscantFoundryTraffic:start()
    if not isZoneEnabled("coruscant") then return end
    local run = readData(prefix .. "run")+1
    writeData(prefix .. "run",run)
    self:roster(nil,tostring(run))
end
