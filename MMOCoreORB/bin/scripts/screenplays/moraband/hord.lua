local Journal=require("managers.quest.journal")
local R=require("screenplays.moraband.hord_rooms")
local C=require("screenplays.moraband.hord_weight")
local G=require("screenplays.moraband.hord_ground")
local Y=require("screenplays.moraband.hord_yield")
local Ring=require("screenplays.moraband.hord_ring")
local Fifth=require("screenplays.moraband.hord_fifth")
MorabandHord=ScreenPlay:new{screenplayName="MorabandHord"}
local S=MorabandHord
S.start,S.shift=R.start,R.shift
registerScreenPlay(S.screenplayName,true)

local window=15323
local marker=Journal.key("mora_hord_weight")
local jobs={
	{"weight",{"lead","belay","freed","bothSafe"},"rescue"},
	{"stature",{"span","shell","sight","fitted"},"sheet"},
	{"defeats",{"touch","blades","finish","explained"},"sheet"},
	{"measure",{"oriented","point","held","scored"},"bothStudies"},
	{"fifth",{"boot","gap","drilled","taught"},"scored"},
	{"ground",{"high","covered","posted"},"watchJob"},
	{"yield",{"salute","halt","departed"},"courtesyJob"}
}
local parallel={stature=3,defeats=3}

local function evidence(p)
	return setmetatable({}, {__index=function(t,k)
		if k=="bothStudies" then return t.fitted and t.explained end
		if k=="scored" and not t.bothStudies then return end
		if k=="boot" then return t.fullFrame end
		if k=="hammer" then return readScreenPlayData(p,"MorabandCave","hammerReturned")=="1" end
		local value=readScreenPlayData(p,S.screenplayName,k)
		if value and value~="" then t[k]=value return value end
	end})
end

local function sync(p,f)
	for _,job in ipairs(jobs) do
		local key=Journal.key("mora_hord_"..job[1])
		if f[job[3]] and not Journal.done(p,key) and (Journal.active(p,key) or Journal.begin(p,key,true)) then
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

local function watch(p,f)
	if not f.watchJob then return end
	local key="notifyWatch"
	local active=hasObserver(KILLEDCREATURE,S.screenplayName,key,p)
	if G.watching(f) then
		if not active then createObserver(KILLEDCREATURE,S.screenplayName,key,p) end
	elseif active then dropObserver(KILLEDCREATURE,S.screenplayName,key,p) end
end

function S:notifyWatch(p,target)
	if not G.localDefeat(p,target) then return 0 end
	local f=evidence(p)
	if not G.watching(f) then return 1 end
	local position=string.format("%.0f, %.0f",SceneObject(target):getPositionX(),SceneObject(target):getPositionY())
	writeScreenPlayData(p,S.screenplayName,"watchKill",position)
	writeScreenPlayData(p,S.screenplayName,"revision",tostring((tonumber(f.revision) or 0)+1))
	CreatureObject(p):sendSystemMessage("Dead Ground - local K'lor'slug defeat credited. Mark the field return at the Hord reader or the upper line at A.")
	return 1
end

local function point(p,t)
	local x,y=-1308,-582
	local h=getWorldFloor(x,y,"moraband")
	local name=t and "Hord - "..t.name or "Tomb of Tulak Hord"
	local ok=h and h~=0 and Journal.waypoint(p,marker,"moraband",x,h,y,name,t and t.route or "Take the left stair at the overlook")
	if not ok then CreatureObject(p):sendSystemMessage("Tomb of Tulak Hord - enter near -1308, -582. Use the intact left stair.") end
	writeScreenPlayData(p,S.screenplayName,"marked",ok and "1" or "")
	writeScreenPlayData(p,S.screenplayName,"tracked",t and t.key or "")
end

local function guide(p,f,login)
	local t=C.trail(f)
	if t then
		if f.marked~="off" and (login or t.key~=f.tracked or not f.marked) then point(p,t) end
	elseif not login then
		Journal.clearWaypoint(p,marker)
		if f.marked~="off" then writeScreenPlayData(p,S.screenplayName,"marked","") end
		writeScreenPlayData(p,S.screenplayName,"tracked","")
	end
