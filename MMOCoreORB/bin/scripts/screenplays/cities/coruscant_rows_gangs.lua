-- Company Rows, The Works. The feud spills across both approaches to the memorial.
CoruscantRowsGangs = ScreenPlay:new { screenplayName = "CoruscantRowsGangs", numberOfActs = 1 }
registerScreenPlay("CoruscantRowsGangs", true)

local key = "CoruscantRowsGangs:"
-- Role, world X, world Y, heading, optional overheard line. Tally Men collect a cut of everything going to market.
local camps = {
    -- Exchange Gate and Guild Arcade
    {"collector", 3436, 2463, 65, "Stall fees went up. Tell the baker he can pay in loaves."},
    {"fence", 3440, 2465, -112}, {"lookout", 3434, 2469, -40},
    {"collector", 3275, 2734, 115, "Put the lift repairs on the bill again. Nobody checks."},
    {"fence", 3279, 2732, -62}, {"lookout", 3283, 2736, 136},
    -- Span Rats picking over Old Customs and the Winter Baths
    {"picker", 3366, 2372, 120}, {"picker", 3370, 2370, -60}, {"scrapper", 3374, 2375, 20},
    {"picker", 3195, 2366, 46}, {"scrapper", 3199, 2370, -134}, {"picker", 3203, 2367, 100},
    -- Hostile toll crew on opposite sides of the main walk north of the memorial.
    {"raider", 3308, 2597, -45}, {"enforcer", 3299, 2606, 135},
    -- Cinder Dogs hold the Sanatorium, Crooked House and Pearl Hotel
    {"raider", 3086, 2526, 105}, {"enforcer", 3092, 2530, 12}, {"raider", 3096, 2524, 145},
    {"enforcer", 3117, 2398, -50}, {"raider", 3121, 2391, 173}, {"raider", 3126, 2396, 75},
    {"raider", 3066, 2641, 162}, {"raider", 3070, 2648, 5}, {"enforcer", 3075, 2643, 92},
}

-- The Rats and Dogs dispute both viaducts and the way to market. Each row is one opposing pair.
local claims = {
    {
        id = "south", challenge = "We spent all night pulling that feeder cable.",
        reply = "Then you saved us a shift.",
        rivals = {
            {{"scrapper", 3278, 2373, 90}, {"jumper", 3288, 2373, -90}},
            {{"picker", 3277, 2377, 90}, {"jumper", 3289, 2377, -90}},
        },
    },
    {
        id = "east", challenge = "My family lived under this span before the roof came down.",
        reply = "Your family's behind on rent.",
        rivals = {
            {{"scrapper", 3073, 2447, 0}, {"jumper", 3073, 2457, 180}},
            {{"picker", 3077, 2446, 0}, {"jumper", 3077, 2458, 180}},
        },
    },
    {
        id = "walk", challenge = "You took my brother's cart. I know that bent wheel.",
        reply = "He still owes us for the road.",
        rivals = {
            {{"scrapper", 3387, 2678, -45}, {"jumper", 3379, 2686, 135}},
            {{"picker", 3383, 2674, -45}, {"jumper", 3375, 2682, 135}},
        },
    },
    {
        id = "tower", challenge = "Those filters are for the flats. Let the cart through.",
        reply = "One crate stays here.",
        rivals = {
            {{"picker", 3202, 2493, -45}, {"jumper", 3194, 2501, 135}},
            {{"scrapper", 3198, 2489, -45}, {"jumper", 3190, 2497, 135}},
        },
    },
}

local function post(slot, spec, now)
    local role = "crsc_rows_" .. spec[1]
    local id = readData(slot)
    if id ~= 0 then
        local p = getSceneObject(id)
        if p and SceneObject(p):isAiAgent() and AiAgent(p):getCreatureTemplateName() == role
                and not CreatureObject(p):isDead() then
            return p
        end
        writeData(slot, 0)
        writeData(slot .. ":due", now + 180)
        return
    end
    if now < readData(slot .. ":due") then return end
    -- We own the respawn timer. Never replace a live NPC that followed a player away.
    local p = spawnMobile("coruscant", role, 0, spec[2], 0, spec[3], spec[4], 0)
    if p then writeData(slot, SceneObject(p):getObjectID()) end
    return p
end

local function ready(p, spec)
    if not p then return false end
    local obj, mob = SceneObject(p), CreatureObject(p)
    return obj:getZoneName() == "coruscant" and obj:getParentID() == 0
        and not mob:isInCombat() and not mob:isIncapacitated()
        and (obj:getPositionX() - spec[2])^2 + (obj:getPositionY() - spec[3])^2 <= 64
end

local function witnessed(p, range)
    local obj = SceneObject(p)
    for _, visitor in ipairs(obj:getPlayersInRange(range) or {}) do
        if SceneObject(visitor):getParentID() == 0 and obj:getDistanceTo3d(visitor) <= range then return true end
    end
    return false
end

local function contest(site, now)
    local prefix = key .. site.id .. ":"
    local due = readData(prefix .. "next")
    local pairsReady = {}
    for i, pair in ipairs(site.rivals) do
        local a = post(prefix .. "rat" .. i, pair[1], now)
        local b = post(prefix .. "dog" .. i, pair[2], now)
        if now >= due and ready(a, pair[1]) and ready(b, pair[2])
                and witnessed(a, 35) and CreatureObject(a):isAttackableBy(b) and CreatureObject(b):isAttackableBy(a)
                and AiAgent(a):checkLineOfSight(b) then
            table.insert(pairsReady, {a, b})
        end
    end
    if now < due then return end

    -- Recheck eligibility after the challenge. Leave any player-initiated fights alone.
    local warned = prefix .. "warned"
    if #pairsReady == 0 then
        if readData(warned) ~= 0 then
            writeData(warned, 0)
            writeData(prefix .. "next", now + 30)
        end
        return
    end
    if readData(warned) == 0 then
        spatialChat(pairsReady[1][1], site.challenge)
        writeData(warned, 1)
        writeData(prefix .. "next", now + 5)
        return
    end

    spatialChat(pairsReady[1][2], site.reply)
    writeData(warned, 0)
    writeData(prefix .. "next", now + 120)
    for _, pair in ipairs(pairsReady) do
        local a, b = AiAgent(pair[1]), AiAgent(pair[2])
        a:setDefender(pair[2])
        b:setDefender(pair[1])
        a:executeBehavior()
        b:executeBehavior()
    end
end

function CoruscantRowsGangs:tick(_, run)
    if not isZoneEnabled("coruscant") or tonumber(run) ~= readData(key .. "run") then return end
    local now = os.time()
    if now >= readData(key .. "refresh") then
        for i, spec in ipairs(camps) do
            local slot = key .. "camp" .. i
            local p = post(slot, spec, now)
            if spec[5] and now >= readData(slot .. ":voice") and ready(p, spec) and witnessed(p, 16) then
                spatialChat(p, spec[5])
                writeData(slot .. ":voice", now + 240)
            end
        end
        writeData(key .. "refresh", now + 30)
    end
    for _, site in ipairs(claims) do contest(site, now) end
    createEvent(5000, self.screenplayName, "tick", nil, run)
end

function CoruscantRowsGangs:start()
    if not isZoneEnabled("coruscant") then return end
    local run = readData(key .. "run") + 1
    writeData(key .. "run", run)
    writeData(key .. "refresh", 0)
    self:tick(nil, tostring(run))
end
