-- Map X, map Y, heading, marker label, optional prop, optional interior cell.
local V = {}
local zone, prefix = "moraband", "MorabandDreshdae:"
local panel = "all/frn_all_data_terminal_free_s2"
V.places = {
	eda={1072,-5316,42,"Eda Noll"},
	porter={1073,-5314,207,"Freight porter"},
	tovan={1109,-5311,95,"Tovan Varo"},
	apprentice={1112,-5311,-85,"Stonecutting apprentice"},
	vossik={1094,-5306,150,"Vossik"},
	dorun={1091,-5310,35,"Dorun Bek"},
	jessa={1095,-5290,-42,"Jessa Rinn"},
	power={1097,-5292,-90,"Battered power droid"},
	miren={1088,-5295,-40,"Miren Sol"},
	nemi={1086,-5292,140,"Nemi Fen"},
	pell={1084,-5274,-40,"Pell Orro"},
	siv={2.8,-7.4,80,"Siv - The Seventh Cup",nil,42000304},
	ula={-7.75,-1.15,115,"Ula - The Seventh Cup",nil,42000304},
	house={6.65,-7.4,270,"Household droid",nil,42000304},

	bowl={1106,-5289,0,"North gate water bowl","decorative/plain_bowl"},
	first={1078,-5275,180,"Harvester 1 - outlet",panel},
	second={1103,-5237,180,"Harvester 2 - outlet",panel},
	east={1161,-5338,-90,"Harvester 4 - return",panel},
	skid={951,-5341,90,"Freight skid - western field","plain/plain_chest_s01"},
	south={1114,-5376,0,"South gate survey post",panel},
	channel={1117,-5431,0,"Channel - survey kit","decorative/basket_closed"},
	landing={1026,-5403,30,"Old shuttle landing - luggage","cheap/chest_s01"},
	kitchen={990,-5422,90,"Hotel kitchen - stove","decorative/portable_stove"}
}
-- Give the two small props a visible support. Either object opens the same inspection.
local supports = {bowl="waterTable", kitchen="stoveTable"}
local surfaces = {}
for site,key in pairs(supports) do
	local d=V.places[site]
	V.places[key]={d[1],d[2],d[3],d[4].." - table","tatooine/frn_tato_table_small_style_01"}
	surfaces[key]=site
end

local function matches(o,key)
	local d = V.places[key]
	if not d or not o or SceneObject(o):getZoneName()~=zone or SceneObject(o):getParentID()~=(d[6] or 0) then return false end
	if d[5] then return SceneObject(o):getTemplateObjectPath()=="object/tangible/furniture/"..d[5]..".iff" end
	return SceneObject(o):isAiAgent() and AiAgent(o):getCreatureTemplateName()=="dreshdae_"..key
		and not CreatureObject(o):isDead()
end

local function find(key)
	local id = readData(prefix..key)
	local o = id~=0 and getSceneObject(id)
	if matches(o,key) then return o end
end

function V.identify(p,o)
	if not p or not o or not SceneObject(p):isPlayerCreature() or not CreatureObject(p):getPlayerObject()
		or CreatureObject(p):isDead() or CreatureObject(p):isIncapacitated() or SceneObject(p):getZoneName()~=zone
		or SceneObject(p):getParentID()~=SceneObject(o):getParentID() or SceneObject(p):getDistanceTo3d(o)>7 then return end
	local id = SceneObject(o):getObjectID()
	for key in pairs(V.places) do
		if readData(prefix..key)==id and matches(o,key) then return surfaces[key] or key end
	end
end

local function place(key,d)
	if find(key) then return end
	local cell = d[6]
	if cell then
		local c = getSceneObject(cell)
		if not c or not SceneObject(c):isCellObject() or SceneObject(c):getParentID()~=42000302 then return end
	end
	local h
	if supports[key] then
		local tableKey=supports[key]
		place(tableKey,V.places[tableKey])
		local base=find(tableKey)
		if not base then return end
		h=SceneObject(base):getPositionZ()+0.623
	else
		h=cell and 0.41 or getWorldFloor(d[1],d[2],zone)
	end
	if not h or h==0 then return end
	local o
	if d[5] then
		o = spawnSceneObject(zone,"object/tangible/furniture/"..d[5]..".iff",d[1],h,d[2],0,math.rad(d[3]))
	else
		o = spawnMobile(zone,"dreshdae_"..key,0,d[1],h,d[2],d[3],cell or 0)
	end
	if not matches(o,key) then
		if o then SceneObject(o):destroyObjectFromWorld() end
		printLuaError("MorabandDreshdae: could not place "..key)
		return
	end
	if d[5] then
		SceneObject(o):setCustomObjectName(d[4])
		SceneObject(o):setObjectMenuComponent("DreshdaeVillageMenu")
	else
		AiAgent(o):addObjectFlag(AI_STATIONARY)
	end
	writeData(prefix..key,SceneObject(o):getObjectID())
end

