local Journal=require("managers.quest.journal")
local R=require("screenplays.moraband.trade_posts")
local Papers=require("screenplays.moraband.trade_papers")
local Lot=require("screenplays.moraband.trade_lot")
local Escort=require("screenplays.moraband.trade_escort")
MorabandTrade=ScreenPlay:new{screenplayName="MorabandTrade"}
local S=MorabandTrade
S.start,S.shift=R.start,R.shift
S.checkEscort,S.escortKilled=Escort.check,Escort.defeated
registerScreenPlay(S.screenplayName,true)

local window=15330
local marker=Journal.key("mora_trade_papers")
local jobs={
	{"papers","Papers in Order","slip",{"dispatch","scales","seal","cloth","account","hold"}},
	{"lot","The Antiquities Trade","lotJob",{"method","transfer","joined","heard","preview","sealed"}}
}

local function evidence(p)
	local function get(key)
		return readScreenPlayData(p,S.screenplayName,key)
	end
	local f=Papers.read(get)
	f.revision=get("revision")
	f.guide=get("guide")
	if f.guide~="field" and f.guide~="off" then f.guide="desk" end
	f.paid=get("paidPapers")=="25000"
	Lot.read(get,f)
	if f.lotJob then
		f.total=(f.paid and 25000 or 0)+(get("paidLot")=="25000" and 25000 or 0)+(get("paidTrade")=="25000" and 25000 or 0)
		if f.stop=="barrier" then f.canFight=Escort.available(p) end
	end
	if f.slip then
		for _,key in ipairs({"census","agreement","recovered"}) do
			f[key]=readScreenPlayData(p,"MorabandDreshdae",key)
		end
		local credit=readScreenPlayData(p,"MorabandRepository","credit")
		f.forgery=credit=="anon" or credit=="donor"
	end
	return f
end

local function save(p,k,v)
	writeScreenPlayData(p,S.screenplayName,k,v)
end

-- The two books have fixed row IDs regardless of which end answers first.
local function sync(p,f,quiet)
	for _,job in ipairs(jobs) do
		local key=Journal.key("mora_trade_"..job[1])
		if f[job[3]] and not Journal.done(p,key) and (Journal.active(p,key) or Journal.begin(p,key,not quiet)) then
			local ready=true
			for i,flag in ipairs(job[4]) do
				local n=i-1
				local active=Journal.taskActive(p,key,n)
				local done=Journal.taskDone(p,key,n)
				local open=ready or (job[1]=="papers" and i==2) or (job[1]=="lot" and i==4 and f.transfer)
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

local function fee(p,key,label)
	if readScreenPlayData(p,S.screenplayName,key)=="25000" then return end
	local c=CreatureObject(p)
	local before=c:getBankCredits()
	-- CreditObject::CREDITCAP. Any excess would go to cash and leave an ambiguous receipt.
	if before<=2000000000-25000 then
		c:addBankCredits(25000,true)
		if c:getBankCredits()==before+25000 then
			save(p,key,"25000")
			c:sendSystemMessage(label.." - 25,000 credits deposited.")
			return
		end
	end
	c:sendSystemMessage(label.." - field pay outstanding. Check your bank balance and see CT-212 at -1715, -656.")
end

local function settle(p,f)
	if not f.hold then return end
	fee(p,"paidPapers","Papers in Order")
	if f.sealed then
		fee(p,"paidLot","The Antiquities Trade")
		fee(p,"paidTrade","Lot 47 expedition bonus")
	end
end

function S:catalogue(p)
	return Lot.catalogue(evidence(p))
end

function S:recoverPay(p)
	if p and SceneObject(p):isPlayerCreature() and CreatureObject(p):getPlayerObject() then settle(p,evidence(p)) end
end

function S:completed(p)
	return evidence(p).hold
end

local function guide(p,f)
	if not f.slip then return end
	local x,y,name=R.destination(p,f)
	if not x then
		Journal.clearWaypoint(p,marker)
		return
	end
	local h=getWorldFloor(x,y,"moraband")
	if not h or h==0 or not Journal.waypoint(p,marker,"moraband",x,h,y,(f.lotJob and jobs[2][2] or jobs[1][2]).." - "..name,"Freight circuit K-47") then
		CreatureObject(p):sendSystemMessage(name.." at "..x..", "..y..".")
	end
end

local function record(p,f,changes)
	local x,y=R.destination(p,f)
	if changes.method or changes.stop=="latched" then Escort.cancel(p) end
	for k,v in pairs(changes) do save(p,k,v) end
	save(p,"revision",tostring((tonumber(f.revision) or 0)+1))
	local now=evidence(p)
	sync(p,now)
	settle(p,now)
	local a,b=R.destination(p,now)
	if changes.guide or x~=a or y~=b then guide(p,now) end
end

function S:wonEscort(p)
	local f=evidence(p)
	if f.stop~="barrier" or f.transfer then return end
	record(p,f,{stop="latched",fought="1"})
	CreatureObject(p):sendSystemMessage("The escort is down. Examine the weigh post again and take the tracing.")
