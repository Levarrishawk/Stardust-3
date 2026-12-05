CoruscantFoundryShift = ScreenPlay:new { screenplayName = "CoruscantFoundryShift", numberOfActs = 1 }
registerScreenPlay("CoruscantFoundryShift", true)

-- Outdoor crew only. Each haul is a straight, dedicated stretch of aisle.
-- key, port role, x, y, heading, name, optional second stop x, y, initial hold
local posts = {
    { "northHaul", "lifter", 3111, 3145, 180, "CLL-8 Load Lifter", 3111, 3106, 11 },
    { "southHaul", "lifter", 3111, 3055, 0, "CLL-8 Load Lifter", 3111, 3094, 18 },
    { "apronHaul", "lifter", 3084, 3072, 0, "CLL-8 Load Lifter", 3084, 3129, 26 },
    { "weighmaster", "factor", 3144, 3119, 137, "Weighmaster" },
    { "clerk", "dockhand", 3145.4, 3117.6, -44, "Freight Clerk" },
    { "spotter", "dockhand", 3117, 3102, -90, "Gantry Spotter" },
    { "bins", "baggage_droid", 3153, 3082, -27, "Freight Droid" },
    { "sorter", "dockhand", 3120, 3027, -170, "Press Operator" },
    { "scrap", "astromech", 3100, 3027, 90, "Reclamation Droid", 3116, 3027, 18 },
    { "scale", "dockhand", 3155, 3024, 229, "Intake Technician" },
    { "tech", "dockhand", 3413, 3154, -133, "Cooling Plant Technician" },
    { "valves", "astromech", 3363, 3088, 0, "Maintenance Droid", 3363, 3110, 22 },
    { "kiln", "dockhand", 3381, 3178, 8, "Furnace Tender" },
    { "cast", "dockhand", 3402, 3178, 15, "Casting Operator" },
    { "intake", "baggage_droid", 3269, 3239, -23, "Intake Droid" },
    { "outOfService", "lifter", 3246, 2996, 0, "CLL-8 Awaiting Service" },
    { "mechanic", "dockhand", 3249, 2996, -90, "Load Lifter Mechanic" },
    { "bench", "baggage_droid", 3264, 2990, 180, "Repair Droid" },
    { "testStand", "lifter", 3290, 2998, 180, "CLL-8 Load Lifter" },
    { "testTech", "dockhand", 3290, 2994, 0, "Diagnostics Technician" },
    { "foreman", "factor", 3280, 3129, 126, "Shift Foreman" },
    { "relief", "dockhand", 3281.6, 3128, -58, "Relief Operator" },
    { "dispatch", "dockhand", 3232, 3178, 40, "Timekeeper" },
    { "break", "dockhand", 3204, 3152, 121, "Mill Worker" },
    { "mate", "traveler", 3205.6, 3151, -58, "Mill Worker" },
    { "runner", "astromech", 3264, 3066, 180, "Parts Runner", 3264, 3044, 14 },
    { "toolAgent", "factor", 3187, 3086.4, 0, "Secondhand Tools Dealer" },
    { "coatAgent", "agent", 3197, 3086.4, 0, "Workwear Outfitter" },
    { "partsBuyer", "traveler", 3187.6, 3089.7, -170, "Salvage Mechanic" },
    { "coatBuyer", "dockhand", 3196.65, 3089.8, 165, "Furnace Apprentice" },
    { "shiftThree", "arrival", 3201.5, 3090.42, 77, "Third Shift Sorter" },
    { "doubleShift", "dockhand", 3203.43, 3090.64, -98, "Mill Hand" },
    { "reliefCrew", "courier", 3212.85, 3091.61, 90, "Relief Driver" },
    { "breakCrew", "traveler", 3214.54, 3091.61, -90, "Cooling Technician" },
    { "quenchHaul", "lifter", 3426, 3012, 0, "CLL-8 Billet Handler", 3426, 3048, 9 },
    { "tongs", "dockhand", 3411.9, 3036, 90, "Quench Operator" },
    { "coolantReturn", "astromech", 3439, 3040, 180, "Coolant Service Droid", 3439, 3014, 14 },
    { "bargeHaul", "lifter", 3100, 2913, 90, "CLL-8 Waste Handler", 3181, 2913, 28 },
    { "waste", "baggage_droid", 3112, 2902, 180, "Municipal Transfer Droid" },
    { "wasteOps", "dockhand", 3169, 2904, 180, "Hoist Operator" },
    { "gridDown", "dockhand", 3464, 3320.8, 159, "Line Technician" },
    { "gridCheck", "astromech", 3466.7, 3321, 205, "Fault Tracer" },
    { "gridOps", "dockhand", 3468.4, 3321.75, -110, "Substation Mechanic" },
    { "returnFreight", "lifter", 3472, 3106, 0, "CLL-8 Freight Hauler", 3472, 3219, 16 }
}
local prefix = "CoruscantFoundryShift:"

