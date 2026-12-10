-- In Good Hands. One acceptance per character and UTC hour. Only the
-- choices on offer expire. Accepted work stays on the character's ledger.
RebelWork=ScreenPlay:new {screenplayName="RebelWork"}
registerScreenPlay("RebelWork",true)
local S,sp,file=RebelWork,"RebelWork","RebelAntiquities"
local J=require("managers.quest.journal")
local jobs=require("themepark.rebel.rael_assignments")
local window=15294
local function get(p,k) return readScreenPlayData(p,file,k) end
local function put(p,k,v) writeScreenPlayData(p,file,k,tostring(v)) end
local function num(p,k) return tonumber(get(p,k)) or 0 end
local function now() return math.floor(getTimestampMilli()/1000) end
local function hour() return math.floor(now()/3600) end
local function oid(o) return SceneObject(o):getObjectID() end
local function tell(p,s) CreatureObject(p):sendSystemMessage(s) end
local function contact(p)
	local k=get(p,"galleryContact")
	if k=="eri" or k=="kleya" then return k end
	return get(p,"galleryKey")=="keep" and "kleya" or "eri"
end
local function active(p) return num(p,"workJob"),num(p,"workStep") end
local function eligible(p)
	if not p or not SceneObject(p):isPlayerCreature() then return false end
	local g=CreatureObject(p):getPlayerObject()
	return g and PlayerObject(g):isOnline() and CreatureObject(p):getFaction()==FACTIONREBEL
		and RebelEpilogue:finished(p) and not RebelPassenger:instance(p)
end
local function fit(p) return eligible(p) and not CreatureObject(p):isDead() and not CreatureObject(p):isIncapacitated() end
local function here(o,c,z)
	return o and SceneObject(o):getParentID()==c and SceneObject(o):getZoneName()==(z or "coruscant")
end
-- Cell parent and walk-up waypoint. World posts use their actual coordinates.
local rooms={
	[37002117]={37002116,-2014,40,-23,"Galactic Antiquities"},
	[1493977000]={1493973107,3269,0,2628,"The Last Shift"},
	[1493982001]={1493973104,3378,0,2717,"Cable Court laundry"},
	[1493982003]={1493973104,3378,0,2717,"Cable Court maintenance"},
	[1493983001]={1493973111,3443,0,2421,"Old Company Housing rent office"},
	[1493983004]={1493973111,3443,0,2421,"Vacant flat"},
	[37002622]={37000565,-1954,40,-169,"Dewback Inn"},
	[37000976]={37000967,-5816,0,-4921,"Level 1312 cantina"},
	[35791592]={35791584,221,6,-2843,"Hotel meeting room"}
}
local posts={
	kleya={37002117}, eri={1493977000,2.05,.035,11.07,58},
	pilot={0,-162.6,40,3221.2,145}, cook={0,-157.3,40,3221.8,-85}, tailor={0,-153.7,40,3221.3,-54},
	mender={1493982001,-17.15,.035,7.6,63}, son={1493982003,24.7,.035,5.7,-74},
	tenant={1493983001,-23.95,.035,7.1,-68}, rigger={1493983004,16.65,.035,-1.87,-128},
	buyer={37002622,10.2,.04,5.5,105}, dealer={37002622,13.8,.04,6.15,-125},
	loader={0,3146.9,0,3115.1,114}, agent={0,3187.6,0,3185.4,155},
	vendor={0,3413.7,0,2484.3,-82}, collector={0,3408.3,0,2545.9,92}, runner={0,3408.5,0,2517.25,104},
	registrar={0,218,6,-2844,-68,"chandrila"}, parent={0,212,6,-2842.9,149,"chandrila"},
	crew={35791592,-6.42,1.6,-9.92,145,"chandrila"}, valuator={37000976,-7.8,-.895,21.1,95}
}
local function name(k) return k=="kleya" and "crsc_rael_kleya" or "crsc_rael_work_"..k end
local function key(k) return k=="kleya" and "RebelAppraisal:kleya" or sp..":"..k end
local function actor(o,t)
	return o and SceneObject(o):isAiAgent() and AiAgent(o):getCreatureTemplateName()==t
