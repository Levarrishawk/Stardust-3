-- Local X, map Y, heading. The carved figures and stands belong to the building.
local W=require("screenplays.moraband.outpost")
local R={}
local building,zone,prefix=42000015,"moraband","MorabandReliquary:"
local function post(room,x,y,heading,label,model,site,lift)
	local floor=2.020203
	return {cell=building+room,x=x,y=y,floor=floor,h=floor+(lift or 0),heading=heading,
		label=label,site=site,path=model and "object/tangible/furniture/"..model..".iff"}
end

R.posts={
	p4=post(1,6,27,255,"P4-K"),
	gate=post(1,3,21.5,270,"01 - Reliquary visitor case","all/frn_all_toolchest_med_s01"),
	sera=post(2,7.4,4.85,0,"Sera Venn"),
	tavi=post(2,5.45,6.15,70,"Tavi Orl"),
	desk=post(2,7.4,6.7,0,"02 - Low Quay claims desk","all/frn_all_table_s03"),
	lamp=post(2,7.55,6.7,0,"02 - Picture lamp","all/frn_all_lamp_desk_s01_lit","desk",0.75),
	radio=post(2,9.55,6.7,0,"02 - Field transmitter","all/frn_all_data_terminal_free_s1"),
	stands=post(3,-43,17.15,180,"03 - Pedestal tracings","all/frn_all_table_s02"),
	light=post(3,-43.2,17.15,180,"03 - Transfer lamp","all/frn_all_lamp_desk_s01_lit","stands",0.75),
	archive=post(4,-79.05,15,90,"04 - Harbour records","all/frn_all_table_s03"),
	raking=post(4,-79.25,15,90,"04 - Raking lamp","all/frn_all_lamp_desk_s01_lit","archive",0.75),
	liner=post(5,-68,-19,0,"05 - Liner drawing","plain/plain_chest_s01"),
	join=post(5,-68.1,-19,0,"05 - Repair lamp","all/frn_all_lamp_desk_s01_lit","liner",0.942),
	model=post(6,-32.6,-18.1,0,"06 - Six fittings model","all/frn_all_table_s02"),
	hanger=post(6,-32.4,-18.1,0,"06 - Model lamp","all/frn_all_lamp_desk_s01_lit","model",0.75),
	dues=post(7,40,14,180,"07 - Allowance rule","all/frn_all_table_s03"),
	tally=post(7,40.2,14,180,"07 - Tally lamp","all/frn_all_lamp_desk_s01_lit","dues",0.75),
	store=post(8,72,17,180,"08 - Dispatch tracings","plain/plain_chest_s01"),
	strip=post(8,72.1,17,180,"08 - Packing strip lamp","all/frn_all_lamp_desk_s01_lit","store",0.942),
	scale=post(9,51.6,-19.45,0,"09 - Parcel balance","all/frn_all_table_s02"),
	pan=post(9,51.8,-19.45,0,"09 - Balance lamp","all/frn_all_lamp_desk_s01_lit","scale",0.75),
	frame=post(10,-4,-20,0,"10 - Rear workboard","all/frn_all_table_s03"),
	guide=post(10,-4.2,-20,0,"10 - Frame lamp","all/frn_all_lamp_desk_s01_lit","frame",0.75)
}

local function validCell(d)
	local b=getSceneObject(building)
	local c=getSceneObject(d.cell)
	return b and SceneObject(b):isBuildingObject() and SceneObject(b):getZoneName()==zone
		and SceneObject(b):getTemplateObjectPath()=="object/building/moraband/valley_woolamander_west.iff"
		and c and SceneObject(c):isCellObject() and SceneObject(c):getParentID()==building
end

local function matches(o,k,d)
	if not o then return false end
	local s=SceneObject(o)
	if s:getParentID()~=d.cell or s:getZoneName()~=zone then return false end
	if not d.path then
		return s:isAiAgent() and not CreatureObject(o):isDead() and AiAgent(o):getCreatureTemplateName()=="mora_reliq_"..k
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
		if k=="bex" or k=="reliquary" then return k end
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
	else o=spawnMobile(zone,"mora_reliq_"..k,0,d.x,d.h,d.y,d.heading,d.cell) end
	if not matches(o,k,d) then
		if o then SceneObject(o):destroyObjectFromWorld() end
		printLuaError("MorabandReliquary: could not place "..k)
		return
	end
	if d.path then
		SceneObject(o):setCustomObjectName(d.label)
		SceneObject(o):setObjectMenuComponent("MorabandReliquaryMenu")
	else AiAgent(o):addObjectFlag(AI_STATIONARY) end
	writeData(prefix..k,SceneObject(o):getObjectID())
end

local exchanges={
	{"tavi","Could you move your cup a little?","sera","Inside the knot or outside it this time?"},
	{"sera","P4-K wants to know which way to pack a rubbing.","tavi","Ask it if the thing's dry yet."},
	{"tavi","That's the width of the desk. I'll put a knot there.","sera","I used to keep a cup there."},
	{"sera","Freight says the rubbing's dry.","tavi","Face in, then. And tell it to leave us the table."}
}

-- Only the staff at the desk chat. Keep the visitor's claim private.
local function speak(row,n)
	local actor=current(row[n])
	if not actor or not validCell(R.posts[row[n]]) then return end
	local nearby=false
	for _,k in ipairs({"sera","tavi"}) do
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
	createEvent(67000,s.screenplayName,"shift",nil,token)
end

function R.reply(s,_,args)
	local token,i=tostring(args):match("^(%d+):(%d+)$")
	local row=exchanges[tonumber(i)]
	if row and isZoneEnabled(zone) and tonumber(token)==readData(prefix.."run") then speak(row,3) end
end

return R
