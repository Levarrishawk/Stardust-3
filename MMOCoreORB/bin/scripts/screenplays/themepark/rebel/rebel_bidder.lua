-- In Good Hands, 09. Only the porter advances the escort. The sale and the
-- public queue stay available to other characters, including other porters.
RebelBidder = ScreenPlay:new {screenplayName="RebelBidder"}
registerScreenPlay("RebelBidder",true)
local S = RebelBidder
local Journal = require("managers.quest.journal")
local quest = Journal.key("crsc_rael_successful_bidder")
local file = "RebelAntiquities"
local function get(p,k) return readScreenPlayData(p,file,k) end
local function put(p,k,v) writeScreenPlayData(p,file,k,tostring(v)) end
local function step(p) return tonumber(get(p,"bidderStage")) or 0 end
local function ready(p)
	local ghost = p and CreatureObject(p):getPlayerObject()
	return ghost and PlayerObject(ghost):hasBadge(THEME_PARK_REBEL_BADGE)
		and CreatureObject(p):getFaction() == FACTIONREBEL and get(p,"stage") == "5"
		and get(p,"account") == "1" and get(p,"saleStage") == "10" and get(p,"cupsStage") == "5"
		and get(p,"friendsStage") == "9"
end
local function tell(p,text) CreatureObject(p):sendSystemMessage(text) end
local function key(k) return "RebelBidder:"..k end
local function oid(o) return SceneObject(o):getObjectID() end
local function cell(o) return SceneObject(o):getParentID() end
local function here(o) return o and SceneObject(o):getZoneName() == "coruscant" end
local prefix = "crsc_rael_bidder_"
local terminal = "object/tangible/furniture/all/frn_all_data_terminal_free_s2.iff"
-- Cell, local X, local Y and facing. The public route shares one deck height.
local posts = {
	clerk={37000202,33.25,55.5,112},
	aunt={37000202,37,51.6,-31},
	transfer={37000201,23,62.9,137},
	student={37000201,26,64,-105},
	visitor={37000201,29,63.9,-90},
	usher={37000200,13.6,65,132},
	board={37000200,-14,64,90}
}
local function isActor(o,r)
	return o and SceneObject(o):isAiAgent() and AiAgent(o):getCreatureTemplateName() == prefix..r
end
local function valid(o,r)
	if not here(o) or cell(o) ~= posts[r][1] then return false end
	if r == "board" then return SceneObject(o):getTemplateObjectPath() == terminal end
	return isActor(o,r) and not CreatureObject(o):isDead()
end
local function place(r,d)
	local id = readData(key(r))
	if id ~= 0 and valid(getSceneObject(id),r) then return true end
	local room = getSceneObject(d[1])
	if not here(room) or cell(room) ~= 37000196 then return false end
	local o
	if r == "board" then
		o = spawnSceneObject("coruscant",terminal,d[2],.639,d[3],d[1],math.rad(d[4]))
		if o then
			SceneObject(o):setCustomObjectName("Public Departures - Collection Transfers")
			SceneObject(o):setObjectMenuComponent("RaelDepartureMenu")
		end
	else
		o = spawnMobile("coruscant",prefix..r,0,d[2],.639,d[3],d[4],d[1])
		if o then AiAgent(o):addObjectFlag(AI_STATIONARY) end
	end
	if not valid(o,r) then
		if o then SceneObject(o):destroyObjectFromWorld() end
		return false
	end
	writeData(key(r),oid(o))
	return true
end
function S:staff(_,run)
	if tonumber(run) ~= readData(key("run")) or not isZoneEnabled("coruscant") then return end
	for r,d in pairs(posts) do
		if not place(r,d) then printLuaError("RebelBidder: missing starport post "..r) end
	end
	createEvent(60000,self.screenplayName,"staff",nil,run)
end
function S:start()
	if not isZoneEnabled("coruscant") then return end
	local run = readData(key("run"))+1
	writeData(key("run"),run)
	self:staff(nil,tostring(run))
end

local function at(p,o,r)
	return here(p) and SceneObject(p):isPlayerCreature() and o and oid(o) == readData(key(r))
		and valid(o,r) and cell(p) == cell(o) and not CreatureObject(p):isDead()
		and not CreatureObject(p):isIncapacitated() and SceneObject(p):getDistanceTo(o) <= 4
		and ready(p)
end

