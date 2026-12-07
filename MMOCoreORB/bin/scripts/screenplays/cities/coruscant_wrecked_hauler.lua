-- Wrecked Freight Hauler. Salvage crew aboard hull 71. Keep the outdoor patrols independent.
CoruscantWreckedHauler = ScreenPlay:new { screenplayName = "CoruscantWreckedHauler", numberOfActs = 1 }
registerScreenPlay("CoruscantWreckedHauler", true)

local building = 1493973001
local key = "CoruscantWreckedHauler:"
-- Cell, crew template, display name, local X and Y, heading.
local roster = {
    { 1493976001, "crsc_port_dockhand", "Cargo Reclaimer", -12.85, -2.14, -90 },
    { 1493976001, "crsc_port_baggage_droid", "Salvage Survey Droid", -11.15, 2.38, 90 },
    { 1493976002, "crsc_port_dockhand", "Drive Stripper", -11.99, -12.52, 177 },
    { 1493976003, "crsc_port_skipper", "Wreck Salvage Captain", -11.29, 11.26, -12 },
}

local function checkPost(index, spec)
    local room, role = spec[1], spec[2]
    local cell = getSceneObject(room)
    if not cell or not SceneObject(cell):isCellObject() or SceneObject(cell):getParentID() ~= building
            or SceneObject(cell):getZoneName() ~= "coruscant" then return end
    local id = readData(key .. index)
    local p = id ~= 0 and getSceneObject(id)
    if p and SceneObject(p):isAiAgent() and AiAgent(p):getCreatureTemplateName() == role
            and not CreatureObject(p):isDead() then return end
    -- A crew member is still the same spawn even after it changes cells.
    -- A lost or destroyed unit gets one new timer, independent of other rooms.
    local due = key .. index .. ":due"
    if id ~= 0 then
        writeData(key .. index, 0)
        writeData(due, os.time() + 180)
        return
    end
    if os.time() < readData(due) then return end
    p = spawnMobile("coruscant", role, 0, spec[4], 0.035, spec[5], spec[6], room)
    if p then
        AiAgent(p):addObjectFlag(AI_STATIONARY)
        CreatureObject(p):setCustomObjectName(spec[3])
        writeData(key .. index, SceneObject(p):getObjectID())
    end
end

function CoruscantWreckedHauler:checkCrew(_, run)
    if not isZoneEnabled("coruscant") or tonumber(run) ~= readData(key .. "run") then return end
    for i,spec in ipairs(roster) do checkPost(i,spec) end
    createEvent(30000,self.screenplayName,"checkCrew",nil,run)
end

function CoruscantWreckedHauler:start()
    if not isZoneEnabled("coruscant") then return end
    local run = readData(key .. "run")+1
    writeData(key .. "run",run)
    self:checkCrew(nil,tostring(run))
end
