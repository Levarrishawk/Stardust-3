-- In Good Hands 24. Reuse the gallery, its returned case, and the original two speakers.
RebelCustomer = ScreenPlay:new {screenplayName="RebelCustomer"}
registerScreenPlay("RebelCustomer",false)
local S = RebelCustomer
local Journal = require("managers.quest.journal")
local quest = Journal.key("crsc_rael_customer")
local room,file,window = 37002117,"RebelAntiquities",15288
local function get(p,k) return readScreenPlayData(p,file,k) end
local function put(p,k,v) writeScreenPlayData(p,file,k,tostring(v)) end
local function stage(p) return tonumber(get(p,"customerStage")) or 0 end
local function ready(p) return RebelTerms:finished(p) end
local function oid(o) return SceneObject(o):getObjectID() end
local function tell(p,text) CreatureObject(p):sendSystemMessage(text) end
local function previous(p)
	local session = CreatureObject(p):getConversationSession()
	local last = session and LuaConversationSession(session):getLastConversationScreen()
	return last and LuaConversationScreen(last):getScreenID()
end
local function here(o)
	return o and SceneObject(o):getParentID()==room and SceneObject(o):getZoneName()=="coruscant"
end
local function near(p,o,distance)
	return here(p) and here(o) and SceneObject(p):isPlayerCreature()
		and not CreatureObject(p):isDead() and not CreatureObject(p):isIncapacitated()
		and SceneObject(p):getDistanceTo(o)<=distance and ready(p)
end
local function speaker(p,o,name)
	return near(p,o,7) and SceneObject(o):isAiAgent() and AiAgent(o):getCreatureTemplateName()==name
		and not CreatureObject(o):isDead()
end
local function item(p,field,path)
	local id = tonumber(get(p,field))
	local o = id and getSceneObject(id)
	if o and SceneObject(o):getTemplateObjectPath()==path then return o end
end
local function carried(p,o)
	local bag = CreatureObject(p):getSlottedObject("inventory")
	return bag and o and SceneObject(o):isASubChildOf(bag)
end
local function invoice(p)
	return item(p,"invoiceSerial","object/tangible/mission/crsc_rael_invoice.iff")
end
local keys = "object/tangible/loot/misc/crsc_rael_sale_keys.iff"
local function issued(p) return item(p,"saleKeysSerial",keys) end
local stops = {[0]="Returned Convoy Crate","Luthen Rael","Luthen Rael","Kleya Marki","done"}
function S:sync(p,refresh)
	if not ready(p) then return end
	local n = stage(p)
	if refresh and get(p,"customerPage")~="" then put(p,"customerPage","") end
	RebelAppraisal.record(p,quest,n,4)
	if n==4 and RebelGoing then RebelGoing:sync(p,refresh) end
	local mark = stops[n]
	if not mark or (not refresh and get(p,"customerMark")==mark) then return end
	if n==4 then Journal.clearWaypoint(p,quest)
	elseif not Journal.waypoint(p,quest,"coruscant",-2014,40,-23,"Galactic Antiquities - "..mark,"") then return end
	put(p,"customerMark",mark)
end
local function advance(p,n)
	put(p,"customerStage",n)
	S:sync(p,false)
end
function S:finished(p)
	return ready(p) and stage(p)==4 and get(p,"saleKeysIssued")=="1" and get(p,"saleRoomOutside")=="luthen"
end
function S:hasSaleKeys(p)
	return self:finished(p) and get(p,"saleKeysRetired")~="1" and carried(p,issued(p))
end

-- The slip was saved with the rubbing in 11. Keep the invoice in its owner's pack.
function S:atCase(p,o)
	return near(p,o,4) and stage(p)==0 and get(p,"emptiesStage")=="7"
		and oid(o)==readData("RebelEmpties:crate")
		and SceneObject(o):getTemplateObjectPath()=="object/tangible/item/quest/hero_of_tatooine/explosives_crate.iff"