-- Each leg starts at its last signed checkpoint. Only these three stages
-- have an escort, and her temporary network ID never enters the character save.
local legs = {
	[3]={"brann","clerk",37000203,38.7,46.45,"Take Eri's arm at Brann's booth. Walk round the bend to the baggage clerk."},
	[4]={"clerk","transfer",37000202,34.55,56,"Rejoin Eri at the baggage clerk. Follow the queue to the transfer attendant."},
	[5]={"transfer","usher",37000201,22.4,61.7,"Rejoin Eri at the transfer attendant. Find the usher in the main foyer."}
}
local function escortKey(pid) return key("escort:"..pid) end
local function ownerKey(id) return key("owner:"..id) end
local function remove(pid,id)
	if readData(escortKey(pid)) == id then deleteData(escortKey(pid)) end
	if readData(ownerKey(id)) ~= pid then return end
	deleteData(ownerKey(id))
	local o = getSceneObject(id)
	if isActor(o,"escort") then
		AiAgent(o):setFollowObject(nil)
		SceneObject(o):destroyObjectFromWorld()
	end
end
local function companion(p)
	local pid = oid(p)
	local id = readData(escortKey(pid))
	if id == 0 or readData(ownerKey(id)) ~= pid then return end
	local o = getSceneObject(id)
	if here(o) and isActor(o,"escort") and not CreatureObject(o):isDead() then
		local target = AiAgent(o):getFollowObject()
		if target and oid(target) == pid then return o end
	end
end
local function leave(p)
	local pid = oid(p)
	local id = readData(escortKey(pid))
	if id ~= 0 then remove(pid,id) end
end
local function escort(p,n)
	local d = legs[n]
	if not d or cell(p) ~= d[3] then return false end
	local current = companion(p)
	if current and cell(current) == d[3] and SceneObject(p):getDistanceTo(current) <= 5 then return true end
	leave(p)
	local o = spawnMobile("coruscant",prefix.."escort",0,d[4],.639,d[5],-40,d[3])
	if not o then return false end
	if not here(o) or cell(o) ~= d[3] then
		SceneObject(o):destroyObjectFromWorld()
		return false
	end
	local ai = AiAgent(o)
	ai:removeObjectFlag(AI_STATIONARY)
	ai:addObjectFlag(AI_NOAIAGGRO)
	ai:addObjectFlag(AI_FOLLOW)
	ai:addObjectFlag(AI_ESCORT)
	ai:setFollowObject(p)
	ai:setMovementState(AI_FOLLOWING)
	ai:setAITemplate()
	ai:executeBehavior()
	local pid,id = oid(p),oid(o)
	writeData(escortKey(pid),id)
	writeData(ownerKey(id),pid)
	createEvent(4000,S.screenplayName,"watch",nil,tostring(id))
	return true
end
function S:watch(_,token)
	local id = tonumber(token)
	local pid = readData(ownerKey(id))
	if pid == 0 then return end
	local p = getSceneObject(pid)
	local o = p and SceneObject(p):isPlayerCreature() and companion(p)
	if not o or oid(o) ~= id or not here(p) or not ready(p) or not legs[step(p)] or CreatureObject(p):isDead()
		or not PlayerObject(CreatureObject(p):getPlayerObject()):isOnline()
		or cell(p) < 37000200 or cell(p) > 37000203 or SceneObject(p):getDistanceTo(o) > 30 then
		remove(pid,id)
		return
	end
	createEvent(4000,self.screenplayName,"watch",nil,token)
end

function S:sync(p,refresh)
	if not ready(p) then return end
	local n = step(p)
	RebelAppraisal.record(p,quest,n,7)
	if n == 7 and RebelNight then RebelNight:sync(p,refresh) end
	local mark = n == 7 and "done" or n == 6 and "board" or "port"
	if get(p,"bidderMark") ~= mark or refresh then
		if mark == "done" then
			if get(p,"bidderMark") ~= mark then Journal.clearWaypoint(p,quest) end
		elseif mark == "board" then
			Journal.waypoint(p,quest,"coruscant",-133,40,3196,"Public Departures - West Foyer","")
		else
			Journal.waypoint(p,quest,"coruscant",-119,40,3216,"Coruscant Starport - Baggage Hall","")
		end
		put(p,"bidderMark",mark)
	end
	if refresh and legs[n] and not companion(p) then tell(p,legs[n][6]) end
end
local function advance(p,n)
	put(p,"bidderStage",n)
	S:sync(p,false)
end

-- Called by the sale's validated conversation handler, with its original cast.
function S:arrival(p,r)
	if not ready(p) then return end
	local n = step(p)
	if r == "cavo" and n == 0 then return "bidder_call" end
	if r == "eri" and n == 1 then return "bidder_coat" end
	if r == "brann" then
		if n == 2 then return "bidder_counter" end
		if n == 3 then return "bidder_wait" end
		if n > 3 then return "bidder_hold" end
	end
