-- X and map Y in the two original cells. The orrery and map stay inert.
local W=require("screenplays.moraband.outpost")
local R={}
local building,zone,prefix=42000041,"moraband","MorabandSadow:"
local function post(room,x,y,heading,label,model,floor)
	return {cell=building+room,x=x,y=y,floor=floor or -1.2976,heading=heading,label=label,
		path=model and "object/tangible/furniture/all/frn_all_"..model..".iff"}
end

R.posts={
	vessa=post(1,2.65,37.55,250,"Vessa Tern"),
	desk=post(1,2.65,35.65,270,"A - Illuminator's desk","toolchest_med_s01"),
	pip=post(2,-6.65,12.8,40,"P7-F4 (Pip)",nil,-4.2976),
	table=post(2,-6.5,14.5,90,"B - Survey folio","table_s01",-4.2976),
	map=post(2,-6.7,-21.5,90,"D - Star Map viewer","data_terminal_free_s1",-7.2976),
	stone=post(2,-2.2,-27.8,35,"E - Lid survey case","toolchest_med_s01",-7.2976),
	pool=post(2,1.7,-11.4,270,"C - Reflection tray","toolchest_med_s01",-7.2976),
	rings=post(2,19.4,10.8,20,"F - Floor ring index","toolchest_med_s01",-4.2976),
	strip=post(2,20.05,-5.6,90,"G - Edging rubbing","toolchest_med_s01",-7.2976),
	fall=post(2,23.2,-16.15,310,"H - Fragment case","toolchest_med_s01",-7.2976),
	urns=post(2,-23.9,16.2,90,"I - Hood photographs","toolchest_med_s01",-4.2976),
	bars=post(2,-20.7,-5,270,"J - Operator model","toolchest_med_s01",-7.2976),
	altar=post(2,-23.5,-25.3,90,"K - Cord survey","toolchest_med_s01",-7.2976)
}

local function validCell(d)
	local b=getSceneObject(building)
	local c=getSceneObject(d.cell)
	return b and SceneObject(b):isBuildingObject() and SceneObject(b):getZoneName()==zone
		and SceneObject(b):getTemplateObjectPath()=="object/building/moraband/valley_blueleaf_nw.iff"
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
	return s:isAiAgent() and not CreatureObject(o):isDead() and AiAgent(o):getCreatureTemplateName()=="mora_sadow_"..k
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
		if k=="bray" or k=="sadow" then return k end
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
	else o=spawnMobile(zone,"mora_sadow_"..k,0,d.x,d.floor,d.y,d.heading,d.cell) end
	if not matches(o,k,d) then
		if o then SceneObject(o):destroyObjectFromWorld() end
		printLuaError("MorabandSadow: could not place "..k)
		return
	end
	if d.path then
		SceneObject(o):setCustomObjectName(d.label)
		SceneObject(o):setObjectMenuComponent("MorabandSadowMenu")
	else AiAgent(o):addObjectFlag(AI_STATIONARY) end
	writeData(prefix..k,SceneObject(o):getObjectID())
end

local chatter={
	{"vessa","One clean lens. One sandy sleeve. Remind me which I started with?"},
	{"pip","Three exposures complete. Vessa, your elbow appears in all three."},
	{"vessa","Pip, try the narrow stop this time. I'll stand well back."},
	{"pip","I have kept the originals. May I put them together now?"}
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
	createEvent(83000,s.screenplayName,"shift",nil,token)
	local i=readData(prefix.."tick")%#chatter+1
	writeData(prefix.."tick",i)
	local key,line=chatter[i][1],chatter[i][2]
	local o=current(key)
	if not o or not validCell(R.posts[key]) or CreatureObject(o):isInCombat() or CreatureObject(o):getConversationSession() then return end
	local nearby=false
	for _,p in ipairs(SceneObject(o):getPlayersInRange(10) or {}) do
		if SceneObject(p):getParentID()==R.posts[key].cell and not CreatureObject(p):isDead() then
			if CreatureObject(p):getConversationSession() then return end
			nearby=true
		end
	end
	if nearby then
		if key=="vessa" then CreatureObject(o):doAnimation("manipulate_medium") end
		spatialChat(o,line)
	end
end
return R
