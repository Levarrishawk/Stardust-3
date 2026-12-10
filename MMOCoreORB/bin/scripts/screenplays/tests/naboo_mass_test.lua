-- From MMOCoreORB: lua bin/scripts/screenplays/tests/naboo_mass_test.lua
-- Use Core3's real shared Lua handles, a simulated cell and a deterministic clock.
local function handle()
	local h = {_setObject = function(self,p) self.obj = p end}
	return setmetatable(h,{__index=function(self,name)
		return function(_,...) return self.obj[name](self.obj,...) end
	end})
end
local old = getmetatable(_G)
setmetatable(_G,{__index=function(_,name) if name:match("^Lua%u") then return handle end end})
dofile("bin/scripts/managers/object/object_manager.lua")
setmetatable(_G,old)
ScreenPlay,commoner = Object,Object
NAME_TAG,MOB_NPC,NONE,INVULNERABLE,AIENABLED = 1,2,0,4,8
AI_STATIONARY,AI_OBLIVIOUS,AI_PATROLLING,UPRIGHT,CROUCHED = 1,2,3,0,1
local templates = {}
CreatureTemplates = {}
function CreatureTemplates:addCreatureTemplate(t,key)
	assert(not templates[key] and t.optionsBitmask == INVULNERABLE+AIENABLED and t.customAiMap == "cityPatrol" and t.baseXp == 0)
	local f = assert(io.open("bin/scripts/" .. t.templates[1]:gsub("%.iff$",".lua"),"r"))
	f:close()
	templates[key] = t
end
function registerScreenPlay(name,auto) assert(auto == (name == "NabooParish")) end
dofile("bin/scripts/mobile/townsperson/naboo_parish.lua")
for _,name in ipairs({"naboo_mass/calendar","naboo_parish","naboo_mass"}) do
	dofile("bin/scripts/screenplays/cities/" .. name .. ".lua")
end
assert(templates.naboo_parish_priest.customName == "Father Elias Vale")
-- These CDFs have a bare head for the priest and full robes for his assistants.
assert(templates.naboo_parish_priest.templates[1]=="object/mobile/dressed_tatooine_dim_u_preacher.iff")
assert(templates.naboo_parish_lector.templates[1]=="object/mobile/dressed_diplomat_human_female_01.iff")
assert(templates.naboo_parish_acolyte.templates[1]=="object/mobile/dressed_diplomat_human_male_01.iff")
local P,M,menu = NabooParish,NabooMass,NabooMassMenu
local open = 1796569200000
local calendar = NabooMassCalendar
calendar.root = "bin/scripts/screenplays/cities/naboo_mass/"
local weeks = calendar.weeks
local annualByDate = {}
for j,row in ipairs(calendar.specials) do
	assert(j==1 or calendar.specials[j-1][2]<row[2])
	annualByDate[row[3]..row[5]]=row
end
local holyDays = {}
for _,date in ipairs({"2027-02-10","2027-03-25","2027-03-26","2027-03-27"}) do
	table.insert(holyDays,assert(annualByDate[date.."1900"] or annualByDate[date.."2000"]))
end
local pilot = M:weekAt(open)
assert(weeks[pilot][2]*1000==open and weeks[pilot][4]=="B.advent2")
for i,row in ipairs(weeks) do
	assert(M:weekAt(row[1]*1000)==i and M:weekAt(row[1]*1000-1)==i-1)
	assert(M:weekAt(row[2]*1000)==i)
end
local function selected()
	return assert(M:scriptFor(readData("NabooMass:week")))
end
local now = open-86400000
local data,status,world,events,lines = {},{},{},{},{}
local count,walks = 0,0
function isZoneEnabled(z) return z=="naboo" end
function readData(k) return data[k] or 0 end
function writeData(k,v) data[k] = v end
function getQuestStatus(k) return status[k] end
function setQuestStatus(k,v) status[k] = v end
function getTimestampMilli() return now end
function getSceneObject(id) return world[id] end
function createEvent(ms,name,method,p,arg)
	assert(ms>=1 and ms<4294967296 and p==world[P.cell])
	table.insert(events,{at=now+ms,name=name,method=method,p=p,arg=arg})
end
local function step()
	local index = 1
	for i,e in ipairs(events) do if e.at<events[index].at then index=i end end
	local e = assert(table.remove(events,index),"no event")
	now = e.at
	_G[e.name][e.method](_G[e.name],e.p,e.arg)
	return e
