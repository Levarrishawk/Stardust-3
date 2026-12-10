-- The church owns the residents. Only world initialization may create them.
NabooParish = ScreenPlay:new {
	screenplayName = "NabooParish", numberOfActs = 1,
	building = 9895361, cell = 9895362, firstChair = 1493985000,
}
registerScreenPlay("NabooParish", true)

local P = NabooParish
local chairState = SITTINGONCHAIR or 0x80000
-- frn_all_eleg_chair_s02's "foot" hardpoint is +0.723486 along its local forward axis.
-- All sanctuary chairs face -Y. A late arrival gets only the NPC transform, without
-- the client's live sit alignment. Keep this in sync with SitServerCommand.
local chairFoot = .723486
local roles = {"priest", "lector", "acolyte"}
local seats = {50, 46, 32, 28, 8, 16, 52, 38, 34, 20, 10, 4}
local homes = {priest = {0,-19.65,0}, lector = {-4.75,-15.25,20}, acolyte = {4.75,-15.25,-20}}
for i, index in ipairs(seats) do
	local key = string.format("parish%02d",i)
	table.insert(roles,key)
	homes[key] = index
end
local function get(key) return readData("NabooParish:" .. key) end
local function set(key,value) writeData("NabooParish:" .. key,value) end
local function oid(p) return SceneObject(p):getObjectID() end
local function height(y) return .855225 + .45 * math.min(1,math.max(0,(-y-12)/4)) end

function P:room()
	local b, cell = getSceneObject(self.building), getSceneObject(self.cell)
	if b and cell and SceneObject(b):isBuildingObject() and SceneObject(cell):isCellObject()
		and SceneObject(b):getZoneName() == "naboo" and SceneObject(cell):getParentID() == self.building
		and SceneObject(b):getTemplateObjectPath() == "object/building/naboo/stardust_naboo_church.iff"
		and BuildingObject(b):getNamedCell("sanctuary") == cell then return cell end
end

local chairCount = 60
local chairTemplate = "object/tangible/furniture/rustic/chair_rustic_s01.iff"
local function chair(index)
	local p = getSceneObject(P.firstChair + index)
	if not p then return nil,"missing" end
	if SceneObject(p):getParentID() ~= P.cell then return nil,"wrong cell" end
	if SceneObject(p):getTemplateObjectPath() ~= chairTemplate then return nil,"wrong template" end
	return p
end

-- Report the layout once. A bad furniture record must not disable the parish clock.
local function checkChairs()
	local valid, issues, first = 0, {}, {}
	for i = 0,chairCount-1 do
		local seat,reason = chair(i)
		if seat then
			valid = valid+1
		else
			issues[reason] = (issues[reason] or 0)+1
			first[reason] = first[reason] or (P.firstChair+i)
		end
	end
	if valid == chairCount then return end
	local details = {}
	for _,reason in ipairs({"missing","wrong cell","wrong template"}) do
		if issues[reason] then
			table.insert(details,issues[reason] .. " " .. reason .. " (first ID " .. first[reason] .. ")")
		end
	end
	print("[NabooParish] " .. valid .. "/" .. chairCount .. " sanctuary chairs valid. " ..
		table.concat(details,", ") .. ". Using available seats and side aisles. Check snapshot/naboo.ws and server TRE priority.")
end

local function matches(p,key)
	return p and SceneObject(p):isAiAgent() and SceneObject(p):getParentID() == P.cell
		and AiAgent(p):getCreatureTemplateName() == "naboo_parish_" .. key
end

function P:actor(key)
	local id = get("id:" .. key)
	if id == 0 then return end
	local p = getSceneObject(id)
	if matches(p,key) then return p end
end

