local W = require("screenplays.quests.aldera_wilds")
local mirror = require("screenplays.quests.aldera_journal")
local zone = "alderaan"
local windKey = W.stories.wind.key
local rescueLimit = 15 * 60
local rescue = {soothe=true, harness=true, tend=true, poachers=true, saddle=true, release=true}

local function tell(p, text) CreatureObject(p):sendSystemMessage(text) end
local function owner(p) return SceneObject(p):getObjectID() end
local function prefix(id) return "AlderaStories:wind:" .. id .. ":" end
local function storm(id) return "AlderaStories:storm:" .. id end
local function caught(id) return "AlderaStories:poacher:" .. id end

local function live(id, template)
	local mob = id ~= 0 and getSceneObject(id)
	if mob and SceneObject(mob):isAiAgent() and SceneObject(mob):getZoneName() == zone
		and AiAgent(mob):getCreatureTemplateName() == template and not CreatureObject(mob):isDead() then
		return mob
	end
end

local function player(id)
	local p = getSceneObject(id)
	local ghost = p and SceneObject(p):isPlayerCreature() and CreatureObject(p):getPlayerObject()
	if ghost and PlayerObject(ghost):isOnline() then return p end
end

local function fieldMob(template, x, y, heading)
	local h = getWorldFloor(x, y, zone)
	if h and h > 0 then return spawnMobile(zone, template, 0, x, h, y, heading, 0) end
end

function AlderaStories:spawnHerd()
	for i, at in ipairs({{204,-846,120},{212,-838,145}}) do
		local key = "AlderaStories:herd:" .. i
		if not live(readData(key), "aldera_wind_herd") then
			local mob = fieldMob("aldera_wind_herd", at[1], at[2], at[3])
			if not mob then return false end
			AiAgent(mob):addObjectFlag(AI_STATIC)
			writeData(key, owner(mob))
		end
	end
	return true
end

-- A short-lived silhouette at each bend. No observer or credit depends on it.
local function glimpse(p, x, y)
	local key = "AlderaStories:figure:" .. x
	if not live(readData(key), "aldera_civilian_pale_figure") then
		local figure = fieldMob("aldera_civilian_pale_figure", x, y, -90)
		if figure then
			AiAgent(figure):addObjectFlag(AI_STATIC)
			CreatureObject(figure):setCustomObjectName("a pale figure")
			writeData(key, owner(figure))
			createEvent(1000, "AlderaStories", "fadeFigure", nil, x .. ":" .. owner(figure) .. ":" .. owner(p) .. ":0")
		end
	end
	if CreatureObject(p):getForceSensitiveSkillCount(true) > 0 or PlayerObject(CreatureObject(p):getPlayerObject()):isJedi() then
		if x == 1748 then
			tell(p, "Lio calls into the ravine. You hear her voice answer, one breath behind. Both voices are hers.")
		else
			tell(p, "You sense Lio's fear give way to relief, as if someone beside her has just taken her hand.")
		end
	end
end

function AlderaStories:fadeFigure(_, args)
	local x, id, who, age = args:match("^(%d+):(%d+):(%d+):(%d+)$")
	if not x then return end
	local key = "AlderaStories:figure:" .. x
	if readData(key) ~= tonumber(id) then return end
	local mob, p = live(tonumber(id), "aldera_civilian_pale_figure"), player(tonumber(who))
	if mob and p and tonumber(age) < 10 and SceneObject(p):getZoneName() == zone
		and SceneObject(p):getDistanceTo3d(mob) > 7 then
		createEvent(1000, self.screenplayName, "fadeFigure", nil, x .. ":" .. id .. ":" .. who .. ":" .. (tonumber(age)+1))
		return
	end
	deleteData(key)
	if mob then SceneObject(mob):destroyObjectFromWorld() end
end

local function clearWind(id)
	local key = prefix(id)
	local beast = live(readData(key .. "beast"), "aldera_wind_injured")
	deleteData(key .. "beast")
	deleteData(key .. "down")
	deleteData(key .. "deadline")
	if beast then
		AiAgent(beast):setFollowObject(nil)
		SceneObject(beast):destroyObjectFromWorld()
	end
	for i=1,2 do
		local hunter = readData(key .. i)
		if hunter ~= 0 then
			deleteData(key .. i)
			deleteData(caught(hunter))
			local mob = live(hunter, "aldera_wind_poacher")
			if mob then SceneObject(mob):destroyObjectFromWorld() end
		end
	end