end
local function post(k)
	local d=posts[k]
	if not d then return end
	local o=getSceneObject(readData(key(k)))
	if here(o,d[1],d[6]) and actor(o,name(k)) and not CreatureObject(o):isDead() then return o end
end
function S:staff(_,run)
	if tonumber(run)~=readData(key("run")) then return end
	for k,d in pairs(posts) do
		local z=d[6] or "coruscant"
		if isZoneEnabled(z) and not post(k) then
			local cell=d[1]~=0 and getSceneObject(d[1])
			if d[1]==0 or (cell and SceneObject(cell):isCellObject() and here(cell,rooms[d[1]][1],z)) then
				if k=="kleya" then RebelAppraisal:start()
				else
					local o=spawnMobile(z,name(k),0,d[2],d[3],d[4],d[5],d[1])
					if o then
						AiAgent(o):addObjectFlag(AI_STATIONARY)
						writeData(key(k),oid(o))
					else printLuaError(sp..": missing "..k) end
				end
			end
		end
	end
	createEvent(60000,sp,"staff",nil,run)
end
function S:start()
	local n=readData(key("run"))+1
	writeData(key("run"),n)
	self:staff(nil,tostring(n))
end
local function who(p,j,n)
	local d=jobs[j] and jobs[j].steps[n]
	if d then return d.who=="contact" and contact(p) or d.who end
