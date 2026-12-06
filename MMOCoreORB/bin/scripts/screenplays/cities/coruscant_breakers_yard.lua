-- Breaker's Yard ambient crew. The outer test loop belongs to the diagnostic unit.
CoruscantBreakerYard = ScreenPlay:new { screenplayName = "CoruscantBreakerYard", numberOfActs = 1 }
registerScreenPlay("CoruscantBreakerYard", true)

local prefix = "CoruscantBreakerYard:"
-- Stable role key, template, display name, initial heading and an ordered world-space circuit.
local posts = {
    { "owner0", "crsc_port_factor", "Parts Broker", 135, { { 3700.503, 3027.416 } } },
    { "buyer0", "crsc_port_shift_hand", "Belt Picker", -47, { { 3703.416, 3024.885 } } },
    { "owner1", "crsc_port_dockhand", "Coil Winder", 135, { { 3692.725, 3013.981 } } },
    { "buyer1", "crsc_port_arrival", "Off-shift Sorter", -47, { { 3695.638, 3011.450 } } },
    { "owner2", "crsc_port_traveler", "Motor Rebuilder", 135, { { 3681.411, 3004.082 } } },
    { "buyer2", "crsc_port_courier", "Parts Runner", -47, { { 3684.324, 3001.550 } } },
    { "owner3", "crsc_port_agent", "Exchange Clerk", 135, { { 3672.926, 2991.354 } } },
    { "buyer3", "crsc_port_shift_hand", "Wire Stripper", -47, { { 3675.839, 2988.823 } } },
    { "owner4", "crsc_port_skipper", "Scrap Dealer", 135, { { 3658.076, 2984.990 } } },
    { "buyer4", "crsc_port_traveler", "Independent Salvager", -47, { { 3660.990, 2982.459 } } },
    { "assessor", "crsc_port_shift_hand", "Wreck Assessor", 70, { { 3720.389, 2971.188 } } },
    { "collector", "crsc_port_arrival", "Drive Scavenger", -16, { { 3722.234, 2969.469 } } },
    { "picker", "crsc_port_dockhand", "Hull Picker", 138, { { 3725.961, 2989.968 } } },
    { "quarter", "crsc_port_factor", "Lot Caller", 123, { { 3811.050, 3128.435 } } },
    { "bidder", "crsc_port_skipper", "Reclaimer", -62, { { 3812.670, 3127.367 } } },
    { "tent", "crsc_port_traveler", "Displaced Line Worker", -133, { { 3675.000, 3155.000 } } },
    { "tenant", "crsc_port_shift_hand", "Former Lift Operator", 57, { { 3673.100, 3153.810 } } },
    { "tenant2", "crsc_port_arrival", "Shelter Resident", -70, { { 3673.280, 3172.000 } } },
    { "tinker", "crsc_port_dockhand", "Wire Mender", 119, { { 3671.400, 3173.000 } } },
    { "lookout", "crsc_port_courier", "Yard Lookout", -155, { { 3666.000, 3132.000 } } },
    { "crew0", "crsc_port_shift_hand", "Hull Breaker", 17, { { 3952.190, 2987.240 } } },
    { "crew1", "crsc_port_shift_hand", "Motors Specialist", 17, { { 3930.190, 2987.240 } } },
    { "crew2", "crsc_port_shift_hand", "Chassis Stripper", 17, { { 3908.190, 2987.240 } } },
    { "crew3", "crsc_port_shift_hand", "Scrap Sorter", 17, { { 3886.190, 2987.240 } } },
    { "foreman", "crsc_port_skipper", "Breaker Foreman", -6, { { 3930.390, 2985.190 } } },
    { "porter", "crsc_port_baggage_droid", "Parts Porter", -33, { { 3886.140, 2979.500 } } },
    { "mule", "crsc_port_lifter", "Salvage Loader", -90, { { 3942.000, 2966.000 }, { 3898.000, 2966.000 } } },
    { "cart", "crsc_port_astromech", "Inventory Runner", 90, { { 3781.000, 2981.000 }, { 3826.000, 2981.000 } } },
    { "west", "crsc_port_arrival", "Scrap Courier", -45, { { 3657.000, 2956.000 }, { 3617.000, 2996.000 }, { 3617.000, 3065.000 }, { 3617.000, 2996.000 } } },
    { "east", "crsc_port_shift_hand", "Cable Reclaimer", 90, { { 3735.000, 2934.000 }, { 3838.000, 2934.000 } } },
    { "feeder", "crsc_port_astromech", "Unattended Line Feeder", -135, { { 3898.958, 3180.988 }, { 3889.766, 3171.795 }, { 3876.331, 3158.360 }, { 3889.766, 3171.795 } } },
    { "test0", "crsc_port_lifter", "CLL-8 (Calibration Fault)", 90, { { 3961.000, 3104.600 }, { 3965.300, 3103.448 }, { 3968.448, 3100.300 }, { 3969.600, 3096.000 }, { 3969.600, 3071.000 }, { 3968.448, 3066.700 }, { 3965.300, 3063.552 }, { 3961.000, 3062.400 }, { 3937.000, 3062.400 }, { 3932.700, 3063.552 }, { 3929.552, 3066.700 }, { 3928.400, 3071.000 }, { 3928.400, 3096.000 }, { 3929.552, 3100.300 }, { 3932.700, 3103.448 }, { 3937.000, 3104.600 } } },
    { "test1", "crsc_port_lifter", "CLL-8 (Cycle Incomplete)", -90, { { 3937.000, 3062.400 }, { 3932.700, 3063.552 }, { 3929.552, 3066.700 }, { 3928.400, 3071.000 }, { 3928.400, 3096.000 }, { 3929.552, 3100.300 }, { 3932.700, 3103.448 }, { 3937.000, 3104.600 }, { 3961.000, 3104.600 }, { 3965.300, 3103.448 }, { 3968.448, 3100.300 }, { 3969.600, 3096.000 }, { 3969.600, 3071.000 }, { 3968.448, 3066.700 }, { 3965.300, 3063.552 }, { 3961.000, 3062.400 } } },
    { "test2", "crsc_port_astromech", "Diagnostic Droid (Offline Link)", 0, { { 3973.000, 3071.000 }, { 3971.392, 3065.000 }, { 3967.000, 3060.608 }, { 3961.000, 3059.000 }, { 3937.000, 3059.000 }, { 3931.000, 3060.608 }, { 3926.608, 3065.000 }, { 3925.000, 3071.000 }, { 3925.000, 3096.000 }, { 3926.608, 3102.000 }, { 3931.000, 3106.392 }, { 3937.000, 3108.000 }, { 3961.000, 3108.000 }, { 3967.000, 3106.392 }, { 3971.392, 3102.000 }, { 3973.000, 3096.000 } } },
}

