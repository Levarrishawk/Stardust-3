-- In Good Hands, 08. Brann's numbered property is held on a personal claim slip.
-- No inventory capacity, global sale timer or other player's delivery can strand a porter.
RebelFriends = ScreenPlay:new {screenplayName="RebelFriends"}
registerScreenPlay("RebelFriends",true)
local S = RebelFriends
local Journal = require("managers.quest.journal")
local quest = Journal.key("crsc_rael_room_full")
local file,room = "RebelAntiquities",37000203
local function get(p,k) return readScreenPlayData(p,file,k) end
local function put(p,k,v) writeScreenPlayData(p,file,k,tostring(v)) end
local function step(p) return tonumber(get(p,"friendsStage")) or 0 end
local function ready(p)
	local ghost = p and CreatureObject(p):getPlayerObject()
	return ghost and PlayerObject(ghost):hasBadge(THEME_PARK_REBEL_BADGE)
		and CreatureObject(p):getFaction() == FACTIONREBEL and get(p,"stage") == "5"
		and get(p,"account") == "1" and get(p,"saleStage") == "10" and get(p,"cupsStage") == "5"
end

local function tell(p,text) CreatureObject(p):sendSystemMessage(text) end
local function slip(p)
	local id = get(p,"porterCase")
	if id == "14" then return "Case 14 - chalk tin. Mira Sol, upper rail near the entrance." end
	if id == "19" then return "Case 19 - tuning forks. Renn Daal, lower floor by the loading passage." end
	if id == "26" then
		if step(p) < 7 then return "Case 26 - six silk ribbons, 4.8 kilos. Check the lock at the service worktable on the east side downstairs." end
		return "Case 26 - Eri, behind the bidders on the lower floor."
	end
	if step(p) == 2 then
		if get(p,"signed14") == "1" then return "Collect case 19 from Brann's booth." end
		if get(p,"signed19") == "1" then return "Collect case 14 from Brann's booth." end
		return "Collect case 14 or 19 from the crates beside Brann Tal."
	end
	if step(p) == 3 then return "Both receipts are in. Collect case 26 from Brann's booth." end
end

function S:sync(p,refresh)
	if not ready(p) then return end
	local n = step(p)
	RebelAppraisal.record(p,quest,n,9)
	if n == 9 and RebelBidder then RebelBidder:sync(p,refresh) end
	local mark = n == 0 and "gallery" or n < 9 and "port" or "done"
	local old = get(p,"friendsMark")
	if old ~= mark or refresh then
		if mark == "done" then
			if old ~= mark then Journal.clearWaypoint(p,quest) end
		elseif mark == "gallery" then
			Journal.waypoint(p,quest,"coruscant",-2014,40,-23,"Galactic Antiquities - Porter Wanted","")
		else
			Journal.waypoint(p,quest,"coruscant",-119,40,3216,"Coruscant Starport - East Arrivals","")
		end
		put(p,"friendsMark",mark)
	end
	if refresh and n >= 2 and n <= 7 and slip(p) then tell(p,slip(p)) end
end
local function advance(p,n)
	put(p,"friendsStage",n)
	S:sync(p,false)
end

-- Invoked only through the veteran branch of the existing Luthen conversation.
function S:offer(p,screen)
	if not ready(p) or step(p) >= 9 then return end
	if step(p) == 0 then
		local prompt = get(p,"nimaRole") == "cover" and "Nima put me down as a porter. Can you make it official?" or "Can you find me work at the next sale?"
		LuaConversationScreen(screen):addOption(prompt,"rael_porter")
	else
		LuaConversationScreen(screen):addOption("Where was the collection booth again?","rael_shift")
	end
end
function S:gallery(p,id)
	if not ready(p) then return false end
	if step(p) == 0 and id == "rael_hire" then advance(p,1) return true end
	return (id == "rael_porter" and step(p) == 0) or (id == "rael_shift" and step(p) > 0 and step(p) < 9)
end

