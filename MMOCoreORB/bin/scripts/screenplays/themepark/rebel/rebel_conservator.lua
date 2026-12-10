-- In Good Hands, 13. The hotel, worktable and reader are shared.
-- Each character keeps their own impression, commission and settlement copy.
RebelConservator = ScreenPlay:new {screenplayName="RebelConservator"}
registerScreenPlay("RebelConservator",true)
local S = RebelConservator
local Journal = require("managers.quest.journal")
local quest = Journal.key("crsc_rael_conservator")
local file = "RebelAntiquities"
local function get(p,k) return readScreenPlayData(p,file,k) end
local function put(p,k,v) writeScreenPlayData(p,file,k,tostring(v)) end
local function stage(p) return tonumber(get(p,"conservatorStage")) or 0 end
local function ready(p)
	local ghost = p and CreatureObject(p):getPlayerObject()
	return ghost and PlayerObject(ghost):hasBadge(THEME_PARK_REBEL_BADGE)
		and CreatureObject(p):getFaction() == FACTIONREBEL and get(p,"account") == "1"
		and get(p,"stage") == "5" and get(p,"bidderStage") == "7" and get(p,"brannFlight") == "CT-71"
		and get(p,"brannTicket") == "26" and get(p,"eriSafe") == "1"
		and get(p,"nightStage") == "4" and get(p,"emptiesStage") == "7" and get(p,"receiptStage") == "7"
end

function S:finished(p)
	return ready(p) and stage(p) == 7
end
local zone,room = "chandrila",35791594
local marks = {
	bench={zone,214,6,-2845,"Hanna City Hotel - Hessa Marrin's worktable"},
	hotel={zone,221,6,-2843,"Hanna City Hotel - Mon Mothma, right meeting room"}
}
local stops = {[0]="bench","bench","bench","bench","hotel","hotel","hotel","done"}
function S:sync(p,refresh)
	if not ready(p) then return end
	local n = stage(p)
	local mark = stops[n]
	if not mark then return end
	-- The gallery handoff is the receipt for a missing piece. Never issue a second physical prop.
	if n < 7 and get(p,"silverPerch") == "" then put(p,"silverPerch","carried") end
	if refresh and get(p,"conservatorPage") ~= "" then put(p,"conservatorPage","") end
	RebelAppraisal.record(p,quest,n,7)
	if n == 7 and RebelDonor then RebelDonor:sync(p,refresh) end
	local old = get(p,"conservatorMark")
	if old == mark and not refresh then return end
	if mark == "done" then
		if old ~= mark then Journal.clearWaypoint(p,quest) end
	else
		local m = marks[mark]
		if not Journal.waypoint(p,quest,m[1],m[2],m[3],m[4],m[5],"") then return end
	end
	put(p,"conservatorMark",mark)
end
local function advance(p,n)
	put(p,"conservatorStage",n)
	S:sync(p,false)
end
local function previous(p)
	local session = CreatureObject(p):getConversationSession()
	local last = session and LuaConversationSession(session):getLastConversationScreen()
	return last and LuaConversationScreen(last):getScreenID()
end

local prefix = "RebelConservator:"
local actors = "crsc_rael_conservator_"
local function oid(o) return SceneObject(o):getObjectID() end
local function here(o,cell)
	return o and SceneObject(o):getZoneName() == zone and SceneObject(o):getParentID() == cell
end
local function near(p,o,cell)
	return here(o,cell) and here(p,cell) and SceneObject(p):isPlayerCreature()
		and not CreatureObject(p):isDead() and not CreatureObject(p):isIncapacitated()
		and SceneObject(p):getDistanceTo(o) <= 4 and ready(p)
