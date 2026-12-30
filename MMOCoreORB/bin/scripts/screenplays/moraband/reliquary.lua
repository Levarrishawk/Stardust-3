local Journal=require("managers.quest.journal")
local R=require("screenplays.moraband.reliquary_rooms")
local C=require("screenplays.moraband.reliquary_case")
local W=require("screenplays.moraband.outpost")
MorabandReliquary=ScreenPlay:new{screenplayName="MorabandReliquary"}
local S=MorabandReliquary
S.start,S.shift,S.reply=R.start,R.shift,R.reply
registerScreenPlay(S.screenplayName,true)

local window=15322
local marker=Journal.key("mora_reliq_stands")
local jobs={
	{"stands",{"picture","supports","paired"},"claim"},
	{"gift",{"harbour","liner","mount","exchange"},"paired"},
	{"share",{"allowance","cases","balance","shortfall"},"paired"},
	{"door",{"frameFit","backing","plate","returned"},"bothLedgers"},
	{"owner",{"clause","mandate","tried","settlement"},"returned"},
	{"pack",{"travel","balanced","lifted"},"packJob"},
	{"vigil",{"viewpoint","fifth","delivered"},"sketchJob"}
}
-- Initial rows that can run in either order, before the ordered tasks.
local parallel={gift=3,share=3,owner=2}

local function evidence(p)
	return setmetatable({}, {__index=function(t,k)
		if k=="bothLedgers" then return t.exchange and t.shortfall end
		if k=="tried" then return (t.draft=="bell" and t.bellTrial) or (t.draft=="open" and t.lossTrial) end
		local value=readScreenPlayData(p,S.screenplayName,k)
		if value and value~="" then t[k]=value return value end
	end})
end

local function sync(p,f)
	for _,job in ipairs(jobs) do
		local key=Journal.key("mora_reliq_"..job[1])
		if f[job[3]] and not Journal.done(p,key) and (Journal.active(p,key) or Journal.begin(p,key,true)) then
			-- Switching to an untried draft reopens row 2. Retire the old
			-- confirmation even when reconnecting with a retained journal.
			if job[1]=="owner" and not f.tried and Journal.taskActive(p,key,3) then
				Journal.task(p,key,3,"clear",false)
			end
			local ready=true
			local open=parallel[job[1]] or 1
			for i,flag in ipairs(job[2]) do
				if not ready and i>open then break end
				if f[flag] then
					if not Journal.taskDone(p,key,i-1) then Journal.task(p,key,i-1,"complete",false) end
				else
					if not Journal.taskActive(p,key,i-1) then Journal.task(p,key,i-1,"active",true) end
					ready=false
				end
			end
			if ready then
				Journal.complete(p,key,true)
				if MorabandAwards then MorabandAwards:notice(p,key) end
			end
		end
	end
end

local function point(p,k)
	local d=W.posts[k]
	local h=d[6] or getWorldFloor(d[1],d[2],"moraband")
	if not h or h==0 or not Journal.waypoint(p,marker,"moraband",d[1],h,d[2],d[4],"Sith Reliquary") then
		CreatureObject(p):sendSystemMessage(d[4].." at "..d[1]..", "..d[2]..".")
	end
end

local function pending(f)
	return (f.claim and not f.settlement) or (f.packJob and not f.lifted) or (f.sketchJob and not f.delivered)
end

local mutable={theory=true,beam=true,boats=true,panLoad=true,suspicion=true,frameSide=true,roller=true,rehearsal=true,
	draft=true,skid=true,practiceSkid=true,practiceResult=true,card=true}
local function record(p,k,f,flag,value,page)
	-- Tracings may precede the brief. Only the player's signed finding closes it.
	if not C.valid(k,f,flag,value,page) or (f[flag] and not mutable[flag]) then return false end
	local first=(flag=="claim" or flag=="packJob" or flag=="sketchJob") and not pending(f) and not f.wayChoice
	writeScreenPlayData(p,S.screenplayName,flag,value or "1")
	writeScreenPlayData(p,S.screenplayName,"revision",tostring((tonumber(f.revision) or 0)+1))
	if first then point(p,"reliquary")
	elseif flag=="paired" then
		writeScreenPlayData(p,S.screenplayName,"wingLead","1")
		CreatureObject(p):sendSystemMessage("Sera opened both ledgers. Start with the shelves in 04 or the allowance rule in 07.")
	elseif flag=="exchange" or flag=="shortfall" then
		local gift=flag=="exchange"
		local paid=gift and "paidGift" or "paidShare"
		if not f[paid] then
			writeScreenPlayData(p,S.screenplayName,paid,"1")
			CreatureObject(p):addBankCredits(250,true)
			local title=gift and "A Willing Gift" or "The Keeper's Share"
			CreatureObject(p):sendSystemMessage(title.." - 250 credits deposited for the finding.")
		end
		if (gift and f.shortfall) or (not gift and f.exchange) then
			writeScreenPlayData(p,S.screenplayName,"doorLead","1")
			CreatureObject(p):sendSystemMessage(f.frameFit and "The False Door - compare your saved rubbing with the front border on the field circuit."
				or "The False Door - find the rear workboard in 10 from 06 or 09.")
		end
	elseif flag=="returned" then
		writeScreenPlayData(p,S.screenplayName,"ownerLead","1")
		CreatureObject(p):sendSystemMessage("The Rightful Owner - speak with Sera and Tavi at the desk in 02. Either can go first.")
	elseif flag=="settlement" then
		if not f.paidOwner then
			writeScreenPlayData(p,S.screenplayName,"paidOwner","1")
			CreatureObject(p):addBankCredits(500,true)
			CreatureObject(p):sendSystemMessage("The Rightful Owner - 500 credits deposited. Take Tavi's call at the visitor case in 01.")
		end
	elseif flag=="lifted" and not f.paidPack then
		writeScreenPlayData(p,S.screenplayName,"paidPack","1")
		CreatureObject(p):addBankCredits(250,true)
		CreatureObject(p):sendSystemMessage("This End Up - trial lift accepted. 250 credits deposited.")
	end
	local current=evidence(p)
	if (flag=="settlement" or flag=="lifted" or flag=="delivered") and not pending(current) then
		Journal.clearWaypoint(p,marker)
		if current.wayChoice then writeScreenPlayData(p,S.screenplayName,"wayChoice","") end
	end
	sync(p,current)
	return true
