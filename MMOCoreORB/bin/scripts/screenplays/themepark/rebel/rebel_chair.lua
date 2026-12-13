-- In Good Hands, 17. Clearing the room is personal. Other guests still need the concert.
RebelChair = ScreenPlay:new {screenplayName="RebelChair"}
registerScreenPlay("RebelChair",true)
local S = RebelChair
local Journal = require("managers.quest.journal")
local quest = Journal.key("crsc_rael_chair")
local file = "RebelAntiquities"
local function get(p,k) return readScreenPlayData(p,file,k) end
local function put(p,k,v) writeScreenPlayData(p,file,k,tostring(v)) end
local function stage(p) return tonumber(get(p,"chairStage")) or 0 end
local function ready(p) return RebelGuest:finished(p) end
local zone,landing,ground = "chandrila",35791591,35791588
local stops = {[0]="Hotel landing - movers","Concert room - Seat 12","Landing - service lift keypad",
	"Ground floor - collection cage","Tessa Kord - collection cage","Recording bench - coat",
	"Recording bench - tools","Recording bench - green cup","Tessa Kord - the boy","done"}
function S:sync(p,refresh)
	if not ready(p) then return end
	local n = stage(p)
	local mark = stops[n]
	if not mark then return end
	if refresh and get(p,"chairPage")~="" then put(p,"chairPage","") end
	RebelAppraisal.record(p,quest,n,9)
	if n==9 and RebelCatalogue then RebelCatalogue:sync(p,refresh) end
	if get(p,"chairMark")==mark and not refresh then return end
	if n==9 then
		Journal.clearWaypoint(p,quest)
	elseif not Journal.waypoint(p,quest,zone,221,6,-2843,mark,"") then return end
	put(p,"chairMark",mark)
end
local function advance(p,n)
	put(p,"chairStage",n)
	S:sync(p,false)
end
function S:finished(p)
	return ready(p) and stage(p)==9 and get(p,"chairReels")=="3" and get(p,"chairCage")=="26"
end
local function previous(p)
	local session = CreatureObject(p):getConversationSession()
	local last = session and LuaConversationSession(session):getLastConversationScreen()
	return last and LuaConversationScreen(last):getScreenID()
end

local prefix = "RebelChair:"
local actors = "crsc_rael_chair_"
local function oid(o) return SceneObject(o):getObjectID() end
local function here(o,cell)
	return o and SceneObject(o):getZoneName() == zone and SceneObject(o):getParentID() == cell
end
local function near(p,o,cell)
	return here(o,cell) and here(p,cell) and SceneObject(p):isPlayerCreature()
		and not CreatureObject(p):isDead() and not CreatureObject(p):isIncapacitated()
		and SceneObject(p):getDistanceTo(o) <= 4 and ready(p)
end


local chairPath = "object/tangible/furniture/modern/crsc_rael_seat_twelve.iff"
local lift = "object/static/item/crsc_rael_service_lift.iff"
local keypad = "object/tangible/dungeon/keypad_terminal.iff"
local posts = {
	mover={landing,-12.04,1.6,-11.87,-66},
	porter={landing,-11.21,1.6,-10.42,-147},
	packing={landing,-11.12,1.6,-11.60,0,"object/static/item/item_crate_clothing_small.iff"},
	upper={landing,-19.93,1.6,-11.26,90,lift,"Hotel Service Lift - Collections"},
	lower={ground,.25,1,-18.93,0,lift,"Hotel Service Lift - Meeting Rooms"},
	cage={ground,8,1,-16.54,0,"object/static/item/crsc_rael_collection_cage.iff","Bonded Collections - Ticket Gate"},
	-- The brass lift and cage are static scenery. Mount targetable controls on the call plates.
	upperPad={landing,-19.81,2.73,-12.28,90,keypad,"Service Lift Keypad - Collections"},
	lowerPad={ground,1.27,2.13,-18.81,0,keypad,"Service Lift Keypad - Meeting Rooms"},
	ticketPad={ground,5.44,2.13,-17.00,-90,keypad,"Bonded Collections - Ticket Reader"},
	releasePad={ground,5.56,2.13,-17.21,90,keypad,"Bonded Collections - Gate Release"},
	tessa={ground,8.83,1,-15.26,-135},
	bench={ground,9,1,-16.54,0,"object/tangible/furniture/modern/table_modern_style_01.iff","Effects Recording Bench"},
	rod={ground,9,1.895,-16.54,90,"object/static/item/item_tool_recording_rod.iff","Inventory Cylinders"},
	cabinet={ground,9.99,1,-17.73,-90,"object/static/item/item_storage_cabinet_01.iff"},
	box={ground,8.82,1,-17.94,0,"object/static/item/item_container_plain_s04.iff"},
	light={ground,10.03,1,-15.02,0,"object/tangible/furniture/all/frn_all_lamp_free_s03_lit.iff"}
}
local function valid(o,k,d)
	if not here(o,d[1]) then return false end
	if d[6] then return SceneObject(o):getTemplateObjectPath() == d[6] end
	return SceneObject(o):isAiAgent() and AiAgent(o):getCreatureTemplateName() == actors..k
		and not CreatureObject(o):isDead()
