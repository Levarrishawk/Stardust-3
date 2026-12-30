-- The Last Class. Evidence is permanent per character. Journal rows follow the evidence.
local Journal=require("managers.quest.journal")
local R=require("screenplays.moraband.academy_rooms")
local Case=require("screenplays.moraband.academy_case")
MorabandAcademy=ScreenPlay:new {screenplayName="MorabandAcademy"}
local S=MorabandAcademy
S.start,S.checkRooms=R.start,R.checkRooms
registerScreenPlay(S.screenplayName,true)

local jobs={
	{"register",{"intake","buckle","roster"}},
	{"dormitory",{"bedding","effects","class"}},
	{"exam",{"firstWing","bothWings","quota"}},
	{"loyalty",{"ear","chain","watch","advice"}},
	{"favourite",{"grip","loss","punch","repairs"}},
	{"graduation",{"balance","order","stand","exit","folded","filed"}}
}
local window=15298
local marker=Journal.key("mora_acad_register")
local function put(p,k,v) writeScreenPlayData(p,S.screenplayName,k,v) end
local function evidence(p)
	local f=setmetatable({}, {__index=function(t,k)
		local v=readScreenPlayData(p,S.screenplayName,k)
		if v and v~="" then t[k]=v return v end
	end})
	f.firstWing=f.training or f.holding
	f.bothWings=f.training and f.holding
	f.matches=0
	for _,k in ipairs({"sen","tirra","oren","vassa"}) do
		if f[k] then f.matches=f.matches+1 end
	end
	f.effects=f.assisted or f.matches==4
	f.quiet=(f.mode or f.started)=="quiet"
	f.lesson=readScreenPlayData(p,"MorabandMinistry","lesson")=="3"
	f.village=readScreenPlayData(p,"MorabandDreshdae","filled")=="1"
	return f
end

local function sync(p,f)
	if not f.started then return end
	for _,job in ipairs(jobs) do
		local key,tasks=Journal.key("mora_acad_"..job[1]),job[2]
		local n=0
		while n<#tasks and f[tasks[n+1]] do n=n+1 end
		if not Journal.done(p,key) and (Journal.active(p,key) or Journal.begin(p,key,true)) then
			for i=0,n-1 do
				if not Journal.taskDone(p,key,i) then Journal.task(p,key,i,"complete",false) end
			end
			if n==#tasks then
				Journal.complete(p,key,true)
				if MorabandAwards then MorabandAwards:notice(p,key) end
			elseif not Journal.taskActive(p,key,n) then Journal.task(p,key,n,"active",true) end
		end
		if n<#tasks then return end
	end
end

function S:playerLoggedIn(p)
	if not p or not isZoneEnabled("moraband") or not CreatureObject(p):getPlayerObject() then return end
	local started=readScreenPlayData(p,self.screenplayName,"started")
	if started and started~="" then sync(p,evidence(p)) end
end

local function mark(p)
	local d=require("screenplays.moraband.outpost").posts.academy
	local h=d[6] or getWorldFloor(d[1],d[2],"moraband")
	if not h or h==0 or not Journal.waypoint(p,marker,"moraband",d[1],h,d[2],"Academy forecourt","The Last Class") then
		CreatureObject(p):sendSystemMessage("Academy forecourt reader at -1198, -1224 on Moraband.")
	end
end

local function record(p,f,flag,value)
	if flag~="mode" and f[flag] then return false end
	put(p,flag,value)
	if flag=="started" then mark(p)
	elseif flag=="filed" then
		Journal.clearWaypoint(p,marker)
		if not f.paid then
			put(p,"paid","1")
			CreatureObject(p):addBankCredits(1000,true)
			CreatureObject(p):sendSystemMessage("The Last Class - Omor Rikan deposited 1,000 credits for your study.")
		end
	end
	sync(p,evidence(p))
	return true
end

-- Rebuild the available choices at selection time. The client supplies only the row number.
local function page(p,key,id,f)
	local rows={}
	local function add(label,dest,flag,value)
		rows[#rows+1]={label,dest,flag,value or "1"}
	end
	local text=Case.page(p,key,id,f,add)
	if not text then return end
	if id~="site" then add("Return to this site.","site") end
	if f.started and id~="notes" then add("Field notebook and directions","notes") end
	if #rows==0 then add("Leave the site.","close") end
	return text,rows
end

local function show(p,o,key,id)
	local f=evidence(p)
	local text,rows=page(p,key,id,f)
	if not text then return end
	PlayerObject(CreatureObject(p):getPlayerObject()):closeSuiWindowType(window)
	local box=SuiListBox.new(S.screenplayName,"inspect")
	box.setWindowType(window)
	box.setTargetNetworkId(SceneObject(o):getObjectID())
	box.setForceCloseDistance(R.rooms[key] and 5 or 7)
	box.setStoredData("owner",tostring(SceneObject(p):getObjectID()))
	box.setStoredData("site",key)
	box.setStoredData("page",id)
	box.setProperty("","Size","570,475")
	box.setTitle("The Last Class - "..(R.rooms[key] and R.rooms[key].label or "Omor Rikan"))
	box.setPrompt(text)
	for _,row in ipairs(rows) do box.add(row[1],row[2]) end
	box.sendTo(p)
end

function S:open(p,o)
	local key=R.identify(p,o)
	if key then show(p,o,key,"site") end
end

MorabandAcademyMenu={}
function MorabandAcademyMenu:fillObjectMenuResponse(o,menu,p)
	local key=R.identify(p,o)
	if R.rooms[key] then LuaObjectMenuResponse(menu):addRadialMenuItem(20,3,"Examine - "..R.rooms[key].label) end
end

function MorabandAcademyMenu:handleObjectMenuSelect(o,p,option)
	if option==20 then S:open(p,o) end
	return 0
end

function S:inspect(p,sui,event,row)
	row=tonumber(row)
	if not p or not sui or tonumber(event)~=0 or not row or row<0 or row>15 or row~=math.floor(row) then return end
	local raw=LuaSuiBoxPage(sui):getSuiPageData()
	if not raw then return end
	local data=LuaSuiPageData(raw)
	if data:getStoredData("owner")~=tostring(SceneObject(p):getObjectID()) then return end
	local o=getSceneObject(data:getTargetNetworkId())
	local key=R.identify(p,o)
	if not key or key~=data:getStoredData("site") then return end
	local f=evidence(p)
	local _,options=page(p,key,data:getStoredData("page"),f)
	local choice=options and options[row+1]
	if not choice or choice[2]~=data:getStoredData(tostring(math.floor(row))) then return end
	local id,flag,value=choice[2],choice[3],choice[4]
	if flag and not record(p,f,flag,value) then return end
	if id=="mark" then mark(p) end
	if id~="close" then show(p,o,key,id) end
end
