local Journal=require("managers.quest.journal")
local R=require("screenplays.moraband.bane_rooms")
local C=require("screenplays.moraband.bane_case")
MorabandBane=ScreenPlay:new{screenplayName="MorabandBane"}
local S=MorabandBane
S.start,S.shift,S.banter=R.start,R.shift,R.banter
registerScreenPlay(S.screenplayName,true)

local window=15328
local marker=Journal.key("mora_bane_doors")
local jobs={
	{"doors",{"standing","kneeling","turn","route"},"caseTaken"},
	{"many",{"repairs","strip","bounds","caption"},"route"},
	{"cut",{"figures","frames","variants","instruction"},"route"},
	{"dust",{"caster","shelf","dispatch","inventory"},"bothStudies"},
	{"witness",{"rests","exposures","exchange","count","proof"},"inventory"}
}
local parallel={doors=true,many=true,cut=true}
local function evidence(p)
	local v=setmetatable({},{__index=function(t,k)
		local value=readScreenPlayData(p,S.screenplayName,k)
		if value and value~="" then t[k]=value return value end
	end})
	local f=C.read(v)
	f.roll=readScreenPlayData(p,"MorabandMinistry","roll")
	f.ending=readScreenPlayData(p,"MorabandMinistry","ending")
	return f
end

-- Reconcile all rows, including the count and proof withdrawn on a fresh trial.
local function sync(p,f,quiet)
	for _,job in ipairs(jobs) do
		local key=Journal.key("mora_bane_"..job[1])
		if f[job[3]] and not Journal.done(p,key) and (Journal.active(p,key) or Journal.begin(p,key,not quiet)) then
			local ready=true
			for i,flag in ipairs(job[2]) do
				local n=i-1
				local active=Journal.taskActive(p,key,n)
				local done=Journal.taskDone(p,key,n)
				local open=ready or (i==2 and parallel[job[1]])
				if open and f[flag] then
					if not done and not Journal.task(p,key,n,"complete",false) then ready=false end
				else
					ready=false
					if done or (active and not open) then
						Journal.task(p,key,n,"clear",false)
						active=false
					end
					if open and not active then Journal.task(p,key,n,"active",not quiet) end
				end
			end
			if ready then Journal.complete(p,key,not quiet) end
		end
	end
end

local function save(p,k,v)
	writeScreenPlayData(p,S.screenplayName,k,v)
end
local fees={
	{"route",7500,"The Second Door"},
	{"caption",10000,"The Last of the Many"},
	{"instruction",10000,"The Pilgrims' Cut"},
	{"inventory",10000,"Fresh Dust"},
	{"proof",12500,"The Only Witness"},
	{"proof",25000,"Tomb of Darth Bane - expedition bonus"}
}
local function settle(p,f)
	for i,fee in ipairs(fees) do
		local receipt="paid"..i
		local paid=readScreenPlayData(p,S.screenplayName,receipt)
		if f[fee[1]] and (not paid or paid=="") then
			save(p,receipt,tostring(fee[2]))
			CreatureObject(p):addBankCredits(fee[2],true)
			CreatureObject(p):sendSystemMessage(fee[3].." - "..fee[2].." credits deposited.")
			if i==6 then
				CreatureObject(p):sendSystemMessage("Collect Keeper of the Second Door and The Seventh Copy from CT-212 (-1715, -656).")
			end
		end
	end
end

function S:completed(p)
	return evidence(p).proof
end
function S:recoverPay(p)
	settle(p,evidence(p))
end
-- Intentionally excludes the visitor's private experience.
function S:catalogue(p)
	local f=evidence(p)
	if f.proof then return f.proof,f.caption,f.proof=="pass" end
end

local function guide(p,f)
	if f.guide~="desk" and f.guide~="gate" then return end
	if f.proof then
		Journal.clearWaypoint(p,marker)
		save(p,"guide","")
		return
	end
	local desk=f.guide=="desk"
	local d=require("screenplays.moraband.outpost").posts[desk and "reltha" or "bane"]
	local x,y=d[1],d[2]
	local h=d[6] or getWorldFloor(x,y,"moraband")
	local _,title=C.nextJob(f)
	local name=desk and "Reltha Aiden - Archaeological Outpost" or "Darth Bane - Valley reader"
	if not h or h==0 or not Journal.waypoint(p,marker,"moraband",x,h,y,name,title) then
		CreatureObject(p):sendSystemMessage(name.." at "..x..", "..y..". "..title)
	end
end

-- Only apply changes attached to a freshly rebuilt row on the server.
local function record(p,f,changes)
	for key,v in pairs(changes) do save(p,key,v) end
	save(p,"revision",tostring((tonumber(f.revision) or 0)+1))
	local now=evidence(p)
	settle(p,now)
	sync(p,now)
	if changes.guide=="off" then Journal.clearWaypoint(p,marker)
	elseif changes.guide or changes.lead or changes.proof or C.nextJob(now)~=C.nextJob(f) then guide(p,now) end
end

local function session(p)
	return S.screenplayName..":window:"..tostring(SceneObject(p):getObjectID())
end

function S:playerLoggedIn(p)
	if not p or not isZoneEnabled("moraband") or not SceneObject(p):isPlayerCreature() or not CreatureObject(p):getPlayerObject() then return end
	deleteData(session(p))
	local f=evidence(p)
	if f.caseTaken or f.guide then
		settle(p,f)
		guide(p,f)
		sync(p,f,true)
	end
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
	box.setForceCloseDistance(R.posts[k] and (not R.posts[k].path and 5 or 2.8) or 7)
	box.setStoredData("owner",tostring(SceneObject(p):getObjectID()))
	box.setStoredData("ticket",tostring(ticket))
	box.setStoredData("site",k)
	box.setStoredData("page",id)
	box.setStoredData("revision",f.revision or "0")
	box.setProperty("","Size","570,475")
	box.setTitle("Tomb of Darth Bane - "..(R.posts[k] and R.posts[k].label or k=="reltha" and "Reltha Aiden" or "Expedition route"))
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
		CreatureObject(p):sendSystemMessage("Leave combat before opening the Bane survey.")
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
	if pick[3] then record(p,f,pick[3]) end
	show(p,o,k,pick[2])
end

MorabandBaneMenu={}
function MorabandBaneMenu:fillObjectMenuResponse(o,menu,p)
	local k=R.identify(p,o)
	if R.posts[k] and R.posts[k].path then LuaObjectMenuResponse(menu):addRadialMenuItem(20,3,"Examine - "..R.posts[k].label) end
end

function MorabandBaneMenu:handleObjectMenuSelect(o,p,option)
	if option==20 then
		local k=R.identify(p,o)
		if R.posts[k] and R.posts[k].path then S:open(p,o) end
	end
	return 0
end

MorabandBaneHandler=conv_handler:new{}
function MorabandBaneHandler:runScreenHandlers(t,p,o,selected,screen)
	if not screen then return screen end
	local function reject() return LuaConversationTemplate(t):getScreen("gone") end
	local k=R.identify(p,o)
	if k~="orla" and k~="pecks" then return reject() end
	local id=LuaConversationScreen(screen):getScreenID()
	if id=="hello" then
		local f=evidence(p)
		local copy=LuaConversationScreen(screen):cloneScreen()
		local c=LuaConversationScreen(copy)
		c:setCustomDialogText(C.hello(k,f))
		local _,label=C.nextJob(f)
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
