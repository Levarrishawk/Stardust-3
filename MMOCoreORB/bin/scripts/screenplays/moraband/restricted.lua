local Journal=require("managers.quest.journal")
local R=require("screenplays.moraband.restricted_posts")
local D=require("screenplays.moraband.restricted_effects")
local W=require("screenplays.moraband.restricted_sledge")
local I=require("screenplays.moraband.restricted_rooms")
local P=require("screenplays.moraband.restricted_spoil")
local H=require("screenplays.moraband.restricted_hound")
local L=require("screenplays.moraband.restricted_cage")
local M=require("screenplays.moraband.restricted_material")
local Warrant=require("screenplays.moraband.restricted_warrant")
MorabandRestricted=ScreenPlay:new{screenplayName="MorabandRestricted"}
local S=MorabandRestricted
S.start,S.shift=R.start,R.shift
registerScreenPlay(S.screenplayName,true)

local jobs={
	{"effects","Personal Effects","detail",{"bag","repair","drum","located"}},
	{"sledge","The Second Sledge","watchJob",{"load","lookout","tail","intercepted"}},
	{"rooms","Separate Rooms","interviewJob",{"forewoman","driver","interval","authority"}},
	{"spoil","The Spoil Line","spoilJob",{"order","weight","recovered","placed"}},
	{"hound","The Mouth of the Hound","surveyJob",{"ends","throat","prediction","control","finding"}},
	{"cage","When the Cage Comes Up","liftJob",{"orders","brake","junction","landing"}},
	{"material","Restricted Material","hearingJob",{"sequence","terms","signature","returned"}}
}
local window=15332
local marker=Journal.key("mora_restricted_effects")
local watchMarker=Journal.key("mora_restricted_sledge")
local roomMarker=Journal.key("mora_restricted_rooms")
local spoilMarker=Journal.key("mora_restricted_spoil")
local surveyMarker=Journal.key("mora_restricted_hound")
local liftMarker=Journal.key("mora_restricted_cage")
local hearingMarker=Journal.key("mora_restricted_material")
local function get(p,k) return readScreenPlayData(p,S.screenplayName,k) or "" end
local function save(p,k,v) writeScreenPlayData(p,S.screenplayName,k,v) end
local function evidence(p)
	local function read(k) return get(p,k) end
	local f=D.read(read)
	W.read(f,read)
	I.read(f,read)
	P.read(f,read)
	H.read(f,read)
	L.read(f,read)
	M.read(f,read)
	return f
end
local function inProgress(f)
	return f.detail and (not f.located or (f.watchJob and not f.intercepted) or (f.interviewJob and not f.authority)
		or (f.spoilJob and not f.placed) or (f.surveyJob and not f.finding) or (f.liftJob and not f.landing) or (f.hearingJob and not f.returned))
end
local function session(p) return S.screenplayName..":window:"..tostring(SceneObject(p):getObjectID()) end
local function player(p)
	return p and SceneObject(p):isPlayerCreature() and CreatureObject(p):getPlayerObject()
end
local function member(p) return player(p) and CreatureObject(p):isImperial() end

-- ObserverEventType.h is append-only. Older directors export both ends of this
-- four-event block, but omit BHTEFCHANGED and FACTIONCHANGED in between.
local changeEvent=FACTIONCHANGED
if not changeEvent and TUNEDCRYSTAL and SLICED==TUNEDCRYSTAL+3 then changeEvent=SLICED-1 end
local function watch(p)
	if not changeEvent then return false end
	if not hasObserver(changeEvent,S.screenplayName,"membership",p) then
		createObserver(changeEvent,S.screenplayName,"membership",p)
	end
	return hasObserver(changeEvent,S.screenplayName,"membership",p)
end

