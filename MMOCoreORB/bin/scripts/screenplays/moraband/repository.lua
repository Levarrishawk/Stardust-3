local Journal=require("managers.quest.journal")
local R=require("screenplays.moraband.repository_rooms")
local Hearing=require("screenplays.moraband.repository_hearing")
local Receiving=require("screenplays.moraband.repository_receiving")
local Disposal=require("screenplays.moraband.repository_disposal")
local Expedition=require("screenplays.moraband.repository_expedition")
local Desk=require("screenplays.moraband.repository_desk")
MorabandRepository=ScreenPlay:new{screenplayName="MorabandRepository"}
local S=MorabandRepository
S.start,S.shift,S.reply=R.start,R.shift,R.reply
registerScreenPlay(S.screenplayName,true)

local window=15320
local marker=Journal.key("mora_repo_stores")
local jobs={
	{"stores",{"recess","labels","ticket"},"signed"},
	{"bread",{"identified","custody","impression","lesson"},"ticket"},
	{"forgery",{"mask","cloth","credit"},"job"},
	{"counter",{"civil","ties","compared","requested"},"lesson"},
	{"loaf",{"frame","issued","caption"},"requested"},
	{"courtesy",{"dates","exchanged","panel"},"dispute"},
	{"victor",{"docket","lot","terms","revisions"},"caption"},
	{"name",{"heard","findingFiled","disposition"},"revisions"},
	{"receiving",{"mettAccount","lantern","mettReceipt"},"mettJob"},
	{"disposal",{"stool","calibration","escort"},"stoolJob"},
	{"expedition",{"roll","spool","permits","claims"},"crewJob"}
}
-- One-based positions in jobs. Only these tasks may open alongside the previous row.
local parallelWithPrevious={counter=2,expedition=3}
local fees={custody="Original received by Security",credit="An Excellent Forgery",caption="Red Ford provisional caption",
	disposition="Red Ford witness fee",mettReceipt="The Man in Receiving",claims="The Previous Expedition"}
local function evidence(p)
	local f=setmetatable({}, {__index=function(t,k)
		local value=readScreenPlayData(p,S.screenplayName,k)
		if value and value~="" then t[k]=value return value end
	end})
	f.exchanged=f.avenRead and f.sennaRead
	return f
end

local function sync(p,f)
	for _,job in ipairs(jobs) do
		local key,tasks=Journal.key("mora_repo_"..job[1]),job[2]
		if f[job[3]] and not Journal.done(p,key) and (Journal.active(p,key) or Journal.begin(p,key,true)) then
			local ready=true
			for i,flag in ipairs(tasks) do
				if not ready and parallelWithPrevious[job[1]]~=i then break end
				if f[flag] then
					if not Journal.taskDone(p,key,i-1) then Journal.task(p,key,i-1,"complete",false) end
				else
					ready=false
					if not Journal.taskActive(p,key,i-1) then Journal.task(p,key,i-1,"active",true) end
				end
			end
			if ready then
				Journal.complete(p,key,true)
				if MorabandAwards then MorabandAwards:notice(p,key) end
			end
		end
	end
end

local director={
	seal="Your correction is filed. How many people will ever have leave to read it? Give the archivist RF-7/44 and ask for a certified extract. It will come back here for my signature.",
	study="One of the trainees asked me for permission to use the second lesson. I haven't answered her yet. Have you seen how carefully she winds that cart backwards?",
	destroy="The destruction receipt reached my desk before the corrected reading did. I have both now. I can send the reading back to a workshop. What would they take a mould from?"
}

function S:directorReply(p)
	return director[readScreenPlayData(p,self.screenplayName,"disposition")]
end

-- Leaving a preview must invalidate its signature even if no case flag changed.
local function pending(p)
	return S.screenplayName..":preview:"..tostring(SceneObject(p):getObjectID())
end

function S:playerLoggedIn(p)
	if p and isZoneEnabled("moraband") and CreatureObject(p):getPlayerObject() then
		deleteData(pending(p))
		sync(p,evidence(p))
	end
end

local function point(p,where)
	local x,y,label=-1753,-681,"Imperial Archaeological Repository - north door"
	if where=="port" then x,y,label=-1715,-656,"CT-212 - Archaeological Outpost" end
	local h=getWorldFloor(x,y,"moraband")
	if not h or h==0 or not Journal.waypoint(p,marker,"moraband",x,h,y,label,"Repository") then
		CreatureObject(p):sendSystemMessage(label.." at "..x..", "..y..".")
	end
end

local previous={
	docket="caption",firstCard="docket",lot="firstCard",translated="lot",terms="translated",
	printFirst="terms",ackNext="printFirst",revisions="ackNext",shieldNote="revisions",kilnNote="revisions"
}

