local Journal=require("managers.quest.journal")
local R=require("screenplays.moraband.watcher_sites")
local Survey=require("screenplays.moraband.watcher_survey")
MorabandWatchers=ScreenPlay:new {screenplayName="MorabandWatchers"}
local S=MorabandWatchers
S.start,S.checkStations=R.start,R.checkStations
registerScreenPlay(S.screenplayName,true)

local window=15300
local marker=Journal.key("mora_watch_west")
-- Observations can precede the commission. Only the deductions advance the main story.
local jobs={
	{"west",{"camp","crew","west"},"signed"},
	{"south",{"cuts","course","first"},"westDone"},
	{"east",{"east","paired","stand"},"first"},
	{"city",{"trays","transfer","doors"},"stand"},
	{"march",{"lift","hands","received","workshop","filed"},"march"},
	{"pin",{"slip","sleeve","call","corrected"},"pin"}
}
local rewards={first="The Second Watcher",stand="The Third Watcher",corrected="A Pin Short",filed="The Last Procession"}

local function evidence(p)
	local f=setmetatable({}, {__index=function(t,key)
		local v=readScreenPlayData(p,S.screenplayName,key)
		if v and v~="" then t[key]=v return v end
	end})
	f.westDone=f.signed and f.crew and f.west
	f.trays=f.door and f.fracture
	return f
end

local function sync(p,f)
	for _,job in ipairs(jobs) do
		local key,tasks=Journal.key("mora_watch_"..job[1]),job[2]
		if f[job[3]] and not Journal.done(p,key) and (Journal.active(p,key) or Journal.begin(p,key,true)) then
			local ready=true
			for i,flag in ipairs(tasks) do
				-- Both kit observations are available together once the slip has been read.
				if not ready and not (job[1]=="pin" and i==3 and f.slip) then break end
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

function S:playerLoggedIn(p)
	if p and isZoneEnabled("moraband") and CreatureObject(p):getPlayerObject() then sync(p,evidence(p)) end
end

local function point(p,k)
	local d=R.routes[k]
	if not d then return end
	local h=getWorldFloor(d.x,d.y,"moraband")
	local label=d.label.." at "..d.x..", "..d.y
	if h and h~=0 and Journal.waypoint(p,marker,"moraband",d.x,h,d.y,d.label,"The Three Watchers") then
		CreatureObject(p):sendSystemMessage("Marked "..label..".")
	else
		CreatureObject(p):sendSystemMessage("Use map coordinates for "..label..".")
	end
end

function S:markBex(p) point(p,"bex") end

local function record(p,f,flag,value)
	if flag=="marks" then
		if not f.shelter or (value~="height" and value~="unknown") or f.marks==value then return false end
	elseif flag=="workshop" then
		if not f.received or f.filed or (value~="doorway" and value~="carrier") or f.workshop==value then return false end
	elseif flag=="filed" then
		if not f.received or not f.workshop or f.filed or value~=f.workshop then return false end
	elseif f[flag] then return false end
	writeScreenPlayData(p,S.screenplayName,flag,value or "1")
	writeScreenPlayData(p,S.screenplayName,"revision",tostring((tonumber(f.revision) or 0)+1))
	local updated=evidence(p)
	if rewards[flag] and not f["paid_"..flag] then
		writeScreenPlayData(p,S.screenplayName,"paid_"..flag,"1")
		local amount=flag=="filed" and 750 or 250
		CreatureObject(p):addBankCredits(amount,true)
		CreatureObject(p):sendSystemMessage(rewards[flag].." - "..amount.." credits deposited.")
	end
	if flag=="signed" or flag=="pin" or flag=="stand" or flag=="corrected" or flag=="doors"
		or flag=="march" or flag=="lift" or flag=="hands" or flag=="filed"
		or (updated.stand and not updated.doors and (flag=="shelter" or flag=="apron")) then
		local nextSite=Survey.nextSite(updated)
		if nextSite then point(p,nextSite)
		elseif not (updated.signed and not updated.doors or updated.pin and not updated.corrected
			or updated.march and not updated.filed) then
			Journal.clearWaypoint(p,marker)
		end
	end
	if updated.signed or updated.pin then sync(p,updated) end
	return true
end

local function show(p,o,k,id)
	local f=evidence(p)
	local text,rows=Survey.page(p,k,id,f)
	if not text then return end
	PlayerObject(CreatureObject(p):getPlayerObject()):closeSuiWindowType(window)
	local box=SuiListBox.new(S.screenplayName,"inspect")
	box.setWindowType(window)
	box.setTargetNetworkId(SceneObject(o):getObjectID())
	box.setForceCloseDistance(7)
	box.setStoredData("owner",tostring(SceneObject(p):getObjectID()))
	box.setStoredData("site",k)
	box.setStoredData("page",id)
	box.setStoredData("revision",f.revision or "0")
	box.setProperty("","Size","570,475")
	box.setTitle("The Three Watchers - "..(R.contacts[k] or R.stations[k].label))
	box.setPrompt(text)
	for _,r in ipairs(rows) do box.add(r[1],r[2]) end
	box.sendTo(p)
end

function S:open(p,o)
	local k=R.identify(p,o)
	if not k then return end
	if k=="w" then record(p,evidence(p),"camp") end
	show(p,o,k,"site")
end

MorabandWatchersMenu={}
function MorabandWatchersMenu:fillObjectMenuResponse(o,menu,p)
	local k=R.identify(p,o)
	if R.stations[k] then LuaObjectMenuResponse(menu):addRadialMenuItem(20,3,"Examine - "..R.stations[k].label) end
end

function MorabandWatchersMenu:handleObjectMenuSelect(o,p,option)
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
	local _,rows=Survey.page(p,k,data:getStoredData("page"),f)
	local choice=rows and rows[row+1]
	if not choice or choice[2]~=data:getStoredData(tostring(math.floor(row))) then return end
	local id,flag,way=choice[2],choice[3],choice[4]
	if flag and not record(p,f,flag,choice[5]) then return end
	if way then point(p,way) end
	if id~="close" then show(p,o,k,id) end
end
