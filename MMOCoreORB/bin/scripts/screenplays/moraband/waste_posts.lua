-- Outdoor survey circuit. The actual track readings and tab settings are personal.
local W=require("screenplays.moraband.outpost")
local R={}
local zone,prefix="moraband","MorabandWaste:"
local function post(x,y,heading,label,model)
	return {x=x,y=y,heading=heading,label=label,path=model and "object/tangible/furniture/all/frn_all_"..model..".iff"}
end
R.posts={
	A=post(-1800,-672,105,"WR-6 - West relay"),
	B=post(-1940,-732,75,"B - Last report","data_terminal_free_s1"),
	C=post(-2136,-748,90,"C - The fork","lamp_free_s01"),
	D=post(-2152,-788,20,"D - Sight head","data_terminal_free_s2"),
	E=post(-2224,-712,105,"E - Wind comb","toolchest_med_s01"),
	F=post(-2284,-772,50,"F - Shutter","lamp_free_s02"),
	G=post(-2316,-780,85,"G - Shade pickup","data_terminal_free_s1")
}
local function matches(o,d)
	if not o then return false end
	local s=SceneObject(o)
	if s:getZoneName()~=zone or s:getParentID()~=0 or math.abs(s:getPositionX()-d.x)>1 or math.abs(s:getPositionY()-d.y)>1 then return false end
	if d.path then return s:getTemplateObjectPath()==d.path end
	return s:isAiAgent() and AiAgent(o):getCreatureTemplateName()=="mora_waste_wheels" and not CreatureObject(o):isDead()
end

function R.identify(p,o)
	if not p or not o or not isZoneEnabled(zone) then return end
	local player=SceneObject(p)
	if not player:isPlayerCreature() or player:getZoneName()~=zone or player:getParentID()~=0
		or not CreatureObject(p):getPlayerObject() or CreatureObject(p):isDead() or CreatureObject(p):isIncapacitated() then return end
	local id=SceneObject(o):getObjectID()
	for k,d in pairs(R.posts) do
		if id==readData(prefix..k) and matches(o,d) and player:getDistanceTo3d(o)<=5 then return k end
	end
	if W.identify(p,o)=="orderly" then return "orderly" end
end

local function place(k,d)
	local id=readData(prefix..k)
	if id~=0 and matches(getSceneObject(id),d) then return end
	local z=getWorldFloor(d.x,d.y,zone)
	if not z or z==0 then return end
	local o
	if d.path then o=spawnSceneObject(zone,d.path,d.x,z,d.y,0,math.rad(d.heading))
	else o=spawnMobile(zone,"mora_waste_wheels",0,d.x,z,d.y,d.heading,0) end
	if not matches(o,d) then
		if o then SceneObject(o):destroyObjectFromWorld() end
		printLuaError("MorabandWaste: could not place "..k)
		return
	end
	if d.path then
		SceneObject(o):setCustomObjectName("Red Waste - "..d.label)
		SceneObject(o):setObjectMenuComponent("MorabandWasteMenu")
	else AiAgent(o):addObjectFlag(AI_STATIONARY) end
	writeData(prefix..k,SceneObject(o):getObjectID())
end

function R.start(s)
	if not isZoneEnabled(zone) then return end
	local token=readData(prefix.."run")+1
	writeData(prefix.."run",token)
	s:shift(nil,tostring(token))
end

function R.shift(s,_,token)
	if not isZoneEnabled(zone) or tonumber(token)~=readData(prefix.."run") then return end
	for k,d in pairs(R.posts) do place(k,d) end
	createEvent(90000,s.screenplayName,"shift",nil,token)
end

-- Pick the next post along the shoulder, never a direct leg across the cut.
local order={"A","B","C","E","F","G"}
function R.bend(p,target)
	local s=SceneObject(p)
	local best,dist="A",math.huge
	if s:getZoneName()==zone and s:getParentID()==0 then
		for k,d in pairs(R.posts) do
			local r=(s:getPositionX()-d.x)^2+(s:getPositionY()-d.y)^2
			if r<dist then best,dist=k,r end
		end
	end
	if best==target then return target end
	if best=="D" then return "C" end
	if best=="C" and target=="D" then return "D" end
	local start,finish
	for i,k in ipairs(order) do
		if k==best then start=i end
		if k==(target=="D" and "C" or target) then finish=i end
	end
	return order[start+(start<finish and 1 or -1)]
end

return R
