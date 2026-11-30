ImperialSenateSession = ScreenPlay:new {
	screenplayName = "ImperialSenateSession", numberOfActs = 1,
	buildingID = 1493100288, startHour = 12, startMinute = 0,
	agendas = {"revenue_and_defense"},
	secondsPerWord = 0.32, lineLead = 0.9, minimumLine = 2.3, voteSeconds = 9,
}
registerScreenPlay("ImperialSenateSession", true)

local S = ImperialSenateSession
local prefix = "ImperialSenateSession:"
local function get(k) return readData(prefix .. k) end
local function set(k,v) writeData(prefix .. k,v) end
local function log(s) print("[ImperialSenateSession] " .. s) end
local function id(p) return SceneObject(p):getObjectID() end
local function later(p, method, ms, args)
	createEvent(math.max(1, math.ceil(ms)), S.screenplayName, method, p, args or "")
end
local function chamber()
	local b = getSceneObject(S.buildingID)
	if not b or SceneObject(b):getTemplateObjectPath() ~= "object/building/coruscant/imperial_senate.iff" then return end
	return BuildingObject(b):getCell(2)
end

-- Building-local X, height, northing, heading. Pod positions match the walkable islands.
local cast = {}
local function post(key, mobile, name, x, z, y, dir)
	cast[key] = {mobile = "senate_session_" .. mobile, name = name, x=x, z=z, y=y, dir=dir}
end
local function pod(key, label, tier, bay)
	local row = tier-1
	local r = 62 + 7*row
	local count = math.floor(2*math.pi*r/13+.5)
	local angle = (bay + (row%2)*.5)*2*math.pi/count
	post(key, "delegate", label, (r-1.375)*math.sin(angle), -40+8*row-1.48+2.302,
		-(r-1.375)*math.cos(angle), -math.deg(angle))
end
post("chair","vizier","Mas Amedda",0,12.06,-.34,180)
post("announcer","announcer","Senate Announcer",-2.9,0,-90.1,0)
pod("ghorman","Senator of Ghorman",7,12)
pod("corellia","Senator of Corellia",6,23)
pod("kuat","Senator of Kuat",10,24)
pod("alderaan","Senator of Alderaan",8,7)
pod("chandrila","Senator of Chandrila",9,45)
pod("corulag","Senator of Corulag",11,26)
pod("eriadu","Senator of Eriadu",12,44)
pod("delegate1","Senate Delegate",7,13)
pod("delegate2","Senate Delegate",5,21)
pod("delegate3","Senate Delegate",14,39)
pod("delegate4","Senate Delegate",4,29)
-- Add {name="Senate Delegate", tier=..., bay=...} to an unused pod after measuring FPS.
local backgroundSeats = {}
for i, seat in ipairs(backgroundSeats) do
	pod("background" .. i, seat.name, seat.tier, seat.bay)
end
-- The existing lift serves an enclosed shaft. Stage the party inside its opaque head.
post("guard1","guard","Imperial Royal Guard",-1.74,8.7,.15,180)
post("guard2","guard","Imperial Royal Guard",1.74,8.7,.15,180)
post("emperor","emperor","Emperor Palpatine",0,8.7,.52,180)

local loyalists = {"kuat","corulag","eriadu"}
local blocs = {loyalists=loyalists, opposition={"alderaan","chandrila","ghorman"},
	benches={"corellia","alderaan","chandrila","delegate1","delegate2","delegate3","delegate4"}}
local function actor(key)
	local oid = get("actor:" .. key)
	if oid == 0 then return end
	local p = getSceneObject(oid)
	if p and SceneObject(p):isAiAgent() and AiAgent(p):getCreatureTemplateName() == cast[key].mobile then return p end
end
local function spawn(pCell,key)
	local spec = cast[key]
	if not spec or actor(key) then return false end
	local p = spawnMobile("coruscant", spec.mobile, 0, spec.x,spec.z,spec.y,spec.dir,id(pCell))
	if not p then return false end
	set("actor:" .. key,id(p))
	SceneObject(p):setCustomObjectName(spec.name)
	AiAgent(p):addObjectFlag(AI_STATIONARY)
	return true
end
local function remove(key)
	local p = actor(key)
	if p then SceneObject(p):destroyObjectFromWorld() end
	deleteData(prefix .. "actor:" .. key)
end
local function gesture(key, anim)
	local p = actor(key)
	if p then CreatureObject(p):doAnimation(anim) end