local function record(p,k,f,flag,value)
	if flag=="board" then
		if not f.frame or not value or not value:match("^0[1-5]*$") or #value>6 then return false end
	elseif f[flag] then return false end
	if not Hearing.valid(k,f,flag,value) or not Receiving.valid(k,f,flag,value)
		or not Disposal.valid(k,f,flag,value) or not Expedition.valid(k,f,flag,value) then return false end
	if flag=="heard" then value="44-"..tostring(SceneObject(p):getObjectID()) end
	if previous[flag] and not f[previous[flag]] then return false end
	if flag=="docket" and not f.custody then return false end
	if flag=="compared" and not (f.lesson and f.civil and f.ties) then return false end
	if flag=="requested" and not f.compared then return false end
	if flag=="frame" and not (f.requested and f.wide) then return false end
	if flag=="issued" and not (f.frame and f.board and f.board:sub(-1)=="5") then return false end
	if flag=="caption" and not f.issued then return false end
	if flag=="panel" and (not f.exchanged or (value~="joint" and value~="separate")) then return false end
	if flag=="credit" and (not f.cloth or (value~="donor" and value~="anon")) then return false end
	if flag=="custody" and not f.identified then return false end
	writeScreenPlayData(p,S.screenplayName,flag,value or "1")
	writeScreenPlayData(p,S.screenplayName,"revision",tostring((tonumber(f.revision) or 0)+1))
	local updated=evidence(p)
	if fees[flag] and not f["paid_"..flag] then
		writeScreenPlayData(p,S.screenplayName,"paid_"..flag,"1")
		local amount=(flag=="disposition" or flag=="claims") and 500 or 250
		CreatureObject(p):addBankCredits(amount,true)
		CreatureObject(p):sendSystemMessage(fees[flag].." - "..amount.." credits deposited.")
	end
	if flag=="signed" or flag=="job" or flag=="dispute" or flag=="mettJob" or flag=="stoolJob" or flag=="crewJob" then point(p,"door")
	elseif (flag=="disposition" or flag=="credit" or flag=="panel" or flag=="mettReceipt" or flag=="escort" or flag=="claims") and not
		(updated.signed and not updated.disposition or updated.job and not updated.credit or updated.dispute and not updated.panel
			or updated.mettJob and not updated.mettReceipt or updated.stoolJob and not updated.escort
			or updated.crewJob and not updated.claims) then
		Journal.clearWaypoint(p,marker)
	end
	sync(p,updated)
	return true
end

local function page(p,k,id,f)
	local station=R.posts[k]
	return Desk.page(p,k,id,f,station and station.cell-42000115)
end

local function isDraft(id)
	return Hearing.isDraft(id) or Receiving.isDraft(id) or Disposal.isDraft(id) or Expedition.isDraft(id)
end

local function show(p,o,k,id)
	local f=evidence(p)
	local text,rows=page(p,k,id,f)
	if not text then return end
	PlayerObject(CreatureObject(p):getPlayerObject()):closeSuiWindowType(window)
	local box=SuiListBox.new(S.screenplayName,"inspect")
	box.setWindowType(window)
	box.setTargetNetworkId(SceneObject(o):getObjectID())
	box.setForceCloseDistance(R.posts[k] and 4 or 7)
	box.setStoredData("owner",tostring(SceneObject(p):getObjectID()))
	box.setStoredData("site",k)
	box.setStoredData("page",id)
	if isDraft(id) then
		local serial=S.screenplayName..":nextPreview"
		local ticket=readData(serial)+1
		writeData(serial,ticket)
		writeData(pending(p),ticket)
		box.setStoredData("preview",tostring(ticket))
	elseif id=="site" and (f.findingFiled or f.lantern or f.calibration or f.ritSigned) then deleteData(pending(p)) end
	box.setStoredData("revision",f.revision or "0")
	box.setProperty("","Size","570,475")
	box.setTitle("Repository - "..(R.posts[k] and R.posts[k].label or k=="ct" and "CT-212" or "Reltha Aiden"))
	box.setPrompt(text)
	for _,r in ipairs(rows) do box.add(r[1],r[2]) end
	box.sendTo(p)
end

function S:open(p,o)
	local k=R.identify(p,o)
	if not k then return end
	show(p,o,k,"site")
end

MorabandRepositoryMenu={}
function MorabandRepositoryMenu:fillObjectMenuResponse(o,menu,p)
	local k=R.identify(p,o)
	if R.posts[k] and R.posts[k].path then LuaObjectMenuResponse(menu):addRadialMenuItem(20,3,"Examine - "..R.posts[k].label) end
	if k=="schedule" and MorabandRestricted then
		local label=MorabandRestricted:label(p,k)
		if label then LuaObjectMenuResponse(menu):addRadialMenuItem(21,3,label) end
	end
end

function MorabandRepositoryMenu:handleObjectMenuSelect(o,p,option)
	local k=R.identify(p,o)
	if option==20 and R.posts[k] and R.posts[k].path then S:open(p,o) end
	if option==21 and k=="schedule" and MorabandRestricted and MorabandRestricted:label(p,k) then
		MorabandRestricted:open(p,o)
	end
	return 0
