CoruscantMessHall = ScreenPlay:new { screenplayName = "CoruscantMessHall", numberOfActs = 1 }
registerScreenPlay("CoruscantMessHall", true)

local room = 1493971224
local key = "CoruscantMessHall:"
local seated = SITTINGONCHAIR or 0x80000
-- The six occupied chairs use the same native appearance as player seats.
-- Add its local "foot" offset along each seat's forward axis for late arrivals.
local foot = 0.27774218
local roster = {
    { "dockhand", -6.4, -6.88, 0, "Caf Attendant" },
    { "agent", 0, -6.88, 0, "Mess Steward" },
    { "baggage_droid", 6.4, -6.88, 0, "Galley Droid" },
    { "dockhand", -16.13, 2.17, 0, "Crane Operator", true },
    { "traveler", -16.13, 4.89, 180, "Droid Mechanic", true },
    { "arrival", 7.29, 11.64, 0, "Scrap Sorter", true },
    { "dockhand", 7.29, 14.36, 180, "Shift Technician", true },
    { "courier", 22.2, -7.32, 0, "Parts Courier", true },
    { "dockhand", 22.2, -5.2, 180, "Pump Operator", true },
}

function CoruscantMessHall:checkShift(_, run)
    if tonumber(run) ~= readData(key .. "run") or not isZoneEnabled("coruscant") then return end
    local cell = getSceneObject(room)
    if cell and SceneObject(cell):isCellObject() and SceneObject(cell):getParentID() == 1493971223
            and SceneObject(cell):getZoneName() == "coruscant" then
        for index, post in ipairs(roster) do
            local role = "crsc_port_" .. post[1]
            local id = readData(key .. index)
            local p = id ~= 0 and getSceneObject(id)
            if not p or not SceneObject(p):isAiAgent() or SceneObject(p):getParentID() ~= room
                    or AiAgent(p):getCreatureTemplateName() ~= role or CreatureObject(p):isDead() then
                local z = post[3]
                if post[6] then z = z + (post[4] == 0 and foot or -foot) end
                p = spawnMobile("coruscant", role, 0, post[2], 0.035, z, post[4], room)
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

function CoruscantMessHall:start()
    if not isZoneEnabled("coruscant") then return end
    local run = readData(key .. "run") + 1
    writeData(key .. "run", run)
    self:checkShift(nil, tostring(run))
end
