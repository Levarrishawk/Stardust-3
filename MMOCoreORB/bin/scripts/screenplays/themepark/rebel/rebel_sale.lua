-- In Good Hands, 04-06. Shared scenery, private bidding and decisions.
RebelSale = ScreenPlay:new {screenplayName = "RebelSale"}
registerScreenPlay("RebelSale", true)
local S = RebelSale
local Journal = require("managers.quest.journal")
local file = "RebelAntiquities"
local function get(p,k) return readScreenPlayData(p,file,k) end
local function put(p,k,v) writeScreenPlayData(p,file,k,tostring(v)) end
local function stage(p) return tonumber(get(p,"saleStage")) or 0 end

local inn, bar = 37002622, 37000976
local parents = {[inn]=37000565, [bar]=37000967}
-- Cell, local x, height, local y, heading. A zero cell uses world coordinates.
local people = {
	pevo={inn,13,.04,4,-65}, tavi={inn,11,.04,3.5,70},
	brin={bar,-6,-.895,21.7,180}, nima={bar,-3,-.895,20,-120},
	eri={bar,-8.8,-.895,18.3,38}, bidder={bar,-4.7,-.895,17,-24},
	osa={0,3130.5,0,2559.8,-105}, watcher={0,3135,0,2555,-46}
}
local lots = {
	desk={bar,-6,-.895,20.1,0,"object/tangible/furniture/all/frn_all_table_s01.iff","Property Sale"},
	tools={bar,-5.9,-.145,20.1,0,"object/static/item/item_tool_droid_toolkit.iff","Lot 40 - Household Tools"},
	case={bar,-3.9,-.895,21.8,0,"object/static/item/item_newbie_crate.iff","Unclaimed Property"},
	kit={bar,-3.9,.105,21.8,0,"object/static/item/item_tool_computer_toolkit.iff","Service Kit"}
}
local function key(role) return "RebelSale:" .. role end
local function present(o,role,cell)
	if not o or SceneObject(o):getParentID() ~= cell or SceneObject(o):getZoneName() ~= "coruscant" then return false end
	if people[role] then
		return SceneObject(o):isAiAgent() and AiAgent(o):getCreatureTemplateName() == "crsc_rael_" .. role
	end
	return SceneObject(o):getTemplateObjectPath() == lots[role][6]
end

local function place(role,d)
	local cell = d[1]
	if cell ~= 0 then
		local room = getSceneObject(cell)
		if not room or SceneObject(room):getParentID() ~= parents[cell] then return false end
	end
	local id = readData(key(role))
	if id ~= 0 and present(getSceneObject(id),role,cell) then return true end
	local o
	if d[6] then
		o = spawnSceneObject("coruscant",d[6],d[2],d[3],d[4],cell,math.rad(d[5]))
		if o then SceneObject(o):setCustomObjectName(d[7]) end
	else
		o = spawnMobile("coruscant","crsc_rael_" .. role,0,d[2],d[3],d[4],d[5],cell)
		if o then AiAgent(o):addObjectFlag(AI_STATIONARY) end
	end
	if not o then return false end
	if SceneObject(o):getParentID() ~= cell or SceneObject(o):getZoneName() ~= "coruscant" then
		SceneObject(o):destroyObjectFromWorld()
		return false
	end
	writeData(key(role),SceneObject(o):getObjectID())
	return true
end

function S:staff(_,run)
	if not isZoneEnabled("coruscant") then return end
	local missing = {}
	for _,group in ipairs({people,lots}) do
		for role,d in pairs(group) do
			if not place(role,d) then table.insert(missing,role) end
		end
	end
	if #missing > 0 then
		local attempt = tonumber(run) or 0
		if attempt < 5 then
			createEvent(60000,self.screenplayName,"staff",nil,tostring(attempt+1))
		else
			printLuaError("RebelSale: unable to place " .. table.concat(missing,", "))
		end
	end
end
function S:start() self:staff(nil,0) end

local price = Journal.key("crsc_rael_widows_price")
local sale = Journal.key("crsc_rael_belongings")
local kindness = Journal.key("crsc_rael_kindness")
local stops = {
	{0,3,price,-1954,40,-169,"Dewback Inn - Pevo and Tavi"},
	{3,6,sale,-5816,0,-4921,"Level 1312 Cantina - Rear Property Sale"},
	{6,7,sale,3130.5,0,2559.8,"Company Rows - Public Taps"},
	{7,9,kindness,3130.5,0,2559.8,"Company Rows - Osa Kord"},
	{9,10,kindness,3135,0,2555,"Company Rows - Observe the Queue"}
}

function S:sync(p,refresh)
	local n = stage(p)
	RebelAppraisal.record(p,price,math.min(n,3),3)
	if n >= 3 then RebelAppraisal.record(p,sale,math.min(n-3,4),4) end
	if n >= 7 then RebelAppraisal.record(p,kindness,math.min(n-7,3),3) end
	if n == 10 and RebelCups then RebelCups:sync(p,refresh) end
	local target = 0
	for i,d in ipairs(stops) do
		if n >= d[1] and n < d[2] then target=i break end
	end
	local old = tonumber(get(p,"saleStop")) or 0
	if target == old and (not refresh or target == 0) then return end
	if stops[old] and old ~= target then Journal.clearWaypoint(p,stops[old][3]) end
	local d = stops[target]
	if d then Journal.waypoint(p,d[3],"coruscant",d[4],d[5],d[6],d[7],"") end
	put(p,"saleStop",target)
