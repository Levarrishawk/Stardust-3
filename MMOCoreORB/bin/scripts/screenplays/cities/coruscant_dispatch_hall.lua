CoruscantDispatchHall = ScreenPlay:new { screenplayName = "CoruscantDispatchHall", numberOfActs = 1 }
registerScreenPlay("CoruscantDispatchHall", true)

local room = 1493971225
local key = "CoruscantDispatchHall:"
local seated = SITTINGONCHAIR or 0x80000
-- The six occupied chairs use the same native appearance as player seats.
-- Add its local "foot" offset along each seat's forward axis for late arrivals.
local foot = 0.27774218
local roster = {
    { "agent", 6, -6.71, 0, "Roster Clerk" },
    { "factor", 0, -6.71, 0, "Shift Dispatcher" },
    { "interpreter", -6, -6.71, 0, "Release Clerk" },
    { "dockhand", -11.1, 5.9, 180, "Freight Handler", true },
    { "traveler", -6.3, 9.4, 180, "Scrap Sorter", true },
    { "arrival", 7.9, 5.9, 180, "Pump Technician", true },
    { "dockhand", 9.5, 5.9, 180, "Casting Assistant", true },
    { "courier", 22.45, 4.8, 180, "Dispatch Runner", true },
    { "dockhand", 27.55, 4.8, 180, "Apprentice Fitter", true },
    { "factor", 25, -2.37, 0, "Shift Supervisor" },
    { "dockhand", 6, -3.97, 180, "Mill Hand" },
    { "traveler", 6.14, -2.26, 184, "Relief Rigger" },
    { "astromech", -21.46, -5.66, -145, "Dispatch Astromech" },
    { "agent", -26.91, -10.47, 180, "Plant Controller" },
}

function CoruscantDispatchHall:checkShift(_, run)
    if tonumber(run) ~= readData(key .. "run") or not isZoneEnabled("coruscant") then return end
    local cell = getSceneObject(room)
    if cell and SceneObject(cell):isCellObject() and SceneObject(cell):getParentID() == 1493971222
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

function CoruscantDispatchHall:start()
    if not isZoneEnabled("coruscant") then return end
    local run = readData(key .. "run") + 1
    writeData(key .. "run", run)
    self:checkShift(nil, tostring(run))
end
