-- In Good Hands, 11. The props are shared. The rubbing and the fit are personal.
RebelEmpties = ScreenPlay:new {screenplayName="RebelEmpties"}
registerScreenPlay("RebelEmpties",true)
local S = RebelEmpties
local Journal = require("managers.quest.journal")
local quest = Journal.key("crsc_rael_empties")
local file = "RebelAntiquities"
local function get(p,k) return readScreenPlayData(p,file,k) end
local function put(p,k,v) writeScreenPlayData(p,file,k,tostring(v)) end
local function stage(p) return tonumber(get(p,"emptiesStage")) or 0 end
local function ready(p)
	local ghost = p and CreatureObject(p):getPlayerObject()
	return ghost and PlayerObject(ghost):hasBadge(THEME_PARK_REBEL_BADGE)
		and CreatureObject(p):getFaction() == FACTIONREBEL and get(p,"account") == "1"
		and get(p,"stage") == "5" and get(p,"bidderStage") == "7" and get(p,"brannFlight") == "CT-71"
		and get(p,"brannTicket") == "26" and get(p,"eriSafe") == "1"
		and get(p,"nightStage") == "4"
end

local workroom,yard,hangar,command = 37002119,1493971227,3465355,3465358
local marks = {
	gallery={"coruscant",-2014,40,-23,"Galactic Antiquities - Luthen Rael"},
	workroom={"coruscant",-2014,40,-23,"Galactic Antiquities - Returned Convoy Crate (Workroom)"},
	yard={"coruscant",3147,0,3118,"Foundry Freight Yard - Fitting Samples"},
	command={"yavin4",-3050,70,-2950,"Massassi Temple - Commander Neral, operations level"},
	hangar={"yavin4",-3054,72,-2991,"Massassi Temple - Hangar Stores, ground floor"}
}
local stops = {[0]="gallery","workroom","yard","command","hangar","hangar","command","done"}
function S:sync(p,refresh)
	if not ready(p) then return end
	local n = stage(p)
	local mark = stops[n]
	if not mark then return end
	if refresh and get(p,"emptiesPage") ~= "" then put(p,"emptiesPage","") end
	RebelAppraisal.record(p,quest,n,7)
	if n == 7 and RebelReceipt then RebelReceipt:sync(p,refresh) end
	local old = get(p,"emptiesMark")
	if old == mark and not refresh then return end
	if mark == "done" then
		if old ~= mark then Journal.clearWaypoint(p,quest) end
	else
		local m = marks[mark]
		if not Journal.waypoint(p,quest,m[1],m[2],m[3],m[4],m[5],"") then return end
	end
	put(p,"emptiesMark",mark)
end
local function advance(p,n)
	put(p,"emptiesStage",n)
	S:sync(p,false)
end
local function previous(p)
	local session = CreatureObject(p):getConversationSession()
	local last = session and LuaConversationSession(session):getLastConversationScreen()
	return last and LuaConversationScreen(last):getScreenID()
end

function S:offer(p,result)
	if ready(p) and stage(p) == 0 then
		LuaConversationScreen(result):addOption("What's on the packing slip?", "rael_empties_slip")
	end
end
function S:gallery(p,npc,id)
	if not ready(p) or stage(p) ~= 0 or not npc or not SceneObject(npc):isAiAgent()
		or AiAgent(npc):getCreatureTemplateName() ~= "luthen_rael" or CreatureObject(npc):isDead() then return false end
	if id == "rael_empties_slip" then return true end
	if id == "rael_empties_crate" and previous(p) == "rael_empties_slip" then
		advance(p,1)
		return true
	end
	return false
end

local function here(o,zone,cell)
	return o and SceneObject(o):getParentID() == cell and SceneObject(o):getZoneName() == zone
end
local function near(p,o,zone,cell)
	return here(p,zone,cell) and here(o,zone,cell) and SceneObject(p):isPlayerCreature()
		and SceneObject(p):getDistanceTo(o) <= 4 and not CreatureObject(p):isDead()
		and not CreatureObject(p):isIncapacitated() and ready(p)
end

