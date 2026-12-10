-- In Good Hands 23. Only the brief reconstruction is shared between investigators.
RebelTerms = ScreenPlay:new {screenplayName="RebelTerms"}
registerScreenPlay("RebelTerms",true)
local S = RebelTerms
local Journal = require("managers.quest.journal")
local quest = Journal.key("crsc_rael_terms")
local file,prefix,zone = "RebelAntiquities","RebelTerms:","coruscant"
local function get(p,k) return readScreenPlayData(p,file,k) end
local function put(p,k,v) writeScreenPlayData(p,file,k,tostring(v)) end
local function stage(p) return tonumber(get(p,"termsStage")) or 0 end
local function ready(p) return RebelHouse:finished(p) end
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

-- The closed bay shares a wall with the still-active public auction in 37000976.
local hall = 37000974
local tablePath = "object/tangible/furniture/all/frn_all_table_s01.iff"
local posts = {
	cavo={5.55,21.65,180},
	desk={5.55,20.28,0,tablePath,"Closed Rostrum"},
	left={1.45,16.5,90,tablePath,"Bidder 04 - Statement","four"},
	back={1.45,20.3,90,tablePath,"Bidder 09 - Statement","nine"},
	right={9.65,17.2,-90,tablePath,"Bidder 21 - Statement","last"},
	four={1.45,16.5,90,"object/static/item/item_document.iff","Bidder 04 - Folded Note","four",.75},
	nine={1.45,20.3,90,"object/static/item/item_tool_recording_rod.iff","Bidder 09 - Voice Record","nine",.75},
	last={9.65,17.2,-90,"object/static/item/item_tool_engineering_datapad.iff","Bidder 21 - Complaint","last",.75},
	stand={6.83,15.45,180,tablePath,"Paddle 17 - Pevo's Viewer","viewer"},
	viewer={6.83,15.45,0,"object/static/item/item_camera.iff","Paddle 17 - Pevo's Viewer","viewer",.75},
	bidder={3.78,18.96,115}, porter={4.95,18.6,-73}, clerk={7.98,19.45,-111}
}
local figures = {"bidder","porter","clerk"}
local function projected(k) return k=="bidder" or k=="porter" or k=="clerk" end
local function post(k)
	local d,id = posts[k],readData(prefix..k)
	local o = id~=0 and getSceneObject(id)
	if not here(o,hall) then return end
	if d[4] then
		if SceneObject(o):getTemplateObjectPath()==d[4] then return o end
	elseif SceneObject(o):isAiAgent() and AiAgent(o):getCreatureTemplateName()=="crsc_rael_terms_"..k
		and not CreatureObject(o):isDead() then return o end
end
local function place(k)
	local o,d = post(k),posts[k]
	if o then return o end
	local h = -.895+(d[7] or 0)
	if d[4] then
		o = spawnSceneObject(zone,d[4],d[1],h,d[2],hall,math.rad(d[3]))
	else
		o = spawnMobile(zone,"crsc_rael_terms_"..k,0,d[1],h,d[2],d[3],hall)
	end
	if not here(o,hall) then
		if o then SceneObject(o):destroyObjectFromWorld() end
		printLuaError("RebelTerms: missing "..k)
		return
	end
	if d[4] then
		SceneObject(o):setCustomObjectName(d[5])
		if d[6] then SceneObject(o):setObjectMenuComponent("RaelTermsMenu") end
	else AiAgent(o):addObjectFlag(AI_STATIONARY) end
	writeData(prefix..k,oid(o))
	return o
end
function S:staff(_,run)
	if tonumber(run)~=readData(prefix.."run") or not isZoneEnabled(zone) then return end
	local cell = getSceneObject(hall)
	if here(cell,37000967) and SceneObject(cell):isCellObject() then
		for k in pairs(posts) do if not projected(k) then place(k) end end
	end
	createEvent(60000,self.screenplayName,"staff",nil,run)
end
function S:clear(_,token)
	if tonumber(token)~=readData(prefix.."reel") then return end
	for _,k in ipairs(figures) do
		local o = post(k)
		if o then SceneObject(o):destroyObjectFromWorld() end
		deleteData(prefix..k)
	end
end
function S:start()
	if not isZoneEnabled(zone) then return end
	local run = readData(prefix.."run")+1
	writeData(prefix.."run",run)
	self:clear(nil,readData(prefix.."reel"))
	self:staff(nil,tostring(run))
end
local function role(p,o)
	if not o or not here(p,hall) or not valid(p) or SceneObject(p):getDistanceTo(o)>4 then return end
	for k,d in pairs(posts) do
		if readData(prefix..k)==oid(o) and post(k) then return d[6] or k end
	end
end

