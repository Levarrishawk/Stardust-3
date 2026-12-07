-- Hydroponic Gardens. One waiting customer uses a reserved seat.
CoruscantRowsGardens = ScreenPlay:new { screenplayName = "CoruscantRowsGardens", numberOfActs = 1 }
registerScreenPlay("CoruscantRowsGardens", true)

local key = "CoruscantRowsGardens:"
local seated = SITTINGONCHAIR or 0x80000
local foot = 0.27774218
local roster = {
    { "crsc_port_shift_hand", -43.11, 11.48, 91, "Seed House Grower", false, 1493979001 },
    { "crsc_port_astromech", -37.08, -6.68, 111, "Irrigation Astromech", false, 1493979001 },
    { "crsc_rows_retiree", -33.16, 18.45, -97, "Seed Keeper", false, 1493979001 },
    { "crsc_port_dockhand", -18.13, 1.32, -89, "Greens Picker", false, 1493979002 },
    { "crsc_port_baggage_droid", -8.01, 12.69, -105, "LE Garden Tender", false, 1493979002 },
    { "crsc_port_shift_hand", -14.1, -22.24, 169, "Produce Sorter", false, 1493979002 },
    { "crsc_port_astromech", 7.86, -9.26, 73, "Water Monitor", false, 1493979003 },
    { "crsc_port_traveler", 14.06, 11.28, 97, "Trellis Keeper", false, 1493979003 },
    { "crsc_port_shift_hand", 18.23, -1.62, 99, "Vine Tender", false, 1493979003 },
    { "crsc_port_arrival", 32.16, 17.12, 180, "Produce Packer", false, 1493979004 },
    { "crsc_port_dockhand", 43.64, 14.07, 0, "Cooperative Steward", false, 1493979004 },
    { "crsc_port_baggage_droid", 37.06, 6.84, -96, "LE Packing Droid", false, 1493979004 },
    { "crsc_rows_retiree", 32.25, 24.78, 180, "Waiting Resident", true, 1493979004 },
}

function CoruscantRowsGardens:checkShift(_, run)
    if tonumber(run) ~= readData(key .. "run") or not isZoneEnabled("coruscant") then return end
    for index, post in ipairs(roster) do
        local room = post[7]
        local cell = getSceneObject(room)
        if cell and SceneObject(cell):isCellObject() and SceneObject(cell):getParentID() == 1493973109
                and SceneObject(cell):getZoneName() == "coruscant" then
            local role = post[1]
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

function CoruscantRowsGardens:start()
    if not isZoneEnabled("coruscant") then return end
    local run = readData(key .. "run") + 1
    writeData(key .. "run", run)
    self:checkShift(nil, tostring(run))
end