-- Leave the commander's regular Rebel Theme Park assignment in control while active.
rael_neral_conv_handler = theme_park_rebel_mission_giver_conv_handler:new {}
local handler = rael_neral_conv_handler
local function reporting(p,o)
	return near(p,o,"yavin4",command) and SceneObject(o):isAiAgent()
		and AiAgent(o):getCreatureTemplateName() == "yavin_cell_commander" and not CreatureObject(o):isDead()
		and ThemeParkRebel:getActiveNpcNumber(p) ~= 32
end
local greetings = {[3]="returns_rubbing",[4]="returns_hint",[5]="returns_hint",[6]="returns_report"}
function handler:getInitialScreen(p,o,t)
	local id = reporting(p,o) and greetings[stage(p)]
	if not id and RebelReceipt and reporting(p,o) and RebelReceipt:reporting(p) then id = "receipt_neral" end
	if id then return LuaConversationTemplate(t):getScreen(id) end
	return conv_handler.getInitialScreen(self,p,o,t)
end
function handler:runScreenHandlers(t,p,o,selected,screen)
	if not screen then return screen end
	local id = LuaConversationScreen(screen):getScreenID()
	if id:sub(1,8) == "receipt_" then
		if RebelReceipt and reporting(p,o) and RebelReceipt:report(p,id) then return screen end
		return LuaConversationTemplate(t):getScreen("returns_later")
	end
	if id:sub(1,8) ~= "returns_" then
		return mission_giver_conv_handler.runScreenHandlers(self,t,p,o,selected,screen)
	end
	local later = LuaConversationTemplate(t):getScreen("returns_later")
	if not reporting(p,o) then return later end
	local n,from = stage(p),previous(p)
	if id == greetings[n] then return screen end
	if n == 3 then
		if id == "returns_shelf" and from == "returns_rubbing" then return screen end
		if id == "returns_kord" and from == "returns_shelf" then return screen end
		if id == "returns_stores" and (from == "returns_shelf" or from == "returns_kord") then
			advance(p,4)
			return screen
		end
	elseif n == 6 then
		if id == "returns_owner" and from == "returns_report" then return screen end
		if id == "returns_inbound" and from == "returns_owner" then
			advance(p,7)
			return screen
		end
	end
	return later
end

-- Same 1 m crate as the gallery stock, with a tangible template for the radial.
local crate = "object/tangible/item/quest/hero_of_tatooine/explosives_crate.iff"
local panel = "object/static/worldbuilding/building/echo_plank_01.iff"
local props = {
	{key="crate",zone="coruscant",cell=workroom,parent=37002116,path=crate,x=6.4,h=.90,z=-18.1,title="Returned Convoy Crate",action="Inspect the replacement floor",step=1},
	{key="samples",zone="coruscant",cell=yard,parent=1493971230,path=crate,x=40.5,h=.035,z=8,title="Freight Yard - Fitting Samples",action="Compare the stamped fittings",step=2},
	{key="gauge",zone="coruscant",cell=yard,parent=1493971230,path="object/static/item/item_tool_instrument_calibrator.iff",x=40.5,h=1.04,z=8,title="Fitting Gauge",action="Compare the stamped fittings",step=2},
	{key="bench",zone="yavin4",cell=hangar,parent=3465352,path="object/tangible/furniture/all/table_work_bench.iff",x=-30,h=2.2,z=18,title="Convoy Returns - Assembly Bench",action="Examine the returned panels",step=4}
}
for index,name in ipairs({"Forked Vein","Dark Knot","Hinge Plate"}) do
	table.insert(props,{key="panel"..index,zone="yavin4",cell=hangar,parent=3465352,path=panel,x=-34+2*index,h=3.206,z=18,
		title="Returned Panel - "..name,action="Examine the returned panels",step=4})
end
local prefix = "RebelEmpties:"
local function valid(o,v)
	return here(o,v.zone,v.cell) and SceneObject(o):getTemplateObjectPath() == v.path
end
function S:atCrate(p,o)
	return near(p,o,"coruscant",workroom) and SceneObject(o):getObjectID() == readData(prefix.."crate")
		and SceneObject(o):getTemplateObjectPath() == crate