local function suspend(p)
	local ghost=player(p)
	if not ghost then return end
	deleteData(session(p))
	PlayerObject(ghost):closeSuiWindowType(window)
	if get(p,"detail")~="1" and get(p,"watchJob")~="1" and get(p,"interviewJob")=="" and get(p,"spoilJob")=="" and get(p,"surveyJob")=="" and get(p,"liftJob")=="" and get(p,"hearingJob")=="" then return end
	Journal.clearWaypoint(p,marker)
	Journal.clearWaypoint(p,watchMarker)
	Journal.clearWaypoint(p,roomMarker)
	Journal.clearWaypoint(p,spoilMarker)
	Journal.clearWaypoint(p,surveyMarker)
	Journal.clearWaypoint(p,liftMarker)
	Journal.clearWaypoint(p,hearingMarker)
	for _,job in ipairs(jobs) do
		local key=Journal.key("mora_restricted_"..job[1])
		if Journal.active(p,key) and not Journal.done(p,key) then Journal.abort(p,key,false) end
	end
	if inProgress(evidence(p)) then save(p,"paused","1") end
end

function S:membership(p)
	-- Going on leave changes duty status, but retains Imperial membership.
	if member(p) then return 0 end
	suspend(p)
	return 1
end

local function permitted(p)
	if member(p) then return true end
	suspend(p)
	return false
end

function S:label(p,k)
	if not R.stations[k] or not member(p) then return end
	if get(p,"detail")~="1" then
		if k=="dera" or k=="ct" then return "Ask about a secondment." end
		return
	end
	if get(p,"paused")=="1" then
		if k=="dera" or k=="ct" then return "Resume secondment." end
		return
	end
	local f=evidence(p)
	if f.landing and (k=="nul" or f.hearingJob and M.station(k)) then return "Restricted Material - private account." end
	if f.liftJob and L.station(k) then return "When the Cage Comes Up - lift circuit." end
	if f.surveyJob and H.station(k) then return "The Mouth of the Hound - field circuit." end
	if k=="E" or k=="F" then return end
	if f.spoilJob and P.station(k) then return "The Spoil Line - field circuit." end
	if f.authority and (k=="A" or k=="marda") then return "The Spoil Line - ask Marda." end
	if f.intercepted and I.station(k) then return "Separate Rooms - private line." end
	if k=="schedule" or (R.posts[k] and not f.watchJob) then return end
	if f.watchJob then return "The Second Sledge - private line." end
	if f.located and (k=="ct" or k=="dera") then return "The Second Sledge - ask Dera." end
	return "Personal Effects - private line."
end

local function sync(p,f,quiet)
	if not member(p) or f.paused then return end
	for _,job in ipairs(jobs) do
		local key=Journal.key("mora_restricted_"..job[1])
		if not f[job[3]] and Journal.active(p,key) and not Journal.done(p,key) then
			Journal.abort(p,key,false)
		elseif f[job[3]] and not Journal.done(p,key) and (Journal.active(p,key) or Journal.begin(p,key,not quiet)) then
			local ready=true
			for i,flag in ipairs(job[4]) do
				local n=i-1
				local active=Journal.taskActive(p,key,n)
				local done=Journal.taskDone(p,key,n)
				local open=ready or (job[1]=="effects" and i==3 and f.bag)
					or (job[1]=="rooms" and i==2)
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
	if f.paused or not member(p) then return end
	local function deposit(key,amount,label)
		local c=CreatureObject(p)
		local before=c:getBankCredits()
		if before<=2000000000-amount then
			c:addBankCredits(amount,true)
			if c:getBankCredits()==before+amount then
				save(p,key,tostring(amount))
				c:sendSystemMessage(label.." deposited.")
				return true
			end
		end
		c:sendSystemMessage(label.." due. Make room in your bank and return to Dera or CT-212.")
		return false
	end
	if f.located and not f.paid then f.paid=deposit("paidEffects",7500,"Personal Effects - 7,500 credits") end
	if f.intercepted and not f.watchPaid then f.watchPaid=deposit("paidSledge",10000,"The Second Sledge - 10,000 credits") end
	if f.authority and not f.roomPaid then f.roomPaid=deposit("paidRooms",10000,"Separate Rooms - 10,000 credits") end
	if f.placed and not f.spoilPaid then f.spoilPaid=deposit("paidSpoil",10000,"The Spoil Line - 10,000 credits") end
	if f.finding and not f.surveyPaid then f.surveyPaid=deposit("paidHound",12500,"The Mouth of the Hound - 12,500 credits") end
	if f.landing and not f.liftPaid then f.liftPaid=deposit("paidCage",15000,"When the Cage Comes Up - 15,000 credits") end
	if f.returned then
		if not f.fee then f.fee=deposit("paidMaterial",10000,"Restricted Material - 10,000 credits") end
		if not f.bonus then f.bonus=deposit("paidWarrant",25000,"Secondment complete - 25,000 credits") end
		Warrant.title(p,f)
	end
