-- In Good Hands 22. The court is shared. Doors, destinations and escorts are personal.
RebelHouse = ScreenPlay:new {screenplayName="RebelHouse"}
registerScreenPlay("RebelHouse",true)
local S = RebelHouse
local Journal = require("managers.quest.journal")
local quest = Journal.key("crsc_rael_house")
local file,prefix,zone = "RebelAntiquities","RebelHouse:","coruscant"
local function get(p,k) return readScreenPlayData(p,file,k) end
local function put(p,k,v) writeScreenPlayData(p,file,k,tostring(v)) end
local function stage(p) return tonumber(get(p,"houseStage")) or 0 end
local function ready(p) return RebelBought:finished(p) end
local function oid(o) return SceneObject(o):getObjectID() end
local function tell(p,msg) CreatureObject(p):sendSystemMessage(msg) end
local function previous(p)
	local s = CreatureObject(p):getConversationSession()
	local last = s and LuaConversationSession(s):getLastConversationScreen()
	return last and LuaConversationScreen(last):getScreenID()
end
local function here(o,c)
	return o and SceneObject(o):getZoneName()==zone and SceneObject(o):getParentID()==c
end
local function valid(p)
	return p and SceneObject(p):isPlayerCreature() and not CreatureObject(p):isDead()
		and not CreatureObject(p):isIncapacitated() and ready(p)
end
local function stayed(p) return get(p,"nimaRole")=="cover" end
local function warned(p) return get(p,"fundWarning")=="1" end
local function told(p) return get(p,"osaConfidence")=="told" end
local function full(p) return get(p,"guestRoll")=="original" end

-- East arrivals, Founders Court (the clear passage between the two blocks), Cable Court.
local hall,flat = 37000203,1493982002
local parents = {[hall]=37000196,[flat]=1493973104}
local intercom = "object/tangible/furniture/all/frn_all_data_terminal_free_s2.iff"
local posts = {
	clerk={hall,40.78,.639,45.42,-56},
	eri={0,3426.02,0,2645.22,17},
	inspector={0,3426.59,0,2647.20,-164},
	witness={0,3427.79,0,2644.87,-79},
	agent={0,3412.59,0,2660.07,-128},
	vela={0,3417.82,0,2639.85,45,"Call Plate 6 - Oss"},
	jori={0,3410.75,0,2646.92,45,"Call Plate 8 - Pell"},
	senn={0,3402.97,0,2654.70,45,"Call Plate 11 - Senn"},
	school={0,3414.71,0,2678.88,-115},
	wash={0,3388.19,0,2651.94,62},
	osa={flat,-16.47,.035,-3.39,43}
}
local function actor(o,k)
	return o and SceneObject(o):isAiAgent() and AiAgent(o):getCreatureTemplateName()=="crsc_rael_house_"..k
end
local function matches(o,k,d)
	if not here(o,d[1]) then return false end
	if d[6] then return SceneObject(o):getTemplateObjectPath()==intercom end
	return actor(o,k) and not CreatureObject(o):isDead()
end
local function post(k)
	local id = readData(prefix..k)
	local o = id~=0 and getSceneObject(id)
	if matches(o,k,posts[k]) then return o end
end
local function place(k,d)
	if post(k) then return end
	if d[1]~=0 then
		local cell = getSceneObject(d[1])
		if not here(cell,parents[d[1]]) or not SceneObject(cell):isCellObject() then return end
	end
	local o
	if d[6] then
		o = spawnSceneObject(zone,intercom,d[2],d[3],d[4],0,math.rad(d[5]))
	else
		o = spawnMobile(zone,"crsc_rael_house_"..k,0,d[2],d[3],d[4],d[5],d[1])
	end
	if not matches(o,k,d) then
		if o then SceneObject(o):destroyObjectFromWorld() end
		return printLuaError("RebelHouse: missing "..k)
	end
	if d[6] then
		SceneObject(o):setCustomObjectName(d[6])
		SceneObject(o):setObjectMenuComponent("RaelCourtMenu")
	else AiAgent(o):addObjectFlag(AI_STATIONARY) end
	writeData(prefix..k,oid(o))