local function ensure(post)
    local key = prefix .. post[1]
    local p = getSceneObject(readData(key))
    local route = post[5]
    local spawned = false
    if not (p and SceneObject(p):isAiAgent() and SceneObject(p):getZoneName() == "coruscant"
        and SceneObject(p):getParentID() == 0 and AiAgent(p):getCreatureTemplateName() == post[2]
        and not CreatureObject(p):isDead()) then
        p = spawnMobile("coruscant", post[2], 0, route[1][1], 0, route[1][2], post[4], 0)
        if not p then return end
        CreatureObject(p):setCustomObjectName(post[3])
        writeData(key, SceneObject(p):getObjectID())
        spawned = true
    end
    local ai = AiAgent(p)
    if #route == 1 then
        if spawned then ai:addObjectFlag(AI_STATIONARY) end
        return
    end
    if ai:getPatrolPointsSize() > 0 then return end
    -- Rejoin at the nearest station if the native queue was interrupted.
    local x,y = SceneObject(p):getPositionX(), SceneObject(p):getPositionY()
    local near, best = 1, math.huge
    for j,pt in ipairs(route) do
        local d = (pt[1]-x)^2 + (pt[2]-y)^2
        if d < best then near,best = j,d end
    end
    ai:removeObjectFlag(AI_STATIONARY)
    ai:clearCurrentPath()
    ai:setMovementState(AI_PATROLLING)
    for step = (best < 3 and 1 or 0), #route do
        local goal = route[1+(near-1+step)%#route]
        local dx,dy = goal[1]-x,goal[2]-y
        local n = math.ceil(math.sqrt(dx*dx+dy*dy)/38)
        for leg = 1,n do
            ai:addPatrolPoint(x+leg*dx/n,0,y+leg*dy/n,nil)
        end
        x,y = goal[1],goal[2]
    end
    ai:executeBehavior()
end

local exchanges = {
    {"buyer0", "It's missing the other half.", "owner0", "That one's on the next table."},
    {"buyer2", "You tested this?", "owner2", "Twice. Stand back when you start it."},
    {"assessor", "The drive still turns.", "collector", "Then help me get it out."},
    {"tenant", "Did the line stop last night?", "tent", "Only long enough to wake me."},
    {"foreman", "How many came off the line today?", "crew1", "Forty since first bell. Nobody's collecting them."},
    {"quarter", "Last call on the whole lot.", "bidder", "Throw in the cable and I'll take it."}
}

local function voices(now)
    if now < readData(prefix .. "due") then return end
    local reply = readData(prefix .. "reply")
    local start = readData(prefix .. "last")
    for i=1,#exchanges do
        local j = reply > 0 and reply or (start+i-1)%#exchanges+1
        local e = exchanges[j]
        local a,b = getSceneObject(readData(prefix .. e[1])), getSceneObject(readData(prefix .. e[3]))
        if a and b and SceneObject(a):isAiAgent() and SceneObject(b):isAiAgent()
            and SceneObject(a):getZoneName()=="coruscant" and SceneObject(b):getZoneName()=="coruscant"
            and SceneObject(a):getParentID()==0 and SceneObject(b):getParentID()==0
            and not CreatureObject(a):isDead() and not CreatureObject(b):isDead()
            and SceneObject(a):getDistanceTo3d(b) < 6 then
            local p = reply > 0 and b or a
            for _,visitor in ipairs(SceneObject(p):getPlayersInRange(19) or {}) do
                if SceneObject(visitor):getParentID()==0 and SceneObject(p):getDistanceTo3d(visitor)<=19 then
                    spatialChat(p,e[reply > 0 and 4 or 2])
                    writeData(prefix .. "last",j)
                    writeData(prefix .. "reply",reply > 0 and 0 or j)
                    writeData(prefix .. "due",now+(reply > 0 and math.random(98,159) or 4))
                    return
                end
            end
        end
        if reply>0 then break end
    end
    writeData(prefix .. "reply",0)
    writeData(prefix .. "due",now+24)
end

function CoruscantBreakerYard:tick(_,run)
    if not isZoneEnabled("coruscant") or tonumber(run)~=readData(prefix.."run") then return end
    local now = os.time()
    local refresh = now>=readData(prefix.."check")
    for _,post in ipairs(posts) do
        if refresh or #post[5]>1 then ensure(post) end
    end
    if refresh then writeData(prefix.."check",now+60) end
    voices(now)
    createEvent(4000,self.screenplayName,"tick",nil,run)
end

function CoruscantBreakerYard:start()
    if not isZoneEnabled("coruscant") then return end
    local run = readData(prefix.."run")+1
    writeData(prefix.."run",run)
    writeData(prefix.."check",0)
    writeData(prefix.."reply",0)
    writeData(prefix.."due",0)
    self:tick(nil,tostring(run))
end
