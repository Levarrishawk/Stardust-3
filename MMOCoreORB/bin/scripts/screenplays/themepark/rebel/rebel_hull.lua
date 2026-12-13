-- In Good Hands 18 and 19. Tessa's book belongs to the character. The tender is a shared wreck.
RebelCatalogue = ScreenPlay:new {screenplayName="RebelCatalogue"}
registerScreenPlay("RebelCatalogue",false)
RebelHull = ScreenPlay:new {screenplayName="RebelHull"}
registerScreenPlay("RebelHull",true)
local C,S = RebelCatalogue,RebelHull
local Journal = require("managers.quest.journal")
local book,quest = Journal.key("crsc_rael_catalogue"),Journal.key("crsc_rael_hull")
local file = "RebelAntiquities"
local function get(p,k) return readScreenPlayData(p,file,k) end
local function put(p,k,v) writeScreenPlayData(p,file,k,tostring(v)) end
local function chapter(p) return tonumber(get(p,"catalogueStage")) or 0 end
local function stage(p) return tonumber(get(p,"hullStage")) or 0 end
local function oid(o) return SceneObject(o):getObjectID() end
local function tell(p,text) CreatureObject(p):sendSystemMessage(text) end
local function alive(p)
	return p and SceneObject(p):isPlayerCreature() and not CreatureObject(p):isDead() and not CreatureObject(p):isIncapacitated()
end
local function previous(p)
	local session = CreatureObject(p):getConversationSession()
	local last = session and LuaConversationSession(session):getLastConversationScreen()
	return last and LuaConversationScreen(last):getScreenID()
end
local function ready(p)
	return RebelChair:finished(p) and get(p,"greenCup")=="located"
end
local pages = {[0]="Tessa - the sale book","Recording bench - compare entries","Tessa - the next household","Tessa - silver perch","done"}
function C:sync(p,refresh)
	if not ready(p) then return end
	local n = chapter(p)
	local mark = pages[n]
	if not mark then return end
	if refresh and get(p,"cataloguePage")~="" then put(p,"cataloguePage","") end
	RebelAppraisal.record(p,book,n,4)
	if n==4 then S:sync(p,refresh) end
	if get(p,"catalogueMark")==mark and not refresh then return end
	if n==4 then Journal.clearWaypoint(p,book)
	elseif not Journal.waypoint(p,book,"chandrila",221,6,-2843,mark,"") then return end
	put(p,"catalogueMark",mark)
end
function C:finished(p)
	local k = get(p,"householdChoice")
	return ready(p) and chapter(p)==4 and (k=="names" or k=="numbers") and get(p,"orisonStencil")=="9-441"
end
local function writeEntry(p,n)
	put(p,"catalogueStage",n)
	C:sync(p,false)
end
local greetings = {[0]="catalogue","cat_hint","cat_visitor","cat_perch","cat_after"}
function C:greeting(p) return ready(p) and greetings[chapter(p)] or "private" end
function C:reply(p,first,from,id)
	if not ready(p) or first~=self:greeting(p) then return false end
	if first=="catalogue" and from==first and id=="cat_open" then
		writeEntry(p,1)
	elseif first=="cat_visitor" then
		if from=="cat_book" and (id=="cat_names" or id=="cat_numbers") then
			put(p,"householdChoice",id=="cat_names" and "names" or "numbers")
			put(p,"brannTools","disputed")
			writeEntry(p,3)
		else
			return ({cat_visitor="cat_next",cat_next="cat_ship",cat_ship="cat_book"})[from]==id
		end
	elseif first=="cat_perch" and from==first and id=="cat_stencil" then
		put(p,"silverPerch","returned")
		put(p,"orisonStencil","9-441")
		writeEntry(p,4)
	else return false end
	return true