end

local function session(p)
	return S.screenplayName..":window:"..tostring(SceneObject(p):getObjectID())
end

function S:playerLoggedIn(p)
	if not p or not isZoneEnabled("moraband") or not SceneObject(p):isPlayerCreature() or not CreatureObject(p):getPlayerObject() then return end
	deleteData(session(p))
	if readScreenPlayData(p,S.screenplayName,"slip")~="1" then return end
	local f=evidence(p)
	sync(p,f,true)
	settle(p,f)
	guide(p,f)
end

local function page(k,id,f)
	if id and id:sub(1,3)=="lot" then return Lot.page(k,id,f) end
	return Papers.page(k,id,f)
end

local function show(p,o,k,id)
	if CreatureObject(p):isInCombat() then return end
	local f=evidence(p)
	local text,rows=page(k,id,f)
	local ghost=CreatureObject(p):getPlayerObject()
	if not ghost or not text or #rows>16 then return end
	PlayerObject(ghost):closeSuiWindowType(window)
	local serial=S.screenplayName..":serial"
	local ticket=readData(serial)+1
	writeData(serial,ticket)
	writeData(session(p),ticket)
	local box=SuiListBox.new(S.screenplayName,"inspect")
	box.setWindowType(window)
	box.setTargetNetworkId(SceneObject(o):getObjectID())
	box.setForceCloseDistance(R.posts[k] and 5 or 7)
	box.setStoredData("owner",tostring(SceneObject(p):getObjectID()))
	box.setStoredData("ticket",tostring(ticket))
	box.setStoredData("site",k)
	box.setStoredData("page",id)
	box.setStoredData("revision",f.revision or "")
	box.setProperty("","Size","590,485")
	box.setTitle((id:sub(1,3)=="lot" and jobs[2][2] or jobs[1][2]).." - "..(R.posts[k] and R.posts[k].label or "Dreshdae freight"))
	box.setPrompt(text)
	for _,row in ipairs(rows) do box.add(row[1],row[2]) end
	local sent=box.sendTo(p)
	if not sent or sent==0 then deleteData(session(p)) end
end

function S:open(p,o)
	local k=R.identify(p,o)
	if not k then return end
	if CreatureObject(p):isInCombat() then
		CreatureObject(p):sendSystemMessage("Leave combat before opening the freight book.")
		return
	end
	local f=evidence(p)
	sync(p,f)
	settle(p,f)
	guide(p,f)
	show(p,o,k,f.lotJob and "lot" or "site")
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
	if not k or k~=data:getStoredData("site") or CreatureObject(p):isInCombat() then return end
	local f=evidence(p)
	if data:getStoredData("revision")~=(f.revision or "") then return end
	local _,rows=page(k,data:getStoredData("page"),f)
	local pick=rows and rows[row+1]
	if not pick or pick[2]~=data:getStoredData(tostring(math.floor(row))) or pick[2]=="exit" then return end
	if pick[2]=="lotFight" then
		if not Escort.begin(self,p,o) then show(p,o,k,"lotWait") end
		return
	end
	if pick[3] then record(p,f,pick[3]) end
	show(p,o,k,pick[2])
end

MorabandTradeMenu={}
function MorabandTradeMenu:fillObjectMenuResponse(o,menu,p)
	local k=R.identify(p,o)
	if R.posts[k] and R.posts[k].path then LuaObjectMenuResponse(menu):addRadialMenuItem(20,3,"Examine - "..R.posts[k].label) end
end
function MorabandTradeMenu:handleObjectMenuSelect(o,p,option)
	if option==20 then
		local k=R.identify(p,o)
		if R.posts[k] and R.posts[k].path then S:open(p,o) end
	end
	return 0
end

MorabandTradeHandler=conv_handler:new{}
function MorabandTradeHandler:runScreenHandlers(t,p,o,selected,screen)
	if not screen then return screen end
	local function reject() return LuaConversationTemplate(t):getScreen("gone") end
	local k=R.identify(p,o)
	if not R.contacts[k] then return reject() end
	local id=LuaConversationScreen(screen):getScreenID()
	if id=="hello" then
		local copy=LuaConversationScreen(screen):cloneScreen()
		local c=LuaConversationScreen(copy)
		c:setCustomDialogText(R.contacts[k])
		c:addOption(S:completed(p) and "The Antiquities Trade - Lot 47." or "Papers in Order - ask about this shipment.","counter")
		c:addOption("Just looking.","leave")
		return copy
	end
	local session=CreatureObject(p):getConversationSession()
	local last=session and LuaConversationSession(session):getLastConversationScreen()
	if not last or LuaConversationScreen(last):getScreenID()~="hello"
		or LuaConversationScreen(last):getOptionLink(selected)~=id then return reject() end
	if id=="leave" then return screen end
	if id~="counter" then return reject() end
	S:open(p,o)
	return screen
end
