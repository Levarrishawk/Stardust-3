-- In Good Hands, 12. One unloading detail, independent recoveries and testimony.
RebelReceipt = ScreenPlay:new {screenplayName="RebelReceipt"}
registerScreenPlay("RebelReceipt",true)
local S = RebelReceipt
local Journal = require("managers.quest.journal")
local quest = Journal.key("crsc_rael_receipt")
local file = "RebelAntiquities"
local function get(p,k) return readScreenPlayData(p,file,k) end
local function put(p,k,v) writeScreenPlayData(p,file,k,tostring(v)) end
local function stage(p) return tonumber(get(p,"receiptStage")) or 0 end
local function ready(p)
	local ghost = p and CreatureObject(p):getPlayerObject()
	return ghost and PlayerObject(ghost):hasBadge(THEME_PARK_REBEL_BADGE)
		and CreatureObject(p):getFaction() == FACTIONREBEL and get(p,"account") == "1"
		and get(p,"stage") == "5" and get(p,"bidderStage") == "7" and get(p,"brannFlight") == "CT-71"
		and get(p,"brannTicket") == "26" and get(p,"eriSafe") == "1"
		and get(p,"nightStage") == "4" and get(p,"emptiesStage") == "7"
end

local zone = "yavin4"
local x,y = -3249,-3139
local marks = {
	ramp={zone,x,70,y,"Jungle landing - Ground Chief Vela Niss"},
	cases={zone,x-3,70,y,"Freighter ramp - Returned Cases"},
	aid={zone,x+3,70,y-8,"Landing shelter - A Passenger"},
	command={zone,-3050,70,-2950,"Massassi Temple - Commander Neral, operations level"},
	gallery={"coruscant",-2014,40,-23,"Galactic Antiquities - Luthen Rael"}
}
local stops = {[0]="ramp","ramp","cases","aid","command","gallery","gallery","done"}
function S:sync(p,refresh)
	if not ready(p) then return end
	local n = stage(p)
	local mark = stops[n]
	if not mark then return end
	if refresh and get(p,"receiptPage") ~= "" then put(p,"receiptPage","") end
	RebelAppraisal.record(p,quest,n,7)
	if n == 7 and RebelConservator then RebelConservator:sync(p,refresh) end
	local old = get(p,"receiptMark")
	if old == mark and not refresh then return end
	if mark == "done" then
		if old ~= mark then Journal.clearWaypoint(p,quest) end
	else
		local m = marks[mark]
		if not Journal.waypoint(p,quest,m[1],m[2],m[3],m[4],m[5],"") then return end
	end
	put(p,"receiptMark",mark)
end
local function advance(p,n)
	put(p,"receiptStage",n)
	S:sync(p,false)
end
local function previous(p)
	local session = CreatureObject(p):getConversationSession()
	local last = session and LuaConversationSession(session):getLastConversationScreen()
	return last and LuaConversationScreen(last):getScreenID()
end

local prefix = "RebelReceipt:"
local actors = "crsc_rael_receipt_"
local function oid(o) return SceneObject(o):getObjectID() end
local function field(o) return o and SceneObject(o):getZoneName() == zone and SceneObject(o):getParentID() == 0 end
local function present(p,o,radius)
	return field(o) and field(p) and SceneObject(p):isPlayerCreature() and ready(p)
		and not CreatureObject(p):isDead() and not CreatureObject(p):isIncapacitated()
		and PlayerObject(CreatureObject(p):getPlayerObject()):isOnline() and SceneObject(p):getDistanceTo(o) <= radius
end
local function actor(o,role)
	return field(o) and SceneObject(o):isAiAgent() and AiAgent(o):getCreatureTemplateName() == actors..role
end
local function tell(p,msg) CreatureObject(p):sendSystemMessage(msg) end

-- The YT's lowered ramp ends 14 m east of its pivot. Keep both cases
-- reachable from the ground and keep the unloading lane clear between them.
local cargo = "object/tangible/component/vehicle/structural_reinforcements_hvy.iff"
local posts = {
	ship={-19,0,0,"object/static/vehicle/static_yt_1300.iff"},
	shelter={3,-10,0,"object/static/structure/general/camp_tent_s01.iff"},
	north={-3,1.4,0,cargo,"Return 81 - North Case"},
	south={-3,-1.4,0,cargo,"Return 82 - South Case"},
	chief={0,0,55}, loader={-3.4,-3.2,8}, medic={4.5,-8,-75}, survivor={2.6,-8,15}
}
local function post(role)
	local id = readData(prefix..role)
	if id == 0 then return end
	local o = getSceneObject(id)
	local path = posts[role][4]
	if path then
		if field(o) and SceneObject(o):getTemplateObjectPath() == path then return o end
	elseif actor(o,role) and not CreatureObject(o):isDead() then return o end