end
local function face(key, other)
	local p,q = actor(key),actor(other)
	if p and q then SceneObject(p):faceObject(q,true) end
end
local function sound(pCell, file)
	local anchor = actor("chair")
	if not anchor then return end
	local cellID = id(pCell)
	for _, p in ipairs(SceneObject(anchor):getPlayersInRange(500) or {}) do
		if SceneObject(p):getParentID() == cellID then CreatureObject(p):playMusicMessage(file) end
	end
end
local function move(pCell,key,x,z,y)
	local p = actor(key)
	if p then SceneObject(p):teleport(x,z,y,id(pCell)) end
end
local function agenda()
	return SenateAgendas[S.agendas[get("agenda")]]
end
local function cleanup(reason)
	set("run", get("run")+1)
	set("step",0)
	for key in pairs(cast) do remove(key) end
	log(reason)
end

-- The client displays 06:00 at phase zero. Calculate against the zone's elapsed
-- seconds and the cycle read from its terrain. A real-world date is never used.
local function nextOpening(now,cycle)
	local offset = ((S.startHour*60+S.startMinute-360)%1440) * cycle / 1440
	local day = math.floor((now-offset)/cycle)
	local target = offset+day*cycle
	if target < now or get("lastNoon") == math.ceil(target)+1 then
		day,target = day+1,target+cycle
	end
	return math.ceil(target),day
end
local function arm(pCell)
	local now,cycle = getPlanetClock("coruscant")
	if not now then later(pCell,"reschedule",30000); return end
	local target = nextOpening(now,cycle)
	if get("armed") == target+1 then return end
	set("armed",target+1)
	later(pCell,"opening",1000*(target-now),tostring(target))
	log(string.format("Scheduled for %02d:%02d Coruscant time, in %d real seconds.",S.startHour,S.startMinute,target-now))
end
function S:start()
	if not isZoneEnabled("coruscant") then return end
	local pCell = chamber()
	if pCell then later(pCell,"reschedule",1)
	else later(nil,"start",30000) end
end
function S:reschedule(pCell)
	if pCell and pCell == chamber() then arm(pCell) end
