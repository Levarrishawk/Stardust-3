-- In Good Hands, 14. The room is shared. Each guest has a private supper and settlement.
RebelDonor = ScreenPlay:new {screenplayName="RebelDonor"}
registerScreenPlay("RebelDonor",true)
local S = RebelDonor
local Journal = require("managers.quest.journal")
local quest = Journal.key("crsc_rael_donor")
local file = "RebelAntiquities"
local function get(p,k) return readScreenPlayData(p,file,k) end
local function put(p,k,v) writeScreenPlayData(p,file,k,tostring(v)) end
local function stage(p) return tonumber(get(p,"donorStage")) or 0 end
local function ready(p)
	return RebelConservator:finished(p)
end
local function introduction(p)
	local a = get(p,"appraisal")
	return (a == "silver" or a == "collector") and a or "musician"
end

local zone,room = "chandrila",35791592
local stops = {[0]="Tavi Noll - foundation supper","Daro Venn - guest chairs","Meret Dorn - settlement desk",
	"Mon Mothma or Meret Dorn - last purchases","Meret Dorn - original guest roll","Tavi Noll - private showing"}
function S:sync(p,refresh)
	if not ready(p) then return end
	local n = stage(p)
	if n < 0 or n > 6 then return end
	RebelAppraisal.record(p,quest,n,6)
	if n == 6 and RebelListener then RebelListener:sync(p,refresh) end
	local outside = n == 4 and get(p,"fundWarning") == "1"
	local mark = outside and "Hessa Marrin - place cards" or stops[n] or "done"
	if get(p,"donorMark") == mark and not refresh then return end
	if n == 6 then
		Journal.clearWaypoint(p,quest)
	elseif not Journal.waypoint(p,quest,zone,outside and 214 or 221,6,outside and -2845 or -2843,mark,"") then
		return
	end
	put(p,"donorMark",mark)
end
local function advance(p,n)
	put(p,"donorStage",n)
	S:sync(p,false)
end
local function previous(p)
	local session = CreatureObject(p):getConversationSession()
	local last = session and LuaConversationSession(session):getLastConversationScreen()
	return last and LuaConversationScreen(last):getScreenID()
end

local prefix = "RebelDonor:"
local actors = "crsc_rael_donor_"
local function oid(o) return SceneObject(o):getObjectID() end
local function here(o,cell)
	return o and SceneObject(o):getZoneName() == zone and SceneObject(o):getParentID() == cell
end
local function near(p,o,cell)
	return here(o,cell) and here(p,cell) and SceneObject(p):isPlayerCreature()
		and not CreatureObject(p):isDead() and not CreatureObject(p):isIncapacitated()
		and SceneObject(p):getDistanceTo(o) <= 4 and ready(p)
end

-- Hotel meeting room 1. Face the usable chairs across the long table.
-- NPC seats are static doubles. Their foot hardpoint is 0.46 m forward.
local posts = {
	host={room,-8.85,1.6,-8.98,-50},
	clerk={room,-4.64,1.6,-8.45,-90},
	desk={room,-5.87,1.6,-8.45,90,"object/tangible/furniture/all/frn_all_table_s02.iff"},
	register={room,-5.87,2.37,-8.45,90,"object/static/item/item_document.iff"},
	table={room,-6.70,1.6,-13.50,90,"object/tangible/furniture/modern/dining_table_modern_style_01.iff"},
	fruit={room,-6.77,2.61,-13.5,90,"object/static/item/item_food_assorted_fruit.iff"}
}
local guests = {"guest","patron","singer"}
for i,k in ipairs(guests) do
	local z = -13.50 + (2-i)*2
	posts["seat"..i] = {room,-8.23,1.6,z,90,"object/tangible/furniture/modern/chair_modern_style_01.iff"}
	posts["back"..i] = {room,-5.33,1.6,z,-90,"object/static/item/item_chair_cafe_s01.iff"}
	posts[k] = {room,-5.79,1.6,z,-90,nil,true}
	for _,side in ipairs({-1,1}) do
		local key = i.."_"..side
		posts["plate"..key] = {room,-6.77+side*.47,2.61,z,-90*side,"object/static/item/item_con_plate_s1_full.iff"}
		posts["glass"..key] = {room,-6.77+side*.39,2.61,z+side*.43,0,"object/static/item/item_con_glass_full_s2.iff"}
	end
