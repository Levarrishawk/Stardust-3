-- Run with Lua 5.3 from the Stardust-3 root. Use the actual screenplay
-- callbacks; mock only the Core3 object, event, terrain and survey boundary.
local root="MMOCoreORB/bin/scripts/screenplays/"
function includeFile(file) dofile(root..file) end
ScreenPlay={}
function ScreenPlay:new(t) return setmetatable(t,{__index=self}) end
function registerScreenPlay() end
-- Keep the test fleet identical across C libraries and Lua versions.
local seed=501
function getRandomNumber(a,b)
	seed=seed*16807%2147483647
	return a+math.floor(seed/2147483647*(b-a+1))
end
includeFile("cities/city.lua")
includeFile("cities/alderaan_aldera_city.lua")
local city,T = AlderaCityScreenPlay,AlderaTraffic
local now=1800000000000
local data, fleet, obstacles = {},{},{}
local terrain,clearance = 27.6,1000
local outerMoves,impacts,stops = 0,0,0
local scheduler,wake
local fixtures,nextProp={},3000
function getTimestampMilli() return now end
function readData(k) return data[k] or 0 end
function writeData(k,v) data[k]=v end
function isZoneEnabled(zone) return zone=="alderaan" end
function getTerrainHeight() return terrain end
local object={}
object.__index=object
function object:getObjectID() return self.id end
function object:getZoneName() return self.zone end
function object:getParentID() return self.parent or 0 end
function object:getSlottedObject(key) assert(key=="rider") return self.rider end
function object:isAiAgent() return self.npc end
function object:isDead() return false end
function object:isInCombat() return false end
function object:isPet() return false end
function object:getNumberOfPlayersInRange() return self.players or 0 end
function object:checkCooldownRecovery(key)
	assert(key==(self.npc and "alderaTrafficCrossing" or "alderaWalkerCheck"))
	return now>=(self.expires or 0)
end
function object:addCooldown(key,duration)
	assert(self:checkCooldownRecovery(key))
	self.expires=now+duration
end
function object:setMovementState() end
function object:stopWaiting() end
function object:setWait() end
function object:setNextPosition(x,z,y) self.nextX,self.nextY=x,y end
function object:executeBehavior() self.walking=true end
function object:getPositionX() return self.x end
function object:getPositionY() return self.y end
function object:getPositionZ() return self.z end
function object:setDirectionalHeading(a) self.angle=a end
function object:teleport(x,z,y,cell)
	assert(cell==0 and x==x and y==y)
	local dist=math.sqrt((x-self.x)^2+(y-self.y)^2)
	assert(dist<=1.801,"movement exceeded speed limit")
	self.travel=self.travel+dist
	self.x,self.z,self.y=x,z,y
end
function object:getPaletteColorCount() return 256 end
function object:setCustomizationVariable() end
function object:setPvpStatusBitmask() end
function object:destroyObjectFromWorld()
	assert(fixtures[self.id]==self)
	fixtures[self.id]=nil
end
function getSceneObject(id) return fixtures[id] end
function object:setCustomObjectName() end
function object:setOptionBit() end
function object:clearOptionBit() end

-- Load Core3's wrapper pool so a second SceneObject lookup rebinds the
-- first one, just like the server. Only the native methods are simulated.
local function newWrapper()
	local current
	local wrapper={}
	function wrapper:_setObject(p) current=p end
	for key,method in pairs(object) do
		if type(method)=="function" then
			wrapper[key]=function(_,...) return method(current,...) end
		end
	end
	return wrapper
end
LuaSceneObject,LuaCreatureObject,LuaTangibleObject=newWrapper,newWrapper,newWrapper
LuaAiAgent,LuaPlayerObject,LuaBuildingObject=newWrapper,newWrapper,newWrapper
LuaCityRegion,LuaActiveArea,LuaWaypointObject,LuaMissionObject=newWrapper,newWrapper,newWrapper,newWrapper
LuaShipObject,LuaPobShipObject,LuaShipAiAgent=newWrapper,newWrapper,newWrapper
dofile("MMOCoreORB/bin/scripts/managers/object/object_manager.lua")

