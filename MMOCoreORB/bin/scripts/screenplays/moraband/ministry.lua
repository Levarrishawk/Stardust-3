-- The Ninth Name. Progress belongs to the player. The journal and the active marker are projections.
local Journal = require("managers.quest.journal")
local W = require("screenplays.moraband.outpost")
local plates = require("screenplays.moraband.inspections")
MorabandMinistry = ScreenPlay:new {screenplayName="MorabandMinistry"}
local S = MorabandMinistry
S.start, S.shift, S.reply = W.start, W.shift, W.reply
registerScreenPlay(S.screenplayName, true)

local function get(p,k) return readScreenPlayData(p,S.screenplayName,k) or "" end
local function put(p,k,v) writeScreenPlayData(p,S.screenplayName,k,tostring(v)) end
local function count(p,k) return tonumber(get(p,k)) or 0 end
local function seen(p,k) return get(p,k)=="1" end
local function stage(p) return count(p,"stage") end
local function tell(p,text) CreatureObject(p):sendSystemMessage(text) end
local function both(p,a,b) return seen(p,a) and seen(p,b) end

local jobs = {
	cargo={"clerk","freight","Nothing to Declare"},
	sky={"bray","sadow","The Sky Beneath His Feet"},
	roost={"orderly","xoxaan","A Bad Place to Stop"},
	lesson={"omor","academy","The Master's Place"}
}
local function journal(p,name,done,total)
	local k = Journal.key("mora_"..name)
	if Journal.done(p,k) then return end
	if not Journal.active(p,k) and not Journal.begin(p,k,true) then return end
	for i=0,done-1 do
		if not Journal.taskDone(p,k,i) then Journal.task(p,k,i,"complete",false) end
	end
	if done==total then
		Journal.complete(p,k,true)
		if MorabandAwards then MorabandAwards:notice(p,k) end
	elseif not Journal.taskActive(p,k,done) then Journal.task(p,k,done,"active",true) end
end

local function sync(p)
	local n = stage(p)
	if n>=1 then journal(p,"appeal",math.min(n-1,2),2) end
	if n>=3 then
		journal(p,"stars",count(p,"sadow"),1)
		local done = n>=4 and 2 or (seen(p,"hord") and 1 or 0)
		journal(p,"hand",done,2)
	end
	if n>=5 then
		journal(p,"road",seen(p,"west") and 2 or (both(p,"ragnos","reliquary") and 1 or 0),2)
		journal(p,"ration",seen(p,"east") and 2 or (both(p,"pall","xoxaan") and 1 or 0),2)
		if both(p,"west","east") then journal(p,"vey",n>=6 and 1 or 0,1) end
	end
	if n>=6 then journal(p,"record",n==7 and 1 or 0,1) end
	for key in pairs(jobs) do
		local j = count(p,key)
		if j>0 then
			local step = j-1
			if key=="cargo" then step = j==1 and count(p,"loaded") or j end
			journal(p,key,step,key=="cargo" and 3 or 2)
		end
	end
end

-- A single special type for this whole expedition. Never touch the player's other markers.
local marker = Journal.key("mora_appeal")
local function point(p,key)
	local d = W.posts[key]
	if d then
		local z = d[6] or getWorldFloor(d[1],d[2],"moraband")
		if not z or z==0 then return false end
		if not Journal.waypoint(p,marker,"moraband",d[1],z,d[2],d[4],"Archaeological Outpost - survey route") then return false end
	else Journal.clearWaypoint(p,marker) end
	put(p,"marker",key or "")
	return true
end

local function nextStop(p)
	local n = stage(p)
	if n==1 then return "ct" end
	if n==2 or n==4 then return "eleth" end
	if n==3 then
		if not seen(p,"sadow") then return "sadow" end
		if not seen(p,"hord") then return "hord" end
		return "ct"
	end
	if n==5 then
		if not seen(p,"reliquary") then return "reliquary" end
		if not seen(p,"ragnos") or not seen(p,"west") then return "ragnos" end
		if not seen(p,"pall") then return "pall" end
		if not seen(p,"xoxaan") or not seen(p,"east") then return "xoxaan" end
		return "bane"
	end
	if n==6 then return "eleth" end
end

