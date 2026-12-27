-- Survey stations use local X, map Y and elevation within the original cells.
local W=require("screenplays.moraband.outpost")
local R={}
local building,zone,prefix=42000038,"moraband","MorabandPall:"
local function post(room,x,y,heading,label,model,floor)
	return {cell=building+room,x=x,y=y,floor=floor or -1.2976,heading=heading,label=label,
		path=model and "object/tangible/furniture/all/frn_all_"..model..".iff"}
end

R.posts={
	desk=post(1,2.3,36,270,"A - Dessa's folding bench","table_s01"),
	relay=post(1,-2.3,36,90,"A - Pat's survey return","data_terminal_free_s1"),
	B=post(2,1.75,22,270,"B - Broken approach","toolchest_med_s01"),
	C=post(2,-21.4,23.7,180,"C - Drain section","toolchest_med_s01"),
	D=post(2,-23.7,3,90,"D - Near abutment","toolchest_med_s01",-5.2976),
	E=post(2,-23.3,-9.3,90,"E - Foreman's spur","toolchest_med_s01",-5.2976),
	F=post(2,19.4,1.3,0,"F - Far abutment","toolchest_med_s01",-5.2976),
	G=post(2,22.8,20.1,270,"G - Lowest shelf","toolchest_med_s01",-5.2976),
	H=post(2,22.9,-21.9,270,"H - Four hoods","toolchest_med_s01",-9.2976),
	I=post(2,1.4,-24.8,0,"I - Displaced lid","toolchest_med_s01",-9.2976),
	J=post(2,-20.8,-24.3,0,"J - Mason's recess","toolchest_med_s01",-9.2976),
	-- Use the outpost until pursuit and respawn at the foyer have been checked live.
	dessa={cell=0,x=-1739,y=-673,heading=15,label="Dessa Marrin"},
	pat={cell=0,x=-1736,y=-673,heading=-25,label="P4-T (Pat)"}
}

-- A short clear approach to each instrument. The span, stairs and doorways stay empty.
local access={
	desk={.55,36},relay={-.55,36},B={0,22},C={-21.4,22},D={-22,3},E={-21.55,-9.3},
	F={19.4,3},G={21,20.1},H={21,-21.9},I={1.4,-23},J={-20.8,-22.6}
}
function R.field(k)
	local d=R.posts[k]
	return d and d.cell==building+2
end

local function validCell(d)
	if d.cell==0 then return true end
	local b=getSceneObject(building)
	local c=getSceneObject(d.cell)
	return b and SceneObject(b):isBuildingObject() and SceneObject(b):getZoneName()==zone
		and SceneObject(b):getTemplateObjectPath()=="object/building/moraband/valley_blueleaf_se.iff"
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
	return math.abs(s:getPositionX()-d.x)<1 and math.abs(s:getPositionY()-d.y)<1
		and s:isAiAgent() and not CreatureObject(o):isDead() and AiAgent(o):getCreatureTemplateName()=="mora_pall_"..k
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
		if k=="omor" or k=="pall" then return k end
	end
	local id=SceneObject(o):getObjectID()
	for k,d in pairs(R.posts) do
		if d.cell==parent and readData(prefix..k)==id and validCell(d) and matches(o,k,d) then
			if parent==0 then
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
		local h=getWorldFloor(d.x,d.y,zone)
		if not h or h==0 then return end
		o=spawnMobile(zone,"mora_pall_"..k,0,d.x,h,d.y,d.heading,0)
	end
	if not matches(o,k,d) then
		if o then SceneObject(o):destroyObjectFromWorld() end
		printLuaError("MorabandPall: could not place "..k)
		return
	end
	if d.path then
		SceneObject(o):setCustomObjectName(d.label)
		SceneObject(o):setObjectMenuComponent("MorabandPallMenu")
	else AiAgent(o):addObjectFlag(AI_STATIONARY) end
	writeData(prefix..k,SceneObject(o):getObjectID())
end

local chatter={
	{"dessa","It opens beautifully now."},
	{"pat","Where will they eat?"},
	{"dessa","I'll make a smaller table."},
	{"pat","I have counted the chairs twice, Mistress Marrin."},
	{"dessa","And?"},
	{"pat","You have removed one more person than you have removed chairs."}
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
	local other=current(key=="dessa" and "pat" or "dessa")
	if not o or not other or CreatureObject(o):isInCombat() or CreatureObject(other):isInCombat()
		or CreatureObject(o):getConversationSession() or CreatureObject(other):getConversationSession() then return end
	local nearby=false
	for _,p in ipairs(SceneObject(o):getPlayersInRange(10) or {}) do
		if SceneObject(p):getParentID()==R.posts[key].cell and not CreatureObject(p):isDead() then
			if CreatureObject(p):getConversationSession() then return end
			nearby=true
		end
	end
	if not nearby then return end
	if key=="dessa" then CreatureObject(o):doAnimation("manipulate_medium") end
	spatialChat(o,line)
	if i==3 or i==6 then writeData(prefix.."next",i==3 and 4 or 1)
	else createEvent(5200,s.screenplayName,"banter",nil,run..":"..(i+1)) end
end
return R

