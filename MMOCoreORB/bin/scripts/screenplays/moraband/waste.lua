local Journal=require("managers.quest.journal")
local R=require("screenplays.moraband.waste_posts")
local T=require("screenplays.moraband.waste_trail")
local Water=require("screenplays.moraband.waste_water")
MorabandWaste=ScreenPlay:new{screenplayName="MorabandWaste"}
local S=MorabandWaste
S.start,S.shift=R.start,R.shift
registerScreenPlay(S.screenplayName,true)

local window=15329
local marker=Journal.key("mora_waste_trail")
local jobs={
	{"trail",{"collars","branch","section","spoor","contact","readback","hold"},"searchJob"},
	{"water",{"basin","plan","clear","crossed","roll","home"},"waterJob"}
}
function S:ranger(p)
	return p and SceneObject(p):isPlayerCreature() and CreatureObject(p):hasSkill("outdoors_ranger_novice")
end

local function evidence(p)
	local raw=setmetatable({},{__index=function(t,k)
		local v=readScreenPlayData(p,S.screenplayName,k)
		if v and v~="" then t[k]=v return v end
	end})
	return Water.read(raw,T.read(raw))
end

local function page(site,id,f)
	if f.hold and id~="closed" and id~="copy" then return Water.page(site,id,f) end
	return T.page(site,id,f)
end

local function nextSite(f)
	if f.waterJob then return Water.nextSite(f) end
	return T.nextSite(f)
end

local function save(p,k,v)
	writeScreenPlayData(p,S.screenplayName,k,v)
end

-- Rows 2 and 3 are independently open after the fork. Revisions can withdraw row 5.
local function sync(p,f,quiet)
	for _,job in ipairs(jobs) do
		local key=Journal.key("mora_waste_"..job[1])
		if f[job[3]] and not Journal.done(p,key) and (Journal.active(p,key) or Journal.begin(p,key,not quiet)) then
			local ready=true
			for i,flag in ipairs(job[2]) do
				local n=i-1
				local active=Journal.taskActive(p,key,n)
				local done=Journal.taskDone(p,key,n)
				local open=ready or (job[1]=="trail" and i==4 and f.branch)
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

local function settle(p,f)
	if not f.hold or not S:ranger(p) then return end
	local c=CreatureObject(p)
	local function deposit(key,message)
		local receipt=readScreenPlayData(p,S.screenplayName,key)
		if receipt and receipt~="" then return end
		c:addBankCredits(25000,true)
		save(p,key,"25000")
		c:sendSystemMessage(message)
	end
	deposit("paidTrail","The Red Waste - 25,000 credits deposited. Collect The Broken Sightline from CT-212 (-1715, -656).")
	if f.home then
		deposit("paidWater","The Last Water - 25,000 credits deposited.")
		deposit("paidPair","The Red Waste - 25,000 expedition bonus. Collect Guide of the Red Waste from CT-212.")
	end
end

-- The model belongs to the search. Only the extraction closes the expedition.
function S:completed(p)
	return evidence(p).hold
end

function S:catalogue(p)
	local f=evidence(p)
	if f.home then return f.plan,f.caller,Water.testimony(f) end
end

function S:recoverPay(p)
	if self:ranger(p) then settle(p,evidence(p)) end
end

local function guide(p,f)
	if not f.searchJob then return end
	local target=nextSite(f)
	if not target or f.guide=="off" then
		Journal.clearWaypoint(p,marker)
		return
	end
	local x,y,name=-1686,-696,"Expedition Orderly - The Red Waste"
	if f.guide=="field" then
		local d=R.posts[R.bend(p,target)]
		x,y,name=d.x,d.y,d.label
	elseif f.guide~="desk" then return end
	local h=getWorldFloor(x,y,"moraband")
	if not h or h==0 or not Journal.waypoint(p,marker,"moraband",x,h,y,name,"The Red Waste - use the paired collars") then
		CreatureObject(p):sendSystemMessage(name.." at "..x..", "..y..".")
	end
end

local function session(p)
	return S.screenplayName..":window:"..tostring(SceneObject(p):getObjectID())
end

-- Surrender suspends the live entry. Keep observations and any earned close.
local function permitted(p)
	if S:ranger(p) then return true end
	deleteData(session(p))
	if readScreenPlayData(p,S.screenplayName,"searchJob")=="1" then
		Journal.clearWaypoint(p,marker)
		for _,job in ipairs(jobs) do
			local key=Journal.key("mora_waste_"..job[1])
			if Journal.active(p,key) and not Journal.done(p,key) then Journal.abort(p,key,false) end
		end
	end
	return false