end
function C:comparing(p) return ready(p) and chapter(p)==1 end
local function menu(p,o,key,callback,window,title,prompt,choices)
	PlayerObject(CreatureObject(p):getPlayerObject()):closeSuiWindowType(window)
	local box = SuiListBox.new(key,callback)
	box.setTitle(title)
	box.setPrompt(prompt)
	for i,label in ipairs(choices) do box.add(label,tostring(i)) end
	box.setTargetNetworkId(oid(o))
	box.setForceCloseDistance(4)
	box.setWindowType(window)
	box.setStoredData("reader",tostring(oid(p)))
	box.setProperty("","Size","640,520")
	box.setOkButtonText("Confirm")
	box.setCancelButtonText("Step away")
	return box.sendTo(p) or 0
end
local function answer(p,sui,event,row,k)
	if not alive(p) or not sui then return end
	local raw = LuaSuiBoxPage(sui):getSuiPageData()
	if not raw then return end
	local page = LuaSuiPageData(raw)
	if page:getStoredData("reader")~=tostring(oid(p)) or page:getPageId()~=tonumber(get(p,k)) then return end
	put(p,k,"")
	row = tonumber(row)
	if tonumber(event)~=0 or not row or row<0 or row>2 or page:getStoredData(tostring(row))~=tostring(row+1) then return end
	return getSceneObject(page:getTargetNetworkId()),row+1
end
function C:compare(p,o)
	put(p,"cataloguePage",menu(p,o,self.screenplayName,"identified",15282,"Bonded collections   /   Lot 41",
		"First entry   /   One green cup. The owner holds his son by the hand. A broken handle lies on the counter.\n\nSecond entry   /   Same cup, same handle. His son is standing on a chair, arms around the neck of a visitor. The father's face has been cropped out.\n\nWho did Vey pay the clerk to identify?",
		{"The owner of the cup.","The visitor holding the boy.","The boy standing on the chair."}))
end
function C:identified(p,sui,event,row)
	local o,i = answer(p,sui,event,row,"cataloguePage")
	if not o or not RebelChair:atEntries(p,o) then return end
	if i~=2 then return tell(p,"Tessa slides the first entry back. They already had that name. Compare the pictures again.") end
	put(p,"catalogueSubject","visitor")
	writeEntry(p,2)
	tell(p,"A fresh line in the margin begins under the visitor's face. Ask Tessa what the clerk wrote.")
end

local zone,base = "lok",1494135000
local prefix,actors = "RebelHull:","crsc_rael_hull_"
local stops = {[0]="Saw Gerrera - the split crescent","Daro Fenn - north of Saw","First Bell - meet Ina inside",
	"First Bell - crew board","First Bell - lift control","First Bell - transfer hold","First Bell - dormitory lock",
	"First Bell - upper roll","First Bell - manual descent","First Bell - night shift","Saw Gerrera - both decks","done"}
function S:sync(p,refresh)
	if not C:finished(p) then return end
	local n = stage(p)
	local mark = stops[n]
	if not mark then return end
	if refresh and get(p,"hullPage")~="" then put(p,"hullPage","") end
	RebelAppraisal.record(p,quest,n,11)
	if n==11 and RebelCharacter then RebelCharacter:sync(p,refresh) end
	if get(p,"hullMark")==mark and not refresh then return end
	if n==11 then Journal.clearWaypoint(p,quest)
	else
		local x,h,z = -5660,62,-4820
		if n==1 then x,z=-5659,-4813
		elseif n>=2 and n<=9 then x,h,z=-5760,0,-4750 end
		if not Journal.waypoint(p,quest,zone,x,h,z,mark,"") then return end
	end
	put(p,"hullMark",mark)
end
function S:finished(p)
	return C:finished(p) and stage(p)==11 and get(p,"reliefCrew")=="both"
end
local function advance(p,n)
	put(p,"hullStage",n)
	S:sync(p,false)
end
local function cell(o) return SceneObject(o):getParentID() end
local function lok(o) return o and SceneObject(o):getZoneName()==zone end
local function actor(o,k)
	return lok(o) and SceneObject(o):isAiAgent() and AiAgent(o):getCreatureTemplateName()==actors..k