end
local function post(k)
	local id = readData(prefix..k)
	local o = id ~= 0 and getSceneObject(id)
	if valid(o,k,posts[k]) then return o end
end
local function place(k,d)
	if post(k) then return true end
	local o
	if d[6] then
		o = spawnSceneObject(zone,d[6],d[2],d[3],d[4],d[1],math.rad(d[5]))
		if o and d[7] then
			SceneObject(o):setCustomObjectName(d[7])
			SceneObject(o):setObjectMenuComponent("RaelCollectionsMenu")
		end
	else
		o = spawnMobile(zone,actors..k,0,d[2],d[3],d[4],d[5],d[1])
		if o then
			AiAgent(o):addObjectFlag(AI_STATIONARY)
		end
	end
	if not valid(o,k,d) then
		if o then SceneObject(o):destroyObjectFromWorld() end
		return false
	end
	writeData(prefix..k,oid(o))
	return true
end
function S:staff(_,run)
	if tonumber(run) ~= readData(prefix.."run") or not isZoneEnabled(zone) then return end
	for k,d in pairs(posts) do
		local cell = getSceneObject(d[1])
		if here(cell,35791584) and SceneObject(cell):isCellObject() and not place(k,d) then
			printLuaError("RebelChair: missing "..k)
		end
	end
	createEvent(60000,self.screenplayName,"staff",nil,run)
end
function S:start()
	if not isZoneEnabled(zone) then return end
	local run = readData(prefix.."run")+1
	writeData(prefix.."run",run)
	self:staff(nil,tostring(run))
end

local function current(o,k)
	local target = post(k)
	return o and target and oid(o)==oid(target)
end
local function inCage(p)
	local s = SceneObject(p)
	local x,z = s:getPositionX(),s:getPositionY()
	return x>5.5 and x<10.5 and z> -18.54 and z< -14.54
end
local function tell(p,text) CreatureObject(p):sendSystemMessage(text) end

-- Each mover's order has one inventory serial. Never take the player's own furniture.
local function issued(p)
	local id = tonumber(get(p,"chairSerial"))
	if not id then return end
	local item = getSceneObject(id)
	if item and SceneObject(item):getTemplateObjectPath()==chairPath then return item end
end
local function carried(p)
	local item = issued(p)
	local bag = CreatureObject(p):getSlottedObject("inventory")
	if item and bag and SceneObject(item):isASubChildOf(bag) then return item end
end
function S:canPack(p,o)
	local n = stage(p)
	return (n==1 or n==2) and ready(p) and RebelListener:chair(p,o)==12
end
function S:pack(p,o)
	if not self:canPack(p,o) then return end
	if CreatureObject(p):hasState(SITTINGONCHAIR or 0x80000)==1 then
		return tell(p,"Stand up before lifting the chair.")
	end
	if carried(p) then return tell(p,"You already have Seat 12. Use the keypad on the brass lift frame on the landing.") end
	if issued(p) then return tell(p,"The signed chair is still checked out. Bring it back to your inventory first.") end
	local bag = CreatureObject(p):getSlottedObject("inventory")
	if not bag or SceneObject(bag):isContainerFullRecursive() then return tell(p,"Make room in your inventory for Seat 12.") end
	local item = giveItem(bag,chairPath,-1)
	if not item then return tell(p,"The mover still has the chair. Try collecting it again.") end
	put(p,"chairSerial",oid(item))
	SceneObject(item):setCustomObjectName("Seat 12 - Hanna City Hotel (Bonded)")
	advance(p,2)
	tell(p,"You take Seat 12 from the movers. On the landing, use the keypad on the brass lift frame and choose Ride to collections.")
end

