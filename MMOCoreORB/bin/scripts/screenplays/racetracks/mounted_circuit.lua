-- Both mounted circuits use the same lap checks and a separate board per track.
return function(circuit, handler)
	local cfg = circuit.trackConfig
	local track, play = cfg.trackName, cfg.className
	local function read(p, key) return readScreenPlayData(p, track, key) end
	local function save(p, key, value) writeScreenPlayData(p, track, key, value) end
	local function tell(p, message) CreatureObject(p):sendSystemMessage(message) end
	registerScreenPlay(play, true)

	-- Use the original 22:10 UTC boundary even when the server starts earlier that day.
	-- The shared top five is in memory. Personal bests and prize receipts survive a restart.
	local function refreshBoard()
		local day = math.floor((getTimestamp() - cfg.resetTime) / 86400)
		if readSharedMemory(track .. ".day") == day then return end
		for i = 1, 5 do
			deleteSharedMemory(track .. ".recordtime." .. i)
			deleteStringSharedMemory(track .. ".recordholder." .. i)
		end
		writeSharedMemory(track .. ".day", day)
	end

	function circuit:start()
		if not isZoneEnabled(cfg.planetName) then return end
		if not cfg.badgeToAward then
			print("[" .. track .. "] Load the updated badge_map.iff for " .. cfg.badgeKey .. " before opening the circuit.")
			return
		end
		-- Remember each gate separately so a partial startup can retry without doubling observers.
		for i, gate in ipairs(cfg.waypoints) do
			local key = track .. ".gate." .. i
			if readData(key) == 0 or not getSceneObject(readData(key)) then
				local area = spawnActiveArea(cfg.planetName, "object/active_area.iff", gate.x, 0, gate.y, cfg.waypointRadius, 0)
				if not area then return createEvent(30000, play, "start", nil, "") end
				createObserver(ENTEREDAREA, play, "enteredWaypoint", area)
				writeData(key, SceneObject(area):getObjectID())
			end
		end
		local post = cfg.raceCoordinator
		local key = track .. ".droid"
		if readData(key) ~= 0 and getSceneObject(readData(key)) then return end
		local npc = spawnMobile(cfg.planetName, post.template, 0, post.x, post.z, post.y, post.heading, 0)
		if not npc then return createEvent(30000, play, "start", nil, "") end
		if not cfg.deckHeight then
			local height = getTerrainHeight(npc, post.x, post.y)
			if height and math.abs(height - post.z) > 0.05 then
				AiAgent(npc):setHomeLocation(post.x, height, post.y, nil)
				SceneObject(npc):teleport(post.x, height, post.y, 0)
			end
		end
		writeData(key, SceneObject(npc):getObjectID())
	end

	local function mark(p, index)
		local gate = cfg.waypoints[index == 0 and #cfg.waypoints or index]
		local label = cfg.prefix .. " - " .. (index == 0 and cfg.startLabel or gate.label)
		local height = cfg.deckHeight or getTerrainHeight(p, gate.x, gate.y) or 0
		local ghost = CreatureObject(p):getPlayerObject()
		local id = PlayerObject(ghost):addWaypoint(cfg.planetName, label, label, gate.x, height, gate.y,
			WAYPOINT_WHITE, true, true, WAYPOINTRACETRACK, 0)
		save(p, "marker", id)
		save(p, "waypoint", index)
	end

	local function expireAfter(p, ms)
		local deadline = getTimestampMilli() + ms
		save(p, "deadline", deadline)
		createEvent(ms, play, "expire", p, tostring(deadline))
	end

	local function clear(p, reason)
		if not p or not CreatureObject(p):getPlayerObject() or read(p, "waypoint") == "" then return end
		local marker = tonumber(read(p, "marker"))
		clearScreenPlayData(p, track)
		dropObserver(PARENTCHANGED, play, "leftVehicle", p)
		dropObserver(ZONESWITCHED, play, "leftZone", p)
		if marker then PlayerObject(CreatureObject(p):getPlayerObject()):removeWaypoint(marker, true) end
		if reason then tell(p, reason) end
	end

	function circuit:endSession(p)
		clear(p)
	end

	function circuit:expire(p, token)
		if p and CreatureObject(p):getPlayerObject() and read(p, "deadline") == token then
			clear(p, "Your " .. cfg.title .. " entry expired. Speak to the race droid to start again.")
		end
	end

	local function driverId(p, mount)
		if not mount or not SceneObject(mount):isVehicleObject() then return end
		local rider = SceneObject(mount):getSlottedObject("rider")
		if rider and SceneObject(rider):getObjectID() == SceneObject(p):getObjectID() then
			return SceneObject(mount):getObjectID()
		end
	end

	local function vehicle(p)
		if CreatureObject(p):isRidingMount() then return driverId(p, SceneObject(p):getParent()) end
	end

	function circuit:leftVehicle(p, parent)
		-- The Bilbousa clock starts on foot. Core3 changes the rider slot before setting the mounted flag.
		if cfg.startAtDroid and read(p, "vehicle") == "" and read(p, "waypoint") == "1" then
			local mount = driverId(p, parent)
			if mount then
				save(p, "vehicle", mount)
				return 0
			end
		end
		clear(p, "Lap cancelled. You left your vehicle.")
		return 1
	end

	function circuit:leftZone(p)
		clear(p)
		return 1
	end

	local function beginLap(p, mount, now)
		if mount then save(p, "vehicle", mount) end
		save(p, "starttime", now)
		createObserver(PARENTCHANGED, play, "leftVehicle", p)
		expireAfter(p, cfg.expiryTime * 1000)
		mark(p, 1)
		tell(p, cfg.startMessage)
		CreatureObject(p):playMusicMessage("sound/music_combat_bfield_lp.snd")
	end

	function circuit:enteredWaypoint(area, p)
		if not p or not area or not SceneObject(p):isPlayerCreature() then return 0 end
		local ghost = CreatureObject(p):getPlayerObject()
		if not ghost then return 0 end
		local nextGate = tonumber(read(p, "waypoint"))
		if not nextGate then return 0 end
		local now = getTimestampMilli()
		if now >= (tonumber(read(p, "deadline")) or 0) or SceneObject(p):getZoneName() ~= cfg.planetName then
			clear(p, "Your " .. cfg.title .. " entry has expired.")
			return 0
		end
		if cfg.deckHeight and math.abs(SceneObject(p):getWorldPositionZ() - cfg.deckHeight) > 8 then return 0 end
		local index = self:getWaypointIndex(area)
		if index ~= (nextGate == 0 and #cfg.waypoints or nextGate) then return 0 end
		local mount = vehicle(p)
		if nextGate == 0 then
			if not mount then
				tell(p, cfg.mountMessage)
				return 0
			end
			beginLap(p, mount, now)
		elseif not mount or mount ~= tonumber(read(p, "vehicle")) then
			clear(p, "Lap cancelled. Finish on the vehicle you started with.")
		elseif index < #cfg.waypoints then
			mark(p, index + 1)
			tell(p, string.format("Gate %d of %d. %.2f seconds. Next up, %s.", index, #cfg.waypoints - 1, self:getLaptime(p) / 1000, cfg.waypoints[index + 1].label))
			if cfg.onGatePassed then
				local started = tonumber(read(p, "starttime"))
				cfg.onGatePassed(p, index, started, now - started)
			end
		else
			local elapsed = now - tonumber(read(p, "starttime"))
			clear(p)
			if elapsed <= 0 then return 0 end
			refreshBoard()
			CreatureObject(p):playMusicMessage("sound/music_combat_bfield_vict.snd")
			self:checkPersonalTime(p, elapsed)
			self:checkServerRecordTime(p, elapsed)
			if cfg.onGatePassed then cfg.onGatePassed(p, index, now - elapsed, elapsed) end
		end
		return 0
	end

	local function converse(p, npc, action)
		if not p or not npc or not SceneObject(p):isPlayerCreature() or not CreatureObject(p):getPlayerObject()
			or SceneObject(npc):getObjectID() ~= readData(track .. ".droid")
			or SceneObject(p):getZoneName() ~= cfg.planetName or SceneObject(p):getDistanceTo(npc) > 6
			or CreatureObject(p):isDead() or CreatureObject(p):isIncapacitated() then return "closed" end
		local entered = read(p, "waypoint") ~= ""
		if not action then return entered and "waiting" or "hello" end
		if action == "ready" then
			if entered then return "waiting" end
			if cfg.startAtDroid then
				beginLap(p, vehicle(p), getTimestampMilli())
			else
				mark(p, 0)
				expireAfter(p, 120000)
			end
			createObserver(ZONESWITCHED, play, "leftZone", p)
			return "ready"
		elseif action == "cancelled" then
			clear(p)
			return "cancelled"
		elseif action == "personal" then
			circuit:displayPersonalBestTime(p)
		elseif action == "board" then
			refreshBoard()
			circuit:displayTrackBestTime(p)
		end
		return action
	end

	function handler:getInitialScreen(p, npc, template)
		return LuaConversationTemplate(template):getScreen(converse(p, npc))
	end

	function handler:runScreenHandlers(template, p, npc, selected, screen)
		if not screen then return screen end
		local action = LuaConversationScreen(screen):getScreenID()
		return LuaConversationTemplate(template):getScreen(converse(p, npc, action))
	end
end
