-- What Sleeps Below. Progress and the rescue method belong to the character.
local Journal=require("managers.quest.journal")
local R=require("screenplays.moraband.shyrack_sites")
local Case=require("screenplays.moraband.shyrack_rescue")
local Final=require("screenplays.moraband.shyrack_specimen")
local Circuit=require("screenplays.moraband.shyrack_circuit")
MorabandCave=ScreenPlay:new {screenplayName="MorabandCave"}
local S=MorabandCave
S.start,S.checkSites=R.start,R.checkSites
registerScreenPlay(S.screenplayName,true)

local jobs={
	{"roost",{"wire","dust","contact"}},
	{"predator",{"track","level","reached","rescued"}},
	{"feeding",{"mask","boots","six","slide"},"survey"},
	{"history",{"runners","handler","seal","nursery","drawing"}},
	{"specimen",{"reviewed","order","fieldwork","transmitted","filed"},"specimen"}
}
local circuit={"circuit",{"hammer","splices","bearings","hammerReturned"}}
local window=15299
local marker=Journal.key("mora_cave_roost")
local function evidence(p)
	local f=setmetatable({}, {__index=function(t,k)
		local v=readScreenPlayData(p,S.screenplayName,k)
		if v and v~="" then t[k]=v return v end
	end})
	if f.circuit then
		f.splices=f.redUpper and f.redLower
		f.bearings=f.outBearing and f.homeBearing
	end
	if f.specimen then
		f.fieldwork=(f.order=="hunt" and f.defeat and f.identified) or (f.order=="protect" and f.withdrawn)
	end
	f.oldRoost=readScreenPlayData(p,"MorabandMinistry","roost")=="3"
	return f
end

-- The three survey tasks are concurrent. The five-story arc remains sequential.
local function syncCircuit(p,f)
	local key,tasks=Journal.key("mora_cave_"..circuit[1]),circuit[2]
	if Journal.done(p,key) or not (Journal.active(p,key) or Journal.begin(p,key,true)) then return end
	local ready=true
	for i,flag in ipairs(tasks) do
		if i==#tasks and not ready then return end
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

local function sync(p,f)
	if f.circuit then syncCircuit(p,f) end
	if not f.started then return end
	for _,job in ipairs(jobs) do
		if job[3] and not f[job[3]] then return end
		local key,tasks=Journal.key("mora_cave_"..job[1]),job[2]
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

-- Core3 sends KILLEDCREATURE to the winning player or each member of their group.
-- Keep only this order's observer and restore it from the saved order after login.
local function watch(p,f)
	local key="notifySix"
	local watching=hasObserver(KILLEDCREATURE,S.screenplayName,key,p)
	if f.order=="hunt" and not f.defeat and not f.filed then
		if not watching then createObserver(KILLEDCREATURE,S.screenplayName,key,p) end
	elseif watching then
		dropObserver(KILLEDCREATURE,S.screenplayName,key,p)
	end
end

function S:notifySix(p,target)
	if not R.credited(p,target) then return 0 end
	local f=evidence(p)
	if not f.drawing or not f.specimen or not f.reviewed or f.order~="hunt" or f.defeat or f.filed then return 1 end
	writeScreenPlayData(p,self.screenplayName,"defeat","1")
	sync(p,evidence(p))
	local nextStep=f.identified and "Report the pair at Nara's bundle." or "Confirm the track at the den threshold before you leave."
	CreatureObject(p):sendSystemMessage("Six fell to your party. Your hunt order is binding. "..nextStep)
	return 1
end

function S:playerLoggedIn(p)
	if not p or not isZoneEnabled("moraband") or not CreatureObject(p):getPlayerObject() then return end
	local f=evidence(p)
	if f.started or f.circuit then
		sync(p,f)
		if f.order=="hunt" and not f.defeat then watch(p,f) end
	end
end

local function mark(p)
	local r=R.sites.radio
	local h=getWorldFloor(r.x,r.y,"moraband")
	if not h or h==0 or not Journal.waypoint(p,marker,"moraband",r.x,h,r.y,"Shyrack Cave - field station","What Sleeps Below") then
		CreatureObject(p):sendSystemMessage("Shyrack Cave field set at 449, -228 on Moraband.")
	end
end