end
-- Outside the west end of the hotel steps, below the raised terrace.
-- The reader is in Mon's existing third meeting room, clear of the doorway.
local posts = {
	hessa={0,214,6,-2844,180},
	apprentice={0,212.84,6,-2845,90},
	table={0,214,6,-2845.2,0,"object/tangible/furniture/all/frn_all_table_s02.iff","Marrin's Restoration Table"},
	gauge={0,213.85,6.755,-2844.96,0,"object/static/item/item_tool_instrument_calibrator.iff"},
	book={0,214.48,6.77,-2845.13,0,"object/static/item/item_document.iff"},
	mold1={0,213.67,6.765,-2845.42,0,"object/static/item/item_tool_handheld_viewscreen_s1.iff"},
	mold2={0,213.97,6.765,-2845.42,0,"object/static/item/item_tool_handheld_viewscreen_s1.iff"},
	mold3={0,214.27,6.765,-2845.42,0,"object/static/item/item_tool_handheld_viewscreen_s1.iff"},
	reader={room,-22,1.6,-15.5,-45,"object/tangible/furniture/all/frn_all_data_terminal_free_s2.iff","Foundation Settlement Reader"}
}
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
	if d[1] == room and not here(getSceneObject(room),35791584) then return false end
	local o
	if d[6] then
		o = spawnSceneObject(zone,d[6],d[2],d[3],d[4],d[1],math.rad(d[5]))
		if o and d[7] then
			SceneObject(o):setCustomObjectName(d[7])
			SceneObject(o):setObjectMenuComponent("RaelConservationMenu")
		end
	else
		o = spawnMobile(zone,actors..k,0,d[2],d[3],d[4],d[5],d[1])
		if o then AiAgent(o):addObjectFlag(AI_STATIONARY) end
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
	for k,d in pairs(posts) do
		if not place(k,d) then printLuaError("RebelConservator: missing "..k) end
	end
	createEvent(60000,self.screenplayName,"staff",nil,run)
end
function S:start()
	if not isZoneEnabled(zone) then return end
	local run = readData(prefix.."run")+1
	writeData(prefix.."run",run)
	self:staff(nil,tostring(run))
end
local function at(p,o,k)
	return o and oid(o) == readData(prefix..k) and valid(o,k,posts[k]) and near(p,o,posts[k][1])
end
local function injured(p) return get(p,"hessaInjured") == "1" end
local function greeting(p,o)
	if at(p,o,"hessa") then
		if RebelDonor and RebelDonor:needsCards(p) then return "supper_slips" end
		local n = stage(p)
		if n == 0 then return injured(p) and "splint" or "home" end
		if n == 1 then return "guide" end
		if n == 2 then return "read" end
		if n == 3 then return "maker" end
		if n >= 4 and n < 7 then return "directions" end
	elseif at(p,o,"apprentice") and stage(p) == 1 then
		return injured(p) and "steady" or "guide"
	end
	return "public"
end
RaelConservatorHandler = conv_handler:new {}
function RaelConservatorHandler:getInitialScreen(p,o,t)
	return LuaConversationTemplate(t):getScreen(greeting(p,o))
end
function RaelConservatorHandler:runScreenHandlers(t,p,o,selected,screen)
	if not screen then return screen end
	local id,from = LuaConversationScreen(screen):getScreenID(),previous(p)
	local first = greeting(p,o)
	if first == id then return screen end
	if first == "supper_slips" and from == first and id == "supper_short" then
		RebelDonor:copyCards(p)
		return screen
	end
	if first == "home" or first == "splint" then
		if id == "examine" and from == first then return screen end
		if id == "lesson" and from == "examine" then
			advance(p,1)
			return screen
		end
	elseif first == "maker" then
		if id == "reply" and from == "maker" then return screen end
		if id == "duet" and (from == "reply" or from == "maker") then
			advance(p,4)
			return screen
		end
	end
	return LuaConversationTemplate(t):getScreen("public")
end

-- Keep the existing Theme Park handler for all of Mon's original assignments.
rael_mothma_conv_handler = theme_park_rebel_mission_giver_conv_handler:new {}
local handler = rael_mothma_conv_handler
local greetings = {[4]="fund_crest",[5]="fund_hint",[6]="fund_result"}
local function meeting(p,o)
	return near(p,o,room) and SceneObject(o):isAiAgent() and AiAgent(o):getCreatureTemplateName() == "mon_mothma"
		and not CreatureObject(o):isDead() and ThemeParkRebel:getActiveNpcNumber(p) ~= 16