end
local function present(p,o,r)
	return alive(p) and lok(p) and lok(o) and cell(p)==cell(o) and SceneObject(p):getDistanceTo(o)<=r
		and PlayerObject(CreatureObject(p):getPlayerObject()):isOnline() and C:finished(p)
end
local function inside(p)
	return lok(p) and cell(p)>base and cell(p)<=base+5
end
local function room(i)
	local c = getSceneObject(base+i)
	return lok(c) and SceneObject(c):isCellObject() and cell(c)==base
end
local terminal = "object/tangible/furniture/imperial/data_terminal_s1.iff"
local posts = {
	mate={0,-5659,62,-4813,156},
	wreck={0,-5773,0,-4733,0,"object/static/structure/general/transport_debris_01.iff"},
	entry={0,-5760,0,-4750,135,terminal,"First Bell - Boarding Station"},
	exit={1,0,0,16,180,terminal,"First Bell - Return to Lok"},
	board={1,-3,0,10,90,terminal,"Crew Board - Purser"},
	lift={2,-2,0,0,90,terminal,"Shift Lift - Routing"},
	lock={3,0,0,-21,0,terminal,"Miners' Dormitory - Lift Gate"},
	back={4,0,0,-24,180,terminal,"Transfer Hold"},
	roll={4,0,0,-37,0,terminal,"Bedding Roll - Manual Descent"},
	up={5,0,-5,-24,180,terminal,"Upper Dormitory"},
	night={5,0,-5,-37,0,terminal,"Night Shift - Original Register"}
}
local function lookup(k)
	local id = readData(prefix..k)
	if id~=0 then return getSceneObject(id) end
end
local function post(k)
	local d,o = posts[k],lookup(k)
	if not lok(o) or cell(o)~=(d[1]==0 and 0 or base+d[1]) then return end
	if d[6] then
		if SceneObject(o):getTemplateObjectPath()==d[6] then return o end
	elseif actor(o,k) and not CreatureObject(o):isDead() then return o end
end
local function place(k)
	if post(k) then return end
	local d,o = posts[k]
	local i,x,h,z,yaw,path,name = table.unpack(d,1,7)
	local c = i==0 and 0 or base+i
	if i~=0 and not room(i) then return end
	if path then
		if i==0 then
			local anchor = post("mate")
			if not anchor then return end
			h = getTerrainHeight(anchor,x,z)
			if not h then return end
		end
		o = spawnSceneObject(zone,path,x,h,z,c,math.rad(yaw))
		if o and name then
			SceneObject(o):setCustomObjectName(name)
			SceneObject(o):setObjectMenuComponent("RaelHullMenu")
		end
	else
		o = spawnMobile(zone,actors..k,0,x,h,z,yaw,0)
		if o then
			h = getTerrainHeight(o,x,z) or h
			SceneObject(o):teleport(x,h,z,0)
			AiAgent(o):setHomeLocation(x,h,z,0)
			AiAgent(o):addObjectFlag(AI_STATIONARY)
		end
	end
	if lok(o) and cell(o)==c then writeData(prefix..k,oid(o))
	else
		if o then SceneObject(o):destroyObjectFromWorld() end
		printLuaError("RebelHull: failed to place "..k)
	end
end

-- One guide per purser. Rejoin at the current deck after a relog or a missed portal.
local function remove(pid,id)
	if readData(prefix.."escort"..pid)~=id or readData(prefix.."owner"..id)~=pid then return end
	deleteData(prefix.."escort"..pid)
	deleteData(prefix.."owner"..id)
	local o = getSceneObject(id)
	if actor(o,"guide") then SceneObject(o):destroyObjectFromWorld() end
end
local function leave(p)
	local pid = oid(p)
	local id = readData(prefix.."escort"..pid)
	if id~=0 then remove(pid,id) end
end
local function guide(p)
	local o = lookup("escort"..oid(p))
	if actor(o,"guide") and readData(prefix.."owner"..oid(o))==oid(p) and not CreatureObject(o):isDead() then return o end
