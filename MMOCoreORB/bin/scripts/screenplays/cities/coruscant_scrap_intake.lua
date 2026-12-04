CoruscantScrapIntake = ScreenPlay:new { screenplayName = "CoruscantScrapIntake", numberOfActs = 1 }
registerScreenPlay("CoruscantScrapIntake", true)

local room = 1493971238
local key = "CoruscantScrapIntake:"
local roster = {
    { "dockhand", -22.65, 7, -90, "Scrap Inspector", 0.035 },
    { "astromech", -17.35, 7, 90, "Sorting Droid", 0.035 },
    { "traveler", 17.35, 7, -90, "Metals Grader", 0.035 },
    { "dockhand", 22.65, 7, 90, "Intake Operator", 0.035 },
    { "baggage_droid", -28, 19.83, 0, "Equipment Service Droid", 0.035 },
    { "dockhand", 28, 19.83, 0, "Maintenance Technician", 0.035 },
    { "factor", -6.55, -22.5, 12, "Scrap Intake Supervisor", 2.585 },
    { "astromech", 23, -23.4, 90, "Feeder Monitor Droid", 2.585 },
    { "lifter", 20, -2.1, -15, "CLL-8 Scrap Lifter", 0.035 },
    { "baggage_droid", -20, -7, 68, "Sorting Droid", 0.035 },
}

function CoruscantScrapIntake:checkShift(_, run)
    if tonumber(run) ~= readData(key .. "run") or not isZoneEnabled("coruscant") then return end
    local cell = getSceneObject(room)
    if cell and SceneObject(cell):isCellObject() and SceneObject(cell):getParentID() == 1493971221
            and SceneObject(cell):getZoneName() == "coruscant" then
        for index, post in ipairs(roster) do
            local role = "crsc_port_" .. post[1]
            local id = readData(key .. index)
            local p = id ~= 0 and getSceneObject(id)
            if not p or not SceneObject(p):isAiAgent() or SceneObject(p):getParentID() ~= room
                    or AiAgent(p):getCreatureTemplateName() ~= role or CreatureObject(p):isDead() then
                p = spawnMobile("coruscant", role, 0, post[2], post[6], post[3], post[4], room)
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

function CoruscantScrapIntake:start()
    if not isZoneEnabled("coruscant") then return end
    local run = readData(key .. "run") + 1
    writeData(key .. "run", run)
    self:checkShift(nil, tostring(run))
end
