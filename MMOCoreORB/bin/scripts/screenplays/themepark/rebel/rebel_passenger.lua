-- In Good Hands 27. A reservation belongs to a fixed list of characters, never a group ID.
RebelPassenger = ScreenPlay:new {screenplayName="RebelPassenger"}
registerScreenPlay("RebelPassenger",true)
local S,sp = RebelPassenger,"RebelPassenger"
local Journal = require("managers.quest.journal")
local quest = Journal.key("crsc_rael_passenger")
local file,zone,gate,window = "RebelAntiquities","coruscant",37000211,15290
local roots = {1494140000,1494141000,1494142000,1494143000}
local capacity,duration,grace = 8,7200,900
local function get(p,k) return readScreenPlayData(p,file,k) end
local function put(p,k,v) writeScreenPlayData(p,file,k,tostring(v)) end
local function stage(p) return tonumber(get(p,"passengerStage")) or 0 end
local function now() return math.floor(getTimestampMilli()/1000) end
local function key(r,k) return sp..":"..r..":"..k end
local function read(r,k) return readData(key(r,k)) end
local function set(r,k,n) writeData(key(r,k),n) end
local function oid(o) return SceneObject(o):getObjectID() end
local function parent(o) return SceneObject(o):getParentID() end
local function tell(p,msg) CreatureObject(p):sendSystemMessage(msg) end
local function here(o,c) return o and SceneObject(o):getZoneName()==zone and parent(o)==c end
local function cell(c,r)
	local o = getSceneObject(c)
	return here(o,r) and SceneObject(o):isCellObject()
end
local function online(p)
	local ghost = p and SceneObject(p):isPlayerCreature() and CreatureObject(p):getPlayerObject()
	return ghost and PlayerObject(ghost):isOnline()
end
local function able(p)
	return online(p) and not CreatureObject(p):isDead() and not CreatureObject(p):isIncapacitated()
end
local function eligible(p)
	return p and SceneObject(p):isPlayerCreature() and CreatureObject(p):getFaction()==FACTIONREBEL
		and RebelLastBid:finished(p)
end
local function helper(p) return get(p,"orisonExtracted")=="1" end
local function orders(p)
	return eligible(p) and stage(p)>=2 and get(p,"passengerOrders")=="confirmed"
		and (helper(p) or (get(p,"mateCustody")=="kleya" and RebelLastBid:hasPass(p)))
end
local function location(p)
	if not p or SceneObject(p):getZoneName()~=zone then return end
	local c = parent(p)
	for _,r in ipairs(roots) do if c>r and c<=r+10 then return r,c-r end end
end
local function valid(r)
	local empty = read(r,"empty")
	return read(r,"expiry")>now() and (empty==0 or empty+grace>now())
end
local function slot(r,p)
	for i=1,read(r,"count") do if read(r,"id"..i)==oid(p) then return i end end
end
local function reservation(p)
	for _,r in ipairs(roots) do if valid(r) and slot(r,p) then return r end end
end
function S:instance(p)
	local r = location(p)
	if r and valid(r) and slot(r,p) and orders(p) then return r end
end
function S:finished(p)
	return eligible(p) and stage(p)==5 and get(p,"cupBidder")=="brann" and get(p,"passengerOrders")=="confirmed"
end
local labels = {[0]="Kleya Marki","Leave the pair with Kleya","Passenger comlink","Cross the collar","Read Lot 41","done"}
function S:sync(p,refresh)
	if not eligible(p) then return end
	local n = stage(p)
	if refresh and get(p,"orisonPage")~="" then put(p,"orisonPage","") end
	RebelAppraisal.record(p,quest,n,5)
	if n==5 and RebelAccounted then RebelAccounted:sync(p,refresh) end
	local mark = labels[n]
	if n>=2 and n<5 and not location(p) then mark="Passenger comlink" end
	if n<5 and not RebelLastBid:hasPass(p) then mark="Replace visitor's pass" end
	if not mark or (not refresh and get(p,"passengerMark")==mark) then return end
	if n==5 or location(p) then Journal.clearWaypoint(p,quest)
	elseif mark=="Replace visitor's pass" then
		if not Journal.waypoint(p,quest,zone,-119,40,3216,"West Departures - Vey","Return to the sale rostrum.") then return end
	elseif not Journal.waypoint(p,quest,zone,-164,41,3143,"Last Boarding Gate - "..mark,"West Departures, Coruscant Starport.") then return end
	put(p,"passengerMark",mark)