end
local function join(p)
	if not inside(p) or stage(p)<2 or stage(p)>9 or not C:finished(p) then return end
	local old = guide(p)
	if old and cell(old)==cell(p) and SceneObject(p):getDistanceTo(old)<=7 then return old end
	leave(p)
	local i = cell(p)-base
	local z = math.max(({7,-5,-20,-36,-36})[i],math.min(({15,5,-7,-25,-25})[i],SceneObject(p):getPositionY()))
	local o = spawnMobile(zone,actors.."guide",0,-1,i==5 and -5 or 0,z,90,cell(p))
	if not actor(o,"guide") or cell(o)~=cell(p) then
		if o then SceneObject(o):destroyObjectFromWorld() end
		return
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
	writeData(prefix.."escort"..pid,id)
	writeData(prefix.."owner"..id,pid)
	createEvent(4000,S.screenplayName,"follow",nil,tostring(id))
	return o
end
function S:follow(_,token)
	local id = tonumber(token)
	local pid = readData(prefix.."owner"..id)
	if pid==0 then return end
	local p = getSceneObject(pid)
	if not alive(p) or not inside(p) or not PlayerObject(CreatureObject(p):getPlayerObject()):isOnline()
		or not C:finished(p) or stage(p)>9 then remove(pid,id) return end
	local o = join(p)
	if o and oid(o)==id then createEvent(4000,self.screenplayName,"follow",nil,token) end
end
local function same(a,b) return a and b and oid(a)==oid(b) end
local function saw(p,o)
	if not present(p,o,4) or cell(o)~=0 or not SceneObject(o):isAiAgent() or AiAgent(o):getCreatureTemplateName()~="saw_gerrera"
		or CreatureObject(o):isDead() or ThemeParkRebel:getActiveNpcNumber(p)==8 then return end
	return ({[0]="hull_print",[10]="hull_count"})[stage(p)]
end
rael_saw_conv_handler = theme_park_rebel_mission_giver_conv_handler:new {}
function rael_saw_conv_handler:getInitialScreen(p,o,t)
	local id = saw(p,o)
	if id then return LuaConversationTemplate(t):getScreen(id) end
	return conv_handler.getInitialScreen(self,p,o,t)
end
function rael_saw_conv_handler:runScreenHandlers(t,p,o,selected,screen)
	if not screen then return screen end
	local id = LuaConversationScreen(screen):getScreenID()
	if id:sub(1,5)~="hull_" then return mission_giver_conv_handler.runScreenHandlers(self,t,p,o,selected,screen) end
	local first,from = saw(p,o),previous(p)
	if id==first then return screen end
	if first=="hull_print" then
		if from==first and id=="hull_bell" then return screen end
		if from=="hull_bell" and id=="hull_mate" then
			put(p,"orisonName","Second Bell")
			advance(p,1)
			return screen
		end
	elseif first=="hull_count" and get(p,"upperCount")=="8" and get(p,"lowerCount")=="8" then
		if from==first and id=="hull_terms" then return screen end
		if from=="hull_terms" and id=="hull_relief" then
			put(p,"reliefCrew","both")
			advance(p,11)
			return screen
		end
	end
	return LuaConversationTemplate(t):getScreen("hull_pause")
end
local function greeting(p,o)
	if present(p,o,4) then
		local n = stage(p)
		if same(o,post("mate")) then
			if n==1 then return "deck" end
			if n>=2 and n<=9 then return "again" end
		elseif same(o,guide(p)) then
			if n==2 and cell(p)==base+1 then return "purser" end
			if n==9 and cell(p)==base+5 and get(p,"lowerCount")=="8" then return "quiet" end
			return "walk"
		end
	end
	return "busy"
end
RaelCrewHandler = conv_handler:new {}
function RaelCrewHandler:getInitialScreen(p,o,t)
	return LuaConversationTemplate(t):getScreen(greeting(p,o))
