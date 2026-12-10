-- In Good Hands 25. One public display, personal bids, evidence and inspection holds.
RebelGoing = ScreenPlay:new {screenplayName="RebelGoing"}
registerScreenPlay("RebelGoing",true)
local S = RebelGoing
local Journal = require("managers.quest.journal")
local quest = Journal.key("crsc_rael_going")
local file,prefix,zone = "RebelAntiquities","RebelGoing:","coruscant"
local function get(p,k) return readScreenPlayData(p,file,k) end
local function put(p,k,v) writeScreenPlayData(p,file,k,tostring(v)) end
local function stage(p) return tonumber(get(p,"goingStage")) or 0 end
local function ready(p) return RebelCustomer:finished(p) end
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

-- Upper West Departures, clear of the connecting passage to the boarding gates.
local hall,floor = 37000208,2.639
local desk = "object/tangible/furniture/all/frn_all_table_s01.iff"
local lamp = "object/tangible/furniture/all/frn_all_lamp_free_s03_lit.iff"
local body = "object/static/item/crsc_rael_going_body.iff"
local head = "object/static/item/crsc_rael_going_head.iff"
local posts = {
	cavo={-60.45,40.13,82}, vey={-55.24,43.18,-136},
	buyer={-59.55,43.1,137}, porter={-58.35,44.07,163},
	dealer={-56.75,44.25,-168}, witness={-61.07,42.63,112},
	rostrum={-57.5,41,0,desk,"Relief Auctioneer - Sale Rostrum",true},
	book={-57.5,40.69,0,"object/static/item/item_tool_engineering_datapad.iff","Sale Catalogue",true,.75},
	cupTable={-59.25,41.36,0,desk,"Lot 41 - Personal Effects"},
	cup={-59.25,41.36,-20,"object/static/item/crsc_rael_going_cup.iff","Lot 41 - Cup and Handle",nil,.75},
	toolTable={-55.75,41.36,0,desk,"Lot 26B - Valuation Pending"},
	tools={-55.65,41.36,0,"object/static/item/item_tool_droid_toolkit.iff","Lot 26B - Brann Tal",nil,.75},
	leftLamp={-60.36,41.52,0,lamp,"Sale Light"},
	rightLamp={-54.65,41.52,0,lamp,"Sale Light"},
	-- At -90 degrees the original +X beak points down the room, along +Y.
	left={-57.89,41.14,-90,body,"Silver Songbird - Gallery Loan",nil,.75},
	right={-57.11,41.14,-90,body,"Silver Songbird - Office Exhibit",nil,.75},
	early={-57.89,41.202,-90,head,"Gallery Loan",nil,1.038},
	late={-57.11,41.202,-90,head,"Office Exhibit",nil,1.038},
	answer={-57.5,41.14,90,"object/static/item/crsc_rael_going_answer.iff","Answering Voice",nil,.75}
}
local function post(k)
	local d,id = posts[k],readData(prefix..k)
	local o = id~=0 and getSceneObject(id)
	if not here(o,hall) then return end
	if d[4] then
		if SceneObject(o):getTemplateObjectPath()==d[4] then return o end
	elseif SceneObject(o):isAiAgent() and AiAgent(o):getCreatureTemplateName()=="crsc_rael_going_"..k
		and not CreatureObject(o):isDead() then return o end
end
local function place(k)
	local o,d = post(k),posts[k]
	if o then return o end
	local h = floor+(d[7] or 0)
	if d[4] then
		o = spawnSceneObject(zone,d[4],d[1],h,d[2],hall,math.rad(d[3]))
	else
		o = spawnMobile(zone,"crsc_rael_going_"..k,0,d[1],h,d[2],d[3],hall)
	end
	if not here(o,hall) then
		if o then SceneObject(o):destroyObjectFromWorld() end
		printLuaError("RebelGoing: missing "..k)
		return
	end
	if d[4] then
		SceneObject(o):setCustomObjectName(d[5])
		if d[6] then SceneObject(o):setObjectMenuComponent("RaelGoingMenu") end
	else AiAgent(o):addObjectFlag(AI_STATIONARY) end
	writeData(prefix..k,oid(o))
	return o
