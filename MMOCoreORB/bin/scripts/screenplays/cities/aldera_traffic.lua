-- Aldera's two CityFlattenToo boulevards are 40 m and 44 m wide.
-- Coordinates are world X,Y. Only immutable geometry is local to a Lua VM.
AlderaTraffic = {}
local T = AlderaTraffic
local sqrt, min, max = math.sqrt, math.min, math.max
local atan = math.atan2 or math.atan
local west, south, east, north = 1, 2, 3, 4
local starportTrip, bankTrip, medicalTrip = 3, 5, 6
local eastAlleyTrip, capitolAlleyTrip = 7, 8
-- The long starport leg doubles back through a narrow district. Keep space
-- there for returning traffic so the boulevard does not drain into one queue.
local starportCapacity = 14
-- The medical return crosses both directions before merging.
local medicalCapacity = 3
local roads, turns = {}, {}
local function distance(x, y)
	return sqrt(x*x + y*y)
end

-- A point's limit applies on approach. An outer segment belongs to the
-- pre-existing district patrol, including its native avoidance and impacts.
local function add(path, x, y, limit, outer)
	local a = path[#path]
	local length = a and distance(x-a[1], y-a[2]) or 0
	path.length = (path.length or 0) + length
	path[#path+1] = {x, y, limit=limit or 18, outer=outer, along=path.length}
end

local function trip(name, departure, arrival, weight)
	local path = {name=name, departure=departure, arrival=arrival, weight=weight}
	roads[#roads+1] = path
	return path
end

-- The western loop keeps its surveyed clearance. On the north/south
-- approaches, taper from the fountain lane into the driver's chosen arc.
local function returnLane(path, arm, reach, radius)
	local function point(x, y, limit)
		for i=2,arm do x,y = -y,x end
		add(path, 1150+x, -1383+y, limit)
	end
	radius = radius or 12.5
	point(-30, 12.5)
	point(-reach, radius)
	if arm~=west then path[2].bend=true end
	for step=1,24 do
		local angle = math.pi*step/24
		point(-reach-radius*math.sin(angle), radius*math.cos(angle), 6)
		if arm~=west then
			path[#path].radius=radius
			path[#path].bend=true
		end
	end
end

local function outer(path, points)
	for _,p in ipairs(points) do add(path,p[1],p[2],17,true) end
end

-- Include the approach and the arc in the curved following check.
local function feederBend(path,x,y,offset)
	path[#path].bend=true
	for i=1,16 do
		local a=i*math.pi/32
		add(path,x+offset*math.cos(a),y-math.abs(offset)*math.sin(a),6)
		path[#path].bend=true
	end
end

local path = trip("West boulevard",west,west,2)
-- Keep the turn east of the pedestrian path near X 889.
returnLane(path,west,242)
add(path,1120,-1395.5)

path = trip("Capitol approach",south,south,2)
returnLane(path,south,141)
add(path,1162.5,-1413)

path = trip("Starport district",east,east,4)
add(path,1180,-1395.5)
add(path,1347,-1395.5)
-- Separate the outbound and inbound lanes and stay clear of the
-- sidewalk corner at (1360,-1332) on the way back.
outer(path,{{1370,-1391},{1371,-1343.5},{1402,-1343.5},{1402,-1262},
	{1375,-1106},{1216,-1106},{1216,-1029},{1022,-1026},
	{1020,-1054},{1071,-1057},{1084,-1033},{1212,-1033},
	{1216,-1108},{1366,-1108},{1364,-1173},{1379,-1207},
	{1377,-1243},{1455,-1257},{1455,-1336.5},{1364,-1336.5}})
-- Leave room for the turn before entering the westbound queue.
add(path,1364,-1361.5,9)
feederBend(path,1355,-1361.5,9)
add(path,1347,-1370.5,9)
add(path,1180,-1370.5)

path = trip("North boulevard",north,north,4)
returnLane(path,north,157)
add(path,1137.5,-1353)

-- Quarter turns, with bearings measured counterclockwise from east.
-- Keep the straight approach and sampled arc in the following check.
local function corner(route,x,y,r,from,to,limit)
	local function point(angle,speed)
		local a=angle*math.pi/2
		add(route,x+r*math.cos(a),y+r*math.sin(a),speed)
		route[#route].bend=true
	end
	point(from,limit)
	for i=1,16 do point(from+(to-from)*i/16,min(limit or 18,sqrt(5.5*r))) end
end

local function bankReturn(path)
	add(path,947,-1419)
	add(path,997,-1395.5,10)
	add(path,1120,-1395.5)
end

-- Take the Bank side street directly with a gap, otherwise turn right
-- on the way back from the Starport. Leave the boulevard before the
-- district's 35 m spacing applies.
local function bankRoute(path,direct)
	if direct then
		add(path,1162.5,-1353)
		corner(path,1146.5,-1323.5,16,0,1)
	else
		returnLane(path,north,157)
		corner(path,1127.5,-1297.5,10,0,-1)
	end
	add(path,1100,-1307.5,11)
	outer(path,{{1044,-1307.5},{1040,-1201},{834,-1201},
		{828,-1325},{809,-1345}})
	-- Stay east of the foot traffic near X 804. Use boulevard following
	-- through the bend so the district watchdog cannot release a queue.
	add(path,809,-1406.5)
	feederBend(path,821,-1406.5,-12)
	bankReturn(path)
end

path = trip("Bank district",north,west,2)
bankRoute(path,false)
path.lines = {{extend=0}}
bankRoute(path.lines[1],true)

local function medicalReturn(path)
	add(path,1255,-1440,10)
	add(path,1255,-1407,9)
	-- Center the hull in the opening between the lamp and planter.
	add(path,1255.15,-1377.5,8)
	path[#path].crossing=true
	for i=1,16 do
		local a = i*math.pi/32
		add(path,1248.15+7*math.cos(a),-1377.5+7*math.sin(a),6)
	end
	add(path,1180,-1370.5)
end

path = trip("Medical district",east,east,1)
add(path,1180,-1395.5)
add(path,1347,-1395.5)
outer(path,{{1367,-1396},{1385,-1417},{1424,-1418},{1426,-1481},
	{1353,-1483},{1352,-1504},{1255,-1508}})
medicalReturn(path)

-- One-way east through the gap between the two fillers. If the return
-- lane is busy, approach from the Capitol side without crossing it.
local function eastAlley(path,direct)
	if direct then
		add(path,1137.5,-1413)
		corner(path,1151,-1464.5,13.5,2,3)
	else
		returnLane(path,south,141)
		corner(path,1172.5,-1488,10,2,1)
	end
	corner(path,1245,-1468,10,-1,0,10)
	medicalReturn(path)
end
path=trip("Medical alley",south,east,2)
eastAlley(path,false)
path.lines={{extend=0}}
eastAlley(path.lines[1],true)

-- Turn west through the opening at Y -1532, then follow the west wall
-- of the Capitol to the rear street. The tower narrows the passage.
path=trip("Capitol alley",south,west,1)
add(path,1137.5,-1413)
corner(path,1125,-1519.5,12.5,0,-1)
corner(path,1121,-1542,10,1,2,8)
for step=1,16 do
	local t=step/16
	add(path,1111-7.6*t*t*(3-2*t),-1542-34*t,9)
end
corner(path,1094.4,-1649.5,9,0,-1,10)
-- Follow the existing rear streets around to the Bank return.
corner(path,1069,-1670,10,1,2,11)
corner(path,1049,-1673,10,0,-1,10)
corner(path,943,-1670,13,-1,-2,13)
corner(path,917,-1627,13,0,1,12)
corner(path,911,-1601,13,-1,-2,10)
corner(path,888,-1598,10,0,1,10)
corner(path,849,-1576,12,-1,-2,12)
add(path,837,-1509,12)
for step=1,16 do
	local t=step/16
	add(path,837-9.5*t*t*(3-2*t),-1509+35*t,10)
end
corner(path,839.5,-1431,12,2,1,10)
bankReturn(path)

-- Alternate lines do not multiply a destination's weight or its spawn
-- slots. Each meets the same fountain tangents as the full-length road.
local function boulevardLines(road,reach)
	road.lines={}
	for inset=0,28,7 do
		for radius=10.5,13.5 do
			-- The first four lines are full length, one for each radius.
			local line={extend=inset>0 and math.floor(radius-9.5) or nil}
			returnLane(line,road.departure,reach-inset,radius)
			local last=road[#road]
			add(line,last[1],last[2])
			road.lines[#road.lines+1]=line
		end
	end
end
boulevardLines(roads[south],141)
boulevardLines(roads[north],157)

-- Rotate the three legal west-approach maneuvers to all four arms.
-- Through and left traffic share the first tangent. No crossing the island.
for arm=1,4 do
	for change=1,3 do
		local exit = (arm+change-1)%4+1
		local turn = {departure=arm,arrival=exit}
		turns[arm*10+exit] = turn
		local function point(x,y)
			for i=2,arm do x,y = -y,x end
			add(turn,1150+x,-1383+y,change==2 and 14 or 10)
		end
		if change==1 then
			for i=0,20 do
				local a = i*math.pi/40
				point(-30+17.5*math.sin(a),-30+17.5*math.cos(a))
			end
		else
			for i=0,20 do
				local t = i/20
				point(-30+30*t,-12.5-4*t*t*(3-2*t))
			end
			if change==3 then
				for i=1,20 do
					local a = i*math.pi/40
					point(16.5*math.sin(a),-16.5*math.cos(a))
				end
			end
			for i=1,20 do
				local t = i/20
				local x,y = 30*t,-16.5+4*t*t*(3-2*t)
				if change==3 then x,y = -y,x end
				point(x,y)
			end
		end
	end
end

-- Only paths sharing a lane or passing close enough to touch need to queue.
local function lastConflict(first, second)
	for i=#first,1,-1 do
		local a=first[i]
		for _,b in ipairs(second) do
			if (a[1]-b[1])^2 + (a[2]-b[2])^2 < 14^2 then return i end
		end
	end
	return 0
end
for id,turn in pairs(turns) do
	turn.conflict = {}
	for other,path in pairs(turns) do
		turn.conflict[other] = lastConflict(turn,path)
	end
end

-- Walkers can wait up to 70 seconds before their first step. Keep
-- initial positions off the traffic lanes, including the feeder bends.
local function inLane(x,y,paths)
	for _,route in pairs(paths) do
		for i=2,#route do
			local a,b=route[i-1],route[i]
			if not b.outer or not a.outer or not route[i+1].outer then
				local dx,dy=b[1]-a[1],b[2]-a[2]
				local u,v=x-a[1],y-a[2]
				local t=max(0,min(1,(u*dx+v*dy)/(dx*dx+dy*dy)))
				if (u-t*dx)^2+(v-t*dy)^2<4^2 then return true end
			end
		end
	end
	return false
end

function T.pedestrianStart(a,b,progress)
	-- Try other points on this same walk without changing the random
	-- sequence used for the rest of the population.
	local dx,dy=b[1]-a[1],b[2]-a[2]
	for attempt=0,19 do
		local f=attempt==0 and progress or (progress+attempt*0.35)%1
		local x,y=a[1]+dx*f,a[2]+dy*f
		-- Reserve the full range of turn-ins, including the Bank shortcut.
		local depth=math.abs(y+1383)
		local turnaround=math.abs(x-1150)<18 and depth>108 and depth<(y>-1383 and 175 or 159)
		if not turnaround and not inLane(x,y,roads) and not inLane(x,y,roads[bankTrip].lines) and
				not inLane(x,y,roads[eastAlleyTrip].lines) and
				(math.abs(x-1150)>34 or math.abs(y+1383)>34 or not inLane(x,y,turns)) then
			return x,y
		end
	end
	return a[1]+dx*progress,a[2]+dy*progress
end

-- Place the fleet on real trip segments, never in the junction. Keep the
-- city-wide 35 m spawn invariant even on parallel and shared lanes.
function T.spawnLayout(count)
	local slots, total = {}, 0
	for id,road in ipairs(roads) do
		-- Enter alleys from the fountain, never spawn in a bend or shared exit.
		if id==eastAlleyTrip then break end
		for i=2,#road do
			local a,b = road[i-1],road[i]
			local length = b.along-a.along
			-- Keep the medical crossing empty until the feeder yields.
			if length>24 and not b.crossing then
				total = total+length-16
				slots[#slots+1] = {id,i,total}
			end
		end
	end
	local result,starportCount,medicalCount = {},0,0
	for attempt=1,count*100 do
		local r = getRandomNumber(1,1000000)*total/1000000
		for _,slot in ipairs(slots) do
			if r<=slot[3] then
				local id,i = slot[1],slot[2]
				local a,b = roads[id][i-1],roads[id][i]
				local dx,dy = b[1]-a[1],b[2]-a[2]
				local t = 1-(slot[3]-r+8)/(b.along-a.along)
				local x,y = a[1]+dx*t,a[2]+dy*t
				local clear = true
				for _,p in ipairs(result) do
					if (x-p[1])^2+(y-p[2])^2<35^2 then clear=false break end
				end
				-- At startup only, allow extra medical spawns if the other
				-- lanes fill up. Always preserve the minimum separation.
				if clear and (id~=starportTrip or starportCount<starportCapacity) and
						(id~=medicalTrip or medicalCount<medicalCapacity or attempt>count*40) then
					if id==starportTrip then starportCount=starportCount+1 end
					if id==medicalTrip then medicalCount=medicalCount+1 end
					result[#result+1] = {x,y,heading=atan(dx,dy),road=id,index=i}
					if #result==count then return result end
				end
				break
			end
		end
	end
	return result
end

local prefix = "Aldera:traffic:"

-- One short-lived event chain is the sole writer of junction grants. Each
-- vehicle writes only its own request. Tickets expire if its event disappears.
local function request(slot,ticket,now,progress)
	writeData(prefix.."progress"..slot,progress or 1)
	writeData(prefix.."expires"..slot,now+2000)
	writeData(prefix.."ticket"..slot,ticket)
end

local function available(occupied,turn)
	for id,progress in pairs(occupied) do
		if turns[id].conflict[turn]>=progress then return false end
	end
	return true
end

function T.coordinate(count,now)
	local queue, occupied = {},{}
	local starportCount,medicalCount,capitolCount = 0,0,0
	for slot=1,count do
		local trip=readData(prefix.."trip"..slot)
		if trip==starportTrip then starportCount=starportCount+1 end
		if trip==medicalTrip or trip==eastAlleyTrip then medicalCount=medicalCount+1 end
		if trip==capitolAlleyTrip then capitolCount=capitolCount+1 end
		local ticket = readData(prefix.."ticket"..slot)
		local grant = readData(prefix.."grant"..slot)
		local turn = ticket%100
		if turns[turn] and readData(prefix.."expires"..slot)>now then
			if grant==ticket then
				occupied[turn] = readData(prefix.."progress"..slot)
			else
				queue[#queue+1] = {slot=slot,ticket=ticket,turn=turn}
			end
		elseif grant~=0 then
			writeData(prefix.."grant"..slot,0)
		end
	end
	writeData(prefix.."starportCount",starportCount)
	writeData(prefix.."medicalCount",medicalCount)
	writeData(prefix.."capitolCount",capitolCount)
	table.sort(queue,function(a,b) return a.ticket<b.ticket end)
	local priority = {}
	for _,v in ipairs(queue) do
		local age = now-math.floor(v.ticket/100)
		if available(occupied,v.turn) and available(priority,v.turn) then
			writeData(prefix.."grant"..v.slot,v.ticket)
			occupied[v.turn] = 1
		elseif age>=10000 and age<14000 then
			-- Protect this driver's next gap against later requests.
			-- Its own preference must not hide compatible alternatives.
			priority[v.turn] = 1
		end
	end
	-- Short-lived hints, never grants. An alternative must still win the
	-- next arbitration against all vehicles already in the junction.
	for id in pairs(turns) do
		writeData(prefix.."open"..id,available(occupied,id) and now+300 or 0)
	end
end

local function turnClear(turn,nearby,width)
	local last = turn[#turn]
	local dx,dy = last[1]-turn[#turn-1][1],last[2]-turn[#turn-1][2]
	local length = distance(dx,dy)
	dx,dy = dx/length,dy/length
	for _,actor in ipairs(nearby) do
		local x,y = actor[1]-last[1],actor[2]-last[2]
		local ahead = x*dx+y*dy
		-- A walker currently crossing the far exit can clear it before
		-- we arrive. Keep checking actual pedestrians each movement tick.
		local stopped = actor[3]^2+actor[4]^2<0.25
		if ahead>=-9 and ahead<=16 then
			local offset=math.abs(x*dy-y*dx)
			if actor[5] and offset<6 and actor[3]*dx+actor[4]*dy<4 then return false end
			if not actor[5] and stopped and offset<max(2.25,width+0.75) then return false end
		end
		-- Do not reserve a whole turn and then discover a stationary
		-- pedestrian or parked vehicle halfway around the island.
		if stopped and math.abs(actor[1]-1150)<38 and math.abs(actor[2]+1383)<38 then
			local radius = width+(actor[5] and 3.5 or 1.1)
			for _,point in ipairs(turn) do
				if (actor[1]-point[1])^2+(actor[2]-point[2])^2<radius^2 then return false end
			end
		end
	end
	return true
end

-- A destination commits the entire trip. Do not bounce straight back up
-- the approach or immediately repeat a district when another is available.
local function choose(road, previous, avoid, nearby, width)
	local options,total = {},0
	local now = getTimestampMilli()
	for id,candidate in ipairs(roads) do
		local turn=road.arrival*10+candidate.departure
		if candidate.departure~=road.arrival and candidate.departure~=avoid and id~=previous and
				(not nearby or (readData(prefix.."open"..turn)>now and turnClear(turns[turn],nearby,width))) and
				(id~=starportTrip or readData(prefix.."starportCount")<starportCapacity) and
				(id~=capitolAlleyTrip or readData(prefix.."capitolCount")<3) and
				((id~=medicalTrip and id~=eastAlleyTrip) or readData(prefix.."medicalCount")<medicalCapacity) then
			local delta=(candidate.departure-road.arrival)%4
			local weight=candidate.weight*(delta==2 and 6 or delta==1 and 5 or 1)
			-- Break consecutive end-to-end shuttles while retaining through traffic.
			if (previous==south and id==north) or (previous==north and id==south) then
				weight=candidate.weight*2
			end
			-- A driver waiting at a feeder advertises congestion for ten
			-- seconds. Divert new trips while the existing queue drains.
			if readData(prefix.."slow"..id)>now then weight=1 end
			total = total+weight
			options[#options+1] = {id,total}
		end
	end
	if total==0 then return end
	local roll = getRandomNumber(1,total)
	for _,entry in ipairs(options) do
		if roll<=entry[2] then return entry[1] end
	end
end

-- Raw half width and larger longitudinal extent of each mounted appearance,
-- rounded up. Use a conservative envelope for an unknown vehicle ahead.
local hulls = {
	landspeeder_av21={2.32,4.56}, landspeeder_xp38={2.72,3.65},
	landspeeder_v35={2.48,6.1}, landspeeder_ab1={1.68,1.77},
	speederbike_flash={2.54,3.13}, koro2_speeder={1.48,4.54},
	landspeeder_usv5={1.76,3.28}, landspeeder_organa={1.18,3.1},
	speederbike_swoop={0.33,1.92}, landspeeder_x34={1.81,2.91}, barc_speeder={0.65,2.79}
}

-- Around the bank and starport bends a leader can be outside the
-- forward sight line while still occupying the next lane segment.
local function onBend(path,index,x,y,actor)
	for i=index,#path do
		local p=path[i]
		local dx,dy=p[1]-x,p[2]-y
		local u,v=actor[1]-x,actor[2]-y
		local lengthSq=dx*dx+dy*dy
		if lengthSq>0 then
			local t=max(0,min(1,(u*dx+v*dy)/lengthSq))
			if (u-t*dx)^2+(v-t*dy)^2<1 then return true end
		end
		if not p.bend then break end
		x,y=p[1],p[2]
	end
	return false
end

-- Keep a time gap to moving leaders. For walkers also test where they
-- will be when the nose arrives. A blocked lane never authorizes a pass.
local function safeSpeed(d,path,nearby,clearance,x,y,dx,dy,speed)
	local blocker
	local room = clearance-d.nose-0.6
	local limit = sqrt(max(0,8*room))
	for _,actor in ipairs(nearby) do
		local rx,ry = actor[1]-x,actor[2]-y
		local ahead = rx*dx+ry*dy
		if ahead>0 then
			local side = rx*dy-ry*dx
			local forward = actor[3]*dx+actor[4]*dy
			local lateral = actor[3]*dy-actor[4]*dx
			local vehicle = actor[5]
			local gap = ahead-d.nose-(vehicle and 6.5 or 1.2)
			local horizon = min(1.5,max(0,gap)/max(1,speed-forward))
			local width = vehicle and d.width+3.1 or max(2.25,d.width+0.75)
			local projected = side+lateral*horizon
			-- A leader turning off either side of the boulevard may still
			-- have its rear in our lane after its center leaves the sight line.
			local split = math.abs(x-1150)<18 and math.abs(y+1383)>50 and math.abs(side)<9
			if vehicle and d.turn==0 and rx*rx+ry*ry<20^2 and
					(split or (path[d.index].bend and onBend(path,d.index,x,y,actor))) then
				local space=distance(rx,ry)-d.nose-6.5
				room=min(room,space)
				local bound=min(sqrt(max(0,8*space)),max(0,space-0.5)*2)
				if bound<limit then limit,blocker=bound,actor end
			end
			if math.abs(side)<width or math.abs(projected)<width or side*projected<0 then
				local lead = vehicle and max(0,forward) or 0
				room=min(room,gap)
				-- Moving leaders open the gap. A follower should never
				-- brake harder simply because the leader sped up.
				local pace = (gap-1.5+0.6*lead)/(vehicle and d.headway+0.6 or 1.8)
				if not vehicle and math.abs(projected)>=width and side*lateral>0 then
					-- Coast toward a walker leaving the lane. Retain the same
					-- stopping distance and hard travel bound if they pause.
					pace = gap/((width-math.abs(side))/math.abs(lateral)+0.5)
				end
				local safe = min(sqrt(max(0,lead*lead+8*gap)),max(0,pace))
				if safe<limit then limit,blocker=safe,actor end
			end
		end
	end
	return limit,max(0,room),blocker
end

-- The bank feeder merges at (997,-1395.5). The medical feeder must
-- cross one lane before merging at (1244.5,-1370.5). Wait off the main
-- carriageway for a gap. Once committed, let the feeder finish its turn.
local function mergeRoom(d,x,y,dx,dy,nearby,room)
	if d.turn~=0 then return math.huge end
	local joinRoom=math.huge
	local joining = (d.road==bankTrip or d.road==capitolAlleyTrip) and x<997 and y<-1395.5 and y>=-1425
	local bank = joining and x<=970
	local medical = (d.road==medicalTrip or d.road==eastAlleyTrip) and dy>0.9 and x>1254 and y<=-1412
	local eastbound = dx>0.99 and math.abs(y+1395.5)<1
	local westbound = dx< -0.99 and math.abs(y+1370.5)<1
	local northbound = dy>0.9 and x>1150 and x<1170 and y<=-1494
	local southbound = d.road==north and dy< -0.9 and y>=-1292 and x<1150
	-- A vehicle waiting behind a walker or scenery cannot use a gap.
	-- Request one only at the line, with space to pull out. A lost event
	-- or abandoned vehicle off the road must not keep both lanes stopped.
	if (medical and y>=-1413) or (bank and x>=969) then
		local toLine = medical and (-1412-y)/dy or (970-x)/dx
		local key = prefix..(medical and "medicalReady" or "bankReady")
		local ready = room>=toLine+5
		writeData(key,ready and getTimestampMilli()+500 or 0)
		if not ready then return toLine end
	end
	for _,o in ipairs(nearby) do
		if o[5] then
			local u,v = o[1],o[2]
			-- Protect a committed Bank turn even if a pedestrian stops it
			-- after the driver checked the gap in the return lane.
			if southbound and o[4]>-0.25 and u>1123 and u<1154 and math.abs(v+1307.5)<4 then
				return (y+1292)/-dy
			end
			if northbound and o[4]<0.25 and u>1146 and u<1177 and math.abs(v+1478)<4 then
				return (-1494-y)/dy
			end
			-- Give traffic already on the receiving street priority.
			if d.road==eastAlleyTrip and dx>0.99 and x>=1180 and x<=1234 and
					math.abs(u-1255)<4 and v>=-1510 and v<=-1450 then return 1234-x end
			if d.road==capitolAlleyTrip and dy>0.99 and y>=-1475 and y<=-1440 and
					u>=804 and u<855 and v>=-1423 and v<=-1370 then return (-1440-y)/dy end
			local toEast = math.abs(v+1395.5)<3
			local toWest = math.abs(v+1370.5)<3
			if bank and toEast and u>931 and u<985 and
					(x<969.9 or u>950 or readData(prefix.."eastPriority")==1) then
				return (970-x)/dx
			end
			if joining and toEast and u>=985 and u>x then
				-- Once a gap opens, follow the receiving queue at a safe
				-- bumper distance instead of waiting for the road to empty.
				joinRoom=min(joinRoom,max(0,(u-x-14)/dx))
			end
			if medical and toWest and u>=1278 and u<1300 and readData(prefix.."westPriority")==1 then
				return (-1412-y)/dy
			end
			if medical and ((toEast and u>(y>=-1412.1 and 1236 or 1210) and u<1273) or
					(toWest and u>1231 and u<(y>=-1412.1 and 1278 or 1300))) then
				return (-1412-y)/dy
			end
			if eastbound and x<=950 and u>=969.9 and u<997 and v<-1395.5 and v>-1410 and
					(u>970 or (readData(prefix.."eastPriority")==0 and readData(prefix.."bankReady")>getTimestampMilli())) then
				return 950-x
			end
			if u>=1244 and u<1261 and v>=-1412.1 and v<-1370.5 and
					(v>-1412 or readData(prefix.."medicalReady")>getTimestampMilli()) then
				if eastbound and x>=1180 and x<=1236 and v<-1382 and (not toEast or o[4]>0.1) then
					-- Do not hold both lanes while the receiving lane is full.
					local clear=true
					for _,lead in ipairs(nearby) do
						if lead[5] and math.abs(lead[2]+1370.5)<3 and lead[1]>1231 and lead[1]<1278 then
							clear=false
							break
						end
					end
					if clear or v>-1412 then return 1236-x end
				end
				if westbound and x>=1278 and (not toEast and not toWest or o[4]>0.1) and
						(v>-1412 or readData(prefix.."westPriority")==0) then return x-1278 end
			end
		end
	end
	return joinRoom
end

-- The event argument carries per-driver state across Core3 worker Lua VMs.
-- Distances are recovered from the authoritative position each update.
local function pack(d)
	return table.concat({d.slot,d.name,d.style,d.road,d.index,d.nextRoad,d.turn,
		math.floor(d.speed*1000+0.5),string.format("%.0f",d.ticket),string.format("%.0f",d.blocked),
		string.format("%.0f",d.report or 0),d.line or 0},",")
end

local function unpackDriver(args)
	local slot,name,style,road,index,nextRoad,turn,speed,ticket,blocked,report,line =
		args:match("^(%d+),([%w_]+),(%d+),(%d+),(%d+),(%d+),(%d+),(%d+),(%d+),(%d+),?(%d*),?(%d*)$")
	if not slot then return end
	local f = tonumber(style)/100
	local hull = hulls[name] or {2.8,6.1}
	return {slot=tonumber(slot),name=name,style=tonumber(style),road=tonumber(road),
		index=tonumber(index),nextRoad=tonumber(nextRoad),turn=tonumber(turn),
		speed=tonumber(speed)/1000,ticket=tonumber(ticket),blocked=tonumber(blocked),report=tonumber(report) or 0,line=tonumber(line) or 0,
		cruise=9+9*f,headway=2.4-1.1*f,accel=1.8+1.8*f,width=hull[1],nose=hull[2]}
end

function T.driver(slot,name,spawn)
	writeData(prefix.."trip"..slot,spawn.road)
	return pack({slot=slot,name=name,style=getRandomNumber(0,100),road=spawn.road,
		index=spawn.index,nextRoad=0,turn=0,speed=0,ticket=0,blocked=0})
end

local function release(d)
	if d.ticket~=0 then writeData(prefix.."ticket"..d.slot,0) end
	d.ticket,d.blocked = 0,0
end

local function yieldLine(d,road,remaining,nearby,now)
	if d.nextRoad==0 then
		d.nextRoad=choose(road,d.road)
		writeData(prefix.."trip"..d.slot,d.nextRoad)
	end
	local id = road.arrival*10+roads[d.nextRoad].departure
	-- Keep arrival order when a downstream queue briefly covers an exit.
	-- Withdraw the request while blocked so other approaches can proceed.
	if remaining<=7 and d.ticket==0 then d.ticket=now*100+id end
	-- Reconsider a turn held by a queue or an obstruction inside the
	-- junction. A different path still needs a fresh grant and a clear exit.
	local age=now-math.floor(d.ticket/100)
	local waiting=d.ticket~=0 and readData(prefix.."grant"..d.slot)~=d.ticket
	if waiting and age>=14000 then
		release(d)
		d.nextRoad=choose(road,d.road,roads[d.nextRoad].departure)
		writeData(prefix.."trip"..d.slot,d.nextRoad)
		return false
	end
	-- At the head of a queue, use a free exit before waiting out the
	-- full timeout. Preserve arrival order but request the new turn.
	local clear=turnClear(turns[id],nearby,d.width)
	if waiting and age>=1200 and (not clear or readData(prefix.."open"..id)<=now) then
		local alternate=choose(road,d.road,roads[d.nextRoad].departure,nearby,d.width)
		if alternate then
			d.nextRoad=alternate
			writeData(prefix.."trip"..d.slot,alternate)
			d.ticket=d.ticket-id+road.arrival*10+roads[alternate].departure
			d.blocked=0
			request(d.slot,d.ticket,now)
			return false
		end
	end
	if not clear then
		if d.ticket~=0 then writeData(prefix.."ticket"..d.slot,0) end
		if d.blocked==0 then d.blocked=now end
		if now-d.blocked>=5000 then
			d.nextRoad=choose(road,d.road,roads[d.nextRoad].departure)
			writeData(prefix.."trip"..d.slot,d.nextRoad)
			if d.ticket~=0 then
				d.ticket=d.ticket-id+road.arrival*10+roads[d.nextRoad].departure
			end
			d.blocked=0
		end
		return false
	end
	d.blocked=0
	-- Less than the minimum stopped following distance. Only the
	-- front of a queue can request the next opening.
	if remaining>7 then return false end
	request(d.slot,d.ticket,now)
	return readData(prefix.."grant"..d.slot)==d.ticket
end

-- Integrate along the sampled arc, retaining unused travel at sample
-- boundaries. Never skip a junction decision or the outer patrol handoff.
local function advance(path,i,x,y,travel)
	while true do
		local p = path[i]
		local dx,dy = p[1]-x,p[2]-y
		local length = distance(dx,dy)
		if length>travel then
			return x+dx*travel/length,y+dy*travel/length,i
		end
		x,y,travel = p[1],p[2],travel-length
		i=i+1
		if not path[i] or path[i].outer~=p.outer then return x,y,i end
	end
end

local function publish(p,vehicle,x,y,z,speed)
	local dx,dy = x-vehicle:getPositionX(),y-vehicle:getPositionY()
	if dx*dx+dy*dy>0.000001 then vehicle:setDirectionalHeading(atan(dx,dy)) end
	checkVehiclePatrolImpact(p,x,z,y,speed)
	vehicle:teleport(x,z,y,0)
end

-- Report sustained stops once after 20 seconds, then at most once a
-- minute per driver. Keep only a timestamp across worker VMs.
local function hold(d,p,vehicle,x,y,reason,blocker)
	if d.speed>0 then publish(p,vehicle,x,y,vehicle:getPositionZ(),0) end
	d.speed=0
	local now=getTimestampMilli()
	-- Recheck a potentially sleeping walker on its own task, outside the
	-- vehicle lock. A hold never grants permission to drive through it.
	if now>=d.report and blocker and blocker[6] and blocker[7]==0 then
		local walker=getCreatureObject(blocker[6])
		if walker then
			createEvent(3000,"AlderaCityScreenPlay","resumeTrafficWalker",walker,
				("%.3f,%.3f"):format(blocker[1],blocker[2]))
		end
	end
	if d.report==0 then
		d.report=now+20000
	elseif now>=d.report then
		if blocker then
			reason=("%s at %.1f,%.1f"):format(blocker[5] and "vehicle" or "pedestrian",blocker[1],blocker[2])
			if blocker[6] then
				reason=reason..(" id=%d players=%d"):format(blocker[6],blocker[7])
			end
		end
		print(("[Aldera traffic] stopped slot=%d road=%s turn=%d x=%.1f y=%.1f reason=%s")
			:format(d.slot,roads[d.road].name,d.turn,x,y,reason))
		d.report=now+60000
	end
	return pack(d)
end

-- A car outside our chosen turn may already be coming back into the
-- receiving lane. Continue to the full-length bend instead of cutting in.
local function occupiedReturn(road,target,nearby)
	local sign=road.departure==north and 1 or -1
	for _,o in ipairs(nearby) do
		local x,y=o[1],o[2]
		if o[5] then
			if road==roads[bankTrip] then
				if x>=1100 and x<=1153 and y+min(0,o[4])*2>=-1323 and y<=-1230 then return true end
			elseif road==roads[eastAlleyTrip] then
				if x>=1147 and x<=1185 and y+max(0,o[4])*2<=-1463 and y>=-1544 then return true end
			else
				local ahead=(y-target[2])*sign
				-- A car already returning can clear the merge before
				-- we round the bend. Allow two seconds of its progress.
				if math.abs(x-1150)<18 and ahead>=-4 and ahead+12>=-2*o[4]*sign then
					return true
				end
			end
		end
	end
	return false
end

-- Use the same corner speed for anticipation and steering. Wider turns
-- permit more speed, with a consistent lateral acceleration per driver.
local function speedLimit(point,d)
	if point.radius then return sqrt(point.radius*(5+d.style*0.03)) end
	return point.limit
end

function T.move(p,args,interval)
	if not p or not args then return end
	-- The rider lookup rebinds SceneObject. Keep the vehicle in a separate wrapper.
	local vehicle = SceneObject1(p)
	if vehicle:getZoneName()~="alderaan" or vehicle:getParentID()~=0 then return end
	local rider = vehicle:getSlottedObject("rider")
	if not rider or not SceneObject(rider):isAiAgent() then return end
	local d = unpackDriver(args)
	if not d or readData(prefix.."id"..d.slot)~=vehicle:getObjectID() then return end
	local road = roads[d.road]
	if not road or (d.turn~=0 and not turns[d.turn]) then return end
	local path = turns[d.turn] or (road.lines and road.lines[d.line]) or road
	local target = path[d.index]
	if not target or d.index<2 then return end
	local dt = interval/1000
	local x,y = vehicle:getPositionX(),vehicle:getPositionY()
	local dx,dy = target[1]-x,target[2]-y
	local length = distance(dx,dy)
	if length<0.0001 then
		local previous=path[d.index-1]
		dx,dy=target[1]-previous[1],target[2]-previous[2]
	end
	local norm = distance(dx,dy)
	dx,dy=dx/norm,dy/norm
	local remaining = length+path.length-target.along
	local want = min(d.cruise,speedLimit(target,d))
	local room = math.huge
	local granted = false
	local reason,blocker
	-- Watch the lane across the boundary even during a district stall bypass.
	local handoff = target.outer and (not path[d.index-1].outer or not path[d.index+1].outer)
	if not target.outer or handoff then
		local entry = d.turn==0 and remaining<=28
		local merge = ((d.road==bankTrip or d.road==capitolAlleyTrip) and y<-1400 and y>=-1480 and x<=970) or
			((d.road==medicalTrip or d.road==eastAlleyTrip) and y<=-1412) or (x>=1180 and x<=1236 and dx>0.99) or
			(x>=1278 and dx< -0.99)
		local approaching = path.extend and d.index==2 and length>2 and length<=14
		local nearby,clearance = surveyAlderaTraffic(p,dx,dy,d.width,entry or merge or approaching)
		if not nearby then return end
		-- Still on the shared approach, at least one full update from
		-- committing to the bend. Keep the position and extend the target.
		if approaching and occupiedReturn(road,target,nearby) then d.line=path.extend end
		local safe
		safe,room,blocker = safeSpeed(d,path,nearby,clearance,x,y,dx,dy,d.speed)
		if safe<0.03 then reason="scenery" else blocker=nil end
		local mergeLimit=mergeRoom(d,x,y,dx,dy,nearby,room)
		if mergeLimit<1 and d.road>=bankTrip then
			writeData(prefix.."slow"..d.road,getTimestampMilli()+10000)
		end
		if mergeLimit<0.001 and not reason then reason="merge" end
		room=min(room,mergeLimit)
		want=min(want,safe,sqrt(7*room))
		-- Look through the next samples for a slower bend before reaching it.
		for i=d.index+1,#path do
			local ahead = length+path[i-1].along-target.along
			if ahead>45 then break end
			want=min(want,sqrt(speedLimit(path[i],d)^2+7*ahead))
		end
		if d.turn~=0 then
			request(d.slot,d.ticket,getTimestampMilli(),d.index-1)
			if readData(prefix.."grant"..d.slot)~=d.ticket then room=0 end
		else
			if entry then
				if safe<0.03 and room<=remaining+1 then
					-- A stopped driver behind a pedestrian cannot own the junction.
					if d.ticket~=0 then writeData(prefix.."ticket"..d.slot,0) end
				else
					granted=yieldLine(d,road,remaining,nearby,getTimestampMilli())
				end
			end
			if granted then
				local turn=turns[road.arrival*10+roads[d.nextRoad].departure]
				want=min(want,sqrt(turn[1].limit^2+7*remaining))
			else
				want=min(want,sqrt(7*remaining))
				room=min(room,max(0,remaining-0.1))
			end
		end
	end

	local speed = min(d.speed+d.accel*dt,max(d.speed-4*dt,want),room/dt)
	if speed<0.03 then
		if not reason then reason=d.blocked~=0 and "blocked exit" or "junction grant" end
		return hold(d,p,vehicle,x,y,reason,blocker)
	end
	local nx,ny,index = advance(path,d.index,x,y,speed*dt)
	local nz = getTerrainHeight(p,nx,ny)
	if not nz then return end
	if target.outer then
		local ok,sx,sz,sy = canMoveVehiclePatrol(p,nx,nz,ny,speed,interval)
		if not ok then
			if sx then
				publish(p,vehicle,sx,sy,sz,speed)
				d.speed,d.report=speed,0
				return pack(d)
			end
			return hold(d,p,vehicle,x,y,"district spacing")
		end
	elseif math.abs(nz-vehicle:getPositionZ())>1 then
		return hold(d,p,vehicle,x,y,"terrain height")
	end
	d.report=0
	publish(p,vehicle,nx,ny,nz,speed)
	-- Alternate when both queues are present. Never preempt a vehicle already crossing.
	if not target.outer and d.turn==0 then
		if (d.road==bankTrip or d.road==capitolAlleyTrip) and x<=970 and nx>970 then
			writeData(prefix.."eastPriority",1)
		elseif d.road==west and x<=950 and nx>950 then
			writeData(prefix.."eastPriority",0)
		elseif (d.road==medicalTrip or d.road==eastAlleyTrip) and y<=-1412 and ny>-1412 then
			writeData(prefix.."westPriority",1)
		elseif d.road==starportTrip and x>=1278 and nx<1278 then
			writeData(prefix.."westPriority",0)
		end
	end
	d.speed,d.index=speed,index
	if index>#path then
		if d.turn==0 then
			d.turn=road.arrival*10+roads[d.nextRoad].departure
		else
			release(d)
			d.road,d.nextRoad,d.turn=d.nextRoad,0,0
			local lines=roads[d.road].lines
			d.line=lines and getRandomNumber(1,#lines) or 0
		end
		d.index=2
	end
	return pack(d)
end

function T.assign(slot,vehicle)
	writeData(prefix.."id"..slot,vehicle:getObjectID())
	writeData(prefix.."ticket"..slot,0)
	writeData(prefix.."grant"..slot,0)
end

T.roads,T.turns=roads,turns
