-- Breaker's Yard. Keep the receiver's three rooms separate from the ambient yard screenplay.
CoruscantReceiverOffices = ScreenPlay:new { screenplayName = "CoruscantReceiverOffices", numberOfActs = 1 }
registerScreenPlay("CoruscantReceiverOffices", true)

local key = "CoruscantReceiverOffices:"
local building = 1493973003
-- Parent, template, name, X, horizontal Y, heading, optional ordered circuit.
local roster = {
    { 1493973301, "crsc_port_traveler", "Shelter Organizer", 24, 37, -145 },
    { 1493973301, "crsc_port_shift_hand", "Displaced Fitter", 23, 35.6, 35 },
    { 1493973301, "crsc_port_arrival", "Former Line Inspector", 31.7, 39.45, 100 },
    { 1493973301, "crsc_port_dockhand", "Cook", 35.97, 28, -90 },
    { 1493973301, "crsc_port_astromech", "Borrowed Utility Droid", 19, 29, -90 },
    { 1493973302, "crsc_port_courier", "Debt Runner", 30, 6, -90 },
    { 1493973302, "crsc_port_factor", "Claims Forger", 26, 5, 70 },
    { 1493973303, "crsc_jacks_boss", "Copper Jacks Receiver", 28, -24.5, 0 },
    { 1493973303, "crsc_jacks_broker", "Copper Jacks Fence", 24.6, -18, 125 },
    { 1493973303, "crsc_jacks_sentry", "Copper Jacks Sentry", 36, -12, 0 },
    { 0, "crsc_jacks_sentry", "Copper Jacks Sentry", 3804, 3041.8, 10 },
    { 0, "crsc_jacks_sentry", "Copper Jacks Sentry", 3809, 3044.8, 165 },
    { 0, "crsc_jacks_lookout", "Copper Jacks Lookout", 3797, 3026, 0, { { 3797, 3052 }, { 3815, 3052 }, { 3815, 3026 }, { 3797, 3026 } } },
    { 0, "crsc_jacks_lookout", "Copper Jacks Lookout", 3815, 3052, 180, { { 3815, 3026 }, { 3797, 3026 }, { 3797, 3052 }, { 3815, 3052 } } },
    { 0, "crsc_yard_fault_repair", "Runaway LE Repair Droid", 3651, 3250, 132 },
    { 0, "crsc_yard_fault_loader", "Faulted CLL-8 Loader", 3634, 3258, 112 },
    { 0, "crsc_yard_fault_repair", "Runaway LE Repair Droid", 3817, 3301, 188 },
    { 0, "crsc_yard_fault_loader", "Faulted CLL-8 Loader", 3786, 3302, 171 },
    { 0, "crsc_yard_fault_repair", "Runaway LE Repair Droid", 4018, 3181, -74 },
    { 0, "crsc_yard_fault_repair", "Runaway LE Repair Droid", 3827, 3312, 139 },
}

local function ready(room)
    if room == 0 then return true end
    local cell = getSceneObject(room)
    return cell and SceneObject(cell):isCellObject() and SceneObject(cell):getParentID() == building
        and SceneObject(cell):getZoneName() == "coruscant"
end

local function post(index, spec, now)
    local room, role, route = spec[1], spec[2], spec[7]
    if not ready(room) then return end
    local slot = key .. index
    local id = readData(slot)
    local p = id ~= 0 and getSceneObject(id)
    if p and SceneObject(p):isAiAgent() and AiAgent(p):getCreatureTemplateName() == role
            and not CreatureObject(p):isDead() then
        -- A live actor may have followed a player away from its post. Never clone it.
        if not route or SceneObject(p):getParentID() ~= 0 or SceneObject(p):getZoneName() ~= "coruscant" then return end
    else
        if id ~= 0 then
            writeData(slot, 0)
            writeData(slot .. ":due", now + 180)
            return
        end
        if now < readData(slot .. ":due") then return end
        p = spawnMobile("coruscant", role, 0, spec[4], room == 0 and 0 or 0.035, spec[5], spec[6], room)
        if not p then return end
        writeData(slot, SceneObject(p):getObjectID())
        CreatureObject(p):setCustomObjectName(spec[3])
        if not route then
            if not string.find(role, "crsc_yard_fault_", 1, true) then AiAgent(p):addObjectFlag(AI_STATIONARY) end
            return
        end
    end
    local ai = AiAgent(p)
    if ai:getPatrolPointsSize() > 0 then return end
    local x,y = SceneObject(p):getPositionX(),SceneObject(p):getPositionY()
    local near,best = 1,math.huge
    for j,pt in ipairs(route) do
        local d = (x-pt[1])^2 + (y-pt[2])^2
        if d < best then near,best = j,d end
    end
    ai:removeObjectFlag(AI_STATIONARY)
    ai:clearCurrentPath()
    ai:setMovementState(AI_PATROLLING)
    for j = (best < 4 and 1 or 0), #route do
        local pt = route[1+(near-1+j)%#route]
        ai:addPatrolPoint(pt[1], 0, pt[2], nil)
    end
    ai:executeBehavior()
end

function CoruscantReceiverOffices:tick(_,run)
    if not isZoneEnabled("coruscant") or tonumber(run) ~= readData(key .. "run") then return end
    local now = os.time()
    local refresh = now >= readData(key .. "refresh")
    for i,spec in ipairs(roster) do
        if refresh or spec[7] then post(i,spec,now) end
    end
    if refresh then writeData(key .. "refresh", now+30) end
    createEvent(6000,self.screenplayName,"tick",nil,run)
end

function CoruscantReceiverOffices:start()
    if not isZoneEnabled("coruscant") then return end
    local run = readData(key .. "run")+1
    writeData(key .. "run",run)
    writeData(key .. "refresh",0)
    self:tick(nil,tostring(run))
end
