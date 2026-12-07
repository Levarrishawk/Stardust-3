-- Converter Station. Reuse the Yard's hostile LE and CLL-8 templates.
CoruscantConverterStation = ScreenPlay:new { screenplayName = "CoruscantConverterStation", numberOfActs = 1 }
registerScreenPlay("CoruscantConverterStation", true)

local building = 1493973012
local key = "CoruscantConverterStation:"
-- Cell, hostile template, display name, local X and Y, heading.
local roster = {
    { 1493974301, "crsc_yard_fault_repair", "Faulted Coil Tender", -24, -16.9, 175 },
    { 1493974301, "crsc_yard_fault_loader", "Seized Transfer Lifter", -14.1, -16.85, -104 },
    { 1493974301, "crsc_yard_fault_repair", "Runaway Grid Servitor", -30.31, -6.17, 122 },
    { 1493974303, "crsc_yard_fault_repair", "Faulted Bench Mechanic", -31.1, 12.41, 96 },
    { 1493974303, "crsc_yard_fault_loader", "Malfunctioning Winding Loader", -21.6, 16.45, -51 },
    { 1493974304, "crsc_yard_fault_repair", "Runaway Relay Technician", -23.7, 30.24, -47 },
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
    -- A pursuing droid is still the same spawn even after it changes cells.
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
        CreatureObject(p):setCustomObjectName(spec[3])
        writeData(key .. index, SceneObject(p):getObjectID())
    end
end

function CoruscantConverterStation:checkCrew(_, run)
    if not isZoneEnabled("coruscant") or tonumber(run) ~= readData(key .. "run") then return end
    for i,spec in ipairs(roster) do checkPost(i,spec) end
    createEvent(30000,self.screenplayName,"checkCrew",nil,run)
end

function CoruscantConverterStation:start()
    if not isZoneEnabled("coruscant") then return end
    local run = readData(key .. "run")+1
    writeData(key .. "run",run)
    self:checkCrew(nil,tostring(run))
end