end
local function sync(p)
	local j,n=active(p)
	local k=who(p,j,n)
	if not k then return end
	local job,d=jobs[j],posts[k]
	local q=J.key(job.key)
	if not J.active(p,q) then J.regrant(p,q,false) end
	RebelAppraisal.record(p,q,n-1,#job.steps)
	local r=rooms[d[1]]
	local x,h,y=d[2],d[3],d[4]
	if r then x,h,y=r[2],r[3],r[4] end
	local step=job.steps[n]
	local hint=step.hint
	if step.who=="contact" then
		hint=k=="kleya" and "Return to Kleya at Galactic Antiquities for your fee." or "Return to Eri at the Last Shift in Company Rows for your fee."
	end
	J.waypoint(p,q,d[6] or "coruscant",x,h,y,(r and r[5].." - " or "")..step.title,hint)
	tell(p,step.title..". "..hint)
end
local function advance(p)
	put(p,"workStep",num(p,"workStep")+1)
	sync(p)
end

-- An issued parcel is unique even if the player banks it or loses it.
local parcel="object/tangible/loot/misc/crsc_rael_work_parcel.iff"
local loads={
	[2]={1,"Eri's Mended Coat"},[3]={2,"Dena's Door Strip"},[8]={1,"Galactic Antiquities - Transit Die"}
}
local function carried(p,j,issue)
	local bag=CreatureObject(p):getSlottedObject("inventory")
	if not bag then return end
	local o=getSceneObject(num(p,"workParcel"))
	if o then
		if SceneObject(o):getTemplateObjectPath()==parcel and SceneObject(o):isASubChildOf(bag) then return o end
		tell(p,"Bring the original parcel back from storage.") return
	end
	if not issue then tell(p,"Return to the person who packed it for a replacement.") return end
	if not SceneObject(bag):isContainerFullRecursive() then o=giveItem(bag,parcel,-1) end
	if not o then tell(p,"Free one slot in your pack and try again.") return end
	put(p,"workParcel",oid(o))
	SceneObject(o):setCustomObjectName(loads[j][2])
	return o
end
local function surrender(p,o)
	SceneObject(o):destroyObjectFromWorld()
	SceneObject(o):destroyObjectFromDatabase()
	put(p,"workParcel","")
end

-- The yard team belongs to this acceptance, never to the shared quest giver.
local function crew(pid) return sp..":yard:"..pid..":" end
local agent="crsc_rael_receipt_agent"
local function release(pid)
	local prefix=crew(pid)
	deleteData(prefix.."token")
	for i=1,3 do
		local id=readData(prefix..i)
		local o=id~=0 and getSceneObject(id)
		deleteData(prefix..i) deleteData(prefix.."down"..i)
		if id~=0 then deleteData(key("owner"..id)) end
		if actor(o,i==3 and name("escort") or agent) and not CreatureObject(o):isDead() then
			if i==3 then AiAgent(o):setFollowObject(nil) end
			SceneObject(o):destroyObjectFromWorld()
		end
	end
end
local function watch(p)
	local run=readData(key("sequence"))+1
	writeData(key("sequence"),run)
	local pid=oid(p)
	writeData(crew(pid).."token",run)
	createEvent(3000,sp,"yard",nil,pid..":"..run)
end
function S:fallen(o)
	if not o then return 1 end
	local id=oid(o)
	local pid=readData(key("owner"..id))
	if pid~=0 then
		local prefix=crew(pid)
		for i=1,2 do
			if readData(prefix..i)==id then writeData(prefix.."down"..i,1) end
		end
	end
	return 1
end
local function fight(p)
	local pid=oid(p)
	local prefix=crew(pid)
	if readData(prefix.."token")~=0 then tell(p,"Keep the recovery detail away from the scales.") return end
	for i,x in ipairs({3152,3155}) do
		local o=spawnMobile("coruscant",agent,0,x,0,3116-i*3,-70,0)
		if not actor(o,agent) then
			release(pid) tell(p,"Regroup with Jor and try again.") return
		end
		writeData(prefix..i,oid(o)) writeData(key("owner"..oid(o)),pid)
		createObserver(OBJECTDESTRUCTION,sp,"fallen",o)
		CreatureObject(o):engageCombat(p)
	end
	watch(p)
end
local function follower(p)
	local o=getSceneObject(readData(crew(oid(p)).."3"))
	if not here(o,0) or not actor(o,name("escort")) or CreatureObject(o):isDead() then return end
	local t=AiAgent(o):getFollowObject()
	if t and oid(t)==oid(p) then return o end
end
local function escort(p)
	local pid=oid(p)
	release(pid)
	local o=spawnMobile("coruscant",name("escort"),0,3148,0,3116,24,0)
	if not o then tell(p,"Jor is looking for his tools. Speak to him at the scales again.") return end
	local ai=AiAgent(o)
	ai:removeObjectFlag(AI_STATIONARY)
	ai:addObjectFlag(AI_NOAIAGGRO) ai:addObjectFlag(AI_FOLLOW) ai:addObjectFlag(AI_ESCORT)
	ai:setFollowObject(p) ai:setMovementState(AI_FOLLOWING) ai:setAITemplate() ai:executeBehavior()
	writeData(crew(pid).."3",oid(o))
	watch(p)
end
function S:yard(_,token)
	local a,b=string.match(token,"^(%d+):(%d+)$")
	local pid=tonumber(a)
	if not pid then return end
	local prefix=crew(pid)
	if readData(prefix.."token")~=tonumber(b) then return end
	local p=getSceneObject(pid)
	if not here(p,0) or not fit(p) then release(pid) return end
	local j,n=active(p)
	if j~=5 or (n~=2 and n~=3) then release(pid) return end
	local function reset()
		release(pid)
		tell(p,"Jor has gone back to the scales. Regroup there to resume your shift.")
	end
	if n==2 then
		local loader=post("loader")
		if not loader or SceneObject(p):getDistanceTo(loader)>38 then return reset() end
		local down=0
		for i=1,2 do
			local o=getSceneObject(readData(prefix..i))
			if readData(prefix.."down"..i)==1 or (actor(o,agent) and CreatureObject(o):isDead()) then
				writeData(prefix.."down"..i,1)
				down=down+1
			elseif not actor(o,agent) or not here(o,0) or SceneObject(o):getDistanceTo(loader)>52 then return reset() end
		end
		if down==2 then
			advance(p)
			escort(p)
			return
		end
	else
		local o=follower(p)
		if not o or SceneObject(p):getDistanceTo(o)>30 then return reset() end
	end
	createEvent(3000,sp,"yard",nil,token)
end

local function offers(h)
	local a=h%4+1
	return a,a+4
end
local function available(p,h)
	return num(p,"workJob")==0 and get(p,"workHour")~=tostring(h)
end
local function start(p,j,h)
	local a,b=offers(h)
	if h~=hour() or not available(p,h) or (j~=a and j~=b) then
		tell(p,"Those slips have expired. Ask for the current pair.") return
	end
	if not J.regrant(p,J.key(jobs[j].key),true) then tell(p,"The journal is unavailable. Ask for the slips again.") return end
	put(p,"workIntro",1) put(p,"workHour",h) put(p,"workJob",j) put(p,"workStep",1)
	put(p,"workParcel","")
	sync(p)
end
local function close(p,j,paid)
	local job=jobs[j]
	local q=J.key(job.key)
	local stamp=get(p,"workHour")
	if paid and (stamp=="" or get(p,"workPaid")==stamp) then return end
	if j==5 then release(oid(p)) end
	put(p,"workJob",0) put(p,"workStep",0) put(p,"workPage","")
	J.clearWaypoint(p,q)
	if paid then
		put(p,"workPaid",stamp)
		CreatureObject(p):addBankCredits(10000,true)
		RebelAppraisal.record(p,q,#job.steps,#job.steps)
		tell(p,job.title.." complete. 10,000 credits deposited in your bank.")
	else
		J.abort(p,q,false)
		tell(p,"Slip returned unpaid. You can take another when the offers rotate.")
	end
end
local function purpose(p,k)
	local j,n=active(p)
	if k=="loader" and j==5 and n==3 then return "escort" end
	local load=loads[j]
	if load and n>load[1] and n<#jobs[j].steps and k==who(p,j,load[1]) and not getSceneObject(num(p,"workParcel")) then return "replace" end
	if k==who(p,j,n) then return "step" end
	if k==contact(p) then return j==0 and "offer" or "status" end
end
local function near(p,o,k)
	local d=posts[k]
	local target=post(k)
	return d and target and o and oid(o)==oid(target) and here(p,d[1],d[6]) and fit(p) and SceneObject(p):getDistanceTo(o)<=4
end
local function show(p,o,k,mode,title,text,choices)
	PlayerObject(CreatureObject(p):getPlayerObject()):closeSuiWindowType(window)
	local box=SuiListBox.new(sp,"answer")
	box.setTitle(title) box.setPrompt(text)
	for i,v in ipairs(choices) do box.add(v[1],v[2] or tostring(i)) end
	box.setWindowType(window) box.setForceCloseDistance(4) box.setTargetNetworkId(oid(o))
	box.setStoredData("owner",tostring(oid(p))) box.setStoredData("role",k)
	box.setStoredData("mode",mode) box.setStoredData("hour",tostring(hour()))
	box.setStoredData("job",tostring(num(p,"workJob"))) box.setStoredData("step",tostring(num(p,"workStep")))
	box.setStoredData("stamp",tostring(num(p,"workHour"))) box.setStoredData("until",tostring(now()+180))
	box.setProperty("","Size","690,570")
	box.setOkButtonText("Continue") box.setCancelButtonText("Step away")
	put(p,"workPage",box.sendTo(p) or "")
end
local function dialogue(p,line)
	local text=line:gsub("{nima}",get(p,"nimaRole")=="cover" and "Nima's still working. I'll slip them under her caf tray." or "Nima went home. I take her shopping up each night.")
	text=text:gsub("{cavo}",get(p,"cavoDecision")=="passage" and "The new clerk sent this after Cavo took passage." or "Cavo sent this in the binding of a catalogue.")
	return (text:gsub("{remedy}",num(p,"workHour")%3==0 and "I need the money for their fare. I'll have the refund." or "Tell him to bring his tools. Class starts at first bell."))
end
local function open(p,o,k)
	if not near(p,o,k) then return end
	local mode=purpose(p,k)
	if not mode then return end
	local j,n=active(p)
	local job=jobs[j]
	if mode=="offer" then
		local h=hour()
		if not available(p,h) then
			tell(p,"You've had this hour's slip. The next pair arrives in "..math.ceil((3600-now()%3600)/60).." min.") return
		end
		local a,b=offers(h)
		local intro=k=="kleya" and "KLEYA   Pick one. If I give you both he'll think I can't count." or "ERI   I can put one of these on your chit. Your choice."
		return show(p,o,k,mode,"Galactic Antiquities   /   Open accounts",intro.."\n\n"..jobs[a].title.."   /   "..jobs[a].brief.."\n\n"..jobs[b].title.."   /   "..jobs[b].brief.."\n\n10,000 credits on return. Choose one this hour. Accepted work has no deadline.",{{jobs[a].title,tostring(a)},{jobs[b].title,tostring(b)}})
	elseif mode=="replace" then
		return show(p,o,k,mode,job.title,"[A replacement has come back from the lost property desk.]",{{"Collect the parcel."}})
	elseif mode=="escort" then
		return show(p,o,k,mode,job.title,"JOR   I'll stay on your heels this time.",{{"Walk to the shuttle ramp with me."}})
	elseif mode=="status" then
		return show(p,o,k,mode,job.title,job.steps[n].hint,{{"Mark the next stop again."},{"Return this job without payment."}})
	end
	local step=job.steps[n]
	local choices={}
	for i,v in ipairs(step.answers) do choices[i]={v[1]} end
	local line=dialogue(p,step.line)
	if k==contact(p) and n<#job.steps then choices[#choices+1]={"Return this job without payment.","cancel"} end
	if n==#job.steps then line=(k=="kleya" and "KLEYA   " or "ERI   ")..line end
	show(p,o,k,mode,job.title.."   /   "..step.title,line,choices)
end
function S:answer(p,sui,event,row)
	if not p or not sui or not SceneObject(p):isPlayerCreature() then return end
	local raw=LuaSuiBoxPage(sui):getSuiPageData()
	if not raw then return end
	local page=LuaSuiPageData(raw)
	local function field(k) return page:getStoredData(k) end
	if field("owner")~=tostring(oid(p)) or page:getPageId()~=num(p,"workPage") then return end
	put(p,"workPage","")
	local i=tonumber(row)
	if tonumber(event)~=0 or not i or i<0 or i>2 or math.floor(i)~=i or now()>tonumber(field("until")) then return end
	local o,k=getSceneObject(page:getTargetNetworkId()),field("role")
	if tonumber(field("job"))~=num(p,"workJob") or tonumber(field("step"))~=num(p,"workStep") or tonumber(field("stamp"))~=num(p,"workHour") or not near(p,o,k) then return end
	local j,n=active(p)
	local mode=field("mode")
	local value=field(tostring(math.floor(i)))
	local pick=tonumber(value)
	local cancelStep=purpose(p,k)=="step" and k==contact(p) and jobs[j] and n<#jobs[j].steps
	if cancelStep and mode=="step" and value=="cancel" then pick=-1 end
	if not pick or (mode=="cancel" and not cancelStep and purpose(p,k)~="status") or (mode~="cancel" and mode~=purpose(p,k)) then return end
	if mode=="offer" then return start(p,pick,tonumber(field("hour"))) end
	if mode=="status" or (mode=="step" and pick==-1) then
		if pick==1 then return sync(p) end
		return show(p,o,k,"cancel",jobs[j].title,"Return your slip and any parcel without payment? The other job in this pair will remain unavailable until the next hour.",{{"Yes, release the job."}})
	end
	if mode=="cancel" then
		if getSceneObject(num(p,"workParcel")) then
			local item=carried(p,j,false)
			if not item then return end
			surrender(p,item)
		end
		return close(p,j,false)
	end
	if mode=="replace" then
		if carried(p,j,true) then sync(p) end
		return
	end
	if mode=="escort" then return escort(p) end
	local steps=jobs[j].steps
	local answer=steps[n].answers[pick]
	if not answer then return end
	if answer[2] then tell(p,answer[2]) return end
	if n==#steps then return close(p,j,true) end
	local load=loads[j]
	if load and n>=load[1] then
		local item=carried(p,j,n==load[1])
		if not item then return end
		if n==#steps-1 then surrender(p,item) end
	end
	if j==5 then
		if n==1 then advance(p) fight(p) return end
		if n==2 then fight(p) return end
		local buddy=follower(p)
		if not buddy or SceneObject(o):getDistanceTo(buddy)>8 then
			tell(p,"Wait for Jor, or pick him up again at the freight scales.") return
		end
		release(oid(p))
		tell(p,"Jor climbs the ramp. The agent closes the passenger list.")
	end
	advance(p)
end

local function previous(p)
	local session=CreatureObject(p):getConversationSession()
	local screen=session and LuaConversationSession(session):getLastConversationScreen()
	return screen and LuaConversationScreen(screen):getScreenID()
end
function S:kleya(p,o,screen)
	if not near(p,o,"kleya") or not purpose(p,"kleya") then return end
	local id=LuaConversationScreen(screen):getScreenID()
	if id=="hello" then
		local result=LuaConversationScreen(screen):cloneScreen()
		LuaConversationScreen(result):addOption("Can I see the private ledger?","work_ledger")
		return result
	end
	if id=="work_ledger" and previous(p)=="hello" then open(p,o,"kleya") return screen end
end
RaelWorkHandler=conv_handler:new {}
local function greeting(p,o)
	if o and SceneObject(o):isAiAgent() then
		local k=AiAgent(o):getCreatureTemplateName():match("^crsc_rael_work_(%w+)$")
		if k and near(p,o,k) and purpose(p,k) then
			return k==contact(p) and "contact" or "work",k
		end
	end
	return "public"
end
function RaelWorkHandler:getInitialScreen(p,o,t)
	local id=greeting(p,o)
	return LuaConversationTemplate(t):getScreen(id)
end
function RaelWorkHandler:runScreenHandlers(t,p,o,selected,screen)
	if not screen then return screen end
	local id=LuaConversationScreen(screen):getScreenID()
	local first,k=greeting(p,o)
	if id==first or id=="later" then return screen end
	if id=="open" and k and previous(p)==first then open(p,o,k) return screen end
	return LuaConversationTemplate(t):getScreen("public")
end
function S:login(p)
	if not eligible(p) then return end
	put(p,"workPage","")
	local j,n=active(p)
	-- Returned slips can leave a waypoint without a journal entry. Only one job can be active.
	for i,job in ipairs(jobs) do
		if i~=j then J.clearWaypoint(p,J.key(job.key)) end
	end
	if j==0 then
		if get(p,"workIntro")=="" then
			local who=contact(p)=="kleya" and "Ask Kleya at Galactic Antiquities for the private ledger." or "Ask Eri at the Last Shift in Company Rows for the book."
			tell(p,who.." Two new jobs each hour. Take one for 10,000 credits.")
			put(p,"workIntro",1)
		end
		return
	end
	if j==5 then release(oid(p)) end
	sync(p)
	if j==5 and n==3 then tell(p,"Regroup with Jor at the freight scales before heading to the shuttle.") end
end
