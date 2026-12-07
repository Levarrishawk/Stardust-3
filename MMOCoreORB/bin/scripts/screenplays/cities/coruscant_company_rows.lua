-- Company Rows. Public seats stay free for players. Routes are outdoor only.
CoruscantCompanyRows = ScreenPlay:new { screenplayName = "CoruscantCompanyRows", numberOfActs = 1 }
registerScreenPlay("CoruscantCompanyRows", true)

local prefix = "CoruscantCompanyRows:"
-- Stable role key, template, display name, initial heading and an ordered world-space circuit.
local posts = {
    { "stall0", "crsc_port_arrival", "Produce Seller", -90, { { 3417.130, 2481.720 } } },
    { "buyer0", "crsc_port_courier", "Market Regular", 90, { { 3414.010, 2481.620 } } },
    { "stall7", "crsc_port_traveler", "Shift Baker", 90, { { 3404.870, 2481.720 } } },
    { "stall1", "crsc_port_dockhand", "Droid Tinker", -90, { { 3417.130, 2492.920 } } },
    { "stall8", "crsc_port_relative", "Clothes Mender", 90, { { 3404.870, 2492.920 } } },
    { "buyer8", "crsc_port_skipper", "Market Regular", -90, { { 3407.990, 2492.820 } } },
    { "stall2", "crsc_port_agent", "Preserves Seller", -90, { { 3417.130, 2504.120 } } },
    { "buyer2", "crsc_port_shift_hand", "Market Regular", 90, { { 3414.010, 2504.020 } } },
    { "stall9", "crsc_port_factor", "Fishmonger", 90, { { 3404.870, 2504.120 } } },
    { "stall3", "crsc_port_traveler", "Shift Baker", -90, { { 3417.130, 2515.320 } } },
    { "stall10", "crsc_port_skipper", "Instrument Dealer", 90, { { 3404.870, 2515.320 } } },
    { "buyer10", "crsc_port_dockhand", "Market Regular", -90, { { 3407.990, 2515.220 } } },
    { "stall4", "crsc_port_relative", "Clothes Mender", -90, { { 3417.130, 2526.520 } } },
    { "buyer4", "crsc_port_skipper", "Market Regular", 90, { { 3414.010, 2526.420 } } },
    { "stall11", "crsc_port_arrival", "Produce Seller", 90, { { 3404.870, 2526.520 } } },
    { "stall5", "crsc_port_factor", "Fishmonger", -90, { { 3417.130, 2537.720 } } },
    { "stall12", "crsc_port_dockhand", "Droid Tinker", 90, { { 3404.870, 2537.720 } } },
    { "buyer12", "crsc_port_traveler", "Market Regular", -90, { { 3407.990, 2537.620 } } },
    { "stall6", "crsc_port_skipper", "Instrument Dealer", -90, { { 3417.130, 2548.920 } } },
    { "buyer6", "crsc_port_dockhand", "Market Regular", 90, { { 3414.010, 2548.820 } } },
    { "stall13", "crsc_port_agent", "Preserves Seller", 90, { { 3404.870, 2548.920 } } },
    { "tote", "crsc_port_astromech", "Order Runner", 0, { { 3412.260, 2478.000 }, { 3412.260, 2552.000 } } },
    { "shopping", "crsc_port_arrival", "Shopper", -180, { { 3409.840, 2546.000 }, { 3409.840, 2480.000 } } },
    { "hop", "crsc_rows_child", "Courtyard Child", -45, { { 3404.355, 2676.787 }, { 3399.603, 2681.539 }, { 3401.378, 2683.314 }, { 3406.130, 2678.562 } } },
    { "skip", "crsc_rows_child", "Courtyard Child", 60, { { 3400.204, 2678.378 } } },
    { "turn", "crsc_rows_child", "Courtyard Child", 25, { { 3401.456, 2677.112 } } },
    { "mother", "crsc_port_agent", "Local Resident", -77, { { 3408.789, 2678.901 } } },
    { "mend", "crsc_port_dockhand", "Pipe Fitter", 135, { { 3423.489, 2684.410 } } },
    { "laundry", "crsc_port_courier", "Laundry Worker", 135, { { 3384.005, 2646.438 } } },
    { "home", "crsc_port_shift_hand", "Returning Mill Hand", -45, { { 3423.765, 2641.552 }, { 3395.481, 2669.836 } } },
    { "retired", "crsc_rows_retiree", "Retired Die Setter", -135, { { 3378.134, 2706.374 } } },
    { "mate", "crsc_rows_retiree", "Retired Press Operator", 45, { { 3376.719, 2704.960 } } },
    { "school", "crsc_rows_child", "Courtyard Child", 135, { { 3344.808, 2719.364 }, { 3365.314, 2698.858 }, { 3364.748, 2694.050 }, { 3356.263, 2702.535 }, { 3356.121, 2708.050 } } },
    { "patch", "crsc_port_baggage_droid", "Housing Maintenance Droid", -45, { { 3344.532, 2681.597 } } },
    { "porter", "crsc_port_traveler", "Laundry Porter", -45, { { 3383.981, 2719.505 } } },
    { "westt", "crsc_port_agent", "Tenant", 90, { { 3432.000, 2426.280 } } },
    { "weste", "crsc_rows_retiree", "Pensioner", -90, { { 3433.970, 2426.280 } } },
    { "westw", "crsc_port_arrival", "Shift Worker", 0, { { 3423.000, 2386.000 }, { 3423.000, 2427.000 } } },
    { "westr", "crsc_port_dockhand", "Housing Steward", -140, { { 3403.000, 2423.500 } } },
    { "eastt", "crsc_port_agent", "Tenant", -180, { { 3128.280, 2709.000 } } },
    { "easte", "crsc_rows_retiree", "Pensioner", 0, { { 3128.280, 2707.030 } } },
    { "eastw", "crsc_port_shift_hand", "Shift Worker", 90, { { 3088.000, 2718.000 }, { 3129.000, 2718.000 } } },
    { "eastr", "crsc_port_dockhand", "Housing Steward", -50, { { 3125.500, 2738.000 } } },
    { "keeper", "crsc_port_agent", "Block Custodian", 57, { { 3164.956, 2469.076 } } },
    { "tenant", "crsc_port_relative", "New Tenant", -123, { { 3166.569, 2470.264 } } },
    { "post", "crsc_port_astromech", "Post Droid", 45, { { 3168.506, 2464.678 }, { 3182.648, 2478.820 } } },
    { "orderly", "crsc_port_courier", "Clinic Orderly", 45, { { 3317.577, 2562.425 } } },
    { "patient", "crsc_rows_retiree", "Retired Crane Driver", -135, { { 3318.870, 2563.719 } } },
    { "aid", "crsc_port_interpreter", "Intake Droid", -45, { { 3332.666, 2569.708 } } },
    { "cook", "crsc_port_dockhand", "Kitchen Hand", -135, { { 3276.386, 2634.261 } } },
    { "late", "crsc_port_shift_hand", "Night Shift Regular", 45, { { 3274.972, 2632.847 } } },
    { "server", "crsc_port_traveler", "Caf Server", -135, { { 3263.347, 2616.683 }, { 3256.276, 2609.611 } } },
    { "filling", "crsc_port_arrival", "Water Carrier", -90, { { 3126.890, 2559.000 } } },
    { "next", "crsc_port_agent", "Waiting Resident", -105, { { 3128.780, 2559.550 } } },
    { "filter", "crsc_port_dockhand", "Filter Tender", -90, { { 3127.100, 2590.000 } } },
    { "greens", "crsc_port_traveler", "Grower", 0, { { 3305.000, 2444.200 } } },
    { "collect", "crsc_port_courier", "Produce Buyer", -180, { { 3305.000, 2446.150 } } },
    { "load", "crsc_port_baggage_droid", "Harvest Droid", -145, { { 3278.000, 2444.640 } } },
    { "tender", "crsc_port_shift_hand", "Garden Tender", 90, { { 3251.000, 2448.670 }, { 3333.000, 2448.670 } } },
    { "fix", "crsc_port_dockhand", "Cooperative Mechanic", 0, { { 3184.000, 2681.250 } } },
    { "help", "crsc_port_baggage_droid", "Parts Droid", 55, { { 3182.000, 2681.000 } } },
    { "teach", "crsc_rows_retiree", "Retired Droidwright", -90, { { 3223.000, 2680.600 } } },
    { "apprentice", "crsc_port_traveler", "Apprentice", 90, { { 3221.000, 2680.600 } } },
    { "walk0", "crsc_port_shift_hand", "Foundry Hand", -135, { { 3464.000, 2761.000 }, { 3384.000, 2681.000 } } },
    { "walk1", "crsc_port_arrival", "Resident", 45, { { 3332.000, 2634.000 }, { 3406.000, 2708.000 } } },
    { "walk2", "crsc_port_traveler", "Returning Worker", -180, { { 3375.000, 2569.000 }, { 3375.000, 2503.000 } } },
    { "walk3", "crsc_port_astromech", "Parcel Droid", -90, { { 3359.000, 2455.000 }, { 3318.000, 2455.000 } } },
    { "walk4", "crsc_port_shift_hand", "Foundry Hand", 0, { { 3160.000, 2564.000 }, { 3160.000, 2636.000 } } },
    { "walk5", "crsc_port_arrival", "Resident", 90, { { 3250.000, 2763.000 }, { 3337.000, 2763.000 } } },
    { "walk6", "crsc_port_traveler", "Returning Worker", -180, { { 3464.000, 2690.000 }, { 3464.000, 2594.000 } } },
    { "walk7", "crsc_port_astromech", "Parcel Droid", 45, { { 3183.000, 2480.000 }, { 3224.000, 2521.000 } } },
    { "kitchenRun", "crsc_port_arrival", "Kitchen Volunteer", -180, { { 3147.000, 2750.000 }, { 3147.000, 2687.000 }, { 3147.000, 2670.000 }, { 3157.000, 2660.000 }, { 3157.000, 2641.000 }, { 3157.000, 2660.000 }, { 3147.000, 2670.000 }, { 3147.000, 2687.000 } } },
    { "handcart", "crsc_port_astromech", "Clinic Supply Droid", -90, { { 3372.000, 2498.000 }, { 3325.000, 2498.000 }, { 3277.000, 2546.000 }, { 3325.000, 2498.000 } } },
    { "lateBell", "crsc_port_shift_hand", "Late Shift Worker", -180, { { 3198.000, 2668.000 }, { 3198.000, 2624.000 }, { 3248.000, 2574.000 }, { 3198.000, 2624.000 } } },
    { "exchangeRun", "crsc_port_traveler", "Market Porter", 90, { { 3380.000, 2583.000 }, { 3431.000, 2583.000 }, { 3463.000, 2583.000 }, { 3463.000, 2622.000 }, { 3463.000, 2583.000 }, { 3431.000, 2583.000 } } },
    { "lanterns", "crsc_port_arrival", "Returning Resident", -135, { { 3317.000, 2612.000 }, { 3296.000, 2591.000 }, { 3281.000, 2572.000 }, { 3278.000, 2559.000 }, { 3257.000, 2544.000 }, { 3234.000, 2521.000 }, { 3257.000, 2544.000 }, { 3278.000, 2559.000 }, { 3281.000, 2572.000 }, { 3296.000, 2591.000 } } },
    { "produceRun", "crsc_port_shift_hand", "Garden Hand", -90, { { 3309.000, 2453.000 }, { 3235.000, 2453.000 }, { 3217.000, 2488.000 }, { 3235.000, 2453.000 } } },
    { "watch", "crsc_rows_retiree", "Former Millwright", -164, { { 3270.547, 2571.498 } } },
    { "remember", "crsc_port_relative", "Visitor", -112, { { 3271.982, 2570.233 } } }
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
    { "buyer0", "Can you put two aside until payday?", "stall0", "Take them. I know where you live." },
    { "buyer4", "Will the patch show?", "stall4", "Only if you stand in good light." },
    { "skip", "That disc clipped the inner moon!", "turn", "It still landed in orbit. Count it." },
    { "retired", "Still wake up at first bell?", "mate", "Every morning. Then I roll over." },
    { "tenant", "Which lift goes to Thirty?", "keeper", "The middle one. Give the door a hand." },
    { "orderly", "How is the shoulder?", "patient", "It knows when the rain is coming." },
    { "late", "Anything left?", "cook", "I saved you the end of the loaf." },
    { "next", "Is it running clear yet?", "filling", "Give it another minute." },
    { "greens", "The lamps went out again.", "collect", "I can take the little ones for soup." },
    { "apprentice", "How old is this one?", "teach", "I fitted its first set of wheels." },
    { "buyer8", "Can you let the sleeves out again?", "stall8", "Last time. There is no more cloth in the seam." },
    { "buyer2", "Did the seals hold this time?", "stall2", "All but one. That one was supper." },
    { "buyer10", "Does it still pick up the upper levels?", "stall10", "Only when the lifts stop running." },
    { "buyer12", "My little unit keeps coming back here.", "stall12", "I gave it a new wheel. It likes to show me." },
    { "buyer6", "The needle sticks at zero.", "stall6", "So did mine. Then the air came back on." },
    { "westt", "They moved another family into the rent office.", "weste", "Take them the spare kettle." },
    { "eastt", "Does the kitchen still take ration chits?", "easte", "Bring a bowl. They stopped asking." },
    { "watch", "That little lamp was his.", "remember", "I know. I change the cell every year." }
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

function CoruscantCompanyRows:tick(_,run)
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

function CoruscantCompanyRows:start()
    if not isZoneEnabled("coruscant") then return end
    local run = readData(prefix.."run")+1
    writeData(prefix.."run",run)
    writeData(prefix.."check",0)
    writeData(prefix.."reply",0)
    writeData(prefix.."due",0)
    self:tick(nil,tostring(run))
end
