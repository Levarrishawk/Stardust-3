-- In Good Hands 29. Shared departure roll, individual testimony and shore scene.
RebelReturns = ScreenPlay:new {screenplayName="RebelReturns"}
registerScreenPlay("RebelReturns",true)
local S,sp = RebelReturns,"RebelReturns"
local Journal = require("managers.quest.journal")
local quest = Journal.key("crsc_rael_returns")
local file,window = "RebelAntiquities",15292
local function get(p,k) return readScreenPlayData(p,file,k) end
local function put(p,k,v) writeScreenPlayData(p,file,k,tostring(v)) end
local function stage(p) return tonumber(get(p,"returnsStage")) or 0 end
local function now() return math.floor(getTimestampMilli()/1000) end
local function key(r,k) return sp..":"..r..":"..k end
local function read(r,k) return readData(key(r,k)) end
local function set(r,k,v) writeData(key(r,k),v) end
local function berth(r,k) return readData("RebelPassenger:"..r..":"..k) end
local function id(o) return SceneObject(o):getObjectID() end
local function parent(o) return SceneObject(o):getParentID() end
local function here(o,c) return o and parent(o)==c and SceneObject(o):getZoneName()=="coruscant" end
local function tell(p,text) CreatureObject(p):sendSystemMessage(text) end
local function fit(p) return not CreatureObject(p):isDead() and not CreatureObject(p):isIncapacitated() end
local function onBoard(p,r)
	if not p or not SceneObject(p):isPlayerCreature() or RebelPassenger:instance(p)~=r then return false end
	local ghost=CreatureObject(p):getPlayerObject()
	return ghost and PlayerObject(ghost):isOnline() and (RebelAccounted:finished(p) or get(p,"orisonExtracted")=="1")
end
local function party(r,fn)
	for i=1,berth(r,"count") do
		local p=getSceneObject(berth(r,"id"..i))
		if onBoard(p,r) then fn(p) end
	end
end
local function relay(r,text) party(r,function(p) tell(p,text) end) end
function S:start() end -- The Passenger List runs one heartbeat for all four ships.
function S:finished(p)
	return RebelAccounted:finished(p) and stage(p)==6 and get(p,"orisonExtracted")=="1"
end
function S:sync(p,refresh)
	if not RebelAccounted:finished(p) then return end
	if refresh then put(p,"returnsPage","") put(p,"returnsRequest","") end
	local n=stage(p)
	RebelAppraisal.record(p,quest,n,6)
	if n==6 and RebelEpilogue then RebelEpilogue:sync(p,refresh) end
	local outside=n<6 and not RebelPassenger:instance(p)
	local mark=outside and "shore" or "clear"
	if refresh or mark~=get(p,"returnsMark") then
		if outside then
			if not Journal.waypoint(p,quest,"coruscant",-164,41,3143,"Orison - Last Boarding Gate","Board again in West Departures.") then return end
		else Journal.clearWaypoint(p,quest) end
		put(p,"returnsMark",mark)
	end
end
local function advance(p,n)
	if get(p,"orisonExtracted")=="1" then return end
	while stage(p)<n do
		put(p,"returnsStage",stage(p)+1)
		S:sync(p,false)
	end
end

local podium="object/tangible/furniture/imperial/data_terminal_s1.iff"
local reader="object/tangible/dungeon/wall_terminal_s1.iff"
local crew="crsc_rael_returns_"
local units={
	roll={8,0,-6.96,-120.24,0,reader,"Rostrum - Office of Returns"},
	west={8,-9,-6,-118,0,podium,"Gate 01 - Departure Register"},
	east={8,9,-6,-118,0,podium,"Gate 02 - Departure Register"},
	aft={8,-9,-6,-131,0,podium,"Gate 03 - Departure Register"},
	board={10,0,-6,-185,0,podium,"Relief Lighter - Passenger Manifest"}
}
local calls={
	{"east","41","Gate two. The father of the boy in the green coat. Bring the cup. The handle will be returned separately.","One cup, green. A chip of glaze wrapped in paper. Something rattles inside."},
	{"west","58","Gate one. Dal, household papers. The child has gone ahead. There is no reason for you to wait.","A family register. A child's height marked in the margin at the beginning of each term."},
	{"aft","26B","Gate three. Brann Tal. Your sister has returned the file. You may collect it on the other side.","A roll of tools. One loop empty. A file has been drawn in pencil on the receipt."}
}
local function speak(r,i,line)
	party(r,function(p)
		tell(p,line)
		CreatureObject(p):playMusicMessage("sound/crsc_rael_call_00"..i..".snd")
	end)