-- Both decks belong to arrivals1. Keep the diagonal stair and the existing port route clear.
local hi,lo = .639,-.521
local cast = {
	brann={38.65,hi,44.1,123}, mira={41,hi,49,160}, renn={43,lo,32.5,55},
	eri={54.1,lo,41.8,-156}, cavo={52,lo,32.65,0}, aide={54.15,lo,33.6,-63},
	buyer={51,lo,37.2,166}, mother={52.8,lo,37.7,188}, son={54,lo,36.9,-148},
	agent={50.3,lo,39.1,154}
}
local desk = "object/tangible/furniture/all/frn_all_table_s01.iff"
local crate = "object/static/item/item_newbie_crate.iff"
local bag = "object/tangible/loot/misc/briefcase_s01.iff"
local pad = "object/static/item/item_tool_engineering_datapad.iff"
local kit = "object/static/item/item_tool_droid_toolkit.iff"
local scenery = {
	booth={39.4,hi,43,0,desk,"Collection Booth"}, slips={39.4,hi+.75,43,40,pad,"Porter Receipts"},
	rostrum={52,lo,33.9,0,desk,"Sale Rostrum"}, book={52,lo+.75,33.9,0,pad,"Sale Catalogue"},
	tools={56.45,lo,40.7,0,desk,"Service Worktable"}, kit={56.55,lo+.75,40.7,0,kit,"Service Kit"},
	spares={56.45,lo,42,0,crate,"Replacement Latches"}, parts={56.45,lo,39.4,0,crate,"Port Supplies"}
}
local cases = {["14"]=41.6,["19"]=43,["26"]=44.4}
for tag,z in pairs(cases) do
	scenery["rack"..tag]={37.3,hi,z,0,crate,"Collection Rack"}
	scenery[tag]={37.3,hi+1,z,90,bag,"Claim Case "..tag}
end
local function key(r) return "RebelFriends:" .. r end
local function valid(o,r)
	if not o or SceneObject(o):getParentID() ~= room or SceneObject(o):getZoneName() ~= "coruscant" then return false end
	if cast[r] then
		return SceneObject(o):isAiAgent() and AiAgent(o):getCreatureTemplateName() == "crsc_rael_friends_" .. r
			and not CreatureObject(o):isDead()
	end
	return scenery[r] and SceneObject(o):getTemplateObjectPath() == scenery[r][5]
end
local function place(r,d)
	local id = readData(key(r))
	if id ~= 0 and valid(getSceneObject(id),r) then return true end
	local o
	if d[5] then
		o = spawnSceneObject("coruscant",d[5],d[1],d[2],d[3],room,math.rad(d[4]))
		if o then
			SceneObject(o):setCustomObjectName(d[6])
			if cases[r] or r == "tools" then SceneObject(o):setObjectMenuComponent("RaelPorterMenu") end
		end
	else
		o = spawnMobile("coruscant","crsc_rael_friends_"..r,0,d[1],d[2],d[3],d[4],room)
		if o then AiAgent(o):addObjectFlag(AI_STATIONARY) end
	end
	if not o then return false end
	if SceneObject(o):getParentID() ~= room or SceneObject(o):getZoneName() ~= "coruscant" then
		SceneObject(o):destroyObjectFromWorld()
		return false
	end
	writeData(key(r),SceneObject(o):getObjectID())
	return true
end
function S:staff(_,run)
	if tonumber(run) ~= readData(key("run")) or not isZoneEnabled("coruscant") then return end
	local cell = getSceneObject(room)
	if cell and SceneObject(cell):getParentID() == 37000196 and SceneObject(cell):getZoneName() == "coruscant" then
		for _,group in ipairs({cast,scenery}) do
			for r,d in pairs(group) do
				if not place(r,d) then printLuaError("RebelFriends: missing arrivals post "..r) end
			end
		end
	end
	createEvent(60000,self.screenplayName,"staff",nil,run)
end
function S:start()
	if not isZoneEnabled("coruscant") then return end
	local run = readData(key("run"))+1
	writeData(key("run"),run)
	self:staff(nil,tostring(run))
