-- The one-cell snapshot house. Never change the privacy of its player-deed template.
local W=require("screenplays.moraband.outpost")
local R={}
local zone,prefix="moraband","MorabandHouse:"
local building,room=42000219,42000220
local function house()
	local b=getSceneObject(building)
	if not b or not SceneObject(b):isBuildingObject() or SceneObject(b):getZoneName()~=zone
		or SceneObject(b):getTemplateObjectPath()~="object/building/player/sith_house.iff"
		or BuildingObject(b):getOwnerID()~=0 then return end
	local c=getSceneObject(room)
	if c and SceneObject(c):isCellObject() and SceneObject(c):getParentID()==building then return b end
end

-- Core3 checks ENTRY on both the walk through the portal and interior radials.
function R.admit(p)
	local b=house()
	if not b then return false end
	if BuildingObject(b):isPrivateStructure() then
		BuildingObject(b):grantPermission("ENTRY",SceneObject(p):getObjectID())
		if SceneObject(p):getZoneName()==zone and SceneObject(p):getDistanceTo3d(b)<100 then
			BuildingObject(b):broadcastSpecificCellPermissions(room)
		end
	end
	return true
end

local function prop(site,x,y,h,label,model)
	return {site=site,x=x,y=y,h=h,cell=h and room or 0,label=label,path="object/tangible/furniture/"..model..".iff"}
end
-- Local floor is at 1. The table is 0.75 m high. All three dishes share its interaction.
R.props={
	field=prop("field",-1108,-500,nil,"Sith house - Ministry field set","all/frn_all_data_terminal_free_s2"),
	basket=prop("basket",2.8,0,1,"Surveyor's basket","decorative/basket_closed"),
	meal=prop("meal",-2.6,-2.6,1,"Table set for two","all/frn_all_table_s01"),
	near=prop("meal",-2.6,-2.31,1.75,"Bowl by the door","decorative/plain_bowl"),
	far=prop("meal",-2.6,-2.89,1.75,"Bowl by the wall","decorative/plain_bowl"),
	jug=prop("meal",-2.21,-2.6,1.75,"Covered water jug","decorative/pitcher_full"),
	rules=prop("rules",2.75,-4.9,1,"Household chest","plain/plain_chest_s01"),
	ledger=prop("ledger",-1.1,-6.05,1,"Visitors' register","cheap/chest_s01")
}

local function matches(o,d)
	if not o then return false end
	local s=SceneObject(o)
	return s:getZoneName()==zone and s:getParentID()==d.cell and s:getTemplateObjectPath()==d.path
		and math.abs(s:getPositionX()-d.x)<0.2 and math.abs(s:getPositionY()-d.y)<0.2
		and (not d.h or math.abs(s:getPositionZ()-d.h)<0.2)
end

function R.identify(p,o)
	if not p or not o or not isZoneEnabled(zone) or not SceneObject(p):isPlayerCreature()
		or not CreatureObject(p):getPlayerObject() or CreatureObject(p):isDead() or CreatureObject(p):isIncapacitated()
		or SceneObject(p):getZoneName()~=zone then return end
	if W.identify(p,o)=="reltha" then return "reltha" end
	local parent=SceneObject(p):getParentID()
	if parent~=SceneObject(o):getParentID() or SceneObject(p):getDistanceTo3d(o)>(parent==0 and 6 or 2.8) then return end
	if parent~=0 and (parent~=room or math.abs(SceneObject(p):getPositionZ()-1)>1 or not house()) then return end
	local id=SceneObject(o):getObjectID()
	for k,d in pairs(R.props) do
		if readData(prefix..k)==id and matches(o,d) then return d.site end
	end
end

local function place(k,d)
	local id=readData(prefix..k)
	if id~=0 and matches(getSceneObject(id),d) then return true end
	local h=d.h or getWorldFloor(d.x,d.y,zone)
	if not h or h==0 then return end
	local o=spawnSceneObject(zone,d.path,d.x,h,d.y,d.cell,0)
	if not matches(o,d) then
		if o then SceneObject(o):destroyObjectFromWorld() end
		printLuaError("MorabandHouse: could not place "..k)
		return
	end
	SceneObject(o):setCustomObjectName(d.label)
	SceneObject(o):setObjectMenuComponent("MorabandHouseMenu")
	writeData(prefix..k,SceneObject(o):getObjectID())
	return true
end

function R.start(s)
	if not isZoneEnabled(zone) then return end
	local run=readData(prefix.."run")+1
	writeData(prefix.."run",run)
	s:checkHouse(nil,tostring(run))
end

function R.checkHouse(s,_,token)
	if not isZoneEnabled(zone) or tonumber(token)~=readData(prefix.."run") then return end
	place("field",R.props.field)
	if house() then
		local tableReady=place("meal",R.props.meal)
		for k,d in pairs(R.props) do
			if k~="meal" and k~="field" and (d.site~="meal" or tableReady) then place(k,d) end
		end
	end
	createEvent(90000,s.screenplayName,"checkHouse",nil,token)
end

return R
