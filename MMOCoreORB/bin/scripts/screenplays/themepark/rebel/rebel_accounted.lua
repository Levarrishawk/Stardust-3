-- In Good Hands 28. Encounter state belongs to the live berth. Only the testimony travels home.
RebelAccounted = ScreenPlay:new {screenplayName="RebelAccounted"}
registerScreenPlay("RebelAccounted",true)
local S,sp = RebelAccounted,"RebelAccounted"
local Journal = require("managers.quest.journal")
local quest = Journal.key("crsc_rael_accounted")
local file,window = "RebelAntiquities",15291
local function get(p,k) return readScreenPlayData(p,file,k) end
local function put(p,k,v) writeScreenPlayData(p,file,k,tostring(v)) end
local function stage(p) return tonumber(get(p,"accountedStage")) or 0 end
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
	return ghost and PlayerObject(ghost):isOnline() and RebelPassenger:finished(p)
end
local function party(r,fn)
	for i=1,berth(r,"count") do
		local p=getSceneObject(berth(r,"id"..i))
		if onBoard(p,r) then fn(p) end
	end
end
local function relay(r,text) party(r,function(p) tell(p,text) end) end
function S:finished(p)
	return RebelPassenger:finished(p) and stage(p)==5 and get(p,"deposition")=="signed" and get(p,"tessaInventory")=="recorded"
end
function S:sync(p,refresh)
	if not RebelPassenger:finished(p) then return end
	if refresh then put(p,"accountedPage","") end
	local n=stage(p)
	RebelAppraisal.record(p,quest,n,5)
	if n==5 and RebelReturns then RebelReturns:sync(p,refresh) end
	local outside=n<5 and not RebelPassenger:instance(p)
	local mark=outside and "shore" or "clear"
	if refresh or mark~=get(p,"accountedMark") then
		if outside then
			if not Journal.waypoint(p,quest,"coruscant",-164,41,3143,"Orison - Last Boarding Gate","Board again in West Departures.") then return end
		else Journal.clearWaypoint(p,quest) end
		put(p,"accountedMark",mark)
	end
end
local function advance(p,n)
	if get(p,"orisonExtracted")=="1" then return end
	while stage(p)<n do
		put(p,"accountedStage",stage(p)+1)
		S:sync(p,false)
	end
end

local prop="object/static/item/crsc_rael_orison_"
local podium="object/tangible/furniture/imperial/data_terminal_s1.iff"
local crew="crsc_rael_accounted_"
local units={
	lift={6,2.5,-6,-66,180,podium,"Purser's Lift"},
	side={7,3.6,-6,-98.85,0,podium,"Claims - Unidentified Effects"},
	voice={7,-3.6,-6,-98.85,0,podium,"Recording Booth - Tessa Kord"},
	tessa={7,-3.6,-6,-101.25,0,"tessa"},
	portrait={7,-4.68,-4.78,-99.92,0,prop.."mask4.iff"},
	brann={6,-5.3,-6,-84,12,"brann"},hand={6,-6.8,-6,-83.4,52,"hand"},
	miner={6,5.8,-6,-84,-24,"miner"},mate={6,7.3,-6,-83,-41,"mate"}
}
local lots={
	coat={-4.5,-18,-59,1,prop.."coat.iff","26A","Eri","Three stitches, close together, inside the cuff.","You've got the wrong ticket. Look inside the cuff. See those three little stitches? I put those there."},
	tools={4.5,-8,-52,2,"object/static/item/item_tool_droid_toolkit.iff","26B","Brann Tal","An empty loop in a roll of tools. A second start on the cylinder.","That's somebody else's. Mine's a roll of tools. There's a space for a file. I gave it back to my sister."},
	cup={-4.5,-8,-52,3,"object/static/item/crsc_rael_going_cup.iff","41","The boy's father","The handle rattles once inside the cup. A boy whispers something.","No, please. The green cup with the handle inside. I told my boy I'd fix it."}
}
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
			SceneObject(o):setObjectMenuComponent("RaelAccountedMenu")
		end
	end
	if here(o,c) then set(r,k,id(o)) return o end
	if o then SceneObject(o):destroyObjectFromWorld() end
	printLuaError("RebelAccounted: cannot place "..k.." in "..c)
