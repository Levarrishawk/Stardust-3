-- Local X, map Y and heading. The seats and both basins belong to the mesh.
local W=require("screenplays.moraband.outpost")
local R={}
local building,zone,prefix=42000004,"moraband","MorabandXoXaan:"
local function post(room,x,y,heading,label,model,site,lift)
	-- Both gallery cases stand on the high landing, clear of the two side ramps.
	local floor=room>=9 and 2.700203 or 2.020203
	return {cell=building+room,x=x,y=y,floor=floor,h=floor+(lift or 0),heading=heading,
		label=label,site=site,path=model and "object/tangible/furniture/"..model..".iff"}
end

R.posts={
	gate=post(1,3.5,24.3,270,"01 - Ministry field case","all/frn_all_toolchest_med_s01"),
	seln=post(2,-6.1,9.1,50,"Dr. Niva Seln"),
	ves=post(2,6.1,9.1,310,"Ves Ard"),
	table=post(2,-5.1,11.65,0,"02 - Brass bird demonstration","all/frn_all_table_s03"),
	lamp=post(2,-5.25,11.65,0,"02 - Examination lamp","all/frn_all_lamp_desk_s01_lit","table",0.75),
	set=post(2,5.1,11.65,180,"02 - Expedition field circuit","all/frn_all_data_terminal_free_s1"),
	outer=post(3,-44.8,18,90,"03 - Outer couches and sighting cord","plain/plain_chest_s01"),
	aisle=post(4,-71.5,14.8,180,"04 - First row inspection tray","all/frn_all_table_s02"),
	first=post(4,-71.5,14.8,180,"04 - First row wax impressions","decorative/basket_closed","aisle",0.75),
	wall=post(4,-71.5,10.4,0,"04 - Second row inspection tray","all/frn_all_table_s02"),
	second=post(4,-71.5,10.4,0,"04 - Second row wax impressions","decorative/basket_closed","wall",0.75),
	cup=post(4,-81,14.6,180,"04 - Listening station and test slab","plain/plain_chest_s01"),
	vessel=post(4,-81,14.6,180,"04 - Listening vessel","decorative/pitcher_full","cup",0.942),
	screen=post(4,-81,10.5,0,"04 - Folding screen and row plan","all/frn_all_table_s03"),
	light=post(4,-81,10.5,0,"04 - Field lamp","all/frn_all_lamp_desk_s01_lit","screen",0.75),
	well=post(5,-73,-10,90,"05 - Dry well survey case","plain/plain_chest_s01"),
	pickup=post(5,-73,-10,90,"05 - Well receiver","decorative/pitcher_full","well",0.942),
	bench=post(6,38,11,0,"06 - Exercise bench and mould","all/frn_all_table_s03"),
	benchLamp=post(6,38,11,0,"06 - Raking lamp","all/frn_all_lamp_desk_s01_lit","bench",0.75),
	bays=post(7,71,11,0,"07 - Six bay fittings","plain/plain_chest_s01"),
	tokens=post(7,71,11,0,"07 - Movement tokens","decorative/basket_closed","bays",0.942),
	casts=post(8,57,-15,90,"08 - Field tray and slab index","all/frn_all_table_s02"),
	castLamp=post(8,57,-15,90,"08 - Transfer lamp","all/frn_all_lamp_desk_s01_lit","casts",0.75),
	handCast=post(8,60,-8.1,180,"08 - Mirror rubbing","all/frn_all_toolchest_med_s01"),
	archCast=post(8,68,-9.5,240,"08 - Barred arch rubbing","all/frn_all_toolchest_med_s01"),
	cupCast=post(8,66.6,-18.45,345,"08 - Cup rubbing","all/frn_all_toolchest_med_s01"),
	gallery=post(9,-4.2,-11.25,180,"09 - Folding ward model","all/frn_all_table_s03"),
	workLight=post(9,-4.35,-11.25,180,"09 - Gallery work light","all/frn_all_lamp_desk_s01_lit","gallery",0.75),
	tracks=post(9,4.2,-11.25,180,"09 - Two track rubbings","plain/plain_chest_s01"),
	sanctum=post(10,4,-21.4,270,"10 - Inspection screen transfer","all/frn_all_table_s02"),
	folio=post(10,4,-21.4,270,"10 - Sanctum transparencies","decorative/basket_closed","sanctum",0.75)
}

