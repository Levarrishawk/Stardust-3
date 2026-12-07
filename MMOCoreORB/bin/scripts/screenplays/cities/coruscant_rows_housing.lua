-- Old Company Housing. Residents of the condemned wing have moved into the former rent office. All seats remain available.
CoruscantRowsHousing = ScreenPlay:new { screenplayName = "CoruscantRowsHousing", numberOfActs = 1 }
registerScreenPlay("CoruscantRowsHousing", true)

local key = "CoruscantRowsHousing:"
local roster = {
    { "crsc_rows_retiree", -26.58, 6.18, 3, "Block Elder", 1493983001 },
    { "crsc_port_arrival", -26.35, 8.97, -168, "Displaced Tenant", 1493983001 },
    { "crsc_port_dockhand", -17.75, 8.67, 102, "Unemployed Rigger", 1493983001 },
    { "crsc_port_relative", -17.52, 7.23, -9, "Squatter", 1493983001 },
    { "crsc_port_shift_hand", -29.68, -9.53, -168, "Night Shift Laborer", 1493983002 },
    { "crsc_port_traveler", -23.02, -9.31, 171, "Displaced Tenant", 1493983002 },
    { "crsc_port_courier", 23.68, -3.03, 154, "Wire Picker", 1493983003 },
    { "crsc_port_arrival", 15.65, -3.66, -149, "Former Tenant", 1493983004 },
    { "crsc_port_relative", -17.34, -4.67, -86, "Squatter", 1493983005 },
    { "crsc_rows_child", -12.96, -5.64, 2, "Tenement Child", 1493983005 },
}

function CoruscantRowsHousing:checkShift(_, run)
    if tonumber(run) ~= readData(key .. "run") or not isZoneEnabled("coruscant") then return end
    for index, post in ipairs(roster) do
        local room = post[6]
        local cell = getSceneObject(room)
        if cell and SceneObject(cell):isCellObject() and SceneObject(cell):getParentID() == 1493973111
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

function CoruscantRowsHousing:start()
    if not isZoneEnabled("coruscant") then return end
    local run = readData(key .. "run") + 1
    writeData(key .. "run", run)
    self:checkShift(nil, tostring(run))
end