end
function S:staff(_,run)
	if tonumber(run)~=readData(prefix.."run") or not isZoneEnabled(zone) then return end
	local cell = getSceneObject(hall)
	if here(cell,37000196) and SceneObject(cell):isCellObject() then
		for k in pairs(posts) do if k~="answer" then place(k) end end
	end
	createEvent(60000,self.screenplayName,"staff",nil,run)
end

local function reset()
	for _,k in ipairs({"early","late"}) do
		local o = post(k)
		if o then SceneObject(o):updateDirection(math.rad(-90)) end
	end
	local o = post("answer")
	if o then SceneObject(o):destroyObjectFromWorld() end
	deleteData(prefix.."answer")
	deleteData(prefix.."busyUntil")
end
function S:start()
	if not isZoneEnabled(zone) then return end
	local run = readData(prefix.."run")+1
	writeData(prefix.."run",run)
	writeData(prefix.."show",readData(prefix.."show")+1)
	reset()
	self:staff(nil,tostring(run))
end
local function near(p,o,k)
	return o and here(p,hall) and valid(p) and readData(prefix..k)==oid(o) and post(k)
		and SceneObject(p):getDistanceTo(o)<=4
end
local function atBook(p,o)
	return (near(p,o,"book") or near(p,o,"rostrum")) and stage(p)>=1 and stage(p)<=7
end
local function behind(p)
	local s = SceneObject(p)
	return math.abs(s:getPositionX()+57.5)<=1.2 and s:getPositionY()>=38.5 and s:getPositionY()<=40.35
end
local function mate(p)
	local serial = tonumber(get(p,"mateSerial"))
	local o = serial and getSceneObject(serial)
	local bag = CreatureObject(p):getSlottedObject("inventory")
	if o and bag and get(p,"mateCustody")=="player" and SceneObject(o):isASubChildOf(bag)
		and SceneObject(o):getTemplateObjectPath()=="object/tangible/loot/misc/crsc_rael_mate.iff" then return o end
end
local function missing(p)
	if not RebelCustomer:hasSaleKeys(p) then return "keys" end
	if not mate(p) then return "mate" end
end
local function authorized(p,o)
	if not atBook(p,o) then return false end
	if not behind(p) then tell(p,"Stand behind the catalogue, between the table and the back wall. Face the bidders.") return false end
	local need = missing(p)
	if need then
		tell(p,need=="keys" and "Bring the sale room keys. Kleya can replace lost keys at the gallery."
			or "Bring Osa's answering bird. Rael can replace it at the gallery if lost.")
		return false
	end
	return true
end

local labels = {[0]="Cavo Brin","Open the sale catalogue","Call the green cup","Call Brann's tools",
	"Call the silver songbird","Request a demonstration","Compare the two movements","Enter the dispute","done"}
local function clearCue(p)
	put(p,"goingCue","")
	put(p,"goingReady","")
end
function S:sync(p,refresh)
	if not ready(p) then return end
	local n = stage(p)
	if refresh then
		if get(p,"goingPage")~="" then put(p,"goingPage","") end
		if get(p,"goingCue")~="" then clearCue(p) end
	end
	RebelAppraisal.record(p,quest,n,8)
	if n==8 and RebelLastBid then RebelLastBid:sync(p,refresh) end
	local mark = labels[n]
	if not mark or (not refresh and get(p,"goingMark")==mark) then return end
	if n==8 then Journal.clearWaypoint(p,quest)
	elseif not Journal.waypoint(p,quest,zone,-119,40,3216,"West Departures - "..mark,"Through the ticket lounge on the west side of the main foyer.") then return end
	put(p,"goingMark",mark)
end
local function advance(p,n)
	put(p,"goingStage",n)
	S:sync(p,false)
end
function S:finished(p)
	return ready(p) and stage(p)==8 and get(p,"orisonHold")=="inspection" and get(p,"saleBook")=="open"
