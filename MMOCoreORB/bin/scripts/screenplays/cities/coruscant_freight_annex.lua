-- Freight Annex. Use the existing Copper Jacks crew. Keep the outdoor patrols independent.
CoruscantFreightAnnex = ScreenPlay:new { screenplayName = "CoruscantFreightAnnex", numberOfActs = 1 }
registerScreenPlay("CoruscantFreightAnnex", true)

local building = 1493973011
local key = "CoruscantFreightAnnex:"
-- Cell, crew template, display name, local X and Y, heading.
local roster = {
    { 1493974801, "crsc_jacks_broker", "Copper Jacks Manifest Clerk", -24.12, -41.57, 0 },
    { 1493974801, "crsc_jacks_sentry", "Copper Jacks Courier", -24.07, -38.59, 180 },
    { 1493974802, "crsc_jacks_sentry", "Copper Jacks Dock Sentry", -3.11, -36.38, 34 },
    { 1493974802, "crsc_jacks_broker", "Copper Jacks Freight Handler", 0.04, -40.35, -88 },
    { 1493974803, "crsc_jacks_broker", "Copper Jacks Repacker", 17.02, -38.37, -90 },
    { 1493974803, "crsc_jacks_sentry", "Copper Jacks Seal Cutter", 26.94, -39.16, 90 },
    { 1493974804, "crsc_jacks_boss", "Copper Jacks Quartermaster", 7.35, -51.1, 90 },
    { 1493974804, "crsc_jacks_broker", "Copper Jacks Appraiser", 16.2, -50.88, -90 },
    { 1493974804, "crsc_jacks_sentry", "Copper Jacks Strongroom Guard", 23.61, -49.21, -74 },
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

function CoruscantFreightAnnex:checkCrew(_, run)
    if not isZoneEnabled("coruscant") or tonumber(run) ~= readData(key .. "run") then return end
    for i,spec in ipairs(roster) do checkPost(i,spec) end
    createEvent(30000,self.screenplayName,"checkCrew",nil,run)
end

function CoruscantFreightAnnex:start()
    if not isZoneEnabled("coruscant") then return end
    local run = readData(key .. "run")+1
    writeData(key .. "run",run)
    self:checkCrew(nil,tostring(run))
end