-- Use the snapshot transforms, leaving a player's seat alone even on a return from Communion.
local function chooseSeat(cell,key)
	local used = {}
	for _, other in ipairs(roles) do
		if key ~= other then used[get("seat:" .. other)] = true end
	end
	local people = {}
	for i = 0, SceneObject(cell):getContainerObjectsSize()-1 do
		local p = SceneObject(cell):getContainerObject(i)
		if p and SceneObject(p):isPlayerCreature() and CreatureObject(p):hasState(chairState) == 1 then
			table.insert(people,p)
		end
	end
	local function free(index)
		if used[P.firstChair + index] then return end
		local seat = chair(index)
		if not seat then return end
		for _, player in ipairs(people) do
			if SceneObject(player):getDistanceTo3d(seat) < .55 then return end
		end
		return seat
	end
	local seat = free(homes[key])
	if not seat then
		for i = 0,chairCount-1 do
			seat = free(i)
			if seat then break end
		end
	end
	set("seat:" .. key,seat and oid(seat) or 0)
	if seat then
		local obj = SceneObject(seat)
		return {obj:getPositionX(),obj:getPositionY()-chairFoot,180,obj:getPositionZ()}
	end
	-- No verified free chair. Stand in a distinct place along the side aisle.
	local n = tonumber(key:sub(7))
	return {n%2 == 0 and 6.3 or -6.3, 9 - math.ceil(n/2)*3, 180}
end

local function home(cell,key)
	if type(homes[key]) == "number" then return chooseSeat(cell,key) end
	return homes[key]
end

local function posture(p,mode,key)
	local c = CreatureObject(p)
	local sit = mode == "sit" and get("seat:" .. key) ~= 0
	if sit then
		if c:hasState(chairState) ~= 1 then c:setState(chairState) end
	else
		if c:hasState(chairState) == 1 then c:clearState(chairState) end
		local target = mode == "kneel" and CROUCHED or UPRIGHT
		if c:getPosture() ~= target then c:setPosture(target) end
	end
end

local function park(cell,p,point)
	local x,y,dir = point[1],point[2],point[3]
	local z = point[4] or height(y)
	local ai = AiAgent(p)
	ai:clearPatrolPoints()
	ai:clearCurrentPath()
	ai:setMovementState(AI_OBLIVIOUS)
	ai:addObjectFlag(AI_STATIONARY)
	ai:setHomeLocation(x,z,y,cell)
	local obj = SceneObject(p)
	local dx,dy = obj:getPositionX()-x,obj:getPositionY()-y
	local tolerance = point[4] and .005 or .05
	if dx*dx+dy*dy > tolerance*tolerance or math.abs(obj:getPositionZ()-z) > tolerance then
		-- A visitor may have vacated the resident's usual chair since setup.
		if CreatureObject(p):hasState(chairState) == 1 then posture(p,"stand") end
		obj:teleport(x,z,y,P.cell)
	end
	obj:updateDirection(math.rad(dir))
end

local function cancel(key)
	local serial = get("move:" .. key)+1
	set("move:" .. key,serial)
	return serial
end

function P:rest(cell)
	for _,key in ipairs(roles) do
		cancel(key)
		local p = self:actor(key)
		if p then
			posture(p,"stand",key)
			park(cell,p,home(cell,key))
			posture(p,"sit",key)
		end
	end
end

function P:speak(voice,text)
	if voice ~= "congregation" then
		local speaker = self:actor(voice)
		if not speaker then error("missing speaker " .. voice) end
		spatialChatInCell(speaker,text,"say")
		return
	end

	-- Resolve everyone before sending the first reply. Only the pews join in.
	local speakers = {}
	for i = 4,#roles do
		local speaker = self:actor(roles[i])
		if not speaker then error("missing speaker " .. roles[i]) end
		table.insert(speakers,speaker)
	end
	for _,speaker in ipairs(speakers) do
		spatialChatInCell(speaker,text,"say")
	end
end

function P:ready()
	for _,key in ipairs(roles) do
		if not self:actor(key) then return false end
	end
	return true
end

