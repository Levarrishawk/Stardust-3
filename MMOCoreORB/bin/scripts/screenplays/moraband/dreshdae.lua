local Journal = require("managers.quest.journal")
local V = require("screenplays.moraband.dreshdae_village")
local D = require("screenplays.moraband.dreshdae_dialogue")
local field = require("screenplays.moraband.dreshdae_field")
MorabandDreshdae = ScreenPlay:new {screenplayName="MorabandDreshdae"}
local S = MorabandDreshdae
S.start, S.shift, S.reply, S.checkWalk = V.start, V.shift, V.reply, V.checkWalk
registerScreenPlay(S.screenplayName,true)

-- Each task ends on a saved observation. The census and freight run concurrently.
local jobs = {
	water={{"one","first"},{"two","second"},{"valve","east"},{"fixed","pell"}},
	census={{"brief","miren"},{"beds","siv"},{"consent","jessa"},{"licence","tovan"},{"census","miren"}},
	shipment={{"radio","jessa"},{"gear","dorun"},{"signal","skid"},{"brake","skid"},{"serial","skid"},{"recovered","skid"},{"delivered","pell"}},
	sands={{"tape","nemi"},{"rule","ula"},{"shortcut","apprentice"},{"inward","south"},{"rubbing","channel"},{"home","ula"}},
	kettle={{"walk","ula"},{"gate","south"},{"stop","landing"},{"stove","kitchen"},{"tea","kitchen"}},
	isolation={{"terms","siv"},{"objections","siv"},{"agreement","siv"},{"filled","bowl"}}
}
local rewards = {fixed=250, census=250, delivered=500, filled=500}
local function put(p,k,v) writeScreenPlayData(p,S.screenplayName,k,tostring(v)) end
local function state(p)
	return setmetatable({}, {__index=function(f,k)
		local value=readScreenPlayData(p,S.screenplayName,k)
		if value and value~="" then f[k]=value return value end
	end})
end
local function task(f,job)
	for i,row in ipairs(jobs[job]) do
		if not f[row[1]] then return i-1,row[2] end
	end
	return #jobs[job],nil
end
local function journal(p,f,job)
	local key=Journal.key("mora_"..job)
	if Journal.done(p,key) then return end
	if not Journal.active(p,key) and not Journal.begin(p,key,true) then return end
	local completed=task(f,job)
	for i=0,completed-1 do
		if not Journal.taskDone(p,key,i) then Journal.task(p,key,i,"complete",false) end
	end
	if completed==#jobs[job] then
		Journal.complete(p,key,true)
		if MorabandAwards then MorabandAwards:notice(p,key) end
	elseif not Journal.taskActive(p,key,completed) then Journal.task(p,key,completed,"active",true) end
end

local function sync(p,f)
	if not f.started then return end
	journal(p,f,"water")
	if not f.fixed then return end
	journal(p,f,"census")
	journal(p,f,"shipment")
	if not f.census or not f.delivered then return end
	journal(p,f,"sands")
	if f.home then journal(p,f,"kettle") end
	if f.tea then journal(p,f,"isolation") end
end

function S:playerLoggedIn(p)
	if p and isZoneEnabled("moraband") and CreatureObject(p):getPlayerObject() then sync(p,state(p)) end
end

local marker=Journal.key("mora_water")
local port={-1715,-656,0,"Archaeological Outpost - CT-212"}
local function point(p,key)
	local d = key=="outpost" and port or V.places[key]
	if not d then Journal.clearWaypoint(p,marker) return "The village marker is cleared." end
	local x,y=d[1],d[2]
	if d[6] then x,y=1060,-5319 end
	local z=getWorldFloor(x,y,"moraband")
	if z and z~=0 and Journal.waypoint(p,marker,"moraband",x,z,y,d[4],"Dreshdae - overland route") then
		return d[4].." marked. "..(d[6] and "Use the front room of the larger house." or "Follow the terrain.")
	end
	local msg=d[4].." is at "..x..", "..y..". The marker is unavailable."
	CreatureObject(p):sendSystemMessage(msg)
	return msg
