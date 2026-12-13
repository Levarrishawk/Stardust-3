-- In Good Hands 30. All choices, props in use and receipts belong to the reader.
RebelEpilogue=ScreenPlay:new {screenplayName="RebelEpilogue"}
registerScreenPlay("RebelEpilogue",true)
local S,sp=RebelEpilogue,"RebelEpilogue"
local Journal=require("managers.quest.journal")
local quest=Journal.key("crsc_rael_epilogue")
local file,window="RebelAntiquities",15293
local function get(p,k) return readScreenPlayData(p,file,k) end
local function put(p,k,v) writeScreenPlayData(p,file,k,tostring(v)) end
local function num(p,k) return tonumber(get(p,k)) or 0 end
local function stage(p) return num(p,"epilogueStage") end
local function id(o) return SceneObject(o):getObjectID() end
local function parent(o) return SceneObject(o):getParentID() end
local function tell(p,s) CreatureObject(p):sendSystemMessage(s) end
local function play(p,s) CreatureObject(p):playMusicMessage("sound/crsc_rael_"..s..".snd") end
local function now() return math.floor(getTimestampMilli()/1000) end
local function ready(p) return p and SceneObject(p):isPlayerCreature() and RebelReturns:finished(p) end
local function fit(p)
	local g=CreatureObject(p):getPlayerObject()
	return g and PlayerObject(g):isOnline() and not CreatureObject(p):isDead() and not CreatureObject(p):isIncapacitated()
end
local keys={"bell","tray","cup","wind","key"}
local shop,work=37002117,37002119
local props={
	bell={work,.22,1.934,-17.99,"Gallery - Counter Bell","Review the packet"},
	tray={shop,-2.35,2.054,-8.27,"Miscellaneous","Search the tray"},
	cup={shop,-1.39,2.054,-8.24,"Venn's Green Cup","Examine the break"},
	wind={shop,-2.84,2.024,4.995,"The Two Perches","Set the birds on their perches"},
	key={shop,1.79,2.054,-8.29,"Kleya's Gallery Key","Settle the gallery account"}
}
local function path(k) return "object/tangible/loot/misc/crsc_rael_gallery_"..k..".iff" end
local function here(o,c)
	return o and parent(o)==c and SceneObject(o):getZoneName()=="coruscant"
end
local function valid(o,k)
	return props[k] and here(o,props[k][1]) and SceneObject(o):getTemplateObjectPath()==path(k)
		and id(o)==readData(sp..":"..k)
end
function S:staff(_,run)
	if tonumber(run)~=readData(sp..":run") or not isZoneEnabled("coruscant") then return end
	for _,k in ipairs(keys) do
		local d=props[k]
		local cell=getSceneObject(d[1])
		local previous=getSceneObject(readData(sp..":"..k))
		if cell and parent(cell)==37002116 and not valid(previous,k) then
			local o=spawnSceneObject("coruscant",path(k),d[2],d[3],d[4],d[1],0)
			if o then
				SceneObject(o):setCustomObjectName(d[5])
				SceneObject(o):setObjectMenuComponent("RaelEpilogueMenu")
				writeData(sp..":"..k,id(o))
				-- A live screenplay reload can leave the old display piece over the new target.
				local oldPath="object/static/item/crsc_rael_"..(k=="cup" and "going_cup" or k)..".iff"
				if here(previous,d[1]) and SceneObject(previous):getTemplateObjectPath()==oldPath then
					SceneObject(previous):destroyObjectFromWorld()
				end
			else printLuaError(sp..": missing "..k) end
		end
	end
	createEvent(60000,sp,"staff",nil,run)
end
function S:start()
	local run=readData(sp..":run")+1
	writeData(sp..":run",run)
	self:staff(nil,tostring(run))