end
local function identify(p,o,group)
	if not p or not o or not SceneObject(p):isPlayerCreature() or SceneObject(p):getParentID() ~= room
		or SceneObject(p):getZoneName() ~= "coruscant" or CreatureObject(p):isDead() or CreatureObject(p):isIncapacitated()
		or SceneObject(p):getDistanceTo(o) > (group == cast and 5 or 3.5) then return end
	local id = SceneObject(o):getObjectID()
	for r in pairs(group) do
		if readData(key(r)) == id and valid(o,r) then return r end
	end
end

local owners = {mira="14",renn="19",eri="26"}
local function greeting(p,r)
	if not r then return "public" end
	if RebelBidder then
		local nextScreen = RebelBidder:arrival(p,r)
		if nextScreen then return nextScreen end
	end
	if ready(p) then
		local n,tag = step(p),get(p,"porterCase")
		if r == "brann" then
			if n == 1 then return "hire" end
			if n == 2 and tag == "" then return "light" end
			if n == 3 then return "heavy" end
			if n >= 4 and n < 7 then return "recess" end
			if tag ~= "" then return "carry" end
		elseif owners[r] and tag ~= "" then
			if tag ~= owners[r] then return "wrong" end
			if n == 2 or n == 7 then return "to_"..r end
			if tag == "26" then return "recess" end
		elseif r == "cavo" then
			if n == 8 then return "quiet" end
			if n == 9 then return "standby" end
		end
	end
	return r == "brann" and "public" or r
end
RaelFriendsHandler = conv_handler:new {}
function RaelFriendsHandler:getInitialScreen(p,o,t)
	return LuaConversationTemplate(t):getScreen(greeting(p,identify(p,o,cast)))
end
local deliveries = {chalk="mira",music="renn",ribbons="eri"}
function RaelFriendsHandler:runScreenHandlers(t,p,o,selected,screen)
	if not screen then return screen end
	local r = identify(p,o,cast)
	local initial = greeting(p,r)
	local id = LuaConversationScreen(screen):getScreenID()
	local function fallback() return LuaConversationTemplate(t):getScreen(initial) end
	if not r or not ready(p) then return fallback() end
	if RebelBidder and id:sub(1,7) == "bidder_" then return RebelBidder:handle(t,p,r,screen,id) end
	if id == initial then
		if id == "wrong" or id == "carry" or id == "light" then tell(p,slip(p)) end
		return screen
	end
	if id == "roster" and initial == "hire" then
		advance(p,2)
	elseif deliveries[id] == r and initial == "to_"..r then
		local tag = owners[r]
		put(p,"signed"..tag,1)
		put(p,"porterCase","")
		if tag == "26" then
			advance(p,8)
		elseif get(p,"signed14") == "1" and get(p,"signed19") == "1" then
			advance(p,3)
		end
		if tag ~= "26" then tell(p,slip(p)) end
	elseif id == "handover" and initial == "quiet" then
		advance(p,9)
	else
		return fallback()
	end
	return screen
end

-- A private, captioned viewfinder. The playback can be revisited without resetting the lot.
local window = 15273
local views = {
	[4]={"Service Recess   /   Claim 26",
		"Six silk ribbons sit on a false bottom. A wire runs up to a brass flower on the lock. The petals are warm.",
		{"Inspect the brass flower","open"},{"Check the consignment label","label"}},
	[5]={"Claim 26   /   Live view",
		"The centre of the flower is a lens. The display shows a woman at the front of the sale. Tracking follows the person who helps her. Turn the case and capture a frame.",
		{"Follow the woman and her son","family"},{"Frame Brin and the Imperial attendant","transfer"},{"Watch the loading doors","doors"}},
	[6]={"Claim 26   /   Saved sequence",
		"Lot 31. A bell rings. Brin accepts another bid. His catalogue snaps shut. The loading doors open for a detention van.\n\nLot 32. No bell. Brin closes the catalogue. Bidding stops and the doors open again. What is the signal?",
		{"The bell","bell"},{"The payment","money"},{"Brin closing the catalogue","book"}}
}
local misses = {
	label="The freight label reads 4.8 kilos. Six ribbons barely move the scale. Inspect the flower.",
	family="The frame catches two faces and no staff. Turn the case toward the rostrum.",
	doors="A dark van waits beyond the glass. The payment is out of frame.",
	bell="Brin accepted a bid after the bell. Compare the two lots again.",
	money="One payment covered both lots. Look for the gesture that ends each one."
}
local function usable(p,o)
	local r = identify(p,o,scenery)
	if not r or not ready(p) then return end
	local n,tag = step(p),get(p,"porterCase")
	if r == "tools" and tag == "26" and views[n] then return r end
	if cases[r] and tag == "" and get(p,"signed"..r) ~= "1" and
		((n == 2 and r ~= "26") or (n == 3 and r == "26")) then return r end
