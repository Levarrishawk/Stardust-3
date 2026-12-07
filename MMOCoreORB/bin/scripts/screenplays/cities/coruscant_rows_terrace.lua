-- Terrace Housing. Both residential and dining wings use the original courtyard. All seats remain available.
CoruscantRowsTerrace = ScreenPlay:new { screenplayName = "CoruscantRowsTerrace", numberOfActs = 1 }
registerScreenPlay("CoruscantRowsTerrace", true)

local key = "CoruscantRowsTerrace:"
local roster = {
    { "crsc_rows_retiree", -21.07, 0.826, -7, "Former Floor Steward", 1493984001 },
    { "crsc_port_relative", -21.25, 3.36, 173, "Tenant", 1493984001 },
    { "crsc_port_shift_hand", -30.71, -11.39, -139, "Relief Operator", 1493984002 },
    { "crsc_port_arrival", -23.43, -4.72, 9, "Lodger", 1493984002 },
    { "crsc_port_traveler", 17.47, 1.87, -95, "Foundry Worker", 1493984003 },
    { "crsc_rows_retiree", 24.43, 8.42, 95, "Retired Supervisor", 1493984003 },
    { "crsc_port_dockhand", 16.31, -10.97, -179, "Volunteer Cook", 1493984004 },
    { "crsc_port_agent", 25.4, -9.38, 6, "Kitchen Helper", 1493984004 },
    { "crsc_port_relative", -18.62, -5.8, 91, "Resident", 1493984005 },
    { "crsc_rows_child", -12, -8.15, 9, "Resident Child", 1493984005 },
}

function CoruscantRowsTerrace:checkShift(_, run)
    if tonumber(run) ~= readData(key .. "run") or not isZoneEnabled("coruscant") then return end
    for index, post in ipairs(roster) do
        local room = post[6]
        local cell = getSceneObject(room)
        if cell and SceneObject(cell):isCellObject() and SceneObject(cell):getParentID() == 1493973112
                and SceneObject(cell):getZoneName() == "coruscant" then
            local role = post[1]
            local id = readData(key .. index)
            local p = id ~= 0 and getSceneObject(id)
            if not p or not SceneObject(p):isAiAgent() or SceneObject(p):getParentID() ~= room
                    or AiAgent(p):getCreatureTemplateName() ~= role or CreatureObject(p):isDead() then
                local x, z = post[2], post[3]
                p = spawnMobile("coruscant", role, 0, x, 0.035, z, post[4], room)
                if p then
                    AiAgent(p):addObjectFlag(AI_STATIONARY)
                    CreatureObject(p):setCustomObjectName(post[5])
                    writeData(key .. index, SceneObject(p):getObjectID())
                end
            end
        end
    end
    createEvent(60000, self.screenplayName, "checkShift", nil, run)
end

function CoruscantRowsTerrace:start()
    if not isZoneEnabled("coruscant") then return end
    local run = readData(key .. "run") + 1
    writeData(key .. "run", run)
    self:checkShift(nil, tostring(run))
end
