local Journal=require("managers.quest.journal")
local R=require("screenplays.moraband.ragnos_rooms")
local C=require("screenplays.moraband.ragnos_rise")
local D=require("screenplays.moraband.ragnos_studies")
local A=require("screenplays.moraband.ragnos_agreement")
MorabandRagnos=ScreenPlay:new{screenplayName="MorabandRagnos"}
local S=MorabandRagnos
S.start,S.shift,S.banter=R.start,R.shift,R.banter
registerScreenPlay(S.screenplayName,true)

local window=15325
local marker=Journal.key("mora_ragnos_rise")
local jobs={
	{"rise",{"line","horn","lamp","custody"},"caller"},
	{"family",{"hands","backs","kin","succession"},"custody"},
	{"seal",{"bridge","sample","corners","limit"},"custody"},
	{"pleasure",{"dismissal","muster","orders","inheritance"},"bothStudies"},
	{"leave",{"palm","voice","request","interval"},"inheritance"},
	{"relief",{"heard","terms","coverage","witnessed","relieved"},"interval"},
	{"trays",{"dispatch","landing","delivered"},"dispatch"}
}
local parallel={rise={2,3},family={1,2},leave={2,3}}

local function evidence(p)
	local f=setmetatable({}, {__index=function(t,k)
		-- Read the two validated findings, never a stored combined flag or a receipt.
		if k=="bothStudies" then return t.succession~=nil and t.limit~=nil end
		-- The outdoor encounter belongs to the Ministry. It is never consumed here.
		if k=="sawPetitioner" then
			return t.interval and readScreenPlayData(p,"MorabandMinistry","petitioner")=="1"
		end
		local v=readScreenPlayData(p,S.screenplayName,k)
		if (k=="custody" or k=="inheritance" or k=="interval" or k=="dispatch" or k=="landing"
			or k=="trayLeft" or k=="trayRight" or k=="delivered") and v~="1" then return end
		if k=="delivered" and not (t.dispatch and t.landing) then return end
		if k=="succession" and v~="routine" and v~="conceal" then return end
		if k=="limit" and v~="rear" and v~="before" then return end
		if v and v~="" then t[k]=v return v end
	end})
	if f.interval then A.attach(f) end
	return f
end

-- An amendment can move the current task backwards. Clear obsolete
-- completed bits too, including those restored by an interrupted journal.
local function reconcile(p,key,flags,f)
	local blocked=false
	for i,flag in ipairs(flags) do
		local n=i-1
		if blocked or not f[flag] then
			if Journal.taskDone(p,key,n) or (blocked and Journal.taskActive(p,key,n)) then
				Journal.task(p,key,n,"clear",false)
			end
			blocked=true
		end
	end
end

local function sync(p,f)
	for _,job in ipairs(jobs) do
		local key=Journal.key("mora_ragnos_"..job[1])
		if f[job[3]] and not Journal.done(p,key) and (Journal.active(p,key) or Journal.begin(p,key,true)) then
			if job[1]=="relief" then reconcile(p,key,job[2],f) end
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
				if MorabandAwards then MorabandAwards:notice(p,key) end
			end
		end
	end
end

local function point(p,job)
	local x,y=-1433,-1191
	local h=getWorldFloor(x,y,"moraband")
	local name=job and "Ragnos - "..job.title or "Tomb of Marka Ragnos"
	local ok=h and h~=0 and Journal.waypoint(p,marker,"moraband",x,h,y,name,"Enter between the crowned guardians. Tallis is in the foyer.")
	if not ok then CreatureObject(p):sendSystemMessage("Tomb of Marka Ragnos - enter near -1433, -1191. Watch for wildlife.") end
	writeScreenPlayData(p,S.screenplayName,"marked",ok and "1" or "")
end

local function guide(p,f,refresh)
	local job=D.guidance(f)
	if job then
		if f.marked~="off" and (refresh or f.tracked~=job.key or not f.marked) then point(p,job) end
		if f.tracked~=job.key then writeScreenPlayData(p,S.screenplayName,"tracked",job.key) end
	elseif f.caller and not f.custody then
		if f.marked~="off" and (refresh or f.tracked or not f.marked) then point(p) end
		if f.tracked then writeScreenPlayData(p,S.screenplayName,"tracked","") end
	elseif f.custody or (f.delivered and f.tracked=="trays") then
		if f.marked=="1" then
			Journal.clearWaypoint(p,marker)
			writeScreenPlayData(p,S.screenplayName,"marked","")
		end
		if f.tracked then writeScreenPlayData(p,S.screenplayName,"tracked","") end
	end
