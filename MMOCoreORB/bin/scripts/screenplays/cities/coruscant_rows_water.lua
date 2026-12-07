-- Community Water Station. One waiting customer uses a reserved seat.
CoruscantRowsWater = ScreenPlay:new { screenplayName = "CoruscantRowsWater", numberOfActs = 1 }
registerScreenPlay("CoruscantRowsWater", true)

local key = "CoruscantRowsWater:"
local seated = SITTINGONCHAIR or 0x80000
local foot = 0.27774218
local roster = {
    { "crsc_port_agent", 7.23, 5.27, 0, "Ration Attendant", false, 1493978401 },
    { "crsc_rows_retiree", -4.97, 12.83, 180, "Waiting Resident", true, 1493978401 },
    { "crsc_port_traveler", 6.69, 8.32, 168, "Mill Worker", false, 1493978401 },
    { "crsc_port_arrival", -7.05, 5.99, 180, "Water Carrier", false, 1493978401 },
    { "crsc_port_baggage_droid", -13.41, -4.79, -90, "LE Filter Droid", false, 1493978402 },
    { "crsc_port_dockhand", 2.05, -10.54, 143, "Pump Tender", false, 1493978402 },
    { "crsc_port_astromech", 12.74, -5.26, -84, "Cistern Astromech", false, 1493978402 },
    { "crsc_port_shift_hand", 22.14, -7.87, 173, "Water Quality Technician", false, 1493978403 },
    { "crsc_port_dockhand", 23.71, -2.45, 90, "Valve Operator", false, 1493978403 },
}

function CoruscantRowsWater:checkShift(_, run)
    if tonumber(run) ~= readData(key .. "run") or not isZoneEnabled("coruscant") then return end
    for index, post in ipairs(roster) do
        local room = post[7]
        local cell = getSceneObject(room)
        if cell and SceneObject(cell):isCellObject() and SceneObject(cell):getParentID() == 1493973110
                and SceneObject(cell):getZoneName() == "coruscant" then
            local role = post[1]
            local id = readData(key .. index)
            local p = id ~= 0 and getSceneObject(id)
            if not p or not SceneObject(p):isAiAgent() or SceneObject(p):getParentID() ~= room
                    or AiAgent(p):getCreatureTemplateName() ~= role or CreatureObject(p):isDead() then
                local x, z = post[2], post[3]
                if post[6] then
                    local angle = math.rad(post[4])
                    x = x + foot * math.sin(angle)
                    z = z + foot * math.cos(angle)
                end
                p = spawnMobile("coruscant", role, 0, x, 0.035, z, post[4], room)
                if p then
                    AiAgent(p):addObjectFlag(AI_STATIONARY)
                    CreatureObject(p):setCustomObjectName(post[5])
                    if post[6] then CreatureObject(p):setState(seated) end
                    writeData(key .. index, SceneObject(p):getObjectID())
                end
            end
        end
    end
    createEvent(60000, self.screenplayName, "checkShift", nil, run)
end

function CoruscantRowsWater:start()
    if not isZoneEnabled("coruscant") then return end
    local run = readData(key .. "run") + 1
    writeData(key .. "run", run)
    self:checkShift(nil, tostring(run))
end