end
function handler:getInitialScreen(p,o,t)
	local id = meeting(p,o) and greetings[stage(p)]
	if not id and RebelDonor and RebelDonor:canWarn(p) and meeting(p,o) then id = "supper_warn" end
	if id then return LuaConversationTemplate(t):getScreen(id) end
	return conv_handler.getInitialScreen(self,p,o,t)
end
function handler:runScreenHandlers(t,p,o,selected,screen)
	if not screen then return screen end
	local id = LuaConversationScreen(screen):getScreenID()
	if id:sub(1,7) == "supper_" then
		if meeting(p,o) and RebelDonor and RebelDonor:canWarn(p) then
			if id == "supper_warn" then return screen end
			if id == "supper_recall" and previous(p) == "supper_warn" then
				RebelDonor:warn(p)
				return screen
			end
		end
		return LuaConversationTemplate(t):getScreen("fund_pause")
	end
	if id:sub(1,5) ~= "fund_" then
		return mission_giver_conv_handler.runScreenHandlers(self,t,p,o,selected,screen)
	end
	local pause = LuaConversationTemplate(t):getScreen("fund_pause")
	if not meeting(p,o) then return pause end
	local n,from = stage(p),previous(p)
	if id == greetings[n] then return screen end
	if n == 4 then
		if id == "fund_pair" and from == "fund_crest" then return screen end
		if id == "fund_book" and from == "fund_pair" then
			advance(p,5)
			return screen
		end
	elseif n == 6 then
		if id == "fund_close" and from == "fund_result" then return screen end
		if id == "fund_tools" and from == "fund_close" then
			advance(p,7)
			return screen
		end
	end
	return pause
end

-- The proof is a dry fit. Only the player who confirms it can commit the restoration.
local window = 15278
local pages = {
	molds={"Restoration table   /   Dry fit",
		"The square lug is uppermost. Two close pins sit at the foot. The silver has a chip on its RIGHT edge.\n\nSet a mold against it face to face. Which impression meets all three marks?",
		{"Reed   /   lug up, close pins, chip on right","reed"},
		{"Shell   /   lug up, wide pins, chip on left","shell"},
		{"Wing   /   lug up, close pins, chip on left","wing"}},
	proof={"Restoration table   /   Wing mold",
		"[Both pins settle. The broken edges meet without a seam. On a scrap of foil the missing letters come up in reverse.]\n\nHESSA   Leave the scar. Just give me enough of the line to read.",
		{"Transfer the missing line onto the repair strip.","restore"},
		{"Lift the mold and check the fit again.","back"}},
	signature={"Workshop register   /   Commission 61",
		"Restored inscription   /   For the sixth house, a voice at either end.\n\nTwo silver songbirds with answering contacts. One pair of perches. One bird returned for adjustment. Credit issued for half the fee.\n\nMaker's signature   /   Osa Kord\nPatron's seal   /   Six reeds bound at the stem",
		{"Copy the signature and seal. Show Hessa.","copy"}},
	ledger={"Foundation reader   /   Parcel 408",
		"FOUNDATION COPY\nItem   /   Brass kettle, handle repaired\nRecipient   /   N. Pell\nDelivery   /   Hanna City, 8 East Quay\n\nIMPERIAL SETTLEMENT COPY\nItem   /   Brass kettle, handle repaired\nReleased to   /   N. Pell, 8 East Quay, Hanna City\nSource   /   Recipient confirmation, attached at settlement\n\nWhich entry tells the Office where to find Pell today?",
		{"The old seizure docket.","seizure"},
		{"The foundation's signed delivery receipt.","receipt"},
		{"The maker's commission.","maker"}},
	lot={"Foundation reader   /   Awaiting settlement",
		"[Every purchase has the same attachment. The last line is still blank.]\n\nTAL, BRANN   /   Porter's tool roll\nFolding rule, latch gauge, two packing needles. Cloth marked 26.\n\nClaimant's address withheld pending payment. Unsold lots return to the public sale tonight.",
		{"Take the two copies and the open lot to Mon Mothma.","report"}}
}
local function available(p,o)
	if at(p,o,"table") then
		if stage(p) == 1 then return "molds" end
		if stage(p) == 2 then return "signature" end
	elseif at(p,o,"reader") and stage(p) == 5 then
		return "ledger"
	end
