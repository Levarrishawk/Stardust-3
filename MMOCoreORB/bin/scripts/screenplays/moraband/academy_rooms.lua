-- Cell, local X, local Y and floor height. The spawn call takes X, height, Y.
local R = {}
local zone, building, prefix = "moraband",42000027,"MorabandAcademy:"
local W = require("screenplays.moraband.outpost")
local function at(cell,x,y,h,label,model)
	return {cell=cell,x=x,y=y,h=h,label=label,path="object/tangible/furniture/"..model..".iff"}
end

R.rooms = {
	register=at(42000028,-48.762,87.003,2,"Receiving - impressions","plain/plain_chest_s01"),
	guardians=at(42000029,-37.448,60.133,2,"Guardians - bedding roll","decorative/basket_closed"),
	hall=at(42000030,-5.628,41.041,2,"Grand hall - duty roster","cheap/chest_s01"),
	bunks=at(42000031,57.304,75.689,2,"Dormitories - stitched bedding","decorative/basket_closed"),
	shelf=at(42000031,26.191,103.973,2,"Dormitories - repair shelf","plain/plain_chest_s01"),
	training=at(42000035,16.292,-28.963,2,"Training - practice grips","decorative/basket_closed"),
	holding=at(42000034,69.679,32.909,2,"Holding wing - restraint lining","decorative/basket_closed"),
	crossing=at(42000033,21.383,14.736,2,"Passage - listening vessel","decorative/pitcher_full"),
	arch=at(42000030,3.706,18.06,2,"Grand hall - lower arch","decorative/pitcher_full"),
	sanctum=at(42000032,-72.096,-5.628,2,"Sanctum - rehearsal grip","decorative/basket_closed"),
	landing=at(42000036,31.495,23.01,11,"Antechamber - repair plaques","plain/plain_chest_s01"),
	council=at(42000037,53.839,-5.558,11,"Dark Council - seal case","cheap/chest_s01")
}

-- Face the open side of each station in the rotated Academy cells.
local headings={register=225, hall=315, crossing=135, landing=225, council=225, bunks=135, shelf=135, sanctum=225}
for key,d in pairs(R.rooms) do d.heading=headings[key] or 45 end

-- The listening vessels are only 19 cm wide. Their stone cases share the radial.
local supports={}
for _,key in ipairs({"crossing","arch"}) do
	local d=R.rooms[key]
	local base=at(d.cell,d.x,d.y,d.h,d.label.." - base","plain/plain_chest_s01")
	base.heading=d.heading
	supports[key]=base
	d.lift=0.942
end

local function validCell(d)
	local cell=getSceneObject(d.cell)
	return cell and SceneObject(cell):isCellObject() and SceneObject(cell):getParentID()==building
end

local function matches(o,d)
	return o and SceneObject(o):getZoneName()==zone and SceneObject(o):getParentID()==d.cell
		and SceneObject(o):getTemplateObjectPath()==d.path and math.abs(SceneObject(o):getPositionZ()-d.h-(d.lift or 0))<0.5
end

function R.identify(p,o)
	if not p or not o or not SceneObject(p):isPlayerCreature() or not CreatureObject(p):getPlayerObject()
		or CreatureObject(p):isDead() or CreatureObject(p):isIncapacitated() or SceneObject(p):getZoneName()~=zone then return end
	local parent=SceneObject(p):getParentID()
	if parent==0 then
		local key=W.identify(p,o)
		if key=="omor" or key=="academy" then return key end
		return
	end
	if parent~=SceneObject(o):getParentID() or SceneObject(p):getDistanceTo3d(o)>5 then return end
	local id=SceneObject(o):getObjectID()
	for k,d in pairs(R.rooms) do
		if d.cell==parent and math.abs(SceneObject(p):getPositionZ()-d.h)<1.5 then
			local target
			if readData(prefix..k)==id then target=d
			elseif supports[k] and readData(prefix..k.."_base")==id then target=supports[k] end
			if target and validCell(target) and matches(o,target) then return k end
		end
	end
end

local function place(key,d)
	if not validCell(d) then return end
	local id=readData(prefix..key)
	if id~=0 and matches(getSceneObject(id),d) then return end
	local o=spawnSceneObject(zone,d.path,d.x,d.h+(d.lift or 0),d.y,d.cell,math.rad(d.heading))
	if not matches(o,d) then
		if o then SceneObject(o):destroyObjectFromWorld() end
		printLuaError("MorabandAcademy: unable to place "..key)
		return
	end
	SceneObject(o):setCustomObjectName(d.label)
	SceneObject(o):setObjectMenuComponent("MorabandAcademyMenu")
	writeData(prefix..key,SceneObject(o):getObjectID())
end

function R.start(s)
	if not isZoneEnabled(zone) then return end
	local run=readData(prefix.."run")+1
	writeData(prefix.."run",run)
	s:checkRooms(nil,tostring(run))
end

function R.checkRooms(s,_,token)
	if not isZoneEnabled(zone) or tonumber(token)~=readData(prefix.."run") then return end
	local b=getSceneObject(building)
	if b and SceneObject(b):isBuildingObject() and SceneObject(b):getZoneName()==zone
		and SceneObject(b):getTemplateObjectPath()=="object/building/moraband/valley_massassi.iff" then
		for k,d in pairs(supports) do place(k.."_base",d) end
		for k,d in pairs(R.rooms) do
			if not supports[k] or readData(prefix..k.."_base")~=0 then place(k,d) end
		end
	end
	createEvent(90000,s.screenplayName,"checkRooms",nil,token)
end

return R