end

local function record(p,k,f,flag,value)
	local function save(key,data) writeScreenPlayData(p,S.screenplayName,key,data) end
	if flag=="ring" then
		if k~="arena" or not Ring.apply(f,value,save) then return false end
		if value=="sun" then
			CreatureObject(p):sendSystemMessage("Brek's practice board is open at F. "..Fifth.status(f))
		end
	elseif flag=="fifth" then
		if not Fifth.apply(k,f,value,save) then return false end
		if value=="teach_drop" or value=="teach_relief" then
			if not f.paidFifth then
				save("paidFifth","1")
				CreatureObject(p):addBankCredits(350,true)
				CreatureObject(p):sendSystemMessage("The Fifth Beat - the last bearer is across. Taelan deposited 350 credits.")
			end
		end
	elseif flag=="ground" then
		if not G.apply(k,f,value,save) then return false end
		watch(p,evidence(p))
		if value=="post" and not f.paidGround then
			save("paidGround","1")
			CreatureObject(p):addBankCredits(150,true)
			CreatureObject(p):sendSystemMessage("Dead Ground - second lookout posted. Brek deposited 150 credits.")
		end
	elseif flag=="courtesy" then
		if not Y.apply(k,f,value,save) then return false end
	elseif flag=="mark" then
		local t=C.trail(f,value)
		if value and not t then return false end
		point(p,t)
	elseif flag=="unmark" then
		Journal.clearWaypoint(p,marker)
		writeScreenPlayData(p,S.screenplayName,"marked","off")
	else
		if f[flag] and flag~="layout" then return false end
		writeScreenPlayData(p,S.screenplayName,flag,value or "1")
		if flag=="bothSafe" then
			if not f.paidWeight then
				writeScreenPlayData(p,S.screenplayName,"paidWeight","1")
				CreatureObject(p):addBankCredits(300,true)
				CreatureObject(p):sendSystemMessage("Take the Weight - both surveyors clear. 300 credits deposited.")
			end
		elseif flag=="fitted" or flag=="explained" then
			local fit=flag=="fitted"
			local paid=fit and "paidStature" or "paidDefeats"
			if not f[paid] then
				writeScreenPlayData(p,S.screenplayName,paid,"1")
				CreatureObject(p):addBankCredits(200,true)
				local title=fit and "A Man of His Stature" or "Three Defeats"
				CreatureObject(p):sendSystemMessage(title.." - 200 credits deposited.")
			end
			if (fit and f.explained) or (not fit and f.fitted) then
				CreatureObject(p):sendSystemMessage("The Measure of a Warrior - meet Brek on the optical set by the damaged arm at F.")
			end
		end
	end
	writeScreenPlayData(p,S.screenplayName,"revision",tostring((tonumber(f.revision) or 0)+1))
	local updated=evidence(p)
	if flag=="rescue" or flag=="sheet" or flag=="bothSafe" or flag=="fitted" or flag=="explained"
		or (flag=="ring" and value=="sun") or (flag=="fifth" and updated.taught)
		or (flag=="ground" and (value=="take" or value=="post"))
		or (flag=="courtesy" and (value=="take" or updated.departed)) then
		guide(p,updated)
	end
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
		watch(p,f)
		if f.marked=="1" or f.bothStudies or (f.watchJob and not f.posted) or (f.courtesyJob and not f.departed) then
			guide(p,f,true)
		end
		sync(p,f)
	end
end