end
function RaelCrewHandler:runScreenHandlers(t,p,o,selected,screen)
	if not screen then return screen end
	local id,first = LuaConversationScreen(screen):getScreenID(),greeting(p,o)
	if first==id or id=="busy" then return screen end
	local nextLine = ({deck="refusal",purser="exercise",quiet="promise"})[first]
	if previous(p)==first and id==nextLine then
		advance(p,({deck=2,purser=3,quiet=10})[first])
		return screen
	end
	return LuaConversationTemplate(t):getScreen("busy")
end

-- Shared salvage encounter. Only active pursers in the hold receive the clearance.
local gang = {{"breaker",-1,-11},{"breaker",1,-15},{"boss",0,-18}}
local function slot(i) return prefix.."guard"..i end
function S:fallen(o)
	if not o then return 1 end
	for i=1,#gang do
		if readData(slot(i))==oid(o) then writeData(slot(i).."Down",1) break end
	end
	return 1
end
local function resetGang()
	for i,d in ipairs(gang) do
		local o = lookup("guard"..i)
		deleteData(slot(i))
		deleteData(slot(i).."Down")
		if actor(o,d[1]) and not CreatureObject(o):isDead() then SceneObject(o):destroyObjectFromWorld() end
	end
	deleteData(prefix.."last")