end

local function record(p,f,changes)
	for key,v in pairs(changes) do save(p,key,v) end
	save(p,"revision",tostring((tonumber(f.revision) or 0)+1))
	local now=evidence(p)
	settle(p,now)
	sync(p,now)
	if changes.guide or nextSite(now)~=nextSite(f) then guide(p,now) end
end

function S:playerLoggedIn(p)
	if not p or not isZoneEnabled("moraband") or not SceneObject(p):isPlayerCreature() or not CreatureObject(p):getPlayerObject() then return end
	deleteData(session(p))
	if readScreenPlayData(p,S.screenplayName,"searchJob")~="1" or not permitted(p) then return end
	local f=evidence(p)
	settle(p,f)
	sync(p,f,true)
	guide(p,f)
end

local function show(p,o,k,id)
	if k=="orderly" and CreatureObject(p):isInCombat() then return end
	local f=evidence(p)
	local text,rows=page(k,id,f)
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
	box.setForceCloseDistance(R.posts[k] and 5 or 7)
	box.setStoredData("owner",tostring(SceneObject(p):getObjectID()))
	box.setStoredData("ticket",tostring(ticket))
	box.setStoredData("site",k)
	box.setStoredData("page",id)
	box.setStoredData("revision",f.revision or "0")
	box.setProperty("","Size","570,475")
	box.setTitle(((f.waterJob or id=="offer") and "The Last Water - " or "The Red Waste - ")..(R.posts[k] and R.posts[k].label or "Expedition Orderly"))
	box.setPrompt(text)
	for _,row in ipairs(rows) do box.add(row[1],row[2]) end
	local sent=box.sendTo(p)
	if not sent or sent==0 then
		deleteData(session(p))
	end
end

function S:open(p,o)
	local k=R.identify(p,o)
	if not k or not permitted(p) then return end
	local f=evidence(p)
	settle(p,f)
	sync(p,f)
	guide(p,f)
	if k=="orderly" and CreatureObject(p):isInCombat() then
		CreatureObject(p):sendSystemMessage("Leave combat before opening the Ranger channel.")
		return
	end
	show(p,o,k,"site")
end

function S:inspect(p,sui,event,row)
	if not p or not sui or not SceneObject(p):isPlayerCreature() then return end
	if not permitted(p) then return end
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
	if not id or (k=="orderly" and CreatureObject(p):isInCombat()) then return end
	local _,rows=page(k,id,f)
	local pick=rows and rows[row+1]
	if not pick or pick[2]~=data:getStoredData(tostring(math.floor(row))) or pick[2]=="exit" then return end
	if pick[3] then record(p,f,pick[3]) end
	show(p,o,k,pick[2])
end

MorabandWasteMenu={}
function MorabandWasteMenu:fillObjectMenuResponse(o,menu,p)
	local k=R.identify(p,o)
	if S:ranger(p) and R.posts[k] and R.posts[k].path then LuaObjectMenuResponse(menu):addRadialMenuItem(20,3,"Examine - "..R.posts[k].label) end
end

function MorabandWasteMenu:handleObjectMenuSelect(o,p,option)
	if option==20 then
		local k=R.identify(p,o)
		if R.posts[k] and R.posts[k].path then S:open(p,o) end
	end
	return 0
end

MorabandWasteHandler=conv_handler:new{}
function MorabandWasteHandler:runScreenHandlers(t,p,o,selected,screen)
	if not screen then return screen end
	local function reject() return LuaConversationTemplate(t):getScreen("gone") end
	if R.identify(p,o)~="A" then return reject() end
	local id=LuaConversationScreen(screen):getScreenID()
	if id=="hello" then
		local copy=LuaConversationScreen(screen):cloneScreen()
		local c=LuaConversationScreen(copy)
		if permitted(p) then
			c:setCustomDialogText("WR-6, west survey relay. Distance between stations verified. Would you like a different measurement?")
			c:addOption("The Red Waste - open the Ranger channel.","search")
		else
			c:setCustomDialogText("Western survey line. The Orderly needs a trained Ranger to read these tracks. Learn Novice Ranger to take the search.")
		end
		c:addOption("Disconnect.","leave")
		return copy
	end
	local session=CreatureObject(p):getConversationSession()
	local last=session and LuaConversationSession(session):getLastConversationScreen()
	if not last or LuaConversationScreen(last):getScreenID()~="hello"
		or LuaConversationScreen(last):getOptionLink(selected)~=id then return reject() end
	if id=="leave" then return screen end
	if id~="search" or not permitted(p) then return reject() end
	S:open(p,o)
	return screen
end