end
local marks={[0]="Workroom bell","Workroom bell","Clerk's receipt","Miscellaneous tray","Green cup","Silver birds","Kleya's key","done"}
function S:sync(p,refresh)
	if not ready(p) then return end
	local n=stage(p)
	if refresh then put(p,"finalPage","") end
	RebelAppraisal.record(p,quest,n,7)
	if refresh or get(p,"finalMark")~=marks[n] then
		if n==7 then Journal.clearWaypoint(p,quest)
		elseif not Journal.waypoint(p,quest,"coruscant",-2014,40,-23,"Galactic Antiquities - "..marks[n],"The rear passage is on the right, past the sales counter.") then return end
		put(p,"finalMark",marks[n])
	end
end
local function advance(p,n)
	put(p,"epilogueStage",n)
	S:sync(p,false)
end
function S:finished(p)
	return ready(p) and stage(p)==7 and get(p,"galleryKey")~="" and get(p,"shoreDecision")~=""
end
local function witnessed(p) return get(p,"shoreDecision")=="witness" end
local function homes(p)
	return get(p,"householdChoice")=="names" and "Vey sent the names ashore. Two families have to move again, whichever packet goes out."
		or "The copy ashore has only numbers. Both families can stay in their homes."
end
local function receipt(p)
	local result=witnessed(p) and
		"ALDERA RELIEF OFFICE    /    Order granted\nThe next two transfers are suspended. Preserve both passenger rolls.\n\nHESSA   I have the first names already. My desk is covered in them.\n\nTessa has a new name and one afternoon with Osa. Her place at the table will stay set."
		or "GALLERY    /    Witness line left blank\nKleya lifts a narrow strip from each sheet. The addresses curl up in the heat. The two transports leave on time.\n\nERI   I brought you the unclaimed tickets. Start with the oldest one, will you?\n\nTessa can go home when the inquiry closes."
	local cavo=get(p,"cavoDecision")=="passage" and "Inside is a used passenger stub. Cavo has underlined his own name twice."
		or "Inside is Cavo's list from the next sale. For once he has written the passengers' names before the prices."
	return result.."\n\n"..homes(p).."\n\nA second envelope bears no return address. "..cavo
end
local form="object/tangible/mission/crsc_rael_deposition.iff"
local function original(p)
	local o=getSceneObject(num(p,"depositionSerial"))
	local bag=CreatureObject(p):getSlottedObject("inventory")
	if not bag then return end
	if o then
		if SceneObject(o):getTemplateObjectPath()==form and SceneObject(o):isASubChildOf(bag) then return o end
		tell(p,"Bring Tessa's signed original back from storage. The gallery cannot issue a second copy.")
		return
	end
	if SceneObject(bag):isContainerFullRecursive() then
		tell(p,"Free one slot for Tessa's recovered original, then use the bell again.") return
	end
	o=giveItem(bag,form,-1)
	if not o then tell(p,"The clerk is still tracing the packet. Try the bell again.") return end
	put(p,"depositionSerial",id(o))
	SceneObject(o):setCustomObjectName("Tessa Kord - Signed Deposition (Witness Line Blank)")
	tell(p,"Kleya found your missing original in the lighter's document pouch.")
	return o
end

-- The family keeps the originals. Each replica has its own persistent receipt.
local skill="social_rael_good_character"
local gifts={"first","answer"}
local function replica(k) return "object/tangible/loot/misc/crsc_rael_silver_"..k..".iff" end
local function gift(p,k)
	local o=getSceneObject(num(p,"silver_"..k))
	if o and SceneObject(o):getTemplateObjectPath()==replica(k) then return o end