end

local function guide(p,f)
	if not f.detail or not member(p) then return end
	if f.located then Journal.clearWaypoint(p,marker) end
	if not f.watchJob or f.intercepted then Journal.clearWaypoint(p,watchMarker) end
	if not f.interviewJob or f.authority then Journal.clearWaypoint(p,roomMarker) end
	if not f.spoilJob or f.placed then Journal.clearWaypoint(p,spoilMarker) end
	if not f.surveyJob or f.finding then Journal.clearWaypoint(p,surveyMarker) end
	if not f.liftJob or f.landing then Journal.clearWaypoint(p,liftMarker) end
	if not f.hearingJob then Journal.clearWaypoint(p,hearingMarker) end
	local key=f.hearingJob and hearingMarker or f.liftJob and liftMarker or f.surveyJob and surveyMarker or f.spoilJob and spoilMarker or f.interviewJob and roomMarker or f.watchJob and watchMarker or marker
	if f.guide=="off" or f.paused or not inProgress(f) then
		Journal.clearWaypoint(p,key)
		return
	end
	local x,y,label=-1733,-669,"Transport desk"
	if f.guide=="field" then
		if f.hearingJob then x,y,label=-1753,-681,"Repository north door"
		elseif f.liftJob or f.surveyJob then
			local post=R.posts[f.liftJob and L.destination(f) or H.destination(f)]
			x,y,label=post.x,post.y,post.label
		elseif f.spoilJob then
			local site=P.destination(f)
			if site=="ista" then x,y,label=R.crew.ista[1],R.crew.ista[2],"Brake flag"
			else
				local post=R.posts[site]
				x,y,label=post.x,post.y,post.label
			end
		elseif f.watchJob and not f.interviewJob then
			local post=R.posts[W.destination(f)]
			if post then x,y,label=post.x,post.y,post.label end
		else x,y,label=-1753,-681,"Repository north door" end
	end
	local h=getWorldFloor(x,y,"moraband")
	local title=jobs[f.hearingJob and 7 or f.liftJob and 6 or f.surveyJob and 5 or f.spoilJob and 4 or f.interviewJob and 3 or f.watchJob and 2 or 1][2]
	if not h or h==0 or not Journal.waypoint(p,key,"moraband",x,h,y,label,title) then
		CreatureObject(p):sendSystemMessage(label.." at "..x..", "..y..".")
	end
end

function S:playerLoggedIn(p)
	if not player(p) or not isZoneEnabled("moraband") then return end
	deleteData(session(p))
	if get(p,"detail")~="1" then
		if get(p,"watchJob")=="1" or get(p,"interviewJob")~="" or get(p,"spoilJob")~="" or get(p,"surveyJob")~="" or get(p,"liftJob")~="" or get(p,"hearingJob")~="" then suspend(p) end
		return
	end
	if not permitted(p) then return end
	local f=evidence(p)
	if f.paused then return end
	if inProgress(f) and not watch(p) then suspend(p) return end
	sync(p,f,true)
	settle(p,f)
	guide(p,f)
end

local function method(p)
	if readScreenPlayData(p,"MorabandMinistry","stage")=="7" then
		local ending=readScreenPlayData(p,"MorabandMinistry","ending")
		if ending=="seal" then return "index" end
		if ending=="release" then return "cadence" end
	end
	return "local"
end