local function worker(post, now)
    local key = prefix .. post[1]
    local id = readData(key)
    local p = id ~= 0 and getSceneObject(id)
    local template = "crsc_port_" .. post[2]
    if p and SceneObject(p):isAiAgent() and SceneObject(p):getZoneName() == "coruscant"
        and SceneObject(p):getParentID() == 0 and AiAgent(p):getCreatureTemplateName() == template
        and not CreatureObject(p):isDead() then
        return p
    end
    p = spawnMobile("coruscant", template, 0, post[3], 0, post[4], post[5], 0)
    if not p then return end
    AiAgent(p):addObjectFlag(AI_STATIONARY)
    CreatureObject(p):setCustomObjectName(post[6])
    writeData(key, SceneObject(p):getObjectID())
    if post[7] then
        writeData(key .. ":return", 0)
        writeData(key .. ":due", now + post[9])
    end
    return p
end

local function haul(p, post, now)
    local key = prefix .. post[1]
    if now < readData(key .. ":due") then return end
    local back = readData(key .. ":return") == 1
    local x, y = back and post[3] or post[7], back and post[4] or post[8]
    local dx, dy = SceneObject(p):getPositionX() - x, SceneObject(p):getPositionY() - y
    if dx*dx + dy*dy < 1.44 then
        writeData(key .. ":return", back and 0 or 1)
        writeData(key .. ":due", now + math.random(11, 24))
        return
    end
    local ai = AiAgent(p)
    ai:removeObjectFlag(AI_STATIONARY)
    ai:clearPatrolPoints()
    ai:clearCurrentPath()
    ai:setMovementState(AI_PATROLLING)
    ai:setNextPosition(x, 0, y, 0)
    ai:executeBehavior()
    writeData(key .. ":due", now + math.ceil(math.sqrt(dx*dx + dy*dy) / 1.6) + 4)
end

-- Short exchanges only when a player is in earshot. Reuse the haul clock.
local conversations = {
    { "shiftThree", "They put me down for half a shift.", "doubleShift", "You worked two.", "I know. I was there for both." },
    { "partsBuyer", "This one still has my initials on it.", "toolAgent", "Then you know it works." },
    { "coatBuyer", "Got a pair with both sleeves?", "coatAgent", "Those are on the other rack." },
    { "reliefCrew", "How long has that caf been sitting there?", "breakCrew", "Which shift are you on?" },
    { "gridDown", "Leave the LiMerge feed disconnected.", "gridOps", "Still nobody signing for it?" }
}
local function chatter(now)
    if now < readData(prefix .. "voicesDue") then return end
    local index = readData(prefix .. "voices")
    local part = readData(prefix .. "beat")
    for i = 1, #conversations do
        local n = part > 0 and index or (index+i-1) % #conversations + 1
        local line = conversations[n]
        local a = getSceneObject(readData(prefix .. line[1]))
        local b = getSceneObject(readData(prefix .. line[3]))
        if a and b and SceneObject(a):isAiAgent() and SceneObject(b):isAiAgent()
            and SceneObject(a):getZoneName() == "coruscant" and SceneObject(b):getZoneName() == "coruscant"
            and SceneObject(a):getParentID() == 0 and SceneObject(b):getParentID() == 0
            and not CreatureObject(a):isDead() and not CreatureObject(b):isDead()
            and SceneObject(a):getDistanceTo3d(b) < 6 then
            local speaker = part == 1 and b or a
            for _, player in ipairs(SceneObject(speaker):getPlayersInRange(22) or {}) do
                if SceneObject(player):getParentID() == 0 and SceneObject(speaker):getDistanceTo3d(player) <= 22 then
                    if part == 0 then CreatureObject(a):doAnimation("check_wrist_device") end
                    spatialChat(speaker, line[part == 0 and 2 or (part == 1 and 4 or 5)])
                    writeData(prefix .. "voices", n)
                    local more = part == 0 or (part == 1 and line[5] ~= nil)
                    writeData(prefix .. "beat", more and part+1 or 0)
                    writeData(prefix .. "voicesDue", now + (more and 5 or math.random(100,165)))
                    return
                end
            end
        end
        if part > 0 then break end
    end
    writeData(prefix .. "beat", 0)
    writeData(prefix .. "voicesDue", now + 24)
end

function CoruscantFoundryShift:tick(_, run)
    if not isZoneEnabled("coruscant") or tonumber(run) ~= readData(prefix .. "run") then return end
    local now = os.time()
    local refresh = now >= readData(prefix .. "roster")
    for _, post in ipairs(posts) do
        if post[7] or refresh then
            local p = worker(post, now)
            if p and post[7] then haul(p, post, now) end
        end
    end
    if refresh then writeData(prefix .. "roster", now + 60) end
    chatter(now)
    createEvent(6000, self.screenplayName, "tick", nil, run)
end

function CoruscantFoundryShift:start()
    if not isZoneEnabled("coruscant") then return end
    local run = readData(prefix .. "run") + 1
    writeData(prefix .. "run", run)
    writeData(prefix .. "roster", 0)
    writeData(prefix .. "beat", 0)
    self:tick(nil, tostring(run))
end