local function populate(cell)
	checkChairs()
	local found = {}
	for i = 0, SceneObject(cell):getContainerObjectsSize()-1 do
		local p = SceneObject(cell):getContainerObject(i)
		if p and SceneObject(p):isAiAgent() then
			local key = AiAgent(p):getCreatureTemplateName():match("^naboo_parish_(.+)$")
			if key and homes[key] then
				if found[key] then return false,"duplicate resident " .. key end
				found[key] = p
			end
		end
	end
	for _,key in ipairs(roles) do
		local id = get("id:" .. key)
		local old = id ~= 0 and getSceneObject(id)
		if old and old ~= found[key] then return false,"misplaced resident " .. key end
		set("seat:" .. key,0)
	end
	for _,key in ipairs(roles) do
		local p = found[key]
		if not p then
			local point = home(cell,key)
			p = spawnMobile("naboo","naboo_parish_" .. key,0,point[1],point[4] or height(point[2]),point[2],point[3],P.cell)
		end
		if not matches(p,key) then return false,"cannot bind " .. key end
		set("id:" .. key,oid(p))
		if key == "priest" then SceneObject(p):setObjectMenuComponent("NabooMassMenu") end
	end
	P:rest(cell)
	return true
end

function P:start()
	if not isZoneEnabled("naboo") then return end
	local cell = self:room()
	if not cell then
		print("[NabooParish] Sanctuary not loaded. Verify the Naboo snapshot and portal layout.")
		return
	end
	createEvent(1,self.screenplayName,"initialize",cell,"")
end

function P:initialize(cell)
	if not cell or cell ~= self:room() or NabooMass:active() then return end
	local ok,reason = populate(cell)
	if not ok then print("[NabooParish] " .. reason) return end
	print("[NabooParish] Father Elias Vale and 14 other permanent residents ready.")
	NabooMass:arm(cell)
end

-- A deadline completes a blocked walk or a walk while AI is sleeping in an empty room.
-- A new destination, stop or reset invalidates the previous arrival.
local stations = {
	entry = {0,9.8,180}, cross = {0,8.1,180}, chancel = {0,-15.65,0},
	assist = {2.6,-15.35,-25}, lectern = {-3.495,-17.42,0}, pulpit = {3.495,-17.48,0},
	altar = {0,-19.65,0}, side = {2.9,-19.5,-65}, rail = {0,-14.75,180},
	leave = {0,8,0}, lead = {0,9.65,0},
	door = {0,2.6,180}, doorLead = {0,.9,180},
	aisle = {0,-6.2,180}, aisleLead = {0,-7.9,180},
	basin = {0,-14.65,180},
}

local function walk(cell,key,dest,ms)
	local p = P:actor(key)
	if not p then error("missing " .. key) end
	local point = stations[dest] or home(cell,key)
	posture(p,"stand",key)
	local ai = AiAgent(p)
	ai:removeObjectFlag(AI_STATIONARY)
	ai:clearPatrolPoints()
	ai:clearCurrentPath()
	ai:setMovementState(AI_PATROLLING)
	ai:setNextPosition(point[1],point[4] or height(point[2]),point[2],P.cell)
	ai:executeBehavior()
	local token = key .. "/" .. cancel(key) .. "/" .. dest
	createEvent(ms,P.screenplayName,"arrive",cell,token)
end

function P:arrive(cell,token)
	local key,serial,dest = token:match("^(%w+)/(%d+)/(%w+)$")
	if not key or not cell or cell ~= self:room() or get("move:" .. key) ~= tonumber(serial) then return end
	local p = self:actor(key)
	if not p then return end
	cancel(key)
	park(cell,p,stations[dest] or home(cell,key))
	if dest == "return" then posture(p,"kneel",key) end
	if dest == "rest" then posture(p,"sit",key) end
end