local records = {
	four={"04 - The woman in the patched coat",
		"I'd gone for a kettle. She'd laid her credits on the seat between us, in tens. At two hundred she started counting again. At two twelve she put a hand over them. That little silver thing was still singing.\n\nWhat fixes the moment?",
		{"The porter collects a kettle.","Osa covers her credits at the winning bid.","Osa pays for the bird."},2,
		"Osa kept the money. Pevo had the winning paddle.","Osa at the seat on the left, counting out the last bid."},
	nine={"09 - A seat by the wall",
		"The clerk had a lens in her sleeve. I leaned out of the way so she'd have a clear shot of the bird. She waved me back. She wanted the row behind me.\n\nWhere did the clerk point the lens?",
		{"At the auctioneer's book.","At the maker's mark on the bird.","Across the seats, towards the losing bidder."},3,
		"The silver bird was on the rostrum. The clerk wanted the row of seats.","The clerk on the right, lens turned away from the goods."},
	last={"21 - Complaint about a porter",
		"She let my case fall. Both hands off the handles to sit with that poor woman. I asked for her number. She tucked her headtails into her coat and gave the old woman her hand. I've a good mind to claim for the case.\n\nWhat put the porter in the picture?",
		{"She went to comfort the woman who lost.","She carried the goods to Pevo.","She raised the winning paddle."},1,
		"She had already set the case down when the picture was taken.","A Twi'lek porter beside Osa, holding her hand."},
	viewer={"Paddle 17 - The first sale",
		"At the last bid the clerk caught two faces in one frame. Look at the porter beside Osa. You helped someone else wear her coat and carry her number.\n\nWho was she?",
		{"Nima Venn, the clerk.","Eri, the porter Brann stood in for.","Hessa, the witness."},2,
		"Think of the tag Brann Tal took that night. Run the viewer again."}
}
local order = {"four","nine","last"}
local function pending(p)
	local list = {}
	for _,k in ipairs(order) do
		if get(p,"terms_"..k)~="1" then table.insert(list,records[k][1]:sub(1,2)) end
	end
	return table.concat(list,", ")
end
function S:sync(p,refresh)
	if not ready(p) then return end
	local n = stage(p)
	if refresh and get(p,"termsPage")~="" then put(p,"termsPage","") end
	RebelAppraisal.record(p,quest,n,8)
	if n==8 and RebelCustomer then RebelCustomer:sync(p,refresh) end
	local label = "Level 1312 cantina - Cavo Brin, closed sale bay"
	if n>=1 and n<=3 then label = "Closed sale bay - Bidders "..pending(p)
	elseif n==4 or n==5 then label = "Closed sale bay - Pevo's viewer, paddle 17"
	elseif n==8 then label = "done" end
	if not refresh and get(p,"termsMark")==label then return end
	if n==8 then Journal.clearWaypoint(p,quest)
	elseif not Journal.waypoint(p,quest,zone,-5816,0,-4921,label,"") then return end
	put(p,"termsMark",label)
end
local function advance(p,n)
	put(p,"termsStage",n)
	S:sync(p,false)
end
function S:inProgress(p)
	return ready(p) and stage(p)<8
end
function S:finished(p)
	return ready(p) and stage(p)==8 and get(p,"rostrumSales")=="1" and get(p,"cavoPassage")=="wanted"
end

local function onMark(p)
	local so = SceneObject(p)
	return (so:getPositionX()-5.45)^2+(so:getPositionY()-15.45)^2<=1.15^2
end
local function playing()
	for _,k in ipairs(figures) do if not post(k) then return false end end
	return true
end
local function replay(p)
	local token = readData(prefix.."reel")+1
	writeData(prefix.."reel",token)
	for _,k in ipairs(figures) do
		if not place(k) then
			S:clear(nil,token)
			tell(p,"The picture breaks up. Run the viewer again.")
			return
		end
	end
	createEvent(45000,S.screenplayName,"clear",nil,tostring(token))
	local porter = post("porter")
	if not porter then return end
	put(p,"termsFrame",oid(porter))
	if stage(p)==4 then advance(p,5) end
	CreatureObject(p):playMusicMessage("sound/crsc_rael_five.snd")
	tell(p,"Two hundred and twelve. Sold. Look towards Cavo. The clerk turns her lens as a porter leans in. Use Identify the porter on the viewer.")
end
local function usable(p,o)
	local k = role(p,o)
	if not records[k] then return end
	local n = stage(p)
	if k=="viewer" then
		if (n==4 or n==5) and pending(p)=="" then return k end
	elseif n>=1 and n<=5 then return k end
end
RaelTermsMenu = {}
function RaelTermsMenu:fillObjectMenuResponse(o,menu,p)
	local k = usable(p,o)
	if not k then return end
	local m = LuaObjectMenuResponse(menu)
	if k=="viewer" then
		m:addRadialMenuItem(20,3,"Run reconstruction")
		if stage(p)==5 then m:addRadialMenuItem(121,3,"Identify the porter") end
	else m:addRadialMenuItem(20,3,"Hear bidder "..records[k][1]:sub(1,2)) end
