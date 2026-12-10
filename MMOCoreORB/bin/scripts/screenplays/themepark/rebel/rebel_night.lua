-- In Good Hands, 10. CT-71 is a private story departure. Never change the
-- public shuttle timetable, or make a character's decision on a timeout.
RebelNight = ScreenPlay:new {screenplayName="RebelNight"}
registerScreenPlay("RebelNight",true)
local S = RebelNight
local Journal = require("managers.quest.journal")
local quest = Journal.key("crsc_rael_one_night")
local file = "RebelAntiquities"
local function get(p,k) return readScreenPlayData(p,file,k) end
local function put(p,k,v) writeScreenPlayData(p,file,k,tostring(v)) end
local function stage(p) return tonumber(get(p,"nightStage")) or 0 end
local function ready(p)
	local ghost = p and CreatureObject(p):getPlayerObject()
	return ghost and PlayerObject(ghost):hasBadge(THEME_PARK_REBEL_BADGE)
		and CreatureObject(p):getFaction() == FACTIONREBEL and get(p,"account") == "1"
		and get(p,"stage") == "5" and get(p,"bidderStage") == "7" and get(p,"brannFlight") == "CT-71"
		and get(p,"brannTicket") == "26" and get(p,"eriSafe") == "1"
end

function S:sync(p,refresh)
	if not ready(p) then return end
	local n = stage(p)
	if refresh and get(p,"nightPage") ~= "" then put(p,"nightPage","") end
	RebelAppraisal.record(p,quest,n,4)
	if n == 4 and RebelEmpties then RebelEmpties:sync(p,refresh) end
	local mark = n == 4 and "done" or n >= 2 and "gallery" or "gate"
	local old = get(p,"nightMark")
	if old == mark and not refresh then return end
	if mark == "done" then
		if old ~= mark then Journal.clearWaypoint(p,quest) end
	elseif mark == "gallery" then
		if not Journal.waypoint(p,quest,"coruscant",-2014,40,-23,"Galactic Antiquities - Luthen Rael","") then return end
	else
		if not Journal.waypoint(p,quest,"coruscant",-164,41,3143,"Last Boarding Gate - West Departures","") then return end
	end
	put(p,"nightMark",mark)
end
local function advance(p,n)
	put(p,"nightStage",n)
	S:sync(p,false)
end

local room = 37000211
local terminal = "object/tangible/furniture/all/frn_all_data_terminal_free_s1.iff"
local gateKey = "RebelNight:gate"
local runKey = "RebelNight:run"
local function here(o,cell)
	return o and SceneObject(o):getParentID() == cell and SceneObject(o):getZoneName() == "coruscant"
end
local function valid(o)
	return here(o,room) and SceneObject(o):getTemplateObjectPath() == terminal
end
function S:staff(_,run)
	if tonumber(run) ~= readData(runKey) or not isZoneEnabled("coruscant") then return end
	local id = readData(gateKey)
	if (id == 0 or not valid(getSceneObject(id))) and here(getSceneObject(room),37000196) then
		local o = spawnSceneObject("coruscant",terminal,-45,.975,11,room,math.rad(180))
		if valid(o) then
			SceneObject(o):setCustomObjectName("Last Boarding Gate - Passenger Comlink")
			SceneObject(o):setObjectMenuComponent("RaelBoardingMenu")
			writeData(gateKey,SceneObject(o):getObjectID())
		else
			if o then SceneObject(o):destroyObjectFromWorld() end
			printLuaError("RebelNight: could not place the passenger comlink")
		end
	end
	createEvent(60000,self.screenplayName,"staff",nil,run)
end
function S:start()
	if not isZoneEnabled("coruscant") then return end
	local run = readData(runKey)+1
	writeData(runKey,run)
	self:staff(nil,tostring(run))
end
local function usable(p,o)
	return here(p,room) and SceneObject(p):isPlayerCreature() and valid(o)
		and SceneObject(o):getObjectID() == readData(gateKey) and SceneObject(p):getDistanceTo(o) <= 4
		and not CreatureObject(p):isDead() and not CreatureObject(p):isIncapacitated() and ready(p)
end