end

local function record(p,k,id,f,flag,value)
	local function save(key,v) writeScreenPlayData(p,S.screenplayName,key,v or "1") end
	if type(flag)=="table" then
		if not D.apply(p,id,f,flag,save,k) then return false end
	elseif not C.valid(k,id,f,flag,value) then return false
	elseif flag=="mark" then point(p,D.guidance(f))
	elseif flag=="unmark" then
		Journal.clearWaypoint(p,marker)
		save("marked","off")
	else save(flag,value) end
	if flag=="custody" and not f.paidRise then
		save("paidRise")
		CreatureObject(p):addBankCredits(150,true)
		CreatureObject(p):sendSystemMessage("All Rise - Bex filed your reading. Ministry fee of 150 credits deposited.")
	end
	save("revision",tostring((tonumber(f.revision) or 0)+1))
	local updated=evidence(p)
	sync(p,updated)
	local changedJob=type(flag)=="table" and (flag.job.key~="trays" or flag.field=="dispatch" or flag.field=="issue")
	if flag=="caller" or flag=="custody" or changedJob then
		guide(p,updated,type(flag)=="table" and flag.field=="tracked")
	end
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

local function releaseCopy(f)
	if not f.interval then return end
	local state=f.relieved and A.load(f,true) or f.sitting
	if state.leaf then return state.prefix..state.leaf end
end

local function show(p,o,k,id)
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
	box.setForceCloseDistance(R.posts[k] and 4 or 7)
	box.setStoredData("owner",tostring(SceneObject(p):getObjectID()))
	box.setStoredData("ticket",tostring(ticket))
	box.setStoredData("site",k)
	box.setStoredData("page",id)
	box.setStoredData("revision",f.revision or "0")
	if id=="aidConfirm" then box.setStoredData("release",releaseCopy(f) or "") end
	box.setProperty("","Size","570,475")
	box.setTitle("Tomb of Marka Ragnos - "..(R.posts[k] and R.posts[k].label or k=="bex" and "Bex Delata" or "Ragnos reader"))
	box.setPrompt(text)
	for _,row in ipairs(rows) do box.add(row[1],row[2]) end
	local sent=box.sendTo(p)
	if not sent or sent==0 then
		deleteData(session(p))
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
	if not id or (id=="aidConfirm" and data:getStoredData("release")~=releaseCopy(f)) then return end
	local _,rows=C.page(k,id,f)
	local pick=rows and rows[row+1]
	if not pick or pick[2]~=data:getStoredData(tostring(math.floor(row))) then return end
	if pick[3] and not record(p,k,id,f,pick[3],pick[4]) then return end
	show(p,o,k,pick[2])
end

MorabandRagnosMenu={}
function MorabandRagnosMenu:fillObjectMenuResponse(o,menu,p)
	local k=R.identify(p,o)
	if R.posts[k] and R.posts[k].path then LuaObjectMenuResponse(menu):addRadialMenuItem(20,3,"Examine - "..R.posts[k].label) end
end

function MorabandRagnosMenu:handleObjectMenuSelect(o,p,option)
	if option==20 then
		local k=R.identify(p,o)
		if R.posts[k] and R.posts[k].path then show(p,o,k,"site") end
	end
	return 0
end

MorabandRagnosHandler=conv_handler:new{}
function MorabandRagnosHandler:runScreenHandlers(t,p,o,selected,screen)
	if not screen then return screen end
	local function reject() return LuaConversationTemplate(t):getScreen("gone") end
	local k=R.identify(p,o)
	if k~="tallis" and k~="later" then return reject() end
	local id=LuaConversationScreen(screen):getScreenID()
	if id=="hello" then
		local f=evidence(p)
		local copy=LuaConversationScreen(screen):cloneScreen()
		local c=LuaConversationScreen(copy)
		c:setCustomDialogText(C.hello(k,f))
		local label=k=="later" and "After You - open the dispatch case and court records." or
			f.interval and not f.relieved and "Until Relieved - take the staff again." or
			f.inheritance and not f.interval and "Leave to Speak - open the admission list." or
			f.bothStudies and not f.inheritance and "Take the Marshal's part." or
			D.trail(f) and "Open my two investigations." or f.custody and "Show me the court records." or
			f.caller and "Open my calling copy." or "All Rise - tell me about the court."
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
	show(p,o,k,"site")
	return screen
end

