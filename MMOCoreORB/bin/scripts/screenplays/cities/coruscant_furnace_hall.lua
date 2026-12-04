CoruscantFurnaceHall = ScreenPlay:new { screenplayName = "CoruscantFurnaceHall", numberOfActs = 1 }
registerScreenPlay("CoruscantFurnaceHall", true)

local room = 1493971239
local key = "CoruscantFurnaceHall:"
local roster = {
    { "dockhand", -29.2, 11, -90, "Casting Operator", 0.035 },
    { "dockhand", -50.6, -9, 90, "Furnace Tender", 0.035 },
    { "dockhand", -11.8, 11, 90, "Casting Operator", 0.035 },
    { "baggage_droid", 9.6, -9, -90, "Tap Service Droid", 0.035 },
    { "dockhand", 34.8, 11, -90, "Casting Operator", 0.035 },
    { "dockhand", 13.4, -9, 90, "Furnace Tender", 0.035 },
    { "baggage_droid", -43.5, 20.03, 0, "Equipment Service Droid", 0.035 },
    { "dockhand", 43.5, 20.03, 0, "Maintenance Technician", 0.035 },
    { "factor", -1, -49, 5, "Melt Supervisor", 5.835 },
    { "dockhand", 26, -53, 153, "Gantry Controller", 5.835 },
    { "lifter", -51, 3, 75, "CLL-8 Ladle Service Droid", 0.035 },
    { "lifter", 49, -21, -33, "CLL-8 Foundry Lifter", 0.035 },
    { "astromech", 16, -33, 126, "Thermal Survey Droid", 0.035 },
}

function CoruscantFurnaceHall:checkShift(_, run)
    if tonumber(run) ~= readData(key .. "run") or not isZoneEnabled("coruscant") then return end
    local cell = getSceneObject(room)
    if cell and SceneObject(cell):isCellObject() and SceneObject(cell):getParentID() == 1493971220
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

function CoruscantFurnaceHall:start()
    if not isZoneEnabled("coruscant") then return end
    local run = readData(key .. "run") + 1
    writeData(key .. "run", run)
    self:checkShift(nil, tostring(run))
end