function P:stage(cell,cue,previous,following)
	local part,mode,recipient = cue[2],cue[5],cue[6]
	if mode and mode ~= "approach in turn" then
		if mode == "stand" or mode == "kneel" then
			for i = 2,3 do
				local p = self:actor(roles[i])
				if not p then error("missing " .. roles[i]) end
				posture(p,mode,roles[i])
			end
		end
		for i = 4,#roles do
			local key = roles[i]
			local p = self:actor(key)
			if not p then error("missing " .. key) end
			if mode == "sit" then park(cell,p,home(cell,key)) end
			posture(p,mode,key)
		end
	end
	if part == previous and not recipient then return end
	if part == "preparation" then
		walk(cell,"priest","entry",26000)
		walk(cell,"acolyte","cross",24000)
	elseif part == "entrance" then
		walk(cell,"acolyte","assist",24500)
		walk(cell,"priest","chancel",27000)
	elseif part == "candle_door" or part == "candle_aisle" then
		local dest = part:sub(8)
		walk(cell,"acolyte",dest .. "Lead",8700)
		walk(cell,"priest",dest,9200)
	elseif part == "candle_chancel" then
		walk(cell,"acolyte","assist",8900)
		walk(cell,"priest","chancel",9600)
	elseif part == "friday_silence" or part == "ash_silence" or part == "mandatum" or part == "miserere" then
		posture(self:actor("priest"),"kneel","priest")
	elseif part == "friday_opening" or part == "ash_prayer" or part == "pardon" then
		posture(self:actor("priest"),"stand","priest")
	elseif part == "basin" then
		walk(cell,"acolyte","basin",6500)
	elseif part == "towel" then
		posture(self:actor("priest"),"stand","priest")
		walk(cell,"acolyte","assist",6500)
	elseif part == "dust" then
		CreatureObject(self:actor("priest")):doAnimation("manipulate_medium")
	elseif part == "lessons" then
		walk(cell,"lector","lectern",8200)
	elseif part == "gospel" then
		walk(cell,"lector","home",8300)
		walk(cell,"priest","pulpit",9300)
	elseif part == "creed" or part == "chancel" then
		walk(cell,"priest","chancel",7500)
	elseif part == "intercessions" or part == "solemn" then
		walk(cell,"lector","lectern",6000)
	elseif part == "confession_invitation" or part == "cross" then
		walk(cell,"lector","home",7500)
	elseif part == "confession" then
		posture(self:actor("priest"),"kneel","priest")
	elseif part == "absolution" then
		posture(self:actor("priest"),"stand","priest")
	elseif part == "exchange" then
		for _,key in ipairs(roles) do
			local p = self:actor(key)
			if p then CreatureObject(p):doAnimation("bow") end
		end
	elseif part == "presentation" then
		walk(cell,"priest","altar",18000)
		walk(cell,"acolyte","side",15000)
	elseif part == "bread" or part == "cup" then
		CreatureObject(self:actor("priest")):doAnimation("manipulate_medium")
	elseif part == "communion" or part == "ashes" then
		if not recipient then
			walk(cell,"priest","chancel",11000)
		elseif recipient == "return" then
			local key = roles[get("recipient")]
			if not key then error("no communicant") end
			local travel = get("travel")
			walk(cell,key,"return",travel)
			set("recipient",0)
			-- Earlier returns overlap the next approach. Let the last person reach the pew before the collect.
			if following and (following[2] == "spiritual_communion" or following[2] == "miserere") then
				return math.max(cue[1],travel+500)
			end
		else
			local p = self:actor(recipient)
			if not p then error("missing communicant " .. recipient) end
			for i,key in ipairs(roles) do
				if key == recipient then set("recipient",i) break end
			end
			-- Allow people in the back rows time to reach the rail.
			local distance = math.abs(SceneObject(p):getPositionY()+14.75) + math.abs(SceneObject(p):getPositionX())
			local travel = math.max(3500,math.ceil(distance*650))
			set("travel",travel)
			walk(cell,recipient,"rail",travel)
			return travel+500
		end
	elseif part == "recessional" then
		walk(cell,"acolyte","lead",24500)
		walk(cell,"priest","leave",27000)
	elseif part == "parish" then
		walk(cell,"priest","rest",28000)
		walk(cell,"acolyte","rest",26500)
		walk(cell,"lector","rest",5000)
		for i = 4,#roles do
			local key = roles[i]
			createEvent((i-3)*3200,self.screenplayName,"arrive",cell,key .. "/" .. cancel(key) .. "/rest")
		end
	end
end
