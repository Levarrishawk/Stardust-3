-- Map x, y, heading, label. Readers also carry a building ID and an optional surveyed deck height.
local W = {}
local zone, prefix = "moraband", "MorabandMinistry:"
local terminal = "object/tangible/furniture/all/frn_all_data_terminal_free_s2.iff"
W.posts = {
	kess   = {-1718,-655, 105,"Kess Varo"},
	ct     = {-1715,-656, -65,"CT-212"},
	loader = {-1722,-656, 175,"Freight Loader"},
	power  = {-1725,-657,70,"Freight Power Droid"},
	eleth  = {-1710,-669,  70,"Eleth Kor"},
	bray   = {-1707,-668,-110,"Bray Terex"},
	clerk  = {-1730,-664,  90,"Stores Clerk"},
	tech   = {-1727,-664, -90,"Dust Technician"},
	omor   = {-1740,-669,  85,"Omor Rikan"},
	reltha = {-1737,-669, -95,"Reltha Aiden"},
	mouse  = {-1738,-665,  90,"Records Courier"},
	bex    = {-1679,-686, -90,"Bex Delata"},
	taelan = {-1682,-686,  90,"Taelan Delar"},
	orderly= {-1686,-696,25,"Expedition Orderly"},

	freight   = {-1718,-659,0,"Freight scales", 42000087},
	sadow     = {-1497,-656,155,"Naga Sadow", 42000041, 12.7024},
	hord      = {-1323,-583,162,"Tulak Hord", 42000044, 12.7024},
	reliquary = {-1453,-948,346,"Sith Reliquary", 42000015, 12.03},
	ragnos    = {-1419,-1192,335,"Marka Ragnos", 42000001, 12.7024},
	pall      = {-1169,-1019,162,"Ajunta Pall", 42000038, 12.7024},
	xoxaan    = {-1230,-833,353,"Temple of XoXaan", 42000004, 14.03},
	bane      = {-1362,-744,259,"Darth Bane", 42000203, 12.5},
	academy   = {-1198,-1224,227,"Academy forecourt", 42000027, 13}
}

local function outside(o)
	return o and SceneObject(o):getZoneName()==zone and SceneObject(o):getParentID()==0
end

local function matches(o, key)
	if not outside(o) then return false end
	if W.posts[key][5] then return SceneObject(o):getTemplateObjectPath()==terminal end
	return SceneObject(o):isAiAgent() and AiAgent(o):getCreatureTemplateName()=="mora_ministry_"..key
		and not CreatureObject(o):isDead()
end

local function post(key)
	local id = readData(prefix..key)
	local o = id~=0 and getSceneObject(id)
	if matches(o,key) then return o end
end

function W.identify(p, o)
	if not outside(p) or not outside(o) or not SceneObject(p):isPlayerCreature()
		or CreatureObject(p):isIncapacitated() or CreatureObject(p):isDead()
		or not CreatureObject(p):getPlayerObject() or SceneObject(p):getDistanceTo3d(o)>7 then return end
	local id = SceneObject(o):getObjectID()
	for key in pairs(W.posts) do
		if readData(prefix..key)==id and matches(o,key) then return key end
	end
end

local trails = {loader={-1720,-656}, mouse={-1731,-665}}
local function place(key,d)
	if post(key) then return end
	if d[5] then
		local building = getSceneObject(d[5])
		if not outside(building) or not SceneObject(building):isBuildingObject() then return end
	end
	local x,y = d[1],d[2]
	-- Raised tomb aprons can have terrain underneath or masonry overhead.
	local height = d[6] or getWorldFloor(x,y,zone)
	if not height or height==0 then return end
	local o
	if d[5] then
		o = spawnSceneObject(zone,terminal,x,height,y,0,math.rad(d[3]))
	else
		o = spawnMobile(zone,"mora_ministry_"..key,0,x,height,y,d[3],0)
	end
	if not matches(o,key) then
		if o then SceneObject(o):destroyObjectFromWorld() end
		printLuaError("MorabandMinistry: could not place "..key)
		return
	end
	if d[5] then
		SceneObject(o):setCustomObjectName("Ministry reader - "..d[4])
		SceneObject(o):setObjectMenuComponent("MorabandReaderMenu")
	elseif not trails[key] then
		AiAgent(o):addObjectFlag(AI_STATIONARY)
	end
	writeData(prefix..key,SceneObject(o):getObjectID())
end

local exchanges = {
	{"kess","I've turned it over. Weigh it again.","ct","I am pleased to report the reverse weighs exactly the same."},
	{"tech","You've labelled this bag 'outside'.","clerk","It's the sample from inside I can't account for."},
	{"omor","Who else has read this?","reltha","Do you count the droid?"},
	{"bex","Did you bring the new brace?","taelan","The brace is fine. Find me a replacement cliff."},
	{"loader","Inbound, six cases of plaster. Outbound, six cases of plaster.","kess","Outbound is archaeology. Different rate."},
	{"bray","Do you want this bag of sweepings?","eleth","You put my best find last season in a bag like that."}
}

local function audience(o)
	if not o or CreatureObject(o):isInCombat() then return false end
	for _,p in ipairs(SceneObject(o):getPlayersInRange(16) or {}) do
		if outside(p) and not CreatureObject(p):isDead() then return true end
	end
	return false
end

function W.start(s)
	if not isZoneEnabled(zone) then return end
	local run = readData(prefix.."run")+1
	writeData(prefix.."run",run)
	s:shift(nil,tostring(run))
end

function W.shift(s,_,token)
	if tonumber(token)~=readData(prefix.."run") or not isZoneEnabled(zone) then return end
	local tick = readData(prefix.."tick")
	writeData(prefix.."tick",tick+1)
	if tick%4==0 then
		for key,d in pairs(W.posts) do place(key,d) end
	end
	for key,away in pairs(trails) do
		local o = post(key)
		if audience(o) and not CreatureObject(o):getConversationSession() then
			local point = tick%2==0 and away or W.posts[key]
			local z = getWorldFloor(point[1],point[2],zone)
			if z and z~=0 then
				local ai = AiAgent(o)
				ai:clearPatrolPoints()
				ai:clearCurrentPath()
				ai:setMovementState(AI_PATROLLING)
				ai:setNextPosition(point[1],z,point[2],0)
				ai:executeBehavior()
			end
		end
	end
	local scene = exchanges[math.floor(tick/4)%#exchanges+1]
	local speaker = post(scene[1])
	if audience(speaker) then
		CreatureObject(speaker):doAnimation(tick%2==0 and "check_wrist_device" or "manipulate_medium")
		if tick%4==0 and post(scene[3]) then
			spatialChat(speaker,scene[2])
			createEvent(3500,s.screenplayName,"reply",nil,token)
		end
	end
	createEvent(18000,s.screenplayName,"shift",nil,token)
end

function W.reply(s,_,token)
	if tonumber(token)~=readData(prefix.."run") or not isZoneEnabled(zone) then return end
	local scene = exchanges[math.floor((readData(prefix.."tick")-1)/4)%#exchanges+1]
	local a,b = post(scene[1]),post(scene[3])
	if a and audience(b) and SceneObject(a):getDistanceTo3d(b)<=8 then spatialChat(b,scene[4]) end
end

return W
