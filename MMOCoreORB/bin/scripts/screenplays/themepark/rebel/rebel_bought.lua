-- In Good Hands 21. Reuse the Dewback Inn's RebelSale actors. All accounts are personal.
RebelBought = ScreenPlay:new {screenplayName="RebelBought"}
registerScreenPlay("RebelBought",false)
local S = RebelBought
local Journal = require("managers.quest.journal")
local quest = Journal.key("crsc_rael_bought")
local file = "RebelAntiquities"
local function get(p,k) return readScreenPlayData(p,file,k) end
local function put(p,k,v) writeScreenPlayData(p,file,k,tostring(v)) end
local function stage(p) return tonumber(get(p,"boughtStage")) or 0 end
local function ready(p)
	return RebelCharacter:finished(p) and get(p,"saleStage")=="10" and get(p,"silverPerch")=="returned"
		and get(p,"perchCommission")=="61" and get(p,"veyCopy")=="custody"
end
local function oid(o) return SceneObject(o):getObjectID() end
local function tell(p,s) CreatureObject(p):sendSystemMessage(s) end
local function previous(p)
	local s = CreatureObject(p):getConversationSession()
	local last = s and LuaConversationSession(s):getLastConversationScreen()
	return last and LuaConversationScreen(last):getScreenID()
end
local function atInn(o)
	return o and SceneObject(o):getZoneName()=="coruscant" and SceneObject(o):getParentID()==37002622
end
local function near(p,o,k)
	return atInn(p) and atInn(o) and SceneObject(p):isPlayerCreature() and SceneObject(o):isAiAgent()
		and oid(o)==readData("RebelSale:"..k) and AiAgent(o):getCreatureTemplateName()=="crsc_rael_"..k
		and not CreatureObject(o):isDead() and not CreatureObject(p):isDead() and not CreatureObject(p):isIncapacitated()
		and SceneObject(p):getDistanceTo(o)<=4 and ready(p)
end

local diskPath = "object/tangible/mission/crsc_rael_invoice.iff"
local function issued(p)
	local id = tonumber(get(p,"invoiceSerial"))
	local disk = id and getSceneObject(id)
	if disk and SceneObject(disk):getTemplateObjectPath()==diskPath then return disk end
end
local function issue(p)
	if issued(p) then return true end
	local bag = CreatureObject(p):getSlottedObject("inventory")
	if not bag or SceneObject(bag):isContainerFullRecursive() then return false end
	local disk = giveItem(bag,diskPath,-1)
	if not disk then return false end
	put(p,"invoiceSerial",oid(disk))
	SceneObject(disk):setCustomObjectName("Pevo Linn - Silver Perch 61-W7 (Duplicate Invoice)")
	SceneObject(disk):setObjectMenuComponent("RaelInvoiceMenu")
	return true
end
local stops = {[0]="Dewback Inn - Pevo Linn","Tavi - lodging","Tavi - public notices","Tavi - auction accounts",
	"Tavi - the silver perch","Pevo - the earlier purchase","Tavi - duplicate invoice","done"}
function S:sync(p,refresh)
	if not ready(p) then return end
	local n = stage(p)
	local mark = stops[n]
	if not mark then return end
	if refresh then
		if get(p,"boughtPage")~="" then put(p,"boughtPage","") end
		if n==7 then
			local disk = issued(p)
			if disk and SceneObject(disk):isASubChildOf(p) then SceneObject(disk):setObjectMenuComponent("RaelInvoiceMenu") end
		end
	end
	RebelAppraisal.record(p,quest,n,7)
	if n==7 and RebelHouse then RebelHouse:sync(p,refresh) end
	if not refresh and get(p,"boughtMark")==mark then return end
	if n==7 then Journal.clearWaypoint(p,quest)
	elseif not Journal.waypoint(p,quest,"coruscant",-1954,40,-169,mark,"") then return end
	put(p,"boughtMark",mark)
end
local function advance(p,n)
	put(p,"boughtStage",n)
	S:sync(p,false)
end
function S:finished(p)
	return ready(p) and stage(p)==7 and get(p,"perchInvoice")=="61-W7" and get(p,"invoiceIssued")=="1"
end
local function remaining(p)
	return (tonumber(get(p,"boughtUntil")) or 0)-getTimestampMilli()
end
function S:greeting(p,k)
	if (k~="pevo" and k~="tavi") or not ready(p) then return end
	local n = stage(p)
	if k=="pevo" then
		if n==0 then return get(p,"paddle")=="paid" and "bought_paid" or "bought_earned" end
		if n==5 then return "bought_found" end
		if n==6 then return "bought_copy" end
		return n==7 and "bought_after" or "bought_pevo"
	end
	if n==0 then return "bought_wait" end
	if n>=1 and n<=3 then
		if get(p,"boughtUntil")=="" then return "bought_accounts" end
		return remaining(p)>0 and "bought_running" or "bought_resume"
	end
	return ({[4]="bought_perch",[5]="bought_copy_hint",[6]="bought_ready",[7]="bought_after"})[n]