end

function S:inspect(p,sui,event,row)
	if not p or not sui then return end
	local raw=LuaSuiBoxPage(sui):getSuiPageData()
	if not raw then return end
	local data=LuaSuiPageData(raw)
	if data:getStoredData("owner")~=tostring(SceneObject(p):getObjectID()) then return end
	local pageId=data:getStoredData("page")
	if isDraft(pageId) then
		local ticket=readData(pending(p))
		if ticket==0 or data:getStoredData("preview")~=tostring(ticket) then return end
		deleteData(pending(p))
	end
	row=tonumber(row)
	if tonumber(event)~=0 or not row or row<0 or row>15 or row~=math.floor(row) then return end
	local o=getSceneObject(data:getTargetNetworkId())
	local k=R.identify(p,o)
	if not k or k~=data:getStoredData("site") then return end
	local f=evidence(p)
	if data:getStoredData("revision")~=(f.revision or "0") then return end
	local _,rows=page(p,k,pageId,f)
	local choice=rows and rows[row+1]
	if not choice or choice[2]~=data:getStoredData(tostring(math.floor(row))) then return end
	local id,flag,way=choice[2],choice[3],choice[4]
	if id=="catalogue_entries" and MorabandCatalogue then
		MorabandCatalogue:open(p,o)
		return
	end
	if flag and not record(p,k,f,flag,choice[5]) then return end
	if way then point(p,way) end
	if id~="close" then show(p,o,k,id) end
end

local staff={
	iri={"Have you ever witnessed the destruction of an antiquity?","Talk to Iri at Receiving."},
	q6={"Are you asking where something is, or where it's meant to be?","Ask about the movement labels."},
	talla={"I can make a thing look new. I charge extra to leave it alone.","Ask Talla about Conservation."},
	holl={"Please tell me you're here for lunch.","Ask Holl about the demonstration."},
	aven={"Could you persuade my colleague to withdraw a paper?","Hear Aven's objection."},
	senna={"I have the man's burial tablet. What has he got?","Ask about the expedition or the two papers."},
	nul={"Are you leaving something with me or trying to get it back?","Speak to Sergeant Nul."},
	orsen={"Are you here about the exhibition?","Speak to Leth Orsen."},
	mett={"Are you the one who's going to give me a receipt?","Speak to Mett Soro."}
}

MorabandRepositoryHandler=conv_handler:new{}
function MorabandRepositoryHandler:runScreenHandlers(t,p,o,selected,screen)
	if not screen then return screen end
	local function reject() return LuaConversationTemplate(t):getScreen("gone") end
	local k=R.identify(p,o)
	if not staff[k] then return reject() end
	local id=LuaConversationScreen(screen):getScreenID()
	if id=="hello" then
		local copy=LuaConversationScreen(screen):cloneScreen()
		local c=LuaConversationScreen(copy)
		local line=staff[k][1]
		local f=evidence(p)
		if k=="iri" and f.signed then line="Still holding the disposal form. Anything for me?" end
		if k=="nul" and f.revisions then line="The curator can have a word with you. The sleeve stays with me." end
		if f.panel and k=="aven" then line="I'm in Senna's chair. The light is better for footnotes." end
		if f.panel and k=="senna" then line="Aven's right about one thing. You can see the lamp from here." end
		if f.heard and k=="nul" then line=f.disposition and "I've kept your receipt. Take a look." or "The seal is intact. It's in the review tray." end
		if f.heard and k=="iri" then line=f.disposition and "I've got a signed copy here for you." or "I can put you through to the review office." end
		if k=="senna" and f.crewJob and not f.panel then
			line=f.claims and "I keep the correspondence with the photograph. Would you like to see?" or "I've left the spool threaded. Mind the switch."
		end
		if k=="mett" and f.mettReceipt then line="I've got the receipt. There's just one thing I meant to ask you." end
		c:setCustomDialogText(line)
		c:addOption(f.panel and k=="aven" and "How is the new display?" or staff[k][2],k)
		if k=="iri" then c:addOption("What happens to unclaimed goods?","unclaimed") end
		if MorabandRestricted then
			local label=MorabandRestricted:label(p,k)
			if label then c:addOption(label,"transport_line") end
		end
		c:addOption("Another time.","later")
		return copy
	end
	local session=CreatureObject(p):getConversationSession()
	local last=session and LuaConversationSession(session):getLastConversationScreen()
	if not last or LuaConversationScreen(last):getScreenID()~="hello"
		or LuaConversationScreen(last):getOptionLink(selected)~=id then return reject() end
	if id=="later" or (id=="unclaimed" and k=="iri") then return screen end
	if id=="transport_line" then
		if not MorabandRestricted or not MorabandRestricted:label(p,k) then return reject() end
		MorabandRestricted:open(p,o)
		return screen
	end
	if id~=k then return reject() end
	S:open(p,o)
	return screen
end