end
local function issue(p)
	if not CreatureObject(p):hasSkill(skill) then awardSkill(p,skill) end
	if not CreatureObject(p):hasSkill(skill) then tell(p,"Your title is pending. Use Kleya's key again to settle the account.") return end
	if num(p,"galleryPaid")==0 then
		CreatureObject(p):addBankCredits(250000,true)
		put(p,"galleryPaid",1)
		tell(p,"Galactic Antiquities has deposited 250,000 credits. You earned the title A Person of Good Character.")
	end
	local bag=CreatureObject(p):getSlottedObject("inventory")
	for _,k in ipairs(gifts) do
		if num(p,"silver_"..k)==0 then
			if not bag or SceneObject(bag):isContainerFullRecursive() then
				tell(p,"Osa's parcel is safe. Make room for the remaining silver birds and use Kleya's key at the front counter.") return
			end
			local item=giveItem(bag,replica(k),-1)
			if not item then tell(p,"The rest of your parcel is at Kleya's key. Try again there.") return end
			put(p,"silver_"..k,id(item))
			SceneObject(item):setCustomObjectName(k=="first" and "Osa's Silver Songbird - The Call" or "Osa's Silver Songbird - The Answer")
			SceneObject(item):setObjectMenuComponent("RaelSilverBirdMenu")
		end
	end
	if get(p,"parcelReceived")=="" then
		put(p,"parcelReceived",1)
		tell(p,"Osa made you a pair. Set them within two metres of each other in the same room and wind one to hear the duet.")
	end
end
function S:login(p)
	if not self:finished(p) then return end
	if RebelWork then RebelWork:login(p) end
	if num(p,"galleryPaid")==0 or not CreatureObject(p):hasSkill(skill) or get(p,"parcelReceived")=="" then issue(p) end
	local filed=witnessed(p)
	if get(p,"firstLetter")=="" then
		local letter=filed and "There were three Venns on my list. When I called the first, all three stood. I put the list away and let them go outside together.\n\n"..(get(p,"hessaInjured")=="1" and "Forgive the handwriting. I still have the splint.\n\n" or "").."Hessa"
			or "I got home before she did. I thought there'd be time to clear the table. She pushed the tools over with her elbow, sat down and started sorting my screws by size. Five years I have been doing it wrong, apparently.\n\nOsa"
		sendMail(filed and "Hessa Marrin" or "Osa Kord",filed and "Names from the two ships" or "The short leg",letter,CreatureObject(p):getFirstName())
		put(p,"firstLetter",now())
	end
	if get(p,"secondLetter")=="" and now()>=num(p,"galleryClosedAt")+604800 then
		local letter=filed and "I still set the place. The other day a woman I don't know sent a little wheel with one tooth filed short. The envelope had a name on it I'd never seen. I knew her work.\n\nOsa"
			or "I found someone who remembers the woman on that oldest ticket. She boarded the second transport with her son. I'm going to keep asking at arrivals. I thought you ought to have a copy of the ticket.\n\nEri"
		sendMail(filed and "Osa Kord" or "Eri",filed and "A spare part" or "The oldest ticket",letter,CreatureObject(p):getFirstName())
		put(p,"secondLetter",now())
	end
end
RaelSilverBirdMenu={}
local function accessible(o,p)
	if not o or not p or not SceneObject(p):isPlayerCreature() then return end
	local first=gift(p,"first")
	local second=gift(p,"answer")
	if not ((first and id(o)==id(first)) or (second and id(o)==id(second))) then return end
	local c=parent(o)
	local room=getSceneObject(c)
	local placed=room and SceneObject(room):isCellObject()
	if not SceneObject(o):isASubChildOf(p) then
		if not (placed and parent(p)==c and SceneObject(p):getZoneName()==SceneObject(o):getZoneName() and SceneObject(p):getDistanceTo(o)<=4) then return end
	end
	return true,placed and first and second and parent(first)==c and parent(second)==c and SceneObject(first):getDistanceTo(second)<=2
end
function RaelSilverBirdMenu:fillObjectMenuResponse(o,m,p)
	if accessible(o,p) then LuaObjectMenuResponse(m):addRadialMenuItem(121,3,"Wind silver songbird") end
end
function RaelSilverBirdMenu:handleObjectMenuSelect(o,p,opt)
	if opt==121 then
		local ok,together=accessible(o,p)
		if ok then
			play(p,together and "early" or "call")
			tell(p,together and "Five notes. The other bird comes in before the fifth has ended. Both finish together."
				or "Five small silver notes. A pause long enough for an answer. Silence.")
		end
	end
	return 0