function spawnSceneObject(zone,model,x,z,y,cell,heading)
	if model and model:find("object/tangible/alderaan/",1,true) then
		nextProp=nextProp+1
		local p=setmetatable({zone=zone,id=nextProp,x=x,y=y,z=z,model=model},object)
		fixtures[p.id]=p
		return p
	end
	local p=setmetatable({zone=zone,id=#fleet+1,x=x,y=y,z=z,angle=heading,speed=0,travel=0,model=model},object)
	fleet[#fleet+1]=p
	return p
end
function spawnMobile() return setmetatable({npc=true,id=1000+#fleet},object) end
function mountNpc(n,p) p.rider=n return true end
function createEvent(delay,screen,key,p,args)
	assert(screen==city.screenplayName)
	if key=="coordinateTraffic" then
		scheduler=args
	elseif key=="resumeTrafficWalker" then
		assert(delay==3000 and p.npc)
		wake={p,args}
	else
		assert(p and key=="moveMountedSpeederPatrol" and delay>=100)
		p.state=args
	end
end
function canMoveVehiclePatrol(p,x,z,y,v)
	outerMoves=outerMoves+1
	-- Mirror the district patrol's spacing, crossing priority and stall timer.
	-- Do not simulate native pathfinding around off-lane obstacles.
	if not p.lx or (p.lx-p.x)^2+(p.ly-p.y)^2>0.01 then
		p.lx,p.ly,p.watch=p.x,p.y,now+8000
	elseif now>=p.watch then
		p.bypass,p.watch=now+2000,now+8000
	end
	if p.bypass and now<p.bypass then return true end
	local dx,dy=x-p.x,y-p.y
	local dist=math.sqrt(dx*dx+dy*dy)
	if dist<0.01 then return true end
	for _,o in ipairs(fleet) do
		local u,w=o.x-p.x,o.y-p.y
		if p~=o and (u-dx)^2+(w-dy)^2<=u*u+w*w+0.01 then
			local t=math.min(1,math.max(0,(u*dx+w*dy)/(dist*dist)))
			if (u-dx*t)^2+(w-dy*t)^2<35^2 and
					(dx*math.sin(o.angle)+dy*math.cos(o.angle)>=0.5*dist or p.id>o.id) then
				return false
			end
		end
	end
	return true
end
function checkVehiclePatrolImpact(p,x,z,y,speed)
	if speed==0 then
		assert(x==p.x and y==p.y)
		stops=stops+1
	else
		impacts=impacts+1
	end
	p.speed=speed
end
function surveyAlderaTraffic(p,dx,dy,width,entry)
	assert(math.abs(dx*dx+dy*dy-1)<0.00001 and width>0 and width<=3)
	local nearby={}
	for _,o in ipairs(obstacles) do nearby[#nearby+1]=o end
	local limit=entry and 92^2 or 46^2
	for _,other in ipairs(fleet) do
		if p~=other and (p.x-other.x)^2+(p.y-other.y)^2<limit then
			nearby[#nearby+1]={other.x,other.y,math.sin(other.angle)*other.speed,math.cos(other.angle)*other.speed,true}
		end
	end
	return nearby,clearance
end

local function step(p)
	local args=p.state
	p.state=nil
	city:moveMountedSpeederPatrol(p,args)
	assert(p.state,"driver dropped")
end
local function driver(road,idx,x,y,name)
	local s={x,y,heading=0,road=road,index=idx}
	local p=spawnSceneObject("alderaan",name,x,terrain,y,0,0)
	p.rider=spawnMobile()
	T.assign(p.id,SceneObject(p))
	p.state=T.driver(p.id,name or "landspeeder_v35",s)
	return p
end
local function tick(n)
	for i=1,n do
		now=now+100
		if i%2==1 then T.coordinate(#fleet,now) end
		for _,p in ipairs(fleet) do step(p) end
	end
end
local function reset()
	data,fleet,obstacles,fixtures={},{},{},{}
	clearance,terrain=1000,27.6
end
local function decode(p)
	local r,i,n,t=p.state:match("^%d+,[%w_]+,%d+,(%d+),(%d+),(%d+),(%d+),")
	return tonumber(r),tonumber(i),tonumber(n),tonumber(t)
end

local function same(a,b)
	return math.abs(a[1]-b[1])<0.0001 and math.abs(a[2]-b[2])<0.0001
end

local choices=0
for id,turn in pairs(T.turns) do
	choices=choices+1
	assert(turn.departure~=turn.arrival and turn.conflict[id]>0)
	for _,trip in ipairs(T.roads) do
		if trip.arrival==turn.departure then assert(same(trip[#trip],turn[1])) end
		if trip.departure==turn.arrival then assert(same(trip[1],turn[#turn])) end
	end
	for i,p in ipairs(turn) do
		local x,y=p[1]-1150,p[2]+1383
		assert(x*x+y*y>=12^2-0.001,"fountain clearance")
		assert(math.abs(x)<=20 or math.abs(y)<=22,"outside boulevard")
		if i>1 then
			local a=turn[i-1]
			assert((a[1]-p[1])^2+(a[2]-p[2])^2<=1.8^2,"turn sampling")
		end
	end
end
assert(choices==16)

-- The first event must advance the vehicle and schedule another event
-- even though looking up its rider reuses the default scene wrapper.
reset()
local first=driver(1,#T.roads[1],1030,-1391)
assert(first.id~=first.rider.id)
step(first)
assert(first.x>1030 and first.rider.x==nil,"movement went to the wrong object")

-- Stop before an ordinary pedestrian. No eight-second bypass, lateral jump,
-- repeated zero-speed broadcast, or impact callback on stationary retries.
reset()
local p=driver(1,#T.roads[1],1030,-1391)
tick(35)
assert(p.speed>5 and p.speed<14)
local origin=p.x
obstacles={{origin+30,p.y,0,0,false}}
local log,report=print,{}
print=function(line) report[#report+1]=line end
tick(250)
assert(p.x>origin and p.x<origin+24 and p.y==-1391 and p.speed==0)
assert(stops==1 and outerMoves==0)
local stopped=p.x
tick(120)
assert(p.x==stopped and stops==1)
print=log
assert(#report==1 and report[1]:find("reason=pedestrian at",1,true),"missing or repeated hold report")
obstacles={}
tick(1)
assert(p.x>stopped and p.speed>0 and p.speed<0.4)

-- A walker entering the lane should trigger braking before reaching it.
reset()
p=driver(1,#T.roads[1],1005,-1391)
tick(60)
local approach=p.speed
assert(approach>=9)
obstacles={{p.x+20,p.y+5,0,-4,false}}
tick(1)
assert(p.speed<approach)
obstacles[1][4]=4
local braking=p.speed
tick(1)
assert(p.speed>braking)

-- A parked vehicle and a blocked piece of scenery must also hold the driver.
reset()
p=driver(1,#T.roads[1],1020,-1391)
obstacles={{1040,-1391,0,0,true}}
tick(180)
assert(p.speed==0 and p.x<1028)
obstacles={}
clearance=4
stopped=p.x
tick(100)
assert(p.x==stopped)
clearance=1000
terrain=31
tick(2)
assert(p.x==stopped)
terrain=27.6
tick(4)
assert(p.x>stopped)
local state=p.state
p.zone="naboo"
assert(T.move(p,state,100)==nil)
p.zone="alderaan"
p.rider=nil
assert(T.move(p,state,100)==nil and T.move(nil,state,100)==nil)

-- Simultaneous opposite through movements can run together. A conflicting
-- left turn waits and acquires the space after abandoned tickets expire.
reset()
local prefix="Aldera:traffic:"
local function submit(slot,id,expiry)
	local key=(now+slot)*100+id
	writeData(prefix.."ticket"..slot,key)
	writeData(prefix.."expires"..slot,now+expiry)
	writeData(prefix.."progress"..slot,1)
	return key
end
local a,b,c=submit(1,13,2000),submit(2,31,2000),submit(3,43,3000)
T.coordinate(3,now)
assert(readData(prefix.."grant1")==a and readData(prefix.."grant2")==b)
assert(readData(prefix.."grant3")==0)
T.coordinate(3,now+2100)
assert(readData(prefix.."grant3")==c)

-- An older request from the west gets priority over a new conflicting
-- movement, but its own preference must not hide a physically clear exit.
reset()
a=submit(1,24,2000)
writeData(prefix.."grant1",a)
writeData(prefix.."progress1",10)
submit(2,13,2000)
writeData(prefix.."ticket2",(now-10000)*100+13)
submit(3,42,2000)
T.coordinate(3,now)
assert(readData(prefix.."grant2")==0 and readData(prefix.."grant3")==0)
assert(readData(prefix.."open13")==0 and readData(prefix.."open56")>now)

-- A follower cannot reserve the junction through the car at the stop line.
reset()
local lead=driver(1,#T.roads[1],1115.9,-1391)
local follower=driver(1,#T.roads[1],1106,-1391,"speederbike_swoop")
tick(1)
assert(readData(prefix.."ticket1")~=0 and readData(prefix.."ticket2")==0)
local _,_,planned=decode(lead)
local endPoint=T.roads[planned][1]
obstacles={{endPoint[1],endPoint[2],0,0,true}}
tick(3)
assert(lead.x<1116 and readData(prefix.."ticket1")==0)
tick(1)
local _,_,rerouted=decode(lead)
assert(T.roads[planned].departure~=T.roads[rerouted].departure)
assert(lead.x<1116 and follower.x<lead.x-7)
local revised=readData(prefix.."ticket1")
assert(revised%100==10+T.roads[rerouted].departure and readData(prefix.."grant1")~=revised)
tick(30)
assert(lead.x>1116 and readData(prefix.."grant1")==revised and follower.x<lead.x-7)
obstacles={}
tick(200)
assert(lead.travel>30 and follower.travel>10)

-- With a pedestrian already on the selected arc, withdraw the request
-- before entering the fountain and select another exit.
reset()
lead=driver(1,#T.roads[1],1115.9,-1391)
tick(1)
local _,_,outbound=decode(lead)
local path=T.turns[10+T.roads[outbound].departure]
local obstruction=path[#path-6]
obstacles={{obstruction[1],obstruction[2],0,0,false}}
tick(1)
assert(readData(prefix.."ticket1")==0 and lead.x<1116)
tick(12)
local _,_,alternate=decode(lead)
assert(T.roads[outbound].departure~=T.roads[alternate].departure)

-- Opposing through traffic in both lanes can move on green. Red admits
-- only a yielding right turn. Old lamps must be retired on every phase.
reset()
T.startSignals(now)
local function aspect(suffix)
	local prop=fixtures[readData(prefix.."lamps")]
	assert(prop and prop.model:find("signal_"..suffix..".iff",1,true))
	local count=0
	for _ in pairs(fixtures) do count=count+1 end
	assert(count==6,"missing or duplicate lamps / road strips")
end
aspect("red")
T.startSignals(now)
local across,curb,opposite,vertical=submit(1,13,30000),submit(2,57,30000),submit(3,31,30000),submit(4,24,30000)
T.coordinate(4,now)
assert(readData(prefix.."grant1")==0 and readData(prefix.."grant4")==0)
now=now+800
T.coordinate(4,now)
aspect("ew_green")
assert(readData(prefix.."grant1")==across and readData(prefix.."grant2")==curb)
assert(readData(prefix.."grant3")==opposite and readData(prefix.."grant4")==0)
now=now+15200
T.coordinate(4,now)
aspect("ew_amber")
now=now+1600
T.coordinate(4,now)
aspect("red")
now=now+800
T.coordinate(4,now)
aspect("ns_green")
assert(readData(prefix.."grant4")==0,"released conflicting green too early")
for i=1,3 do writeData(prefix.."ticket"..i,0) end
T.coordinate(4,now)
assert(readData(prefix.."grant4")==vertical)
submit(1,13,20000)
now=now+15200
T.coordinate(4,now)
aspect("ns_amber")
reset()
T.startSignals(now)
local right=submit(1,56,2000)
T.coordinate(1,now)
assert(readData(prefix.."grant1")==right)

-- A north-side driver can spend part of the same hold on red and part
-- waiting for a car still crossing on the previous green.
do
	reset()
	local saved=seed
	T.startSignals(now)
	local crossing=submit(2,32,30000)
	local car=driver(4,#T.roads[4],1142,-1348.9,"speederbike_swoop")
	report={}
	print=function(line) report[#report+1]=line end
	for i=1,205 do
		now=now+100
		if i%2==1 then T.coordinate(2,now) end
		step(car)
	end
	print=log
	assert(readData(prefix.."grant2")==crossing and car.speed==0)
	assert(#report==1 and report[1]:find("reason=junction grant lane=4 phase=4 requested=4[23] phaseAge=%d+%.%ds"))
	writeData(prefix.."ticket2",0)
	tick(5)
	assert(car.speed>0 and car.y< -1349)
	seed=saved
end

-- Same sample of drivers 19 m from the north line. An opposing through
-- grant rules out a left for now, but both routes must stay possible.
do
	local saved=seed
	local function countLeft(phase,opposing)
		reset()
		T.startSignals(now)
		writeData(prefix.."phase",phase)
		if opposing then submit(2,24,2000) end
		T.coordinate(2,now)
		local left=0
		for i=1,100 do
			fleet={}
			local car=driver(4,#T.roads[4],1142,-1330)
			seed=i*1270 -- Sweep the same range of route rolls each time.
			step(car)
			local _,_,planned=decode(car)
			if T.roads[planned].departure==3 then left=left+1 end
			assert(readData(prefix.."ticket1")==0,"route choice reserved intersection")
		end
		return left
	end
	local free,busy,red=countLeft(4,false),countLeft(4,true),countLeft(1,false)
	assert(busy>0 and red>0 and busy<free and red<free,"median turn preference")
	seed=saved
end

-- A cautious driver with a clear grant at each stop line can cross
-- from rest in 8.5 s through or one busy green (10.6 s) for the left turn.
do
	local saved=seed
	for _,case in ipairs({
		{6,1184.1,-1375,31,1}, {2,1158,-1417.1,24,64000},
		{1,1115.9,-1391,14,127000}, {4,1142,-1348.9,42,1}
	}) do
		local road,x,y,turn,roll=case[1],case[2],case[3],case[4],case[5]
		reset()
		T.startSignals(now)
		writeData(prefix.."phase",T.turns[turn].departure%2==1 and 1 or 4)
		seed=1 -- Minimum driver style.
		local car=driver(road,#T.roads[road],x,y)
		seed=roll
		tick(1)
		assert(readData(prefix.."ticket1")%100==turn and car.speed==0)
		local crossing=T.turns[turn]
		local done=false
		local greenTicks=turn==14 and 106 or 85
		for i=1,greenTicks do
			tick(1)
			local current,_,_,active=decode(car)
			if active==turn then
				assert(car.speed<=crossing[1].limit,"junction speed limit")
			elseif current~=road then
				done=true
				break
			end
		end
		assert(done,"missed clear green for movement "..turn)
	end
	seed=saved
end

-- A stopped car in the adjacent lane does not halt a passing driver.
for _,pair in ipairs({{1,9},{2,10},{4,11},{3,6}}) do
	for lane=1,2 do
		reset()
		local near=T.roads[pair[lane]]
		local other=T.roads[pair[3-lane]]
		local a,b=near[1],near[2]
		local dx,dy=(b[1]-a[1])/b.along,(b[2]-a[2])/b.along
		local car=driver(pair[lane],2,a[1],a[2])
		obstacles={{other[1][1]+30*dx,other[1][2]+30*dy,0,0,true}}
		tick(65)
		assert(car.travel>35 and car.speed>5,"parallel lane became a queue")
	end
end

-- The medical feeder waits south of both lanes for oncoming traffic.
reset()
local leg=T.roads[6]
local target
for i,v in ipairs(leg) do if v[2]==-1407 then target=i end end
p=driver(6,target,1255,-1425)
obstacles={{1250,-1391,0,0,true}}
tick(180)
assert(p.speed==0 and p.y<=-1412)
obstacles={}
tick(120)
assert(p.y>-1383)

-- Reproduce the former medical pedestrian endpoint beside the crossing.
-- A driver who cannot pull out must let both boulevard lanes keep going.
reset()
local held=driver(6,target,1255,-1412)
local west=driver(3,#T.roads[3]-1,1278,-1364.6)
local east=driver(3,2,1236,-1391)
obstacles={{1255,-1405,0,0,false}}
tick(100)
assert(held.y==-1412 and west.x<1260 and east.x>1260)
obstacles={}
tick(150)
assert(held.y>-1383)

-- The same applies on the west boulevard beside the bank.
reset()
held=driver(5,#T.roads[5]-1,970,-1409.8)
east=driver(9,#T.roads[9],950,-1399)
obstacles={{975,-1407.8,0,0,false}}
tick(100)
assert(held.x==970 and east.x>975)
obstacles={}
tick(150)
assert(held.x>997)

-- The bank feeder can join behind a slow or stopped leader, with a
-- full vehicle length of separation and without using the stall bypass.
reset()
held=driver(5,#T.roads[5]-1,970,-1409.8)
obstacles={{1000,-1399,0,0,true}}
tick(200)
assert(held.x>980 and held.x<=986.001 and held.speed==0)
obstacles={}
tick(80)
assert(held.x>997)

-- Both eastbound lanes yield while the Medical crossing is committed.
-- The outer westbound lane has a separate path and stays open.
reset()
west=driver(3,#T.roads[3]-1,1278,-1364.6)
east=driver(3,2,1236,-1391)
local outside=driver(6,2,1236,-1399)
obstacles={{1255,-1412,0,0,true}}
writeData(prefix.."medicalReady",now+500)
tick(3)
assert(east.x==1236 and outside.x==1236 and west.x<1278)
tick(12)
assert(east.x>1236 and outside.x>1236)

-- Give the curb lane the next gap after a Bank feeder crosses.
for priority=0,1 do
	reset()
	local bank=driver(5,#T.roads[5]-1,970,-1409.8)
	local eastbound=driver(9,#T.roads[9],950,-1399)
	writeData(prefix.."eastPriority",priority)
	tick(3)
	assert((eastbound.x>950)==(priority==1))
	assert((bank.x>970)==(priority==0))
	assert(readData(prefix.."eastPriority")==1-priority)
end

-- Crossing an exit 70 m away must not veto a through movement.
-- A pedestrian who remains in the lane must still prevent entry.
reset()
lead=driver(1,#T.roads[1],1115.9,-1391)
seed=10000 -- Select the eastbound through route.
obstacles={{1186,-1391,0,1.9,false}}
tick(1)
assert(readData(prefix.."ticket1")%100==13)
obstacles[1][4]=0
tick(1)
assert(readData(prefix.."ticket1")==0 and lead.x<1116)

-- Startup must be safe before the first cityPatrol event and in a
-- worker that loads its own screenplay without calling spawnMobiles.
local routes=city.pedestrianRoutes
assert(routes and routes[9].points[1][2]==-1424 and routes[9].points[2][2]==-1424)
reset()
local walker=spawnMobile()
walker.zone="alderaan"
writeData(walker.id..":AlderaCity:route",9)
writeData(walker.id..":AlderaCity:point",1)
city:walkPatrol(walker)
assert(walker.walking and walker.nextX==941.25 and walker.nextY==-1424)
local x,y=T.pedestrianStart({1100,-1410},{1100,-1230},0.07)
assert(x==1100 and math.abs(y+1391)>=4 and math.abs(y+1399)>=4)
for _,pct in ipairs({0.01,0.96}) do
	local a,b=routes[9].points[1],routes[9].points[2]
	local u,v=T.pedestrianStart(a,b,pct)
	assert(u>=a[1] and u<=b[1] and v<=-1423)
end

-- The lamp and planter leave an asymmetric opening. Sweep the widest
-- vehicle through the median before it starts the left turn.
reset()
p=driver(6,target,1255,-1425,"landspeeder_xp38")
for i=1,150 do
	tick(1)
	if math.abs(p.y+1383)<4 then
		assert(p.x-2.72>1252.25 and p.x+2.72<1262-3.46,"medical median clearance")
	end
end
assert(p.x<1240 and p.y>-1375)

-- Hold a line of V-35s beyond the district watchdog, including a
-- vehicle on the far side of the bend. Release only when the walker leaves.
local function checkBend(road,leadX,leadY,approachX,firstY,secondY,walkX,releasedX)
	reset()
	local path=T.roads[road]
	local approach
	for i,pt in ipairs(path) do if i>1 and pt.bend and path[i-1].outer then approach=i break end end
	local front=driver(road,road==5 and #path-2 or #path-1,leadX,leadY)
	driver(road,approach,approachX,firstY)
	local last=driver(road,approach,approachX,secondY)
	obstacles={{walkX,leadY,0,0,false}}
	for i=1,180 do
		tick(1)
		for j=2,#fleet do
			local a,b=fleet[j-1],fleet[j]
			assert((a.x-b.x)^2+(a.y-b.y)^2>=12.5^2,"vehicles stacked at feeder bend")
		end
	end
	assert(front.speed==0 and last.speed==0)
	obstacles={}
	tick(180)
	assert((last.x-releasedX)*(walkX-leadX)>0,"feeder queue did not drain")
end
checkBend(5,825,-1418.5,809,-1396,-1378,835,840)
checkBend(3,1340,-1364.6,1364,-1354,-1338,1331,1330)

-- An off-screen pedestrian can have its patrol suspended mid-crossing.
-- Revalidate the actual NPC when the delayed callback runs under its lock.
reset()
p=driver(1,#T.roads[1],1030,-1391)
local sleeper=spawnMobile()
sleeper.zone,sleeper.x,sleeper.y="alderaan",1037,-1391
function getCreatureObject(id) if id==sleeper.id then return sleeper end end
function readStringData(key) return data[key] end
obstacles={{sleeper.x,sleeper.y,0,0,false,sleeper.id,0}}
tick(30)
assert(wake and wake[1]==sleeper and p.x==1030 and p.speed==0)
local function resume() city:resumeTrafficWalker(wake[1],wake[2]) end
resume()
assert(not sleeper.walking,"unrelated NPC woken")
writeData(sleeper.id..":AlderaCity:route",9)
sleeper.players=1
resume()
assert(not sleeper.walking,"attended walker woken")
sleeper.players=0
sleeper.x=1038
resume()
assert(not sleeper.walking,"moving walker woken")
sleeper.x=1037
resume()
assert(sleeper.walking and sleeper.expires==now+12000)
sleeper.walking=false
resume()
assert(not sleeper.walking,"double wake")
local priorPrint=print
report={}
print=function(line) report[#report+1]=line end
tick(180)
print=priorPrint
assert(p.x==1030 and p.speed==0 and #report==1)
assert(report[1]:find("id="..sleeper.id.." players=0",1,true))
writeData(sleeper.id..":AlderaCity:route",0)
data[sleeper.id..":patrolPoints"]="alderaSidewalk1Npc1"
resume()
assert(sleeper.walking,"sidewalk patrol not resumed")
obstacles={}
tick(1)
assert(p.x>1030)

-- A V-35 at the Starport return can stop while a player is still nearby.
-- Losing the observer just after a report must not put the crossing to
-- sleep until the next minute's report. A retry never bypasses the walker.
do
	reset()
	local saved=seed
	local approach
	for i,pt in ipairs(T.roads[3]) do
		if pt.bend and T.roads[3][i-1].outer then approach=i break end
	end
	p=driver(3,approach,1364,-1339.7,"landspeeder_v35")
	sleeper.x,sleeper.y,sleeper.players,sleeper.walking=1361.4,-1348.6,1,false
	sleeper.expires=nil
	data[sleeper.id..":patrolPoints"]="alderaSidewalk34Npc1"
	obstacles={{sleeper.x,sleeper.y,0,0,false,sleeper.id,1}}
	wake,report=nil,{}
	print=function(line) report[#report+1]=line end
	tick(225)
	assert(not wake and #report==1 and p.speed==0)
	sleeper.players,obstacles[1][7]=0,0
	tick(1)
	assert(wake and wake[1]==sleeper,"walker recovery gated by console timer")
	local firstCheck,stopY=wake,p.y
	tick(30)
	assert(wake==firstCheck,"duplicate pending walker check")
	resume()
	assert(sleeper.walking)
	tick(21)
	assert(wake~=firstCheck and #report==1 and p.y==stopY and p.speed==0)
	print=priorPrint
	obstacles={}
	tick(30)
	assert(p.y< -1348.6 and p.speed>0)
	seed=saved
end

-- The three persistent pedestrian holds from the Starport, Bank and West
-- queues. Keep each pedestrian stationary while every hull passes the bend.
local function passWalker(road,index,x,y,wx,wy,exitX,exitY)
	for _,models in ipairs({city.mountedSpeederTemplates,city.mountedSpeederAdditionalTemplates}) do
		for _,model in ipairs(models) do
			reset()
			obstacles={{wx,wy,0,0,false}}
			local car=driver(road,index,x,y,model)
			local passed=false
			for frame=1,200 do
				now=now+100
				step(car)
				if (car.x-exitX)*(road==3 and -1 or 1)>0 and math.abs(car.y-exitY)<1 then
					passed=true
					break
				end
			end
			assert(passed,
				("stalled %s on road %d at %.1f,%.1f"):format(model,road,car.x,car.y))
		end
	end
end
passWalker(1,2,936,-1375,889.1,-1383.2,930,-1391)
for _,road in ipairs({3,5}) do
	local route=T.roads[road]
	local i=2
	while not (route[i].bend and route[i-1].outer) do i=i+1 end
	local a,b=route[i-2],route[i-1]
	if road==3 then
		passWalker(road,i-1,1400,b[2]+(1400-b[1])*(a[2]-b[2])/(a[1]-b[1]),1360,-1332.1,1335,-1364.6)
	else
		passWalker(road,i,b[1],-1370,804.1,-1406.6,845,-1418.5)
	end
end

-- Exercise the same event state the server hands across worker VMs.
-- Force a particular choice once, then let the driver keep or extend it.
local function depart(road,line)
	reset()
	local a=T.roads[road][1]
	local car=driver(road,2,a[1],a[2])
	car.state=car.state:gsub(",%d+$",","..line)
	return car
end
for _,id in ipairs({2,4,10,11}) do
	local route=T.roads[id]
	local depths,radii={},{}
	for i,line in ipairs(route.lines) do
		assert(same(route[1],line[1]) and same(route[#route],line[#line]))
		depths[line[2][2]]=true
		radii[line[3].radius]=true
		local car=depart(id,i)
		for frame=1,300 do
			tick(1)
			local _,idx=decode(car)
			if idx>=14 then
				assert(car.speed>7 and car.speed<12,"turning speed")
				assert(tonumber(car.state:match(",(%d+)$"))==i,"line changed on clear road")
				break
			end
			assert(frame<300,"turn not reached")
		end
	end
	assert(next(depths,next(depths)) and next(radii,next(radii)),"identical U-turns")
end

-- Use the cross street directly with a clear gap. Continue down the
-- boulevard if an oncoming vehicle occupies the receiving lane.
for _,id in ipairs({12,13}) do
	local car=depart(id,0)
	tick(140)
	if id==12 then
		assert(car.x<1120 and math.abs(car.y+1307.5)<0.1)
	else
		assert(car.x>1178 and math.abs(car.y+1478)<0.1)
	end
	car=depart(id,0)
	obstacles=id==12 and {{1134,-1280,0,-12,true}} or {{1166,-1500,0,12,true}}
	tick(90)
	assert((id==12 and decode(car)==4 and car.y>-1323.5) or (id==13 and decode(car)==2 and car.y<-1464.5))
end

-- The outer Capitol turn must stay outside even the deepest inner
-- turnaround. Protect the swept corners when two models are on the arc.
do
	local saved=seed
	for _,line in ipairs(T.roads[10].lines) do
		assert(line[2][2]<=T.roads[2][2][2],"Capitol curb turn cuts inside the median turn")
	end
	local function checkCorners(car,x,y)
		obstacles={{x,y,0,0,true}}
		tick(100)
		local gap=math.sqrt((car.x-x)^2+(car.y-y)^2)
		assert(car.speed==0 and gap>=math.sqrt(2.91^2+1.81^2)+6.6,"front corner clipped the turning V-35")
		obstacles={}
		tick(10)
		assert(car.speed>0,"follower did not restart")
	end
	reset()
	local start=T.roads[10].lines[1][9]
	local leader=T.roads[10].lines[3][22]
	seed=8250
	local car=driver(10,10,start[1],start[2],"landspeeder_x34")
	car.state=car.state:gsub(",%d+$",",1")
	checkCorners(car,leader[1],leader[2])
	reset()
	seed=8250
	checkCorners(driver(5,27,1134,-1292,"landspeeder_x34"),1124.41,-1307.5)
	seed=saved
end

-- A Bank-bound car may stop just outside the straight sight line.
reset()
p=driver(11,#T.roads[11],1134,-1260,"barc_speeder")
obstacles={{1129,-1306.4,0,0,true}}
tick(100)
assert(p.speed==0 and p.y>-1301,"clipped turning leader")
obstacles={}
tick(30)
assert(p.speed>0)

-- The rear of a V-35 can still span the curb lane after its center
-- turns off toward the Bank or Medical alley. The median stays open.
do
	local saved=seed
	for _,road in ipairs({10,11}) do
		reset()
		local sign=road==11 and -1 or 1
		local x,y=1150+16*sign,road==11 and -1307.5 or -1478
		local car=driver(road,#T.roads[road],x,y-15*sign,"landspeeder_x34")
		local median={1150+8*sign,y,0,0,true}
		obstacles={{x+7.8*sign,y,0,0,true},median}
		tick(90)
		assert(car.speed==0 and (y-car.y)*sign>2.91+2.48,"clipped long turning vehicle")
		obstacles={median}
		tick(50)
		assert((car.y-y)*sign>0,"median vehicle blocked curb lane")
	end
	seed=saved
end

-- Both alleys must carry a long V-35 through the connections and back
-- to the fountain without handing off to the district stall bypass.
for _,id in ipairs({7,8}) do
	local car=depart(id,0)
	local mouth,exit=false,false
	local before=outerMoves
	for frame=1,1800 do
		tick(1)
		if id==7 then
			if math.abs(car.x-1210)<1 and math.abs(car.y+1478)<0.1 then mouth=true end
			if mouth and car.y>-1440 and math.abs(car.x-1255)<1 then exit=true end
		else
			if math.abs(car.x-1120)<1 and math.abs(car.y+1532)<0.1 then mouth=true end
			if mouth and car.x<1100 and math.abs(car.y+1658.5)<1 then exit=true end
		end
		local _,_,_,turn=decode(car)
		if turn~=0 then break end
		assert(frame<1800,"alley failed to rejoin traffic")
	end
	assert(mouth and exit and outerMoves==before,"alley route skipped a connection")
end

-- Exercise the populated sidewalks, including walkers crossing the far exit.
local northSouth,eastWest=routes[1].points,routes[2].points
local function addWalkers(phase)
	local walkers={}
	local function walk(x,y,u,v,speed,offset)
		local length=math.sqrt((u-x)^2+(v-y)^2)
		local dx,dy=(u-x)/length,(v-y)/length
		local time=length/speed
		local actor={x,y,0,0,false}
		obstacles[#obstacles+1]=actor
		walkers[#walkers+1]=function(seconds)
			local t=(seconds+offset)%(2*(time+7))
			local reverse=t>=time+7
			if reverse then t=t-time-7 end
			local velocity=t<time and speed or 0
			local d=math.min(t*speed,length)
			if reverse then d,velocity=length-d,-velocity end
			actor[1],actor[2],actor[3],actor[4]=x+d*dx,y+d*dy,velocity*dx,velocity*dy
		end
	end
	for i,patrol in ipairs(city.patrolMobiles) do
		local pts=city.patrolPoints[patrol[1]]
		local x=pts[1][1]
		if i%2==1 and x>=1100 and x<=1196 and x==pts[2][1] and pts[1][3]~=pts[2][3] then
			walk(x,pts[1][3],x,pts[2][3],1.9,(i-1)*35+3*phase)
		end
	end
	-- Stagger the medical feeder, east-west sidewalk and curb patrols.
	walk(1250,-1495,1250,-1405,1.6,phase)
	walk(1250,-1495,1250,-1405,1.9,phase+61)
	walk(1250,-1495,1250,-1405,1.7,phase+91)
	for _,offset in ipairs({101,119,303,376}) do walk(939,-1406,1350,-1406,1.9,offset+phase) end
	-- Advance the curb walkers through the actual painted crosswalk waypoints.
	local function circuit(points,speed,offset)
		local loop,total={},0
		for i,a in ipairs(points) do
			local b=points[i%#points+1]
			local dx,dy=b[1]-a[1],b[2]-a[2]
			local time=math.sqrt(dx*dx+dy*dy)/speed
			loop[i]={a[1],a[2],dx/time,dy/time,time}
			total=total+time+7
		end
		local actor={0,0,0,0,false}
		obstacles[#obstacles+1]=actor
		walkers[#walkers+1]=function(seconds)
			local t=(seconds+offset)%total
			for _,s in ipairs(loop) do
				if t<s[5]+7 then
					local d=math.min(t,s[5])
					actor[1],actor[2]=s[1]+s[3]*d,s[2]+s[4]*d
					actor[3],actor[4]=t<s[5] and s[3] or 0,t<s[5] and s[4] or 0
					return
				end
				t=t-s[5]-7
			end
		end
	end
	for i=1,4 do
		circuit(northSouth,1.7,125*i+phase)
		circuit(eastWest,1.7,164*i+phase)
	end
	walk(939,-1406,939,-1473,1.5,phase)
	return walkers
end

-- Ten simulated minutes with all mounted drivers, independent events,
-- local vehicle observations and the district spacing and stall model above.
local function simulate(populated)
	reset()
	local scenario=932
	T.startSignals(now)
	seed=scenario
	city:spawnMountedSpeederPatrol()
	city:spawnMountedSpeederPatrol()
	assert(#fleet==43,"missing or duplicate vehicles")
	city:coordinateTraffic(nil,scheduler)
	assert(readData(prefix.."starportCount")<=14)
	assert(readData(prefix.."medicalCount")<=3)
	local used,passed,parked,lanes,alleys={},{},{},{},{}
	local longest,closest,total=0,math.huge,0
	local eastQueue,westQueue,peakWest,maxHold=0,0,0,0
	local walkers=populated and addWalkers(scenario) or {}
	for frame=1,6000 do
		now=now+100
		if frame%2==1 then city:coordinateTraffic(nil,scheduler) end
		local queue=0
		for _,update in ipairs(walkers) do update(frame/10) end
		for _,p in ipairs(fleet) do
			local _,_,_,turn=decode(p)
			step(p)
			local current,_,_,after=decode(p)
			if turn~=0 and after==0 then
				passed[p.id]=true
				used[turn]=true
				lanes[T.turns[turn].departure]=true
				alleys[T.roads[current].kind]=true
				total=total+1
			end
			parked[p.id]=p.speed==0 and (parked[p.id] or 0)+1 or 0
			if p.speed<1 and p.x>=1180 and p.x<=1347 and math.abs(p.y+1371)<8 then
				eastQueue=eastQueue+1
			elseif p.speed<1 and p.x>=904 and p.x<=1120 and math.abs(p.y+1395)<5 then
				westQueue=westQueue+1
				queue=queue+1
			end
			if math.abs(p.x-1150)<40 and math.abs(p.y+1383)<40 then
				longest=math.max(longest,parked[p.id])
			end
		end
		peakWest=math.max(peakWest,queue)
		for i,p in ipairs(fleet) do
			if (p.x>884 and p.x<1347 and math.abs(p.y+1383)<22) or
					(math.abs(p.x-1150)<20 and p.y>-1544 and p.y<-1201) then
				maxHold=math.max(maxHold,parked[p.id])
				for j,q in ipairs(fleet) do
					if i~=j then
						closest=math.min(closest,(p.x-q.x)^2+(p.y-q.y)^2)
					end
				end
			end
		end
	end
	local active,kinds=0,0
	for _ in pairs(passed) do active=active+1 end
	for _ in pairs(used) do kinds=kinds+1 end
	print(("Aldera: %d drivers crossed, %d trips, %d turns used, %.2f m minimum separation, %.1f s maximum fountain stop")
		:format(active,total,kinds,math.sqrt(closest),longest/10))
	print(("Aldera average vehicles below 1 m/s on inbound lanes, east %.2f, west %.2f")
		:format(eastQueue/6000,westQueue/6000))
	assert(eastQueue/6000<2 and westQueue/6000<6,"east-west boulevard queue regression")
	assert(active>=40 and kinds>=9 and total>=140,"junction throughput or route diversity collapsed")
	assert(closest>=7^2 and longest<900,"overlap or prolonged fountain standstill")
	for lane=1,8 do assert(lanes[lane],"lane never discharged") end
	assert(alleys[7] and alleys[8],"one-way alley unused")
	assert(impacts>0 and outerMoves>0)
	if populated then
		print(("Aldera: %d walkers, %d peak west queue, %.1f s longest boulevard stop")
			:format(#walkers,peakWest,maxHold/10))
		assert(peakWest<=9 and westQueue/6000<1.5 and total>=210 and maxHold<400,"populated boulevard gridlock")
	end
end
simulate(false)
simulate(true)