end
local function case(r,k)
	local d=lots[k]
	local sent=read(r,k)==1
	local i,x,h,z=sent and 5 or 3,d[1],sent and -5.04 or 1.016,sent and d[3] or d[2]
	ensure(r,k.."Rack",{i,x,h,z,0,prop.."rack.iff"})
	ensure(r,k.."Item",{i,x,h+.35,z,0,d[5]})
	-- The intake portrait and cylinder remain upstairs when the case drops.
	ensure(r,k.."Face",{3,x-1.01,1.12,d[2]+.796,0,prop.."mask"..d[4]..".iff"})
end
local function matched(r)
	return read(r,"coat")+read(r,"tools")+read(r,"cup")
end
-- The recording intercom stays open to late arrivals after the lighter docks.
local stops={
	{8,-7.25,-6,-131,-60,"brann"},
	{8,0,-6,-137,0,"brann"},
	{9,-1.5,-6,-162,90,"brann"},
	{10,-2,-6,-179,60,"brann"}
}
local function evacuees(r)
	local n=read(r,"evac")
	local t=ensure(r,"tessa",n==4 and {10,2,-6,-179,-60,"tessa"} or units.tessa)
	if read(r,"upper")==1 then
		local b=ensure(r,"brann",stops[n] or units.brann)
		if t then return b end
	end
end
function S:evacuate(r,n)
	if not self:cleared(r) then return end
	if n~=read(r,"evac") then
		remove(r,"brann")
		set(r,"evac",n)
	end
	return evacuees(r)
end
local function staff(r)
	for k in pairs(lots) do case(r,k) end
	for _,k in ipairs({"lift","side","voice","portrait"}) do ensure(r,k,units[k]) end
	evacuees(r)
	if read(r,"upper")==1 then ensure(r,"hand",units.hand) end
	if read(r,"lower")==1 then ensure(r,"miner",units.miner) ensure(r,"mate",units.mate) end
end

-- One wave per trip. A clear deck remains staffed until a full gallery reset.
local starts={{-4,-73},{4,-76},{-5,-81},{5,-68},{-6,-68},{6,-81},{0,-84},{0,-71}}
local function guard(i) return "guard"..i end
local function clearWave(r)
	for i=1,read(r,"size") do
		local k=guard(i)
		local o=lookup(r,k)
		if actor(o,"detail") and not CreatureObject(o):isDead() then SceneObject(o):destroyObjectFromWorld() end
		set(r,k,0) set(r,k.."Down",0)
	end
	set(r,"size",0)
end
local function resetLift(r)
	clearWave(r)
	for _,k in ipairs({"brann","hand","miner","mate"}) do remove(r,k) end
	for _,k in ipairs({"upper","lower","first","trip","arrival","away","clear","evac"}) do set(r,k,0) end
end
local function reset(r)
	resetLift(r)
	for k in pairs(lots) do
		for _,suffix in ipairs({"Rack","Item","Face"}) do remove(r,k..suffix) end
		set(r,k,0)
	end
	for k in pairs(units) do remove(r,k) end
	set(r,"stamp",0)
end
function S:fallen(o)
	if not o then return 1 end
	local r=parent(o)-6
	for i=1,read(r,"size") do
		local k=guard(i)
		if read(r,k)==id(o) then set(r,k.."Down",1) break end
	end
	return 1
