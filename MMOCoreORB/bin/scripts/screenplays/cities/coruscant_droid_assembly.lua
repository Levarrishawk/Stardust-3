-- Droid Assembly Works. Reuse the Yard's hostile LE and CLL-8 templates.
CoruscantDroidAssembly = ScreenPlay:new { screenplayName = "CoruscantDroidAssembly", numberOfActs = 1 }
registerScreenPlay("CoruscantDroidAssembly", true)

local building = 1493973006
local key = "CoruscantDroidAssembly:"
-- Cell, hostile template, display name, local X and Y, heading.
local roster = {
    { 1493975401, "crsc_yard_fault_repair", "LE Line Attendant", -12.72, 7.31, 90 },
    { 1493975401, "crsc_yard_fault_repair", "LE Rivet Inspector", 12.82, -3.73, -90 },
    { 1493975401, "crsc_yard_fault_loader", "Seized Transfer Lifter", 0, -7.39, 0 },
    { 1493975402, "crsc_yard_fault_repair", "Chassis Fitter", -17.01, -26.5, -90 },
    { 1493975402, "crsc_yard_fault_loader", "Faulted Parts Loader", -7.41, -27.61, -86 },
    { 1493975403, "crsc_yard_fault_repair", "Diagnostic Unit 37", 14.13, -29.19, -59 },
    { 1493975403, "crsc_yard_fault_repair", "LE Calibration Droid", 5.88, -24.89, 110 },
    { 1493975404, "crsc_yard_fault_repair", "Unattended Line Controller", -4.75, -44.3, 49 },
    { 1493975404, "crsc_yard_fault_repair", "Runaway Reset Servitor", 5.31, -40.72, -99 },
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

function CoruscantDroidAssembly:checkCrew(_, run)
    if not isZoneEnabled("coruscant") or tonumber(run) ~= readData(key .. "run") then return end
    for i,spec in ipairs(roster) do checkPost(i,spec) end
    createEvent(30000,self.screenplayName,"checkCrew",nil,run)
end

function CoruscantDroidAssembly:start()
    if not isZoneEnabled("coruscant") then return end
    local run = readData(key .. "run")+1
    writeData(key .. "run",run)
    self:checkCrew(nil,tostring(run))
end