end
local function greeting(p,o)
	if RebelLastBid and p and o and stage(p)==8 then
		if near(p,o,"vey") then return RebelLastBid:greeting(p,"vey") or "waiting" end
		if near(p,o,"cavo") then return RebelLastBid:greeting(p,"cavo") end
		if RebelLastBid:atClaim(p,o) then return RebelLastBid:greeting(p,"eri") end
	end
	if near(p,o,"vey") then return stage(p)==8 and "waiting" or "watch" end
	if not near(p,o,"cavo") then return "public" end
	local n = stage(p)
	if n==8 then return "hold" end
	return missing(p) or (n==0 and "relief" or n==6 and "again" or "calling")
end
RaelGoingHandler = conv_handler:new {}
function RaelGoingHandler:getInitialScreen(p,o,t)
	return LuaConversationTemplate(t):getScreen(greeting(p,o))
end
local chain = {relief="book",book="rule",rule="take"}
function RaelGoingHandler:runScreenHandlers(t,p,o,selected,screen)
	if not screen then return screen end
	local first = greeting(p,o)
	local id = LuaConversationScreen(screen):getScreenID()
	if id==first then return screen end
	if RebelLastBid and first:sub(1,4)=="bid_" and id:sub(1,4)=="bid_" then
		return RebelLastBid:handle(t,p,first,previous(p),screen,id)
	end
	if first=="relief" and (id=="later" or chain[previous(p)]==id) then
		if id=="take" then
			put(p,"saleCaller","relief")
			advance(p,1)
		end
		return screen
	end
	return LuaConversationTemplate(t):getScreen(first)
end

-- One short mechanical performance at a time. No player owns the desk or blocks the sale.
local function live(token)
	return readData(prefix.."busyUntil")~=0 and tonumber(token)==readData(prefix.."show")
end
local function turn(k,angle)
	local o = post(k)
	if o then SceneObject(o):updateDirection(math.rad(angle)) end
end
function S:early(_,token)
	if live(token) then turn("early",0) end
end
function S:late(_,token)
	if live(token) then turn("late",-180) end
end
function S:rest(_,token)
	if live(token) then reset() end
end
local function showBirds(p)
	local now = getTimestampMilli()
	if readData(prefix.."busyUntil")>now then
		tell(p,"Cavo is winding the birds. Use the catalogue again in a few seconds.")
		return
	end
	for _,k in ipairs({"left","right","early","late","answer"}) do
		if not place(k) then
			reset()
			tell(p,"Cavo is resetting the perches. Try the catalogue again.")
			return
		end
	end
	local token = readData(prefix.."show")+1
	writeData(prefix.."show",token)
	writeData(prefix.."busyUntil",now+5200)
	turn("early",-90)
	turn("late",-90)
	-- The mate enters at 1.91 s. Vey's escapement clicks on beat six at 2.66 s.
	put(p,"goingCue",token)
	put(p,"goingReady",now+2900)
	CreatureObject(p):playMusicMessage("sound/crsc_rael_going.snd")
	createEvent(1910,S.screenplayName,"early",nil,tostring(token))
	createEvent(2660,S.screenplayName,"late",nil,tostring(token))
	createEvent(5200,S.screenplayName,"rest",nil,tostring(token))
	tell(p,"Watch the heads from behind the book. After the click, use the catalogue again to read the clerk's notes and call the result.")
end