end
local function watch(r,team)
	local trip=read(r,"trip")
	if trip==0 then return end
	if #team==0 then
		if read(r,"away")==0 then set(r,"away",now())
		elseif now()-read(r,"away")>=30 then
			resetLift(r)
			relay(r,"The gallery has been retaken. Regroup at the purser's lift. The cases are still in Receiving.")
		end
		return
	end
	set(r,"away",0)
	local done=now()>=read(r,"arrival")
	for i=1,read(r,"size") do
		local k=guard(i)
		if read(r,k.."Down")==0 then
			local o=lookup(r,k)
			if actor(o,"detail") and CreatureObject(o):isDead() then set(r,k.."Down",1)
			else
				done=false
				if not actor(o,"detail") or not here(o,r+6) then
					if actor(o,"detail") then remove(r,k) end
					o=spawnMobile("coruscant",crew.."detail",0,starts[i][1],-6,starts[i][2],0,r+6)
					if actor(o,"detail") and here(o,r+6) then
						set(r,k,id(o))
						createObserver(OBJECTDESTRUCTION,sp,"fallen",o)
					else
						if o then SceneObject(o):destroyObjectFromWorld() end
						o=nil
						printLuaError("RebelAccounted: missing custody detail")
					end
				end
				if o and not CreatureObject(o):isInCombat() then CreatureObject(o):engageCombat(team[(i-1)%#team+1]) end
			end
		end
	end
	if not done then return end
	clearWave(r)
	local upperFirst=read(r,"first")==1
	local upper=(trip==1)==upperFirst
	set(r,upper and "upper" or "lower",1)
	staff(r)
	if trip==1 then
		set(r,"trip",2)
		set(r,"size",math.min(upperFirst and 7 or 8,math.max(1,#team)+(upperFirst and 0 or 1)))
		set(r,"arrival",now()+(upperFirst and 45 or 23))
		relay(r,upperFirst and "Brann's crew is holding the side doors. Fewer guards can reach you. The car is going back for the miners."
			or "The miners have the second car running. Brann's people are already on their way. Hold the gallery.")
	else
		set(r,"trip",0) set(r,"clear",1)
		relay(r,"Both decks clear. Follow the center aisle past the lifts. Call Tessa at the booth marked T. Kord.")
	end
end

function S:start()
	-- The Passenger List owns the sole heartbeat and the serialized boarding gate.
end
local function active(r)
	return r and berth(r,"expiry")>now() and read(r,"stamp")==berth(r,"stamp") and read(r,"stamp")~=0
end
local function catchUp(p,r)
	if stage(p)<1 and matched(r)==3 then advance(p,1) end
	if read(r,"clear")==1 then
		advance(p,2)
		if stage(p)==2 and (get(p,"householdChoice")=="names" or get(p,"accountedPair")=="41-26A") then advance(p,3) end
	end
end
function S:tick(r)
	if berth(r,"expiry")==0 then
		if read(r,"stamp")~=0 then reset(r) end
		return
	end
	if not active(r) then
		reset(r)
		set(r,"stamp",berth(r,"stamp"))
		set(r,"nextStaff",0)
	end
	if now()>=read(r,"nextStaff") then staff(r) set(r,"nextStaff",now()+20) end
	local team={}
	party(r,function(p)
		if here(p,r+6) and fit(p) then table.insert(team,p) end
	end)
	watch(r,team)
	party(r,function(p)
		if stage(p)<3 then catchUp(p,r) end
	end)
end
function S:directions(p,r)
	if not active(r) then return end
	if matched(r)<3 then
		tell(p,"The viewing room has "..(3-matched(r)).." unclaimed cases. Use the sale dockets there to release them into Receiving.")
	elseif read(r,"clear")==0 then
		tell(p,"All three cases are in Receiving. Follow the racks down to the purser's lift in the transfer gallery.")
	elseif stage(p)<5 then
		tell(p,"Both decks are clear. Go through the gallery to the recording booths.")
	else
		tell(p,"Both decks are clear. Follow the side aisle around the recording booths to the rostrum in the Office of Returns.")
	end
end
function S:cleared(r) return active(r) and read(r,"clear")==1 end
local function form(p)
	local n=tonumber(get(p,"depositionSerial"))
	local o=n and getSceneObject(n)
	local bag=CreatureObject(p):getSlottedObject("inventory")
	if not o or not bag or SceneObject(o):getTemplateObjectPath()~="object/tangible/mission/crsc_rael_deposition.iff" then return end
	if SceneObject(o):isASubChildOf(bag) then return o end
end
local function allowed(p,o,r,k)
	if not active(r) or not o or not onBoard(p,r) or not fit(p) or not here(p,parent(o))
		or SceneObject(p):getDistanceTo(o)>4 then return false end
	if lots[k] then return parent(o)==r+3 and berth(r,k)==id(o) end
	if k=="voice" or k=="side" or k=="lift" then
		return read(r,k)==id(o) and here(o,r+units[k][1]) and SceneObject(o):getTemplateObjectPath()==podium
	end
	return false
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
	box.setStoredData("deadline",tostring(now()+120))
	box.setOkButtonText("Continue")
	box.setCancelButtonText("Step away")
	local n=box.sendTo(p)
	put(p,"accountedPage",n or "")
	if n and audio then CreatureObject(p):playMusicMessage(audio) end
end
local cylinders={{"I   Eri, baggage porter","coat"},{"II   Brann Tal, collection clerk","tools"},{"III   The father in the photograph","cup"}}
local function listen(p,o,r,k,wrong)
	local d=lots[k]
	if read(r,k)==1 then
		return tell(p,"Lot "..d[6].." is in Receiving. "..matched(r).." of 3 cases sent. "..(matched(r)==3 and "Follow the empty racks down to the purser's lift." or "Check the other dockets."))
	end
	local text="LOT "..d[6].."     "..d[8].."\n\n"
	local audio="sound/crsc_rael_reel_00"..d[4]..".snd"
	if wrong then
		text=text.."CORRECTION   /   "..d[7].."\n\""..d[9].."\""
		audio="sound/crsc_rael_repl_00"..d[4]..".snd"
	else
		text=text..'"'..RebelChair:inventoryCaption(d[4])..'"'
	end
	show(p,o,r,k,"Viewing room   /   Lot "..d[6],text.."\n\nMatch the voice to the intake portrait. The other cases can be matched in any order.",cylinders,audio)
end
function S:docket(p,o,r,k)
	if lots[k] and allowed(p,o,r,k) then listen(p,o,r,k,false) end
end
local function booth(p,o,r,k)
	local remote=read(r,"evac")==4
	if not S:cleared(r) then return tell(p,"The recording circuit is locked until both decks are clear. Use the purser's lift in the transfer gallery.") end
	catchUp(p,r)
	local n=stage(p)
	if n==5 or get(p,"orisonExtracted")=="1" then return tell(p,"Tessa's inventory is sealed. The line for the witness is still blank.") end
	if n==2 then
		if k~="side" then return tell(p,"TESSA   You gave me numbers. Go round to the booth marked Claims. I'll read the entries to you.") end
		return show(p,o,r,k,"Claims   /   Two households",
			"TESSA   The first child saved a handle. The second left a travel chit in a pocket. I sewed the lining up again myself.\n\n[She shows you the numbers in the ledger.]\n41   Green cup     26A   Porter's coat\n26B   Tools            58   Household papers\n\nWhich two effects go to the families, in that order?",
			{{"41 and 26B","miss"},{"26A and 41","miss"},{"41 and 26A","pair"}})
	end
	if k=="side" then return tell(p,"The households are accounted for. Speak to Tessa at the booth marked T. Kord.") end
	if not actor(lookup(r,"tessa"),"tessa") then return tell(p,"The booth is resetting. Try again in a moment.") end
	if n==3 then
		local entry=get(p,"householdChoice")=="names" and "I knew them the minute I saw the names you gave me. Both families are together."
			or "Forty-one and twenty-six A. I found them both. You kept their names out of his book."
		return show(p,o,r,k,"Tessa Kord   /   Behind the glass",
			(remote and "[Tessa answers from the lighter.]" or "[Tessa puts two fingers to the glass. She has worn a groove in the desk with the edge of her cuff.]").."\n\nTESSA   "..entry.."\n\nIs my mother still making the little birds?",
			{{"She made one that answers before the other is finished.","home"},{"She kept your place at the table.","place"}})
	end
	if n==4 and get(p,"tessaInventory")~="recorded" then
		local reply=get(p,"tessaReunion")=="home" and "That was my fault. I filed a tooth off the wheel. She always said she'd put it back." or "The chair with the short leg? Tell her I've got a folded ticket for it."
		return show(p,o,r,k,"Tessa Kord   /   The blank form",
			"TESSA   "..reply.."\n\n[The document tray slides open.]\n\nThey made me start every cylinder with somebody else's name. May I do one more?",
			{{"Slide Bail's blank deposition into the tray.","record"}})
	end
	if n==4 then
		return show(p,o,r,k,"Tessa Kord   /   Final inventory",
			"TESSA   One voice, my own. One name. Tessa Kord. All persons on both decks accounted for. You can stop the cylinder now.\n\n[She turns the form around.]\n\nI'll sign. File it if it can hold the other ships. If you can't keep those addresses safe, leave your line empty.",
			{{"Accept Tessa's signed original. Leave the witness line blank.","sign"},{"Play the inventory again.","again"}},"sound/crsc_rael_repl_004.snd")
	end
end
local function control(p,o,r,k)
	if k~="lift" then return booth(p,o,r,k) end
	if matched(r)<3 then return tell(p,"Release all three cases upstairs first. "..matched(r).." of 3 in Receiving.") end
	if S:cleared(r) then return tell(p,"Both cars unloaded. Reach Tessa on the intercom marked T. Kord beyond the gallery.") end
	local trip=read(r,"trip")
	if trip>0 then return tell(p,"Trip "..trip.." of 2. Hold the gallery and clear the custody detail. Lift arrival in "..math.max(0,read(r,"arrival")-now()).." seconds.") end
	show(p,o,r,k,"Purser's lift   /   Two occupied decks",
		"One car answers. The Imperial custody detail is coming. Hold the gallery until both decks are clear.\n\nBrann's crew can bar the side doors. The miners know how to start the other car. Which deck do you call first?",
		{{"01   Bring Brann's crew up first.","upper"},{"02   Bring the miners up first.","lower"}})
end
RaelAccountedMenu={}
local function target(p,o)
	local r=RebelPassenger:instance(p)
	for _,k in ipairs({"lift","voice","side"}) do if allowed(p,o,r,k) then return r,k end end
end
function RaelAccountedMenu:fillObjectMenuResponse(o,m,p)
	local r,k=target(p,o)
	if r then LuaObjectMenuResponse(m):addRadialMenuItem(20,3,({lift="Call the lift",voice="Speak to Tessa",side="Compare personal effects"})[k]) end
end
function RaelAccountedMenu:handleObjectMenuSelect(o,p,opt)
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
	if page:getStoredData("owner")~=tostring(id(p)) or page:getPageId()~=tonumber(get(p,"accountedPage")) then return end
	put(p,"accountedPage","")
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
	local token=table.concat({id(p),page:getPageId(),r,berth(r,"stamp"),id(o),k,choice},":")
	put(p,"accountedRequest",token)
	put(p,"accountedUntil",now()+5)
	createEvent(50,sp,"apply",gate,token)
end
function S:apply(_,token)
	local who,root,stamp,which,k,pick=token:match("^(%d+):%-?%d+:(%d+):(%d+):(%d+):(%a+):(%w+)$")
	local p=who and getSceneObject(tonumber(who))
	local r,o=tonumber(root),which and getSceneObject(tonumber(which))
	if not p or get(p,"accountedRequest")~=token then return end
	put(p,"accountedRequest","")
	if not allowed(p,o,r,k) or tonumber(stamp)~=berth(r,"stamp") or now()>tonumber(get(p,"accountedUntil")) then return end
	if lots[k] then
		if read(r,k)==1 then return tell(p,"That case has already dropped into Receiving.") end
		if pick~=k then return listen(p,o,r,k,true) end
		set(r,k,1)
		case(r,k)
		relay(r,"Lot "..lots[k][6].." drops into Receiving. "..matched(r).." of 3 cases sent.")
		if matched(r)==3 then
			party(r,function(m) catchUp(m,r) end)
			relay(r,"Follow the empty racks down through Receiving. Use the purser's lift control just inside the transfer gallery.")
		end
	elseif k=="lift" and matched(r)==3 and read(r,"trip")==0 and read(r,"clear")==0 and (pick=="upper" or pick=="lower") then
		set(r,"first",pick=="upper" and 1 or 2)
		set(r,"trip",1)
		local n=0
		party(r,function(m) if here(m,r+6) and fit(m) then n=n+1 end end)
		set(r,"size",math.min(8,n+1))
		set(r,"arrival",now()+45)
		relay(r,"First car called to the "..(pick=="upper" and "work crew." or "miners.").." Defend the gallery. Both decks must come up.")
	elseif S:cleared(r) and get(p,"orisonExtracted")~="1" then
		local n=stage(p)
		if k=="side" and n==2 then
			if pick=="pair" then
				put(p,"accountedPair","41-26A") advance(p,3)
				tell(p,"TESSA   That's them. Come over to the booth marked T. Kord.")
			else tell(p,"TESSA   The handle came first. Look for the pocket on the second one. Try the claims terminal again.") end
		elseif k=="voice" and actor(lookup(r,"tessa"),"tessa") then
			if n==3 and (pick=="home" or pick=="place") then
				put(p,"tessaReunion",pick) advance(p,4) booth(p,o,r,k)
			elseif n==4 and (pick=="record" or pick=="sign" or pick=="again") then
				local disk=form(p)
				if not disk or get(p,"deposition")~="blank" then
					return tell(p,"Bring Bail's original blank form in your pack. Retrieve it from storage, or ask Luthen at the gallery for a lost copy.")
				end
				if pick=="record" or pick=="again" then
					put(p,"tessaInventory","recorded") booth(p,o,r,k)
				elseif get(p,"tessaInventory")=="recorded" then
					SceneObject(disk):setCustomObjectName("Tessa Kord - Signed Deposition (Witness Line Blank)")
					put(p,"deposition","signed")
					put(p,"witnessLine","blank")
					advance(p,5)
					tell(p,read(r,"evac")==4 and "The signed copy slips out of the tray. Tessa is on the lighter. Follow the side aisle past the rostrum and through the collar." or "Tessa slips the original back through the tray. Follow the side aisle around the glass. Open the departure roll at the central rostrum.")
				end
			end
		end
	end
end