end
local function untilTime(limit)
	for _=1,3000 do
		local nextAt = math.huge
		for _,e in ipairs(events) do nextAt=math.min(nextAt,e.at) end
		if nextAt>limit then now=limit return end
		step()
	end
	error("too many callbacks")
end

local obj = {}
local function add(id,kind,x,z,y,parent)
	local p = setmetatable({id=id,kind=kind,x=x,z=z,y=y,parent=parent,children={},posture=UPRIGHT},{__index=obj})
	world[id] = p
	if parent then table.insert(world[parent].children,p) end
	return p
end
local building = add(P.building,"building")
building.path = "object/building/naboo/stardust_naboo_church.iff"
local cell = add(P.cell,"cell",0,0,0,P.building)
function obj:getObjectID() return self.id end
function obj:getParentID() return self.parent end
function obj:isBuildingObject() return self==building end
function obj:isCellObject() return self==cell end
function obj:getZoneName() return "naboo" end
function obj:getNamedCell(name) assert(self==building and name=="sanctuary") return cell end
function obj:getContainerObjectsSize() return #self.children end
function obj:getContainerObject(i) return assert(self.children[i+1]) end
function obj:getTemplateObjectPath() return self.path end
function obj:getCreatureTemplateName() return self.template end
function obj:getPositionX() return self.x end
function obj:getPositionY() return self.y end
function obj:getPositionZ() return self.z end
function obj:getDistanceTo3d(b) return math.sqrt((self.x-b.x)^2+(self.y-b.y)^2+(self.z-b.z)^2) end
function obj:isAiAgent() return self.kind=="npc" end
function obj:isPlayerCreature() return self.kind=="player" end
function obj:hasState(s) return self.state==s and 1 or 0 end
function obj:clearState(s) assert(s==self.state) self.state=nil end
function obj:setState(s) self.state=s self.posture=8 end
function obj:getPosture() return self.posture end
function obj:setPosture(p) self.posture=p end
function obj:setObjectMenuComponent(name) self.menu=name end
function obj:clearPatrolPoints() end
function obj:clearCurrentPath() end
function obj:setMovementState(mode) self.mode=mode end
function obj:addObjectFlag(flag) self.flag=flag end
function obj:removeObjectFlag(flag) self.flag=nil end
function obj:setHomeLocation(x,z,y,c) assert(c==cell) self.home={x,z,y} end
function obj:updateDirection(a) self.dir=a end
function obj:setNextPosition(x,z,y,id)
	assert(id==P.cell and self.mode==AI_PATROLLING and not self.flag and not self.state)
	walks=walks+1
	-- Simulate a blocked movement every third leg, including in an unobserved room.
	if walks%3~=0 then self.x,self.z,self.y=x,z,y end
end
function obj:executeBehavior() end
function obj:teleport(x,z,y,id)
	assert(self:isAiAgent() and id==P.cell and not self.state)
	self.x,self.z,self.y=x,z,y
end
function obj:doAnimation(anim) assert(type(anim)=="string") end
function obj:getPlayerObject() return self end
function obj:hasGodMode() return self.god end
function obj:isInRangeWithObject3d(p,r) return self:getDistanceTo3d(p)<=r end
function obj:sendSystemMessage(s) self.message=s end
function spawnMobile(zone,key,respawn,x,z,y,heading,id)
	assert(not M:active() and zone=="naboo" and templates[key] and respawn==0 and id==P.cell)
	count=count+1
	local p = add(100+count,"npc",x,z,y,id)
	p.template=key
	return p
