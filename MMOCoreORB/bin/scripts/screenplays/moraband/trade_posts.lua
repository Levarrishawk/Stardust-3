local W=require("screenplays.moraband.outpost")
local V=require("screenplays.moraband.dreshdae_village")
local R={}
local zone,prefix="moraband","MorabandTrade:"
local function post(x,y,angle,label,model)
	return {x=x,y=y,angle=angle,label=label,path=model and "object/tangible/"..model..".iff"}
end
-- Open ground. The old starport is absent from the filtered server snapshot.
R.posts={
	post=post(456,-4940,150,"F - Freight weigh post","furniture/all/frn_all_data_terminal_free_s2"),
	outer=post(452,-4939,140,"F - Outer guide","furniture/all/frn_all_lamp_free_s02"),
	inner=post(460,-4942,140,"F - Inner guide","furniture/all/frn_all_lamp_free_s01"),
	sled=post(455,-4944,155,"F - Low freight sled","furniture/plain/plain_chest_s01"),
	relay=post(852,-5208,110,"Old freight relay","furniture/all/frn_all_data_terminal_free_s1"),
	cloth=post(532,-5076,90,"Sorting cloth","furniture/all/frn_all_table_s01"),
	rack=post(536,-5079,-35,"Dispatch rack","furniture/all/frn_all_data_terminal_free_s2"),
	lamp=post(530,-5075,60,"Inspection lamp","furniture/all/frn_all_lamp_free_s01"),
	skid=post(526,-5078,12,"Freight skid - drawbar removed","furniture/plain/plain_chest_s01"),
	cases=post(534,-5073,85,"Nested presentation cases","furniture/cheap/chest_s01"),
	shade=post(531,-5067,180,"Packing camp","camp/camp_tent_s1"),
	malk=post(532,-5074,180,"Brin Malk"),
	pevra=post(530,-5077,60,"Pevra"),
	dela=post(528,-5079,-50,"Dela Henn")
}
R.contacts={
	malk="Mind the distance between those cases. There's about a thousand years in it.",
	pevra="I used to cut tiles. Now I cut velvet. The grit still ruins my blades.",
	dela="Three men want a signature. I've got one case. Who gets it?"
}
function R.field(k)
	return k=="post" or k=="outer" or k=="inner" or k=="sled"
end
function R.camp(k)
	return R.posts[k] and k~="shade" and k~="relay" and not R.field(k)
end
local function matches(k,o)
	if not o then return false end
	local s,d=SceneObject(o),R.posts[k]
	if s:getZoneName()~=zone or s:getParentID()~=0 or math.abs(s:getPositionX()-d.x)>1 or math.abs(s:getPositionY()-d.y)>1 then return false end
	if d.path then return s:getTemplateObjectPath()==d.path end
	return s:isAiAgent() and AiAgent(o):getCreatureTemplateName()=="mora_trade_"..k and not CreatureObject(o):isDead()
end

function R.identify(p,o)
	if not p or not o or not isZoneEnabled(zone) then return end
	local s=SceneObject(p)
	if not s:isPlayerCreature() or s:getZoneName()~=zone or s:getParentID()~=0 or not CreatureObject(p):getPlayerObject()
		or CreatureObject(p):isDead() or CreatureObject(p):isIncapacitated() or s:getDistanceTo3d(o)>7 then return end
	local id=SceneObject(o):getObjectID()
	for k in pairs(R.posts) do
		if id==readData(prefix..k) and matches(k,o) and s:getDistanceTo3d(o)<=5 then return k end
	end
	local a=W.identify(p,o)
	if a=="loader" or a=="freight" or a=="reltha" then return a end
	local b=V.identify(p,o)
	if b=="jessa" or b=="vossik" or b=="tovan" then return b end
end

local function place(k,d)
	local id=readData(prefix..k)
	if id~=0 and matches(k,getSceneObject(id)) then return end
	local z=getWorldFloor(d.x,d.y,zone)
	if not z or z==0 then return end
	local o
	if d.path then o=spawnSceneObject(zone,d.path,d.x,z,d.y,0,math.rad(d.angle))
	else o=spawnMobile(zone,"mora_trade_"..k,0,d.x,z,d.y,d.angle,0) end
	if not matches(k,o) then
		if o then SceneObject(o):destroyObjectFromWorld() end
		printLuaError("MorabandTrade: could not place "..k)
		return
	end
	if d.path then
		SceneObject(o):setCustomObjectName(d.label)
		if k~="shade" then SceneObject(o):setObjectMenuComponent("MorabandTradeMenu") end
	else
		AiAgent(o):addObjectFlag(AI_STATIONARY)
	end
	writeData(prefix..k,SceneObject(o):getObjectID())
end

function R.start(s)
	if not isZoneEnabled(zone) then return end
	local token=readData(prefix.."run")+1
	writeData(prefix.."run",token)
	s:shift(nil,tostring(token))
end

local voices={
	{"pevra","Don't put your foot on the end of the velvet. I have to sell that end too."},
	{"dela","One case. One receipt. Decide which of you wants it."},
	{"malk","A little more room between them, Pevra. Let the years show."}
}

local function atWork()
	local tick=readData(prefix.."tick")
	writeData(prefix.."tick",tick+1)
	local line=voices[tick%#voices+1]
	local o=getSceneObject(readData(prefix..line[1]))
	if not matches(line[1],o) or CreatureObject(o):isInCombat() or CreatureObject(o):getConversationSession() then return end
	for _,p in ipairs(SceneObject(o):getPlayersInRange(16) or {}) do
		if SceneObject(p):getParentID()==0 and not CreatureObject(p):isDead() then
			CreatureObject(o):doAnimation("manipulate_medium")
			spatialChat(o,line[2])
			return
		end
	end
end

function R.shift(s,_,token)
	if not isZoneEnabled(zone) or tonumber(token)~=readData(prefix.."run") then return end
	for k,d in pairs(R.posts) do place(k,d) end
	atWork()
	createEvent(90000,s.screenplayName,"shift",nil,token)
end

function R.destination(p,f)
	if not f.slip or f.sealed or (f.hold and not f.lotJob) or f.guide=="off" then return end
	if f.lotJob and f.method=="stop" and not f.transfer and f.guide=="field" then
		local d=R.posts[f.stop and "post" or "cloth"]
		return d.x,d.y,d.label
	end
	if not f.lotJob and f.guide=="field" and f.scales and f.dispatch and not f.account then
		local d=R.posts[f.tray and "cloth" or "relay"]
		return d.x,d.y,d.label
	end
	local s=SceneObject(p)
	local x,y=s:getPositionX(),s:getPositionY()
	if s:getZoneName()==zone and (x-1095)^2+(y+5290)^2<(x+1722)^2+(y+656)^2 then
		return 1095,-5290,"Jessa Rinn"
	end
	return -1722,-656,"Freight Loader"
end

return R
