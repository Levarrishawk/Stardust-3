-- Persistent investigation and personal rewards. Instance progress remains authoritative.
local Journal = require("managers.quest.journal")
local quest = Journal.key("crsc_the_descent")
local prefix = "object/tangible/furniture/decorative/crsc_descent_prize_"
local flags = {"powered", "recovered", "decoded", "outfall", "register", "refuge", "complete"}
local function data(p, field) return readScreenPlayData(p, "CoruscantDescent", field) end
local function set(p, field, value) writeScreenPlayData(p, "CoruscantDescent", field, tostring(value)) end
local function gift(p, item)
    if data(p, item .. "Claim") == "1" then return true end
    local bag = CreatureObject(p):getSlottedObject("inventory")
    if not bag or SceneObject(bag):isContainerFullRecursive() or not giveItem(bag, prefix .. item .. ".iff", -1) then return false end
    set(p, item .. "Claim", 1)
    return true
end

return function(D, key, named, ref, oid, tell, permitted, qaActive, guards, remove)
    local M = {}
    local function sync(p, stage)
        if Journal.done(p, quest) then return end
        if not Journal.active(p, quest) then Journal.begin(p, quest, true) end
        -- Late arrivals and reconnects can legitimately skip task notifications.
        for i = 0, stage - 1 do
            if not Journal.taskDone(p, quest, i) then Journal.task(p, quest, i, "complete", false) end
        end
        for i = stage + 1, 7 do
            if Journal.taskActive(p, quest, i) or Journal.taskDone(p, quest, i) then Journal.task(p, quest, i, "clear", false) end
        end
        if stage == 8 then
            Journal.complete(p, quest, true)
        elseif not Journal.taskActive(p, quest, stage) then
            if Journal.taskDone(p, quest, stage) then Journal.task(p, quest, stage, "clear", false) end
            Journal.task(p, quest, stage, "active", true)
        end
    end
    local function credited(p)
        local ghost = CreatureObject(p):getPlayerObject()
        if ghost and not PlayerObject(ghost):hasBadge(145) then PlayerObject(ghost):awardBadge(145) end
    end
    function M.progress(id, p)
        if qaActive(id, p) or not CreatureObject(p):getPlayerObject() then return end
        local stage = 0
        for i, field in ipairs(flags) do
            if readData(key(id, field)) ~= 1 then break end
            stage = i
        end
        if stage == 7 then
            set(p, "caseSolved", 1)
            credited(p)
        end
        if data(p, "caseSolved") == "1" then stage = 7 end
        if data(p, "filed") == "1" then stage = 8 end
        sync(p, stage)
    end
    local function allFive(p)
        local ghost = CreatureObject(p):getPlayerObject()
        if not ghost then return false end
        for badge = 140, 144 do if not PlayerObject(ghost):hasBadge(badge) then return false end end
        return true
    end
    function M.engineer()
        local k = key(D.hoist, "engineer")
        if ref(k) then return end
        local cell = named(D.hoist, "hoist")
        if not cell then return end
        local npc = spawnMobile("coruscant", "crsc_shift_venn", 0, -1.57, 2.36, 21.92, 53, oid(cell))
        if not npc then return end
        if SceneObject(npc):getParentID() ~= oid(cell) then SceneObject(npc):destroyObjectFromWorld() return end
        AiAgent(npc):addObjectFlag(AI_STATIONARY)
        writeData(k, oid(npc))
    end
    function M.meet(p, npc, action)
        if not p or not npc or oid(npc) ~= readData(key(D.hoist, "engineer"))
            or SceneObject(p):getParentID() ~= SceneObject(npc):getParentID()
            or SceneObject(p):getDistanceTo(npc) > 7 or CreatureObject(p):isDead()
            or CreatureObject(p):isIncapacitated() then return "away" end
        if action == "accept" then
            if not Journal.active(p, quest) and not Journal.done(p, quest) then sync(p, 0) end
            return "accept"
        end
        if action == "report" and data(p, "caseSolved") == "1" and data(p, "filed") ~= "1" then
            if not gift(p, "bell") then return "space" end
            set(p, "filed", 1)
            sync(p, 8)
            return "report"
        end
        if action == "atlas" and allFive(p) and data(p, "atlasClaim") ~= "1" then
            return gift(p, "atlas") and "atlas" or "space"
        end
        if data(p, "caseSolved") == "1" and data(p, "filed") ~= "1" then return "debrief" end
        if allFive(p) and data(p, "atlasClaim") ~= "1" then return "survey" end
        if data(p, "filed") == "1" then sync(p, 8) return "thanks" end
        if Journal.active(p, quest) then return "active" end
        return "offer"
    end

    -- A single personal draw per reservation, after all three inscriptions.
    -- Keep the winning claim through inventory failure, logout and instance expiry.
    function M.watcher(id, p)
        if qaActive(id, p) or data(p, "watcherClaim") == "1" then return end
        if data(p, "watcherDue") ~= "1" then
            local token = id .. "/" .. readData(key(id, "until"))
            if data(p, "shrineDraw") == token then return end
            set(p, "shrineDraw", token)
            if math.random(1, 100) > 10 then return end
            set(p, "watcherDue", 1)
        end
        if not gift(p, "watcher") then return tell(p, "A stone figure lies under the seal. Make room and touch the holocron again.") end
        tell(p, "A loose stone turns beneath your thumb. Inside is a miniature of the watcher above you.")
    end

    -- Cell-local warnings use the floor positions of the player when the warning sounds.
    -- Stepping away or leaving the room cancels the hit. No hazard in the inhabited refuge.
    local fights = {
        relay = {"A pressure valve rattles underfoot.", 155, 16},
        lower_platform = {"Dust falls from the shaft above you.", 185, 18},
        tuning_hall = {"Arcs race across the grating under your boots.", 225, 14},
        spillway = {"The outfall surges underfoot.", 215, 16},
        south_pier = {"The Blind Listener turns toward your footsteps.", 245, 15},
        great_cistern = {"The water lifts in a ring around your feet.", 275, 13},
    }
    local leaders = {}
    for i, row in ipairs(guards) do
        if row[2]:match("^crsc_line_boss_") or row[2] == "crsc_nest_exile" or row[2] == "crsc_nest_protector" then
            leaders[#leaders + 1] = {field = "guard" .. i, room = row[1]}
        end
    end
    local function sound(p, cue)
        CreatureObject(p):playMusicMessage("sound/crsc_descent_" .. cue .. ".snd")
    end
    local function bed(id, root, cell)
        if root == id then return "works" end
        if root == D.cities[id] or root == D.districts[id] then return "city" end
        if root == D.depths[id] or root == D.transits[id] then return "relay" end
        if root == D.warrens[id] or root == D.markets[id] then return "water" end
        if root == D.ossuaries[id] then return "stone" end
        if root == D.nests[id] then return readData(key(id, "complete")) == 1 and "refuge" or "deep" end
        if root == D.refuges[id] then
            if cell == root + 13 or cell == root + 14 then return "shrine" end
            if cell >= root + 6 and cell <= root + 12 then return "road" end
            return "refuge"
        end
        if root == D.skies[id] then return "refuge" end
    end
    local function fightState(id)
        local active = {}
        for _, boss in ipairs(leaders) do
            local mob = ref(key(id, boss.field))
            if mob and not CreatureObject(mob):isDead() and CreatureObject(mob):isInCombat() then
                local cell = named(id, boss.room)
                if cell and SceneObject(mob):getParentID() == oid(cell) then
                    local v = active[oid(cell)] or {room=boss.room, ratio=1}
                    for _, stat in ipairs({0, 3, 6}) do
                        local maximum = CreatureObject(mob):getMaxHAM(stat)
                        if maximum > 0 then v.ratio = math.min(v.ratio, CreatureObject(mob):getHAM(stat) / maximum) end
                    end
                    active[oid(cell)] = v
                end
            end
        end
        return active
    end

    -- Reuse surveyed guard positions, never the sheltered young or a walkable portal.
    local reinforcements = {
        lower_platform = {{-12,-93},{12,-93}},
        spillway = {{16,-28},{23,-36}},
        great_cistern = {{-9,-21},{9,-3},{-15,-5},{-16,-18}},
    }
    local function respond(id, cell, state, p)
        local room = state.room
        local points = reinforcements[room]
        if not points then return end
        local phase = state.ratio <= .65 and 1 or 0
        if room == "great_cistern" then
            if readData(key(id, "battle")) ~= 1 or readData(key(id, "complete")) == 1 then return end
            if readData(key(id, "fallen1")) + readData(key(id, "fallen2")) == 1 then phase = 2 end
        end
        local flag = key(id, "call:" .. room)
        local prior = readData(flag)
        if phase <= prior then return end
        writeData(flag, phase)
        for i = phase*2-1, phase*2 do
            local pos = points[i]
            local mob = spawnMobile("coruscant", "crsc_sump_cthon", 0, pos[1], .035, pos[2], 180, cell)
            if mob then
                if SceneObject(mob):getParentID() == cell then
                    writeData(key(id, "echo:" .. room .. i), oid(mob))
                    CreatureObject(mob):setCustomObjectName("Cthon drawn by the call")
                    CreatureObject(mob):engageCombat(p)
                else
                    SceneObject(mob):destroyObjectFromWorld()
                end
            end
        end
    end
    local tracks = {works=1, city=2, relay=3, water=4, stone=5, refuge=6, road=7, shrine=8, deep=9}
    local timers = {"track", "scoreUntil", "music", "next", "due", "cell", "x", "y", "heard"}
    local function warning(id, slot, p, cell, state, now)
        local k = key(id, "pressure:" .. slot .. ":")
        local due = readData(k .. "due")
        if not state or (due > 0 and readData(k .. "cell") ~= cell) then
            if due > 0 then deleteData(k .. "due") end
            return
        end
        local spec = fights[state.room]
        if not spec then return end
        local x, y = SceneObject(p):getPositionX(), SceneObject(p):getPositionY()
        local last = state.room == "great_cistern" and (readData(key(id, "fallen1")) + readData(key(id, "fallen2")) == 1)
        if due > 0 then
            if state.room == "south_pier" and (math.abs(x + 1024 - readData(k .. "x") / 100) > 1 or math.abs(y + 1024 - readData(k .. "y") / 100) > 1) then writeData(k .. "heard", 1) end
            if now < due then return end
            deleteData(k .. "due")
            local dx,dy = x + 1024 - readData(k .. "x") / 100, y + 1024 - readData(k .. "y") / 100
            local distance2 = dx*dx + dy*dy
            local struck = distance2 < 9
            if state.room == "south_pier" then struck = distance2 > 1 or readData(k .. "heard") == 1 end
            if now <= due + 3 and struck then
                local damage = math.min(spec[2] + (last and 65 or 0), CreatureObject(p):getHAM(0) - 1)
                if damage > 0 then CreatureObject(p):inflictDamage(p, 0, damage, 0) end
            end
        elseif now >= readData(k .. "next") then
            writeData(k .. "next", now + spec[3] - (last and 4 or 0))
            deleteData(k .. "heard")
            writeData(k .. "due", now + 6)
            writeData(k .. "cell", cell)
            writeData(k .. "x", math.floor((x + 1024) * 100))
            writeData(k .. "y", math.floor((y + 1024) * 100))
            -- Core3 sound overrides share a single channel. Keep the encounter score intact.
            if readData(k .. "scoreUntil") <= now then sound(p, "warning") end
            local instruction = state.room == "south_pier" and " Stay still for six seconds." or " Move at least three metres within six seconds."
            tell(p, spec[1] .. instruction)
        end
    end
    function M.music(id)
        local cell = named(id, "great_cistern")
        if not cell then return end
        for i = 1, D.capacity do
            local p = ref(key(id, "member" .. i))
            if p and SceneObject(p):getParentID() == oid(cell) and permitted(id, p) then
                sound(p, "battle")
                writeData(key(id, "pressure:" .. i .. ":music"), os.time() + 40)
                writeData(key(id, "pressure:" .. i .. ":scoreUntil"), os.time() + 34)
            end
        end
    end
    function M.tick(id, now)
        if readData(key(id, "until")) <= now or readData(key(id, "nextSoundCheck")) > now then return end
        writeData(key(id, "nextSoundCheck"), now + 2)
        local active = fightState(id)
        for i = 1, D.capacity do
            local p = ref(key(id, "member" .. i))
            local root = p and SceneObject(p):getRootParent()
            local cell = root and SceneObject(p):getParentID()
            local cue = root and bed(id, oid(root), cell)
            local k = key(id, "pressure:" .. i .. ":")
            if cue and SceneObject(p):isPlayerCreature() and permitted(id,p) and not CreatureObject(p):isDead() and not CreatureObject(p):isIncapacitated() then
                if readData(k .. "scoreUntil") <= now and (now >= readData(k .. "music") or readData(k .. "track") ~= tracks[cue]) then
                    writeData(k .. "track", tracks[cue])
                    sound(p, cue)
                    writeData(k .. "music", now + 29 + (i % 4)*2)
                end
                local state = active[cell]
                if state then respond(id, cell, state, p) end
                warning(id, i, p, cell, state, now)
            elseif readData(k .. "due") > 0 then deleteData(k .. "due") end
        end
    end
    function M.guarded(id, room)
        if not reinforcements[room] then return false end
        for i in ipairs(reinforcements[room]) do
            local mob = ref(key(id, "echo:" .. room .. i))
            if mob and not CreatureObject(mob):isDead() then return true end
        end
        return false
    end
    function M.reset(id)
        for room, points in pairs(reinforcements) do
            deleteData(key(id, "call:" .. room))
            for i in ipairs(points) do remove(id, "echo:" .. room .. i) end
        end
        deleteData(key(id, "nextSoundCheck"))
        for i = 1, D.capacity do
            for _, field in ipairs(timers) do deleteData(key(id, "pressure:" .. i .. ":" .. field)) end
        end
    end
    return M
end