end
function S:staff(_,run)
	if tonumber(run)~=readData(prefix.."run") or not isZoneEnabled(zone) then return end
	for k,d in pairs(posts) do place(k,d) end
	createEvent(60000,self.screenplayName,"staff",nil,run)
end
function S:start()
	if not isZoneEnabled(zone) then return end
	local run = readData(prefix.."run")+1
	writeData(prefix.."run",run)
	self:staff(nil,tostring(run))
end
local function role(p,o)
	if not o or not valid(p) or SceneObject(p):getDistanceTo(o)>4 then return end
	for k,d in pairs(posts) do
		if here(p,d[1]) and readData(prefix..k)==oid(o) and matches(o,k,d) then return k end
	end
end

local items = {
	toolcase={"object/tangible/loot/misc/crsc_rael_toolcase.iff","Osa Kord - Silversmith's Tools"},
	mate={"object/tangible/loot/misc/crsc_rael_mate.iff","Osa's Silver Songbird - Answering Voice"},
	invoice={"object/tangible/mission/crsc_rael_invoice.iff"}
}
local function issued(p,k)
	local id = tonumber(get(p,k.."Serial"))
	local o = id and getSceneObject(id)
	if o and SceneObject(o):getTemplateObjectPath()==items[k][1] then return o end
end
local function carried(p,k)
	local o,bag = issued(p,k),CreatureObject(p):getSlottedObject("inventory")
	if o and bag and SceneObject(o):isASubChildOf(bag) then return o end
end
local function issue(p,k)
	if issued(p,k) then return carried(p,k)~=nil end
	local bag = CreatureObject(p):getSlottedObject("inventory")
	if not bag or SceneObject(bag):isContainerFullRecursive() then return false end
	local item = giveItem(bag,items[k][1],-1)
	if not item then return false end
	put(p,k.."Serial",oid(item))
	SceneObject(item):setCustomObjectName(items[k][2])
	if k=="mate" then SceneObject(item):setObjectMenuComponent("RaelMateMenu") end
	return true
end
local function lost(p)
	local n = stage(p)
	if n>=1 and n<=7 and not issued(p,"toolcase") then return "toolcase" end
	if n==10 and get(p,"mateCustody")=="player" and not issued(p,"mate") then return "mate" end
end
function S:offer(p,result)
	if not ready(p) then return end
	local k = lost(p)
	if k then
		LuaConversationScreen(result):addOption(k=="mate" and "Has Osa's bird turned up?" or "Can you trace Osa's tool case?", "rael_house_"..k)
	end
end
function S:recover(p,npc,id)
	local from = previous(p)
	local k = lost(p)
	if not k or id~="rael_house_"..k or not valid(p) or not here(p,37002117) or not here(npc,37002117)
		or not SceneObject(npc):isAiAgent() or AiAgent(npc):getCreatureTemplateName()~="luthen_rael"
		or CreatureObject(npc):isDead() or SceneObject(p):getDistanceTo(npc)>7
		or (from~="gallery_veteran" and from~="gallery_receipt" and from~="gallery_keepsake") then return "gallery_veteran" end
	return issue(p,k) and id or "rael_house_full"
end
local doors = {"vela","jori","senn"}
local routes = {
	vela={"Vela Oss","school","School Volunteer","My daughter has a red satchel. Her teacher keeps a spare key. Will you walk us over?"},
	jori={"Jori Pell","wash","Laundry Porter","Hear that clatter? My brother stacks the pans like that to tell me he's at the wash line. I'll go with him."},
	senn={"Tirra Senn","school","School Volunteer","The little ones can sleep in the reading room. I'll take the first watch. Can you get me across?"}
}
local function inCourt(n) return n>=3 and n<=5 end
local function pending(p)
	for _,k in ipairs(doors) do if get(p,"safe_"..k)=="" then return k end end
end
local function empty(p,k) return warned(p) and k~="senn" end
local function key(pid) return prefix.."walk:"..pid end
local function owner(id) return prefix.."owner:"..id end
local function remove(pid,id)
	if id==0 or readData(owner(id))~=pid then return end
	if readData(key(pid))==id then deleteData(key(pid)) end
	deleteData(owner(id))
	local o = getSceneObject(id)
	for _,k in ipairs(doors) do
		if actor(o,k) then
			AiAgent(o):setFollowObject(nil)
			SceneObject(o):destroyObjectFromWorld()
			return
		end
	end