end
local labels = {molds="Match the workshop molds",signature="Read the signed commission",ledger="Compare the settlement copies"}
local function display(p,o,id,hint)
	local d = pages[id]
	PlayerObject(CreatureObject(p):getPlayerObject()):closeSuiWindowType(window)
	local box = SuiListBox.new(S.screenplayName,"conserve")
	box.setTitle(d[1])
	box.setPrompt((hint and hint.."\n\n" or "")..d[2])
	for i=3,#d do box.add(d[i][1],d[i][2]) end
	box.setTargetNetworkId(oid(o))
	box.setForceCloseDistance(4)
	box.setWindowType(window)
	box.setStoredData("reader",tostring(oid(p)))
	box.setStoredData("leaf",id)
	box.setProperty("","Size","605,545")
	box.setOkButtonText(id == "molds" and "Try impression" or "Continue")
	box.setCancelButtonText("Step away")
	local pageID = box.sendTo(p)
	put(p,"conservatorPage",pageID or 0)
end
RaelConservationMenu = {}
function RaelConservationMenu:fillObjectMenuResponse(o,menu,p)
	local id = available(p,o)
	if id then LuaObjectMenuResponse(menu):addRadialMenuItem(20,3,labels[id]) end
end
function RaelConservationMenu:handleObjectMenuSelect(o,p,option)
	local id = available(p,o)
	if option ~= 20 or not id then return 0 end
	local hint
	if id == "molds" then
		local helper = post(injured(p) and "apprentice" or "hessa")
		if not helper then
			CreatureObject(p):sendSystemMessage("Wait for the conservator and her apprentice to return to the table.")
			return 0
		end
		CreatureObject(helper):doAnimation("manipulate_medium")
		hint = injured(p) and "Neli steadies the silver while Hessa checks the alignment." or "Hessa cups the silver in both hands. The worn edge faces you."
	end
	display(p,o,id,hint)
	return 0
end
function S:conserve(p,sui,event,row)
	if not p or not sui then return end
	local raw = LuaSuiBoxPage(sui):getSuiPageData()
	if not raw then return end
	local page = LuaSuiPageData(raw)
	if page:getStoredData("reader") ~= tostring(oid(p)) or page:getPageId() ~= tonumber(get(p,"conservatorPage")) then return end
	put(p,"conservatorPage","")
	row = tonumber(row)
	if tonumber(event) ~= 0 or not row or row < 0 or row > 2 or row ~= math.floor(row) then return end
	local o = getSceneObject(page:getTargetNetworkId())
	local id = page:getStoredData("leaf")
	local start = available(p,o)
	if not start or (id ~= start and not (id == "proof" and start == "molds") and not (id == "lot" and start == "ledger")) then return end
	local entry = pages[id][row+3]
	if not entry or page:getStoredData(tostring(math.floor(row))) ~= entry[2] then return end
	local action = entry[2]
	if id == "molds" then
		if action == "wing" then
			display(p,o,"proof")
		else
			display(p,o,"molds",action == "reed" and "The chips are on opposite edges when the faces meet. Mirror the mark." or "The second pin strikes solid silver. Check the spacing.")
		end
	elseif id == "proof" then
		if action == "back" then display(p,o,"molds") return end
		put(p,"perchImpression","wing")
		advance(p,2)
		display(p,o,"signature")
	elseif id == "signature" then
		put(p,"perchCommission","61")
		advance(p,3)
	elseif id == "ledger" then
		if action == "receipt" then
			display(p,o,"lot")
		else
			display(p,o,"ledger",action == "maker" and "The commission identifies the original patron. Who signed for delivery?" or "The seizure docket predates Pell's move. Which record was updated at payment?")
		end
	elseif id == "lot" then
		put(p,"brannTools","unsettled")
		advance(p,6)
	end
end