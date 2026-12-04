CoruscantFreightHall = ScreenPlay:new { screenplayName = "CoruscantFreightHall", numberOfActs = 1 }
registerScreenPlay("CoruscantFreightHall", true)

local room = 1493971227
local key = "CoruscantFreightHall:"
local roster = {
    { "factor", 27, 1.96, 0, "Manifest Clerk" },
    { "dockhand", 37.88, -4.47, 180, "Cargo Inspector" },
    { "traveler", 46.25, 3.14, -109, "Freight Inspector" },
    { "baggage_droid", 41.98, 1.18, 62, "Freight Scanning Droid" },
    { "baggage_droid", 48.62, -4.66, -162, "Bonded Freight Droid" },
}

function CoruscantFreightHall:checkShift(_, run)
    if tonumber(run) ~= readData(key .. "run") or not isZoneEnabled("coruscant") then return end
    local cell = getSceneObject(room)
    if cell and SceneObject(cell):isCellObject() and SceneObject(cell):getParentID() == 1493971230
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

function CoruscantFreightHall:start()
    if not isZoneEnabled("coruscant") then return end
    local run = readData(key .. "run") + 1
    writeData(key .. "run", run)
    self:checkShift(nil, tostring(run))
end
