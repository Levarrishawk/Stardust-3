CoruscantSumpInteriors = ScreenPlay:new { screenplayName = "CoruscantSumpInteriors", numberOfActs = 1 }
registerScreenPlay("CoruscantSumpInteriors", true)

local key = "CoruscantSumpInteriors:"
-- Cell, template, name, local X and Y, heading, owning building, floor elevation.
local roster = {
    -- Return Pump House
    { 1493986001, "crsc_sump_fault", "Seized Pump Tender", -3.9, -3, 78, 1493973224, 0.035 },
    { 1493986001, "crsc_sump_fault", "Runaway Grease Droid", 12, 6, -93, 1493973224, 0.035 },
    { 1493986002, "crsc_sump_fault", "Malfunctioning Workshop Unit", -24, -3.4, 12, 1493973224, 0.035 },
    { 1493986003, "crsc_sump_crawler", "a drain crawler", 26, -10, 8, 1493973224, 0.035 },
    { 1493986004, "crsc_sump_fault", "Faulted Flow Regulator", 30, 6.5, -75, 1493973224, 0.035 },
    -- Municipal Laboratory
    { 1493987001, "crsc_sump_fault", "Quarantine Orderly", 3.56, -1, -55, 1493973220, 1.32 },
    { 1493987002, "crsc_sump_mutant", "an escaped sump mite", -25, 1.27, 45, 1493973220, 1.32 },
    { 1493987002, "crsc_sump_mutant", "a distended sump mite", -26, -15.6, 145, 1493973220, 1.32 },
    { 1493987003, "crsc_sump_crawler", "a pale sewer crawler", 8.28, -9.31, 134, 1493973220, 1.32 },
    { 1493987004, "crsc_sump_cthon", "a Cthon scavenger", 20.4, -15, 30, 1493973220, 1.32 },
    -- Intake Screens
    { 1493988001, "crsc_sump_fault", "Blocked Screen Tender", -3.45, 6.07, 44, 1493973225, 0.035 },
    { 1493988001, "crsc_sump_crawler", "a grate crawler", 12.79, 2.6, -57, 1493973225, 0.035 },
    { 1493988002, "crsc_sump_crawler", "a sewer crawler", -6, -9, -86, 1493973225, 0.035 },
    { 1493988002, "crsc_sump_mutant", "a filter-feeding mite", -18, -9.44, 48, 1493973225, 0.035 },
    { 1493988003, "crsc_sump_crawler", "a nesting sewer crawler", 12, -10.6, 10, 1493973225, 0.035 },
    { 1493988003, "crsc_sump_crawler", "a mottled grate crawler", 15, -9.37, -20, 1493973225, 0.035 },
    -- Broken Pump Tower
    { 1493989001, "crsc_sump_fault", "Pressure Lock Custodian", 3.25, 1.17, 0, 1493973216, 0.035 },
    { 1493989003, "crsc_sump_fault", "Governor Maintenance Unit", -0.54, 3.22, 155, 1493973216, 16.0 },
    { 1493989004, "crsc_sump_fault", "Arcing Relay Tender", 2.07, 1.72, -135, 1493973216, 31.0 },
    { 1493989005, "crsc_sump_cthon", "a Cthon stalker", 1.05, 3.62, -137, 1493973216, 48.0 },
}

local function checkPost(index, spec)
    local room, role = spec[1], spec[2]
    local cell = getSceneObject(room)
    if not cell or not SceneObject(cell):isCellObject() or SceneObject(cell):getParentID() ~= spec[7]
            or SceneObject(cell):getZoneName() ~= "coruscant" then return end
    local id = readData(key .. index)
    local p = id ~= 0 and getSceneObject(id)
    if p and SceneObject(p):isAiAgent() and AiAgent(p):getCreatureTemplateName() == role
            and not CreatureObject(p):isDead() then return end
    -- A pursuing creature is still the same spawn even after it changes cells.
    -- A lost or destroyed unit gets one new timer, independent of other rooms.
    local due = key .. index .. ":due"
    if id ~= 0 then
        writeData(key .. index, 0)
        writeData(due, os.time() + 180)
        return
    end
    if os.time() < readData(due) then return end
    p = spawnMobile("coruscant", role, 0, spec[4], spec[8], spec[5], spec[6], room)
    if p then
        CreatureObject(p):setCustomObjectName(spec[3])
        writeData(key .. index, SceneObject(p):getObjectID())
    end
end

function CoruscantSumpInteriors:checkCrew(_, run)
    if not isZoneEnabled("coruscant") or tonumber(run) ~= readData(key .. "run") then return end
    for i,spec in ipairs(roster) do checkPost(i,spec) end
    createEvent(30000,self.screenplayName,"checkCrew",nil,run)
end

function CoruscantSumpInteriors:start()
    if not isZoneEnabled("coruscant") then return end
    local run = readData(key .. "run")+1
    writeData(key .. "run",run)
    self:checkCrew(nil,tostring(run))
end