local function record(p,f,c)
	if not permitted(p) or f.returned then return end
	if not f.detail then
		if not c.detail then return end
		-- A new assignment never inherits evidence from an orphaned save.
		for _,k in ipairs({"left","right","bag","method","repair","stubs","bin","drum","ration","located","paused"}) do
			if get(p,k)~="" then save(p,k,"") end
		end
	elseif f.paused and c.paused~="" then return end
	if c.located and not f.ration then return end
	if c.watchJob and (not f.located or f.watchJob) then return end
	if c.intercepted and (not f.receipts or c.intercepted~=f.lookout.."/"..f.tail) then return end
	local function clear(k)
		if get(p,k)~="" then save(p,k,"") end
	end
	if not I.prepare(p,f,c,clear) or not P.prepare(p,f,c,clear) or not H.prepare(p,f,c,clear) or not L.prepare(f,c,clear)
		or not M.prepare(f,c,clear) then return end
	-- Old saves only have a signed first report. An offer is never an acceptance.
	local invalidate=c.watchJob or c.located or c.detail
	for _,k in ipairs(W.keys) do
		-- The three inspection marks may arrive in any order. A retaken reading
		-- must never bring back a later decision or signature from an invalid save.
		if k=="load" and (c.neck or c.strap or c.mass) then invalidate=true end
		if invalidate and get(p,k)~="" then save(p,k,"") end
		if c[k] and k~="neck" and k~="strap" and k~="mass" and k~="aim" then invalidate=true end
	end
	for k,v in pairs(c) do save(p,k,k=="method" and method(p) or v) end
	save(p,"revision",tostring((tonumber(f.revision) or 0)+1))
	local now=evidence(p)
	sync(p,now)
	if c.located or c.intercepted or c.authority or c.placed or c.finding or c.landing or c.returned or c.paused then settle(p,now) end
	if c.detail or c.paused or c.guide or c.located or c.watchJob or c.sample or c.load or c.lookout or c.tail or c.intercepted
		or c.interviewJob or c.authority or c.spoilJob or c.loads or c.recovered or c.spot62 or c.placed
		or c.surveyJob or c.upperCut or c.lowerCut or c.finding
		or c.liftJob or c.orders or c.liftSignal or c.landing
		or c.hearingJob or c.signature or c.returned then
		guide(p,now)
	end
	return now
end

local function onLine(id,f)
	return id=="spoil" or id:sub(1,3)=="tip" or (id=="case" and f.spoilJob)
end

local function onSurvey(id,f)
	return id=="hound" or id:sub(1,3)=="cut" or (id=="case" and f.surveyJob)
end

local function onLift(id,f)
	return id=="cage" or id:sub(1,4)=="lift" or (id=="case" and f.liftJob)
end

local function liftLink(rows,f)
	table.insert(rows,1,f.liftJob and {"Return to the lift circuit.","cage"} or {"Ask Ista about the witnessed run.","liftOffer"})
end

local function onHearing(id,f)
	return id:sub(1,3)=="mat" and f.landing or (id=="case" and f.hearingJob)
end

local function page(p,k,id,f)
	if not f.paused and onHearing(id,f) then
		if id=="matPiece" and M.desk(k) then return Warrant.inspect(p,f) end
		return M.page(p,k,id=="case" and "material" or id,f)
	end
	if not f.paused and onLift(id,f) then
		local text,rows,plate=L.page(k,id=="case" and "cage" or id,f)
		if text and f.landing and (id=="cage" or id=="liftReceipt") then
			if M.desk(k) then
				table.insert(rows,1,f.hearingJob and {"Return to the private account.","material"} or {"Ask Nul about the boots.","matOffer"})
			elseif not f.hearingJob then
				text=text.."\n\nSee Nul in Security 14 or call either Outpost desk about the boots."
			end
		end
		return text,rows,plate
	end
	if not f.paused and onSurvey(id,f) then
		local text,rows,plate=H.page(p,k,id=="case" and "hound" or id,f)
		if text and f.finding and (id=="hound" or id=="cutOrders") then liftLink(rows,f) end
		return text,rows,plate
	end
	if not f.paused and onLine(id,f) then
		local text,rows,plate=P.page(k,id=="case" and "spoil" or id,f)
		if text and f.placed and (id=="spoil" or id=="tipFiled") then
			if H.station(k) then
				table.insert(rows,1,f.surveyJob and {"Return to the survey.","hound"} or {"Hear Drail's survey offer.","cutOffer"})
			elseif f.finding and L.station(k) then
				liftLink(rows,f)
			elseif not f.finding then
				text=text.."\n\nContact Ista, A or either Outpost desk about the survey."
			end
		end
		return text,rows,plate
	end
	if not f.paused and I.station(k) and (f.interviewJob or id=="rOffer") then
		if id=="sReview" then
			local report=W.page(k,id,f)
			return report,{{"Return to the switchboard.","rooms"}}
		end
		local room=(id=="case" or id=="watch") and "rooms" or id
		local text,rows=I.page(p,room,f)
		if text and f.authority and (room=="rooms" or room=="rSource") then
			if P.offer(k) then
				if f.spoilJob then table.insert(rows,1,{"Return to the field circuit.","spoil"})
				else table.insert(rows,1,{"Ask Marda about the retired carriers.","tipOffer"}) end
			elseif not f.spoilJob then
				text=text.."\n\nAsk Marda at A or either Outpost desk about the carriers."
			end
		end
		return text,rows
	end
	if not f.paused and (f.watchJob or id=="sOffer") then
		local text,rows,plate=W.page(k,id=="case" and "watch" or id,f)
		if text and f.intercepted and (id=="watch" or id=="sFiled") then
			if I.station(k) then
				table.insert(rows,1,{"Ask Nul for two lines.","rOffer"})
			elseif not f.interviewJob then
				text=text.."\n\nAsk for Nul's lines at Security 14, Review 17 or either Outpost desk."
			end
		end
		return text,rows,plate
	end
	local text,rows=D.page(k,id,f)
	if text and f.located and not f.paused and (k=="dera" or k=="ct") then
		table.insert(rows,1,{"Ask about the next collection.","sOffer"})
	end
	return text,rows