end

local steps={[0]="bell","bell","bell","tray","cup","wind","key","key"}
local function allowed(p,o,k)
	return ready(p) and fit(p) and not RebelPassenger:instance(p) and steps[stage(p)]==k
		and valid(o,k) and here(p,props[k][1]) and SceneObject(p):getDistanceTo(o)<=4
end
local function show(p,o,k,title,text,options)
	PlayerObject(CreatureObject(p):getPlayerObject()):closeSuiWindowType(window)
	local box=SuiListBox.new(sp,"answer")
	box.setTitle(title) box.setPrompt(text)
	for _,choice in ipairs(options) do box.add(choice[1],choice[2]) end
	box.setWindowType(window) box.setForceCloseDistance(4) box.setTargetNetworkId(id(o))
	box.setStoredData("owner",tostring(id(p))) box.setStoredData("post",k)
	box.setStoredData("step",tostring(stage(p))) box.setStoredData("until",tostring(now()+180))
	box.setStoredData("draft",get(p,"finalDraft"))
	box.setStoredData("serial",get(p,"depositionSerial"))
	box.setProperty("","Size","690,570")
	box.setOkButtonText("Continue") box.setCancelButtonText("Step away")
	put(p,"finalPage",box.sendTo(p) or "")
end
-- The empty perch is built into the showroom. Concurrent duets share one brief display.
local answerProp="object/static/item/crsc_rael_going_answer.iff"
local function playDuet(p)
	play(p,"early")
	local bird=getSceneObject(readData(sp..":second"))
	if not here(bird,shop) or SceneObject(bird):getTemplateObjectPath()~=answerProp then
		bird=spawnSceneObject("coruscant",answerProp,-2.35,2.024,4.797,shop,0)
		if not bird then return end
		writeData(sp..":second",id(bird))
	end
	local cue=readData(sp..":cue")+1
	writeData(sp..":cue",cue)
	createEvent(16000,sp,"pack",bird,tostring(cue))
end
function S:pack(o,token)
	if tonumber(token)==readData(sp..":cue") and here(o,shop) and id(o)==readData(sp..":second")
		and SceneObject(o):getTemplateObjectPath()==answerProp then
		writeData(sp..":second",0)
		SceneObject(o):destroyObjectFromWorld()
	end
