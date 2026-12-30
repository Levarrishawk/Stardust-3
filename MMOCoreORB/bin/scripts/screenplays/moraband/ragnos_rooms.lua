-- X and map Y in the two original cells. Keep the altar aisles and the three stair landings clear.
local W=require("screenplays.moraband.outpost")
local R={}
local building,zone,prefix=42000001,"moraband","MorabandRagnos:"
local function post(room,x,y,heading,label,model,floor)
	return {cell=building+room,x=x,y=y,floor=floor or -1.2976,heading=heading,label=label,
		path=model and "object/tangible/furniture/all/frn_all_"..model..".iff"}
end

R.posts={
	tallis=post(1,2.65,37.85,250,"Tallis Ruun"),
	desk=post(1,2.65,35.95,270,"A - Herald's desk","table_s01"),
	later=post(1,-2.65,37.85,110,"L8-R (Later)"),
	dispatch=post(1,-2.65,35.95,90,"A - Dispatch case","toolchest_med_s01"),
	line=post(2,2.6,21.35,270,"B - Speaking line","toolchest_med_s01",-3.2976),
	horn=post(2,20.9,24,270,"C - Horn appointment","toolchest_med_s01",-3.2976),
	lamp=post(2,-20.9,24,90,"D - Lamp grant","toolchest_med_s01",-3.2976),
	court=post(2,-7.7,3.6,120,"E - Herald's stand","data_terminal_free_s1",-6.2976),
	portraits=post(2,20,3.1,180,"F - Portrait case","toolchest_med_s01",-6.2976),
	gilt=post(2,22,-24,0,"G - Gilt bands","toolchest_med_s01",-9.2976),
	section=post(2,-20,3.1,180,"H - Section drawing","toolchest_med_s01",-6.2976),
	plain=post(2,-22,-24,0,"I - Plain bands","toolchest_med_s01",-9.2976),
	rings=post(2,-3.4,-20.5,180,"J - Lower rings","toolchest_med_s01",-9.2976),
	lid=post(2,4.5,-30.35,0,"K - Seal survey","toolchest_med_s01",-9.2976)
}

local function validCell(d)
	local b=getSceneObject(building)
	local c=getSceneObject(d.cell)
	return b and SceneObject(b):isBuildingObject() and SceneObject(b):getZoneName()==zone
		and SceneObject(b):getTemplateObjectPath()=="object/building/moraband/valley_blueleaf_sw.iff"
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
	return s:isAiAgent() and not CreatureObject(o):isDead() and AiAgent(o):getCreatureTemplateName()=="mora_ragnos_"..k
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
		if k=="bex" or k=="ragnos" then return k end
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
	else o=spawnMobile(zone,"mora_ragnos_"..k,0,d.x,d.floor,d.y,d.heading,d.cell) end
	if not matches(o,k,d) then
		if o then SceneObject(o):destroyObjectFromWorld() end
		printLuaError("MorabandRagnos: could not place "..k)
		return
	end
	if d.path then
		SceneObject(o):setCustomObjectName(d.label)
		SceneObject(o):setObjectMenuComponent("MorabandRagnosMenu")
	else AiAgent(o):addObjectFlag(AI_STATIONARY) end
	writeData(prefix..k,SceneObject(o):getObjectID())
end

local chatter={
	{"tallis","His Excellency, Governor of the Western... Later, what is it?"},
	{"later","Would you be so good as to announce the next consignment?"},
	{"tallis","One crate, first of its name, bearer of six brushes and a tin of paste!"},
	{"later","Consignment acknowledged. The governor may follow."},
	{"tallis","How many are still waiting?"},
	{"later","Counting you, sir? Two."}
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
	createEvent(89000,s.screenplayName,"shift",nil,token)
	local first=readData(prefix.."next")==5 and 5 or 1
	s:banter(nil,token..":"..first)
end

function R.banter(s,_,arg)
	local run,n=string.match(arg,"^(%d+):(%d+)$")
	if not isZoneEnabled(zone) or tonumber(run)~=readData(prefix.."run") then return end
	local i=tonumber(n)
	if not chatter[i] or not validCell(R.posts.tallis) then return end
	local key,line=chatter[i][1],chatter[i][2]
	local o=current(key)
	local other=current(key=="tallis" and "later" or "tallis")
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
	if key=="tallis" then CreatureObject(o):doAnimation("explain") end
	spatialChat(o,line)
	if i==4 or i==6 then writeData(prefix.."next",i==4 and 5 or 1)
	else createEvent(5200,s.screenplayName,"banter",nil,run..":"..(i+1)) end
end
return R