local function show(p,o,k,id,opening)
	local f=evidence(p)
	if opening then
		if id~="yieldPass" or not Y.canOpen(k,f) then return end
		f.passLine="heel"
		f.revision=tostring((tonumber(f.revision) or 0)+1)
	end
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
	box.setProperty("","Size","570,475")
	box.setTitle("Tomb of Tulak Hord - "..(R.posts[k] and R.posts[k].label or k=="taelan" and "Taelan Delar" or "Hord reader"))
	box.setPrompt(text)
	for _,row in ipairs(rows) do box.add(row[1],row[2]) end
	local sent=box.sendTo(p)
	-- Native sendSuiPage returns zero for a failed dispatch. Keep the unused pass in that case.
	if opening and sent and sent~=0 then
		writeScreenPlayData(p,S.screenplayName,"passLine",f.passLine)
		writeScreenPlayData(p,S.screenplayName,"revision",f.revision)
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
	if not id then return end
	local _,rows=C.page(k,id,f)
	local pick=rows and rows[row+1]
	if not pick or pick[2]~=data:getStoredData(tostring(math.floor(row))) then return end
	if pick[3]=="openPass" then
		if id=="yieldConsent" then show(p,o,k,pick[2],true) end
		return
	end
	if pick[3] and not record(p,k,f,pick[3],pick[4]) then return end
	show(p,o,k,pick[2])
end

MorabandHordMenu={}
function MorabandHordMenu:fillObjectMenuResponse(o,menu,p)
	local k=R.identify(p,o)
	if R.posts[k] and R.posts[k].path then LuaObjectMenuResponse(menu):addRadialMenuItem(20,3,"Examine - "..R.posts[k].label) end
end

function MorabandHordMenu:handleObjectMenuSelect(o,p,option)
	if option==20 then
		local k=R.identify(p,o)
		if R.posts[k] and R.posts[k].path then show(p,o,k,"site") end
	end
	return 0
end

MorabandHordHandler=conv_handler:new{}
function MorabandHordHandler:runScreenHandlers(t,p,o,selected,screen)
	if not screen then return screen end
	local function reject() return LuaConversationTemplate(t):getScreen("gone") end
	local k=R.identify(p,o)
	if k~="brek" then return reject() end
	local id=LuaConversationScreen(screen):getScreenID()
	if id=="hello" then
		local copy=LuaConversationScreen(screen):cloneScreen()
		local c=LuaConversationScreen(copy)
		local f=evidence(p)
		local line="I teach footwork. This morning, I'm holding the upper safety line. Can you spare a hand?"
		if f.taught then line=Fifth.reply("brek",f)
		elseif f.drilled then line="I've got the rehearsal. Tell me which lesson I should give the next intake."
		elseif f.scored then line="Orris wants one more beat. I keep looking at that last picture."
		elseif f.bothStudies then line="I can reach his wrist. I can take the point. That's just what he wants me to do."
		elseif f.sheet then line="Bring up the close views. I want to know what they saw in that guard."
		elseif f.bothSafe then line="Tirsa's made me promise to look at the edges of her pictures. I was a good deal happier looking at the middle."
		elseif f.freed then line="Don't let go yet. I want two voices from the landing."
		elseif f.rescue then line="The break is straight ahead. Use the left stair. I'll stay on this end." end
		c:setCustomDialogText(line)
		c:addOption(f.taught and "How are the new hands doing?" or f.drilled and "Let's talk about the fifth beat." or f.bothStudies and "Tell me about the ring." or f.sheet and "Let's look at the contact sheet." or f.bothSafe and "How's the crew?" or "Take the Weight - put me on the line.",k)
		c:addOption("Dead Ground - the second lookout.","watch")
		c:addOption("I Yield - the courtesy lesson.","courtesy")
		c:addOption("Another time.","later")
		return copy
	end
	local conversation=CreatureObject(p):getConversationSession()
	local last=conversation and LuaConversationSession(conversation):getLastConversationScreen()
	if not last or LuaConversationScreen(last):getScreenID()~="hello"
		or LuaConversationScreen(last):getOptionLink(selected)~=id then return reject() end
	if id=="later" then return screen end
	if id=="watch" then show(p,o,k,"ground")
	elseif id=="courtesy" then show(p,o,k,"yieldLesson")
	elseif id==k then show(p,o,k,"site")
	else return reject() end
	return screen
end
