local Journal=require("managers.quest.journal")
local R=require("screenplays.moraband.pall_rooms")
local C=require("screenplays.moraband.pall_strangers")
local D=require("screenplays.moraband.pall_studies")
local F=require("screenplays.moraband.pall_floor")
MorabandPall=ScreenPlay:new{screenplayName="MorabandPall"}
local S=MorabandPall
S.start,S.shift,S.banter=R.start,R.shift,R.banter
registerScreenPlay(S.screenplayName,true)

local window=15327
local marker=Journal.key("mora_pall_strangers")
local jobs={
	{"strangers",{"sill","drain","flow","street"},"caseTaken"},
	{"tongue",{"dedication","workOrder","transfer","translation"},"street"},
	{"swords",{"mounts","blank","shoe","reuse"},"street"},
	{"first",{"facing","join","layers","title"},"bothStudies"},
	{"home",{"model","fit","mill","kiln","display"},"title"},
	{"things",{"company","spring","crossing","handover"},"display"},
	{"floor",{"feeds","pulse","mounted"},"faultCall"}
}
local parallel={strangers={1,2},tongue={1,2},swords={1,3},home={3,4}}

local function evidence(p)
	local f=setmetatable({}, {__index=function(t,k)
		local v=readScreenPlayData(p,S.screenplayName,k)
		if v and v~="" then t[k]=v return v end
	end})
	f.recording=readScreenPlayData(p,"MorabandMinistry","pall")=="1"
	f.graduate=readScreenPlayData(p,"MorabandAcademy","filed")=="1"
	f.caseTaken=f.caseTaken=="1"
	for key in pairs(C.images) do
		local src=f["photo"..key]
		f["photo"..key]=(src=="field" or src=="survey") and src or false
		f["here"..key]=f["here"..key]=="1"
	end
	-- Derive the rows from the actual copies. Earlier fieldwork can be used on acceptance.
	f.sill=f.caseTaken and f.photoB
	f.drain=f.caseTaken and f.photoC
	f.flow=f.sill and f.drain and f.flow=="cross"
	f.street=f.flow and f.street=="1"
	D.read(f)
	F.read(f)
	return f
end

local function sync(p,f,action)
	for _,job in ipairs(jobs) do
		local key=Journal.key("mora_pall_"..job[1])
		-- Let the folding model scene end without an alert for the next watch.
		local notify=not (job[1]=="things" and action=="display")
		if f[job[3]] and not Journal.done(p,key) and (Journal.active(p,key) or Journal.begin(p,key,notify)) then
			local ready=true
			local group=parallel[job[1]]
			for i,flag in ipairs(job[2]) do
				-- Each parallel group opens only after all preceding rows.
				if not ready and not (group and i>group[1] and i<=group[2]) then break end
				if f[flag] then
					if not Journal.taskDone(p,key,i-1) and not Journal.task(p,key,i-1,"complete",false) then
						ready=false
						break
					end
				else
					ready=false
					if not Journal.taskActive(p,key,i-1) then Journal.task(p,key,i-1,"active",true) end
				end
			end
			if ready then
				Journal.complete(p,key,true)
			end
		end
	end
end

local function save(p,flag,value)
	writeScreenPlayData(p,S.screenplayName,flag,value or "1")
end

-- Each receipt holds the amount already paid. Early expeditions recorded "1"
-- instead. Upgrade those only when the associated finding still validates.
local fees={
	{"street","paidStreet",150,5000,"Strangers in a Strange Land - Dessa filed your section."},
	{"translation","paidTongue",150,7500,"The Conqueror's Tongue - Ilin filed both readings."},
	{"reuse","paidSwords",150,7500,"Swords into Ploughshares - Pat amended the claim."},
	{"title","paidFirst",150,10000,"The First of His Name - Ilin sent your entry to print."},
	{"display","paidHome",200,10000,"A Long Way from Home - Dessa has set out both walks."},
	{"handover","paidThings",300,10000,"The Things We Leave Behind - Omor and Dessa have the next watch."},
	{"handover","expeditionBonus",0,25000,"Tomb of Ajunta Pall - expedition completion bonus."},
	{"mounted","paidFloor",0,10000,"Something Beneath the Floor - bridge team recalled."}
}
local function settle(p,f)
	for _,entry in ipairs(fees) do
		local flag,receipt,legacy,amount,message=entry[1],entry[2],entry[3],entry[4],entry[5]
		local paid=f[receipt]
		if f[flag] and (not paid or (legacy>0 and paid=="1")) then
			local due=amount-(paid and legacy or 0)
			save(p,receipt,tostring(amount))
			CreatureObject(p):addBankCredits(due,true)
			CreatureObject(p):sendSystemMessage(message.." "..due.." credits deposited.")
			if receipt=="expeditionBonus" then
				CreatureObject(p):sendSystemMessage("CT-212 at the Archaeological Outpost (-1715, -656) has your title, The Two Houses and The Third Step. Ask for field pay and keepsakes.")
			elseif receipt=="paidFloor" then
				CreatureObject(p):sendSystemMessage("Collect Pat's Quiet Winder from CT-212 at the Archaeological Outpost (-1715, -656).")
			end
		end
	end