end
local function advance(p,n)
	put(p,"passengerStage",n)
	S:sync(p,false)
end

-- The wall reader origin is below its screen. Align the screen with the case plinth.
local lector = "object/tangible/dungeon/wall_terminal_s1.iff"
local posts = {
	back={1,-1.95,0,32,108,"object/tangible/furniture/imperial/data_terminal_s1.iff","Return to West Departures"},
	cup={3,-4.5,-.83,-7.056,0,lector,"Lot 41 - Green Cup"},
	tools={3,4.5,-.83,-7.056,0,lector,"Lot 26B - Tools"},
	coat={3,-4.5,-.83,-17.056,0,lector,"Lot 26A - Porter's Coat"},
	case={3,4.5,-.83,-17.056,0,lector,"Lot 58 - Household Papers"}
}
local function at(r,k)
	local id = read(r,k)
	local o = id~=0 and getSceneObject(id)
	local d = posts[k]
	if d and here(o,r+d[1]) and SceneObject(o):getTemplateObjectPath()==d[6] then return o end
	if k=="kleya" and here(o,gate) and SceneObject(o):isAiAgent() and not CreatureObject(o):isDead()
		and AiAgent(o):getCreatureTemplateName()=="crsc_rael_gate_kleya" then return o end
end
local function staff()
	if cell(gate,37000196) and not at(0,"kleya") then
		local girl = spawnMobile(zone,"crsc_rael_gate_kleya",0,-47,.975,10,110,gate)
		if girl then
			AiAgent(girl):addObjectFlag(AI_STATIONARY)
			set(0,"kleya",oid(girl))
		else printLuaError("RebelPassenger: missing Kleya at last gate") end
	end
	for _,r in ipairs(roots) do
		for k,d in pairs(posts) do
			if cell(r+d[1],r) and not at(r,k) then
				local o = spawnSceneObject(zone,d[6],d[2],d[3],d[4],r+d[1],math.rad(d[5]))
				if o then
					SceneObject(o):setCustomObjectName(d[7])
					SceneObject(o):setObjectMenuComponent("RaelOrisonMenu")
					set(r,k,oid(o))
				else printLuaError("RebelPassenger: missing "..r.." "..k) end
			end
		end
	end
end
local function ready(r)
	for i=1,10 do if not cell(r+i,r) then return false end end
	for k in pairs(posts) do if not at(r,k) then return false end end
	return true
end
local function mate(p)
	local id = tonumber(get(p,"mateSerial"))
	local bird = id and getSceneObject(id)
	local bag = CreatureObject(p):getSlottedObject("inventory")
	if bird and bag and get(p,"mateCustody")=="player"
		and SceneObject(bird):getTemplateObjectPath()=="object/tangible/loot/misc/crsc_rael_mate.iff"
		and SceneObject(bird):isASubChildOf(bag) then return bird end
end
local function greeting(p,o)
	if not here(p,gate) or not o or not able(p) or not eligible(p) or not at(0,"kleya")
		or oid(o)~=read(0,"kleya") or SceneObject(p):getDistanceTo(o)>5 then return "public" end
	if helper(p) then return "assist" end
	if not RebelLastBid:hasPass(p) then return "pass" end
	if stage(p)>=2 then return "ready" end
	if not mate(p) then return "bird" end
	if stage(p)==1 then return "orders" end
	return get(p,"veySettlement")=="representative" and "signed" or "refused"
end
RaelPassengerHandler = conv_handler:new {}
function RaelPassengerHandler:getInitialScreen(p,o,t)
	return LuaConversationTemplate(t):getScreen(greeting(p,o))
end
function RaelPassengerHandler:runScreenHandlers(t,p,o,selected,screen)
	if not screen then return screen end
	local first = greeting(p,o)
	local id = LuaConversationScreen(screen):getScreenID()
	local session = CreatureObject(p):getConversationSession()
	local prev = session and LuaConversationSession(session):getLastConversationScreen()
	local from = prev and LuaConversationScreen(prev):getScreenID()
	if id==first or (first~="public" and id=="later") then return screen end
	if first=="signed" or first=="refused" then
		if from==first and id=="decks" then return screen end
		if from=="decks" and id=="orders" then advance(p,1) return screen end
	elseif first=="orders" and from==first and id=="entrust" then
		local bird = mate(p)
		if bird then
			-- The gallery loan was on the rostrum. Only the answering voice was issued to the player.
			put(p,"mateCustody","kleya")
			put(p,"galleryBirdCustody","kleya")
			put(p,"passengerOrders","confirmed")
			advance(p,2)
			SceneObject(bird):destroyObjectFromWorld()
			SceneObject(bird):destroyObjectFromDatabase()
			return screen
		end
	end
	return LuaConversationTemplate(t):getScreen(first)