local window = 15275
local pages = {
	gate={"Final boarding   /   CT-71",
		"The last footbridge is drawing back. A familiar voice cuts across the boarding chime.\n\nLUTHEN   Are you alone? Good. Cavo has left you a line into that cabin. Listen to me before you touch it.",
		{"Listen to Luthen.","listen"}},
	order={"CT-71   /   Orbital Berth 12",
		"LUTHEN   Brann agreed to one night. If you call, they'll have Cavo's private frequency. Tomorrow another porter will need it.\n\nLet it go. That's an order.\n\n[The cabin indicator turns green.]",
		{"Call the shuttle on Cavo's private comlink.","call"},
		{"Keep the channel closed and let it leave.","silent"}},
	call={"Private circuit   /   Cavo Brin",
		"The call will identify Cavo's comlink to the port. He will lose the use of it. The cabin is still answering.",
		{"Put me through to Brann Tal.","send"},{"Reconsider.","back"}},
	silent={"Receive only   /   CT-71",
		"The shuttle will clear the gate without hearing from you. Cavo can keep using the line.",
		{"Let the shuttle go.","wait"},{"Reconsider.","back"}},
	called={"CT-71   /   Last transmission",
		"BRANN   Is that you? Tell my sister I won't be there to open up. They're asking all of us who'd come and claim our things. I gave them her name. Was that all right?\n\n[The carrier cuts out. Cavo's frequency is flagged for inspection.]\n\nReturn to Luthen at Galactic Antiquities.",
		{"Put the receiver down.","close"}},
	silence={"CT-71   /   Gate closed",
		"[The cabin light goes out. A clerk reads the last instruction over the gate speaker.]\n\nCLERK   Every passenger, please give the name of someone who will claim your belongings. If you have no one, leave the line blank.\n\n[Cavo's private circuit is still clear.]\n\nReturn to Luthen at Galactic Antiquities.",
		{"Step away from the gate.","close"}}
}
local function display(p,o,id)
	local page = pages[id]
	if not page then return end
	PlayerObject(CreatureObject(p):getPlayerObject()):closeSuiWindowType(window)
	local box = SuiListBox.new(S.screenplayName,"transmit")
	box.setTitle(page[1])
	box.setPrompt(page[2])
	for i=3,#page do box.add(page[i][1],page[i][2]) end
	box.setWindowType(window)
	box.setTargetNetworkId(SceneObject(o):getObjectID())
	box.setForceCloseDistance(4)
	box.setStoredData("porter",tostring(SceneObject(p):getObjectID()))
	box.setStoredData("channel",id)
	box.setProperty("","Size","570,490")
	box.setOkButtonText((id == "call" or id == "silent") and "Confirm" or "Continue")
	box.setCancelButtonText("Step away")
	local pageID = box.sendTo(p)
	if stage(p) < 2 then put(p,"nightPage",pageID or 0) end
end
RaelBoardingMenu = {}
function RaelBoardingMenu:fillObjectMenuResponse(o,menu,p)
	if usable(p,o) then
		LuaObjectMenuResponse(menu):addRadialMenuItem(20,3,stage(p) < 2 and "Listen in on CT-71" or "Review the gate record")
		if RebelReturns and RebelReturns:finished(p) then
			LuaObjectMenuResponse(menu):addRadialMenuItem(123,3,"Read Tessa's private note")
		end
		if RebelPassenger and RebelLastBid:finished(p) then
			LuaObjectMenuResponse(menu):addRadialMenuItem(122,3,"Board the Orison")
		end
		if RebelLastBid and RebelLastBid:atGate(p) then
			LuaObjectMenuResponse(menu):addRadialMenuItem(121,3,"Scan Orison visitor's pass")
		end
	end
end
function RaelBoardingMenu:handleObjectMenuSelect(o,p,option)
	if option == 123 and usable(p,o) and RebelReturns then
		RebelReturns:private(p)
		return 0
	end
	if option == 122 and usable(p,o) and RebelPassenger then
		RebelPassenger:offer(p,o)
		return 0
	end
	if option == 121 and usable(p,o) and RebelLastBid then
		RebelLastBid:scan(p)
		return 0
	end
	if option == 20 and usable(p,o) then
		local n = stage(p)
		if n == 0 then CreatureObject(p):playMusicMessage("sound/crsc_rael_gate.snd") end
		display(p,o,n == 0 and "gate" or n == 1 and "order" or get(p,"shuttleCall"))
	end
	return 0