end

local function show(p,o,k,id,f)
	if not permitted(p) then return end
	local text,rows,plate=page(p,k,id,f)
	if not text or #rows>16 then return end
	PlayerObject(CreatureObject(p):getPlayerObject()):closeSuiWindowType(window)
	local serial=S.screenplayName..":serial"
	local ticket=readData(serial)+1
	writeData(serial,ticket)
	writeData(session(p),ticket)
	local box=SuiListBox.new(S.screenplayName,"inspect")
	box.setWindowType(window)
	box.setTargetNetworkId(SceneObject(o):getObjectID())
	box.setForceCloseDistance(k=="ct" and 7 or (R.crew[k] or R.posts[k]) and 5 or 4)
	box.setStoredData("owner",tostring(SceneObject(p):getObjectID()))
	box.setStoredData("ticket",tostring(ticket))
	box.setStoredData("site",k)
	box.setStoredData("page",id)
	box.setStoredData("revision",f.revision)
	box.setStoredData("trial",f.testStamp or "")
	box.setStoredData("destination",f.liftDraft or "")
	box.setStoredData("statement",f.closing or "")
	box.setProperty("","Size","590,495")
	local lift=onLift(id,f)
	local survey=onSurvey(id,f)
	local field=onLine(id,f)
	if plate then W.plate(box,plate,lift and "ui_mora_cage" or survey and "ui_mora_hound" or field and "ui_mora_tip" or nil) end
	local interview=I.station(k) and (f.interviewJob or id=="rOffer")
	box.setTitle(jobs[onHearing(id,f) and 7 or lift and 6 or survey and 5 or field and 4 or interview and 3 or (f.watchJob or id=="sOffer") and 2 or 1][2].." - "..R.stations[k])
	box.setPrompt(text)
	for _,row in ipairs(rows) do box.add(row[1],row[2]) end
	local sent=box.sendTo(p)
	if not sent or sent==0 then deleteData(session(p)) end
end

function S:open(p,o)
	local k=R.identify(p,o)
	if not k or not permitted(p) or not self:label(p,k) or CreatureObject(p):isInCombat() then return end
	if not watch(p) then
		CreatureObject(p):sendSystemMessage("The transport line is unavailable.")
		return
	end
	local f=evidence(p)
	sync(p,f,true)
	if k=="ct" or k=="dera" then settle(p,f) end
	guide(p,f)
	local id=not f.detail and "intro" or f.paused and "resume" or f.watchJob and "watch" or "case"
	if not f.paused and f.hearingJob and M.station(k) then id="material"
	elseif not f.paused and f.landing and k=="nul" then id="matOffer"
	elseif not f.paused and f.liftJob and L.station(k) then id="cage"
	elseif not f.paused and f.surveyJob and H.station(k) then id="hound"
	elseif not f.paused and f.spoilJob and P.station(k) then id="spoil"
	elseif not f.paused and f.authority and (k=="A" or k=="marda") then id="tipOffer"
	elseif f.intercepted and not f.paused and I.station(k) then
		if f.interviewJob then id="rooms"
		elseif k=="nul" or k=="schedule" then id="rOffer" end
	end
	show(p,o,k,id,f)