end
local function defend(anchor,now)
	local team = {}
	if anchor and room(3) then
		-- The native range query includes the building contents. Only the hold counts.
		for _,p in ipairs(SceneObject(anchor):getPlayersInRange(32) or {}) do
			if present(p,anchor,26) and stage(p)==5 then table.insert(team,p) end
		end
	end
	local last = readData(prefix.."last")
	if last>0 and now-last>=15000 then resetGang() end
	if #team==0 then return end
	writeData(prefix.."last",now)
	local clear = true
	for i,d in ipairs(gang) do
		if readData(slot(i).."Down")==0 then
			local o = lookup("guard"..i)
			if actor(o,d[1]) and CreatureObject(o):isDead() then
				writeData(slot(i).."Down",1)
			else
				clear = false
				if not actor(o,d[1]) or cell(o)~=base+3 then
					if actor(o,d[1]) then SceneObject(o):destroyObjectFromWorld() end
					o = spawnMobile(zone,actors..d[1],0,d[2],0,d[3],0,base+3)
					if actor(o,d[1]) and cell(o)==base+3 then
						writeData(slot(i),oid(o))
						createObserver(OBJECTDESTRUCTION,S.screenplayName,"fallen",o)
						CreatureObject(o):engageCombat(team[(i-1)%#team+1])
					else
						if o then SceneObject(o):destroyObjectFromWorld() end
						printLuaError("RebelHull: unable to place salvage gang")
					end
				end
			end
		end
	end
	if not clear then return end
	resetGang()
	for _,p in ipairs(team) do
		if stage(p)==5 and present(p,anchor,26) then
			advance(p,6)
			tell(p,"Ina Pell: They've been cutting the doors off. Try the lift gate at the back of the hold.")
		end
	end
end
function S:watch(_,run)
	if tonumber(run)~=readData(prefix.."run") or not isZoneEnabled(zone) then return end
	local now = getTimestampMilli()
	if now>=readData(prefix.."repair") then
		place("mate")
		for k in pairs(posts) do if k~="mate" then place(k) end end
		writeData(prefix.."repair",now+60000)
	end
	defend(post("lock"),now)
	createEvent(3000,self.screenplayName,"watch",nil,run)
end
function S:start()
	if not isZoneEnabled(zone) then return end
	local run = readData(prefix.."run")+1
	writeData(prefix.."run",run)
	deleteData(prefix.."repair")
	self:watch(nil,tostring(run))
end

local labels = {entry="Board the First Bell",exit="Disembark on Lok",board="Read the crew board",lift="Divert the lift",
	lock="Open the miners' dormitory",back="Return to the hold",roll="Check the bedding roll",down="Lower the lift by hand",
	up="Return to the upper deck",night="Read the original register",call="Call the purser"}
local function action(p,o)
	if not alive(p) or not lok(p) or not lok(o) or cell(p)~=cell(o) or SceneObject(p):getDistanceTo(o)>4 then return end
	for _,k in ipairs({"exit","back","up"}) do if same(o,post(k)) then return k end end
	if not C:finished(p) then return end
	local n = stage(p)
	if n>=2 and n<=9 and same(o,post("entry")) then return "entry" end
	if n==2 and same(o,post("board")) then return "call" end
	if (n==3 or n==4) and same(o,post("board")) then return "board" end
	if n==4 and same(o,post("lift")) then return "lift" end
	if n>=6 and n<=10 and same(o,post("lock")) then return "lock" end
	if n>=7 and n<=10 and same(o,post("roll")) then return n==7 and "roll" or "down" end
	if n==9 and same(o,post("night")) then return "night" end
end
RaelHullMenu = {}
function RaelHullMenu:fillObjectMenuResponse(o,menu,p)
	local k = action(p,o)
	if k then LuaObjectMenuResponse(menu):addRadialMenuItem(20,3,labels[k]) end
end
local routes = {entry={1,14,"exit"},lock={4,-26,"back"},back={3,-19,"lock"},down={5,-26,"up"},up={4,-35,"back"}}
local function travel(p,k)
	local d = routes[k]
	if not room(d[1]) or not post(d[3]) or not post("exit") or (k=="down" and not post("back")) then return tell(p,"Lift unpowered. Try the call again in a moment.") end
	-- Every route changes the player's parent cell, even on the same planet.
	SceneObject(p):switchZone(zone,0,d[1]==5 and -5 or 0,d[2],base+d[1])
	if not lok(p) or cell(p)~=base+d[1] then return end
	if k=="lock" and stage(p)==6 then advance(p,7) end
	if k=="down" and stage(p)==8 then advance(p,9) end
	join(p)
end
function S:routed(p,sui,event,row)
	local o,i = answer(p,sui,event,row,"hullPage")
	if not o or action(p,o)~="lift" then return end
	if i~=3 then return tell(p,"The car rises a handspan and settles back. Read the crew board again or try the selector.") end
	join(p)
	advance(p,5)
	tell(p,"The car slides sideways into the transfer hold. Ina ducks. Someone is stripping the ship ahead of you!")
end
function RaelHullMenu:handleObjectMenuSelect(o,p,option)
	if option~=20 then return 0 end
	local k = action(p,o)
	if not k then return 0 end
	if k=="exit" then
		local h = getTerrainHeight(p,-5758,-4752)
		if h then
			leave(p)
			SceneObject(p):switchZone(zone,-5758,h,-4752,0)
		else tell(p,"Waiting for the boarding ramp. Try again.") end
	elseif routes[k] then travel(p,k)
	elseif k=="call" then join(p)
	elseif k=="board" then
		join(p)
		advance(p,4)
		tell(p,"FIRST BELL   /   Eight day berths occupied. Car Two stranded. Quay closed. Divert via the transfer hold. A grease mark covers the line below.")
	elseif k=="lift" then
		put(p,"hullPage",menu(p,o,S.screenplayName,"routed",15283,"Shift lift   /   Car Two",
			"Quay shutter closed. Eight day berths occupied. Which route did the purser mark on the crew board?",
			{"Send Car Two to the quay.","Recall Car One to the dormitory.","Divert Car Two through the transfer hold."}))
	elseif k=="roll" then
		join(p)
		put(p,"upperCount",8)
		advance(p,8)
		tell(p,"Eight bunks clear. The Imperial plan ends here. Eight more signatures show through the paper. The lift chain runs on through the floor. Use the manual descent here.")
	elseif k=="night" then
		local ina = join(p)
		if ina then
			put(p,"lowerCount",8)
			tell(p,"Eight more bunks. Each shares a number with one upstairs. The last line reads 'All ashore. I. Pell.' Speak to Ina here.")
		else tell(p,"Call Ina again at this register in a moment.") end
	end
	return 0
end
