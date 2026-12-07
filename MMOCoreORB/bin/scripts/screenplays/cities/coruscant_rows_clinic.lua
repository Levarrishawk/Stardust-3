-- The old company clinic. Only patients use reserved seat doubles.
CoruscantRowsClinic = ScreenPlay:new { screenplayName = "CoruscantRowsClinic", numberOfActs = 1 }
registerScreenPlay("CoruscantRowsClinic", true)

local key = "CoruscantRowsClinic:"
local seated = SITTINGONCHAIR or 0x80000
local foot = 0.27774218
local roster = {
    { "crsc_port_agent", 4.81, 4.68, 0, "Intake Clerk", false, 1493977201 },
    { "crsc_rows_retiree", -5.1, 4.2, 0, "Retired Smelter", true, 1493977201 },
    { "crsc_port_dockhand", -2.83, 13.86, 180, "Injured Dockworker", true, 1493977201 },
    { "crsc_port_traveler", 5.57, 13.86, 180, "Waiting Patient", true, 1493977201 },
    { "surgical_droid_21b", 6.07, -0.89, 90, "2-1B Ward Droid", false, 1493977202 },
    { "medic", -6.09, -7.63, -90, "Ward Medic", false, 1493977202 },
    { "crsc_port_shift_hand", 5.47, -9.6, 0, "Recovering Mill Hand", true, 1493977202 },
    { "medic", 14.21, 6.61, 48, "Duty Physician", false, 1493977203 },
    { "crsc_port_arrival", 13.14, 9.56, 0, "Clinic Patient", true, 1493977203 },
    { "crsc_port_dockhand", -14.68, 9.26, 90, "Dispensary Attendant", false, 1493977204 },
}

function CoruscantRowsClinic:checkShift(_, run)
    if tonumber(run) ~= readData(key .. "run") or not isZoneEnabled("coruscant") then return end
    for index, post in ipairs(roster) do
        local room = post[7]
        local cell = getSceneObject(room)
        if cell and SceneObject(cell):isCellObject() and SceneObject(cell):getParentID() == 1493973106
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

function CoruscantRowsClinic:start()
    if not isZoneEnabled("coruscant") then return end
    local run = readData(key .. "run") + 1
    writeData(key .. "run", run)
    self:checkShift(nil, tostring(run))
end
