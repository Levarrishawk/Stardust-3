-- Breaker's Yard. Staff the five new Stripping Sheds cells independently of the outdoor crew.
CoruscantStrippingSheds = ScreenPlay:new { screenplayName = "CoruscantStrippingSheds", numberOfActs = 1 }
registerScreenPlay("CoruscantStrippingSheds", true)

local building = 1493973004
local key = "CoruscantStrippingSheds:"
-- Cell, ambient template, display name, local X and Y, heading.
local roster = {
    { 1493973701, "crsc_port_shift_hand", "Hull Reclaimer", -36.67, -15.28, -90 },
    { 1493973701, "crsc_port_baggage_droid", "Plate Inspector", -30.74, -11.79, 155 },
    { 1493973702, "crsc_port_dockhand", "Coil Winder", -14.59, -12.52, -90 },
    { 1493973702, "crsc_port_shift_hand", "Drive Rebuilder", -7.45, -12.55, 90 },
    { 1493973703, "crsc_port_dockhand", "Droid Breaker", 7.47, -12.54, -90 },
    { 1493973703, "crsc_port_astromech", "Memory Auditor", 12.27, -17.42, 180 },
    { 1493973704, "crsc_port_shift_hand", "Scrap Grader", 29.44, -14.32, -90 },
    { 1493973704, "crsc_port_courier", "Scale Runner", 34.08, -11.45, 112 },
    { 1493973705, "crsc_port_factor", "Unlicensed Parts Broker", 22, -27.79, 0 },
    { 1493973705, "crsc_port_skipper", "Independent Salvager", 13.56, -24.17, -90 },
    { 1493973705, "crsc_port_arrival", "Parts Buyer", 11.76, -24.18, 90 },
    { 1493973705, "crsc_port_traveler", "Copper Jacks Appraiser", 31.77, -25.98, 90 },
}

local function checkPost(index, spec)
    local room, role = spec[1], spec[2]
    local cell = getSceneObject(room)
    if not cell or not SceneObject(cell):isCellObject() or SceneObject(cell):getParentID() ~= building
            or SceneObject(cell):getZoneName() ~= "coruscant" then return end
    local id = readData(key .. index)
    local p = id ~= 0 and getSceneObject(id)
    if p and SceneObject(p):isAiAgent() and AiAgent(p):getCreatureTemplateName() == role
            and SceneObject(p):getParentID() == room and not CreatureObject(p):isDead() then return end
    p = spawnMobile("coruscant", role, 0, spec[4], 0.035, spec[5], spec[6], room)
    if p then
        AiAgent(p):addObjectFlag(AI_STATIONARY)
        CreatureObject(p):setCustomObjectName(spec[3])
        writeData(key .. index, SceneObject(p):getObjectID())
    end
end

function CoruscantStrippingSheds:checkCrew(_, run)
    if not isZoneEnabled("coruscant") or tonumber(run) ~= readData(key .. "run") then return end
    for i,spec in ipairs(roster) do checkPost(i,spec) end
    createEvent(60000,self.screenplayName,"checkCrew",nil,run)
end

function CoruscantStrippingSheds:start()
    if not isZoneEnabled("coruscant") then return end
    local run = readData(key .. "run")+1
    writeData(key .. "run",run)
    self:checkCrew(nil,tostring(run))
end