end

-- Release to public sale (workshop day 19) precedes the auction itself.
local pages = {
	{"Dewback Inn   /   Lodging",
		"The desk wants 90 credits for three nights. Pevo paid 30 on arrival. The packing crew has a separate bill for 30. Which voucher clears the balance on his room?",
		{"30   /   Wrapping and cord","packing"},{"60   /   Guest balance, Linn","room"},{"90   /   Three nights, gross","gross"},
		answer="room",hint="The desk has his first night already. The crew collected its own bill."},
	{"Level 1312   /   Public notices",
		"The printer charged 24 credits for each of two runs. One had the wrong address and was reprinted at no charge. The premium for first position was 12. Which payment settles the printer's account?",
		{"60   /   Two runs and first position","notice"},{"84   /   Three runs and first position","extra"},{"48   /   Two standard runs","standard"},
		answer="notice",hint="Two paid runs. Add the premium once. The printer paid for the mistake."},
	{"Cavo Brin   /   Settlement",
		"Paddle 17 drew 300 credits on the day of the bird sale. Pevo paid the auctioneer 212 and returned the balance. His commission went through a separate account. Which voucher closes the advance?",
		{"212   /   Hammer receipt","hammer"},{"250   /   Later offer for paddle 17","paddle"},{"88   /   Unspent advance returned","balance"},
		answer="balance",hint="Start with the advance and subtract the hammer price. Your own visit came later."},
	{"The daybook   /   Silver perch",
		"Commission 61. Inside the joint you find a wing and the mark 61-W7. The sale closed on day 54. Vey's workshop took the original on day 11 and accepted the copy on day 14. Which entry belongs to the perch in your hand?",
		{"Day 14   /   61-W7-R   /   Duplicate accepted","duplicate"},{"Day 12   /   61-W7   /   Valuation and purchase","original"},{"Day 54   /   61-W1   /   Spare fittings","companion"},
		answer="original",hint="Check the last mark. The duplicate has an extra letter."}
}
local window = 15284
local function display(p,o,hint)
	local n = stage(p)
	local d = pages[n]
	local left = remaining(p)
	if not d then return end
	if n<4 and left<=0 then
		return tell(p,"The creditors are here. Talk to Tavi for another pass. She saved every settled account.")
	end
	PlayerObject(CreatureObject(p):getPlayerObject()):closeSuiWindowType(window)
	local box = SuiListBox.new(S.screenplayName,"settle")
	local clock = n<4 and ("   /   "..math.ceil(left/1000).."s left when opened") or ""
	box.setTitle(d[1]..clock)
	box.setPrompt((hint and hint.."\n\n" or "")..d[2])
	for i=3,5 do box.add(d[i][1],d[i][2]) end
	box.setStoredData("reader",tostring(oid(p)))
	box.setStoredData("entry",tostring(n))
	box.setTargetNetworkId(oid(o))
	box.setForceCloseDistance(4)
	box.setProperty("","Size","650,540")
	box.setWindowType(window)
	box.setOkButtonText(n==4 and "Match" or "Settle")
	box.setCancelButtonText("Step away")
	local id = box.sendTo(p)
	put(p,"boughtPage",id or "")
	if not id then tell(p,"Tavi still has the ledger. Ask her to open it again.") end
end
function S:settle(p,sui,event,row)
	if not p or not sui or not SceneObject(p):isPlayerCreature() then return end
	local raw = LuaSuiBoxPage(sui):getSuiPageData()
	if not raw then return end
	local page = LuaSuiPageData(raw)
	if page:getStoredData("reader")~=tostring(oid(p)) or page:getPageId()~=tonumber(get(p,"boughtPage")) then return end
	put(p,"boughtPage","")
	local o = getSceneObject(page:getTargetNetworkId())
	local n = stage(p)
	row = tonumber(row)
	if tonumber(event)~=0 or not row or row~=math.floor(row) or row<0 or row>2
		or not pages[n] or page:getStoredData("entry")~=tostring(n) or not near(p,o,"tavi") then return end
	local d = pages[n]
	local choice = d[row+3][2]
	if page:getStoredData(tostring(math.floor(row)))~=choice then return end
	if n<4 and remaining(p)<=0 then
		return tell(p,"The creditors have reached the lounge. Tavi kept the paid vouchers. Speak to her to try again.")
	end
	if choice~=d.answer then return display(p,o,d.hint) end
	if n<4 then
		put(p,"boughtVoucher"..n,choice)
		advance(p,n+1)
		if n<3 then return display(p,o,"Tavi stamps the voucher and turns the page.") end
		tell(p,"Tavi slips the three stamped vouchers across the counter just in time. Speak to her about the perch.")
	else
		put(p,"perchSerial","61-W7")
		put(p,"perchLeadDays",42)
		advance(p,5)
		tell(p,"Day 12. Six weeks before the hammer fell. The buyer was Luthen Rael. Show Pevo the entry.")
	end