end
for i,z in ipairs({-12.5,-14.5}) do
	posts["wine"..i] = {room,-6.77,2.61,z,0,"object/static/item/item_con_winebottle_02.iff"}
end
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
function S:staff(_,run)
	if tonumber(run) ~= readData(prefix.."run") or not isZoneEnabled(zone) then return end
	local cell = getSceneObject(room)
	if here(cell,35791584) and SceneObject(cell):isCellObject() then
		for k,d in pairs(posts) do
			if not place(k,d) then printLuaError("RebelDonor: missing "..k) end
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

local function seated(p)
	if CreatureObject(p):hasState(SITTINGONCHAIR or 0x80000) ~= 1 then return false end
	for i=1,3 do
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
	if not near(p,o,room) or not SceneObject(o):isAiAgent() then return "courtesy" end
	local role = (AiAgent(o):getCreatureTemplateName() or ""):match("^crsc_rael_donor_(%w+)$")
	if not role or not posts[role] or posts[role][6] or oid(o) ~= readData(prefix..role) or CreatureObject(o):isDead() then return "courtesy" end
	local n = stage(p)
	if role == "host" then
		if n == 0 then return "intro_"..introduction(p) end
		if n == 5 then return get(p,"guestRoll") == "short" and "short_ready" or "full_ready" end
		if n == 6 then return "listed" end
	elseif role == "patron" then
		if n == 1 then return seated(p) and "toast_"..introduction(p) or "stand" end
		if n == 2 then return "card" end
	elseif role == "clerk" then
		if n == 2 then return "terms" end
		if n == 3 then return "choice" end
		if n == 4 then return get(p,"fundWarning") == "1" and "stopped" or "original" end
	end
	return role
end

-- Mon and Hessa retain their existing handlers, which validate the actor, room and range.
function S:canWarn(p)
	return ready(p) and stage(p) == 3
end
function S:needsCards(p)
	return ready(p) and stage(p) == 4 and get(p,"fundWarning") == "1"
end
local function settle(p,warning)
	put(p,"fundWarning",warning and "1" or "0")
	advance(p,4)
end
function S:warn(p)
	if self:canWarn(p) then settle(p,true) end
end
function S:copyCards(p)
	if not self:needsCards(p) then return end
	put(p,"guestRoll","short")
	advance(p,5)
end

RaelDonorHandler = conv_handler:new {}
function RaelDonorHandler:getInitialScreen(p,o,t)
	return LuaConversationTemplate(t):getScreen(greeting(p,o))
end
function RaelDonorHandler:runScreenHandlers(t,p,o,selected,screen)
	if not screen then return screen end
	local id,from = LuaConversationScreen(screen):getScreenID(),previous(p)
	local first = greeting(p,o)
	if first == id or id == "later" then return screen end
	if first == "courtesy" then return LuaConversationTemplate(t):getScreen("courtesy") end
	if first == "intro_"..introduction(p) and from == first and id == "place" then
		put(p,"supperRole",introduction(p))
		advance(p,1)
		return screen
	elseif first == "toast_"..introduction(p) then
		if id == "five" and (from == first or from == "echo" or from == "early") then
			CreatureObject(p):playMusicMessage("sound/crsc_rael_songbird.snd")
			return screen
		end
		if from == "five" and (id == "early" or id == "echo") then return screen end
		if from == "early" and id == "invite" then
			put(p,"showingInvite","venn")
			advance(p,2)
			return screen
		end
	elseif first == "terms" and from == first and id == "terms_end" then
		advance(p,3)
		return screen
	elseif first == "choice" then
		if from == first and id == "confirm" then return screen end
		if id == "hold" and (from == first or from == "confirm") then return screen end
		if from == "confirm" and id == "settle" then
			settle(p,false)
			return screen
		end
	elseif first == "original" and from == first and id == "full" then
		put(p,"guestRoll","original")
		advance(p,5)
		return screen
	elseif (first == "short_ready" or first == "full_ready") and from == first and id == "admit" then
		put(p,"showingInvite","confirmed")
		advance(p,6)
		return screen
	end
	return LuaConversationTemplate(t):getScreen("courtesy")
end
