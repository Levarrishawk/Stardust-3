CoruscantDroidWorkshop = ScreenPlay:new { screenplayName = "CoruscantDroidWorkshop", numberOfActs = 1 }
registerScreenPlay("CoruscantDroidWorkshop", true)

local room = 1493971226
local key = "CoruscantDroidWorkshop:"
local roster = {
    { "factor", 25.52, 7.61, 0, "Parts Clerk" },
    { "baggage_droid", 30.61, 4.88, -80, "Inventory Droid" },
    { "dockhand", -37, -4.02, 180, "Intake Mechanic" },
    { "astromech", -34.48, -3.59, -156, "Intake Scanner" },
    { "dockhand", -41.77, -23.41, 195, "Droid Rebuilder" },
    { "lifter", -15, -5, 0, "CLL-8 Under Overhaul" },
    { "dockhand", -12.23, -4.31, -103, "Hydraulics Mechanic" },
    { "baggage_droid", -17.68, -4.59, 98, "Servo Service Droid" },
    { "traveler", -9.76, -23.59, 180, "Actuator Technician" },
    { "dockhand", 6.81, -3.55, 173, "Calibration Mechanic" },
    { "astromech", 12.33, -23.67, 180, "Bench Test Droid" },
    { "dockhand", 29.98, -30.46, 180, "Power Systems Technician" },
}

function CoruscantDroidWorkshop:checkShift(_, run)
    if tonumber(run) ~= readData(key .. "run") or not isZoneEnabled("coruscant") then return end
    local cell = getSceneObject(room)
    if cell and SceneObject(cell):isCellObject() and SceneObject(cell):getParentID() == 1493971233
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

function CoruscantDroidWorkshop:start()
    if not isZoneEnabled("coruscant") then return end
    local run = readData(key .. "run") + 1
    writeData(key .. "run", run)
    self:checkShift(nil, tostring(run))
end