end

local function session(p)
	return S.screenplayName..":window:"..tostring(SceneObject(p):getObjectID())
end

function S:playerLoggedIn(p)
	if p and isZoneEnabled("moraband") and SceneObject(p):isPlayerCreature() and CreatureObject(p):getPlayerObject() then
		deleteData(session(p))
		local f=evidence(p)
		-- Older chapters cleared the shared marker at the previous stopping point.
		if f.returned and not f.settlement and not f.ownerLead then
			point(p,"reliquary")
			writeScreenPlayData(p,S.screenplayName,"ownerLead","1")
		elseif f.bothLedgers and not f.returned and not f.doorLead then
			point(p,"reliquary")
			writeScreenPlayData(p,S.screenplayName,"doorLead","1")
		elseif f.paired and not f.wingLead and not f.bothLedgers then
			point(p,"reliquary")
			writeScreenPlayData(p,S.screenplayName,"wingLead","1")
		end
		sync(p,f)
	end
end

local function show(p,o,k,id)
	local f=evidence(p)
	local text,rows=C.page(p,k,id,f)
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
	box.setProperty("","Size","570,475")
	box.setTitle("Sith Reliquary - "..(R.posts[k] and R.posts[k].label or k=="bex" and "Bex Delata" or "Forecourt"))
	box.setPrompt(text)
	for _,row in ipairs(rows) do box.add(row[1],row[2]) end
	box.sendTo(p)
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
	if not id then return end
	local _,rows=C.page(p,k,id,f)
	local pick=rows and rows[row+1]
	if not pick or pick[2]~=data:getStoredData(tostring(math.floor(row))) then return end
	if pick[3] and not record(p,k,f,pick[3],pick[4],id) then return end
	if pick[5] then
		point(p,pick[5])
		writeScreenPlayData(p,S.screenplayName,"wayChoice",pick[5])
	end
	show(p,o,k,pick[2])
end

MorabandReliquaryMenu={}
function MorabandReliquaryMenu:fillObjectMenuResponse(o,menu,p)
	local k=R.identify(p,o)
	if R.posts[k] and R.posts[k].path then LuaObjectMenuResponse(menu):addRadialMenuItem(20,3,"Examine - "..R.posts[k].label) end
end

function MorabandReliquaryMenu:handleObjectMenuSelect(o,p,option)
	if option==20 then
		local k=R.identify(p,o)
		if R.posts[k] and R.posts[k].path then show(p,o,k,"site") end
	end
	return 0
end

MorabandReliquaryHandler=conv_handler:new{}
function MorabandReliquaryHandler:runScreenHandlers(t,p,o,selected,screen)
	if not screen then return screen end
	local function reject() return LuaConversationTemplate(t):getScreen("gone") end
	local k=R.identify(p,o)
	if k~="sera" and k~="tavi" and k~="p4" then return reject() end
	local id=LuaConversationScreen(screen):getScreenID()
	if id=="hello" then
		local copy=LuaConversationScreen(screen):cloneScreen()
		local c=LuaConversationScreen(copy)
		local line,option=C.hello(k,evidence(p))
		c:setCustomDialogText(line)
		c:addOption(option,k)
		c:addOption("Another time.","later")
		return copy
	end
	local conversation=CreatureObject(p):getConversationSession()
	local last=conversation and LuaConversationSession(conversation):getLastConversationScreen()
	if not last or LuaConversationScreen(last):getScreenID()~="hello"
		or LuaConversationScreen(last):getOptionLink(selected)~=id then return reject() end
	if id=="later" then return screen end
	if id~=k then return reject() end
	show(p,o,k,"site")
	return screen
end