local scenes = {
	{"porter","How much for the water?","eda","Nothing. Bring the cup back."},
	{"apprentice","You said square.","tovan","I was hoping for all six sides."},
	{"jessa","There. Hear the whistle?","nemi","That's our kettle."},
	{"house","Has he paid?","siv","Twice. Don't wake him."},
	{"dorun","Is it genuine?","vossik","The case certainly is."}
}

local function audience(o)
	if not o or CreatureObject(o):getConversationSession() or CreatureObject(o):isInCombat() then return false end
	for _,p in ipairs(SceneObject(o):getPlayersInRange(16) or {}) do
		if SceneObject(p):getParentID()==SceneObject(o):getParentID() and not CreatureObject(p):isDead() then return true end
	end
	return false
end

function V.start(s)
	if not isZoneEnabled(zone) then return end
	local run = readData(prefix.."run")+1
	writeData(prefix.."run",run)
	s:shift(nil,tostring(run))
end

function V.shift(s,_,token)
	if tonumber(token)~=readData(prefix.."run") or not isZoneEnabled(zone) then return end
	for key,d in pairs(V.places) do place(key,d) end
	local tick = readData(prefix.."tick")
	writeData(prefix.."tick",tick+1)
	local scene = scenes[tick%#scenes+1]
	local a,b = find(scene[1]),find(scene[3])
	if audience(a) and audience(b) then
		CreatureObject(a):doAnimation("manipulate_medium")
		spatialChat(a,scene[2])
		createEvent(3500,s.screenplayName,"reply",nil,token)
	end
	createEvent(53000,s.screenplayName,"shift",nil,token)
end

function V.reply(s,_,token)
	if tonumber(token)~=readData(prefix.."run") or not isZoneEnabled(zone) then return end
	local scene = scenes[(readData(prefix.."tick")-1)%#scenes+1]
	local b = find(scene[3])
	if audience(b) then spatialChat(b,scene[4]) end
end

-- A missed turn or disconnect switches to the same saved stops without an escort.
local function walkingKey(owner) return prefix.."walk:"..owner end
local function walker(owner)
	local id = readData(walkingKey(owner))
	local o = id~=0 and getSceneObject(id)
	if o and SceneObject(o):isAiAgent() and AiAgent(o):getCreatureTemplateName()=="dreshdae_walker" then return o end
end

local function dismiss(owner)
	local o = walker(owner)
	deleteData(walkingKey(owner))
	if o then
		AiAgent(o):setFollowObject(nil)
		SceneObject(o):destroyObjectFromWorld()
	end
end

function V.finishWalk(p)
	dismiss(SceneObject(p):getObjectID())
end

function V.walk(p)
	local owner = SceneObject(p):getObjectID()
	if walker(owner) then return end
	local h = getWorldFloor(1112,-5384,zone)
	local o = not CreatureObject(p):isRidingMount() and h and h~=0 and spawnMobile(zone,"dreshdae_walker",0,1112,h,-5384,0,0)
	if not o then
		CreatureObject(p):sendSystemMessage("Ula will meet you at the old landing. Keep the kettle upright.")
		return
	end
	local id = SceneObject(o):getObjectID()
	writeData(walkingKey(owner),id)
	local ai = AiAgent(o)
	ai:removeObjectFlag(AI_STATIONARY)
	ai:addObjectFlag(AI_NOAIAGGRO)
	ai:addObjectFlag(AI_ESCORT)
	ai:addObjectFlag(AI_FOLLOW)
	ai:setFollowObject(p)
	ai:setMovementState(AI_FOLLOWING)
	ai:setAITemplate()
	createEvent(4000,"MorabandDreshdae","checkWalk",nil,owner..":"..id..":0")
end

function V.checkWalk(s,_,args)
	local owner,id,ticks = args:match("^(%d+):(%d+):(%d+)$")
	if not owner or readData(walkingKey(owner))~=tonumber(id) then return end
	local p = getSceneObject(tonumber(owner))
	local ghost = p and SceneObject(p):isPlayerCreature() and CreatureObject(p):getPlayerObject()
	local o = walker(owner)
	if not ghost or not PlayerObject(ghost):isOnline() or not o or not isZoneEnabled(zone)
		or SceneObject(p):getZoneName()~=zone or SceneObject(p):getParentID()~=0 or CreatureObject(p):isDead()
		or CreatureObject(p):isRidingMount() or CreatureObject(o):isDead() or tonumber(ticks)>=225
		or math.abs(SceneObject(p):getWorldPositionX()-1050)>100 or math.abs(SceneObject(p):getWorldPositionY()+5400)>55
		or SceneObject(p):getDistanceTo3d(o)>36 then
		dismiss(owner)
		if ghost and PlayerObject(ghost):isOnline() then CreatureObject(p):sendSystemMessage("Ula will meet you at the next stop.") end
		return
	end
	createEvent(4000,s.screenplayName,"checkWalk",nil,owner..":"..id..":"..(tonumber(ticks)+1))
end

return V