local function validCell(d)
	local b=getSceneObject(building)
	local c=getSceneObject(d.cell)
	return b and SceneObject(b):isBuildingObject() and SceneObject(b):getZoneName()==zone
		and SceneObject(b):getTemplateObjectPath()=="object/building/moraband/valley_woolamander_east.iff"
		and c and SceneObject(c):isCellObject() and SceneObject(c):getParentID()==building
end

local function matches(o,k,d)
	if not o then return false end
	local s=SceneObject(o)
	if s:getParentID()~=d.cell or s:getZoneName()~=zone then return false end
	if not d.path then
		return s:isAiAgent() and not CreatureObject(o):isDead() and AiAgent(o):getCreatureTemplateName()=="mora_xoxaan_"..k
	end
	return s:getTemplateObjectPath()==d.path and math.abs(s:getPositionX()-d.x)<0.3
		and math.abs(s:getPositionY()-d.y)<0.3 and math.abs(s:getPositionZ()-d.h)<0.3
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
		if k=="orderly" or k=="xoxaan" then return k end
		return
	end
	if parent~=SceneObject(o):getParentID() or SceneObject(p):getDistanceTo3d(o)>4 then return end
	local id=SceneObject(o):getObjectID()
	for k,d in pairs(R.posts) do
		if d.cell==parent and readData(prefix..k)==id
			and math.abs(SceneObject(p):getPositionZ()-d.floor)<1.2 and validCell(d) and matches(o,k,d) then
			return d.site or k
		end
	end
end

local function place(k,d)
	if not validCell(d) or current(k) then return end
	if d.h~=d.floor and not current(d.site) then return end
	local o
	if d.path then o=spawnSceneObject(zone,d.path,d.x,d.h,d.y,d.cell,math.rad(d.heading))
	else o=spawnMobile(zone,"mora_xoxaan_"..k,0,d.x,d.h,d.y,d.heading,d.cell) end
	if not matches(o,k,d) then
		if o then SceneObject(o):destroyObjectFromWorld() end
		printLuaError("MorabandXoXaan: could not place "..k)
		return
	end
	if d.path then
		SceneObject(o):setCustomObjectName(d.label)
		SceneObject(o):setObjectMenuComponent("MorabandXoXaanMenu")
	else AiAgent(o):addObjectFlag(AI_STATIONARY) end
	writeData(prefix..k,SceneObject(o):getObjectID())
end

local exchanges={
	{"seln","I asked for a bird.","ves","It's a bird."},
	{"ves","Did you order another mirror?","seln","The first one shows me the inside of my elbow."},
	{"seln","Ves, what are those things under its feet?","ves","Landing gear."},
	{"ves","The orderly wants a count for lunch.","seln","I make it two, unless you plan on feeding that bird."}
}

-- Keep the whole exchange in the basin. Neither actor should talk over a visitor.
local function speak(row,n)
	local actor=current(row[n])
	if not actor or not validCell(R.posts[row[n]]) then return end
	local nearby=false
	for _,k in ipairs({"seln","ves"}) do
		local o=current(k)
		if not o or CreatureObject(o):isInCombat() or CreatureObject(o):getConversationSession() then return end
		for _,p in ipairs(SceneObject(o):getPlayersInRange(12) or {}) do
			if SceneObject(p):getParentID()==building+2 and not CreatureObject(p):isDead() then
				if CreatureObject(p):getConversationSession() then return end
				nearby=true
			end
		end
	end
	if nearby then
		CreatureObject(actor):doAnimation("manipulate_medium")
		spatialChat(actor,row[n+1])
		return true
	end
end

function R.start(s)
	if not isZoneEnabled(zone) then return end
	local token=readData(prefix.."run")+1
	writeData(prefix.."run",token)
	s:shift(nil,tostring(token))
end

function R.shift(s,_,token)
	if not isZoneEnabled(zone) or tonumber(token)~=readData(prefix.."run") then return end
	for k,d in pairs(R.posts) do if not d.site then place(k,d) end end
	for k,d in pairs(R.posts) do if d.site then place(k,d) end end
	local tick=readData(prefix.."tick")
	local i=tick%#exchanges+1
	if speak(exchanges[i],1) then
		writeData(prefix.."tick",tick+1)
		createEvent(3300,s.screenplayName,"reply",nil,token..":"..i)
	end
	createEvent(59000,s.screenplayName,"shift",nil,token)
end

function R.reply(s,_,args)
	local token,i=tostring(args):match("^(%d+):(%d+)$")
	local row=exchanges[tonumber(i)]
	if row and isZoneEnabled(zone) and tonumber(token)==readData(prefix.."run") then speak(row,3) end
end

return R
