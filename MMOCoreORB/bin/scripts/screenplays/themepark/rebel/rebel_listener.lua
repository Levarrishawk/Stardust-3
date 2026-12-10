-- In Good Hands, 15. Vey's showing occupies the middle meeting room in Hanna City Hotel.
RebelListener = ScreenPlay:new {screenplayName="RebelListener"}
registerScreenPlay("RebelListener",true)
local S = RebelListener
local Journal = require("managers.quest.journal")
local quest = Journal.key("crsc_rael_listener")
local file = "RebelAntiquities"
local function get(p,k) return readScreenPlayData(p,file,k) end
local function put(p,k,v) writeScreenPlayData(p,file,k,tostring(v)) end
local function stage(p) return tonumber(get(p,"listenerStage")) or 0 end
local function ready(p)
	return RebelConservator:finished(p) and get(p,"donorStage") == "6" and get(p,"showingInvite") == "confirmed"
end
local zone,room = "chandrila",35791593
local stops = {[0]="Orlan Vey - private showing","Orlan Vey - take a seat","Orlan Vey - release order",
	"Silver songbird - private showing","Workshop slip - private showing","Orlan Vey - the copy","done"}
function S:sync(p,refresh)
	if not ready(p) then return end
	local n = stage(p)
	local mark = stops[n]
	if not mark then return end
	if refresh and get(p,"listenerPage") ~= "" then put(p,"listenerPage","") end
	RebelAppraisal.record(p,quest,n,6)
	if n == 6 and RebelGuest then RebelGuest:sync(p,refresh) end
	if get(p,"listenerMark") == mark and not refresh then return end
	if n == 6 then
		Journal.clearWaypoint(p,quest)
	elseif not Journal.waypoint(p,quest,zone,221,6,-2843,mark,"") then
		return
	end
	put(p,"listenerMark",mark)
end
local function advance(p,n)
	put(p,"listenerStage",n)
	S:sync(p,false)
end
local function previous(p)
	local session = CreatureObject(p):getConversationSession()
	local last = session and LuaConversationSession(session):getLastConversationScreen()
	return last and LuaConversationScreen(last):getScreenID()
end

local prefix = "RebelListener:"
local actors = "crsc_rael_listener_"
local function oid(o) return SceneObject(o):getObjectID() end
local function here(o,cell)
	return o and SceneObject(o):getZoneName() == zone and SceneObject(o):getParentID() == cell
end
local function near(p,o,cell)
	return here(o,cell) and here(p,cell) and SceneObject(p):isPlayerCreature()
		and not CreatureObject(p):isDead() and not CreatureObject(p):isIncapacitated()
		and SceneObject(p):getDistanceTo(o) <= 4 and ready(p)
end