end
local function evidence(p)
	local disk = invoice(p)
	if carried(p,disk) then return disk end
	tell(p,disk and "Bring Pevo's duplicate invoice in your inventory." or "Ask Luthen for the file copy of Pevo's invoice.")
end
local function show(p,o,disk,side)
	PlayerObject(CreatureObject(p):getPlayerObject()):closeSuiWindowType(window)
	local box = SuiListBox.new(S.screenplayName,"compare")
	box.setTitle("Galactic Antiquities   /   Case 74")
	if side=="slip" then
		box.setPrompt("PACKING SLIP   /   Massassi Temple\nTwelve cases delivered. Twelve empties returned. The quartermaster's signature still runs uphill.\n\n[Inside the fold, your rubbing of the Orison workshop stamp. On the back of the slip, in the gallery's neat hand, a note about you.]\n\nLeave this out for the customer. Put the bird beside it. Let them ask.")
		box.add("Lay the receipt for perch 61-W7 beside the slip.","lay")
	else
		box.setPrompt("PERCH 61-W7   /   Paid by L. Rael six weeks before the sale\n\nCavo offered to set the bird aside for Osa. Rael crossed that out. Notices by her water queue. Money to cover every bid she made.\n\n[The same hand on both sheets. You remember the picture from Pevo's place. Osa counting her credits. The clerk watching her face.]\n\nWhat did Rael need from the public sale?")
		box.add("A better price for the silver.","price")
		box.add("A chance for Vey to see Osa lose the bird.","osa")
		box.add("Proof that the quartermaster had sent back the cases.","freight")
	end
	box.setStoredData("reader",tostring(oid(p)))
	box.setStoredData("invoice",tostring(oid(disk)))
	box.setStoredData("side",side)
	box.setTargetNetworkId(oid(o))
	box.setForceCloseDistance(4)
	box.setWindowType(window)
	box.setProperty("","Size","620,505")
	box.setOkButtonText(side=="slip" and "Compare" or "Fold away")
	box.setCancelButtonText("Leave")
	put(p,"customerPage",box.sendTo(p) or "")
end
function S:openCase(p,o)
	if not self:atCase(p,o) then return end
	local disk = evidence(p)
	if disk then show(p,o,disk,"slip") end
end
function S:compare(p,sui,event,row)
	if not p or not sui or not SceneObject(p):isPlayerCreature() then return end
	local raw = LuaSuiBoxPage(sui):getSuiPageData()
	if not raw then return end
	local page = LuaSuiPageData(raw)
	if page:getStoredData("reader")~=tostring(oid(p)) or page:getPageId()~=tonumber(get(p,"customerPage")) then return end
	put(p,"customerPage","")
	local i = tonumber(row)
	if tonumber(event)~=0 or not i or i<0 or i>2 or i%1~=0 then return end
	local o = getSceneObject(page:getTargetNetworkId())
	if not self:atCase(p,o) then return end
	local disk = evidence(p)
	if not disk or tostring(oid(disk))~=page:getStoredData("invoice") then return end
	local side,choice = page:getStoredData("side"),page:getStoredData(tostring(math.floor(i)))
	if side=="slip" and choice=="lay" then
		show(p,o,disk,"receipt")
	elseif side=="receipt" then
		if choice~="osa" then
			tell(p,"Rael already owned the perch. Look at what he paid Cavo to do.")
			show(p,o,disk,side)
			return
		end
		put(p,"customerInvoice",oid(disk))
		advance(p,1)
		tell(p,"The instructions for you and the instructions for Cavo are in the same hand. Ask Luthen about Osa.")
	end
end

local gallery = {gallery_veteran=true,gallery_receipt=true,gallery_keepsake=true}
local function admission(p)
	return get(p,"osaVisit")=="table" and "rael_customer_table" or "rael_customer_door"