end
function S:staff(_,run)
	if tonumber(run) ~= readData(prefix.."run") then return end
	for _,v in ipairs(props) do
		local id = readData(prefix..v.key)
		if isZoneEnabled(v.zone) and (id == 0 or not valid(getSceneObject(id),v))
			and here(getSceneObject(v.cell),v.zone,v.parent) then
			local o = spawnSceneObject(v.zone,v.path,v.x,v.h,v.z,v.cell,0)
			if valid(o,v) then
				SceneObject(o):setCustomObjectName(v.title)
				SceneObject(o):setObjectMenuComponent("RaelReturnsMenu")
				writeData(prefix..v.key,SceneObject(o):getObjectID())
				-- A screenplay reload can leave the original gallery prop in the world.
				if v.key == "crate" and id ~= 0 then
					local old = getSceneObject(id)
					if here(old,"coruscant",37002117) and SceneObject(old):getTemplateObjectPath() == crate
						and SceneObject(old):getCustomObjectName() == v.title then
						SceneObject(old):destroyObjectFromWorld()
					end
				end
			else
				if o then SceneObject(o):destroyObjectFromWorld() end
				printLuaError("RebelEmpties: failed to place "..v.key)
			end
		end
	end
	createEvent(60000,self.screenplayName,"staff",nil,run)
end
function S:start()
	if not isZoneEnabled("coruscant") and not isZoneEnabled("yavin4") then return end
	local run = readData(prefix.."run")+1
	writeData(prefix.."run",run)
	self:staff(nil,tostring(run))
end
local function usable(p,o)
	if not o then return end
	for _,v in ipairs(props) do
		if SceneObject(o):getObjectID() == readData(prefix..v.key) and valid(o,v) and near(p,o,v.zone,v.cell) then
			local n = stage(p)
			if n == v.step or (v.step == 4 and n == 5) then return v end
		end
	end
end

local window = 15276
local pages = {
	crate={"Recovered freight   /   No. 74",
		"[The stencil on the end reads 74. A shallow crescent under the number splits at the tip. The old screw holes go straight through the lining.]\n\nUnder the loose floor is a second plate. IMPERIAL PROPERTY 9-441. Three holes. A locating key on the left. The same split crescent.",
		{"Trace the two marks on Luthen's slip.","trace"}},
	samples={"Foundry Freight Yard   /   Pattern book",
		"The gauge holds three stamped fittings. Your tracing shows a split crescent, three holes and a left-hand key. Which fitting matches the replacement floor?",
		{"Aurek   /   split crescent, three holes, right key","aurek"},
		{"Besh   /   split crescent, three holes, left key","besh"},
		{"Cresh   /   closed crescent, three holes, left key","cresh"}},
	rubbing={"Foundry Freight Yard   /   Besh",
		"[A graphite pass picks out a second row of tiny letters.]\n\n9-441   /   Passenger service   /   Cabin joinery\n\nSomeone used a passenger carrier's workshop to repair an empty crate. Take the rubbing to Commander Neral at the Massassi Temple on Yavin IV.",
		{"Fold the rubbing into the packing slip.","keep"}},
	record={"Convoy returns   /   The underside of the floor",
		"[The three fragments form a single transfer stamp. Two thin labels lie underneath it, one on top of the other.]\n\nORISON   /   Passenger carrier   /   Cabin workshop\nPurchase used cases. Strip labels. Return to original shipper.\n\nCase 74   /   Sender: Galactic Antiquities\nPrevious contents: Venn household effects\nReturn contents: Olan household effects\n\nThe clerk ticked the box marked EMPTY.",
		{"Keep both labels for Commander Neral.","labels"}}
}
local panels = {
	{"Forked vein   /   runs to a dark knot","fork"},
	{"Dark knot   /   runs to the latch","knot"},
	{"Hinge plate   /   grain splits into a fork","hinge"}
}
local fits = {
	[""]={"hinge","Hinge end first. The grain has to run unbroken to the latch.","hinge"},
	hinge={"fork","The hinge is in place. Two fine lines leave the cut edge.","hinge-fork"},
	["hinge-fork"]={"knot","The fork joins. Half a dark knot is visible at the new edge.","complete"}
}
local function sheet(p)
	local n = stage(p)
	if n == 1 then return "crate" end
	if n == 2 then return "samples" end
	if n == 5 then return "record" end
	if n == 4 then return "fit" end