end

function S:floorComplete(p)
	return evidence(p).mounted
end

function S:completed(p)
	return evidence(p).handover
end

-- Only the two published choices are available to Ista's field survey.
function S:streetModel(p)
	local f=evidence(p)
	if f.display then return f.display,f.title end
end

function S:recoverPay(p)
	settle(p,evidence(p))
end

local function guide(p,f,action)
	if not F.pending(f) and (f.handover or (action=="cSend" and not f.caseTaken)) then
		if f.guide=="desk" or f.guide=="gate" then
			Journal.clearWaypoint(p,marker)
			save(p,"guide","")
		end
		return
	end
	if f.guide~="desk" and f.guide~="gate" then return end
	local home=f.guide=="desk"
	local x,y=home and -1740 or -1153,home and -669 or -1019
	local h=getWorldFloor(x,y,"moraband")
	local name=home and "Omor Rikan - Archaeological Outpost" or "Ajunta Pall - entrance"
	local desc=home and "Use the survey copy with Omor." or "Danger! Level 230 creatures. The foyer is straight ahead."
	if not h or h==0 or not Journal.waypoint(p,marker,"moraband",x,h,y,name,desc) then
		CreatureObject(p):sendSystemMessage(name.." at "..x..", "..y..". "..desc)
	end
end

local function record(p,k,id,f,action,value)
	if action=="guide" then
		if (f.handover and not F.pending(f)) or (value~="gate" and value~="desk" and value~="off") then return false end
		if value=="off" then Journal.clearWaypoint(p,marker) end
		save(p,"guide",value)
	elseif action:match("^c%u") then
		if not F.apply(k,id,f,action,value,function(field,v) save(p,field,v) end,C.desk(k)) then return false end
		-- A stale signature cannot become a new approval by fixing a missing reading.
		if f.staleMount and action~="cSend" then save(p,"mounted","") end
	elseif action=="photo" then
		if not C.images[value] then return false end
		local live=R.field(k)
		if live then
			if k~=value then return false end
			save(p,"here"..value)
		elseif not C.desk(k) or not f.caseTaken or id~="wide"..value then return false
		elseif value~="B" and value~="C" and not D.studyFor(value,f) then return false end
		if not f["photo"..value] then save(p,"photo"..value,live and "field" or "survey") end
	elseif not C.desk(k) then return false
	elseif action=="caseTaken" then
		if f.caseTaken or id~="contract" then return false end
		save(p,"caseTaken")
	elseif action=="flow" then
		if not f.sill or not f.drain or f.flow or value~="cross" then return false end
		save(p,"flow",value)
	elseif action=="street" then
		if not f.flow or f.street or id~="confirm" then return false end
		save(p,"street")
	elseif action=="lead" then
		if not f.street or (value~="people" and value~="metal") then return false end
		save(p,"lead",value)
	elseif action=="overlap" then
		if not f.hereD or not f.hereF then return false end
		save(p,"overlap")
	elseif action=="framing" then
		if not f.hereJ or (value~="share" and value~="keep") then return false end
		save(p,"framing",value)
	else
		if not D.apply(id,f,action,value,function(field,v) save(p,field,v) end) then return false end
	end
	save(p,"revision",tostring((tonumber(f.revision) or 0)+1))
	local updated=evidence(p)
	settle(p,updated)
	sync(p,updated,action)
	if action=="guide" or action=="street" or action=="translation" or action=="reuse" or action=="title" or action=="handover" or action=="cSend" then guide(p,updated,action) end
	return true