end
local function current(p)
	local porter = post("porter")
	return porter and playing() and get(p,"termsFrame")==tostring(oid(porter))
end
function RaelTermsMenu:handleObjectMenuSelect(o,p,option)
	local k = usable(p,o)
	if not k then return 0 end
	if k=="viewer" then
		if not onMark(p) then
			tell(p,"Face the rostrum. Stand a pace to the left of the viewer, level with its lens.")
			return 0
		end
		if option==20 then replay(p) return 0 end
		if option~=121 or stage(p)~=5 then return 0 end
		if not current(p) then tell(p,"The frame has gone dark. Run the reconstruction again.") return 0 end
	elseif option~=20 then return 0 end
	local d = records[k]
	PlayerObject(CreatureObject(p):getPlayerObject()):closeSuiWindowType(15287)
	local box = SuiListBox.new(S.screenplayName,"answer")
	box.setTitle(d[1])
	box.setPrompt(d[2])
	for i,text in ipairs(d[3]) do box.add(text,k..i) end
	box.setTargetNetworkId(oid(o))
	box.setForceCloseDistance(4)
	box.setStoredData("caller",tostring(oid(p)))
	box.setStoredData("step",tostring(stage(p)))
	box.setWindowType(15287)
	box.setProperty("","Size","590,475")
	box.setOkButtonText("Answer")
	box.setCancelButtonText("Step back")
	put(p,"termsPage",box.sendTo(p) or "")
	return 0
end
function S:answer(p,sui,event,row)
	if not p or not sui or not SceneObject(p):isPlayerCreature() then return end
	local raw = LuaSuiBoxPage(sui):getSuiPageData()
	if not raw then return end
	local page = LuaSuiPageData(raw)
	if page:getStoredData("caller")~=tostring(oid(p)) or page:getPageId()~=tonumber(get(p,"termsPage")) then return end
	put(p,"termsPage","")
	local i = tonumber(row)
	if tonumber(event)~=0 or not i or i<0 or i>2 or i%1~=0 or page:getStoredData("step")~=tostring(stage(p)) then return end
	local k = usable(p,getSceneObject(page:getTargetNetworkId()))
	if not k or page:getStoredData(tostring(i))~=k..(i+1) then return end
	if k=="viewer" and (not onMark(p) or not current(p)) then
		tell(p,"Return to Pevo's position and run the viewer again.")
		return
	end
	local d = records[k]
	if i+1~=d[4] then tell(p,d[5]) return end
	if k=="viewer" then
		put(p,"firstSalePorter","eri")
		advance(p,6)
		tell(p,"Eri. The Office had her picture before you ever met her. Ask Cavo about number 26.")
		return
	end
	if get(p,"terms_"..k)~="1" then
		put(p,"terms_"..k,1)
		advance(p,stage(p)+1)
	end
	local left = pending(p)
	tell(p,d[6].." "..(left=="" and "Face the rostrum from a pace left of viewer 17. Run the reconstruction." or "Still to hear from "..left.."."))
end

local function greeting(p,o)
	if role(p,o)~="cavo" then return "private" end
	local n = stage(p)
	if n==0 then return "closed" end
	if n<=3 then return "notes" end
	if n<=5 then return "position" end
	if n==6 then return get(p,"cavoLink")=="lost" and "cut" or "wire" end
	if n==7 then return "fare" end
	return "after"
end
RaelTermsHandler = conv_handler:new {}
function RaelTermsHandler:getInitialScreen(p,o,t)
	return LuaConversationTemplate(t):getScreen(greeting(p,o))
end
local nextLine = {closed="ticket",ticket="job",job="proof",proof="listen",
	cut="tag",wire="tag",tag="book",book="sale",fare="morning"}
function RaelTermsHandler:runScreenHandlers(t,p,o,selected,screen)
	if not screen then return screen end
	local function private() return LuaConversationTemplate(t):getScreen("private") end
	local first = greeting(p,o)
	if first=="private" then return private() end
	local id,from = LuaConversationScreen(screen):getScreenID(),previous(p)
	if id==first or id=="pause" then return screen end
	if not from or nextLine[from]~=id then return private() end
	if first=="closed" and (from=="closed" or from=="ticket" or from=="job" or from=="proof") then
		if id=="listen" then advance(p,1) end
	elseif (first=="cut" or first=="wire") and (from==first or from=="tag" or from=="book") then
		if id=="sale" then
			put(p,"eriSecondEscape","brann")
			put(p,"rostrumSales",1)
			advance(p,7)
		end
	elseif first=="fare" and from=="fare" then
		put(p,"cavoPassage","wanted")
		advance(p,8)
	else return private() end
	return screen
end