local grounds = {
	silver={"The weight is wrong. Weigh them with both movements running.","weight",
		"VEY   Both weigh the same. Very well. Wind them and watch what each weight drives."},
	collector={"Whose hand made the second one? Show us the pedigree.","pedigree",
		"VEY   My clerk can vouch for the chain of custody. If you insist on the maker's hand, put them side by side."},
	musician={"One voice is missing. Let us hear the pair.","duet",
		"VEY   A concert at a property sale. [He pulls up a chair.] I remember how the last one ended."}
}
local pages = {
	[1]={"The relief auctioneer",
		"[The short key fits. Cavo passes you the ledger. The previous caller has written a single line across the cover.]\n\nAn objection to identity, entered before the catalogue closes, requires personal inspection aboard the carrier. All consignments on that sailing remain at berth.",
		{"Open the catalogue. Call for bidders.","open"}},
	[2]={"Lot 41   /   Household effects",
		"[A child has tried to fit the broken handle back on a green cup. A clerk covers the name of the only bidder with a finger.]\n\nCLERK   Just read out the service. Nobody's going to count the pieces.",
		{"A complete tea service. Who'll start me at ten?","service"},
		{"One green cup. Handle present, detached. Do I have a bid?","cup"},
		{"Withdraw the cup as worthless.","withdraw"},
		hint="CAVO   You'll want the two pieces together. Someone's offered to mend it."},
	[3]={"Lot 26B   /   Brann Tal",
		"CAVO   One standing bid on the cup. Keep it open.\n\n[A clerk tips a roll of tools onto the cloth. You remember Brann starting his inventory twice. Tessa's objection is still clipped to the roll.]",
		{"One case of tools. Except the little file. Valuation still disputed.","tools"},
		{"A complete set of tools, clear for immediate release.","release"},
		{"One porter's coat, brass tag attached.","coat"},
		hint="BRANN, ON THE RECORDING   The little file belongs to my sister. She'll want it back."},
	[4]={"Final lot   /   The Kord consignment",
		"CAVO   Objection carried forward.\n\n[Vey's clerk sets a silver bird on the right. On the left is the one Pevo bought for the gallery. The entry in the catalogue reads 'One Alderaanian songbird, authorized example'.]",
		{"Two identical birds by the same maker. Going once.","pair"},
		{"One silver bird. I certify the Office exhibit as the original.","certify"},
		{"One songbird attributed to Osa Kord. Who will warrant the attribution?","bird"},
		hint="CAVO   You've got one entry and two examples. Make the man who brought it put his name to it."},
	[7]={"Going once   /   Last objection",
		"VEY   A little adjustment to the price, perhaps?\n\n[Cavo's thumb is the only thing keeping the book open. The purser has already signed off on both passenger decks. The tools and the Office exhibit are on the same sailing.]",
		{"Accept the allowance and close the catalogue.","allowance"},
		{"Dispute identity. Require personal inspection aboard the Orison.","inspect"},
		{"Refer the price of the tools to a valuer ashore.","ashore"},
		hint="CAVO   A price can be settled here. Tell the purser what has to be seen in person."}
}
local function pageFor(p)
	local n = stage(p)
	if n==5 then
		local g = grounds[get(p,"appraisal")]
		if not g then return end
		return {"An expert opinion",
			"VEY   I will. [The superintendent signs beside the entry.] I believe Rael once asked for your professional opinion on this very piece. On what grounds do you require a demonstration?",
			{"The reserve seems too high. Reduce it.","price"}, {g[1],g[2]},
			{"Rael paid for the perch. Ask him to decide.","dealer"},
			hint="CAVO   You held it in your hands before any of us knew your name. What did you look for?"}
	end
	if n==6 then
		local when = tonumber(get(p,"goingReady"))
		if not when or get(p,"goingCue")=="" or getTimestampMilli()>when+45000 then
			return {"The listening test",grounds[get(p,"appraisal")][3].."\n\n[Set Osa's answering bird between the two exhibits. Cavo puts his hand over the catalogue so it cannot close.]\n\nWatch from behind the rostrum. The clerk will write down each movement.",
				{"Wind the three birds.","wind"}}
		end
		if getTimestampMilli()<when then return end
		return {"Clerk's notes   /   Enter the result",
			"FIFTH NOTE   The middle bird answers early. The gallery bird on the left turns to it at once.\n\nSIXTH BEAT   A click. The Office bird on the right turns across the silence.\n\nVEY   Well, auctioneer? Which of them heard it?",
			{"The Office bird. It waited for the answer to finish.","wrong"},
			{"The gallery bird heard its mate. The Office bird counted beats.","heard"},
			{"Ask Cavo to wind them again.","again"}}
	end
	return pages[n]