end
local function actor(o,k)
	return o and SceneObject(o):isAiAgent() and AiAgent(o):getCreatureTemplateName()==crew..k
end
local function lookup(r,k)
	local n=read(r,k)
	if n~=0 then return getSceneObject(n) end
end
local function remove(r,k)
	local o=lookup(r,k)
	set(r,k,0)
	if o then SceneObject(o):destroyObjectFromWorld() end
end
local function ensure(r,k,d)
	local o=lookup(r,k)
	local c,x,h,z,yaw,t,name=table.unpack(d)
	c=c+r
	local mobile=not t:find("/",1,true)
	if o and here(o,c) and ((mobile and actor(o,t) and not CreatureObject(o):isDead())
		or (not mobile and SceneObject(o):getTemplateObjectPath()==t)) then return o end
	if o then remove(r,k) end
	if not here(getSceneObject(c),r) then return end
	if mobile then
		o=spawnMobile("coruscant",crew..t,0,x,h,z,yaw,c)
		if o then AiAgent(o):addObjectFlag(AI_STATIONARY) end
	else
		o=spawnSceneObject("coruscant",t,x,h,z,c,math.rad(yaw))
		if o and name then
			SceneObject(o):setCustomObjectName(name)
			SceneObject(o):setObjectMenuComponent("RaelOrisonReturnsMenu")
		end
	end
	if here(o,c) then set(r,k,id(o)) return o end
	if o then SceneObject(o):destroyObjectFromWorld() end
	printLuaError("RebelReturns: cannot place "..k.." in "..c)
end

local function active(r)
	return r and RebelAccounted:cleared(r) and read(r,"stamp")~=0 and read(r,"stamp")==berth(r,"stamp")
end
local function progress(r)
	local n=read(r,"lots")
	if read(r,"rescued")==1 then n=5 elseif read(r,"scene")>0 then n=4 end
	party(r,function(p) if stage(p)<n then advance(p,n) end end)
end
local function staff(r)
	for k,d in pairs(units) do ensure(r,k,d) end
	local n=read(r,"lots")
	local scene=read(r,"scene")
	if read(r,"rescued")==1 then
		ensure(r,"vey",{10,3,-6,-182,-70,"vey"})
		ensure(r,"escort",{10,1.7,-6,-182,90,"escort"})
		ensure(r,"venn",{10,-3,-6,-173,120,"venn"})
		ensure(r,"dal",{10,3,-6,-174,-110,"dal"})
		return
	end
	if scene>0 then
		ensure(r,"escort",{9,1.9,-6,-163,-70,"escort"})
		ensure(r,"venn",{9,-2,-6,-158,150,"venn"})
		ensure(r,"dal",{9,2,-6,-160,-130,"dal"})
		return
	end
	ensure(r,"vey",{8,9,-6,-134,0,"vey"})
	ensure(r,"venn",n<1 and {8,7.25,-6,-118,60,"venn"} or {8,3,-6,-136,15,"venn"})
	ensure(r,"dal",n<2 and {8,-7.25,-6,-118,-60,"dal"} or {8,-3,-6,-136,-15,"dal"})