local function update(p,key)
	local nextKey = key or nextStop(p)
	if not nextKey then
		for _,job in ipairs({"cargo","sky","roost","lesson"}) do
			local j = count(p,job)
			if j==1 or j==2 then
				nextKey = jobs[job][j==1 and 2 or 1]
				if job=="cargo" and j==1 and not seen(p,"loaded") then nextKey="loader" end
				break
			end
		end
	end
	if not point(p,nextKey) then tell(p,"Marker unavailable. Ask CT-212 at the starport for directions.") end
	sync(p)
end

function S:playerLoggedIn(p)
	if not p or not isZoneEnabled("moraband") or not CreatureObject(p):getPlayerObject() then return end
	if seen(p,"started") then sync(p) end
end

local function pay(p,key,amount)
	if seen(p,"paid_"..key) then return end
	put(p,"paid_"..key,1)
	CreatureObject(p):addBankCredits(amount,true)
	tell(p,"Imperial Ministry of Archaeology: "..amount.." credits deposited.")
end

local greetings = {
	kess="A nail leaves a groove. Press your thumb on it. Which one has the ridge?",
	ct="CT-212, records and stores. Please state the nature of your business.",
	eleth="Eleth Kor, Imperial Ministry of Archaeology. If you've found a sword, talk to the officer. If you've found the hole the sword left, talk to me.",
	bray="Bray Terex. I'm trying to measure something missing from Sadow's tomb.",
	taelan="Mind the ropes. I need them all back in one piece.",
	bex="I'm Bex. Don't pull out a stone until you know what it's holding up.",
	omor="Would you mind standing there a moment? I want to see if I still hear it.",
	reltha="You can date the doorway. Now tell me when somebody last fixed the step.",
	clerk="Stores. Inbound on the left, outbound on the right. Nothing loose on the scale.",
	orderly="Shake the dust out of your filter before you come any closer.",
	loader="Inbound, six cases of plaster. Outbound, six cases of plaster."
}
local history = {bray="Naga Sadow",taelan="Tulak Hord",bex="Marka Ragnos",omor="Ajunta Pall",reltha="Darth Bane"}
local routeKeys = {"kess","ct","eleth","bray","clerk","loader","orderly","omor","sadow","hord","reliquary","ragnos","pall","xoxaan","bane","academy","freight"}
local function lead(p,role)
	local n = stage(p)
	if n==0 and role=="kess" then return "Will you show me the casts?","appeal" end
	if n==1 and role=="ct" then return "Witness the disposal of Kess Varo's cast.","manifest" end
	if role=="eleth" or role=="ct" then
		if n==2 then return "Discuss an independent survey with Eleth.","brief" end
		if n==3 and both(p,"sadow","hord") and role=="ct" then return "Submit both readings.","compare" end
		if n==4 then return "Ask Eleth about the ninth worker.","second" end
		if n==6 then return "Review the final report with Eleth.","filing" end
	end
end