end
function S:transmit(p,sui,event,row)
	row = tonumber(row)
	if not p or not sui then return end
	local raw = LuaSuiBoxPage(sui):getSuiPageData()
	if not raw then return end
	local page = LuaSuiPageData(raw)
	local o = getSceneObject(page:getTargetNetworkId())
	if not usable(p,o) or page:getStoredData("porter") ~= tostring(SceneObject(p):getObjectID()) then return end
	if stage(p) >= 2 or page:getPageId() ~= tonumber(get(p,"nightPage")) then return end
	put(p,"nightPage","")
	if tonumber(event) ~= 0 or not row or row < 0 or row > 1 or row ~= math.floor(row) then return end
	local id = page:getStoredData("channel")
	local entry = pages[id] and pages[id][row+3]
	if not entry or page:getStoredData(tostring(math.floor(row))) ~= entry[2] then return end
	local action,n = entry[2],stage(p)
	if n == 0 and action == "listen" then
		advance(p,1)
		display(p,o,"order")
	elseif n == 1 and get(p,"shuttleCall") == "" then
		if action == "back" then
			display(p,o,"order")
		elseif action == "call" or action == "silent" then
			display(p,o,action)
		elseif action == "send" or action == "wait" then
			-- Keep this for the later choice between Cavo's report and Eri's boarding card.
			local decision = action == "send" and "called" or "silence"
			put(p,"shuttleCall",decision)
			put(p,"cavoLink",decision == "called" and "lost" or "intact")
			advance(p,2)
			display(p,o,decision)
			CreatureObject(p):playMusicMessage(decision == "called" and "sound/crsc_rael_cut.snd" or "sound/crsc_rael_clear.snd")
		end
	end
end

-- The existing veteran conversation checks the gallery, player and distance.
local accounts = {
	called={"I spoke to Brann before the line went dead.","rael_night_called"},
	silence={"I let the shuttle go. I heard the clerk.","rael_night_silence"}
}
function S:offer(p,result)
	if not ready(p) then return end
	local n = stage(p)
	local option = accounts[get(p,"shuttleCall")]
	local view = LuaConversationScreen(result)
	if n == 2 and option then
		if view:getScreenID() == "gallery_veteran" then
			view:setCustomDialogText("[Luthen turns the sign on the door. A packing slip lies on the counter.] Close the door, would you? What happened at the gate?")
		end
		view:addOption(option[1],option[2])
	elseif n == 3 then
		if view:getScreenID() == "gallery_veteran" then
			view:setCustomDialogText("[The transport schedule is still open on the counter beside an old packing slip.] Take another look.")
		end
		view:addOption("Show me those sixty departures again.","rael_night_schedule")
	end
end
function S:gallery(p,npc,id)
	if not npc or not ready(p) or not SceneObject(npc):isAiAgent() or AiAgent(npc):getCreatureTemplateName() ~= "luthen_rael"
		or CreatureObject(npc):isDead() then return false end
	local n = stage(p)
	local option = accounts[get(p,"shuttleCall")]
	if not option then return false end
	local session = CreatureObject(p):getConversationSession()
	local last = session and LuaConversationSession(session):getLastConversationScreen()
	local from = last and LuaConversationScreen(last):getScreenID()
	if n == 2 then
		local detail = get(p,"shuttleCall") == "called" and "rael_night_sister" or "rael_night_clerk"
		if id == option[2] or (id == detail and from == option[2]) then return true end
		if id == "rael_night_schedule" and from == detail then
			advance(p,3)
			return true
		end
	elseif n == 3 then
		if id == "rael_night_schedule" or id == "rael_night_name" or id == "rael_night_time" or id == "rael_night_berth" then return true end
		if id == "rael_night_empty" and from == "rael_night_name" then
			advance(p,4)
			return true
		end
	end
	return false
end