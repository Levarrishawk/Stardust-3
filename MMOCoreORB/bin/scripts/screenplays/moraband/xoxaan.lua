local Journal=require("managers.quest.journal")
local R=require("screenplays.moraband.xoxaan_rooms")
local C=require("screenplays.moraband.xoxaan_case")
local W=require("screenplays.moraband.outpost")
MorabandXoXaan=ScreenPlay:new{screenplayName="MorabandXoXaan"}
local S=MorabandXoXaan
S.start,S.shift,S.reply=R.start,R.shift,R.reply
registerScreenPlay(S.screenplayName,true)

local window=15321
local marker=Journal.key("mora_xoxaan_bird")
local jobs={
	{"bird",{"perch","screen","folded"},"field"},
	{"beds",{"outer","inner","support","relay"},"folded"},
	{"trials",{"exercise","fittings","faces","sequence"},"folded"},
	{"round",{"orientation","observed","warning","count","joined"},"bothWings"},
	{"ward",{"visit","sheet","wishes","withdrawn","handover"},"joined"},
	{"watch",{"watchDuty","washer"},"watchJob"},
	{"sling",{"sling","shortcut","extraction","turn","returned"},"slingJob"}
}
-- Inclusive Lua positions for each group of independent tasks.
local parallel={beds={1,2},trials={1,3},ward={2,3},watch={1,2}}

local function evidence(p)
	return setmetatable({}, {__index=function(t,k)
		if k=="bothWings" then return t.relay and t.sequence end
		local value=readScreenPlayData(p,S.screenplayName,k)
		if value and value~="" then t[k]=value return value end
	end})
end

local function sync(p,f)
	for _,job in ipairs(jobs) do
		local key=Journal.key("mora_xoxaan_"..job[1])
		if f[job[3]] and not Journal.done(p,key) and (Journal.active(p,key) or Journal.begin(p,key,true)) then
			local ready=true
			local group=parallel[job[1]]
			for i,flag in ipairs(job[2]) do
				-- A missing prerequisite blocks the group's first row as well.
				if not ready and not (group and i>group[1] and i<=group[2]) then break end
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

local function point(p,k)
	local d=W.posts[k]
	local h=d[6] or getWorldFloor(d[1],d[2],"moraband")
	if not h or h==0 or not Journal.waypoint(p,marker,"moraband",d[1],h,d[2],d[4],"Temple of XoXaan") then
		CreatureObject(p):sendSystemMessage(d[4].." at "..d[1]..", "..d[2]..".")
	end
end

-- Share a single approach marker. A practice game never opens a job.
local function busy(f)
	return (f.field and not f.handover) or (f.watchJob and not (f.watchDuty and f.washer))
		or (f.slingJob and not f.returned)
end
local mutable={roundModel=true,watchGame=true,routeBoard=true}
local function record(p,k,f,flag,value,page)
	if not C.valid(k,f,flag,value,page) then return false end
	if flag=="telling" then
		if value~="field" and value~="incident" then return false end
	elseif not mutable[flag] and f[flag] then return false end
	local wasBusy=busy(f)
	writeScreenPlayData(p,S.screenplayName,flag,value or "1")
	writeScreenPlayData(p,S.screenplayName,"revision",tostring((tonumber(f.revision) or 0)+1))
	if flag=="relay" or flag=="sequence" then
		local beds=flag=="relay"
		local paid=beds and "paidRelay" or "paidSequence"
		if not f[paid] then
			writeScreenPlayData(p,S.screenplayName,paid,"1")
			CreatureObject(p):addBankCredits(250,true)
			CreatureObject(p):sendSystemMessage(beds and "Where Fingers Reach - 250 credits deposited for the acoustic survey."
				or "Fit to Be Kept - 250 credits deposited for the reconstruction.")
		end
		if beds then writeScreenPlayData(p,S.screenplayName,"trialsLead","1") end
		if (beds and f.sequence) or (not beds and f.relay) then
			writeScreenPlayData(p,S.screenplayName,"roundLead","1")
			CreatureObject(p):sendSystemMessage("The Attendant's Round - the folding model is in gallery 09, through the well or slab room.")
		end
	elseif flag=="joined" then
		writeScreenPlayData(p,S.screenplayName,"wardLead","1")
		CreatureObject(p):sendSystemMessage("The Quiet Ward - Seln has one last question. Use either row tray or the listening case in 04.")
	elseif flag=="handover" then
		if not f.paidWard then
			writeScreenPlayData(p,S.screenplayName,"paidWard","1")
			CreatureObject(p):addBankCredits(500,true)
			CreatureObject(p):sendSystemMessage("The Quiet Ward - 500 credits deposited for the reconstruction.")
		end
	elseif flag=="watchGame" and not f.watchDuty then
		local duty=C.watchResult(value)
		if duty then writeScreenPlayData(p,S.screenplayName,"watchDuty",duty) end
	elseif flag=="returned" and not f.paidSling then
		writeScreenPlayData(p,S.screenplayName,"paidSling","1")
		CreatureObject(p):addBankCredits(250,true)
		CreatureObject(p):sendSystemMessage("A Dry Run - 250 credits deposited for the checked route.")
	end
	local updated=evidence(p)
	-- A visitor can accept with both practice results already saved.
	if not wasBusy and busy(updated) then point(p,"xoxaan")
	elseif (wasBusy or flag=="watchJob") and not busy(updated) then Journal.clearWaypoint(p,marker) end
	sync(p,updated)
	return true