end

function S:inspect(p,sui,event,row)
	if not sui or not player(p) or not permitted(p) then return end
	local raw=LuaSuiBoxPage(sui):getSuiPageData()
	if not raw then return end
	local data=LuaSuiPageData(raw)
	local ticket=readData(session(p))
	if ticket==0 or data:getStoredData("ticket")~=tostring(ticket)
		or data:getStoredData("owner")~=tostring(SceneObject(p):getObjectID()) then return end
	deleteData(session(p))
	row=tonumber(row)
	if tonumber(event)~=0 or not row or row<0 or row>15 or row~=math.floor(row) then return end
	local o=getSceneObject(data:getTargetNetworkId())
	local k=R.identify(p,o)
	if not k or k~=data:getStoredData("site") or CreatureObject(p):isInCombat() or not self:label(p,k) then return end
	local f=evidence(p)
	if data:getStoredData("revision")~=f.revision or (data:getStoredData("trial") or "")~=(f.testStamp or "")
		or (data:getStoredData("destination") or "")~=(f.liftDraft or "")
		or (data:getStoredData("statement") or "")~=(f.closing or "") then return end
	local current=data:getStoredData("page")
	local target=data:getStoredData(tostring(math.floor(row)))
	if (current=="matQuiet" or current=="matQuestion" and target=="matQuiet")
		and not CreatureObject(p):hasSkill("force_title_jedi_novice") then
		show(p,o,k,"matQuestion",f)
		return
	end
	local _,rows=page(p,k,current,f)
	local pick=rows and rows[row+1]
	if not pick or pick[2]~=target or pick[2]=="exit" then return end
	if pick[3] and pick[3].claimHound and current=="matPiece" and M.desk(k) then
		Warrant.claim(p,f,save)
		f=evidence(p)
	elseif pick[3] then f=record(p,f,pick[3]) end
	if f then show(p,o,k,pick[2],f) end
end

MorabandRestrictedMenu={}
function MorabandRestrictedMenu:fillObjectMenuResponse(o,menu,p)
	local k=R.identify(p,o)
	if R.posts[k] and S:label(p,k) then LuaObjectMenuResponse(menu):addRadialMenuItem(20,3,"Inspect - "..R.stations[k]) end
end
function MorabandRestrictedMenu:handleObjectMenuSelect(o,p,option)
	if option==20 then
		local k=R.identify(p,o)
		if R.posts[k] and S:label(p,k) then S:open(p,o) end
	end
	return 0
end

MorabandRestrictedHandler=conv_handler:new{}
function MorabandRestrictedHandler:runScreenHandlers(t,p,o,selected,screen)
	if not screen then return screen end
	local function reject() return LuaConversationTemplate(t):getScreen("gone") end
	local k=R.identify(p,o)
	local d=R.crew[k]
	if not d then return reject() end
	local id=LuaConversationScreen(screen):getScreenID()
	if id=="hello" then
		local copy=LuaConversationScreen(screen):cloneScreen()
		local c=LuaConversationScreen(copy)
		c:setCustomDialogText(d[4].." / "..d[5])
		local label=S:label(p,k)
		if label then c:addOption(label,"desk") end
		c:addOption(d[6],d[7])
		c:addOption("Another time.","leave")
		return copy
	end
	local talk=CreatureObject(p):getConversationSession()
	local last=talk and LuaConversationSession(talk):getLastConversationScreen()
	if not last or LuaConversationScreen(last):getScreenID()~="hello"
		or LuaConversationScreen(last):getOptionLink(selected)~=id then return reject() end
	if id=="leave" or id==d[7] then return screen end
	if id~="desk" or not S:label(p,k) then return reject() end
	S:open(p,o)
	return screen
end