end
local function companion(p,k)
	local pid = oid(p)
	local id = readData(key(pid))
	if id==0 or readData(owner(id))~=pid or not routes[k] then return end
	local o = getSceneObject(id)
	if here(o,0) and actor(o,k) and not CreatureObject(o):isDead() then
		local target = AiAgent(o):getFollowObject()
		if target and oid(target)==pid then return o end
	end
end
function S:watch(_,token)
	local id = tonumber(token)
	local pid = readData(owner(id))
	if pid==0 then return end
	local p = getSceneObject(pid)
	local o = here(p,0) and valid(p) and companion(p,get(p,"courtLead"))
	if not o or oid(o)~=id or not inCourt(stage(p)) or not PlayerObject(CreatureObject(p):getPlayerObject()):isOnline()
		or SceneObject(p):getDistanceTo(o)>30 then
		remove(pid,id)
		if p and SceneObject(p):isPlayerCreature() and ready(p) and inCourt(stage(p)) and readData(key(pid))==0
			and PlayerObject(CreatureObject(p):getPlayerObject()):isOnline() then
			S:sync(p,false)
			tell(p,"You've lost each other. Call the same flat again to meet at the plate.")
		end
		return
	end
	createEvent(4000,self.screenplayName,"watch",nil,token)
end
local function walk(p,k)
	local pid,d = oid(p),posts[k]
	remove(pid,readData(key(pid)))
	local o = spawnMobile(zone,"crsc_rael_house_"..k,0,d[2]+1.1,0,d[4]+1.1,45,0)
	if not here(o,0) or not actor(o,k) then
		if o then SceneObject(o):destroyObjectFromWorld() end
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
	writeData(key(pid),oid(o))
	writeData(owner(oid(o)),pid)
	put(p,"courtLead",k)
	createEvent(4000,S.screenplayName,"watch",nil,tostring(oid(o)))
	return true
end
local function stop(p,n)
	if n==0 then return -119,40,3216,"East Arrivals - Personal Effects Clerk" end
	if n==1 or n==6 then return 3426.02,0,2645.22,"Founders Court - Eri" end
	if n==2 then return 3412.59,0,2660.07,"Founders Court - Relief Clerk" end
	if inCourt(n) then
		local k = get(p,"courtLead")
		if routes[k] and companion(p,k) then
			local d = posts[routes[k][2]]
			return d[2],0,d[4],routes[k][3].." - "..routes[k][1]
		end
		local d = posts[routes[k] and k or pending(p)]
		if d then return d[2],0,d[4],d[6] end
	end
	if n>=7 and n<=9 then return 3378.40,0,2717.24,"Cable Court - Lodgings behind the laundry" end
end
function S:sync(p,refresh)
	if not ready(p) then return end
	local n = stage(p)
	if refresh then
		if get(p,"courtPage")~="" then put(p,"courtPage","") end
		if n==10 then
			local bird = carried(p,"mate")
			if bird then SceneObject(bird):setObjectMenuComponent("RaelMateMenu") end
		end
	end
	RebelAppraisal.record(p,quest,n,10)
	if n==10 and RebelTerms then RebelTerms:sync(p,refresh) end
	local x,y,z,label = stop(p,n)
	local mark = label or "done"
	if not refresh and mark==get(p,"houseMark") then return end
	if n==10 then Journal.clearWaypoint(p,quest)
	elseif not label or not Journal.waypoint(p,quest,zone,x,y,z,label,"") then return end
	put(p,"houseMark",mark)
end
local function advance(p,n)
	put(p,"houseStage",n)
	S:sync(p,false)
end
function S:finished(p)
	return ready(p) and stage(p)==10 and get(p,"invoiceShown")=="61-W7" and get(p,"mateIssued")=="1"
end
local function safe(p,k,where)
	put(p,"safe_"..k,where)
	put(p,"courtLead","")
	advance(p,stage(p)+1)
	if stage(p)==6 then tell(p,"All three households are accounted for. Return to Eri with the case.") end
end