local function intro(p,role,screen)
	local n = stage(p)
	local text = greetings[role]
	if role=="kess" and n>=4 then text="I report for work at dawn. Thank you." end
	if n==7 then
		local sealed = get(p,"ending")=="seal"
		if role=="kess" then text=sealed and "Do you suppose they'll let anyone read it?" or "My father called all nine names at the quarry." end
		if role=="ct" then text=sealed and "Your record is indexed under Vey." or "Architectural repairs. Workers unidentified." end
	end
	if role=="clerk" and count(p,"cargo")==3 then text="Your luggage is mercifully quiet." end
	if role=="bray" and count(p,"sky")==3 then text=get(p,"skyReading")=="funeral" and "I kept your title. A Funerary Sky." or "Alignment confirmed. Purpose unknown. Good work." end
	if role=="orderly" and count(p,"roost")==3 then text="The crew took your detour. Cleanest filters I've seen all season." end
	if role=="omor" and count(p,"lesson")==3 then text="I still wonder whether the examiner heard you." end
	local copy = LuaConversationScreen(screen):cloneScreen()
	local c = LuaConversationScreen(copy)
	c:setCustomDialogText(text)
	local label,id = lead(p,role)
	if label then c:addOption(label,id) end
	if MorabandDreshdae then
		if role=="kess" then c:addOption("Where does your family live?","dreshdae_family") end
		if role=="ct" then c:addOption("Mark Dreshdae. I'll travel overland.","dreshdae_way") end
	end
	if role=="omor" and MorabandAcademy then c:addOption("The Last Class - open the Academy study.","last_class") end
	if role=="omor" and MorabandPall then c:addOption("Tomb of Ajunta Pall - Strangers in a Strange Land.","pall_strangers") end
	if role=="reltha" and MorabandBane then c:addOption("Tomb of Darth Bane - The Second Door.","bane_doors") end
	if role=="ct" and MorabandBane then c:addOption("Where is the Darth Bane expedition?","bane_map") end
	if role=="reltha" and MorabandHouse then c:addOption("The House of Silence - Den Iven's transfer.","house_silence") end
	if MorabandRepository and (role=="ct" or role=="reltha") then
		c:addOption("Tell me about the Imperial Archaeological Repository.","repo_visit")
	end
	if role=="eleth" and MorabandRepository and MorabandRepository:directorReply(p) then
		c:addOption("What became of the Red Ford finding?","repo_comment")
	end
	if MorabandWatchers then
		if role=="bex" then c:addOption("The Three Watchers - the eastern survey.","watch_survey") end
		if role=="ct" then c:addOption("Mark Bex Delata for the Three Watchers survey.","watch_bex") end
	end
	if MorabandCave and (role=="orderly" or role=="taelan") then
		c:addOption("Shyrack Cave - the search for Nara Peth.","cave_search")
	end
	if role=="kess" and n>=4 and n<6 then c:addOption("Who wrote the last line?","kess") end
	if role=="orderly" and MorabandXoXaan then c:addOption("The Quiet Ward - brass bird and rescue drill.","ward_bird") end
	if MorabandWaste and (role=="orderly" or role=="ct") and MorabandWaste:ranger(p) then
		if role=="orderly" then c:addOption("The Red Waste - the repeating distress call.","waste_search")
		else c:addOption("Where is the Red Waste search party?","waste_map") end
	end
	if role=="bex" and MorabandReliquary then c:addOption("Sith Reliquary - the Low Quay claim.","reliq_claim") end
	if role=="taelan" and MorabandHord then c:addOption("Tomb of Tulak Hord - Take the Weight.","hord_rescue") end
	if role=="bray" and MorabandSadow then c:addOption("Tomb of Naga Sadow - A Tomb Without a Body.","sadow_body") end
	if role=="bex" and MorabandRagnos then c:addOption("Tomb of Marka Ragnos - The Court of the Dead.","ragnos_rise") end
	if role=="eleth" and n==7 then c:addOption("What's the valley still worth?","answer") end
	if role=="kess" and get(p,"ending")=="release" then c:addOption("Show me the cutters' copy.","file") end
	if role=="ct" then
		c:addOption("Directions and local services.","directions")
		if MorabandAwards then c:addOption("Collect field pay, titles and keepsakes.","field_awards") end
		c:addOption("Mark an outpost contact.","route")
		c:addOption("Mark a valley reader.","valley")
		if n>=1 then c:addOption("Review my case notes.","archive") end
		if n==7 then c:addOption("Read the filed report.",get(p,"ending")=="release" and "abridged" or "file") end
	end
	if history[role] then c:addOption("What can you tell me about "..history[role].. "?",role) end
	for key,d in pairs(jobs) do
		if role==d[1] then
			local j = count(p,key)
			if j==0 then c:addOption(d[3]..". What's the trouble?",key)
			elseif j==1 then c:addOption("Where was I going?",key=="cargo" and not seen(p,"loaded") and "way_loader" or "way_"..d[2])
			elseif j==2 then c:addOption("Report back: "..d[3],key.."_end") end
		end
	end
	if MorabandCatalogue and (role=="ct" or role=="reltha") then
		c:addOption(MorabandCatalogue:label(p),"catalogue_entries")
	end
	if role=="ct" and MorabandRestricted then
		local label=MorabandRestricted:label(p,role)
		if label then c:addOption(label,"transport_line") end
	end
	if role=="ct" and MorabandTrade then c:addOption("Papers in Order - where is the freight desk?","trade_desk") end
	if role=="reltha" and MorabandTrade and MorabandTrade:catalogue(p) then c:addOption("The Antiquities Trade - where is the clay?","trade_papers") end
	if role=="loader" then
		if MorabandTrade then c:addOption(MorabandTrade:completed(p) and "The Antiquities Trade - Lot 47." or "Papers in Order - a second collection?","trade_papers") end
		if count(p,"cargo")==1 then c:addOption("Which case was beside the power droid?","loaded") end
		if get(p,"ending")=="release" then c:addOption("Listen to the work cadence.","cadence") end
	end
	c:addOption("I'll let you get back to work.","later")
	return copy
