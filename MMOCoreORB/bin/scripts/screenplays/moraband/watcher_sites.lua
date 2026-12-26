-- The statues exist only in the client snapshot. The readers are independent ground objects.
local Outpost=require("screenplays.moraband.outpost")
local Village=require("screenplays.moraband.dreshdae_village")
local R={}
local zone,prefix="moraband","MorabandWatchers:"
local function station(x,y,heading,label,model)
	return {x=x,y=y,heading=heading,label=label,path="object/tangible/furniture/"..model..".iff"}
end
R.stations={
	w=station(6580,-3060,225,"W - Abandoned survey camp","all/frn_all_data_terminal_free_s2"),
	s=station(6836,-3292,315,"S - Quarry bench","all/frn_all_toolchest_med_s01"),
	e=station(7276,-2764,220,"E - Survey frame","plain/plain_chest_s01"),
	a=station(6812,-2932,90,"A - Shelter sample tray","technical/coffee_table_s01"),
	b=station(6900,-2924,270,"B - Loading apron dispatch case","all/frn_all_toolchest_med_s01"),
	gate=station(6860,-2964,0,"1 - South gate impression","plain/plain_chest_s01"),
	rest=station(6852,-2908,165,"2 - Bearers' rest","decorative/basket_closed"),
	north=station(6860,-2892,180,"3 - North stand field set","all/frn_all_data_terminal_free_s2")
}
R.contacts={bex="Bex Delata",nemi="Nemi Fen"}
R.routes={
	w=R.stations.w,s=R.stations.s,e=R.stations.e,a=R.stations.a,b=R.stations.b,
	gate=R.stations.gate,rest=R.stations.rest,north=R.stations.north,
	tovan={x=Village.places.tovan[1],y=Village.places.tovan[2],label="Tovan Varo - cutting yard"},
	village={x=1106,y=-5289,label="Dreshdae - north gate"},
	port={x=-1715,y=-656,label="Archaeological Outpost - CT-212"},
	bex={x=Outpost.posts.bex[1],y=Outpost.posts.bex[2],label=R.contacts.bex}
}

local function matches(o,d)
	if not o then return false end
	local so=SceneObject(o)
	return so:getZoneName()==zone and so:getParentID()==0 and so:getTemplateObjectPath()==d.path
		and math.abs(so:getPositionX()-d.x)<0.5 and math.abs(so:getPositionY()-d.y)<0.5
end

function R.identify(p,o)
	if not p or not o or not isZoneEnabled(zone) or not SceneObject(p):isPlayerCreature()
		or not CreatureObject(p):getPlayerObject() or CreatureObject(p):isDead() or CreatureObject(p):isIncapacitated()
		or SceneObject(p):getZoneName()~=zone or SceneObject(p):getParentID()~=0
		or SceneObject(p):getDistanceTo3d(o)>7 then return end
	if SceneObject(o):isAiAgent() then
		if Outpost.identify(p,o)=="bex" then return "bex" end
		if Village.identify(p,o)=="nemi" then return "nemi" end
		return
	end
	local id=SceneObject(o):getObjectID()
	for k,d in pairs(R.stations) do
		if readData(prefix..k)==id and matches(o,d) then return k end
	end
end

local function place(k,d)
	local id=readData(prefix..k)
	if id~=0 and matches(getSceneObject(id),d) then return end
	local h=getWorldFloor(d.x,d.y,zone)
	if not h or h==0 then return end
	local o=spawnSceneObject(zone,d.path,d.x,h,d.y,0,math.rad(d.heading))
	if not matches(o,d) then
		if o then SceneObject(o):destroyObjectFromWorld() end
		printLuaError("MorabandWatchers: unable to place "..k)
		return
	end
	SceneObject(o):setCustomObjectName(d.label)
	SceneObject(o):setObjectMenuComponent("MorabandWatchersMenu")
	writeData(prefix..k,SceneObject(o):getObjectID())
end

function R.start(s)
	if not isZoneEnabled(zone) then return end
	local run=readData(prefix.."run")+1
	writeData(prefix.."run",run)
	s:checkStations(nil,tostring(run))
end

function R.checkStations(s,_,token)
	if not isZoneEnabled(zone) or tonumber(token)~=readData(prefix.."run") then return end
	for k,d in pairs(R.stations) do place(k,d) end
	createEvent(90000,s.screenplayName,"checkStations",nil,token)
end

return R