end
local function visit(p,o,k)
	local n=stage(p)
	if k=="bell" and n<2 then
		if CreatureObject(p):isGrouped() then return tell(p,"Kleya asks you to come alone. Leave your group before opening the packet.") end
		if get(p,"witnessLine")~="blank" or get(p,"shoreDecision")~="" or not original(p) then return end
	end
	if n==0 then
		return show(p,o,k,"To Whom It May Concern   /   Private",
			"[Kleya sets two envelopes beside the bell. One bears the Aldera seal. She leaves you with Tessa's note.]\n\nTESSA   I signed my name. I meant it. I also meant what I said about going home.\n\nIf you witness it, Bail can stop the next two transfers. I'll have to disappear again. If you leave your line blank, Kleya will strip out the addresses. I can stay. Those ships will go.\n\n"..homes(p).."\n\nYou can change your mind until you ring.",
			{{"Prepare the original for Bail. I will witness it.","witness"},{"Separate the addresses. Leave my line blank.","withhold"}})
	elseif n==1 then
		local signed=get(p,"finalDraft")=="witness"
		return show(p,o,k,"The counter bell   /   Final decision",
			(signed and "You will witness Tessa's original. Bail will file for preservation of the rolls. Two transfers stop. Tessa leaves under another name."
			or "You will leave the witness line blank. Kleya will remove the addresses. Tessa gets to stay with Osa. Two transports leave on schedule.")
			.."\n\n"..homes(p).."\n\nThe clerk is outside the door. Once you ring, the decision is permanent.",
			{{signed and "Sign and ring for the clerk." or "Leave it blank and ring for the clerk.","ring"},{"Open the envelopes again.","change"}})
	elseif n==2 then
		return show(p,o,k,"A receipt under the door",receipt(p).."\n\n[Brann taps on the glass. A small boy is holding a green cup in both hands.]",
			{{"Meet them at the front counter.","meet"}})
	elseif n==3 then
		return show(p,o,k,"Miscellaneous   /   Last appraisal",
			"BRANN   I found him on the lower deck. He'd been asking for the man who bought his father's cup. Imagine having to tell him what I paid.\n\nBOY   It made a noise when you shook it. It stopped when the man tipped everything in here.\n\n[Three compartments. A fleck of green glaze clings to one broken edge.]",
			{{"A stack of brass claim discs.","discs"},{"A glazed loop, chipped at both ends.","handle"},{"Three short silver pins.","pins"}})
	elseif n==4 then
		return show(p,o,k,"Two credits",
			"[The handle fits. Your thumb covers a white line in the green glaze.]\n\nBOY   When he gets it back he'll ask me if it's the same one.\n\n[You reach for the pigment.]\n\nBOY   Could you leave that bit? Then I can show him.",
			{{"Fit the handle. Leave the crack showing.","repair"}})
	elseif n==5 then
		if get(p,"duetHeard")~="1" then
			local line=({silver="You weighed the silver.",collector="You looked for my mark.",musician="You asked where the other bird was."})[get(p,"appraisal")] or "You took your time looking."
			return show(p,o,k,"The other bird",
				(witnessed(p) and "[They have one afternoon. Tessa's new papers are folded into the lining of her coat.]" or "[Osa has brought a bag of groceries. Tessa has already taken the heavier end.]")
				.."\n\nOSA   "..line.." He told me what you said the day he bought it.\n\n[Tessa takes the bird with the short tooth. Osa takes the other. Luthen comes over, already drawing breath to supply the missing note.]",
				{{"Set both birds on their perches. Let them wind the keys.","wind"}})
		end
		playDuet(p)
		return show(p,o,k,"The last appraisal",
			"[Five clear notes. Before the fifth is finished, the second bird answers. Tessa laughs.]\n\nTESSA   I was going to put that tooth back, but she said if I ever did she'd just file it off agai-\n\n[The door clicks. Luthen has left while she is still speaking.]\n\nOSA   What did he pay you to find her?",
			{{"He's still waiting for me to tell him what they're worth.","worth"},{"Listen to the birds again.","again"}})
	elseif n==6 then
		return show(p,o,k,"Kleya Marki   /   The gallery key",
			"[Osa carries both birds out in one box. Kleya stands on the lowest rung of the stock ladder to put away the ledger. She slides a key across the counter.]\n\nKLEYA   He said to put this where you could find it. I told him I was perfectly capable of asking you.\n\nIf you keep it, I'll send word when there's work. Otherwise Eri will know where to find you at the Last Shift. Same fee either way.\n\n[There is a smaller box from Osa. Two silver copies, wrapped separately.]",
			{{"Keep the key. Kleya can write to me.","keep"},{"Leave the key. I'll ask Eri at the Last Shift.","leave"}})
	else
		issue(p)
		tell(p,get(p,"galleryKey")=="keep" and "Your account is with Kleya. Osa took the originals home." or "Your contact is Eri at the Last Shift. Osa took the originals home.")
	end
end
RaelEpilogueMenu={}
function RaelEpilogueMenu:fillObjectMenuResponse(o,m,p)
	if not p then return end
	local k=steps[stage(p)]
	if not allowed(p,o,k) then return end
	local label=props[k][6]
	if k=="bell" then
		if stage(p)==1 then label="Review final decision"
		elseif stage(p)==2 then label="Read the clerk's receipt" end
	end
	LuaObjectMenuResponse(m):addRadialMenuItem(20,3,label)
end
function RaelEpilogueMenu:handleObjectMenuSelect(o,p,opt)
	if p and opt==20 then
		local k=steps[stage(p)]
		if allowed(p,o,k) then visit(p,o,k) end
	end
	return 0