end

function S:markVillage(p)
	point(p,"bowl")
end

local function nextPost(f,prefer)
	if not f.started then return "eda" end
	if prefer then
		local _,post=task(f,prefer)
		if post then return post end
	end
	for _,job in ipairs({"water","census","shipment","sands","kettle","isolation"}) do
		local _,post=task(f,job)
		if post then return post end
	end
end

local function purchase(p,item)
	local c=CreatureObject(p)
	local inv=c:getSlottedObject("inventory")
	if not inv or SceneObject(inv):isContainerFullRecursive() then return "Make room in your pack first." end
	if c:getCashCredits()<item[2] then return "I'll need "..item[2].." credits in cash." end
	local o=giveItem(inv,item[3],-1)
	if not o then return "I can't hand it over. Keep your credits." end
	c:subtractCashCredits(item[2])
	SceneObject(o):setCustomObjectName(item[1])
	return "Here you go. "..item[1]..", "..item[2].." credits."
end

-- No mutable quest state in the conversation or on shared village objects.
local function page(p,r,id,f)
	local rows={}
	local function add(label,dest,flag,value)
		table.insert(rows,{label,dest,flag,value or "1"})
	end
	local describe=V.places[r][5] and field or D.page
	local text=describe(p,r,id,f,add)
	if id=="hello" and MorabandTrade and (r=="jessa" or r=="vossik" or (r=="tovan" and MorabandTrade:catalogue(p))) then
		add(MorabandTrade:completed(p) and "The Antiquities Trade - Lot 47." or r=="jessa" and "Papers in Order - the duplicate collection." or "Papers in Order - ask about a blue case.","trade_papers")
	end
	if id=="hello" and r=="nemi" and MorabandWatchers then
		add("The Three Watchers - tune in to the eastern survey.","watch_survey")
	end
	return text,rows
end

local function selectRow(p,role,f,row)
	local id,flag,value=row[2],row[3],row[4]
	if D.stock[id] then
		if D.stock[id][4]~=role then return end
		return purchase(p,D.stock[id]),{}
	end
	local routes={port="outpost",bar="siv",steward="eda"}
	if routes[id] then return point(p,routes[id]),{} end
	if id=="next" or id=="countWay" or id=="freightWay" then
		local job=id=="countWay" and "census" or id=="freightWay" and "shipment" or nil
		return point(p,nextPost(f,job)),{}
	end
	if flag then
		if f[flag] then return end
		put(p,flag,value)
		f[flag]=value
		if rewards[flag] and not f["paid_"..flag] then
			put(p,"paid_"..flag,1)
			CreatureObject(p):addBankCredits(rewards[flag],true)
			CreatureObject(p):sendSystemMessage("Dreshdae deposited "..rewards[flag].." credits.")
		end
		if flag=="gate" and f.walk=="together" then V.walk(p) end
		if flag=="stove" then V.finishWalk(p) end
		if flag=="home" then CreatureObject(p):sendSystemMessage("Ula would like a word before you leave the Cup.") end
		if flag~="drink" then
			sync(p,f)
			local prefer
			for _,job in ipairs({"shipment","census"}) do
				for _,step in ipairs(jobs[job]) do
					if step[1]==flag then prefer=job end
				end
			end
			point(p,nextPost(f,prefer))
		end
	end
	return page(p,role,id,f)
end