end
function S:handle(t,p,r,screen,id)
	local initial = self:arrival(p,r)
	if not initial then return LuaConversationTemplate(t):getScreen("public") end
	if id == initial then return screen end
	if initial == "bidder_call" and id == "bidder_bid" then
		advance(p,1)
	elseif initial == "bidder_coat" and id == "bidder_ticket" then
		put(p,"brannTicket",26)
		advance(p,2)
	elseif initial == "bidder_counter" and id == "bidder_night" then
		return screen
	elseif (initial == "bidder_counter" and id == "bidder_start") or (initial == "bidder_wait" and id == "bidder_again") then
		if not escort(p,3) then return LuaConversationTemplate(t):getScreen("bidder_delay") end
		if step(p) == 2 then advance(p,3) end
	else
		return LuaConversationTemplate(t):getScreen(initial)
	end
	return screen
end

local screens = {clerk={"check","checked"},transfer={"transfer","through"},usher={"exit","safe"}}
local function greeting(p,o)
	if not p or not o or not SceneObject(p):isPlayerCreature() then return "public" end
	local n = step(p)
	local d = legs[n]
	if d and d[1] ~= "brann" and at(p,o,d[1]) then return "resume" end
	if d and at(p,o,d[2]) then
		local eri = companion(p)
		if not eri or (cell(eri) ~= d[3] and cell(eri) ~= cell(o))
			or SceneObject(p):getDistanceTo(eri) > 6 or SceneObject(o):getDistanceTo(eri) > 7 then return "missing" end
		return screens[d[2]][1]
	end
	if n >= 6 and at(p,o,"usher") then return "board" end
	return "public"
end
RaelBidderHandler = conv_handler:new {}
function RaelBidderHandler:getInitialScreen(p,o,t)
	return LuaConversationTemplate(t):getScreen(greeting(p,o))
end
function RaelBidderHandler:runScreenHandlers(t,p,o,selected,screen)
	if not screen then return screen end
	local initial = greeting(p,o)
	local id = LuaConversationScreen(screen):getScreenID()
	if initial == id then return screen end
	local n = step(p)
	local d = legs[n]
	if initial == "resume" and id == "again" then
		if not escort(p,n) then return LuaConversationTemplate(t):getScreen("delay") end
		return screen
	end
	if d and initial == screens[d[2]][1] and id == screens[d[2]][2] then
		if n == 5 then
			put(p,"eriSafe",1)
			leave(p)
		end
		advance(p,n+1)
		return screen
	end
	return LuaConversationTemplate(t):getScreen(initial)
end

local window = 15274
local rows = {
	{"Claim 19    Renn Daal    Local delivery","19","Signed for at the loading passage. No onward travel."},
	{"Claim 26    Brann Tal    Transfer","26","BRANN TAL    /    Collection 26\n\n18:06   Released by collection clerk\n18:09   Boarded shuttle CT-71 under escort\n18:11   Departing for Orbital Berth 12\n\nThe clerk marked Brann released three minutes before he was put aboard."},
	{"Claim 32    Uncollected    Storage","32","Held in storage. No transfer assigned."}
}
local function available(p,o)
	return at(p,o,"board") and step(p) >= 6 and get(p,"eriSafe") == "1" and get(p,"brannTicket") == "26"
end
local function display(p,o,detail)
	PlayerObject(CreatureObject(p):getPlayerObject()):closeSuiWindowType(window)
	local box = SuiListBox.new(S.screenplayName,"manifest")
	box.setTitle("Public Departures   /   Collection Transfers")
	box.setPrompt(detail or "The last three entries roll past. Look up the number Brann took from the collar of Eri's coat.")
	for _,row in ipairs(rows) do box.add(row[1],row[2]) end
	box.setTargetNetworkId(oid(o))
	box.setWindowType(window)
	box.setForceCloseDistance(4)
	box.setProperty("","Size","560,470")
	box.setOkButtonText("Read entry")
	box.setCancelButtonText("Leave")
	box.sendTo(p)
end
RaelDepartureMenu = {}
function RaelDepartureMenu:fillObjectMenuResponse(o,menu,p)
	if available(p,o) then LuaObjectMenuResponse(menu):addRadialMenuItem(20,3,"Check collection transfers") end
end
function RaelDepartureMenu:handleObjectMenuSelect(o,p,option)
	if option == 20 and available(p,o) then display(p,o) end
	return 0
end
function S:manifest(p,sui,event,row)
	row = tonumber(row)
	if not p or not sui or tonumber(event) ~= 0 or not row or row < 0 or row >= #rows or row ~= math.floor(row) then return end
	local raw = LuaSuiBoxPage(sui):getSuiPageData()
	if not raw then return end
	local page = LuaSuiPageData(raw)
	local o = getSceneObject(page:getTargetNetworkId())
	local entry = rows[row+1]
	if not available(p,o) or page:getStoredData(tostring(math.floor(row))) ~= entry[2] then return end
	display(p,o,entry[3])
	if entry[2] == get(p,"brannTicket") and step(p) == 6 then
		put(p,"brannFlight","CT-71")
		advance(p,7)
		tell(p,"Brann Tal. Released at 18:06. Aboard CT-71 under escort at 18:09. Destination: Orbital Berth 12.")
	end
end