end
local window = 15289
local function display(p,o,hint)
	local d = pageFor(p)
	if not d then
		tell(p,"Let the movement finish, then use the catalogue again.")
		return
	end
	PlayerObject(CreatureObject(p):getPlayerObject()):closeSuiWindowType(window)
	local box = SuiListBox.new(S.screenplayName,"call")
	box.setTitle(d[1])
	box.setPrompt((hint and hint.."\n\n" or "")..d[2])
	for i=3,#d do box.add(d[i][1],d[i][2]) end
	box.setTargetNetworkId(oid(o))
	box.setForceCloseDistance(4)
	box.setStoredData("reader",tostring(oid(p)))
	box.setStoredData("entry",tostring(stage(p)))
	box.setStoredData("cue","show"..get(p,"goingCue"))
	box.setStoredData("keys",get(p,"saleKeysSerial"))
	box.setStoredData("bird",get(p,"mateSerial"))
	box.setWindowType(window)
	box.setProperty("","Size","660,525")
	box.setOkButtonText("Proceed")
	box.setCancelButtonText("Step back")
	put(p,"goingPage",box.sendTo(p) or "")
end
RaelGoingMenu = {}
function RaelGoingMenu:fillObjectMenuResponse(o,menu,p)
	if atBook(p,o) then LuaObjectMenuResponse(menu):addRadialMenuItem(20,3,"Use sale catalogue") end
end
function RaelGoingMenu:handleObjectMenuSelect(o,p,option)
	if option==20 and authorized(p,o) then display(p,o) end
	return 0
end
local actions = {"open","cup","tools","bird",[7]="inspect"}
function S:call(p,sui,event,row)
	if not p or not sui or not SceneObject(p):isPlayerCreature() then return end
	local raw = LuaSuiBoxPage(sui):getSuiPageData()
	if not raw then return end
	local page = LuaSuiPageData(raw)
	if page:getStoredData("reader")~=tostring(oid(p)) or page:getPageId()~=tonumber(get(p,"goingPage")) then return end
	put(p,"goingPage","")
	local n,i = stage(p),tonumber(row)
	if tonumber(event)~=0 or not i or i<0 or i>2 or i%1~=0 or page:getStoredData("entry")~=tostring(n) then return end
	local o = getSceneObject(page:getTargetNetworkId())
	if not authorized(p,o) or page:getStoredData("keys")~=get(p,"saleKeysSerial")
		or page:getStoredData("bird")~=get(p,"mateSerial") then return end
	local d = pageFor(p)
	local choice = page:getStoredData(tostring(math.floor(i)))
	if n==6 and choice~="wind" and d and d[3][2]=="wind" then
		clearCue(p)
		return display(p,o,"CAVO   Missed the turn? Fresh demonstration, by request of the caller.")
	end
	if not d or not d[i+3] or d[i+3][2]~=choice or page:getStoredData("cue")~="show"..get(p,"goingCue") then return end
	if n==6 then
		if choice=="wind" then return showBirds(p) end
		clearCue(p)
		if choice~="heard" then
			return display(p,o,"CAVO   Once more for the people at the back. Watch which head moves before the click.")
		end
		put(p,"saleFinding","office_copy")
	elseif n==5 then
		if choice~=grounds[get(p,"appraisal")][2] then return display(p,o,d.hint) end
		put(p,"saleGrounds",choice)
	elseif choice~=actions[n] then
		return display(p,o,d.hint)
	elseif n==1 then
		put(p,"saleBook","open")
	elseif n<5 then
		put(p,"saleLot"..(n-1),choice)
	else
		put(p,"saleDispute","identity")
		put(p,"orisonHold","inspection")
		put(p,"inspectionManifest","26B:both")
		advance(p,8)
		tell(p,"PURSER   Orison held for personal inspection. Lot 26B, upper deck and lower deck remain at berth. [Vey lays his bidding card face down. The book stays open.]")
		return
	end
	advance(p,n+1)
	display(p,o)
end