-- The centre aisle leads to Vey's two guest chairs. Keep the east end for the performance.
-- The static cafe chairs have a foot hardpoint 0.46 m forward of the chair origin.
local posts = {
	vey={room,-18.0,1.6,-17.99,0,nil,true},
	back={room,-18.0,1.6,-18.45,0,"object/static/item/item_chair_cafe_s01.iff"},
	seat1={room,-19.25,1.6,-18.05,15,"object/tangible/furniture/modern/chair_modern_style_01.iff"},
	seat2={room,-16.75,1.6,-18.05,-15,"object/tangible/furniture/modern/chair_modern_style_01.iff"},
	table={room,-18.0,1.6,-16.32,0,"object/tangible/furniture/all/frn_all_table_s02.iff","Private Showing - Silver Songbird"},
	bird={room,-18.12,2.356,-16.32,0,"object/static/item/crsc_rael_vey_songbird.iff","Alderaanian Songbird"},
	slip={room,-17.62,2.37,-16.32,0,"object/static/item/item_document.iff","Workshop Counterpart"},
	instrument={room,-11.85,1.6,-15.37,180,"object/static/item/item_music_omni_box.iff"},
	accompanist={room,-13.14,1.6,-14.18,92},
	lamp={room,-11.18,1.6,-14.10,0,"object/tangible/furniture/all/frn_all_lamp_free_s03_lit.iff"},
	usher={room,-14.12,1.6,-14.53,-50},
	seller={room,-13.85,1.6,-17.96,0,nil,true},
	guest={room,-12.60,1.6,-17.96,0,nil,true},
	left={room,-13.85,1.6,-18.42,0,"object/static/item/item_chair_cafe_s01.iff"},
	right={room,-12.60,1.6,-18.42,0,"object/static/item/item_chair_cafe_s01.iff"}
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
			SceneObject(o):setObjectMenuComponent("RaelSongbirdMenu")
		elseif o and (k=="seat1" or k=="seat2") then
			SceneObject(o):setCustomObjectName(k=="seat1" and "Seat 11" or "Seat 12")
			SceneObject(o):setObjectMenuComponent("RaelGuestChairMenu")
		end
	else
		o = spawnMobile(zone,actors..k,0,d[2],d[3],d[4],d[5],d[1])
		if o then
			AiAgent(o):addObjectFlag(AI_STATIONARY)
			if d[7] then CreatureObject(o):setState(SITTINGONCHAIR or 0x80000) end
		end
	end
	if not valid(o,k,d) then
		if o then SceneObject(o):destroyObjectFromWorld() end
		return false
	end
	writeData(prefix..k,oid(o))
	return true
end
function S:finished(p)
	return ready(p) and stage(p)==6
end
function S:performer()
	return post("accompanist")
end
function S:chair(p,o)
	if not near(p,o,room) or not self:finished(p) then return end
	for i=1,2 do
		local chair = post("seat"..i)
		if chair and oid(o)==oid(chair) then return 10+i end
	end
end
function S:staff(_,run)
	if tonumber(run) ~= readData(prefix.."run") or not isZoneEnabled(zone) then return end
	local cell = getSceneObject(room)
	if here(cell,35791584) and SceneObject(cell):isCellObject() then
		for k,d in pairs(posts) do
			if not place(k,d) then printLuaError("RebelListener: missing "..k) end
		end
		if RebelGuest then RebelGuest:checkRoom(post("accompanist"),posts.accompanist) end
	end
	createEvent(60000,self.screenplayName,"staff",nil,run)
end
function S:start()
	if not isZoneEnabled(zone) then return end
	local run = readData(prefix.."run")+1
	writeData(prefix.."run",run)
	self:staff(nil,tostring(run))
end

local function seated(p)
	if CreatureObject(p):hasState(SITTINGONCHAIR or 0x80000) ~= 1 then return false end
	for i=1,2 do
		local o = post("seat"..i)
		if o then
			local dx = SceneObject(p):getPositionX() - SceneObject(o):getPositionX()
			local dz = SceneObject(p):getPositionY() - SceneObject(o):getPositionY()
			if dx*dx + dz*dz < .8*.8 then return true end
		end
	end
	return false
end

local function greeting(p,o)
	if not near(p,o,room) or not SceneObject(o):isAiAgent() then return "private" end
	local role = (AiAgent(o):getCreatureTemplateName() or ""):match("^crsc_rael_listener_(%w+)$")
	if not role or not posts[role] or posts[role][6] or not post(role)
		or oid(o) ~= readData(prefix..role) then return "private" end
	if stage(p)==6 and RebelGuest then
		local nextLine = RebelGuest:greeting(p,role)
		if nextLine then return nextLine end
	end
	if role=="accompanist" then return "guest_wings" end
	if role ~= "vey" then return role end
	local n = stage(p)
	if n == 0 then return get(p,"guestRoll") == "short" and "short" or "original" end
	if n == 1 then return seated(p) and "osa" or "stand" end
	if n == 2 then return "case_"..get(p,"veyOsa") end
	if n == 3 then return "try" end
	if n == 4 then return "slip" end
	if n == 5 then return "back_"..get(p,"veyOsa") end
	return "wait"
end
RaelListenerHandler = conv_handler:new {}
function RaelListenerHandler:getInitialScreen(p,o,t)
	return LuaConversationTemplate(t):getScreen(greeting(p,o))
end
local answers = {lie=true,decline=true,artist=true}
function RaelListenerHandler:runScreenHandlers(t,p,o,selected,screen)
	if not screen then return screen end
	local id,from = LuaConversationScreen(screen):getScreenID(),previous(p)
	local first = greeting(p,o)
	if RebelGuest and id:sub(1,6)=="guest_" then
		return RebelGuest:reply(t,p,screen,first,id,from)
	end
	if first == id or id == "pause" then return screen end
	if first == "short" or first == "original" then
		if from == first and id == "names" then return screen end
		if from == "names" and id == "seat" then
			advance(p,1)
			return screen
		end
	elseif first == "osa" and from == first and answers[id] then
		put(p,"veyOsa",id)
		advance(p,2)
		return screen
	elseif first:sub(1,5) == "case_" then
		if (from == first or from == get(p,"veyOsa")) and id == "case" then return screen end
		if from == "case" and id == "promise" then
			-- The clerk actually hands over the case in A House Call.
			put(p,"osaTools","promised")
			advance(p,3)
			return screen
		end
	elseif first:sub(1,5) == "back_" then
		if from == first and id == "custody" then return screen end
		if from == "custody" and id == "listen" then return screen end
		if from == "listen" and id == "curtain" then
			advance(p,6)
			return screen
		end
	end
	return LuaConversationTemplate(t):getScreen("pause")
end

-- A player's ear test never rotates a shared object or plays over another visitor's trial.
local window = 15279
local pages = {
	test={"The silver bird   /   Winding key",
		"Five pins in the cylinder, a polished gap, then a catch linked to the head. Osa's bird turned to listen as soon as you answered. Try interrupting this one.",
		{"Sing the missing note early.","early"},
		{"Wait for the sixth beat.","beat"}},
	timing={"The silver bird   /   Escapement",
		"Five notes. You whistle before the sixth beat. The bird keeps looking straight ahead. At the sixth beat the catch clicks and its head turns.\n\nWhat determined when it turned?",
		{"It recognized my voice.","voice"},
		{"The movement counted six beats.","clockwork"},
		{"Wind the key again.","repeat"}},
	record={"Workshop counterpart   /   Silver songbird",
		"OFFICE FOR THE RETURN OF PERSONAL EFFECTS\n\nDay 11   Original received into custody. Left foot scored.\nDay 14   Working duplicate accepted. Original returned to vault.\nDay 19   Original released to public sale.\n\nWhat can you establish from this record?",
		{"The buyer made a second bird after the sale.","buyer"},
		{"Both birds came from Osa's original commission.","pair"},
		{"The Office had a copy before it released the original.","office"}}
}
local function current(o,k)
	local active = post(k)
	return active and oid(o) == oid(active)
end
local function available(p,o)
	if not near(p,o,room) then return end
	local n = stage(p)
	if n == 3 and (current(o,"table") or current(o,"bird")) then return "test" end
	if n == 4 and (current(o,"table") or current(o,"slip")) then return "record" end
end
local function display(p,o,id,hint)
	local d = pages[id]
	PlayerObject(CreatureObject(p):getPlayerObject()):closeSuiWindowType(window)
	local box = SuiListBox.new(S.screenplayName,"inspect")
	box.setTitle(d[1])
	box.setPrompt((hint and hint.."\n\n" or "")..d[2])
	for i=3,#d do box.add(d[i][1],d[i][2]) end
	box.setTargetNetworkId(oid(o))
	box.setForceCloseDistance(4)
	box.setWindowType(window)
	box.setStoredData("reader",tostring(oid(p)))
	box.setStoredData("leaf",id)
	box.setProperty("","Size","605,545")
	box.setOkButtonText("Continue")
	box.setCancelButtonText("Step away")
	local pageID = box.sendTo(p)
	put(p,"listenerPage",pageID or 0)
end

RaelSongbirdMenu = {}
function RaelSongbirdMenu:fillObjectMenuResponse(o,menu,p)
	local id = available(p,o)
	if id then LuaObjectMenuResponse(menu):addRadialMenuItem(20,3,id == "test" and "Wind the songbird" or "Read the workshop slip") end
end
function RaelSongbirdMenu:handleObjectMenuSelect(o,p,option)
	if option ~= 20 then return 0 end
	local id = available(p,o)
	if id then display(p,o,id) end
	return 0
end
function S:inspect(p,sui,event,row)
	if not p or not sui then return end
	local raw = LuaSuiBoxPage(sui):getSuiPageData()
	if not raw then return end
	local page = LuaSuiPageData(raw)
	if page:getStoredData("reader") ~= tostring(oid(p)) or page:getPageId() ~= tonumber(get(p,"listenerPage")) then return end
	put(p,"listenerPage","")
	row = tonumber(row)
	if tonumber(event) ~= 0 or not row or row < 0 or row > 2 or row ~= math.floor(row) then return end
	local o = getSceneObject(page:getTargetNetworkId())
	local id = page:getStoredData("leaf")
	local start = available(p,o)
	if not start or (id ~= start and not (id == "timing" and start == "test")) then return end
	local entry = pages[id][row+3]
	if not entry or page:getStoredData(tostring(math.floor(row))) ~= entry[2] then return end
	local action = entry[2]
	if id == "test" then
		if action == "early" then
			CreatureObject(p):playMusicMessage("sound/crsc_rael_vey_bird.snd")
			display(p,o,"timing")
		else
			CreatureObject(p):playMusicMessage("sound/crsc_rael_songbird.snd")
			display(p,o,"test","The head turns exactly as the whistle sounds. Try separating the two.")
		end
	elseif id == "timing" then
		if action == "clockwork" then
			put(p,"veyTiming","sixth")
			advance(p,4)
			local slip = post("slip") or post("table")
			if available(p,slip) then display(p,slip,"record") end
		else
			display(p,o,"test",action == "voice" and "Your note came before the click. Try again." or nil)
		end
	elseif id == "record" then
		if action == "office" then
			put(p,"veyCopy","custody")
			advance(p,5)
		else
			display(p,o,"record",action == "buyer" and "Compare the release day with the acceptance day." or "The duplicate reproduces even the damage on the first bird. Read the dates again.")
		end
	end
end