local function greeting(p,o)
	if current(o,"mover") and near(p,o,landing) then
		local n = stage(p)
		if n==0 then return "close" end
		if n==1 or (n==2 and not issued(p)) then return "fetch" end
		return "lift"
	end
	if current(o,"porter") and near(p,o,landing) then return "lift" end
	if not current(o,"tessa") or not near(p,o,ground) or not inCage(p) or get(p,"chairCage")~="26" then return "private" end
	local n = stage(p)
	if n==4 then
		local approach = get(p,"tessaRecognition")=="recognized" and "named" or "quiet"
		local answer = get(p,"tessaAnswer")
		if answer~="employee" and answer~="rescue" then answer="ask" end
		return approach.."_"..answer
	end
	if n>=5 and n<=7 then return "bench" end
	if n==8 then return "handle" end
	if n==9 and RebelCatalogue then return RebelCatalogue:greeting(p) end
	return "private"
end
RaelChairHandler = conv_handler:new {}
function RaelChairHandler:getInitialScreen(p,o,t)
	return LuaConversationTemplate(t):getScreen(greeting(p,o))
end
function RaelChairHandler:runScreenHandlers(t,p,o,selected,screen)
	if not screen then return screen end
	local id,from = LuaConversationScreen(screen):getScreenID(),previous(p)
	local first = greeting(p,o)
	if first==id or id=="pause" then return screen end
	if id:sub(1,4)=="cat_" and RebelCatalogue and RebelCatalogue:reply(p,first,from,id) then return screen end
	if first=="close" and from==first and id=="order" then
		advance(p,1)
		return screen
	elseif first:match("^named_") or first:match("^quiet_") then
		local question = first:match("_(%w+)$")
		if (from==first and id==question) or (from==question and id=="sale")
			or (from=="sale" and id=="terms") or (from=="terms" and id=="dead") then return screen end
		if from=="dead" and id=="voices" then
			put(p,"chairQuestion",question)
			advance(p,5)
			return screen
		end
	elseif first=="handle" then
		if from==first and id=="green" then return screen end
		if from=="green" and id=="boy" then
			put(p,"greenCup","located")
			advance(p,9)
			return screen
		end
	end
	return LuaConversationTemplate(t):getScreen("pause")
end

-- Use the two sides of the ticket gate independently. Anyone inside can always leave.
local function action(p,o)
	if not p or not o or not SceneObject(p):isPlayerCreature() or CreatureObject(p):isDead()
		or CreatureObject(p):isIncapacitated() then return end
	if (current(o,"releasePad") or current(o,"cage")) and here(p,ground) and inCage(p) then return "exit" end
	if not ready(p) then return end
	local n = stage(p)
	if n>=2 and (current(o,"upperPad") or current(o,"upper")) and near(p,o,landing) then return "down" end
	if n>=3 and (current(o,"lowerPad") or current(o,"lower")) and near(p,o,ground) and not inCage(p) then return "up" end
	if n<3 or not here(p,ground) then return end
	if (current(o,"ticketPad") or current(o,"cage")) and math.abs(SceneObject(p):getPositionY()+16.54)<1.6
		and SceneObject(p):getPositionX()>=3 and SceneObject(p):getPositionX()<=5.5 then return "enter" end
	if n>=5 and inCage(p) and (current(o,"bench") or current(o,"rod")) and near(p,o,ground) then return "listen" end
end
local function move(p,x,h,z,cell)
	SceneObject(p):teleport(x,h,z,cell)
end
local labels={down="Ride to collections",up="Return to the landing",enter="Present ticket 26",exit="Release gate from inside",listen="Play inventory cylinders"}
RaelCollectionsMenu = {}
function RebelChair:atEntries(p,o)
	return action(p,o)=="listen" and RebelCatalogue and RebelCatalogue:comparing(p)
end
function RaelCollectionsMenu:fillObjectMenuResponse(o,menu,p)
	if RebelChair:atEntries(p,o) then LuaObjectMenuResponse(menu):addRadialMenuItem(121,3,"Compare sale entries") end
	local k = action(p,o)
	if k then LuaObjectMenuResponse(menu):addRadialMenuItem(20,3,labels[k]) end
end

