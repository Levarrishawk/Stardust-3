-- Local map X, map Y and elevation. Keep the two door lanes and both ramps clear.
local W=require("screenplays.moraband.outpost")
local R={}
local building,zone,prefix=42000203,"moraband","MorabandBane:"
local function post(room,x,y,heading,label,model,floor)
	return {cell=building+room,x=x,y=y,floor=floor or 0,heading=heading,label=label,
		path=model and "object/tangible/furniture/all/frn_all_"..model..".iff"}
end
R.posts={
	A=post(1,-13.95,12,270,"A - Standing threshold","toolchest_med_s01"),
	B=post(2,13.95,12,90,"B - Kneeling threshold","toolchest_med_s01"),
	C=post(3,0,5.7,180,"C - Paired rings and field case","data_terminal_free_s1"),
	D=post(6,3.8,-22.1,180,"D - Converging lines","toolchest_med_s01"),
	E=post(9,-16.25,-32.3,270,"E - Five figures","toolchest_med_s01",-6),
	F=post(12,-17.6,-6,270,"F - Archive shelves","toolchest_med_s01",-6),
	G=post(10,16.25,-32.3,90,"G - Stripped frames","toolchest_med_s01",-6),
	H=post(13,21.8,-6.65,270,"H - Vigil bench","toolchest_med_s01",-6),
	I=post(11,2.85,-24.45,0,"I - Octagonal crossing","toolchest_med_s01",-6),
	J=post(15,2.5,-3.6,270,"J - Displaced lid","toolchest_med_s01",-9),
	orla=post(3,-18.25,3.25,85,"Orla Dask"),
	pecks=post(3,18.25,3.25,275,"PX-6 (Pecks)")
}
local access={
	A={-15.85,12},B={15.85,12},C={0,3.8},D={3.8,-24},
	E={-18.2,-32.3},F={-19.5,-6},G={18.2,-32.3},H={19.9,-6.65},
	I={2.85,-22.5},J={.6,-3.6}
}
function R.field(k)
	return access[k] and k~="C"
end

local function validCell(d)
	if d.cell==0 then return true end
	local b=getSceneObject(building)
	local c=getSceneObject(d.cell)
	return b and SceneObject(b):isBuildingObject() and SceneObject(b):getZoneName()==zone
		and SceneObject(b):getTemplateObjectPath()=="object/building/moraband/valley_exar_kun.iff"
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
	return math.abs(s:getPositionZ()-d.floor)<1 and math.abs(s:getPositionX()-d.x)<1 and math.abs(s:getPositionY()-d.y)<1
		and s:isAiAgent() and not CreatureObject(o):isDead() and AiAgent(o):getCreatureTemplateName()=="mora_bane_"..k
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
	local player=SceneObject(p)
	local parent=player:getParentID()
	if parent~=SceneObject(o):getParentID() then return end
	if parent==0 then
		local k=W.identify(p,o)
		if k=="reltha" or k=="bane" or k=="ct" then return k end
	end
	local id=SceneObject(o):getObjectID()
	for k,d in pairs(R.posts) do
		if d.cell==parent and readData(prefix..k)==id and validCell(d) and matches(o,k,d) then
			if not d.path then
				if player:getDistanceTo3d(o)<=5 then return k end
				return
			end
			if math.abs(player:getPositionZ()-d.floor)>.85 or player:getDistanceTo3d(o)>2.8 then return end
			local a=access[k]
			local x,y=player:getPositionX()-d.x,player:getPositionY()-d.y
			local dx,dy=a[1]-d.x,a[2]-d.y
			local length=math.sqrt(dx*dx+dy*dy)
			local front=(x*dx+y*dy)/length
			if front>=-.55 and front<=2.65 and math.abs(x*dy-y*dx)<=1.15*length then return k end
		end
	end
end

local function place(k,d)
	if not validCell(d) or current(k) then return end
	local o
	if d.path then o=spawnSceneObject(zone,d.path,d.x,d.floor,d.y,d.cell,math.rad(d.heading))
	else
		o=spawnMobile(zone,"mora_bane_"..k,0,d.x,d.floor,d.y,d.heading,d.cell)
	end
	if not matches(o,k,d) then
		if o then SceneObject(o):destroyObjectFromWorld() end
		printLuaError("MorabandBane: could not place "..k)
		return
	end
	if d.path then
		SceneObject(o):setCustomObjectName(d.label)
		SceneObject(o):setObjectMenuComponent("MorabandBaneMenu")
	else AiAgent(o):addObjectFlag(AI_STATIONARY) end
	writeData(prefix..k,SceneObject(o):getObjectID())
end

local chatter={
	{"orla","Six copies. Six separate hands. I can swear to that much."},
	{"pecks","Seven separate hands."},
	{"orla","You counted mine again."},
	{"pecks","One sleeve. Two fastenings. Eleven strips of tape."},
	{"orla","It's a very old sleeve."},
	{"pecks","Twelve strips of tape."}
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
	createEvent(105000,s.screenplayName,"shift",nil,token)
	local first=readData(prefix.."next")==4 and 4 or 1
	s:banter(nil,token..":"..first)
end

function R.banter(s,_,arg)
	local run,n=string.match(arg,"^(%d+):(%d+)$")
	if not isZoneEnabled(zone) or tonumber(run)~=readData(prefix.."run") then return end
	local i=tonumber(n)
	if not chatter[i] then return end
	local key,line=chatter[i][1],chatter[i][2]
	local o=current(key)
	local other=current(key=="orla" and "pecks" or "orla")
	if not o or not other or CreatureObject(o):isInCombat() or CreatureObject(other):isInCombat()
		or CreatureObject(o):getConversationSession() or CreatureObject(other):getConversationSession() then return end
	local nearby=false
	for _,p in ipairs(SceneObject(o):getPlayersInRange(39) or {}) do
		if SceneObject(p):getParentID()==R.posts[key].cell and not CreatureObject(p):isDead() then
			if CreatureObject(p):getConversationSession() then return end
			nearby=true
		end
	end
	if not nearby then return end
	if key=="orla" then CreatureObject(o):doAnimation("manipulate_medium") end
	spatialChat(o,line)
	if i==3 or i==6 then writeData(prefix.."next",i==3 and 4 or 1)
	else createEvent(5200,s.screenplayName,"banter",nil,run..":"..(i+1)) end
end
return R