end

local function rescueSeconds(id)
	return math.max(0, readData(prefix(id) .. "deadline") - getTimestamp())
end

local function resetWind(p)
	clearWind(owner(p))
	tell(p, "The thranta has gone to ground. Return to the cache. You still have your herbs and willow.")
	AlderaStories:advance(p, "wind", "net")
end

function AlderaStories:poacherDown(victim, attacker)
	if victim and attacker then
		local flag = caught(owner(victim))
		if readData(flag) == 1 then writeData(flag, 2) end
	end
	return 1
end

local function ambush(p)
	local key = prefix(owner(p))
	local pack = {}
	for i, at in ipairs({{311,-896,270},{289,-906,35}}) do
		local mob = fieldMob("aldera_wind_poacher", at[1], at[2], at[3])
		if not mob then return false end
		writeData(key .. i, owner(mob))
		writeData(caught(owner(mob)), 1)
		createObserver(OBJECTDESTRUCTION, "AlderaStories", "poacherDown", mob)
		pack[i] = mob
	end
	for _, mob in ipairs(pack) do AiAgent(mob):setDefender(p) end
	return true
end

-- Encounter IDs are volatile. A retry always gets a different animal, so an
-- old callback cannot move the new escort or remove another player's party.
function AlderaStories:checkWind(_, args)
	local id, token = args:match("^(%d+):(%d+)$")
	if not id then return end
	local key = prefix(id)
	if readData(key .. "beast") ~= tonumber(token) then return end
	local p = player(tonumber(id))
	local state = p and self:stage(p, "wind")
	if not rescue[state] then clearWind(id) return end
	local beast = live(tonumber(token), "aldera_wind_injured")
	local c = CreatureObject(p)
	if not beast or SceneObject(p):getZoneName() ~= zone or SceneObject(p):getParentID() ~= 0
		or c:isDead() or c:isRidingMount() or rescueSeconds(id) == 0
		or SceneObject(p):getDistanceTo3d(beast) > 64
		or math.abs(SceneObject(p):getWorldPositionX()-256) > 110
		or math.abs(SceneObject(p):getWorldPositionY()+872) > 100 then
		resetWind(p)
		return
	end
	if state == "poachers" then
		local down = 0
		for i=1,2 do
			local hunter = readData(key .. i)
			if readData(caught(hunter)) == 2 then
				down = down + 1
			elseif not live(hunter, "aldera_wind_poacher") then
				resetWind(p)
				return
			end
		end
		if down ~= readData(key .. "down") then
			writeData(key .. "down", down)
			mirror.count(p, windKey, state, down, 2)
		end
		if down == 2 and not c:isIncapacitated() then
			local a = AiAgent(beast)
			a:removeObjectFlag(AI_STATIONARY)
			a:addObjectFlag(AI_ESCORT)
			a:addObjectFlag(AI_FOLLOW)
			a:setFollowObject(p)
			a:setMovementState(AI_FOLLOWING)
			a:setAITemplate()
			self:advance(p, "wind", "saddle")
		end
	end
	createEvent(3000, self.screenplayName, "checkWind", nil, args)
end

function AlderaStories:checkShelter(_, args)
	local id, token, ticks = args:match("^(%d+):(%d+):(%d+)$")
	if not id or readData(storm(id)) ~= tonumber(token) then return end
	local p = player(tonumber(id))
	if not p or self:stage(p, "spirit") ~= "squall" then deleteData(storm(id)) return end
	local fire = getSceneObject(readData("AlderaStories:site:refuge"))
	local c = CreatureObject(p)
	if not fire or SceneObject(p):getZoneName() ~= zone or SceneObject(fire):getZoneName() ~= zone
		or SceneObject(p):getParentID() ~= 0 or c:isDead() or c:isRidingMount() or c:isIncapacitated()
		or SceneObject(p):getDistanceTo3d(fire) > 6 then
		tell(p, "The canvas has come loose. Return to the fire ring.")
		self:advance(p, "spirit", "refuge")
	elseif tonumber(ticks) >= 9 then
		tell(p, "The wind drops. A pale coat slips past the edge of the canvas. Blue wool flutters above the ridge.")
		glimpse(p, 2220, -1402)
		self:advance(p, "spirit", "cairn")
	else
		createEvent(1000, self.screenplayName, "checkShelter", nil, id .. ":" .. token .. ":" .. (tonumber(ticks)+1))
	end