end
local function place(role)
	if post(role) then return true end
	local d = posts[role]
	local a,b = x+d[1],y+d[2]
	-- World-floor rays can hit a tree canopy or the roof of the ship.
	local chief = post("chief")
	local h = chief and getTerrainHeight(chief,a,b) or 70
	if not chief and role ~= "chief" then return false end
	local o
	if d[4] then
		o = spawnSceneObject(zone,d[4],a,h,b,0,math.rad(d[3]))
		if o and d[5] then
			SceneObject(o):setCustomObjectName(d[5])
			SceneObject(o):setObjectMenuComponent("RaelReturnCaseMenu")
		end
	else
		o = spawnMobile(zone,actors..role,0,a,h,b,d[3],0)
		if o then
			local ai = AiAgent(o)
			if role == "chief" then
				h = getTerrainHeight(o,a,b)
				if not h then SceneObject(o):destroyObjectFromWorld() return false end
				SceneObject(o):teleport(a,h,b,0)
				ai:setHomeLocation(a,h,b,0)
			end
			ai:addObjectFlag(AI_STATIONARY)
			if role == "medic" then CreatureObject(o):setMoodString("npc_consoling") end
		end
	end
	if not field(o) then
		if o then SceneObject(o):destroyObjectFromWorld() end
		return false
	end
	writeData(prefix..role,oid(o))
	return true
end
local function staff()
	if not place("chief") then printLuaError("RebelReceipt: missing ground chief") return end
	for role in pairs(posts) do
		if role ~= "survivor" and role ~= "chief" and not place(role) then printLuaError("RebelReceipt: missing "..role) end
	end
end

-- The landing site's single scheduled update owns wave transitions. A death
-- only marks its exact slot. A vanished or leashed agent must be replaced.
local waves = {
	{{"agent",15,10},{"agent",14,-12}},
	{{"agent",6,19},{"foreman",17,5}}
}
local function slot(i) return prefix.."guard"..i end
function S:fallen(o)
	if not o then return 1 end
	for i=1,2 do
		if readData(slot(i)) == oid(o) then
			writeData(slot(i).."Down",1)
			break
		end
	end
	return 1
end
local function resetWave()
	for i=1,2 do
		local id = readData(slot(i))
		local o = id ~= 0 and getSceneObject(id)
		deleteData(slot(i))
		deleteData(slot(i).."Down")
		if (actor(o,"agent") or actor(o,"foreman")) and not CreatureObject(o):isDead() then
			SceneObject(o):destroyObjectFromWorld()
		end
	end
	deleteData(prefix.."wave")
	deleteData(prefix.."since")
end
local function guard(i,d,p,chief)
	if readData(slot(i).."Down") == 1 then return true end
	local id = readData(slot(i))
	local o = id ~= 0 and getSceneObject(id)
	if actor(o,d[1]) then
		if CreatureObject(o):isDead() then
			writeData(slot(i).."Down",1)
			return true
		end
		if SceneObject(o):getDistanceTo(chief) <= 55 then return false end
		deleteData(slot(i))
		SceneObject(o):destroyObjectFromWorld()
	end
	local a,b = x+d[2],y+d[3]
	local h = getTerrainHeight(p,a,b)
	if not h then return false end
	o = spawnMobile(zone,actors..d[1],0,a,h,b,180,0)
	if actor(o,d[1]) then
		writeData(slot(i),oid(o))
		createObserver(OBJECTDESTRUCTION,S.screenplayName,"fallen",o)
		CreatureObject(o):engageCombat(p)
	else
		if o then SceneObject(o):destroyObjectFromWorld() end
		printLuaError("RebelReceipt: failed to place recovery detail")
	end
	return false