end
local function view(p,o,feedback)
	local n = step(p)
	local v = views[n]
	if not v then return end
	PlayerObject(CreatureObject(p):getPlayerObject()):closeSuiWindowType(window)
	local box = SuiListBox.new(S.screenplayName,"focus")
	box.setTitle(v[1])
	box.setPrompt((feedback and (feedback.."\n\n") or "")..v[2])
	for i=3,#v do box.add(v[i][1],v[i][2]) end
	box.setTargetNetworkId(SceneObject(o):getObjectID())
	box.setWindowType(window)
	box.setForceCloseDistance(4)
	box.setStoredData("reel",tostring(n))
	box.setProperty("","Size","540,460")
	box.setOkButtonText("Select")
	box.setCancelButtonText("Step away")
	box.sendTo(p)
end

RaelPorterMenu = {}
function RaelPorterMenu:fillObjectMenuResponse(o,menu,p)
	local r = usable(p,o)
	if r then LuaObjectMenuResponse(menu):addRadialMenuItem(20,3,r == "tools" and "Examine case 26" or "Carry case "..r) end
end
function RaelPorterMenu:handleObjectMenuSelect(o,p,option)
	if option ~= 20 then return 0 end
	local r = usable(p,o)
	if r == "tools" then
		view(p,o)
	elseif r then
		put(p,"porterCase",r)
		if r == "26" then advance(p,4) end
		tell(p,slip(p))
	end
	return 0
end
function S:focus(p,sui,event,row)
	row = tonumber(row)
	if not p or not sui or tonumber(event) ~= 0 or not row or row < 0 or row > 2 or row ~= math.floor(row) then return end
	local raw = LuaSuiBoxPage(sui):getSuiPageData()
	if not raw then return end
	local page = LuaSuiPageData(raw)
	local o = getSceneObject(page:getTargetNetworkId())
	if usable(p,o) ~= "tools" then return end
	local n = step(p)
	local choice = views[n][row+3]
	if not choice or page:getStoredData("reel") ~= tostring(n) or page:getStoredData(tostring(math.floor(row))) ~= choice[2] then return end
	local answer = choice[2]
	if misses[answer] then
		view(p,o,misses[answer])
	elseif n == 4 and answer == "open" then
		advance(p,5)
		view(p,o,"The holocam is recording through the lock.")
	elseif n == 5 and answer == "transfer" then
		local aide = getSceneObject(readData(key("aide")))
		local cavo = getSceneObject(readData(key("cavo")))
		if not valid(aide,"aide") or not valid(cavo,"cavo") then
			tell(p,"The staff have stepped away. Try the service worktable again in a minute.")
			return
		end
		CreatureObject(aide):doAnimation("check_wrist_device")
		CreatureObject(cavo):doAnimation("nod_head_once")
		put(p,"paymentFrame",1)
		advance(p,6)
		view(p,o,"Frame saved. Brin slips a credit chip under the attendant's docket. She pockets it. A second feed shows the loading doors.")
	elseif n == 6 and answer == "book" then
		put(p,"saleSignal","catalogue")
		advance(p,7)
		tell(p,"The catalogue snaps shut. The van pulls in and two officers step out. You save the recording and close the case. Find Eri behind the bidders.")
	end
end