local function record(p,f,flag,value)
	if flag=="order" then
		if not f.reviewed or f.order==value or f.defeat or f.withdrawn then return false end
	elseif flag=="runners" then
		if f.conclusion or f.drawing or f.runners==value then return false end
	elseif f[flag] then return false end
	writeScreenPlayData(p,S.screenplayName,flag,value)
	if flag=="started" or flag=="survey" or flag=="specimen" or flag=="circuit" then mark(p)
	elseif flag=="hammerReturned" then
		if not f.circuitPaid then
			writeScreenPlayData(p,S.screenplayName,"circuitPaid","1")
			CreatureObject(p):addBankCredits(250,true)
			CreatureObject(p):sendSystemMessage("The Long Way Round - Taelan Delar deposited 250 credits for the corrected route.")
		end
	elseif flag=="order" then watch(p,evidence(p))
	elseif flag=="filed" then
		if not f.specimenPaid then
			writeScreenPlayData(p,S.screenplayName,"specimenPaid","1")
			CreatureObject(p):addBankCredits(750,true)
			CreatureObject(p):sendSystemMessage("The Last Specimen - the Ministry deposited 750 credits for your field report.")
		end
	elseif flag=="rescued" then
		if not f.paid then
			writeScreenPlayData(p,S.screenplayName,"paid","1")
			CreatureObject(p):addBankCredits(250,true)
			CreatureObject(p):sendSystemMessage("Nara Peth is safe. The Expedition Orderly has deposited 250 credits.")
		end
	elseif flag=="drawing" then
		if not f.historyPaid then
			writeScreenPlayData(p,S.screenplayName,"historyPaid","1")
			CreatureObject(p):addBankCredits(250,true)
			CreatureObject(p):sendSystemMessage("An Unnatural History - Lysa Dren deposited 250 credits for the annotated drawing.")
		end
	end
	local updated=evidence(p)
	if flag=="hammerReturned" or flag=="filed" or flag=="rescued" or flag=="drawing" then
		local pending=(updated.started and not updated.rescued) or (updated.survey and not updated.drawing)
			or (updated.specimen and not updated.filed) or (updated.circuit and not updated.hammerReturned)
		if not pending then Journal.clearWaypoint(p,marker) end
	end
	sync(p,updated)
	return true
end

MorabandCaveHandler=conv_handler:new {}
function MorabandCaveHandler:runScreenHandlers(t,p,o,selected,screen)
	if not screen then return end
	local k=R.identify(p,o)
	if k=="lysa" or k=="bren" then S:open(p,o) end
	return screen
end

local contacts={orderly="Expedition Orderly",taelan="Taelan Delar"}
-- Rebuild the available choices at selection time. The client supplies only the row number.
local function page(p,key,id,f)
	local rows={}
	local function add(label,dest,flag,value)
		rows[#rows+1]={label,dest,flag,value or "1"}
	end
	local text=Circuit.page(key,id,f,add) or Final.page(p,key,id,f,add) or Case.page(p,key,id,f,add)
	if not text then return end
	Circuit.links(key,id,f,add)
	if id~="site" then add("Continue here.","site") end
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
	box.setForceCloseDistance(SceneObject(o):getParentID()==0 and 7 or 5)
	box.setStoredData("owner",tostring(SceneObject(p):getObjectID()))
	box.setStoredData("site",key)
	box.setStoredData("page",id)
	if f.specimen then box.setStoredData("order",f.order or "open") end
	if id=="model" then box.setStoredData("model",f.runners or "none") end
	box.setProperty("","Size","570,475")
	box.setTitle("Shyrack Cave - "..(contacts[key] or R.sites[key].label))
	box.setPrompt(text)
	for _,row in ipairs(rows) do box.add(row[1],row[2]) end
	box.sendTo(p)
end

function S:open(p,o)
	local key=R.identify(p,o)
	if key then show(p,o,key,"site") end
end

MorabandCaveMenu={}
function MorabandCaveMenu:fillObjectMenuResponse(o,menu,p)
	local key=R.identify(p,o)
	if R.sites[key] and R.sites[key].path then LuaObjectMenuResponse(menu):addRadialMenuItem(20,3,"Examine - "..R.sites[key].label) end
end

function MorabandCaveMenu:handleObjectMenuSelect(o,p,option)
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
	local current=data:getStoredData("page")
	if f.specimen and data:getStoredData("order")~=(f.order or "open") then return end
	if current=="model" and data:getStoredData("model")~=(f.runners or "none") then return end
	local _,options=page(p,key,current,f)
	local choice=options and options[row+1]
	if not choice or choice[2]~=data:getStoredData(tostring(math.floor(row))) then return end
	local id,flag,value=choice[2],choice[3],choice[4]
	if flag and not record(p,f,flag,value) then return end
	if id=="mark" or id=="circuitMarker" then mark(p) end
	if id~="close" then show(p,o,key,id) end
end
