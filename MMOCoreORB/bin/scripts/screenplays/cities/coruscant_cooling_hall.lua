CoruscantCoolingHall = ScreenPlay:new { screenplayName = "CoruscantCoolingHall", numberOfActs = 1 }
registerScreenPlay("CoruscantCoolingHall", true)

local room = 1493971229
local key = "CoruscantCoolingHall:"
local roster = {
    { "factor", 0, -9.67, 176, "Cooling Plant Supervisor" },
    { "dockhand", -34.93, 8.04, 1, "Circulation Pump Technician" },
    { "dockhand", 30.93, 16.05, 72, "Heat Exchange Technician" },
    { "traveler", -20.22, -32.26, 183, "Coolant Sampling Technician" },
    { "dockhand", 34.95, -9.01, 179, "Return Pump Technician" },
    { "astromech", -30.97, -18.9, -86, "Pump Service Droid" },
    { "astromech", 15.04, 8.58, -2, "Thermal Monitor Droid" },
    { "baggage_droid", 29.81, -32.73, 124, "Coolant Service Droid" },
    { "astromech", 7.95, -30.67, 180, "Pressure Monitor Droid" },
}

function CoruscantCoolingHall:checkShift(_, run)
    if tonumber(run) ~= readData(key .. "run") or not isZoneEnabled("coruscant") then return end
    local cell = getSceneObject(room)
    if cell and SceneObject(cell):isCellObject() and SceneObject(cell):getParentID() == 1493971232
            and SceneObject(cell):getZoneName() == "coruscant" then
        for index, post in ipairs(roster) do
            local role = "crsc_port_" .. post[1]
            local id = readData(key .. index)
            local p = id ~= 0 and getSceneObject(id)
            if not p or not SceneObject(p):isAiAgent() or SceneObject(p):getParentID() ~= room
                    or AiAgent(p):getCreatureTemplateName() ~= role or CreatureObject(p):isDead() then
                p = spawnMobile("coruscant", role, 0, post[2], 0.035, post[3], post[4], room)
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

function CoruscantCoolingHall:start()
    if not isZoneEnabled("coruscant") then return end
    local run = readData(key .. "run") + 1
    writeData(key .. "run", run)
    self:checkShift(nil, tostring(run))
end
