-- LiMerge Residential Tower. Three tenants use reserved seats.
CoruscantRowsTower = ScreenPlay:new { screenplayName = "CoruscantRowsTower", numberOfActs = 1 }
registerScreenPlay("CoruscantRowsTower", true)

local key = "CoruscantRowsTower:"
local seated = SITTINGONCHAIR or 0x80000
local foot = 0.27774218
local roster = {
    { "crsc_rows_retiree", 5.46, 14.04, 0, "Tenant Steward", false, 1493980001 },
    { "crsc_port_arrival", 5.71, 17.04, -163, "Returning Mill Hand", false, 1493980001 },
    { "crsc_port_astromech", -4.86, 11.43, 170, "Lift Service Droid", false, 1493980001 },
    { "crsc_port_shift_hand", -14.26, 16.72, 0, "Off-Shift Packer", true, 1493980002 },
    { "crsc_rows_retiree", -18.43, 17.99, -90, "Retired Toolmaker", true, 1493980002 },
    { "crsc_port_dockhand", -19.61, 12.13, 177, "Volunteer Cook", false, 1493980002 },
    { "crsc_port_baggage_droid", 1.55, -10.96, 163, "Building Maintenance Droid", false, 1493980003 },
    { "crsc_port_agent", -7.33, -8.43, 0, "Laundry Worker", true, 1493980004 },
    { "crsc_rows_child", -8.35, -5.55, 154, "Resident", false, 1493980004 },
    { "crsc_port_traveler", 10.34, 3.23, 46, "Night Shift Worker", false, 1493980005 },
    { "crsc_port_relative", 11.67, 3.48, -106, "Tenant", false, 1493980005 },
}

function CoruscantRowsTower:checkShift(_, run)
    if tonumber(run) ~= readData(key .. "run") or not isZoneEnabled("coruscant") then return end
    for index, post in ipairs(roster) do
        local room = post[7]
        local cell = getSceneObject(room)
        if cell and SceneObject(cell):isCellObject() and SceneObject(cell):getParentID() == 1493973102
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

function CoruscantRowsTower:start()
    if not isZoneEnabled("coruscant") then return end
    local run = readData(key .. "run") + 1
    writeData(key .. "run", run)
    self:checkShift(nil, tostring(run))
end
