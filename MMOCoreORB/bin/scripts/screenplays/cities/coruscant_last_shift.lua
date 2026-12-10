-- Company Rows. Only the three static seat doubles are reserved for regulars.
CoruscantLastShift = ScreenPlay:new { screenplayName = "CoruscantLastShift", numberOfActs = 1 }
registerScreenPlay("CoruscantLastShift", true)

local room = 1493977000
local key = "CoruscantLastShift:"
local seated = SITTINGONCHAIR or 0x80000
local foot = 0.27774218
local roster = {
    { "bar", 8.38, 6.61, -90, "Last Shift Barkeep", false },
    { "mill", 5.69, 6.65, 90, "Off-shift Mill Hand", true },
    { "fitter", -4.44, 2.99, 0, "Conduit Fitter", true },
    { "night", 4.44, 13.75, 180, "Night Shift Regular", true },
    { "relief", 3.08, 12.39, 83, "Caf Server", false },
}

function CoruscantLastShift:checkShift(_, run)
    if tonumber(run) ~= readData(key .. "run") or not isZoneEnabled("coruscant") then return end
    local cell = getSceneObject(room)
    if cell and SceneObject(cell):isCellObject() and SceneObject(cell):getParentID() == 1493973107
            and SceneObject(cell):getZoneName() == "coruscant" then
        if RebelCups then RebelCups:clearTable() end
        for index, post in ipairs(roster) do
            local role = "crsc_rael_cups_" .. post[1]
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

function CoruscantLastShift:start()
    if not isZoneEnabled("coruscant") then return end
    local run = readData(key .. "run") + 1
    writeData(key .. "run", run)
    self:checkShift(nil, tostring(run))
end