end

local intro = {bought_paid="bought_out",bought_earned="bought_out",bought_out="bought_help"}
local testimony = {bought_found="bought_fee",bought_fee="bought_notice",bought_notice="bought_limit",bought_limit="bought_copy"}
function S:reply(t,p,o,k,screen,id)
	local function show(s) return LuaConversationTemplate(t):getScreen(s) end
	if (k~="pevo" and k~="tavi") or not near(p,o,k) then return show("public") end
	local first,from,n = self:greeting(p,k),previous(p),stage(p)
	if first==id or id=="bought_pause" then return screen end
	if k=="pevo" then
		if n==0 and intro[from]==id and (from==first or from=="bought_out") then
			if id=="bought_help" then advance(p,1) end
			return screen
		elseif n==5 and testimony[from]==id and get(p,"perchSerial")=="61-W7" then
			if id=="bought_copy" then
				put(p,"saleUnderwriter","rael")
				advance(p,6)
			end
			return screen
		end
	elseif n>=1 and n<=3 then
		if id=="bought_terms" and from=="bought_accounts" and first==from then return screen end
		if id=="bought_open" and (from=="bought_terms" or from=="bought_running" or from=="bought_resume") then
			-- Reopening a book cannot restart a running deadline.
			if remaining(p)<=0 then put(p,"boughtUntil",getTimestampMilli()+180000) end
			display(p,o)
			return screen
		end
	elseif n==4 and from=="bought_perch" and id=="bought_compare" then
		display(p,o)
		return screen
	elseif n==6 and from=="bought_ready" and id=="bought_take" and get(p,"saleUnderwriter")=="rael" then
		if not issue(p) then return show("bought_full") end
		put(p,"perchInvoice",get(p,"perchSerial"))
		put(p,"invoiceIssued",1)
		advance(p,7)
		tell(p,"Use Read invoice on Pevo's disk to see the instructions folded under the receipt.")
		return screen
	end
	return show("public")
end

local function missing(p)
	return S:finished(p) and get(p,"invoiceRetired")~="1" and not issued(p)
end
function S:offer(p,result)
	if missing(p) then LuaConversationScreen(result):addOption("I need the file copy of Pevo Linn's invoice.","rael_invoice_copy") end
end
function S:replaceInvoice(p,npc)
	local from = previous(p)
	if (from~="gallery_veteran" and from~="gallery_receipt" and from~="gallery_keepsake")
		or not npc or not SceneObject(npc):isAiAgent() or AiAgent(npc):getCreatureTemplateName()~="luthen_rael"
		or CreatureObject(npc):isDead() or not missing(p) then return "gallery_veteran" end
	return issue(p) and "rael_invoice_copy" or "rael_invoice_full"
end

-- The duplicate can be read again, even if the owner has left the inn.
local function owns(p,o)
	if not p or not o or not SceneObject(p):isPlayerCreature() or not S:finished(p) then return false end
	local disk = issued(p)
	return disk and oid(o)==oid(disk) and SceneObject(o):isASubChildOf(p)
end
RaelInvoiceMenu = {}
function RaelInvoiceMenu:fillObjectMenuResponse(o,menu,p)
	if owns(p,o) then LuaObjectMenuResponse(menu):addRadialMenuItem(121,3,"Read invoice") end
end
function RaelInvoiceMenu:handleObjectMenuSelect(o,p,opt)
	if opt~=121 or not owns(p,o) then return 0 end
	local box = SuiMessageBox.new(S.screenplayName,"dismiss")
	box.setTitle("P. Linn   /   Duplicate invoice   /   61-W7")
	box.setPrompt("DAY 12    VALUATION\nOriginal songbird delivered by Cavo Brin for examination. Silver perch 61-W7 sold separately to Luthen Rael. Paid in full that afternoon.\n\nDAY 54    PUBLIC SALE\nBird bought by paddle 17 for 212 credits. Balance of advance returned.\n\n[Folded under the receipt, in Rael's hand]\n\nCavo,\nStrike the fee for holding the lot for Osa Kord. Give it first position. Put the second run by the taps in Company Rows. If she goes over the advance, draw the difference on my account.\n\nL. Rael")
	box.setOkButtonText("Fold away")
	box.hideCancelButton()
	box.setWindowType(15285)
	box.setProperty("","Size","610,560")
	box.sendTo(p)
	return 0
end
function S:dismiss() end