DreshdaeHandler=conv_handler:new {}
function DreshdaeHandler:runScreenHandlers(t,p,o,selected,screen)
	if not screen then return screen end
	local function reject() return LuaConversationTemplate(t):getScreen("gone") end
	local r=V.identify(p,o)
	if not r or V.places[r][5] then return reject() end
	local id=LuaConversationScreen(screen):getScreenID()
	if id=="later" then return screen end
	local f=state(p)
	local text,rows
	if id=="hello" then
		text,rows=page(p,r,id,f)
	else
		local session=CreatureObject(p):getConversationSession()
		local last=session and LuaConversationSession(session):getLastConversationScreen()
		if not last or LuaConversationScreen(last):getOptionLink(selected)~=id then return reject() end
		local _,options=page(p,r,LuaConversationScreen(last):getScreenID(),f)
		local row=options[selected+1]
		if not row or row[2]~=id then return reject() end
		if id=="trade_papers" and MorabandTrade and (r=="jessa" or r=="vossik" or (r=="tovan" and MorabandTrade:catalogue(p))) then
			MorabandTrade:open(p,o)
			return screen
		end
		if id=="watch_survey" and r=="nemi" and MorabandWatchers then
			MorabandWatchers:open(p,o)
			return screen
		end
		text,rows=selectRow(p,r,f,row)
	end
	if not text then return reject() end
	local copy=LuaConversationScreen(screen):cloneScreen()
	local c=LuaConversationScreen(copy)
	c:setCustomDialogText(text)
	for _,row in ipairs(rows) do c:addOption(row[1],row[2]) end
	if #rows==0 then c:setStopConversation(true)
	else c:addOption((id=="vote" or id=="bore" or id=="cistern") and "Leave the offer on the table." or "Give me a moment.","later") end
	return copy
end

local window=15297
local function show(p,o,r,id,text,rows)
	if not text then return end
	PlayerObject(CreatureObject(p):getPlayerObject()):closeSuiWindowType(window)
	local box=SuiListBox.new(S.screenplayName,"inspect")
	box.setWindowType(window)
	box.setTargetNetworkId(SceneObject(o):getObjectID())
	box.setForceCloseDistance(7)
	box.setStoredData("page",id)
	box.setStoredData("owner",tostring(SceneObject(p):getObjectID()))
	box.setProperty("","Size","520,420")
	box.setTitle("Dreshdae - "..V.places[r][4])
	box.setPrompt(text)
	for _,row in ipairs(rows) do box.add(row[1],row[2]) end
	if #rows==0 then
		if id=="hello" then box.add("Leave.","close")
		else box.add("Return to the site.","hello") end
	end
	box.sendTo(p)
end

DreshdaeVillageMenu={}
function DreshdaeVillageMenu:fillObjectMenuResponse(o,menu,p)
	local r=V.identify(p,o)
	if r and V.places[r][5] then LuaObjectMenuResponse(menu):addRadialMenuItem(20,3,"Examine - "..V.places[r][4]) end
end

function DreshdaeVillageMenu:handleObjectMenuSelect(o,p,option)
	if option~=20 then return 0 end
	local r=V.identify(p,o)
	if r and V.places[r][5] then show(p,o,r,"hello",page(p,r,"hello",state(p))) end
	return 0
end

function S:inspect(p,sui,event,index)
	index=tonumber(index)
	if not p or not sui or tonumber(event)~=0 or not index or index<0 or index>8 or index~=math.floor(index) then return end
	local raw=LuaSuiBoxPage(sui):getSuiPageData()
	if not raw then return end
	local data=LuaSuiPageData(raw)
	if data:getStoredData("owner")~=tostring(SceneObject(p):getObjectID()) then return end
	local o=getSceneObject(data:getTargetNetworkId())
	local r=V.identify(p,o)
	if not r or not V.places[r][5] then return end
	local f=state(p)
	local from=data:getStoredData("page")
	local id=data:getStoredData(tostring(math.floor(index)))
	local _,options=page(p,r,from,f)
	if #options==0 and id=="hello" and index==0 then
		show(p,o,r,"hello",page(p,r,"hello",f))
		return
	end
	local row=options[index+1]
	if not row or row[2]~=id then return end
	show(p,o,r,id,selectRow(p,r,f,row))
end