local window = 15281
local reels = {
	{"26A   /   Porter's coat","One porter's coat. That's my stitching in the cuff. The man who brought it in was only wearing it for the night."},
	{"26B   /   Brann Tal","One case of tools. No, start it again. One case of tools. The little file belongs to my sister. She'll want it back."},
	{"41   /   Green cup","One green cup. Son? Keep the broken handle. I know how to fix it. I'll show you when I get home."}
}
function S:inventoryCaption(i) return reels[i][2] end
local function listen(p,o,i)
	local r = reels[i]
	local hint = i==2 and (get(p,"brannInventory")=="cylinder" and "You know the false start from the cylinder you caught on Yavin." or "The mark on the sleeve matches the label Hessa saved.") or ""
	if i==3 then hint = "The stylus keeps turning in an empty groove." end
	PlayerObject(CreatureObject(p):getPlayerObject()):closeSuiWindowType(window)
	local box = SuiListBox.new(S.screenplayName,"heard")
	box.setTitle("Property intake   /   "..r[1])
	box.setPrompt("Cylinder "..i.." of 3\n\n\""..r[2].."\"\n\n"..hint)
	box.add(i==3 and "Lift the stylus." or "Load the next cylinder.","next")
	box.add("Play this recording again.","again")
	box.setTargetNetworkId(oid(o))
	box.setForceCloseDistance(4)
	box.setWindowType(window)
	box.setStoredData("reader",tostring(oid(p)))
	box.setStoredData("reel",tostring(i))
	box.setProperty("","Size","605,505")
	box.setOkButtonText("Continue")
	box.setCancelButtonText("Step away")
	local id = box.sendTo(p)
	put(p,"chairPage",id or 0)
	if id then CreatureObject(p):playMusicMessage("sound/crsc_rael_reel_00"..i..".snd") end
end
function S:heard(p,sui,event,row)
	if not p or not sui then return end
	local raw = LuaSuiBoxPage(sui):getSuiPageData()
	if not raw then return end
	local page = LuaSuiPageData(raw)
	if page:getStoredData("reader")~=tostring(oid(p)) or page:getPageId()~=tonumber(get(p,"chairPage")) then return end
	put(p,"chairPage","")
	row = tonumber(row)
	if tonumber(event)~=0 or (row~=0 and row~=1) or page:getStoredData(row==0 and "0" or "1")~=(row==0 and "next" or "again") then return end
	local o = getSceneObject(page:getTargetNetworkId())
	local i = tonumber(page:getStoredData("reel"))
	if action(p,o)~="listen" or not i or not reels[i] then return end
	local n = stage(p)
	if n<8 and n~=4+i then return end
	if row==1 then return listen(p,o,i) end
	if n<8 then
		put(p,"chairReels",i)
		advance(p,n+1)
	end
	if i<3 then listen(p,o,i+1) end
end
function RaelCollectionsMenu:handleObjectMenuSelect(o,p,option)
	if option==121 and RebelChair:atEntries(p,o) then RebelCatalogue:compare(p,o) return 0 end
	if option~=20 then return 0 end
	local k = action(p,o)
	local n = k and stage(p)
	if k=="down" then
		if not post("lower") or not post("lowerPad") or not post("cage")
			or not post("ticketPad") or not post("releasePad") then
			tell(p,"Collections is still opening. Call the lift again in a moment.")
			return 0
		end
		if n==2 then
			local item = carried(p)
			if not item then
				tell(p,issued(p) and "Put the bonded chair back in your inventory." or "Collect Seat 12 again in the concert room. The mover kept the order.")
				return 0
			end
			put(p,"chairDelivered",get(p,"chairSerial"))
			advance(p,3)
			SceneObject(item):destroyObjectFromWorld()
			SceneObject(item):destroyObjectFromDatabase()
			tell(p,"A porter takes Seat 12 off the lift. Use the ticket reader on the brass gate across the room to present Brann's ticket.")
		end
		move(p,1.12,1,-17.35,ground)
	elseif k=="up" then
		if post("upper") then move(p,-18.74,1.6,-11.45,landing) end
	elseif k=="enter" then
		if not post("releasePad") or not post("tessa") or not post("bench") then
			tell(p,"The clerk is away from the gate. Try again in a moment.")
			return 0
		end
		if n==3 then
			put(p,"chairCage",get(p,"collectionTicket"))
			advance(p,4)
			tell(p,"The reader punches ticket 26. A woman on the other side turns an Imperial key.")
		end
		move(p,6.63,1,-16.54,ground)
	elseif k=="exit" then
		move(p,4.42,1,-16.54,ground)
	elseif k=="listen" then
		listen(p,o,n>=8 and 1 or n-4)
	end
	return 0
end
