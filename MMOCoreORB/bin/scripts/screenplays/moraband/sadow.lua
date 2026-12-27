local Journal=require("managers.quest.journal")
local R=require("screenplays.moraband.sadow_rooms")
local C=require("screenplays.moraband.sadow_body")
local D=require("screenplays.moraband.sadow_studies")
local E=require("screenplays.moraband.sadow_empty")
MorabandSadow=ScreenPlay:new{screenplayName="MorabandSadow"}
local S=MorabandSadow
S.start,S.shift=R.start,R.shift
registerScreenPlay(S.screenplayName,true)

local window=15324
local marker=Journal.key("mora_sadow_body")
local jobs={
	{"body",{"sheets","register","lid","burial"},"copies"},
	{"heavens",{"zero","middle","outer","indexed"},"burial"},
	{"waters",{"waterline","audience","rise"},"burial"},
	{"prisoners",{"hoods","catch","returnCord","caption"},"burial"},
	{"false",{"margins","composite","interlock","sent"},"allStudies"},
	{"departure",{"seated","vanished","secondRun","showing"},"sent"},
	{"empty",{"swap","cold","left"},"viewing"}
}
local parallel={heavens=3,prisoners=3}

local function evidence(p)
	return setmetatable({}, {__index=function(t,k)
		if k=="viewing" and not E.eligible(t) then return end
		if k=="allStudies" then return t.indexed and t.rise and t.caption end
		if k=="annotation" then
			if readScreenPlayData(p,"MorabandMinistry","sky")=="3" then
				return readScreenPlayData(p,"MorabandMinistry","skyReading")
			end
			return
		end
		local value=readScreenPlayData(p,S.screenplayName,k)
		if k=="viewing" and value~="1" then return end
		if value and value~="" then t[k]=value return value end
	end})
end

-- Keep later finds in the folio until the earlier rows are complete.
local function sync(p,f)
	for _,job in ipairs(jobs) do
		local key=Journal.key("mora_sadow_"..job[1])
		if f[job[3]] and not Journal.done(p,key) and (Journal.active(p,key) or Journal.begin(p,key,true)) then
			local ready=true
			local open=parallel[job[1]] or 1
			for i,flag in ipairs(job[2]) do
				if not ready and i>open then break end
				if not f[flag] then
					if not Journal.taskActive(p,key,i-1) then Journal.task(p,key,i-1,"active",true) end
					ready=false
				elseif not Journal.taskDone(p,key,i-1) and not Journal.task(p,key,i-1,"complete",false) then
					ready=false
					break
				end
			end
			if ready then
				Journal.complete(p,key,true)
				if MorabandAwards then MorabandAwards:notice(p,key) end
			end
		end
	end
end

local function point(p,job)
	local x,y=-1503,-664
	local h=getWorldFloor(x,y,"moraband")
	local name=job and "Sadow - "..job.title or "Tomb of Naga Sadow"
	local ok=h and h~=0 and Journal.waypoint(p,marker,"moraband",x,h,y,name,"Enter here. Take the first stair down to the orrery.")
	if not ok then CreatureObject(p):sendSystemMessage("Tomb of Naga Sadow - enter near -1503, -664. Watch for wildlife.") end
	writeScreenPlayData(p,S.screenplayName,"marked",ok and "1" or "")
end

local function guide(p,f,login)
	if not f.burial then
		if login and f.copies and f.marked~="off" then point(p) end
		return
	end
	local job=D.trail(f)
	if job then
		if f.marked~="off" and (login or f.tracked~=job.key or not f.marked) then point(p,job) end
		if f.tracked~=job.key then writeScreenPlayData(p,S.screenplayName,"tracked",job.key) end
	elseif f.marked=="1" or f.tracked then
		Journal.clearWaypoint(p,marker)
		if f.marked~="off" then writeScreenPlayData(p,S.screenplayName,"marked","") end
		writeScreenPlayData(p,S.screenplayName,"tracked","")
	end