end

local function gateObject()
	local id = readData("RebelNight:gate")
	local o = id~=0 and getSceneObject(id)
	if here(o,gate) and SceneObject(o):getTemplateObjectPath()=="object/tangible/furniture/all/frn_all_data_terminal_free_s1.iff" then return o end
end
local function close(p,o)
	return here(p,gate) and o and able(p) and gateObject() and oid(o)==readData("RebelNight:gate")
		and SceneObject(p):getDistanceTo(o)<=4 and not CreatureObject(p):isInCombat()
end
local function party(p,o)
	local result,seen = {p},{[oid(p)]=true}
	if CreatureObject(p):isGrouped() then
		-- CreatureObject is a shared Lua proxy. Rebind before each group read.
		for i=0,CreatureObject(p):getGroupSize()-1 do
			local m = CreatureObject(p):getGroupMember(i)
			if not m then return nil,"A group member is unavailable. Gather everyone at the gate." end
			if SceneObject(m):isPlayerCreature() and not seen[oid(m)] then
				seen[oid(m)]=true
				result[#result+1]=m
			end
		end
	end
	if #result>capacity then return nil,"The loading collar takes at most eight visitors." end
	local mission = false
	for _,m in ipairs(result) do
		local name = CreatureObject(m):getFirstName()
		if not online(m) or not here(m,gate) or SceneObject(m):getDistanceTo(o)>12 then return nil,name.." must join you at the last gate." end
		if not able(m) or CreatureObject(m):isInCombat() or not orders(m) then return nil,name.." needs Rebel clearance and personal orders from Kleya." end
		if reservation(m) then return nil,name.." already has a reserved berth." end
		if not helper(m) then mission=true end
	end
	if not mission then return nil,"Join a Rebel who still needs the inspection." end
	table.sort(result,function(a,b) return oid(a)<oid(b) end)
	return result
end
local function roster(team)
	local ids,names={},{}
	for i,m in ipairs(team) do
		ids[i]=tostring(oid(m))
		names[i]=CreatureObject(m):getFirstName()
	end
	return table.concat(ids,","),table.concat(names,", ")
end
local function available()
	for _,r in ipairs(roots) do if read(r,"expiry")==0 and ready(r) then return r end end
end
function S:offer(p,o)
	if not close(p,o) or not eligible(p) then return end
	if not orders(p) then return tell(p,"Speak to Kleya beside this gate and bring your visitor's pass.") end
	local r = reservation(p)
	local ids,names
	if r then
		ids,names=readStringData(key(r,"ids")),readStringData(key(r,"names"))
	else
		local team,err = party(p,o)
		if not team then return tell(p,err) end
		if not available() then return tell(p,"All inspection berths are occupied. Try again shortly.") end
		ids,names=roster(team)
	end
	local minutes = r and math.ceil((read(r,"expiry")-now())/60) or 120
	local box = SuiMessageBox.new(sp,"confirm")
	PlayerObject(CreatureObject(p):getPlayerObject()):closeSuiWindowType(window)
	box.setTitle("Orison   /   Orbital Berth 12")
	local extra = ""
	if r and read(r,"empty")>0 then extra="\nEmpty berth held for "..math.ceil((grace+read(r,"empty")-now())/60).." more minutes." end
	box.setPrompt("INSPECTION PARTY\n"..names.."\n\nTime remaining   "..minutes.." min"..extra.."\nReturn berth   Coruscant Starport, West Departures, last gate.\n\nEach person boards separately. The first boarding reserves this list. The berth is released 15 minutes after the last visitor leaves. Walk through the collar to the viewing room. The return terminal is just inside the collar.")
	box.setTargetNetworkId(oid(o))
	box.setForceCloseDistance(4)
	box.setWindowType(window)
	box.setProperty("","Size","620,455")
	box.setStoredData("caller",tostring(oid(p)))
	box.setStoredData("team",ids)
	box.setStoredData("stamp",tostring(r and read(r,"stamp") or 0))
	box.setStoredData("pass","p"..get(p,"visitorPassSerial"))
	box.setStoredData("until",tostring(now()+60))
	box.setOkButtonText(r and "Reboard" or "Board")
	box.setCancelButtonText("Wait")
	put(p,"orisonPage",box.sendTo(p) or "")
end

-- The final callback queues a short task on the same gate for every party.
-- ScreenPlayTask locks its target for the callback, serializing competing claims.
function S:confirm(p,sui,event)
	if not p or not sui or not SceneObject(p):isPlayerCreature() then return end
	local raw = LuaSuiBoxPage(sui):getSuiPageData()
	if not raw then return end
	local page = LuaSuiPageData(raw)
	if page:getStoredData("caller")~=tostring(oid(p)) or page:getPageId()~=tonumber(get(p,"orisonPage")) then return end
	put(p,"orisonPage","")
	local o = getSceneObject(page:getTargetNetworkId())
	if tonumber(event)~=0 or not close(p,o) or not orders(p) then return end
	if now()>tonumber(page:getStoredData("until")) then return tell(p,"The list has expired. Review it again.") end
	if page:getStoredData("pass")~="p"..get(p,"visitorPassSerial") then return end
	local token = tostring(page:getPageId())
	put(p,"boardingRequest",token)
	put(p,"boardingPass",page:getStoredData("pass"))
	put(p,"boardingTeam",page:getStoredData("team"))
	put(p,"boardingStamp",page:getStoredData("stamp"))
	put(p,"boardingUntil",now()+6)
	createEvent(50,sp,"board",o,tostring(oid(p))..":"..token)
end
local function travel(p,x,y,z,c)
	if CreatureObject(p):isRidingMount() then CreatureObject(p):dismount() end
	-- The ship and West Departures share a planet, but have different parent cells.
	SceneObject(p):switchZone(zone,x,y,z,c)
	return here(p,c)
end
local function shore(p,deferSync)
	local arrived
	if cell(gate,37000196) then arrived=travel(p,-45,.975,9,gate)
	else arrived=travel(p,-119,40,3216,0) end
	if not arrived then
		local r = S:instance(p)
		if r then set(r,"empty",0) end
		tell(p,"Return transfer failed. Try again.")
		return false
	end
	if not deferSync then S:sync(p,true) end
	return true
end
function S:disembark(p,r)
	if self:instance(p)~=r then return end
	self:playerLoggedOut(p)
	return shore(p,true)
end
function S:board(o,arg)
	local id,token = arg:match("^(%d+):(%-?%d+)$")
	local p = id and getSceneObject(tonumber(id))
	if not p or get(p,"boardingRequest")~=token then return end
	put(p,"boardingRequest","")
	if not close(p,o) or not orders(p) or now()>tonumber(get(p,"boardingUntil")) then return end
	if get(p,"boardingPass")~="p"..get(p,"visitorPassSerial") then return end
	local r,ids = reservation(p),get(p,"boardingTeam")
	local stamp = tonumber(get(p,"boardingStamp"))
	if r then
		if readStringData(key(r,"ids"))~=ids or (stamp~=0 and stamp~=read(r,"stamp")) then
			return tell(p,"Your reservation changed. Check the passenger list again.")
		end
		if not ready(r) then return tell(p,"The collar is resetting. Try again shortly.") end
	else
		if stamp~=0 then return tell(p,"That reservation ended. Assemble a new list at the gate.") end
		local team,err = party(p,o)
		if not team then return tell(p,err) end
		local current,names = roster(team)
		if current~=ids then return tell(p,"Your party changed. Review the new list before boarding.") end
		r = available()
		if not r then return tell(p,"The last berth was just taken. Please try again.") end
		for i,m in ipairs(team) do set(r,"id"..i,oid(m)) end
		set(r,"count",#team)
		writeStringData(key(r,"names"),names)
		writeStringData(key(r,"ids"),ids)
		set(r,"stamp",getTimestampMilli())
		set(r,"expiry",now()+duration)
		if RebelAccounted then RebelAccounted:tick(r) end
	end
	local i = slot(r,p)-1
	if not travel(p,(i%3-1)*.91,0,31-math.floor(i/3)*1.15,r+1) then
		return tell(p,"Boarding failed. Use the passenger comlink to try again.")
	end
	set(r,"empty",0)
	if stage(p)==2 then advance(p,3) else self:sync(p,true) end
	if stage(p)<5 then
		tell(p,"Orison. Walk down the loading collar, through Inspection and into the viewing room. Lot 41 is in the first pair of cases.")
	elseif RebelAccounted then RebelAccounted:directions(p,r) end
end
local function inspect(p)
	local r,n = location(p)
	if not r then return end
	if S:instance(p)~=r then
		tell(p,"Your inspection clearance has ended. Returning to West Departures.")
		shore(p)
		return
	end
	if stage(p)==2 then advance(p,3) end
	if n==3 and stage(p)==3 then
		advance(p,4)
		tell(p,"There is a single bid on the entire floor. Use the terminal below the green cup on the first case to your left. Choose 'Read sale docket'.")
	end
end
local function clear(r)
	for i=1,read(r,"count") do set(r,"id"..i,0) end
	for _,k in ipairs({"count","stamp","expiry","empty"}) do set(r,k,0) end
	writeStringData(key(r,"ids"),"")
	writeStringData(key(r,"names"),"")
end
local function occupied(r)
	local found=false
	for i=1,read(r,"count") do
		local p = getSceneObject(read(r,"id"..i))
		if online(p) and location(p)==r and S:instance(p)==r then found=true end
	end
	return found
end
local function monitor(r)
	if read(r,"expiry")==0 then return end
	local active=valid(r)
	for i=1,read(r,"count") do
		local p = getSceneObject(read(r,"id"..i))
		if online(p) and location(p)==r then inspect(p) end
	end
	if not active then clear(r)
	elseif occupied(r) then set(r,"empty",0)
	elseif read(r,"empty")==0 then set(r,"empty",now()) end
end
function S:pulse(_,run)
	if tonumber(run)~=read(0,"run") or not isZoneEnabled(zone) then return end
	if now()>=read(0,"staff") then staff() set(0,"staff",now()+30) end
	for _,r in ipairs(roots) do
		monitor(r)
		if RebelAccounted then RebelAccounted:tick(r) end
		if RebelReturns then RebelReturns:tick(r) end
	end
	createEvent(2000,sp,"pulse",gateObject(),run)
end
function S:start()
	if not isZoneEnabled(zone) then return end
	set(0,"run",read(0,"run")+1)
	set(0,"staff",0)
	self:pulse(nil,tostring(read(0,"run")))
end
function S:playerLoggedIn(p)
	if not p or not location(p) then return end
	inspect(p)
	local r = self:instance(p)
	if r then set(r,"empty",0) end
end
function S:playerLoggedOut(p)
	local r = location(p)
	if not r or not valid(r) or not slot(r,p) then return end
	for i=1,read(r,"count") do
		local other = getSceneObject(read(r,"id"..i))
		if online(other) and oid(other)~=oid(p) and location(other)==r then return end
	end
	if read(r,"empty")==0 then set(r,"empty",now()) end
end

local notes = {
	tools="26B   TAL   70 credits. Valuation contested. A loop of cord has been tied through the empty place where a little file ought to be.",
	coat="26A   TAL   6 credits. A porter's coat, accepted under the name of the man wearing it. You recognize Eri's stitches on the cuff.",
	case="58   DAL   14 credits. Household papers. The photograph has a second crease where somebody folded it to fit a smaller pocket.",
	cup="41   VENN   2 credits. One green cup. Handle detached. One bid entered by Brann Tal. [In the space for delivery instructions he has written, 'Leave the pieces together. I'll mend it.']"
}
local function identify(p,o)
	local r = location(p)
	if not r or not o or not able(p) or not here(o,parent(p)) or SceneObject(p):getDistanceTo(o)>4 then return end
	for k in pairs(posts) do
		if read(r,k)==oid(o) and at(r,k) and (k=="back" or S:instance(p)==r) then return k,r end
	end
end
RaelOrisonMenu = {}
function RaelOrisonMenu:fillObjectMenuResponse(o,menu,p)
	local k = identify(p,o)
	if k then LuaObjectMenuResponse(menu):addRadialMenuItem(20,3,k=="back" and "Return to West Departures" or "Read sale docket") end
end
function RaelOrisonMenu:handleObjectMenuSelect(o,p,option)
	if option~=20 then return 0 end
	local k,r = identify(p,o)
	if not k then return 0 end
	if k=="back" then
		if CreatureObject(p):isInCombat() then tell(p,"You cannot leave while in combat.") return 0 end
		S:playerLoggedOut(p)
		shore(p)
	else
		inspect(p)
		if S:instance(p)~=r then return 0 end
		tell(p,notes[k])
		if stage(p)==5 and RebelAccounted then RebelAccounted:docket(p,o,r,k) end
		if k=="cup" and stage(p)==4 and not helper(p) then
			put(p,"cupBidder","brann")
			advance(p,5)
			tell(p,"Brann Tal is the only bidder. Use this docket again to match the green cup. Match the tools and coat at their cases too.")
		end
	end
	return 0
end