end
function S:answer(p,sui,event,row)
	if not p or not sui or not SceneObject(p):isPlayerCreature() then return end
	local raw=LuaSuiBoxPage(sui):getSuiPageData()
	if not raw then return end
	local page=LuaSuiPageData(raw)
	if page:getStoredData("owner")~=tostring(id(p)) or page:getPageId()~=num(p,"finalPage") then return end
	put(p,"finalPage","")
	local i=tonumber(row)
	if tonumber(event)~=0 or not i or i<0 or i>2 or math.floor(i)~=i then return end
	local o,k=getSceneObject(page:getTargetNetworkId()),page:getStoredData("post")
	local n=stage(p)
	if not allowed(p,o,k) or n~=tonumber(page:getStoredData("step")) or now()>tonumber(page:getStoredData("until")) then return end
	local pick=page:getStoredData(tostring(math.floor(i)))
	if n<2 then
		if CreatureObject(p):isGrouped() or get(p,"shoreDecision")~="" or get(p,"witnessLine")~="blank" then return end
		local disk=original(p)
		if not disk or page:getStoredData("serial")~=tostring(id(disk)) then return end
		if pick=="witness" or pick=="withhold" then
			put(p,"finalDraft",pick)
			if n==0 then advance(p,1) end
			return visit(p,o,k)
		elseif n==1 and pick=="change" then
			return show(p,o,k,"Choose the packet again","Both envelopes are still on the counter. Nothing has been collected.\n\n"..homes(p),
				{{"Witness the original. Stop the transfers. Tessa must leave.","witness"},{"Withhold it. Let Tessa stay. The transports leave.","withhold"}})
		elseif n==1 and pick=="ring" then
			local choice=get(p,"finalDraft")
			if (choice~="witness" and choice~="withhold") or choice~=page:getStoredData("draft") then return end
			put(p,"shoreDecision",choice)
			put(p,"witnessLine",choice=="witness" and "witnessed" or "blank")
			put(p,"packetCustody",choice=="witness" and "bail" or "kleya")
			put(p,"householdsMoved",get(p,"householdChoice")=="names" and 2 or 0)
			put(p,"transfersStayed",choice=="witness" and 2 or 0)
			put(p,"tessaFate",choice=="witness" and "new_identity" or "home")
			put(p,"cavoEnvelope",get(p,"cavoDecision")=="passage" and "stub" or "list")
			-- Keep the signed testimony flag used to rebuild 28. The packet leaves the player's possession.
			advance(p,2)
			SceneObject(disk):destroyObjectFromWorld()
			SceneObject(disk):destroyObjectFromDatabase()
			play(p,"ring") return visit(p,o,k)
		end
	elseif n==2 and pick=="meet" then
		advance(p,3) tell(p,"Go to the tray marked Miscellaneous on the showroom sales counter.")
	elseif n==3 then
		if pick~="handle" then return tell(p,"The boy shakes his head. Look for the green glaze in the tray.") end
		advance(p,4) tell(p,"The handle is still warm from his hand. Use the cup beside the tray.")
	elseif n==4 and pick=="repair" then
		put(p,"cupReturned",1) advance(p,5)
		tell(p,"Brann lets the boy carry it. Go to the winding key by the perches beside the entrance.")
	elseif n==5 then
		if pick=="wind" or pick=="again" then
			put(p,"duetHeard",1) return visit(p,o,k)
		elseif pick=="worth" and get(p,"duetHeard")=="1" then
			put(p,"galleryBirdCustody","osa") put(p,"mateCustody","osa") advance(p,6)
			tell(p,"Osa closes the box. Kleya has left a key at the other end of the sales counter.")
		end
	elseif n==6 and (pick=="keep" or pick=="leave") and get(p,"galleryKey")=="" then
		put(p,"galleryKey",pick) put(p,"galleryContact",pick=="keep" and "kleya" or "eri")
		put(p,"galleryClosedAt",now())
		advance(p,7) issue(p)
		if RebelWork then RebelWork:login(p) end
	end
end