-- Interior X, map Y, heading. Only the foyer is in the first cell.
local W=require("screenplays.moraband.outpost")
local R={}
local building,zone,prefix=42000044,"moraband","MorabandHord:"
local function post(room,x,y,heading,label,model,floor)
	floor=floor or -1.2976
	return {cell=building+room,x=x,y=y,floor=floor,heading=heading,label=label,
		path=model and "object/tangible/furniture/all/frn_all_"..model..".iff"}
end

R.posts={
	brek=post(1,2.6,37.6,250,"Brek Talo"),
	upper=post(1,2.6,35.65,270,"A - Upper safety line","toolchest_med_s01"),
	viewer=post(2,2,21.5,270,"B - Line viewer","data_terminal_free_s1"),
	wheel=post(2,-21.75,34.55,180,"C - Survey wheel case","toolchest_med_s01"),
	drums=post(2,20.5,4.4,90,"D - Expedition belay","toolchest_lg_s01",-5.2976),
	chapel=post(2,23.65,-16,270,"E - Camera rig controls","data_terminal_free_s1",-5.2976),
	arena=post(2,9.05,7.65,215,"F - Arena optical set","data_terminal_free_s2",-5.2976),
	stone=post(2,-20.4,1.35,270,"G - Stone lid rubbings","table_s03",-5.2976),
	gold=post(2,-20.55,-13.9,270,"H - Gilded row viewer","data_terminal_free_s2",-8.2976),
	urns=post(2,-23.75,-27.85,45,"I - Uncropped exposures","toolchest_med_s01",-8.2976),
	guard=post(2,2.2,-26.8,270,"J - Guard sight","data_terminal_free_s1",-8.2976)
}

local function validCell(d)
	local b=getSceneObject(building)
	local c=getSceneObject(d.cell)
	return b and SceneObject(b):isBuildingObject() and SceneObject(b):getZoneName()==zone
		and SceneObject(b):getTemplateObjectPath()=="object/building/moraband/valley_blueleaf_ne.iff"
		and c and SceneObject(c):isCellObject() and SceneObject(c):getParentID()==building
end

local function matches(o,k,d)
	if not o then return false end
	local s=SceneObject(o)
	if s:getParentID()~=d.cell or s:getZoneName()~=zone then return false end
	if d.path then
		return s:getTemplateObjectPath()==d.path and math.abs(s:getPositionX()-d.x)<0.3
			and math.abs(s:getPositionY()-d.y)<0.3 and math.abs(s:getPositionZ()-d.floor)<0.3
	end
	return s:isAiAgent() and not CreatureObject(o):isDead() and AiAgent(o):getCreatureTemplateName()=="mora_hord_"..k
end

local function current(k)
	local id=readData(prefix..k)
	local o=id~=0 and getSceneObject(id)
	if matches(o,k,R.posts[k]) then return o end
end

function R.identify(p,o)
	if not p or not o or not isZoneEnabled(zone) or not SceneObject(p):isPlayerCreature()
		or not CreatureObject(p):getPlayerObject() or CreatureObject(p):isDead() or CreatureObject(p):isIncapacitated()
		or SceneObject(p):getZoneName()~=zone then return end
	local parent=SceneObject(p):getParentID()
	if parent==0 then
		local k=W.identify(p,o)
		if k=="taelan" or k=="hord" then return k end
		return
	end
	if parent~=SceneObject(o):getParentID() or SceneObject(p):getDistanceTo3d(o)>4 then return end
	local id=SceneObject(o):getObjectID()
	for k,d in pairs(R.posts) do
		if d.cell==parent and readData(prefix..k)==id and validCell(d)
			and math.abs(SceneObject(p):getPositionZ()-d.floor)<1.2 and matches(o,k,d) then return k end
	end
end

local function place(k,d)
	if not validCell(d) or current(k) then return end
	local o
	if d.path then o=spawnSceneObject(zone,d.path,d.x,d.floor,d.y,d.cell,math.rad(d.heading))
	else o=spawnMobile(zone,"mora_hord_"..k,0,d.x,d.floor,d.y,d.heading,d.cell) end
	if not matches(o,k,d) then
		if o then SceneObject(o):destroyObjectFromWorld() end
		printLuaError("MorabandHord: could not place "..k)
		return
	end
	if d.path then
		SceneObject(o):setCustomObjectName(d.label)
		SceneObject(o):setObjectMenuComponent("MorabandHordMenu")
	else AiAgent(o):addObjectFlag(AI_STATIONARY) end
	writeData(prefix..k,SceneObject(o):getObjectID())
end

local lines={
	"There's a draught on this line. Hold it still a moment.",
	"Sand in a lens sounds exactly like sand in a knee.",
	"Left at the landing. The way straight down is quicker than you want."
}

function R.start(s)
	if not isZoneEnabled(zone) then return end
	local token=readData(prefix.."run")+1
	writeData(prefix.."run",token)
	s:shift(nil,tostring(token))
end

function R.shift(s,_,token)
	if not isZoneEnabled(zone) or tonumber(token)~=readData(prefix.."run") then return end
	for k,d in pairs(R.posts) do place(k,d) end
	createEvent(73000,s.screenplayName,"shift",nil,token)
	local o=current("brek")
	if not o or not validCell(R.posts.brek) or CreatureObject(o):isInCombat() or CreatureObject(o):getConversationSession() then return end
	local nearby=false
	for _,p in ipairs(SceneObject(o):getPlayersInRange(10) or {}) do
		if SceneObject(p):getParentID()==building+1 and not CreatureObject(p):isDead() then
			if CreatureObject(p):getConversationSession() then return end
			nearby=true
		end
	end
	if nearby then
		local i=readData(prefix.."tick")%#lines+1
		writeData(prefix.."tick",i)
		CreatureObject(o):doAnimation("manipulate_medium")
		spatialChat(o,lines[i])
	end
end
return R