end

function AlderaStories:recoverWild(p, story, state)
	if story == "wind" and rescue[state] and (rescueSeconds(owner(p)) == 0
		or not live(readData(prefix(owner(p)) .. "beast"), "aldera_wind_injured")) then
		resetWind(p)
		return true
	elseif story == "spirit" and state == "squall" and readData(storm(owner(p))) == 0 then
		self:advance(p, story, "refuge")
		return true
	end
	return false
end

function AlderaStories:wildProgress(p, story, state, path)
	if story == "photo" then
		local plates = state == "wide" and 0 or state == "double" and 1 or state == "detail" and 2 or 3
		mirror.count(p, W.stories.photo.key, "detail", plates, 3)
	elseif story == "wind" then
		if rescue[state] then mirror.timer(p, windKey, state, rescueSeconds(owner(p))) end
		mirror.count(p, windKey, "poachers", path.saddle and 2 or readData(prefix(owner(p)) .. "down"), 2)
	elseif state == "squall" then
		local seconds = math.max(0, readData(storm(owner(p))) + 9 - getTimestamp())
		mirror.timer(p, W.stories.spirit.key, "squall", seconds, "@quest/ground/aldera_wilderness:shelter_time")
	end
end

function AlderaStories:leaveWild(p, story, before, state)
	if before == state then return end
	if story == "wind" then
		if rescue[before] then mirror.timer(p, windKey, before, 0) end
		if state == "wind" or state == "flight" then clearWind(owner(p)) end
	elseif before == "squall" then
		deleteData(storm(owner(p)))
		mirror.timer(p, W.stories.spirit.key, "squall", 0, "@quest/ground/aldera_wilderness:shelter_time")
	end
end

function AlderaStories:wildChoice(p, name, site, choice)
	local nextState = choice[2]
	if not nextState then tell(p, choice[3]) return end
	local id = owner(p)
	if site.story == "wind" and (rescue[name] or name == "net") then
		if CreatureObject(p):isRidingMount() then tell(p, "Dismount before approaching the thranta.") return end
		local key = prefix(id)
		local beast = live(readData(key .. "beast"), "aldera_wind_injured")
		if name == "net" then
			if beast then return end
			clearWind(id)
			beast = fieldMob("aldera_wind_injured", 295, -892, 120)
			if not beast then tell(p, "The net is tangled. Try again.") return end
			AiAgent(beast):addObjectFlag(AI_NOAIAGGRO)
			AiAgent(beast):addObjectFlag(AI_STATIONARY)
			writeData(key .. "beast", owner(beast))
			writeData(key .. "deadline", getTimestamp() + rescueLimit)
			createEvent(3000, self.screenplayName, "checkWind", nil, id .. ":" .. owner(beast))
		elseif not beast or rescueSeconds(id) == 0 then
			resetWind(p)
			return
		elseif SceneObject(p):getDistanceTo3d(beast) > 14 then
			tell(p, "Wait for the thranta to catch up.")
			return
		elseif name == "tend" and not ambush(p) then
			resetWind(p)
			return
		end
	elseif name == "ribbons" then
		glimpse(p, 1748, -1460)
	elseif name == "refuge" then
		if CreatureObject(p):isRidingMount() then tell(p, "Dismount and take shelter on foot.") return end
		local token = getTimestamp()
		writeData(storm(id), token)
		createEvent(1000, self.screenplayName, "checkShelter", nil, id .. ":" .. token .. ":1")
	end
	tell(p, choice[3])
	self:advance(p, site.story, nextState)
end
