local Journal=require("managers.quest.journal")
local R=require("screenplays.moraband.house_room")
local Story=require("screenplays.moraband.house_story")
MorabandHouse=ScreenPlay:new{screenplayName="MorabandHouse"}
local S=MorabandHouse
S.start,S.checkHouse=R.start,R.checkHouse
registerScreenPlay(S.screenplayName,true)

local window=15310
local marker=Journal.key("mora_house_transfer")
local jobs={
	{"transfer",{"interview","roll","heard"},"signed"},
	{"table",{"pitcher","guestBowl","setting"},"heard"},
	{"instructions",{"order","hands","authority"},"setting"},
	{"guest",{"name","proof","asked"},"authority"},
	{"return",{"reply","threshold","returned"},"asked"}
}

local function evidence(p)
	return setmetatable({}, {__index=function(t,k)
		local value=readScreenPlayData(p,S.screenplayName,k)
		if value and value~="" then t[k]=value return value end
	end})
end

local function sync(p,f)
	for _,job in ipairs(jobs) do
		local key,tasks=Journal.key("mora_house_"..job[1]),job[2]
		if f[job[3]] and not Journal.done(p,key) and (Journal.active(p,key) or Journal.begin(p,key,true)) then
			local ready=true
			for i,flag in ipairs(tasks) do
				if not ready then break end
				if f[flag] then
					if not Journal.taskDone(p,key,i-1) then Journal.task(p,key,i-1,"complete",false) end
				else
					ready=false
					if not Journal.taskActive(p,key,i-1) then Journal.task(p,key,i-1,"active",true) end
				end
			end
			if ready then
				Journal.complete(p,key,true)
				if MorabandAwards then MorabandAwards:notice(p,key) end
			end
		end
	end
end

local function admit(p)
	if not R.admit(p) then
		CreatureObject(p):sendSystemMessage("House access is unavailable. Reopen the Ministry set at -1108, -500 when the building is ready.")
	end
end

function S:playerLoggedIn(p)
	if not p or not isZoneEnabled("moraband") or not CreatureObject(p):getPlayerObject() then return end
	local f=evidence(p)
	if f.signed then
		if SceneObject(p):getZoneName()=="moraband" then admit(p) end
		sync(p,f)
	end
end

local function point(p,k)
	local x,y,label=-1108,-500,"Sith house - Ministry field set"
	if k=="reltha" then x,y,label=-1737,-669,"Reltha Aiden - Archaeological Outpost" end
	local h=getWorldFloor(x,y,"moraband")
	if not h or h==0 or not Journal.waypoint(p,marker,"moraband",x,h,y,label,"The House of Silence") then
		CreatureObject(p):sendSystemMessage(label.." at "..x..", "..y..".")
	end
end

local function record(p,f,flag,value)
	if f[flag] then return false end
	if flag=="reply" and value~="release" and value~="promise" and value~="quiet" then return false end
	writeScreenPlayData(p,S.screenplayName,flag,value or "1")
	writeScreenPlayData(p,S.screenplayName,"revision",tostring((tonumber(f.revision) or 0)+1))
	if flag=="signed" then
		admit(p)
		point(p,"field")
	elseif flag=="returned" then
		Journal.clearWaypoint(p,marker)
		if not f.paid then
			writeScreenPlayData(p,S.screenplayName,"paid","1")
			CreatureObject(p):addBankCredits(500,true)
			CreatureObject(p):sendSystemMessage("A field fee of 500 credits has been deposited for returning Den's effects.")
		end
	end
	sync(p,evidence(p))
	return true
end

local function page(p,k,id,f)
	local rows={}
	local function add(label,dest,flag,way,value)
		rows[#rows+1]={label,dest,flag,way,value}
	end
	local text=Story.page(p,k,id,f,add)
	if text then return text,rows end
end

local function show(p,o,k,id)
	local f=evidence(p)
	local text,rows=page(p,k,id,f)
	if not text then return end
	PlayerObject(CreatureObject(p):getPlayerObject()):closeSuiWindowType(window)
	local box=SuiListBox.new(S.screenplayName,"inspect")
	box.setWindowType(window)
	box.setTargetNetworkId(SceneObject(o):getObjectID())
	box.setForceCloseDistance(R.props[k] and R.props[k].h and 2.8 or 6)
	box.setStoredData("owner",tostring(SceneObject(p):getObjectID()))
	box.setStoredData("site",k)
	box.setStoredData("page",id)
	box.setStoredData("revision",f.revision or "0")
	box.setProperty("","Size","570,475")
	box.setTitle("The House of Silence - "..(k=="reltha" and "Reltha Aiden" or R.props[k].label))
	box.setPrompt(text)
	for _,r in ipairs(rows) do box.add(r[1],r[2]) end
	box.sendTo(p)
end

function S:open(p,o)
	local k=R.identify(p,o)
	if not k then return end
	if (k=="field" or k=="reltha") and evidence(p).signed then admit(p) end
	show(p,o,k,"site")
end

MorabandHouseMenu={}
function MorabandHouseMenu:fillObjectMenuResponse(o,menu,p)
	local k=R.identify(p,o)
	if R.props[k] then LuaObjectMenuResponse(menu):addRadialMenuItem(20,3,"Examine - "..R.props[k].label) end
end

function MorabandHouseMenu:handleObjectMenuSelect(o,p,option)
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
	local k=R.identify(p,o)
	if not k or k~=data:getStoredData("site") then return end
	local f=evidence(p)
	if data:getStoredData("revision")~=(f.revision or "0") then return end
	local _,rows=page(p,k,data:getStoredData("page"),f)
	local choice=rows and rows[row+1]
	if not choice or choice[2]~=data:getStoredData(tostring(math.floor(row))) then return end
	local id,flag,way=choice[2],choice[3],choice[4]
	if flag and not record(p,f,flag,choice[5]) then return end
	if way then point(p,way) end
	if id~="close" then show(p,o,k,id) end
end
