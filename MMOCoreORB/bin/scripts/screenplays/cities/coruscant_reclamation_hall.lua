CoruscantReclamationHall = ScreenPlay:new { screenplayName = "CoruscantReclamationHall", numberOfActs = 1 }
registerScreenPlay("CoruscantReclamationHall", true)

local room = 1493971228
local key = "CoruscantReclamationHall:"
local roster = {
    { "factor", 23.5, 18.07, 179, "Reclamation Shift Supervisor" },
    { "dockhand", -49.59, 5.89, 93, "Metals Sorter" },
    { "dockhand", -18.32, 4.44, -97, "Polymer Sorter" },
    { "traveler", 1.68, -2.24, -85, "Component Sorter" },
    { "dockhand", -33.63, -33.27, 180, "Baler Operator" },
    { "baggage_droid", -37.88, -2.56, -90, "Reclamation Droid" },
    { "astromech", -14.08, 17.7, 175, "Salvage Grader" },
    { "baggage_droid", -11.97, -25.53, 145, "Reclamation Droid" },
    { "astromech", 23, 4.97, 180, "Process Monitor" },
    { "baggage_droid", 35.02, 13.44, 98, "Transfer Droid" },
}

function CoruscantReclamationHall:checkShift(_, run)
    if tonumber(run) ~= readData(key .. "run") or not isZoneEnabled("coruscant") then return end
    local cell = getSceneObject(room)
    if cell and SceneObject(cell):isCellObject() and SceneObject(cell):getParentID() == 1493971231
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

function CoruscantReclamationHall:start()
    if not isZoneEnabled("coruscant") then return end
    local run = readData(key .. "run") + 1
    writeData(key .. "run", run)
    self:checkShift(nil, tostring(run))
end