end

local function session(p)
	return S.screenplayName..":window:"..tostring(SceneObject(p):getObjectID())
end

function S:playerLoggedIn(p)
	if p and isZoneEnabled("moraband") and SceneObject(p):isPlayerCreature() and CreatureObject(p):getPlayerObject() then
		deleteData(session(p))
		local f=evidence(p)
		-- The original end of the right wing removed the approach marker.
		if f.folded and f.relay and not f.sequence and not f.trialsLead then
			point(p,"xoxaan")
			writeScreenPlayData(p,S.screenplayName,"trialsLead","1")
		end
		-- Older records lost the reader marker on finishing the second wing.
		if f.bothWings and not f.joined and not f.roundLead then
			point(p,"xoxaan")
			writeScreenPlayData(p,S.screenplayName,"roundLead","1")
		end
		-- The previous gallery ending cleared the marker on joining the two sheets.
		if f.joined and not f.handover and not f.wardLead then
			point(p,"xoxaan")
			writeScreenPlayData(p,S.screenplayName,"wardLead","1")
		end
		sync(p,f)
	end
end

local function show(p,o,k,id)
	local f=evidence(p)
	local text,rows=C.page(p,k,id,f)
	if not text then return end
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
	box.setTitle("Temple of XoXaan - "..(R.posts[k] and R.posts[k].label or k=="orderly" and "Expedition Orderly" or "Forecourt"))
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
	if pick[5] then point(p,pick[5]) end
	show(p,o,k,pick[2])
end

MorabandXoXaanMenu={}
function MorabandXoXaanMenu:fillObjectMenuResponse(o,menu,p)
	local k=R.identify(p,o)
	if R.posts[k] and R.posts[k].path then LuaObjectMenuResponse(menu):addRadialMenuItem(20,3,"Examine - "..R.posts[k].label) end
end

function MorabandXoXaanMenu:handleObjectMenuSelect(o,p,option)
	if option==20 then
		local k=R.identify(p,o)
		if R.posts[k] and R.posts[k].path then show(p,o,k,"site") end
	end
	return 0
end

MorabandXoXaanHandler=conv_handler:new{}
function MorabandXoXaanHandler:runScreenHandlers(t,p,o,selected,screen)
	if not screen then return screen end
	local function reject() return LuaConversationTemplate(t):getScreen("gone") end
	local k=R.identify(p,o)
	if k~="seln" and k~="ves" then return reject() end
	local id=LuaConversationScreen(screen):getScreenID()
	if id=="hello" then
		local copy=LuaConversationScreen(screen):cloneScreen()
		local c=LuaConversationScreen(copy)
		local f=evidence(p)
		local line=C.hello(k,f)
		if line then c:setCustomDialogText(line)
		elseif k=="seln" then
			c:setCustomDialogText(f.joined and "One that I know of. I keep wanting to fill the other boxes." or
				f.bothWings and "The examiner carried a board. I'd like you to take a turn with it in the gallery." or
				f.sequence and "I've turned my demonstration card face down. I owe Ves a conversation." or
				f.relay and "Wait till he's gone. I keep wondering how long they had to wait." or
				f.folded and "I've crossed out the title. What did you find under the beds?" or "Close your hand. Now tell me what you saw.")
		else
			c:setCustomDialogText(f.joined and "The sleeve on the model needs mending. Somebody's put a pencil through it." or
				f.bothWings and "I can work either end of the model. You choose which way to come in." or
				f.sequence and "I've taken the strip off our copy. Here. You choose the weight." or
				f.relay and "That last scrape. Did you feel it through the cup?" or
				f.folded and "There was a mirror in the drawing. She's put it on the wrong side." or "Would you mind telling the doctor that birds have feet?")
		end
		c:addOption(f.handover and "How did the demonstration go?" or f.visit and "Let's talk about tomorrow." or f.field and "Go over the survey with me." or "Tell me about the brass bird.",k)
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
