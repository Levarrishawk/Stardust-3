local Repository=require("screenplays.moraband.repository_rooms")
local R={}
local zone,prefix="moraband","MorabandRestricted:"
R.crew={
	dera={-1733,-669,15,"Dera Salk","Destination, weight and who's paying. In that order.","Where do I take a delivery?","routes"},
	marda={-1788,-773,-90,"Marda Ceth","One more mark and we can get this shift moving.","What are you counting?","shift"},
	ralo={-1792,-773,85,"Ralo Veyr","Hear that noise? I can drive a sledge with my eyes shut. Can't do it with my ears shut.","What do you listen for?","load"},
	ista={-1722,-892,155,"Ista Vern","I can fix a brake. I can't stop you leaning over it.","Why the flag?","brake"}
}
R.stations={ct="CT-212",iri="Iri Dast",q6="Q6-M",nul="Sergeant Nul",schedule="Review 17"}
for k,d in pairs(R.crew) do R.stations[k]=d[4] end

local function post(x,y,heading,label,model)
	return {x=x,y=y,heading=heading,label=label,path="object/tangible/furniture/"..model..".iff"}
end
R.posts={
	A=post(-1790,-772,0,"A - Shift board","all/frn_all_data_terminal_free_s2"),
	B=post(-1800,-832,110,"B - Load inspection","plain/plain_chest_s01"),
	C=post(-1775,-881,-27,"C - Spoil ramp","all/frn_all_toolchest_med_s01"),
	D=post(-1750,-870,-53,"D - Lamp trestle","all/frn_all_lamp_free_s02"),
	E=post(-1722,-895,0,"E - Upper cut","all/frn_all_data_terminal_free_s1"),
	F=post(-1719,-912,160,"F - Lower cut","all/frn_all_technical_console_s01")
}
for k,d in pairs(R.posts) do R.stations[k]=d.label end
local function fieldPost(o,d)
	if not o then return false end
	local s=SceneObject(o)
	return s:getZoneName()==zone and s:getParentID()==0 and s:getTemplateObjectPath()==d.path
		and math.abs(s:getPositionX()-d.x)<0.5 and math.abs(s:getPositionY()-d.y)<0.5
end

local function matches(o,k,d)
	if not o then return false end
	local s=SceneObject(o)
	return s:getZoneName()==zone and s:getParentID()==0 and s:isAiAgent()
		and AiAgent(o):getCreatureTemplateName()=="mora_restricted_"..k and not CreatureObject(o):isDead()
		and math.abs(s:getPositionX()-d[1])<1 and math.abs(s:getPositionY()-d[2])<1
end

function R.identify(p,o)
	if not p or not o or not isZoneEnabled(zone) then return end
	local s=SceneObject(p)
	if not s:isPlayerCreature() or s:getZoneName()~=zone or not CreatureObject(p):getPlayerObject()
		or CreatureObject(p):isDead() or CreatureObject(p):isIncapacitated() then return end
	if s:getParentID()==0 and s:getDistanceTo3d(o)<=5 then
		local id=SceneObject(o):getObjectID()
		for k,d in pairs(R.posts) do
			if id==readData(prefix..k) and fieldPost(o,d) then return k end
		end
		for k,d in pairs(R.crew) do
			if id==readData(prefix..k) and matches(o,k,d) then return k end
		end
	end
	local k=Repository.identify(p,o)
	if R.stations[k] then return k end
end

function R.start(s)
	if not isZoneEnabled(zone) then return end
	local token=readData(prefix.."run")+1
	writeData(prefix.."run",token)
	s:shift(nil,tostring(token))
end

function R.shift(s,_,token)
	if not isZoneEnabled(zone) or tonumber(token)~=readData(prefix.."run") then return end
	for k,d in pairs(R.crew) do
		local id=readData(prefix..k)
		if id==0 or not getSceneObject(id) then
			local h=getWorldFloor(d[1],d[2],zone)
			if h and h~=0 then
				local o=spawnMobile(zone,"mora_restricted_"..k,0,d[1],h,d[2],d[3],0)
				if matches(o,k,d) then
					AiAgent(o):addObjectFlag(AI_STATIONARY)
					writeData(prefix..k,SceneObject(o):getObjectID())
				else
					if o then SceneObject(o):destroyObjectFromWorld() end
					printLuaError("MorabandRestricted: could not place "..k)
				end
			end
		end
	end
	for k,d in pairs(R.posts) do
		local id=readData(prefix..k)
		if id==0 or not getSceneObject(id) then
			local h=getWorldFloor(d.x,d.y,zone)
			if h and h~=0 then
				local o=spawnSceneObject(zone,d.path,d.x,h,d.y,0,math.rad(d.heading))
				if fieldPost(o,d) then
					SceneObject(o):setCustomObjectName(d.label)
					SceneObject(o):setObjectMenuComponent("MorabandRestrictedMenu")
					writeData(prefix..k,SceneObject(o):getObjectID())
				else
					if o then SceneObject(o):destroyObjectFromWorld() end
					printLuaError("MorabandRestricted: could not place "..k)
				end
			end
		end
	end
	createEvent(90000,s.screenplayName,"shift",nil,token)
end

return R