end

local function record(p,k,id,f,flag,value)
	local function save(key,v) writeScreenPlayData(p,S.screenplayName,key,v or "1") end
	if type(flag)=="table" then
		if not D.apply(p,k,id,f,flag,save) then return false end
	elseif flag=="track" then
		local job=D.trail(f,value)
		if not job or value~=job.key then return false end
		save("tracked",job.key)
		if f.marked~="off" then point(p,job) end
	elseif flag=="mark" then point(p,D.trail(f))
	elseif flag=="unmark" then
		Journal.clearWaypoint(p,marker)
		save("marked","off")
	elseif flag=="guess" then
		if not f.copies or not f.pair or not value or f.guess==value then return false end
		if not f.sheets then save("sheets") save("firstGuess",value) end
		save("guess",value)
	elseif f[flag] then return false
	elseif flag=="copies" then
		if id~="call" then return false end
		save(flag)
		if not f.marked then point(p) end
	elseif flag=="pair" then
		if not f.copies or not f.lift1 or not f.lift2 or not f.lift3 then return false end
		save(flag)
	elseif flag=="chip" or flag=="register" then
		if k~="map" or (flag=="register" and not f.chip) then return false end
		save(flag)
		if flag=="register" then save("axis","aisle") end
	elseif flag=="cut" or flag=="lid" then
		if k~="stone" or (flag=="lid" and not f.cut) then return false end
		save(flag)
	elseif flag=="burial" then
		if not f.copies or not f.sheets or not f.register or not f.lid then return false end
		if not ((id=="fileMemorial" and value=="memorial") or (id=="fileBurial" and value=="burial")) then return false end
		save(flag,value)
		if not f.paidBody then
			save("paidBody")
			CreatureObject(p):addBankCredits(200,true)
			CreatureObject(p):sendSystemMessage("A Tomb Without a Body - Bray filed your reading. Ministry fee of 200 credits deposited.")
		end
	elseif f.copies and flag:match("^lift[123]$") then save(flag)
	else return false end
	save("revision",tostring((tonumber(f.revision) or 0)+1))
	local updated=evidence(p)
	sync(p,updated)
	if flag=="burial" or type(flag)=="table" then guide(p,updated) end
	return true
end

local function session(p)
	return S.screenplayName..":window:"..tostring(SceneObject(p):getObjectID())
end

function S:playerLoggedIn(p)
	if not p or not isZoneEnabled("moraband") or not SceneObject(p):isPlayerCreature() or not CreatureObject(p):getPlayerObject() then return end
	deleteData(session(p))
	local f=evidence(p)
	guide(p,f,true)
	sync(p,f)
end

local function show(p,o,k,id,from)
	local f=evidence(p)
	if from then
		if not E.advance(k,from,id,f) then return end
		f.skyLine=id
		f.revision=tostring((tonumber(f.revision) or 0)+1)
	end
	local text,rows=C.page(k,id,f)
	if not text or #rows>16 then return end
	local ghost=CreatureObject(p):getPlayerObject()
	if not ghost then return end
	PlayerObject(ghost):closeSuiWindowType(window)
	local serial=S.screenplayName..":serial"
	local ticket=readData(serial)+1
	writeData(serial,ticket)
	writeData(session(p),ticket)
	local box=SuiListBox.new(S.screenplayName,"inspect")
	box.setWindowType(window)
	box.setTargetNetworkId(SceneObject(o):getObjectID())
	box.setForceCloseDistance(R.posts[k] and 4 or 7)
	box.setStoredData("owner",tostring(SceneObject(p):getObjectID()))
	box.setStoredData("ticket",tostring(ticket))
	box.setStoredData("site",k)
	box.setStoredData("page",id)
	box.setStoredData("revision",f.revision or "0")
	box.setProperty("","Size","570,475")
	box.setTitle("Tomb of Naga Sadow - "..(R.posts[k] and R.posts[k].label or k=="bray" and "Bray Terex" or "Sadow reader"))
	box.setPrompt(text)
	for _,row in ipairs(rows) do box.add(row[1],row[2]) end
	local sent=box.sendTo(p)
	if not sent or sent==0 then
		deleteData(session(p))
	elseif from then
		-- Failed windows must not use up a private line.
		writeScreenPlayData(p,S.screenplayName,"skyLine",id)
		writeScreenPlayData(p,S.screenplayName,"revision",f.revision)
	end
