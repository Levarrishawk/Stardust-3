-- Cooperative Droid Repair. One waiting customer uses a reserved seat.
CoruscantRowsRepair = ScreenPlay:new { screenplayName = "CoruscantRowsRepair", numberOfActs = 1 }
registerScreenPlay("CoruscantRowsRepair", true)

local key = "CoruscantRowsRepair:"
local seated = SITTINGONCHAIR or 0x80000
local foot = 0.27774218
local roster = {
    { "crsc_port_dockhand", 6.23, 9.63, 0, "Cooperative Clerk", false, 1493977801 },
    { "crsc_port_traveler", -6.48, 17.21, 180, "Waiting Customer", true, 1493977801 },
    { "crsc_port_arrival", 5.83, 12.88, 170, "Moisture Pump Operator", false, 1493977801 },
    { "crsc_port_shift_hand", 5.09, -1.21, 119, "Droidwright", false, 1493977802 },
    { "crsc_port_baggage_droid", 7.72, -1.38, -120, "LE Service Droid", false, 1493977802 },
    { "crsc_port_dockhand", -6.13, -9.94, 170, "Bench Mechanic", false, 1493977802 },
    { "crsc_port_astromech", -5.31, -2.72, -62, "Diagnostic Astromech", false, 1493977802 },
    { "crsc_rows_retiree", -21.78, -2.01, 90, "Parts Keeper", false, 1493977803 },
    { "crsc_port_courier", -18.59, -2.26, -82, "Parts Customer", false, 1493977803 },
}

function CoruscantRowsRepair:checkShift(_, run)
    if tonumber(run) ~= readData(key .. "run") or not isZoneEnabled("coruscant") then return end
    for index, post in ipairs(roster) do
        local room = post[7]
        local cell = getSceneObject(room)
        if cell and SceneObject(cell):isCellObject() and SceneObject(cell):getParentID() == 1493973108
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

function CoruscantRowsRepair:start()
    if not isZoneEnabled("coruscant") then return end
    local run = readData(key .. "run") + 1
    writeData(key .. "run", run)
    self:checkShift(nil, tostring(run))
end
