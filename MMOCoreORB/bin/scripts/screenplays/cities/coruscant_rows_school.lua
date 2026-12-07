-- Founders Court Community School. The children gather around the lesson board. Every chair is available to players.
CoruscantRowsSchool = ScreenPlay:new { screenplayName = "CoruscantRowsSchool", numberOfActs = 1 }
registerScreenPlay("CoruscantRowsSchool", true)

local key = "CoruscantRowsSchool:"
local roster = {
    { "crsc_rows_retiree", 26.37, 7.48, -156, "Supply Volunteer", 1493981001 },
    { "crsc_rows_child", 25.17, 8.68, 135, "Schoolchild", 1493981001 },
    { "crsc_rows_retiree", 17.84, -10.62, -14, "Retired Teacher", 1493981002 },
    { "crsc_rows_child", 16.13, -8.93, 140, "Pupil", 1493981002 },
    { "crsc_rows_child", 17.54, -8.14, 173, "Pupil", 1493981002 },
    { "crsc_rows_child", 19.04, -8.83, -148, "Pupil", 1493981002 },
    { "crsc_rows_child", 28.59, -10.71, 170, "Young Reader", 1493981003 },
    { "crsc_port_shift_hand", 30.21, -10.51, -125, "Reading Tutor", 1493981003 },
}

function CoruscantRowsSchool:checkShift(_, run)
    if tonumber(run) ~= readData(key .. "run") or not isZoneEnabled("coruscant") then return end
    for index, post in ipairs(roster) do
        local room = post[6]
        local cell = getSceneObject(room)
        if cell and SceneObject(cell):isCellObject() and SceneObject(cell):getParentID() == 1493973103
                and SceneObject(cell):getZoneName() == "coruscant" then
            local role = post[1]
            local id = readData(key .. index)
            local p = id ~= 0 and getSceneObject(id)
            if not p or not SceneObject(p):isAiAgent() or SceneObject(p):getParentID() ~= room
                    or AiAgent(p):getCreatureTemplateName() ~= role or CreatureObject(p):isDead() then
                local x, z = post[2], post[3]
                p = spawnMobile("coruscant", role, 0, x, 0.035, z, post[4], room)
                if p then
                    AiAgent(p):addObjectFlag(AI_STATIONARY)
                    CreatureObject(p):setCustomObjectName(post[5])
                    writeData(key .. index, SceneObject(p):getObjectID())
                end
            end
        end
    end
    createEvent(60000, self.screenplayName, "checkShift", nil, run)
end

function CoruscantRowsSchool:start()
    if not isZoneEnabled("coruscant") then return end
    local run = readData(key .. "run") + 1
    writeData(key .. "run", run)
    self:checkShift(nil, tostring(run))
end