end
function S:opening(pCell,token)
	local target = tonumber(token)
	if not target or target+1 ~= get("armed") or not pCell or pCell ~= chamber() then return end
	local now, cycle = getPlanetClock("coruscant")
	if not now then later(pCell,"opening",30000,token); return end
	if now < target then later(pCell,"opening",1000*(target-now),token); return end
	set("armed",0)
	set("lastNoon",target+1)
	arm(pCell)
	if now-target < 60 and get("step")==0 then
		self:begin(pCell,false,math.floor(target/cycle)%#self.agendas+1)
	end
end

local function begin(self,pCell,fast,choice)
	if get("step") ~= 0 or not pCell or pCell ~= chamber() then return end
	set("agenda",choice)
	local a = agenda()
	if not a or not a.cues[1] then log("Invalid agenda at opening."); return end
	if #a.roles + #backgroundSeats + 3 > 85 then log("Agenda exceeds the chamber cast limit."); return end
	set("run",get("run")+1)
	set("step",1)
	set("seen",0)
	set("fast",fast and 1 or 0)
	for _,key in ipairs(a.roles) do
		if not spawn(pCell,key) then cleanup("Cast initialization failed for " .. key); return end
	end
	for i in ipairs(backgroundSeats) do
		if not spawn(pCell, "background" .. i) then cleanup("Background delegate spawn failed."); return end
	end
	log("Opened " .. a.title)
	self:tick(pCell,get("run") .. "/1")
end

local function lineTime(line)
	local _,words = line:gsub("%S+","")
	return math.max(S.minimumLine,S.lineLead + words*S.secondsPerWord)
end
local function scheduleNext(pCell,idx,delay)
	local nextStep = idx+1
	set("step",nextStep)
	later(pCell,"tick",delay * (get("fast")==1 and 100 or 1000),get("run") .. "/" .. nextStep)
end

-- Lift motion is local to the existing plinth. Guards rise first and leave last.
-- Keep motion at real speed even during an accelerated rehearsal.
local function startLift(pCell,idx,kind)
	set("frame",0)
	later(pCell,"lift",1,get("run") .. "/" .. idx .. "/" .. kind .. "/1")
end
local function lift(self,pCell,args)
	local run,idx,kind,frame=args:match("^(%d+)/(%d+)/(%a+)/(%d+)$")
	idx,frame=tonumber(idx),tonumber(frame)
	if tonumber(run)~=get("run") or idx~=get("step") or frame~=get("frame")+1 then return end
	set("frame",frame)
	local keys = kind=="escort" and {"guard1","guard2"} or kind=="arrival" and {"emperor"} or {"emperor","guard1","guard2"}
	local frames = kind=="departure" and 23 or 16
	for _,key in ipairs(keys) do
		if not actor(key) then cleanup("Lost lift passenger " .. key); return end
		local spec=cast[key]
		local t=math.min(1,math.max(0,(frame-(kind=="departure" and key~="emperor" and 7 or 0))/16))
		if kind=="departure" then t=1-t end
		move(pCell,key,spec.x,spec.z+(12.06-spec.z)*t,spec.y)
	end
	if frame < frames then
		later(pCell,"lift",200,run .. "/" .. idx .. "/" .. kind .. "/" .. (frame+1))
	else
		if kind=="departure" then for _,key in ipairs(keys) do remove(key) end end
		scheduleNext(pCell,idx,1)
	end
end

local function tick(self,pCell,token)
	local run,idx=token:match("^(%d+)/(%d+)$")
	idx=tonumber(idx)
	if tonumber(run)~=get("run") or idx~=get("step") or idx==get("seen") then return end
	set("seen",idx)
	if pCell~=chamber() then cleanup("Interrupted: the chamber is unavailable."); return end
	local a=agenda()
	if not a then cleanup("Interrupted: agenda missing."); return end
	local c=a.cues[idx]
	if not c then cleanup("Session adjourned. Cast dismissed."); return end
	local key,delay=c[1],0
	if get("debug")==1 then log(idx .. " " .. key .. " " .. tostring(c[2])) end
	if key=="arrival" or key=="escort" then
		local party=key=="arrival" and {"emperor"} or {"guard1","guard2"}
		for _,role in ipairs(party) do
			if not spawn(pCell,role) then cleanup("Entrance failed for " .. role); return end
		end
		log(key=="arrival" and "Emperor arriving." or "Royal escort arriving.")
		startLift(pCell,idx,key)
		return
	elseif key=="departure" then
		log("Emperor departing.")
		startLift(pCell,idx,key)
		return
	elseif key=="phase" then
		writeStringData(prefix .. "phase",c[2])
	elseif key=="vote" then
		writeStringData(prefix .. "phase",c[2])
		for _,role in ipairs(a.roles) do
			if role~="chair" and role~="announcer" then gesture(role,"check_wrist_device") end
		end
		sound(pCell,"sound/ui_select_info.snd")
		delay=self.voteSeconds
	elseif key=="gavel" then
		gesture("chair","manipulate_medium")
		sound(pCell,"sound/ui_select.snd")
		delay=c[2]
	elseif key=="gesture" then gesture(c[2],c[3]); delay=c[4]
	elseif key=="face" then face(c[2],c[3])
	elseif key=="reaction" then
		for _,role in ipairs(blocs[c[2]]) do gesture(role,c[3]) end
		delay=c[4]
	elseif key=="wait" then delay=c[2]
	elseif key=="yield" then
		move(pCell,"chair",-1.1,12.06,-.65)
		move(pCell,"emperor",0,12.06,-.34)
		face("chair","emperor")
		delay=2
	elseif key=="returnChair" then
		move(pCell,"chair",0,12.06,-.34)
		local chair=actor("chair")
		if not chair then cleanup("Interrupted: presiding officer missing."); return end
		SceneObject(chair):updateDirection(math.pi)
		delay=2
	else
		local aside=key=="aside"
		local who,line=aside and c[2] or key,aside and c[3] or c[2]
		local p=cast[who] and actor(who)
		if not p or SceneObject(p):getParentID()~=id(pCell) then cleanup("Interrupted: speaker missing (" .. who .. ")."); return end
		if who~="chair" and who~="emperor" then face(who,aside and "delegate1" or "chair") end
		if who=="announcer" then log(line) end
		spatialChatInCell(p,line,aside and "whisper" or "shout")
		delay=lineTime(line)
	end
	scheduleNext(pCell,idx,delay)
end

local function runStage(method, self, ...)
	local ok, err = pcall(method, self, ...)
	if not ok then cleanup("Session interrupted: " .. tostring(err)) end
end

function S:begin(...) runStage(begin, self, ...) end
function S:tick(...) runStage(tick, self, ...) end
function S:lift(...) runStage(lift, self, ...) end

local controls = {
	{131,"Session status"}, {132,"Choose Senate session"}, {133,"Choose accelerated rehearsal"},
	{134,"Stop Senate session"}, {135,"Reset session cast"}, {136,"Toggle session debug log"},
}
local sessionWindow = 15243

function S:adminMenu(menu)
	for _,control in ipairs(controls) do LuaObjectMenuResponse(menu):addRadialMenuItem(control[1],3,control[2]) end
end

local function chooseAgenda(p, panel, action)
	if get("step") ~= 0 then
		CreatureObject(p):sendSystemMessage("A Senate session is already in progress.")
		return
	end
	local fast = action == 133
	local ghost = CreatureObject(p):getPlayerObject()
	PlayerObject(ghost):closeSuiWindowType(sessionWindow)
	local list = SuiListBox.new(S.screenplayName, fast and "selectedRehearsal" or "selectedSession")
	list.setWindowType(sessionWindow)
	list.setTitle(fast and "Accelerated Senate rehearsal" or "Imperial Senate session")
	list.setPrompt("Choose the legislative agenda to run now.")
	list.setOkButtonText("Start")
	for _,key in ipairs(S.agendas) do
		local a = SenateAgendas[key]
		if a then list.add(a.title, key) end
	end
	list.setTargetNetworkId(id(panel))
	list.setForceCloseDistance(3)
	list.sendTo(p)
end

function S:request(p, panel, action)
	local cell = SenatePlinthTerminal:sessionDesk(p, panel)
	if not cell then return end
	if action == 132 or action == 133 then chooseAgenda(p, panel, action)
	else later(cell,"admin",1,id(p) .. "/" .. id(panel) .. "/" .. action .. "/") end
end

local function submitAgenda(p, box, event, row, action)
	row = tonumber(row)
	if not p or not box or tonumber(event) ~= 0 or not row or row < 0 or row ~= math.floor(row) then return end
	local raw = LuaSuiBoxPage(box):getSuiPageData()
	if not raw then return end
	local page = LuaSuiPageData(raw)
	local key = page:getStoredData(tostring(row))
	if not key or not SenateAgendas[key] then return end
	local panel = getSceneObject(page:getTargetNetworkId())
	local cell = SenatePlinthTerminal:sessionDesk(p, panel)
	if cell then later(cell,"admin",1,id(p) .. "/" .. id(panel) .. "/" .. action .. "/" .. key) end
end

function S:selectedSession(p, box, event, row)
	submitAgenda(p, box, event, row, 132)
end

function S:selectedRehearsal(p, box, event, row)
	submitAgenda(p, box, event, row, 133)
end

function S:admin(cell,args)
	local who,desk,action,key = args:match("^(%d+)/(%d+)/(%d+)/([%w_]*)$")
	if not who then return end
	local p, panel = getSceneObject(tonumber(who)), getSceneObject(tonumber(desk))
	if not cell or cell ~= SenatePlinthTerminal:sessionDesk(p, panel) then return end
	action=tonumber(action)
	local now,cycle=getPlanetClock("coruscant")
	local choice=now and math.floor(nextOpening(now,cycle)/cycle)%#self.agendas+1 or 1
	if action==132 or action==133 then
		if get("step") ~= 0 then
			CreatureObject(p):sendSystemMessage("A Senate session is already in progress.")
			return
		end
		for i,registered in ipairs(self.agendas) do
			if registered == key and SenateAgendas[key] then
				self:begin(cell,action==133,i)
				break
			end
		end
	elseif action==134 or action==135 then
		cleanup(action==134 and "Stopped by administrator." or "Reset by administrator.")
		arm(cell)
	elseif action==136 then set("debug",1-get("debug"))
	elseif action~=131 then return end
	local a=get("step")~=0 and agenda() or SenateAgendas[self.agendas[choice]]
	local phase=get("step")==0 and "Out of session" or readStringData(prefix .. "phase")
	local nextTime=now and string.format("%02d:%02d Coruscant time (in %.1f real minutes)",self.startHour,self.startMinute,
		math.max(0,get("armed")-1-now)/60) or "planet clock unavailable"
	CreatureObject(p):sendSystemMessage(string.format("Senate: %s. Agenda: %s. Next opening: %s. Debug: %s.",
		phase,a and a.title or "unavailable",nextTime,get("debug")==1 and "on" or "off"))
end