-- Check any door first. A live escort reserves that door until the handoff.
local function usable(p,o)
	local k = role(p,o)
	if not routes[k] or not inCourt(stage(p)) or get(p,"safe_"..k)~="" then return end
	local lead = get(p,"courtLead")
	if lead=="" or lead==k then return k end
end
RaelCourtMenu = {}
function RaelCourtMenu:fillObjectMenuResponse(o,menu,p)
	if usable(p,o) then LuaObjectMenuResponse(menu):addRadialMenuItem(20,3,"Call flat") end
end
local function reply(p,k)
	if empty(p,k) then
		return k=="vela" and "A new voice on the plate. 'Vela and her little girl are away. Took the satchel and the good shoes. The senator's people got here yesterday.'"
			or "Two clean rings on the sill where the pans stood. A message crackles through. 'Jori here. My brother got us out before the collectors came. Don't leave an address.'"
	end
	local r = routes[k]
	local lead = stayed(p) and "[Nima's register gives the family's call sign.]" or "[Eri knocks twice on the pipe. Someone answers from inside.]"
	return lead.."\n\n"..r[1].."\n"..r[4].."\n\nWalk together to the "..r[3]..". If separated, use this plate again."
end
function RaelCourtMenu:handleObjectMenuSelect(o,p,option)
	if option~=20 then return 0 end
	local k = usable(p,o)
	if not k then return 0 end
	PlayerObject(CreatureObject(p):getPlayerObject()):closeSuiWindowType(15286)
	local box = SuiListBox.new(S.screenplayName,"answer")
	box.setTitle(posts[k][6])
	box.setPrompt(reply(p,k))
	box.add(empty(p,k) and "Leave the forwarding line blank." or "I'll walk with you.",k)
	box.setTargetNetworkId(oid(o))
	box.setForceCloseDistance(4)
	box.setStoredData("caller",tostring(oid(p)))
	box.setStoredData("step",tostring(stage(p)))
	box.setWindowType(15286)
	box.setProperty("","Size","565,450")
	box.setOkButtonText("Answer")
	box.setCancelButtonText("Step back")
	put(p,"courtPage",box.sendTo(p) or "")
	return 0
end
function S:answer(p,sui,event,row)
	if not p or not sui or not SceneObject(p):isPlayerCreature() then return end
	local raw = LuaSuiBoxPage(sui):getSuiPageData()
	if not raw then return end
	local page = LuaSuiPageData(raw)
	if page:getStoredData("caller")~=tostring(oid(p)) or page:getPageId()~=tonumber(get(p,"courtPage")) then return end
	put(p,"courtPage","")
	if tonumber(event)~=0 or tonumber(row)~=0 or page:getStoredData("step")~=tostring(stage(p)) then return end
	local k = usable(p,getSceneObject(page:getTargetNetworkId()))
	if not k or page:getStoredData("0")~=k then return end
	if empty(p,k) then
		safe(p,k,"warned")
	elseif walk(p,k) then
		self:sync(p,false)
		tell(p,"Walk "..routes[k][1].." to the "..routes[k][3]..". Speak to your contact together.")
	else
		self:sync(p,false)
		tell(p,"No answer. Ring again in a moment.")
	end
end
local function together(p,o,k)
	local walker = companion(p,k)
	return walker and SceneObject(p):getDistanceTo(walker)<=6 and SceneObject(o):getDistanceTo(walker)<=7
end
local function greeting(p,o,k)
	if not k then return "private" end
	local n = stage(p)
	if k=="clerk" then
		if n==0 then return "release" end
		if lost(p)=="toolcase" then return "trace" end
		return "signed"
	elseif k=="eri" then
		if n==1 then return carried(p,"toolcase") and "porter" or "no_case" end
		if n==2 then return "stall" end
		if inCourt(n) then return "guide" end
		if n==6 then return "receipt" end
		if n>6 then return "laundry" end
	elseif k=="agent" and n==2 then
		if stayed(p) then return full(p) and "margin" or "recognise" end
		return full(p) and "signature" or "errand"
	elseif k=="inspector" or k=="witness" then
		return n>=2 and "argument" or "watch"
	elseif (k=="school" or k=="wash") and inCourt(n) then
		local lead = get(p,"courtLead")
		if routes[lead] and routes[lead][2]==k then return together(p,o,lead) and "meet_"..lead or "missing" end
	elseif k=="osa" then
		if n==7 then
			if not carried(p,"toolcase") then return "no_case" end
			return told(p) and "place" or "threshold"
		end
		if n==8 then return carried(p,"invoice") and "knew" or "no_invoice" end
		if n==9 then return "request" end
		if n==10 then return "after" end
	end
	return "private"