end
local function defend(chief,team,now)
	local wave = readData(prefix.."wave")
	if #team == 0 then
		if wave > 0 and now-readData(prefix.."last") >= 15000 then resetWave() end
		return
	end
	writeData(prefix.."last",now)
	if wave == 0 then
		wave = 1
		CreatureObject(chief):doAnimation("wave_on_directing")
		writeData(prefix.."wave",wave)
		writeData(prefix.."since",now)
	end
	if now < readData(prefix.."since") then return end
	local clear = true
	for i,d in ipairs(waves[wave]) do
		if not guard(i,d,team[(i-1)%#team+1],chief) then clear = false end
	end
	if not clear then return end
	local loader = post("loader")
	if loader then CreatureObject(loader):doAnimation("manipulate_medium") end
	resetWave()
	if waves[wave+1] then
		writeData(prefix.."wave",wave+1)
		writeData(prefix.."since",now+6000)
		for _,p in ipairs(team) do tell(p,"Vela Niss: First case clear. Two more coming out of the trees!") end
	else
		for _,p in ipairs(team) do
			if stage(p) == 1 and present(p,chief,42) then
				advance(p,2)
				tell(p,"Vela Niss: The pallet's going! One case is knocking. There's a voice in the other. Pick one at the ramp.")
			end
		end
	end
end
function S:watch(_,run)
	if tonumber(run) ~= readData(prefix.."run") or not isZoneEnabled(zone) then return end
	local now = getTimestampMilli()
	if now >= readData(prefix.."repair") then
		staff()
		writeData(prefix.."repair",now+60000)
	end
	local chief = post("chief")
	local team,needsAid = {},false
	if chief then
		for _,p in ipairs(SceneObject(chief):getPlayersInRange(42) or {}) do
			if present(p,chief,42) then
				local n = stage(p)
				if n == 1 then table.insert(team,p) end
				if n == 3 then needsAid = true end
			end
		end
	end
	defend(chief,team,now)
	if needsAid then
		if not place("survivor") then printLuaError("RebelReceipt: unable to place survivor at first aid") end
		writeData(prefix.."aidUntil",now+60000)
	elseif now >= readData(prefix.."aidUntil") then
		local o = post("survivor")
		if o then
			deleteData(prefix.."survivor")
			SceneObject(o):destroyObjectFromWorld()
		end
	end
	createEvent(3000,self.screenplayName,"watch",nil,run)
end
function S:start()
	if not isZoneEnabled(zone) then return end
	local run = readData(prefix.."run")+1
	writeData(prefix.."run",run)
	deleteData(prefix.."repair")
	self:watch(nil,tostring(run))
end

local function roleAt(p,o,role)
	local a = post(role)
	return a and o and oid(a) == oid(o) and present(p,o,4)
end
local function greeting(p,o)
	if roleAt(p,o,"chief") then
		return ({[0]="brief","waiting","choose","aid"})[stage(p)] or "busy"
	end
	if roleAt(p,o,"survivor") and stage(p) == 3 then
		return get(p,"hessaInjured") == "1" and "hurt" or "safe"
	end
	return "busy"
end
RaelReceiptHandler = conv_handler:new {}
function RaelReceiptHandler:getInitialScreen(p,o,t)
	return LuaConversationTemplate(t):getScreen(greeting(p,o))
end
function RaelReceiptHandler:runScreenHandlers(t,p,o,selected,screen)
	if not screen then return screen end
	local id,from = LuaConversationScreen(screen):getScreenID(),previous(p)
	local initial = greeting(p,o)
	if id == initial then return screen end
	if id == "guard" and from == initial and (initial == "brief" or initial == "waiting") then
		if stage(p) == 0 then advance(p,1) end
		return screen
	end
	if initial == "safe" or initial == "hurt" then
		local detail = initial == "safe" and "title" or "play"
		if (id == detail and from == initial) or (id == "property" and from == detail) then return screen end
		if id == "voice" and from == "property" then
			advance(p,4)
			return screen
		end
	end
	return LuaConversationTemplate(t):getScreen("busy")
end

-- Each player can listen at both cases. Only an explicit release commits a choice.
local cases = {
	north={"81","Three knocks. A pause. You tap twice on the lid. Two knocks answer.",
		"Vela catches a woman as the north case opens. The other case slides down the ramp. A recording cylinder breaks against the landing strut. The woman has a scrap of its label in her hand."},
	south={"82","Through a split seam you hear Brann Tal read the same list twice. A woman asks him to start again.",
		"You catch a cylinder in its padded sleeve. The north case goes down the ramp. The crew pulls a woman out of the wreckage. The medic calls for a splint. Her arm is broken."}
}
local function which(p,o)
	if not p or not o or not field(p) or not SceneObject(p):isPlayerCreature() or stage(p) ~= 2 then return end
	for k in pairs(cases) do if roleAt(p,o,k) then return k end end
end
local window = 15277
RaelReturnCaseMenu = {}
function RaelReturnCaseMenu:fillObjectMenuResponse(o,menu,p)
	local k = which(p,o)
	if k then LuaObjectMenuResponse(menu):addRadialMenuItem(20,3,"Listen at case "..cases[k][1]) end
end
function RaelReturnCaseMenu:handleObjectMenuSelect(o,p,option)
	local k = which(p,o)
	if option ~= 20 or not k then return 0 end
	local d = cases[k]
	PlayerObject(CreatureObject(p):getPlayerObject()):closeSuiWindowType(window)
	local box = SuiListBox.new(S.screenplayName,"release")
	box.setTitle("Convoy returns   /   "..d[1])
	box.setPrompt(d[2].."\n\nThe repulsor pallet lists towards the ramp. You can get one case off before it fails. You can still step away and listen at the other case.")
	box.add("Open case "..d[1].." first.",k)
	box.setWindowType(window)
	box.setTargetNetworkId(oid(o))
	box.setForceCloseDistance(4)
	box.setStoredData("porter",tostring(oid(p)))
	box.setProperty("","Size","545,410")
	box.setOkButtonText("Open first")
	box.setCancelButtonText("Step away")
	local pageID = box.sendTo(p)
	put(p,"receiptPage",pageID or 0)
	return 0
end
function S:release(p,sui,event,row)
	if not p or not sui then return end
	local raw = LuaSuiBoxPage(sui):getSuiPageData()
	if not raw then return end
	local page = LuaSuiPageData(raw)
	if page:getStoredData("porter") ~= tostring(oid(p)) or page:getPageId() ~= tonumber(get(p,"receiptPage")) then return end
	put(p,"receiptPage","")
	if tonumber(event) ~= 0 or tonumber(row) ~= 0 then return end
	local k = which(p,getSceneObject(page:getTargetNetworkId()))
	if not k or page:getStoredData("0") ~= k then return end
	put(p,"firstCase",cases[k][1])
	put(p,"hessaInjured",k == "south" and 1 or 0)
	put(p,"brannInventory",k == "south" and "cylinder" or "label")
	advance(p,3)
	tell(p,cases[k][3].." Speak to the passenger beside the medic.")
end

-- The existing commander's handler validates the war room and Theme Park state.
function S:reporting(p)
	return ready(p) and stage(p) == 4
end
function S:report(p,id)
	if not self:reporting(p) then return false end
	if id == "receipt_neral" then return true end
	if id == "receipt_names" and previous(p) == "receipt_neral" then return true end
	if id == "receipt_home" and previous(p) == "receipt_names" then
		advance(p,5)
		return true
	end
	return false
end

local answers = {rael_receipt_rescue="rescue",rael_receipt_employee="employee",rael_receipt_ask="ask"}
function S:offer(p,result)
	if not ready(p) then return end
	local view = LuaConversationScreen(result)
	if stage(p) == 5 then
		view:addOption("Hessa Marrin heard Tessa Kord prompt Brann.","rael_receipt_workroom")
	elseif stage(p) == 6 then
		view:addOption("What were you going to give me for Chandrila?","rael_receipt_perch")
	end
end
function S:gallery(p,npc,id)
	if not ready(p) or not npc or not SceneObject(npc):isAiAgent() or AiAgent(npc):getCreatureTemplateName() ~= "luthen_rael"
		or CreatureObject(npc):isDead() then return false end
	local n,from = stage(p),previous(p)
	if n == 5 then
		if id == "rael_receipt_workroom" then return true end
		if answers[id] and from == "rael_receipt_workroom" then
			put(p,"tessaAnswer",answers[id])
			advance(p,6)
			return true
		end
	elseif n == 6 then
		if id == "rael_receipt_perch" then return true end
		if id == "rael_receipt_gift" and from == "rael_receipt_perch" then
			-- Keep the unique perch with the campaign evidence through the reunion.
			put(p,"silverPerch","carried")
			advance(p,7)
			return true
		end
	end
	return false
end