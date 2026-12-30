-- Local X, map Y, floor height. The middle and lower crossings share a cell.
local R={}
local W=require("screenplays.moraband.outpost")
local zone,building,prefix="moraband",42000056,"MorabandCave:"
local function at(room,x,y,h,angle,label,model)
	return {cell=room==0 and 0 or building+room,x=x,y=y,h=h,angle=angle,label=label,
		path=model and "object/tangible/furniture/"..model..".iff"}
end
local basket="decorative/basket_closed"
local kit="all/frn_all_toolchest_med_s01"
local set="all/frn_all_data_terminal_free_s2"
R.sites={
	lysa=at(0,450,-226,nil,190,"Lysa Dren"),
	bren=at(0,447,-226,nil,145,"Bren Kord"),
	radio=at(0,449,-228,nil,255,"Shyrack Cave - field set",set),
	table=at(0,452,-227,nil,90,"Survey table - sample tray","technical/coffee_table_s01"),
	lines=at(0,446,-227,nil,10,"Rigger's kit - two coils",basket),
	litter=at(0,446,-229,nil,90,"Folded stretcher case","plain/plain_chest_s01"),

	rope=at(1,-1.25,-19.25,-14.359,340,"Search rope - pack tunnel",basket),
	wire=at(1,9.25,-18.25,-13.127,90,"Instrument wire - torn glove",kit),
	perch=at(20,-5.5,-81.5,-27.085,0,"Upper roost - perch samples",basket),
	sounder=at(21,-31.5,-77.5,-29.86,180,"Percussion sounder - instrument case",kit),
	print=at(22,-38,-114,-36.133,285,"Crossing - track frame",kit),
	relay=at(9,-103,-111,-45.816,160,"Middle relay - junction box",set),
	pack=at(9,-103,-111,-62.081,175,"Torn pack - emergency field set",basket),

	bundle=at(25,-80,-133,-59.56,10,"Feeding ground - Nara's bundle","plain/plain_chest_s01"),
	runners=at(22,-34,-113,-60.06,90,"Low wire - slide runners",kit),
	gate=at(26,-2,-86.25,-59.848,45,"Keeper's recess - chain and sockets","plain/plain_chest_s01"),
	seal=at(20,17,-75,-59.09,10,"Lower ledge - seal tray",basket),
	vane=at(27,22,-75,-58.996,55,"Nursery threshold - air vane",kit),
	hide=at(27,28.75,-65.75,-59.369,210,"Sheltered ledge - nursery field set",set),
	den=at(29,-55,-203.25,-58.444,150,"Deep den - threshold impression",kit),

	outward=at(7,-71.25,-82,-24.226,225,"Search route - outward waymark",kit),
	sounding=at(9,-103.75,-121.5,-30.176,15,"First search - sounding hammer","plain/plain_chest_s01"),
	highSplice=at(16,-105,-34.75,-34.542,55,"Red search rope - upper splice",basket),
	lowSplice=at(16,-105,-34.75,-50.407,90,"Red search rope - lower splice",basket),
	homeward=at(14,-87,-39,-49.12,120,"Search route - homeward waymark",kit)
}

local function buildingReady()
	local b=getSceneObject(building)
	return b and SceneObject(b):isBuildingObject() and SceneObject(b):getZoneName()==zone
		and SceneObject(b):getTemplateObjectPath()=="object/building/general/cave_08_flatland_s03.iff"
end

local function validCell(d)
	if d.cell==0 then return true end
	local cell=getSceneObject(d.cell)
	return cell and SceneObject(cell):isCellObject() and SceneObject(cell):getParentID()==building
end

-- Both den rooms are one encounter. A pulled guard still cannot match the registered animal.
local function inDen(o)
	if not o or SceneObject(o):getZoneName()~=zone then return false end
	local cell=SceneObject(o):getParentID()
	if cell~=42000084 and cell~=42000085 then return false end
	local parent=getSceneObject(cell)
	return parent and SceneObject(parent):isCellObject() and SceneObject(parent):getParentID()==building
end

local function isSix(o)
	return inDen(o) and SceneObject(o):isAiAgent() and AiAgent(o):getCreatureTemplateName()=="terentatek"
end

function R.denOccupied()
	local id=readData(prefix.."denSpawn")
	local o=id~=0 and getSceneObject(id)
	return isSix(o) and not CreatureObject(o):isDead()
end