end
local function content(p,id)
	if id ~= "fit" then return pages[id] end
	local fit = fits[get(p,"emptiesFit")]
	if not fit then return end
	return {"Hangar stores   /   Convoy returns",fit[2].."\n\nWhich panel goes next?",panels[1],panels[2],panels[3]}
end
local function display(p,o,id,hint)
	local page = content(p,id)
	if not page then return end
	PlayerObject(CreatureObject(p):getPlayerObject()):closeSuiWindowType(window)
	local box = SuiListBox.new(S.screenplayName,"inspect")
	box.setTitle(page[1])
	box.setPrompt((hint and hint.."\n\n" or "")..page[2])
	for i=3,#page do box.add(page[i][1],page[i][2]) end
	box.setWindowType(window)
	box.setTargetNetworkId(SceneObject(o):getObjectID())
	box.setForceCloseDistance(4)
	box.setStoredData("reader",tostring(SceneObject(p):getObjectID()))
	box.setStoredData("sheet",id)
	box.setProperty("","Size","585,490")
	box.setOkButtonText(id == "fit" and "Fit panel" or id == "samples" and "Compare" or "Continue")
	box.setCancelButtonText("Step away")
	local pageID = box.sendTo(p)
	put(p,"emptiesPage",pageID or 0)
end

RaelReturnsMenu = {}
function RaelReturnsMenu:fillObjectMenuResponse(o,menu,p)
	if RebelCustomer and RebelCustomer:atCase(p,o) then
		LuaObjectMenuResponse(menu):addRadialMenuItem(20,3,"Compare packing slip")
		return
	end
	local v = usable(p,o)
	if v then LuaObjectMenuResponse(menu):addRadialMenuItem(20,3,v.action) end
end
function RaelReturnsMenu:handleObjectMenuSelect(o,p,option)
	if option == 20 and RebelCustomer and RebelCustomer:atCase(p,o) then
		RebelCustomer:openCase(p,o)
		return 0
	end
	if option == 20 and usable(p,o) then display(p,o,sheet(p)) end
	return 0
end
function S:inspect(p,sui,event,row)
	if not p or not sui then return end
	local raw = LuaSuiBoxPage(sui):getSuiPageData()
	if not raw then return end
	local page = LuaSuiPageData(raw)
	if page:getStoredData("reader") ~= tostring(SceneObject(p):getObjectID())
		or page:getPageId() ~= tonumber(get(p,"emptiesPage")) then return end
	put(p,"emptiesPage","")
	row = tonumber(row)
	if tonumber(event) ~= 0 or not row or row < 0 or row > 2 or row ~= math.floor(row) then return end
	local o = getSceneObject(page:getTargetNetworkId())
	if not usable(p,o) then return end
	local id = page:getStoredData("sheet")
	if id ~= sheet(p) and not (id == "rubbing" and stage(p) == 2) then return end
	local doc = content(p,id)
	local entry = doc and doc[row+3]
	if not entry or page:getStoredData(tostring(math.floor(row))) ~= entry[2] then return end
	local action = entry[2]
	if id == "crate" then
		advance(p,2)
	elseif id == "samples" then
		if action == "besh" then
			display(p,o,"rubbing")
		else
			display(p,o,id,action == "aurek" and "The key is on the wrong side." or "The crescent on the tracing has a split tip.")
		end
	elseif id == "rubbing" then
		advance(p,3)
	elseif id == "fit" then
		local fit = fits[get(p,"emptiesFit")]
		if action ~= fit[1] then
			display(p,o,id,"The grain breaks at the join. Leave the fitted pieces in place.")
			return
		end
		put(p,"emptiesFit",fit[3])
		if fit[3] == "complete" then advance(p,5) end
		display(p,o,sheet(p))
	elseif id == "record" then
		advance(p,6)
	end
end