end
function spatialChatInCell(p,text,verb)
	assert(p:isAiAgent() and p.parent==P.cell and verb=="say" and #text>0 and #text<=180)
	local cue = selected().cues[readData("NabooMass:index")]
	if cue and (cue[2]=="spiritual_communion" or cue[2]=="miserere") then
		if cue[2]=="spiritual_communion" then assert(p==P:actor("priest")) end
		for i=1,12 do
			local npc = P:actor(string.format("parish%02d",i))
			assert(npc.flag==AI_STATIONARY and npc.posture==CROUCHED,"Collect began during a return walk")
		end
	end
	table.insert(lines,{now,p.template,text})
end
function LuaObjectMenuResponse(m) return m end
local items = {}
function items:addRadialMenuItem(id,kind,label) self[id]=label end

local positions = {-4.03,-3.06,-2.09,2.09,3.06,4.03}
for i=0,59 do
	local p = add(P.firstChair+i,"chair",positions[i%6+1]-.021,.855225,7.29-math.floor(i/6)*1.95,P.cell)
	p.path="object/tangible/furniture/rustic/chair_rustic_s01.iff"
end
local seat = world[P.firstChair+50]
local staff = add(900,"player",seat.x,seat.z,seat.y,P.cell)
staff.state=0x80000
local function boot() P:start() assert(step().method=="initialize") end
local slot = "NabooMass:2026-12-06:1000"
local function request(action)
	-- LuaObjectMenuComponent passes the selected byte via lua_pushnumber, a float on Lua 5.3.
	menu:handleObjectMenuSelect(P:actor("priest"),staff,action+0.0)
	untilTime(now+2)
end
local function checkSeats()
	local assigned = {}
	for i=1,12 do
		local key = string.format("parish%02d",i)
		local npc = assert(P:actor(key))
		local chair = assert(world[readData("NabooParish:seat:"..key)])
		assert(chair.kind=="chair" and not assigned[chair])
		assigned[chair]=true
		assert(npc.state==0x80000 and math.abs(npc.dir-math.pi)<.001)
		assert(math.abs(npc.x-chair.x)<.005 and math.abs(npc.z-chair.z)<.005)
		assert(math.abs(npc.y-(chair.y-.723486))<.005, key.." is off the chair foot hardpoint")
		assert(npc.home[1]==npc.x and npc.home[2]==npc.z and npc.home[3]==npc.y)
		if staff.parent==P.cell and staff.state==0x80000 then assert(chair~=seat) end
	end
end
local function checkLines()
	checkSeats()
	local n,spoken,unison,atRail = 0,0,0,0
	local collect = {}
	local short = {amen=true,great_amen=true,spirit=true,thanks=true,palms_salutation=true,hosanna=true}
	local solo = {}
	local script = selected()
	local cues = script.cues
	for index,cue in ipairs(cues) do
		if cue[2]=="communion" and cue[6] and cue[6]:match("^parish") then
			atRail=atRail+1
			assert(cue[6]==string.format("parish%02d",atRail))
			local bread,cup = cues[index+1],cues[index+2]
			assert(bread[2]=="bread_words" and bread[3]=="priest" and bread[4]=="The Body of Christ.")
			assert(cup[2]=="cup_words" and cup[3]=="priest" and cup[4]=="The Blood of Christ, The Cup of Salvation.")
			assert(cues[index+3][6]=="return")
		end
		if cue[2]=="spiritual_communion" then
			assert(atRail==12 and cue[3]=="priest")
			if #collect==0 then assert(cues[index-1][6]=="return" and cue[5]=="kneel") end
			table.insert(collect,cue[4])
			if cues[index+1][2]~="spiritual_communion" then
				assert(cues[index+1][2]=="amen" and cues[index+2][2]=="silence")
				assert(cues[index+3][2]=="pray" and cues[index+4][2]=="postcommunion")
			end
		end
		if cue[3] then
			spoken=spoken+1
			if short[cue[2]] or cue[3]=="congregation" then
				assert(cue[3]=="congregation")
				unison=unison+1
				local at = lines[n+1][1]
				for i=1,12 do
					n=n+1
					local line = assert(lines[n])
					assert(line[1]==at and line[2]==string.format("naboo_parish_parish%02d",i) and line[3]==cue[4],n)
				end
			else
				n=n+1
				assert(lines[n] and lines[n][2]=="naboo_parish_"..cue[3] and lines[n][3]==cue[4],n)
				solo[cue[3]]=true
			end
		end
	end
	for i=1,12 do assert(solo[string.format("parish%02d",i)]) end
	local prayer = table.concat(collect," ")
	if script.key=="good_friday" then
		assert(atRail==0 and prayer=="")
	else
		assert(atRail==12 and prayer:find("bless all here present") and prayer:find("spiritual communion with thee"))
	end
	local info = calendar.services[script.key]
	assert(spoken==info.spoken and n==spoken+11*unison and #lines==n and count==15 and not M:active())
	if script.key=="B.advent2" then assert(spoken==288 and unison==13 and n==431) end
end
-- The sanctuary must be valid even when the room has no usable furniture.
local buildingPath = building.path
building.path="object/building/naboo/other.iff"
P:start()
assert(count==0 and #events==0)
building.path=buildingPath
local chairs = {}
for i=0,59 do
	chairs[i]=world[P.firstChair+i]
	world[P.firstChair+i]=nil
end
local function checkStanding()
	local places={}
	for i=1,12 do
		local key=string.format("parish%02d",i)
		local npc=assert(P:actor(key))
		assert(readData("NabooParish:seat:"..key)==0 and not npc.state and npc.posture==UPRIGHT)
		local place=npc.x.."/"..npc.y
		assert(npc.parent==P.cell and math.abs(npc.x)==6.3 and not places[place])
		places[place]=true
	end
end
local initial=now
boot()
assert(count==15 and P:ready() and P:actor("priest").menu=="NabooMassMenu")
local originalPriest=P:actor("priest")
checkStanding()
untilTime(open)
assert(M:active() and status[slot]=="opened")
untilTime(open+3600000)
assert(status[slot]=="completed" and not M:active() and #lines==431)
checkStanding()
-- One missing chair (the reported ID), two mismatches and a player in
-- parish01's usual chair. Bind all 12 to real, distinct alternatives.
events,data,status,lines={},{},{},{}
now=initial
for i=1,59 do world[P.firstChair+i]=chairs[i] end
local path=chairs[32].path
chairs[46].parent=0
chairs[32].path="object/tangible/furniture/other.iff"
boot()
assert(count==15 and originalPriest==P:actor("priest"))
checkSeats()
for i=1,12 do
	local id=readData("NabooParish:seat:"..string.format("parish%02d",i))
	assert(id~=P.firstChair and id~=chairs[46].id and id~=chairs[32].id)
end
-- The original layout becomes available again, with no new residents.
world[P.firstChair]=chairs[0]
chairs[46].parent=P.cell
chairs[32].path=path
boot()
assert(readData("NabooParish:seat:parish02")==chairs[46].id)
assert(readData("NabooParish:seat:parish03")==chairs[32].id)
local priest=P:actor("priest")
assert(count==15 and priest.menu=="NabooMassMenu")
-- Losing the last member must interrupt unison before anyone speaks.
local last = P:actor("parish12")
last.parent=0
local ok,err = pcall(P.speak,P,"congregation","Amen.")
assert(not ok and tostring(err):find("parish12") and #lines==0)
last.parent=P.cell
checkSeats()
assert(readData("NabooParish:seat:parish01")~=seat.id)
local ids={}
for i=101,115 do ids[i]=world[i] end
boot()
assert(count==15 and P:actor("priest")==priest)
menu:fillObjectMenuResponse(priest,items,staff)
assert(not items[132])
request(132)
assert(not M:active())
staff.god=true
menu:fillObjectMenuResponse(priest,items,staff)
for i=131,140 do assert(items[i]) end
request(131)
assert(staff.message and staff.message:find("at rest"),"Mass status did not reach the controller")
menu:handleObjectMenuSelect(priest,staff,132.0)
staff.god=false
untilTime(now+3)
assert(not M:active())
staff.god=true
-- On Saturday, replay the previous Sunday and preview the next without consuming either slot.
request(132)
assert(M:active() and selected().key=="B.advent1")
untilTime(now+3600000)
checkLines()
lines={}
local preview = assert(M:scriptFor(pilot))
local saved = preview.cues[3][4]
preview.cues[3][4] = nil
request(134)
assert(not M:active() and staff.message:find("incomplete"))
preview.cues[3][4] = saved
request(134)
assert(M:active())
local oldRun = data["NabooMass:run"]
request(134)
assert(data["NabooMass:run"]==oldRun and staff.message:find("already"))
request(131)
assert(staff.message:find("preparation"))
request(133)
assert(not M:active() and not status[slot])
checkSeats()
request(134)
M:tick(cell,oldRun.."/2")
assert(data["NabooMass:index"]==2)
untilTime(now+3600000)
checkLines()
assert(not status[slot])
print("Manual replay passed, first to last line: " .. (lines[#lines][1]-lines[1][1]) .. " ms")
lines={}
untilTime(open-600000)
request(132)
assert(not M:active())
untilTime(open-300000)
assert(status[slot]=="gathering" and M:active())
-- A fresh Director before opening adopts the same actors and reconstructs preparation.
events,data={},{}
boot()
untilTime(open)
assert(status[slot]=="opened" and M:active() and #lines==0)
staff.parent=nil
untilTime(open+3600000)
checkLines()
assert(lines[1][1]==open+28000 and status[slot]=="completed")
for i,p in pairs(ids) do assert(world[i]==p and p.parent==P.cell and p.flag==AI_STATIONARY) end
assert(priest==P:actor("priest") and staff.state==0x80000)
boot()
assert(not M:active() and #events>0 and count==15)
status[slot]="opened"
boot()
assert(status[slot]=="interrupted" and not M:active())
staff.parent=P.cell
-- The occupied pew forced a substitute seat at startup. Vacate it and click at the altar.
P:rest(cell)
assert(readData("NabooParish:seat:parish01")~=seat.id)
staff.state=nil
staff.x,staff.z,staff.y=priest.x,priest.z,priest.y
request(132)
assert(M:active() and staff.message:find("gathering"),"Start failed next to the priest")
checkSeats()
assert(readData("NabooParish:seat:parish01")==seat.id)
request(133)
assert(not M:active() and staff.message:find("stopped"),"Stop did not reach the controller")
request(132)
local lector=P:actor("lector")
lector.parent=0
untilTime(now+180000)
assert(not M:active() and count==15)
lector.parent=P.cell
-- The failed manual run must not prevent future openings. Exercise the actual weekly alarms.
local order={"B.advent3","B.advent4","B.christmas1","B.christmas2","B.epiphany1",
	"B.epiphany2","B.epiphany3","B.epiphany4","B.epiphany_last"}
for offset,key in ipairs(order) do
	local row=weeks[pilot+offset]
	local when=row[2]*1000
	local id="NabooMass:"..row[3]..":1000"
	lines={}
	untilTime(when-300001)
	-- Christmas Eve and Day can intervene between these Sundays.
	lines={}
	assert(not M:active() and not status[id])
	untilTime(when-300000)
	assert(status[id]=="gathering" and selected().key==key and M:active())
	untilTime(when+3600000)
	assert(status[id]=="completed" and lines[1][1]==when+28000)
	checkLines()
	for i,p in pairs(ids) do assert(world[i]==p and p.parent==P.cell) end
end
-- Ash Wednesday falls between the last Epiphany Sunday and Lent I.
lines={}
untilTime(holyDays[1][2]*1000+3600000)
assert(status["NabooMass:2027-02-10:1900"]=="completed")
checkLines()
-- Absent content must never replay the previous Sunday. Keep the alarm running.
local missing=weeks[pilot+#order+1]
local held=calendar.services[missing[4]]
calendar.services[missing[4]]=nil
lines={}
untilTime(missing[2]*1000+1000)
assert(status["NabooMass:"..missing[3]..":1000"]=="unavailable" and #lines==0 and #events>0)
request(132)
assert(not M:active() and staff.message:find("not available"))
calendar.services[missing[4]]=held
-- A delayed alarm cannot consume a later opening or start last week's Mass.
local oldAlarm=data["NabooMass:alarm"]
M:gather(cell,(oldAlarm-1).."/"..pilot)
assert(data["NabooMass:alarm"]==oldAlarm and not M:active())
-- A cold boot after a missed Sunday leaves replay available without automatic catch-up.
events,data,status,lines={},{},{},{}
now=open+3600000
boot()
assert(status[slot]=="missed" and not M:active() and #lines==0)
request(132)
assert(M:active() and selected().key=="B.advent2")
untilTime(now+3600000)
checkLines()
assert(status[slot]=="missed")
-- Execute every distinct dated assignment against the real movement and speech adapters.
local seen,completed = {},0
for i,row in ipairs(weeks) do
	local key,when = row[4],row[2]*1000
	assert(calendar.services[key],"Unfilled Sunday "..row[3].." "..key)
	if not seen[key] then
		events,data,status,lines={},{},{},{}
		now=when-4200000
		boot()
		local info = calendar.services[key]
		local isPalm = key:match("%.palm$")~=nil
		if isPalm then
			assert(info.reserve>=3600000)
			local cutoff=when-300000-info.reserve
			untilTime(cutoff-10)
			request(132)
			assert(M:active())
			request(133)
			untilTime(cutoff)
			request(132)
			assert(not M:active() and staff.message:find("about to begin"))
		end
		untilTime(when-300000)
		assert(M:active() and selected().key==key)
		untilTime(when+info.reserve-30000)
		assert(status["NabooMass:"..row[3]..":1000"]=="completed",key)
		assert(lines[1][1]==when+(isPalm and 0 or 28000),key)
		checkLines()
		seen[key]=true
		completed=completed+1
	end
end
assert(completed==189 and #calendar.specials==586)
-- Manual rehearsals use the same choreography and never consume a dated slot.
for j,row in ipairs(holyDays) do
	local id="NabooMass:"..row[3]..":"..row[5]
	local when=row[2]*1000
	events,data,status,lines={},{},{},{}
	now=when+60000
	boot()
	assert(status[id]=="missed" and not M:active())
	request(134+j)
	assert(M:active() and selected().key==row[4])
	untilTime(now+calendar.services[row[4]].reserve)
	checkLines()
	assert(status[id]=="missed")
	events,data,status,lines={},{},{},{}
	now=when-360000
	boot()
	request(138)
	assert(not M:active() and staff.message:find("about to begin"))
	request(131)
	assert(staff.message:find(row[3],1,true) and staff.message:find(j==4 and "8 PM" or "7 PM"))
	untilTime(when-300000)
	assert(M:active() and status[id]=="gathering")
	events,data={},{}
	boot()
	untilTime(when)
	assert(M:active() and selected().key==row[4] and status[id]=="opened")
	untilTime(when+calendar.services[row[4]].reserve)
	assert(status[id]=="completed")
	checkLines()
	seen[row[4]]=true
	completed=completed+1
end
-- Run through the Triduum and Easter Sunday on a single uninterrupted clock.
events,data,status,lines={},{},{},{}
now=holyDays[2][2]*1000-360000
boot()
local easter=weeks[M:weekAt(holyDays[4][2]*1000)+1]
assert(easter[3]=="2027-03-28" and easter[4]=="B.easter1")
for _,row in ipairs({holyDays[2],holyDays[3],holyDays[4],easter}) do
	local when=row[2]*1000
	local id="NabooMass:"..row[3]..":"..(row[5] or "1000")
	lines={}
	untilTime(when-300001)
	assert(not status[id] and not M:active())
	untilTime(when)
	assert(status[id]=="opened" and selected().key==row[4])
	untilTime(when+calendar.services[row[4]].reserve)
	assert(status[id]=="completed")
	checkLines()
	for i,p in pairs(ids) do assert(world[i]==p and p.parent==P.cell) end
end
-- Christmas can share a date across both tables, but never a slot.
for _,year in ipairs({"2026","2027","2028","2033"}) do
	local day=year.."-12-25"
	local night=assert(annualByDate[day.."0000"])
	local midnight=night[2]*1000
	local morning=annualByDate[day.."1000"]
	if year=="2033" then
		assert(not morning)
		morning=weeks[M:weekAt(midnight)]
	end
	assert(morning[3]==day and morning[2]*1000==midnight+36000000)
	assert(morning[4]==night[4]:sub(1,2).."nativity")
	local nightId,dayId="NabooMass:"..day..":0000","NabooMass:"..day..":1000"
	events,data,status,lines={},{},{},{}
	now=midnight-420000
	boot()
	request(131)
	assert(staff.message:find("midnight") and staff.message:find(day,1,true))
	request(140)
	assert(not M:active() and staff.message:find("about to begin"))
	untilTime(midnight-300001)
	assert(not M:active())
	untilTime(midnight-300000)
	assert(status[nightId]=="gathering" and selected().key==night[4])
	events,data={},{}
	boot()
	untilTime(midnight)
	assert(status[nightId]=="opened" and not status[dayId])
	untilTime(midnight+3600000)
	assert(status[nightId]=="completed" and lines[1][1]==midnight+28000)
	checkLines()
	if not seen[night[4]] then seen[night[4]]=true completed=completed+1 end
	lines={}
	request(131)
	assert(staff.message:find("10 AM") and staff.message:find("Christmas Day Mass"))
	untilTime(midnight+36000000)
	assert(status[dayId]=="opened" and selected().key==morning[4])
	untilTime(midnight+39600000)
	assert(status[dayId]=="completed" and status[nightId]=="completed")
	checkLines()
	-- An offline midnight must leave Christmas morning available. Neither
	-- manual button should consume a slot, even on a Christmas Sunday.
	events,data,status,lines={},{},{},{}
	now=midnight+3600000
	boot()
	assert(status[nightId]=="missed" and not status[dayId] and not M:active())
	for action=139,140 do
		request(action)
		assert(M:active() and selected().key==(action==139 and night[4] or morning[4]))
		untilTime(now+3600000)
		checkLines()
		lines={}
	end
	assert(status[nightId]=="missed" and not status[dayId])
	untilTime(midnight+39600000)
	assert(status[dayId]=="completed" and status[nightId]=="missed")
	checkLines()
	if year=="2033" then
		request(132)
		assert(M:active() and selected().key==morning[4])
		request(133)
	end
end
for key in pairs(calendar.services) do assert(seen[key],key) end
assert(completed==196)
print("PASS: "..completed.." complete services, "..#weeks.." Sundays, 400 evenings, 200 Christmas openings, Triduum, previews, downtime, parish and Communion")
