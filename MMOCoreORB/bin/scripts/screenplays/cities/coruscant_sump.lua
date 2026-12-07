CoruscantSump = ScreenPlay:new { screenplayName = "CoruscantSump", numberOfActs = 1 }
registerScreenPlay("CoruscantSump", true)

local prefix = "CoruscantSump:"
local respawn = { rat = 150, crawler = 200, bat = 210, mutant = 260, cthon = 300, brute = 540, fault = 270, dumper = 300 }

-- World X, world Y, heading. The perimeter kreetles belong to CoruscantWorksVermin.
local posts = {
    -- Refuse and wrecks
    { "rat", 3702, 2746, 56 },
    { "rat", 3697, 2751, 316 },
    { "rat", 3687, 2714, 37 },
    { "rat", 3687, 2710, 329 },
    { "rat", 3693, 2659, 44 },
    { "rat", 3630, 2626, 32 },
    { "rat", 3630, 2622, 324 },
    { "rat", 3815, 2656, 187 },
    { "rat", 3684, 2532, 72 },
    { "rat", 3678, 2528, 142 },
    { "rat", 3941, 2546, 99 },
    { "rat", 3947, 2550, 29 },
    { "rat", 3835, 2423, 206 },
    { "rat", 3858, 2745, 51 },
    { "rat", 3862, 2745, 199 },
    -- Channels and intake grates
    { "crawler", 3637, 2650, 339 },
    { "crawler", 3633, 2651, 208 },
    { "crawler", 3698, 2634, 164 },
    { "crawler", 3702, 2634, 312 },
    { "crawler", 3682, 2595, 349 },
    { "crawler", 3768, 2478, 102 },
    { "crawler", 3894, 2644, 26 },
    { "crawler", 3981, 2633, 178 },
    { "crawler", 3908, 2372, 240 },
    { "crawler", 3892, 2417, 53 },
    { "crawler", 3892, 2421, 121 },
    -- Under the service racks
    { "bat", 3760, 2678, 326 },
    { "bat", 3844, 2673, 109 },
    { "bat", 3731, 2590, 277 },
    { "bat", 3701, 2532, 341 },
    { "bat", 3705, 2461, 2 },
    { "bat", 3871, 2365, 192 },
    { "bat", 3952, 2644, 12 },
    { "bat", 3938, 2537, 195 },
    -- Basin, laboratory and overflow margins
    { "mutant", 3803, 2648, 327 },
    { "mutant", 3733, 2578, 147 },
    { "mutant", 3824, 2483, 99 },
    { "mutant", 3898, 2575, 81 },
    { "mutant", 3690, 2471, 337 },
    { "mutant", 3691, 2467, 306 },
    { "mutant", 3698, 2401, 163 },
    { "mutant", 3771, 2462, 301 },
    { "mutant", 3830, 2409, 143 },
    -- Filter ruins
    { "cthon", 3905, 2690, 135 },
    -- Laboratory
    { "cthon", 3798, 2381, 283 },
    -- West outfall
    { "cthon", 3891, 2446, 149 },
    { "cthon", 3892, 2450, 254 },
    -- Central outfall
    { "cthon", 3943, 2438, 137 },
    { "cthon", 3943, 2434, 69 },
    -- East outfall
    { "cthon", 3933, 2489, 274 },
    { "cthon", 3930, 2492, 214 },
    -- Shaft approach
    { "cthon", 3945, 2681, 22 },
    -- Shaft rear
    { "cthon", 4004, 2735, 243 },
    -- Deep Service Shaft
    { "brute", 3950, 2719, 133 },
    -- Decontamination
    { "fault", 3742, 2703, 85 },
    -- Intake Screens
    { "fault", 3863, 2426, 213 },
    -- Return Pump House
    { "fault", 3945, 2589, 258 },
    -- Illegal dumping crew
    { "dumper", 3967, 2493, 160 },
    { "dumper", 3971, 2493, 308 },
    { "dumper", 3962, 2498, 60 },
}

