-- In Good Hands 07. CoruscantLastShift owns the staff, furniture and respawn cycle.
RebelCups = {}
local S = RebelCups
local Journal = require("managers.quest.journal")
local quest = Journal.key("crsc_rael_two_more_cups")
local file = "RebelAntiquities"
local room = 1493977000
local seats = {{4.44,11.51},{5.69,9.31}}
local roles = {"bar","mill","fitter","night","relief"}
local customers = {"mill","fitter","night"}
local function get(p,k) return readScreenPlayData(p,file,k) end
local function put(p,k,v) writeScreenPlayData(p,file,k,tostring(v)) end
local function step(p) return tonumber(get(p,"cupsStage")) or 0 end
local function ready(p)
	local ghost = p and CreatureObject(p):getPlayerObject()
	return ghost and PlayerObject(ghost):hasBadge(THEME_PARK_REBEL_BADGE)
		and CreatureObject(p):getFaction() == FACTIONREBEL and get(p,"account") == "1"
		and get(p,"stage") == "5" and get(p,"saleStage") == "10"
end

function S:sync(p,refresh)
	if not ready(p) then return end
	local n = step(p)
	RebelAppraisal.record(p,quest,n,5)
	if n == 5 then
		if get(p,"cupsMarked") == "1" then
			Journal.clearWaypoint(p,quest)
			put(p,"cupsMarked",0)
		end
		if RebelFriends then RebelFriends:sync(p,refresh) end
	elseif refresh or get(p,"cupsMarked") ~= "1" then
		if Journal.waypoint(p,quest,"coruscant",3269,0,2628,"The Last Shift - Company Rows","") then put(p,"cupsMarked",1) end
	end
end

local function advance(p,n)
	put(p,"cupsStage",n)
	S:sync(p,false)
end

local function speaker(p,o)
	if not p or not o or SceneObject(p):getParentID() ~= room or SceneObject(o):getParentID() ~= room
		or SceneObject(p):getZoneName() ~= "coruscant" or SceneObject(o):getZoneName() ~= "coruscant"
		or not SceneObject(o):isAiAgent() or SceneObject(p):getDistanceTo(o) > 5
		or CreatureObject(p):isDead() or CreatureObject(p):isIncapacitated() or CreatureObject(o):isDead() then return end
	for i,r in ipairs(roles) do
		if readData("CoruscantLastShift:" .. i) == SceneObject(o):getObjectID()
			and AiAgent(o):getCreatureTemplateName() == "crsc_rael_cups_" .. r then return r end
	end
end

local function seated(p)
	if CreatureObject(p):hasState(SITTINGONCHAIR or 0x80000) ~= 1 then return false end
	for _,seat in ipairs(seats) do
		local dx = SceneObject(p):getPositionX() - seat[1]
		local dy = SceneObject(p):getPositionY() - seat[2]
		if dx*dx + dy*dy < 0.85*0.85 then return true end
	end
	return false
end

-- One shared visual prop. Player progression never depends on the prop or its cleanup.
local cupKey = "RebelCups:glass"
local glass = "object/static/item/item_con_glass_full_s2.iff"
local function onTable()
	local id = readData(cupKey)
	local o = id ~= 0 and getSceneObject(id)
	if o and SceneObject(o):getParentID() == room and SceneObject(o):getTemplateObjectPath() == glass then return o end
end
local function serve()
	if not onTable() then
		local o = spawnSceneObject("coruscant",glass,4.18,.785,12.90,room,0)
		if not o then return end
		writeData(cupKey,SceneObject(o):getObjectID())
	end
	writeData(cupKey .. ":until",getTimestampMilli()+120000)
end
function S:clearTable()
	if readData(cupKey) == 0 or getTimestampMilli() < readData(cupKey .. ":until") then return end
	local o = onTable()
	if o then SceneObject(o):destroyObjectFromWorld() end
	writeData(cupKey,0)
end

local function greeting(p,r)
	if not r then return "closed" end
	if not ready(p) then return r end
	local n = step(p)
	if r == "bar" then
		return ({[0]="chit","hint","compare"})[n] or r
	elseif r == "relief" then
		if n == 3 then return seated(p) and "wait" or "stand" end
		if n == 4 then return "list" end
		if n == 5 and get(p,"nimaRole") == "cover" then return "register" end
	elseif n == 1 then
		return r .. (get(p,"order_" .. r) == "1" and "_order" or "_ask")
	elseif n == 2 then
		return r .. "_pick"
	elseif r == "night" and n == 3 then return "seat" end
	return r
end

RaelCupsHandler = conv_handler:new {}
function RaelCupsHandler:getInitialScreen(p,o,t)
	return LuaConversationTemplate(t):getScreen(greeting(p,speaker(p,o)))
end

function RaelCupsHandler:runScreenHandlers(t,p,o,selected,screen)
	if not screen then return screen end
	local function show(id) return LuaConversationTemplate(t):getScreen(id) end
	local r = speaker(p,o)
	local initial = greeting(p,r)
	local id = LuaConversationScreen(screen):getScreenID()
	if not r or not ready(p) or id == initial then return show(initial) end
	local n = step(p)
	if n == 0 and r == "bar" and id == "orders" then
		advance(p,1)
	elseif n == 1 and id == r .. "_order" and r ~= "bar" and r ~= "relief" then
		put(p,"order_" .. r,1)
		for _,role in ipairs(customers) do
			if get(p,"order_" .. role) ~= "1" then return screen end
		end
		advance(p,2)
	elseif n == 2 and id == "challenge" and r ~= "bar" and r ~= "relief" then
		if r ~= "night" then return show("wrong") end
		advance(p,3)
	elseif n == 3 and r == "relief" and id == "serve" then
		if not seated(p) then return show("stand") end
		put(p,"secondCup",1)
		serve()
		CreatureObject(o):doAnimation("nod_head_once")
	elseif n == 3 and r == "relief" and id == "name" and get(p,"secondCup") == "1" then
		return screen
	elseif n == 3 and r == "relief" and id == "list" and get(p,"secondCup") == "1" then
		advance(p,4)
	elseif n == 4 and r == "relief" and (id == "cover" or id == "home") then
		put(p,"nimaRole",id)
		advance(p,5)
	elseif id ~= "closed" and id ~= "later" and id ~= "bar" then
		return show(initial)
	end
	return screen
end
