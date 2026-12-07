-- Cable Court. The laundry and the service crew face one another across the court. All seats remain available.
CoruscantRowsCable = ScreenPlay:new { screenplayName = "CoruscantRowsCable", numberOfActs = 1 }
registerScreenPlay("CoruscantRowsCable", true)

local key = "CoruscantRowsCable:"
local roster = {
    { "crsc_port_arrival", -26.45, 5.11, 16, "Laundry Attendant", 1493982001 },
    { "crsc_port_traveler", -25.9, 7.73, -164, "Mill Worker", 1493982001 },
    { "crsc_port_courier", -22.82, 2.26, 177, "Washhouse Worker", 1493982001 },
    { "crsc_rows_retiree", -15.61, 8.54, 88, "Clothes Mender", 1493982001 },
    { "crsc_port_shift_hand", -24.04, -4.74, 1, "Off-Shift Tenant", 1493982002 },
    { "crsc_rows_child", -14.94, -8.59, -6, "Tenant", 1493982002 },
    { "crsc_rows_retiree", -18.76, -6.51, -91, "Retired Cable Fitter", 1493982002 },
    { "crsc_port_dockhand", 26.87, 4.72, 8, "Bench Technician", 1493982003 },
    { "crsc_port_shift_hand", 27.41, 7.56, -162, "Maintenance Apprentice", 1493982003 },
    { "crsc_port_agent", 14.49, 3.77, 169, "Grid Dispatcher", 1493982003 },
    { "crsc_port_baggage_droid", 23.06, -5.04, 94, "Line Service Droid", 1493982004 },
    { "crsc_port_dockhand", 20.76, -10.31, 172, "Switch Room Operator", 1493982004 },
}

function CoruscantRowsCable:checkShift(_, run)
    if tonumber(run) ~= readData(key .. "run") or not isZoneEnabled("coruscant") then return end
    for index, post in ipairs(roster) do
        local room = post[6]
        local cell = getSceneObject(room)
        if cell and SceneObject(cell):isCellObject() and SceneObject(cell):getParentID() == 1493973104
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

function CoruscantRowsCable:start()
    if not isZoneEnabled("coruscant") then return end
    local run = readData(key .. "run") + 1
    writeData(key .. "run", run)
    self:checkShift(nil, tostring(run))
end