end
local office={{-4,-112},{4,-112},{-4,-126},{4,-126},{0,-133},{-4,-134},{4,-134},{0,-116}}
local collar={{0,-156},{-3,-153},{3,-153},{-3,-147},{3,-147},{-3,-158},{3,-158}}
local function unit(r,i) return read(r,"lots")==3 and i==1 and "captain" or "guard" end
local function clearWave(r)
	for i=1,read(r,"size") do
		local k="detail"..i
		local o=lookup(r,k)
		if actor(o,unit(r,i)) and not CreatureObject(o):isDead() then remove(r,k) end
		set(r,k,0) set(r,k.."Down",0)
	end
	set(r,"size",0) set(r,"away",0) set(r,"held",0)
end
local function reset(r)
	clearWave(r)
	for k in pairs(units) do remove(r,k) end
	for _,k in ipairs({"vey","escort","venn","dal","coat"}) do remove(r,k) end
	for _,k in ipairs({"stamp","lots","started","floor","scene","rescued","nextStaff","due","wave","remind"}) do set(r,k,0) end
end
function S:fallen(o)
	if not o then return 1 end
	for c=8,9 do
		local r=parent(o)-c
		for i=1,read(r,"size") do
			local k="detail"..i
			if read(r,k)==id(o) then set(r,k.."Down",1) return 1 end
		end
	end
	return 1
end
local function announce(r)
	local i=read(r,"lots")+1
	if i<=3 then
		speak(r,i,"VEY   "..calls[i][3])
		relay(r,"Read the register at the called gate, then contest its lot at the rostrum.")
	else
		speak(r,4,"CAPTAIN   Captain to loading detail. Seal the collar. Nobody gets on that lighter until I have counted them myself.")
		relay(r,"Beyond the office, defeat the captain and detail. Hold the far end of the collar by the lighter for 20 seconds.")
	end