local patrols = {
    { "picker", "scavenger", { { 3775, 2757 }, { 3766, 2756 }, { 3760, 2751 }, { 3766, 2756 } } },
    { "sorter", "picker", { { 3800, 2687 }, { 3800, 2701 }, { 3803, 2705 }, { 3800, 2701 } } },
    { "sifter", "scavenger", { { 3918, 2551 }, { 3918, 2539 }, { 3922, 2531 }, { 3918, 2539 } } },
    { "sweeper", "sweeper", { { 3785, 2665 }, { 3750, 2665 }, { 3728, 2643 }, { 3750, 2665 } } },
    { "screen", "sanitation", { { 3802, 2469 }, { 3824, 2469 }, { 3843, 2469 }, { 3843, 2447 }, { 3843, 2469 }, { 3824, 2469 } } },
    { "valve", "sweeper", { { 3869, 2512 }, { 3850, 2531 }, { 3835, 2546 }, { 3850, 2531 } } },
}

local function populate()
    local complete = true
    for _,spec in ipairs(posts) do
        local role,x,y = spec[1],spec[2],spec[3]
        local key = prefix .. x .. ":" .. y
        -- Native respawns own a successful slot, including while it is empty.
        if readData(key) == 0 then
            local p = spawnMobile("coruscant", "crsc_sump_" .. role, respawn[role], x, 0, y, spec[4], 0, true)
            if p then writeData(key, 1) else complete = false end
        end
    end
    return complete
end

local function onRoute(p, role)
    return p and SceneObject(p):isAiAgent() and SceneObject(p):getZoneName() == "coruscant"
        and SceneObject(p):getParentID() == 0 and AiAgent(p):getCreatureTemplateName() == role
        and not CreatureObject(p):isDead()
end

local function checkPatrol(spec)
    local key,role,route = prefix .. spec[1], "crsc_sump_" .. spec[2], spec[3]
    local p = getSceneObject(readData(key))
    if not onRoute(p, role) then
        p = spawnMobile("coruscant", role, 0, route[1][1], 0, route[1][2], 0, 0)
        if not p then return end
        writeData(key, SceneObject(p):getObjectID())
    end
    local ai = AiAgent(p)
    if ai:getPatrolPointsSize() > 0 then return p end
    local x,y = SceneObject(p):getPositionX(),SceneObject(p):getPositionY()
    local near,best = 1,math.huge
    for i,q in ipairs(route) do
        local d = (x-q[1])^2 + (y-q[2])^2
        if d < best then near,best = i,d end
    end
    ai:removeObjectFlag(AI_STATIONARY)
    ai:clearCurrentPath()
    ai:setMovementState(AI_PATROLLING)
    for j = (best < 2 and 1 or 0), #route do
        local q = route[1+(near-1+j)%#route]
        local dx,dy = q[1]-x,q[2]-y
        local steps = math.ceil(math.sqrt(dx*dx+dy*dy)/24)
        for k = 1,steps do
            ai:addPatrolPoint(x+dx*k/steps,0,y+dy*k/steps,nil)
        end
        x,y = q[1],q[2]
    end
    ai:executeBehavior()
    return p
end

local warnings = {
    picker = "Keep your boots off the grates. They can hear every step.",
    sorter = "Water's rising again. Leave the copper.",
    sifter = "Three crews went down that shaft. I only heard the lift come back.",
}

function CoruscantSump:tick(_, run)
    if not isZoneEnabled("coruscant") or tonumber(run) ~= readData(prefix.."run") then return end
    local now = os.time()
    if readData(prefix.."retry") > 0 and now >= readData(prefix.."retry") then
        writeData(prefix.."retry", populate() and 0 or now+60)
    end
    local due = readData(prefix.."voice")
    for _,spec in ipairs(patrols) do
        local p = checkPatrol(spec)
        local line = warnings[spec[1]]
        if p and line and now >= due then
            for _,visitor in ipairs(SceneObject(p):getPlayersInRange(12) or {}) do
                if visitor and SceneObject(visitor):getParentID() == 0 and SceneObject(p):getDistanceTo3d(visitor) <= 12 then
                    spatialChat(p, line)
                    due = now + math.random(145,230)
                    writeData(prefix.."voice", due)
                    break
                end
            end
        end
    end
    createEvent(6000, self.screenplayName, "tick", nil, run)
end

function CoruscantSump:start()
    if not isZoneEnabled("coruscant") then return end
    local run = readData(prefix.."run") + 1
    writeData(prefix.."run", run)
    writeData(prefix.."retry", populate() and 0 or os.time()+60)
    self:tick(nil,tostring(run))
end