function R.credited(p,o)
	if not p or not o or readData(prefix.."denSpawn")~=SceneObject(o):getObjectID() then return false end
	if not SceneObject(p):isPlayerCreature() or not buildingReady() or not inDen(p) or not isSix(o)
		or not CreatureObject(o):isDead() or CreatureObject(p):isDead() then return false end
	local ghost=CreatureObject(p):getPlayerObject()
	return ghost and PlayerObject(ghost):isOnline() and SceneObject(p):getDistanceTo3d(o)<=40
end

local function matches(o,k,d)
	if not o or SceneObject(o):getZoneName()~=zone or SceneObject(o):getParentID()~=d.cell then return false end
	if not d.path then
		return SceneObject(o):isAiAgent() and AiAgent(o):getCreatureTemplateName()=="mora_cave_"..k
			and not CreatureObject(o):isDead()
	end
	return SceneObject(o):getTemplateObjectPath()==d.path
		and math.abs(SceneObject(o):getPositionX()-d.x)<0.5 and math.abs(SceneObject(o):getPositionY()-d.y)<0.5
		and (not d.h or math.abs(SceneObject(o):getPositionZ()-d.h)<0.5)
end

function R.identify(p,o)
	if not p or not o or not SceneObject(p):isPlayerCreature() or not CreatureObject(p):getPlayerObject()
		or CreatureObject(p):isDead() or CreatureObject(p):isIncapacitated() or SceneObject(p):getZoneName()~=zone then return end
	local cell=SceneObject(p):getParentID()
	if cell~=SceneObject(o):getParentID() or SceneObject(p):getDistanceTo3d(o)>(cell==0 and 7 or 5) then return end
	if cell==0 then
		local key=W.identify(p,o)
		if key=="orderly" or key=="taelan" then return key end
	end
	local id=SceneObject(o):getObjectID()
	for k,d in pairs(R.sites) do
		if d.cell==cell and readData(prefix..k)==id and matches(o,k,d) and validCell(d)
			and (cell==0 or (buildingReady() and math.abs(SceneObject(p):getPositionZ()-d.h)<2)) then return k end
	end
end

local function place(k,d)
	if not validCell(d) then return end
	local id=readData(prefix..k)
	if id~=0 and matches(getSceneObject(id),k,d) then return end
	local h=d.h or getWorldFloor(d.x,d.y,zone)
	if not h or h==0 then return end
	local o
	if d.path then o=spawnSceneObject(zone,d.path,d.x,h,d.y,d.cell,math.rad(d.angle))
	else o=spawnMobile(zone,"mora_cave_"..k,0,d.x,h,d.y,d.angle,0) end
	if not matches(o,k,d) then
		if o then SceneObject(o):destroyObjectFromWorld() end
		printLuaError("MorabandCave: unable to place "..k)
		return
	end
	if d.path then
		SceneObject(o):setCustomObjectName(d.label)
		SceneObject(o):setObjectMenuComponent("MorabandCaveMenu")
	else
		AiAgent(o):addObjectFlag(AI_STATIONARY)
	end
	writeData(prefix..k,SceneObject(o):getObjectID())
end

function R.start(s)
	if not isZoneEnabled(zone) then return end
	local run=readData(prefix.."run")+1
	writeData(prefix.."run",run)
	s:checkSites(nil,tostring(run))
end

local chatter={
	{"bren","Stand on that end for me, would you? Just till I've got the knot."},
	{"lysa","That's the last clean sample tray, Bren. Take your boots off it."},
	{"bren","Feel that in the wire? Put your thumbnail to it."},
	{"lysa","We took these pictures from the same perch. Look at the little chip out of the edge."}
}
function R.checkSites(s,_,token)
	if not isZoneEnabled(zone) or tonumber(token)~=readData(prefix.."run") then return end
	if buildingReady() then
		for k,d in pairs(R.sites) do place(k,d) end
		local turn=readData(prefix.."turn")
		local line=chatter[turn%#chatter+1]
		local id=readData(prefix..line[1])
		local o=id~=0 and getSceneObject(id)
		if matches(o,line[1],R.sites[line[1]]) and not CreatureObject(o):getConversationSession()
			and next(SceneObject(o):getPlayersInRange(15) or {}) then
			CreatureObject(o):doAnimation("manipulate_medium")
			spatialChat(o,line[2])
			writeData(prefix.."turn",turn+1)
		end
	end
	createEvent(90000,s.screenplayName,"checkSites",nil,token)
end

return R