end
local function watch(r)
	local final=read(r,"lots")==3
	local room=r+(final and 9 or 8)
	local starts=final and collar or office
	local team,holding={},false
	party(r,function(p)
		if here(p,room) and fit(p) then
			table.insert(team,p)
			if final and SceneObject(p):getPositionY()<=-156 then holding=true end
		end
	end)
	if #team==0 then
		set(r,"held",0)
		if read(r,"size")>0 then
			if read(r,"away")==0 then set(r,"away",now())
			elseif now()-read(r,"away")>=30 then
				clearWave(r) set(r,"floor",0) set(r,"wave",read(r,"wave")+1)
				relay(r,"The guards have regrouped. Contested lots are still safe. Return to the "..(final and "collar." or "office and check the current gate again."))
			end
		end
		return
	end
	set(r,"away",0)
	if read(r,"size")==0 then set(r,"size",math.min(#starts,#team+(final and 1 or 0))) end
	local done=true
	for i=1,read(r,"size") do
		local k="detail"..i
		if read(r,k.."Down")==0 then
			local o,t=lookup(r,k),unit(r,i)
			if actor(o,t) and CreatureObject(o):isDead() then set(r,k.."Down",1)
			else
				done=false
				if not actor(o,t) or not here(o,room) then
					if actor(o,t) then remove(r,k) end
					o=spawnMobile("coruscant",crew..t,0,starts[i][1],-6,starts[i][2],0,room)
					if actor(o,t) and here(o,room) then
						set(r,k,id(o)) createObserver(OBJECTDESTRUCTION,sp,"fallen",o)
					else
						if o then SceneObject(o):destroyObjectFromWorld() end
						printLuaError("RebelReturns: missing "..t) o=nil
					end
				end
				if o and not CreatureObject(o):isInCombat() then CreatureObject(o):engageCombat(team[(i-1)%#team+1]) end
			end
		end
	end
	if not final then return done end
	if not done or not holding then
		if done and now()>=read(r,"remind") then
			relay(r,"Hold the far end of the collar by the lighter hatch.") set(r,"remind",now()+20)
		end
		set(r,"held",0)
	elseif read(r,"held")==0 then
		set(r,"held",now()) relay(r,"Hold this end of the collar for 20 seconds. Saw's crew is still counting.")
	elseif now()-read(r,"held")>=20 then
		clearWave(r) set(r,"scene",1) set(r,"due",now()+10)
		RebelAccounted:evacuate(r,3)
		remove(r,"vey") staff(r)
		speak(r,5,"RELIEF   This is the relief lighter. We've got the miners. Saw says both decks are clear. Bring the last of them through.")
	end
end

local function scene(r)
	if now()<read(r,"due") then return end
	local n=read(r,"scene")
	local v=ensure(r,"vey",{9,0,-6,n==1 and -148 or -162,180,"vey"})
	if not v then return end
	local ai=AiAgent(v)
	if n==1 then
		ai:removeObjectFlag(AI_STATIONARY)
		ai:clearPatrolPoints() ai:clearCurrentPath()
		ai:setMovementState(AI_PATROLLING) ai:setNextPosition(0,-6,-162,r+9) ai:executeBehavior()
		relay(r,"A man comes through with the last of the passengers. A child's coat is folded over his arm. Brann steps out of line.")
	elseif n==2 then
		ai:clearPatrolPoints() ai:clearCurrentPath() ai:addObjectFlag(AI_STATIONARY)
		ai:setHomeLocation(0,-6,-162,getSceneObject(r+9))
		if math.abs(SceneObject(v):getPositionY()+162)>.25 then SceneObject(v):teleport(0,-6,-162,r+9) end
		SceneObject(v):updateDirection(math.rad(-90))
		local b=RebelAccounted:evacuate(r,3)
		if not b then return end
		CreatureObject(b):doAnimation("manipulate_medium")
		ensure(r,"coat",{9,-3.71,-5.065,-162.3,0,"object/static/item/crsc_rael_orison_coat.iff"})
		speak(r,6,"BRANN   Here, let me take that. Three stitches inside the cuff. Eri's. Superintendent Vey, would you hold out your hands?")
	else
		if not RebelAccounted:evacuate(r,4) then return end
		set(r,"rescued",1) set(r,"scene",0) staff(r)
		relay(r,"The relief crew takes Vey alive. Follow Tessa and Brann into the lighter. Use its passenger manifest when everyone is aboard. Anyone still at the booths can follow later.")
		return
	end
	set(r,"scene",n+1) set(r,"due",now()+12)
end
function S:tick(r)
	if not RebelAccounted:cleared(r) then
		if read(r,"stamp")~=0 then reset(r) end
		return
	end
	if not active(r) then reset(r) set(r,"stamp",berth(r,"stamp")) end
	if now()>=read(r,"nextStaff") then staff(r) set(r,"nextStaff",now()+20) end
	if read(r,"scene")>0 then scene(r)
	elseif read(r,"started")==1 and read(r,"rescued")==0 then watch(r) end
	progress(r)
end
function S:private(p)
	if not self:finished(p) or RebelPassenger:instance(p) then return end
	if get(p,"shoreDecision")~="" then
		return tell(p,get(p,"shoreDecision")=="witness" and "Bail has the signed original. The two transfers are suspended." or "The witness line stayed blank. Kleya removed the addresses.")
	end
	local family=get(p,"householdChoice")=="names" and "Two households need to move again. Vey sent a copy of the names ashore before we boarded."
		or "You left him numbers. The two families can stay where they are."
	local line=get(p,"veySettlement")=="representative" and "Your signature is on his receipt. It doesn't have to go on mine."
		or "I heard you turn him down over the loudspeaker. Nobody needs to hear what you decide this time."
	local box=SuiMessageBox.new(sp,"dismiss")
	box.setWindowType(window)
	box.setTitle("West Departures   /   A private message from Tessa")
	box.setPrompt("[Tessa has tucked a strip of paper inside the folded statement.]\n\n"..line.."\n\n"..family.."\n\nBail can stop the next two transfers if you witness my statement. They'll have to give me another name. If you'd rather leave the line blank, Kleya can take the addresses out. I can go home. The ships will still leave.\n\nI signed it knowing both of those things. Take it to the workroom at Galactic Antiquities. Come alone.\n\nTessa")
	box.setProperty("","Size","610,480")
	box.setOkButtonText("Fold the note") box.hideCancelButton()
	box.sendTo(p)
end
function S:dismiss() end
local function allowed(p,o,r,k)
	local d=units[k]
	return d and o and active(r) and onBoard(p,r) and fit(p) and here(p,r+d[1]) and here(o,r+d[1])
		and read(r,k)==id(o) and SceneObject(o):getTemplateObjectPath()==d[6] and SceneObject(p):getDistanceTo(o)<=4
end
local function show(p,o,r,k,title,text,options,audio)
	PlayerObject(CreatureObject(p):getPlayerObject()):closeSuiWindowType(window)
	local box=SuiListBox.new(sp,"answer")
	box.setTitle(title)
	box.setPrompt(text)
	for _,entry in ipairs(options) do box.add(entry[1],entry[2]) end
	box.setTargetNetworkId(id(o))
	box.setForceCloseDistance(4)
	box.setWindowType(window)
	box.setProperty("","Size","660,545")
	box.setStoredData("owner",tostring(id(p)))
	box.setStoredData("session",tostring(berth(r,"stamp")))
	box.setStoredData("key",k)
	box.setStoredData("version",tostring(read(r,"wave")))
	box.setStoredData("deadline",tostring(now()+120))
	box.setOkButtonText("Continue")
	box.setCancelButtonText("Step away")
	local n=box.sendTo(p)
	put(p,"returnsPage",n or "")
	if n and audio then CreatureObject(p):playMusicMessage(audio) end
end
local function passengers(r)
	local list={}
	party(r,function(p) if here(p,r+10) and fit(p) then table.insert(list,p) end end)
	return list
end
local function control(p,o,r,k)
	if read(r,"rescued")==1 then
		if k~="board" then return tell(p,"Vey is in custody. Use the passenger manifest aboard the lighter beyond the collar.") end
		return show(p,o,r,k,"Relief lighter   /   Manifest",
			"Tessa and Brann are aboard. Vey is in custody.\n\nReady now   "..#passengers(r).."\nEveryone in this cabin who is on their feet and has finished the recording booths will return together. The others can take the next launch. Your statement stays with you.",
			{{"Cast off for West Departures.","sail"}})
	end
	if read(r,"lots")==3 then return tell(p,"Hold the end of the loading collar until the relief crew has Vey.") end
	if read(r,"started")==0 then
		if k~="roll" then return tell(p,"Use the terminal on the front of the central rostrum to read the departure roll.") end
		return show(p,o,r,k,"Office of Returns   /   Public address",
			"VEY   Visitors are reminded that a contested lot cannot leave the ship. Guard, stand by.\n\nListen for a departure gate. Read its register on the floor, clear the guards and contest the corresponding lot here. Anyone in the office can take the other station.",
			{{"Open the departure roll.","start"}})
	end
	local call=calls[read(r,"lots")+1]
	local msg="VEY   "..call[3]
	if k==call[1] then return show(p,o,r,k,"Departure register",msg.."\n\n"..call[4],{{"Send the entry to the rostrum.","send"}}) end
	if k~="roll" or read(r,"floor")==0 then return tell(p,msg.." Read the register at the called gate.") end
	show(p,o,r,k,"Rostrum   /   Contest a departure",msg.."\n\n"..call[4].."\n\nWhich lot belongs to this passenger?",
		{{"26B   Roll of tools","26B"},{"41   Green cup","41"},{"58   Household papers","58"}})
end
RaelOrisonReturnsMenu={}
local function target(p,o)
	local r=RebelPassenger:instance(p)
	for k in pairs(units) do if allowed(p,o,r,k) then return r,k end end
end
function RaelOrisonReturnsMenu:fillObjectMenuResponse(o,m,p)
	local r,k=target(p,o)
	if r then LuaObjectMenuResponse(m):addRadialMenuItem(20,3,k=="roll" and "Read the departure roll" or k=="board" and "Check the manifest" or "Read the gate register") end
end
function RaelOrisonReturnsMenu:handleObjectMenuSelect(o,p,opt)
	if opt==20 then
		local r,k=target(p,o)
		if r then control(p,o,r,k) end
	end
	return 0
end
function S:answer(p,sui,event,row)
	if not p or not sui or not SceneObject(p):isPlayerCreature() then return end
	local raw=LuaSuiBoxPage(sui):getSuiPageData()
	if not raw then return end
	local page=LuaSuiPageData(raw)
	if page:getStoredData("owner")~=tostring(id(p)) or page:getPageId()~=tonumber(get(p,"returnsPage")) then return end
	put(p,"returnsPage","")
	local r=RebelPassenger:instance(p)
	local k=page:getStoredData("key")
	local o=getSceneObject(page:getTargetNetworkId())
	local i=tonumber(row)
	if tonumber(event)~=0 or not i or i~=math.floor(i) or i<0 or i>2 or not allowed(p,o,r,k)
		or tonumber(page:getStoredData("session"))~=berth(r,"stamp") or now()>tonumber(page:getStoredData("deadline")) then return end
	local choice=page:getStoredData(tostring(math.floor(i)))
	if not choice or choice=="" then return end
	local gate=getSceneObject(readData("RebelNight:gate"))
	if not gate then return end
	-- Serialize with boarding, cleanup and other members' answers on the shared gate.
	local token=table.concat({id(p),page:getPageId(),r,berth(r,"stamp"),id(o),k,choice,page:getStoredData("version")},":")
	put(p,"returnsRequest",token)
	put(p,"returnsUntil",now()+5)
	createEvent(50,sp,"apply",gate,token)
end
function S:apply(_,token)
	local who,root,stamp,which,k,pick,version=token:match("^(%d+):%-?%d+:(%d+):(%d+):(%d+):(%a+):(%w+):(%d+)$")
	local p=who and getSceneObject(tonumber(who))
	local r,o=tonumber(root),which and getSceneObject(tonumber(which))
	if not p or get(p,"returnsRequest")~=token then return end
	put(p,"returnsRequest","")
	if not allowed(p,o,r,k) or read(r,"wave")~=tonumber(version) or tonumber(stamp)~=berth(r,"stamp") or now()>tonumber(get(p,"returnsUntil")) then return end
	if k=="board" and pick=="sail" and read(r,"rescued")==1 then
		if not RebelAccounted:evacuate(r,4) then return tell(p,"Wait for Brann and Tessa.") end
		for _,m in ipairs(passengers(r)) do
			if RebelPassenger:disembark(m,r) then
				local first=get(m,"orisonExtracted")~="1"
				if first then
					advance(m,5) put(m,"orisonExtracted",1) put(m,"returnsStage",6)
				end
				RebelPassenger:sync(m,true)
				if first then S:private(m) end
			end
		end
		return
	end
	if read(r,"lots")==3 then return end
	if read(r,"started")==0 then
		if k=="roll" and pick=="start" and lookup(r,"vey") then
			set(r,"started",1) set(r,"wave",1) announce(r) watch(r)
		end
		return
	end
	local n=read(r,"lots")+1
	local call=calls[n]
	if k==call[1] and pick=="send" then
		set(r,"floor",1) relay(r,"REGISTER   "..call[4].." Contest the matching lot at the rostrum.")
	elseif k=="roll" and read(r,"floor")==1 then
		if pick~=call[2] then return tell(p,"VEY   That lot is not up for departure. Read the entry again at the rostrum.") end
		if not watch(r) then return tell(p,"Clear the ship's guards before contesting the lot. The entry will wait.") end
		clearWave(r)
		set(r,"floor",0) set(r,"lots",n) set(r,"wave",read(r,"wave")+1)
		if n<=2 then remove(r,n==1 and "venn" or "dal") end
		if n>=2 then RebelAccounted:evacuate(r,n==2 and 1 or 2) end
		staff(r) progress(r)
		relay(r,"Lot "..call[2].." contested. "..n.." of 3 passengers recalled.")
		announce(r) watch(r)
	end
end