end

local notes = {
	north_notes={"sadow","hord"}, road_notes={"reliquary","ragnos","west"}, ration_notes={"pall","xoxaan","east"}
}
local function review(p,id,screen)
	local copy = LuaConversationScreen(screen):cloneScreen()
	local c = LuaConversationScreen(copy)
	local target = nextStop(p)
	if id=="route" or id=="valley" then
		c:setCustomDialogText("I can replace your Ministry marker. Follow the terrain. The eastern gate is high above the valley.")
		for _,key in ipairs(routeKeys) do
			if (id=="valley") == (W.posts[key][5]~=nil and key~="freight") then
				c:addOption(W.posts[key][4]..(target==key and " (next)" or ""),"way_"..key)
			end
		end
	elseif id=="archive" then
		c:setCustomDialogText("Your personal notebook. Which observations would you like to review?")
		if target then c:addOption("Mark the next stop: "..W.posts[target][4],"way_"..target) end
		c:addOption("The two casts","north_notes")
		if stage(p)>=5 then
			c:addOption("The procession","road_notes")
			c:addOption("The split cup","ration_notes")
		end
		if get(p,"roll")=="here" then c:addOption("Transcript from the threshold","roll_notes") end
	else
		local text = {}
		for _,key in ipairs(notes[id] or {}) do
			if seen(p,key) then table.insert(text,plates[key.."_done"].text) end
		end
		if id=="roll_notes" then text={plates.read.text,plates.here.text} end
		c:setCustomDialogText(#text==0 and "No readings on this page yet. Use the readers outside the monuments." or table.concat(text,"\n"))
		c:addOption("Back to the notebook.","archive")
	end
	c:addOption("Thank you.","later")
	return copy
end

MorabandMinistryHandler = conv_handler:new {}
function MorabandMinistryHandler:runScreenHandlers(t,p,o,selected,screen)
	if not screen then return screen end
	local function reject() return LuaConversationTemplate(t):getScreen("gone") end
	local role = W.identify(p,o)
	if not greetings[role] then return reject() end
	local id = LuaConversationScreen(screen):getScreenID()
	if id=="hello" then return intro(p,role,screen) end
	local session = CreatureObject(p):getConversationSession()
	local last = session and LuaConversationSession(session):getLastConversationScreen()
	if not last or LuaConversationScreen(last):getOptionLink(selected)~=id then return reject() end
	local from = LuaConversationScreen(last):getScreenID()
	local n = stage(p)
	if id=="archive" or id=="route" or id=="valley" or id=="roll_notes" or notes[id] then
		if role~="ct" then return reject() end
		return review(p,id,screen)
	elseif id=="transport_line" then
		if role~="ct" or from~="hello" or not MorabandRestricted or not MorabandRestricted:label(p,role) then return reject() end
		MorabandRestricted:open(p,o)
	elseif id=="catalogue_entries" then
		if (role~="ct" and role~="reltha") or from~="hello" or not MorabandCatalogue then return reject() end
		MorabandCatalogue:open(p,o)
	elseif id=="field_awards" then
		if role~="ct" or from~="hello" or not MorabandAwards then return reject() end
		if MorabandCatalogue then MorabandCatalogue:recoverPay(p) end
		MorabandAwards:open(p,o)
	elseif id=="cave_search" then
		if (role~="orderly" and role~="taelan") or from~="hello" or not MorabandCave then return reject() end
		MorabandCave:open(p,o)
	elseif id=="watch_survey" then
		if role~="bex" or from~="hello" or not MorabandWatchers then return reject() end
		MorabandWatchers:open(p,o)
	elseif id=="house_silence" then
		if role~="reltha" or from~="hello" or not MorabandHouse then return reject() end
		MorabandHouse:open(p,o)
	elseif id=="repo_visit" then
		if (role~="ct" and role~="reltha") or from~="hello" or not MorabandRepository then return reject() end
		MorabandRepository:open(p,o)
	elseif id=="trade_papers" or id=="trade_desk" then
		if from~="hello" or not MorabandTrade then return reject() end
		if id=="trade_desk" and role~="ct" then return reject() end
		if id=="trade_papers" and role~="loader" and not (role=="reltha" and MorabandTrade:catalogue(p)) then return reject() end
		if id=="trade_papers" then MorabandTrade:open(p,o) end
	elseif id=="waste_search" or id=="waste_map" then
		if from~="hello" or role~=(id=="waste_map" and "ct" or "orderly") or not MorabandWaste or not MorabandWaste:ranger(p) then return reject() end
		if id=="waste_search" then MorabandWaste:open(p,o) end
	elseif id=="ward_bird" then
		if role~="orderly" or from~="hello" or not MorabandXoXaan then return reject() end
		MorabandXoXaan:open(p,o)
	elseif id=="reliq_claim" then
		if role~="bex" or from~="hello" or not MorabandReliquary then return reject() end
		MorabandReliquary:open(p,o)
	elseif id=="hord_rescue" then
		if role~="taelan" or from~="hello" or not MorabandHord then return reject() end
		MorabandHord:open(p,o)
	elseif id=="sadow_body" then
		if role~="bray" or from~="hello" or not MorabandSadow then return reject() end
		MorabandSadow:open(p,o)
	elseif id=="ragnos_rise" then
		if role~="bex" or from~="hello" or not MorabandRagnos then return reject() end
		MorabandRagnos:open(p,o)
	elseif id=="bane_doors" or id=="bane_map" then
		if from~="hello" or not MorabandBane or role~=(id=="bane_map" and "ct" or "reltha") then return reject() end
		MorabandBane:open(p,o)
	elseif id=="pall_strangers" then
		if role~="omor" or from~="hello" or not MorabandPall then return reject() end
		MorabandPall:open(p,o)
	elseif id=="repo_comment" then
		if role~="eleth" or from~="hello" or not MorabandRepository then return reject() end
		local reply=MorabandRepository:directorReply(p)
		if not reply then return reject() end
		local copy=LuaConversationScreen(screen):cloneScreen()
		LuaConversationScreen(copy):setCustomDialogText(reply)
		return copy
	elseif id=="watch_bex" then
		if role~="ct" or from~="hello" or not MorabandWatchers then return reject() end
		MorabandWatchers:markBex(p)
	elseif id=="last_class" then
		if role~="omor" or from~="hello" or not MorabandAcademy then return reject() end
		MorabandAcademy:open(p,o)
	elseif id=="dreshdae_way" then
		if not MorabandDreshdae or not ((role=="ct" and from=="hello") or (role=="kess" and from=="dreshdae_family")) then return reject() end
		MorabandDreshdae:markVillage(p)
	elseif id:sub(1,4)=="way_" then
		local key = id:sub(5)
		if not W.posts[key] or not point(p,key) then return reject() end
	elseif id=="witness" then
		if role~="kess" or from~="appeal" or n~=0 then return reject() end
		put(p,"started",1)
		put(p,"stage",1)
		update(p)
	elseif id=="stay" then
		if role~="ct" or from~="edges" or n~=1 then return reject() end
		put(p,"stage",2)
		update(p)
	elseif id=="north" or id=="south" then
		if role~="eleth" and role~="ct" then return reject() end
		if id=="north" then
			if n~=2 or (from~="brief" and from~="pay") then return reject() end
		elseif n~=4 or from~="second" then return reject() end
		put(p,"stage",n+1)
		update(p)
	elseif id=="cleared" then
		if role~="ct" or from~="compare" or n~=3 or not both(p,"sadow","hord") then return reject() end
		put(p,"stage",4)
		pay(p,"casts",500)
		update(p)
	elseif id=="seal" or id=="release" then
		if (role~="eleth" and role~="ct") or n~=6 or from~=(id=="seal" and "official" or "copy") then return reject() end
		put(p,"ending",id)
		put(p,"stage",7)
		pay(p,"report",1500)
		update(p)
	elseif id=="loaded" then
		if role~="loader" or count(p,"cargo")~=1 then return reject() end
		put(p,"loaded",1)
		update(p,"freight")
	else
		for key,d in pairs(jobs) do
			if id==key.."_start" then
				if role~=d[1] or count(p,key)~=0 or from~=key then return reject() end
				put(p,"started",1)
				put(p,key,1)
				update(p,key=="cargo" and "loader" or d[2])
			elseif id==key.."_end" then
				if role~=d[1] or count(p,key)~=2 or from~="hello" then return reject() end
				put(p,key,3)
				pay(p,key,250)
				update(p)
				if key=="lesson" and MorabandAcademy and readScreenPlayData(p,"MorabandAcademy","filed")=="1" then
					local copy=LuaConversationScreen(screen):cloneScreen()
					LuaConversationScreen(copy):setCustomDialogText("Examination chamber. Now we know how the master could watch a class making its escape. I will keep your classroom drawing with the register.")
					return copy
				end
			end
		end
	end
	return screen
end

local window = 15296
local sites = {
	sadow="Check the sounding", hord="Inspect the fractured causeway",
	reliquary="Study the line of gilding", ragnos="Compare the two crowns",
	pall="Examine Omor's mixing trough", xoxaan="Reassemble the infirmary return"
}
local findings = {sadow_done="sadow",hord_done="hord",reliquary_done="reliquary",ragnos_done="ragnos",
	pall_done="pall",xoxaan_done="xoxaan",west_done="west",east_done="east",petitioner="petitioner"}
local conclusions = {freight_done="cargo",funeral="sky",uncertain="sky",roost_done="roost",respond="lesson",leave="lesson"}
local function pair(p,site)
	if stage(p)~=5 then return end
	if (site=="reliquary" or site=="ragnos") and both(p,"reliquary","ragnos") and not seen(p,"west") then return "west" end
	if (site=="pall" or site=="xoxaan") and both(p,"pall","xoxaan") and not seen(p,"east") then return "east" end
end

local function choices(p,site,key)
	local list = {}
	local function add(label,dest) table.insert(list,{label,dest}) end
	if key=="index" then
		if site=="academy" and MorabandAcademy then add("The Last Class - Academy study","last_class") end
		if sites[site] then
			add(sites[site],site)
			if seen(p,site) then add("Review this impression",site.."_done") end
		end
		if site=="ragnos" and not seen(p,"petitioner") then add("Look between the guardians","petitioner") end
		if site=="bane" and stage(p)==5 and both(p,"west","east") then add("Compare the thresholds","bane") end
		for name,job in pairs(jobs) do
			if site==job[2] and count(p,name)==1 and (name~="cargo" or seen(p,"loaded")) then
				add(job[3],name=="cargo" and "freight" or name)
			end
		end
	else
		for _,row in ipairs(plates[key].rows) do add(row[1],row[2]) end
	end
	if #list==0 or key=="index" then
		local joint = pair(p,site)
		if joint then add(joint=="west" and "Date the repairs" or "Account for the missing ration",joint) end
		if key~="index" then add("Return to the reader","index") end
	end
	if site=="freight" and key=="index" and MorabandTrade
		and (count(p,"cargo")~=1 or seen(p,"loaded") or readScreenPlayData(p,"MorabandTrade","slip")=="1") then
		add(MorabandTrade:completed(p) and "The Antiquities Trade - freight book" or "Papers in Order - freight book","trade_papers")
	end
	if site=="xoxaan" and key=="index" and MorabandXoXaan then
		add("The Quiet Ward - Seln's field channel","ward_bird")
	end
	if site=="reliquary" and key=="index" and MorabandReliquary then
		add("The Empty Pedestals - Reliquary field desk","reliq_claim")
	end
	if site=="hord" and key=="index" and MorabandHord then
		add("Expedition channel - Take the Weight / Dead Ground","hord_rescue")
	end
	if site=="sadow" and key=="index" and MorabandSadow then
		add("Expedition channel - A Tomb Without a Body","sadow_body")
	end
	if site=="ragnos" and key=="index" and MorabandRagnos then
		add("Expedition channel - All Rise","ragnos_rise")
	end
	if site=="bane" and key=="index" and MorabandBane then
		add("Expedition channel - The Second Door","bane_doors")
	end
	if site=="pall" and key=="index" and MorabandPall then
		add("Expedition channel - Strangers in a Strange Land","pall_strangers")
	end
	return list
end

local locked = {
	freight="The cases are sealed. Speak to the stores clerk and the freight loader.",
	bane="The twin thresholds lie still. Reltha needs both the procession sequence and the ration report.",
	academy="The approach is closed. Ask Omor Rikan at the outpost for his classroom reconstruction."
}
local function show(p,o,site,key)
	local player = PlayerObject(CreatureObject(p):getPlayerObject())
	player:closeSuiWindowType(window)
	local rows = choices(p,site,key)
	if #rows==0 then
		if site=="bane" and stage(p)>=6 then tell(p,"The wind has covered the tracks.")
		else tell(p,locked[site] or "The reader is idle.") end
		return
	end
	local box = SuiListBox.new(S.screenplayName,"readPlate")
	box.setWindowType(window)
	box.setTargetNetworkId(SceneObject(o):getObjectID())
	box.setForceCloseDistance(7)
	box.setStoredData("page",key)
	box.setProperty("", "Size", "520,420")
	box.setTitle("Ministry survey - "..W.posts[site][4])
	box.setPrompt(key=="index" and "Select a field observation. Close to leave the reader." or plates[key].text)
	for _,row in ipairs(rows) do box.add(row[1],row[2]) end
	box.sendTo(p)
end

MorabandReaderMenu = {}
function MorabandReaderMenu:fillObjectMenuResponse(o,menu,p)
	local site = W.identify(p,o)
	if site and W.posts[site][5] then LuaObjectMenuResponse(menu):addRadialMenuItem(20,3,"Examine field record") end
end
function MorabandReaderMenu:handleObjectMenuSelect(o,p,option)
	if option~=20 then return 0 end
	local site = W.identify(p,o)
	if site and W.posts[site][5] then show(p,o,site,"index") end
	return 0
end

function S:readPlate(p,sui,event,row)
	row = tonumber(row)
	if not p or not sui or tonumber(event)~=0 or not row or row<0 or row>12 or row~=math.floor(row) then return end
	local raw = LuaSuiBoxPage(sui):getSuiPageData()
	if not raw then return end
	local page = LuaSuiPageData(raw)
	local o = getSceneObject(page:getTargetNetworkId())
	local site = W.identify(p,o)
	if not site or not W.posts[site][5] then return end
	local from = page:getStoredData("page")
	if from~="index" and not plates[from] then return end
	local selected = choices(p,site,from)[row+1]
	local id = page:getStoredData(tostring(math.floor(row)))
	if not selected or selected[2]~=id then return end

	if id=="trade_papers" then
		if site=="freight" and from=="index" and MorabandTrade then MorabandTrade:open(p,o) end
		return
	end
	if id=="last_class" then
		if site=="academy" and from=="index" and MorabandAcademy then MorabandAcademy:open(p,o) end
		return
	end
	if id=="ward_bird" then
		if site=="xoxaan" and from=="index" and MorabandXoXaan then MorabandXoXaan:open(p,o) end
		return
	end
	if id=="reliq_claim" then
		if site=="reliquary" and from=="index" and MorabandReliquary then MorabandReliquary:open(p,o) end
		return
	end
	if id=="hord_rescue" then
		if site=="hord" and from=="index" and MorabandHord then MorabandHord:open(p,o) end
		return
	end
	if id=="sadow_body" then
		if site=="sadow" and from=="index" and MorabandSadow then MorabandSadow:open(p,o) end
		return
	end
	if id=="ragnos_rise" then
		if site=="ragnos" and from=="index" and MorabandRagnos then MorabandRagnos:open(p,o) end
		return
	end
	if id=="bane_doors" then
		if site=="bane" and from=="index" and MorabandBane then MorabandBane:open(p,o) end
		return
	end
	if id=="pall_strangers" then
		if site=="pall" and from=="index" and MorabandPall then MorabandPall:open(p,o) end
		return
	end
	local fact,job = findings[id],conclusions[id]
	if fact and not seen(p,fact) then
		if (fact=="west" or fact=="east") and pair(p,site)~=fact then return end
		put(p,fact,1)
		local n = stage(p)
		if (n==3 and (fact=="sadow" or fact=="hord")) or (n==5 and fact~="petitioner") then
			if pair(p,site) then
				tell(p,"Both impressions are available. Compare them on this reader.")
				update(p,site)
			else update(p) end
		end
	elseif job then
		if count(p,job)~=1 or site~=jobs[job][2] or (job=="cargo" and not seen(p,"loaded")) then return end
		put(p,job,2)
		if job=="sky" then put(p,"skyReading",id) end
		update(p,jobs[job][1])
	elseif id=="here" or id=="quiet" then
		if site~="bane" or stage(p)~=5 or not both(p,"east","west") then return end
		put(p,"roll",id)
		put(p,"stage",6)
		update(p)
	end
	show(p,o,site,id)
end