end

local function session(p)
	return S.screenplayName..":window:"..tostring(SceneObject(p):getObjectID())
end

function S:playerLoggedIn(p)
	if not p or not isZoneEnabled("moraband") or not SceneObject(p):isPlayerCreature() or not CreatureObject(p):getPlayerObject() then return end
	deleteData(session(p))
	local f=evidence(p)
	settle(p,f)
	guide(p,f)
	sync(p,f)
end

local function show(p,o,k,id)
	if not R.field(k) and CreatureObject(p):isInCombat() then return end
	local f=evidence(p)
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
	box.setForceCloseDistance(R.posts[k] and (R.posts[k].cell==0 and 5 or 2.8) or 7)
	box.setStoredData("owner",tostring(SceneObject(p):getObjectID()))
	box.setStoredData("ticket",tostring(ticket))
	box.setStoredData("site",k)
	box.setStoredData("page",id)
	box.setStoredData("revision",f.revision or "0")
	box.setProperty("","Size","570,475")
	box.setTitle("Tomb of Ajunta Pall - "..(R.posts[k] and R.posts[k].label or k=="omor" and "Omor Rikan" or "Pall reader"))
	box.setPrompt(text)
	for _,row in ipairs(rows) do box.add(row[1],row[2]) end
	local sent=box.sendTo(p)
	if not sent or sent==0 then
		deleteData(session(p))
	end
end

function S:open(p,o)
	local k=R.identify(p,o)
	if not k then return end
	local f=evidence(p)
	settle(p,f)
	sync(p,f)
	if not R.field(k) and CreatureObject(p):isInCombat() then
		CreatureObject(p):sendSystemMessage("Leave combat before opening the Pall survey.")
		return
	end
	show(p,o,k,"site")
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
	if not id or (not R.field(k) and CreatureObject(p):isInCombat()) then return end
	local _,rows=C.page(k,id,f)
	local pick=rows and rows[row+1]
	if not pick or pick[2]~=data:getStoredData(tostring(math.floor(row))) or pick[2]=="exit" then return end
	if pick[3] and not record(p,k,id,f,pick[3],pick[4]) then return end
	show(p,o,k,pick[2])
end

MorabandPallMenu={}
function MorabandPallMenu:fillObjectMenuResponse(o,menu,p)
	local k=R.identify(p,o)
	if R.posts[k] and R.posts[k].path then LuaObjectMenuResponse(menu):addRadialMenuItem(20,3,"Examine - "..R.posts[k].label) end
end

function MorabandPallMenu:handleObjectMenuSelect(o,p,option)
	if option==20 then
		local k=R.identify(p,o)
		if R.posts[k] and R.posts[k].path then S:open(p,o) end
	end
	return 0
end

MorabandPallHandler=conv_handler:new{}
function MorabandPallHandler:runScreenHandlers(t,p,o,selected,screen)
	if not screen then return screen end
	local function reject() return LuaConversationTemplate(t):getScreen("gone") end
	local k=R.identify(p,o)
	if k~="dessa" and k~="pat" then return reject() end
	local id=LuaConversationScreen(screen):getScreenID()
	if id=="hello" then
		local f=evidence(p)
		local copy=LuaConversationScreen(screen):cloneScreen()
		local c=LuaConversationScreen(copy)
		c:setCustomDialogText(C.hello(k,f))
		local label=f.street and "Open the investigation folders." or f.caseTaken and "Resume my case." or "Strangers in a Strange Land - show me the model."
		if k=="pat" then
			if F.pending(f) then label="Resume the cable fault or open the survey."
			elseif f.mounted then label="Open the survey and the spare rig."
			else label="Something Beneath the Floor - open the survey channel." end
		end
		c:addOption(label,k)
		c:addOption("Another time.","leave")
		return copy
	end
	local session=CreatureObject(p):getConversationSession()
	local last=session and LuaConversationSession(session):getLastConversationScreen()
	if not last or LuaConversationScreen(last):getScreenID()~="hello"
		or LuaConversationScreen(last):getOptionLink(selected)~=id then return reject() end
	if id=="leave" then return screen end
	if id~=k then return reject() end
	S:open(p,o)
	return screen
end