end

local function speaker(p,o)
	if not p or not o or SceneObject(p):getZoneName() ~= "coruscant"
		or CreatureObject(p):isDead() or CreatureObject(p):isIncapacitated()
		or SceneObject(p):getDistanceTo(o) > 7 then return end
	local id = SceneObject(o):getObjectID()
	for role,d in pairs(people) do
		if readData(key(role)) == id and SceneObject(p):getParentID() == d[1] and present(o,role,d[1]) then return role end
	end
end
local function eligible(p)
	local ghost = CreatureObject(p):getPlayerObject()
	return ghost and PlayerObject(ghost):hasBadge(THEME_PARK_REBEL_BADGE)
		and CreatureObject(p):getFaction() == FACTIONREBEL and get(p,"stage") == "5" and get(p,"account") == "1"
end
local function greeting(p,r)
	local n = stage(p)
	if r=="brin" and RebelTerms then
		local id = RebelTerms:greeting(p)
		if id then return id end
	end
	if n==10 and RebelBought then
		local id = RebelBought:greeting(p,r)
		if id then return id end
	end
	if r == "pevo" then
		if n == 0 then
			local a = get(p,"appraisal")
			return (a == "silver" or a == "collector") and a or "musician"
		end
		if n == 1 then return "waiting" end
		if n == 2 then return "offer" end
		if n < 6 then return "receipt" end
	elseif r == "tavi" then
		if n == 1 then return "assistant" end
		if n == 2 then return "remember" end
	elseif r == "brin" and get(p,"paddle") ~= "" then
		if n == 3 then return "lot" end
		if n == 4 then return get(p,"highBid") == "1" and "raise" or "bid" end
		if n == 5 then return "collect" end
	elseif r == "nima" and n == 5 then return "slips"
	elseif r == "osa" then
		if n == 6 then return "at_taps" end
		if n == 7 then return "confidence" end
		if n == 8 then return "mate" end
		if n >= 9 then return "away" end
		return "queue"
	elseif r == "watcher" then return n == 9 and "count" or "busy"
	elseif r == "eri" then return "porter"
	elseif r == "bidder" then return "dealer" end
	return "public"
end

RaelSaleHandler = conv_handler:new {}
function RaelSaleHandler:getInitialScreen(p,o,t)
	local r = speaker(p,o)
	return LuaConversationTemplate(t):getScreen(r and eligible(p) and greeting(p,r) or "public")
end

-- Each entry specifies the only speaker and step allowed to advance the investigation.
local actions = {
	ask_tavi={"pevo",0}, five={"tavi",1}, paid={"pevo",2}, earned={"pevo",2},
	bid={"brin",3}, sold={"brin",4}, focus={"nima",5}, osa_name={"osa",6},
	told={"osa",7}, kept={"osa",7}, answer={"osa",8}, observed={"watcher",9}
}
local frames = {frame_case=true, frame_woman=true, frame_porter=true}
local gestures = {ask_tavi="shrug_shoulders", five="nod_head_once", earned="nod_head_once",
	bid="point_forward", sold="wave_on_directing", focus="check_wrist_device",
	answer="laugh_titter", observed="check_wrist_device"}

function RaelSaleHandler:runScreenHandlers(t,p,o,selected,screen)
	if not screen then return screen end
	local function show(id) return LuaConversationTemplate(t):getScreen(id) end
	local r = speaker(p,o)
	if not r or not eligible(p) then return show("public") end
	local id = LuaConversationScreen(screen):getScreenID()
	local n = stage(p)
	if id:sub(1,6)=="terms_" then
		if r~="brin" or not RebelTerms then return show("public") end
		return RebelTerms:reply(t,p,screen,id)
	end
	if id:sub(1,7)=="bought_" and RebelBought then
		return RebelBought:reply(t,p,o,r,screen,id)
	end
	local action = actions[id]
	if (id == "identify" or id == "focus") and r == "nima" and n == 5 then
		for k in pairs(frames) do
			if get(p,k) ~= "1" then return show("need_frames") end
		end
	end
	if not action then
		if frames[id] and r == "nima" and n == 5 then
			put(p,id,1)
		elseif id == "replay" and r == "tavi" and n == 2 then
			CreatureObject(p):playMusicMessage("sound/crsc_rael_five.snd")
			return show("five")
		elseif id == "raise" and r == "brin" and n == 4 then
			put(p,"highBid",1)
		end
		return screen
	end
	if r ~= action[1] or n ~= action[2] then return show(greeting(p,r)) end
	if id == "paid" or id == "earned" then
		if get(p,"paddle") == "" then
			if id == "paid" then
				if CreatureObject(p):getCashCredits() < 250 then return show("short") end
				CreatureObject(p):subtractCashCredits(250)
			end
			put(p,"paddle",id)
		end
	elseif id == "bid" and get(p,"paddle") == "" then
		return show("public")
	elseif id == "told" or id == "kept" then
		put(p,"osaConfidence",id)
	end
	put(p,"saleStage",n+1)
	S:sync(p)
	if gestures[id] then CreatureObject(o):doAnimation(gestures[id]) end
	if id == "five" then CreatureObject(p):playMusicMessage("sound/crsc_rael_five.snd")
	elseif id == "focus" then CreatureObject(p):playMusicMessage("sound/crsc_rael_hum.snd")
	elseif id == "answer" then CreatureObject(p):playMusicMessage("sound/crsc_rael_mate.snd") end
	return screen
end