end
RaelHouseHandler = conv_handler:new {}
function RaelHouseHandler:getInitialScreen(p,o,t)
	return LuaConversationTemplate(t):getScreen(greeting(p,o,role(p,o)))
end
local clerkSteps = {release="contents",contents="collect",trace="reissue"}
local outcomes = {margin="reclaim",recognise="reclaim",signature="divert",errand="divert"}
function RaelHouseHandler:runScreenHandlers(t,p,o,selected,screen)
	if not screen then return screen end
	local function show(id) return LuaConversationTemplate(t):getScreen(id) end
	local k = role(p,o)
	if not k or routes[k] then return show("private") end
	local id,from,n = LuaConversationScreen(screen):getScreenID(),previous(p),stage(p)
	local first = greeting(p,o,k)
	if id==first or id=="pause" then return screen end
	if k=="clerk" and clerkSteps[from]==id and (first==from or (first=="release" and from=="contents")) then
		if id=="contents" then return screen end
		if not issue(p,"toolcase") then return show("full") end
		if n==0 then advance(p,1) end
		return screen
	elseif k=="eri" then
		if first=="porter" and from==first and id=="dispute" then
			put(p,"deliveryDispute","open")
			advance(p,2)
			CreatureObject(o):doAnimation("check_wrist_device")
			return screen
		elseif first=="receipt" and from==first and id=="clear" and not pending(p) then
			put(p,"deliveryDispute","closed")
			advance(p,7)
			return screen
		end
	elseif k=="agent" and first==from and outcomes[first]==id then
		if full(p) then put(p,"thirdCollector","Iven Sar") end
		put(p,"schoolRegister",stayed(p) and "recovered" or "withheld")
		put(p,"courtGuide",stayed(p) and "nima" or "eri")
		advance(p,3)
		return screen
	elseif k=="school" or k=="wash" then
		local lead = get(p,"courtLead")
		if first==from and first=="meet_"..lead and id=="safe_"..lead then
			remove(oid(p),readData(key(oid(p))))
			safe(p,lead,k)
			return screen
		end
	elseif k=="osa" then
		if (first=="place" or first=="threshold") and first==from and id=="tools" then
			local case = carried(p,"toolcase")
			if not case then return show("no_case") end
			put(p,"toolsDelivered",oid(case))
			put(p,"osaVisit",told(p) and "table" or "door")
			put(p,"osaTools","returned")
			advance(p,8)
			SceneObject(case):destroyObjectFromWorld()
			SceneObject(case):destroyObjectFromDatabase()
			return screen
		elseif first=="knew" then
			if from==first and id=="read" then return screen end
			if from=="read" and id=="fold" then
				put(p,"invoiceShown",get(p,"perchInvoice"))
				advance(p,9)
				return screen
			end
		elseif first=="request" and from==first and id=="take" then
			if not issue(p,"mate") then return show("full") end
			put(p,"mateCustody","player")
			put(p,"mateIssued",1)
			advance(p,10)
			CreatureObject(p):playMusicMessage("sound/crsc_rael_mate.snd")
			return screen
		end
	end
	return show("private")
end

RaelMateMenu = {}
local function canWind(o,p)
	local bird = valid(p) and S:finished(p) and get(p,"mateCustody")=="player" and carried(p,"mate")
	return bird and o and oid(bird)==oid(o)
end
function RaelMateMenu:fillObjectMenuResponse(o,menu,p)
	if canWind(o,p) then LuaObjectMenuResponse(menu):addRadialMenuItem(121,3,"Wind songbird") end
end
function RaelMateMenu:handleObjectMenuSelect(o,p,option)
	if option==121 and canWind(o,p) then
		CreatureObject(p):playMusicMessage("sound/crsc_rael_mate.snd")
		tell(p,"Five notes. The little head turns and the answer comes in early, just as Osa showed you.")
	end
	return 0
end
