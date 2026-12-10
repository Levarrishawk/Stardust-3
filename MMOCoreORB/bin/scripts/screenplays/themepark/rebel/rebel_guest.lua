-- In Good Hands, 16. Only the accompanist's walk to the keys is shared.
RebelGuest = ScreenPlay:new {screenplayName="RebelGuest"}
registerScreenPlay("RebelGuest",false)
local S = RebelGuest
local Journal = require("managers.quest.journal")
local quest = Journal.key("crsc_rael_guest")
local file = "RebelAntiquities"
local function get(p,k) return readScreenPlayData(p,file,k) end
local function put(p,k,v) writeScreenPlayData(p,file,k,tostring(v)) end
local function stage(p) return tonumber(get(p,"guestStage")) or 0 end
local room = 35791593
local function oid(o) return SceneObject(o):getObjectID() end
local function marks(p,n)
	if n == 2 and get(p,"tessaRecognition") == "recognized" then return "Orlan Vey - separate accounts" end
	return ({[0]="Orlan Vey - the performance","Orlan Vey - a familiar face","Accompanist - beside the instrument",
		"Lenn Ardo - concert programme","Seat 12 - beside Vey","Seat 12 - collection ticket","done"})[n]
end
function S:sync(p,refresh)
	if not RebelListener:finished(p) then return end
	local n = stage(p)
	local mark = marks(p,n)
	if not mark then return end
	if refresh and get(p,"guestPage") ~= "" then put(p,"guestPage","") end
	RebelAppraisal.record(p,quest,n,6)
	if n==6 and RebelChair then RebelChair:sync(p,refresh) end
	if get(p,"guestMark") == mark and not refresh then return end
	if n == 6 then
		Journal.clearWaypoint(p,quest)
	elseif not Journal.waypoint(p,quest,"chandrila",221,6,-2843,mark,"") then
		return
	end
	put(p,"guestMark",mark)
end
local function advance(p,n)
	put(p,"guestStage",n)
	S:sync(p,false)
end
function S:finished(p)
	return RebelListener:finished(p) and stage(p)==6 and get(p,"collectionTicket")=="26"
end

-- One performer for the room. A second invitation during a recital leaves her at the keys.
local x,z = -11.85,-14.42
local function performer() return RebelListener:performer() end
local function token(o) return "RebelGuest:cue:"..oid(o) end
local function settle(o,px,pz,yaw)
	local ai = AiAgent(o)
	ai:clearPatrolPoints()
	ai:clearCurrentPath()
	ai:addObjectFlag(AI_STATIONARY)
	ai:setHomeLocation(px,1.6,pz,getSceneObject(room))
	local s = SceneObject(o)
	if math.abs(s:getPositionX()-px)>.12 or math.abs(s:getPositionY()-pz)>.12 then
		s:teleport(px,1.6,pz,room)
	end
	s:updateDirection(math.rad(yaw))
end
function S:atKeys(o)
	local live = performer()
	if not o or not live or oid(o)~=oid(live) or readData(token(o))~=1 then return end
	settle(o,x,z,180)
	writeData(token(o),2)
end
local function cue()
	local o = performer()
	if not o then return false end
	if readData(token(o))==0 then
		writeData(token(o),1)
		local ai = AiAgent(o)
		ai:removeObjectFlag(AI_STATIONARY)
		ai:clearPatrolPoints()
		ai:clearCurrentPath()
		ai:setMovementState(AI_PATROLLING)
		ai:setNextPosition(x,1.6,z,room)
		ai:executeBehavior()
		createEvent(2500,S.screenplayName,"atKeys",o,"")
	end
	return true
end
function S:checkRoom(o,post)
	if not o then return end
	local state = readData(token(o))
	for _,p in ipairs(SceneObject(o):getPlayersInRange(12) or {}) do
		if SceneObject(p):getParentID()==room and RebelListener:finished(p) then
			local n = stage(p)
			if n>=1 and n<=3 then cue() return end
		end
	end
	if state==2 then
		settle(o,post[2],post[4],post[5])
		deleteData(token(o))
	end
end

function S:greeting(p,role)
	local n = stage(p)
	if role=="vey" then
		if n==0 then return "guest_call" end
		if n==1 then return "guest_light" end
		if n==2 and get(p,"tessaRecognition")=="recognized" then
			return get(p,"veyOsa")=="lie" and "guest_ledger" or "guest_apart"
		end
		if n==2 then return "guest_keys" end
		return "guest_quiet"
	elseif role=="accompanist" then
		if n<2 then return "guest_wings" end
		if n==2 and get(p,"tessaRecognition")=="applauded" then return "guest_hands" end
		if n==2 then return "guest_separate" end
		return "guest_playing"
	elseif role=="usher" then
		if n==3 then return "guest_usher" end
		if n==4 or n==5 then return "guest_aisle" end
		if n==6 then return "guest_movers" end
		return "guest_wait"
	end