end

function S:open(p,o)
	local k=R.identify(p,o)
	if k then show(p,o,k,"site") end
end

function S:inspect(p,sui,event,row)
	if not p or not sui or not SceneObject(p):isPlayerCreature() then return end
	local raw=LuaSuiBoxPage(sui):getSuiPageData()
	if not raw then return end
	local data=LuaSuiPageData(raw)
	if data:getStoredData("owner")~=tostring(SceneObject(p):getObjectID()) then return end
	local ticket=readData(session(p))
	if ticket==0 or data:getStoredData("ticket")~=tostring(ticket) then return end
	deleteData(session(p))
	row=tonumber(row)
	if tonumber(event)~=0 or not row or row<0 or row>15 or row~=math.floor(row) then return end
	local o=getSceneObject(data:getTargetNetworkId())
	local k=R.identify(p,o)
	if not k or k~=data:getStoredData("site") then return end
	local f=evidence(p)
	if data:getStoredData("revision")~=(f.revision or "0") then return end
	local id=data:getStoredData("page")
	if not id then return end
	local _,rows=C.page(k,id,f)
	local pick=rows and rows[row+1]
	if not pick or pick[2]~=data:getStoredData(tostring(math.floor(row))) then return end
	if pick[3]=="skyLine" then
		show(p,o,k,pick[2],id)
		return
	end
	if pick[3] and not record(p,k,id,f,pick[3],pick[4]) then return end
	show(p,o,k,pick[2])
end

MorabandSadowMenu={}
function MorabandSadowMenu:fillObjectMenuResponse(o,menu,p)
	local k=R.identify(p,o)
	if R.posts[k] and R.posts[k].path then LuaObjectMenuResponse(menu):addRadialMenuItem(20,3,"Examine - "..R.posts[k].label) end
end

function MorabandSadowMenu:handleObjectMenuSelect(o,p,option)
	if option==20 then
		local k=R.identify(p,o)
		if R.posts[k] and R.posts[k].path then show(p,o,k,"site") end
	end
	return 0
end

MorabandSadowHandler=conv_handler:new{}
function MorabandSadowHandler:runScreenHandlers(t,p,o,selected,screen)
	if not screen then return screen end
	local function reject() return LuaConversationTemplate(t):getScreen("gone") end
	local k=R.identify(p,o)
	if k~="vessa" and k~="pip" then return reject() end
	local id=LuaConversationScreen(screen):getScreenID()
	if id=="hello" then
		local f=evidence(p)
		local copy=LuaConversationScreen(screen):cloneScreen()
		local c=LuaConversationScreen(copy)
		c:setCustomDialogText(C.hello(k,f))
		local label=f.showing and "Open my travelling exhibit." or D.trail(f) and "Open the investigation folio." or
			f.burial and "May I see the filed survey?" or f.copies and "Open my survey folio." or "A Tomb Without a Body - let me see those copies."
		if E.eligible(f) and not f.left then label=f.viewing and "An Empty Sky - open my folio." or "Open the exhibit and Vessa's last request." end
		c:addOption(label,k)
		c:addOption("Another time.","later")
		return copy
	end
	local session=CreatureObject(p):getConversationSession()
	local last=session and LuaConversationSession(session):getLastConversationScreen()
	if not last or LuaConversationScreen(last):getScreenID()~="hello"
		or LuaConversationScreen(last):getOptionLink(selected)~=id then return reject() end
	if id=="later" then return screen end
	if id~=k then return reject() end
	show(p,o,k,"site")
	return screen
end