end
function S:offer(p,result)
	if not ready(p) then return end
	local n,view = stage(p),LuaConversationScreen(result)
	if n==0 then view:addOption("Where's the packing slip you saved for me?","rael_customer_slip")
	elseif n==1 then view:addOption("Cavo offered to hold the bird for Osa. You crossed it out.","rael_customer_bid")
	elseif n==2 then view:addOption("You could have asked me.","rael_customer_kind")
	elseif n==3 then view:addOption("Who has the keys to the sale room?","rael_customer_wait") end
end
function S:gallery(t,p,npc,screen,id)
	local function reject() return LuaConversationTemplate(t):getScreen("gallery_exhibits") end
	if not speaker(p,npc,"luthen_rael") then return reject() end
	local from,n = previous(p),stage(p)
	if n==0 and gallery[from] and id=="rael_customer_slip" then return screen end
	if n==1 then
		if gallery[from] and id=="rael_customer_bid" then return screen end
		if from=="rael_customer_bid" and id=="rael_customer_family" then
			local result = LuaConversationScreen(screen):cloneScreen()
			local view = LuaConversationScreen(result)
			view:removeAllOptions()
			view:addOption(get(p,"osaVisit")=="table" and "She set a place for me." or "She wouldn't let me past the door.",admission(p))
			view:addOption("Give me a minute.","gallery_goodbye")
			return result
		end
		if from=="rael_customer_family" and id==admission(p) then
			put(p,"firstCustomer","osa")
			advance(p,2)
			return screen
		end
	elseif n==2 and id=="rael_customer_kind" and (gallery[from] or from==admission(p)) then
		put(p,"raelAdmission",1)
		advance(p,3)
		return screen
	elseif n==3 and id=="rael_customer_wait" and (gallery[from] or from=="rael_customer_kind") then
		return screen
	end
	return reject()
end

-- Kleya stays available for public visitors. Her private exchange never moves the shared Rael.
local function private(p,o)
	return speaker(p,o,"crsc_rael_kleya") and oid(o)==readData("RebelAppraisal:kleya")
end
local function offer(p)
	if stage(p)==3 then return "sale_book" end
	if S:finished(p) and get(p,"saleKeysRetired")~="1" and not issued(p) then return "sale_copy" end
end
local function giveKeys(p)
	if issued(p) then return false end
	local bag = CreatureObject(p):getSlottedObject("inventory")
	if not bag or SceneObject(bag):isContainerFullRecursive() then return false end
	local o = giveItem(bag,keys,-1)
	if not o then return false end
	SceneObject(o):setCustomObjectName("Starport Sale Room Keys - Relief Auctioneer")
	put(p,"saleKeysSerial",oid(o))
	return true
end
RaelKleyaHandler = conv_handler:new {}
function RaelKleyaHandler:runScreenHandlers(t,p,o,selected,screen)
	if not screen then return screen end
	local function show(id) return LuaConversationTemplate(t):getScreen(id) end
	local id = LuaConversationScreen(screen):getScreenID()
	if id=="sums" or id=="tune" then return screen end
	if not private(p,o) then return show("hello") end
	if RebelWork then
		local ledger=RebelWork:kleya(p,o,screen)
		if ledger then return ledger end
	end
	local start = offer(p)
	if id=="hello" then
		if not start then return screen end
		local result = LuaConversationScreen(screen):cloneScreen()
		LuaConversationScreen(result):addOption(start=="sale_book" and "Cavo's giving me the rostrum." or "I lost the sale room keys.",start)
		return result
	end
	local from = previous(p)
	if start=="sale_copy" and from=="hello" and id==start then
		return giveKeys(p) and screen or show("sale_full")
	end
	if start~="sale_book" then return show("hello") end
	if from=="hello" and id==start then return screen end
	if (from==start or from=="sale_outside") and id=="sale_later" then return screen end
	if from==start and id=="sale_outside" then return screen end
	if from=="sale_outside" and id=="sale_take" then
		if not giveKeys(p) then return show("sale_full") end
		put(p,"saleKeysIssued",1)
		put(p,"saleRoomOutside","luthen")
		advance(p,4)
		return screen
	end
	return show("hello")
end