end
function S:reply(t,p,screen,first,id,from)
	if id==first then
		if first=="guest_light" or first=="guest_hands" or first=="guest_apart" or first=="guest_ledger" then cue() end
		return screen
	end
	if first=="guest_call" and from==first and id=="guest_light" then
		if not cue() then return LuaConversationTemplate(t):getScreen("guest_delay") end
		advance(p,1)
		return screen
	elseif first=="guest_light" and from==first and (id=="guest_name" or id=="guest_clap") then
		local silent = id=="guest_clap"
		put(p,"tessaRecognition",silent and "applauded" or "recognized")
		advance(p,2)
		if silent then CreatureObject(p):doAnimation("applause_excited") end
		return screen
	elseif ((first=="guest_apart" or first=="guest_ledger") and from==first and id=="guest_account")
		or (first=="guest_hands" and from==first and id=="guest_whisper") then
		return screen
	elseif ((first=="guest_apart" or first=="guest_ledger") and from=="guest_account" and id=="guest_heard")
		or (first=="guest_hands" and from=="guest_whisper" and id=="guest_duet") then
		local o = performer()
		if not o then return LuaConversationTemplate(t):getScreen("guest_delay") end
		CreatureObject(o):doAnimation("manipulate_medium")
		CreatureObject(p):playMusicMessage("sound/crsc_rael_duetlive.snd")
		put(p,"tessaTiming","early")
		advance(p,3)
		return screen
	elseif first=="guest_usher" and from==first and id=="guest_circle" then
		put(p,"guestProgramme",12)
		advance(p,4)
		return screen
	end
	return LuaConversationTemplate(t):getScreen("pause")
end

-- The search is separate from the client's Sit command. Never move or consume a shared chair.
local window = 15280
local function seat(p,o)
	local n = stage(p)
	if (n==4 or n==5) and get(p,"guestProgramme")=="12" then return RebelListener:chair(p,o) end
end
RaelGuestChairMenu = {}
function RaelGuestChairMenu:fillObjectMenuResponse(o,menu,p)
	if RebelChair and RebelChair:canPack(p,o) then
		LuaObjectMenuResponse(menu):addRadialMenuItem(121,3,"Collect Seat 12")
	end
	if seat(p,o) then LuaObjectMenuResponse(menu):addRadialMenuItem(120,3,"Search upholstery") end
end
function RaelGuestChairMenu:handleObjectMenuSelect(o,p,option)
	if option==121 and RebelChair then RebelChair:pack(p,o) return 0 end
	if option~=120 then return 0 end
	local k = seat(p,o)
	if not k then return 0 end
	if k==11 then
		CreatureObject(p):sendSystemMessage("Eleven. The cloth is worn smooth. The circle on your programme is around twelve, across Vey by the aisle.")
		return 0
	end
	if stage(p)==4 then advance(p,5) end
	PlayerObject(CreatureObject(p):getPlayerObject()):closeSuiWindowType(window)
	local box = SuiListBox.new(S.screenplayName,"recover")
	box.setTitle("Seat 12   /   Hanna City Hotel")
	box.setPrompt("Someone has stitched the cushion shut with a single long strand of silver wire. Under the loose end, a green corner of paper catches on your sleeve.\n\nCOLLECTION   26\nPorter coat     B. Tal\nPresent at the ground-floor cage after the performance.\n\nYou watched Brann take this number off Eri's collar. The clerk told you he had gone home.")
	box.add("Slip the ticket into your programme and smooth the cloth.","ticket")
	box.setTargetNetworkId(oid(o))
	box.setForceCloseDistance(4)
	box.setWindowType(window)
	box.setStoredData("reader",tostring(oid(p)))
	box.setProperty("","Size","605,510")
	box.setOkButtonText("Take ticket")
	box.setCancelButtonText("Leave it")
	put(p,"guestPage",box.sendTo(p) or 0)
	return 0
end
function S:recover(p,sui,event,row)
	if not p or not sui then return end
	local raw = LuaSuiBoxPage(sui):getSuiPageData()
	if not raw then return end
	local page = LuaSuiPageData(raw)
	if page:getStoredData("reader")~=tostring(oid(p)) or page:getPageId()~=tonumber(get(p,"guestPage")) then return end
	put(p,"guestPage","")
	if tonumber(event)~=0 or tonumber(row)~=0 or page:getStoredData("0")~="ticket" then return end
	if stage(p)~=5 or seat(p,getSceneObject(page:getTargetNetworkId()))~=12 then return end
	put(p,"collectionTicket",26)
	advance(p,6)
	CreatureObject(p):sendSystemMessage("Brann Tal's collection ticket is folded into your programme. Return to the concert room after the party.")
end
