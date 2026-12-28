local Journal=require("managers.quest.journal")
local R=require("screenplays.moraband.repository_rooms")
local A=require("screenplays.moraband.catalogue_sources")
local E=require("screenplays.moraband.catalogue_edition")
local Press=require("screenplays.moraband.catalogue_press")
local Gallery=require("screenplays.moraband.catalogue_gallery")
local D=require("screenplays.moraband.catalogue_entries")
MorabandCatalogue=ScreenPlay:new{screenplayName="MorabandCatalogue"}
local S=MorabandCatalogue
registerScreenPlay(S.screenplayName,false)

local window=15331
local marker=Journal.key("mora_catalogue_entries")
local editionMarker=Journal.key("mora_catalogue_last")
local jobs={
	{"entries","The Missing Entries","reviewJob",{"split","sheet","freight","water","heading","corrected"}},
	{"last","The Last Catalogue","editionJob",{"case","cut","credit","tested","readback","bound","opened"}}
}

local function get(p,k) return readScreenPlayData(p,S.screenplayName,k) or "" end
local function save(p,k,v) writeScreenPlayData(p,S.screenplayName,k,v) end
local function evidence(p)
	local f=A.read(p,function(k) return get(p,k) end)
	E.read(p,f,function(k) return get(p,k) end)
	if f.opened then
		f.ed.sides=Gallery.drawers(p)
		f.ed.issued=(readScreenPlayData(p,"MorabandAwards","piece_catalogue") or "")~=""
	end
	f.last=get(p,"last")
	f.paid=get(p,"paidEntries")=="35000"
	return f
end

-- Both receipts depend on the split, never on the order in which the drawers were opened.
local function sync(p,f,quiet)
	for _,job in ipairs(jobs) do
		local key=Journal.key("mora_catalogue_"..job[1])
		if not f[job[3]] and (get(p,job[3])=="1" or job[1]=="last" and get(p,"ed_job")~="") and Journal.active(p,key) then
			Journal.abort(p,key,false)
		elseif f[job[3]] and not Journal.done(p,key) and (Journal.active(p,key) or Journal.begin(p,key,not quiet)) then
			local ready=true
			for i,flag in ipairs(job[4]) do
				local n=i-1
				local active=Journal.taskActive(p,key,n)
				local done=Journal.taskDone(p,key,n)
				local open=ready or (job[1]=="entries" and i==3 and f.split) or (job[1]=="last" and i==3 and f.case)
				if open and f[flag] then
					if not done and not Journal.task(p,key,n,"complete",false) then ready=false end
				else
					ready=false
					if done or (active and not open) then
						Journal.task(p,key,n,"clear",false)
						active=false
					end
					if open and not active then Journal.task(p,key,n,"active",not quiet) end
				end
			end
			if ready then Journal.complete(p,key,not quiet) end
		end
	end
end

local function fee(p,key,amount,label)
	if get(p,key)==tostring(amount) then return true end
	local c=CreatureObject(p)
	local before=c:getBankCredits()
	if before<=2000000000-amount then
		c:addBankCredits(amount,true)
		if c:getBankCredits()==before+amount then
			save(p,key,tostring(amount))
			c:sendSystemMessage(label.." deposited.")
			return true
		end
	end
	c:sendSystemMessage(label.." outstanding. Make room in your bank and see CT-212.")
	return false
end
local function fees(p,f)
	if not f.bound then return end
	f.ed.fees=get(p,"paidBinding")=="40000" and "40,000 paid." or "40,000 due."
	if f.opened then f.ed.fees=f.ed.fees..(get(p,"paidOpening")=="25000" and " 25,000 paid." or " 25,000 due.") end
end
local function settle(p,f)
	if f.corrected then f.paid=fee(p,"paidEntries",35000,"The Missing Entries - 35,000 credits") end
	if f.bound then fee(p,"paidBinding",40000,"The Last Catalogue - 40,000 credits") end
	if f.opened then
		fee(p,"paidOpening",25000,"The Last Catalogue - 25,000 credits")
		if not CreatureObject(p):hasSkill("social_mora_catalogue") then awardSkill(p,"social_mora_catalogue") end
		if CreatureObject(p):hasSkill("social_mora_catalogue") then
			if get(p,"titleCatalogue")~="1" then
				save(p,"titleCatalogue","1")
				CreatureObject(p):sendSystemMessage("New title - Chronicler of Moraband. Achievement - The Dead Remember.")
			end
		else CreatureObject(p):sendSystemMessage("Honours pending. CT-212 can retry.") end
	end
	fees(p,f)
end

function S:opened(p)
	if get(p,"ed_opened")=="" then return false end
	return evidence(p).opened
end

function S:recoverPay(p)
	if get(p,"corrected")~="" then settle(p,evidence(p)) end
end

function S:catalogue(p)
	if get(p,"corrected")~="" then return D.packet(evidence(p)) end
end

local function guide(p,f)
	if not f.reviewJob and get(p,"reviewJob")~="1" then return end
	local current=marker
	if f.corrected then
		Journal.clearWaypoint(p,marker)
		current=editionMarker
	end
	if not f.reviewJob or f.guide=="off" or f.corrected and (not f.editionJob or f.opened) then
		Journal.clearWaypoint(p,current)
		return
	end
	local x,y,name=-1737,-669,"Reltha Aiden"
	if f.guide=="field" then x,y,name=-1753,-681,f.editionJob and "Study hall 09 via north door" or "Repository north door" end
	local h=getWorldFloor(x,y,"moraband")
	if not h or h==0 or not Journal.waypoint(p,current,"moraband",x,h,y,(f.editionJob and jobs[2][2] or jobs[1][2]).." - "..name,"Exhibition proof") then
		CreatureObject(p):sendSystemMessage(name.." at "..x..", "..y..".")
	end
end

local function recordEdition(p,f,c)
	if c.claim and f.opened then
		CreatureObject(p):sendSystemMessage(MorabandAwards:issueCatalogue(p))
	elseif c.guide and f.editionJob and not f.opened then save(p,"guide",c.guide)
	else
		local edits=E.change(f,c)
		if not edits then return end
		for key,value in pairs(edits) do save(p,"ed_"..key,value) end
	end
	save(p,"revision",tostring((tonumber(f.revision) or 0)+1))
	local now=evidence(p)
	sync(p,now)
	settle(p,now)
	if c.guide or c.job or c.reply then guide(p,now) end
	return now
end

local function record(p,f,changes)
	-- Only actions from a freshly regenerated server page can arrive here.
	if f.corrected then return recordEdition(p,f,changes) end
	if not f.live.eligible or not (f.reviewJob or changes.reviewJob) then return end
	if changes.corrected and (not f.answer or changes.corrected~=f.manifest) then return end
	for k,v in pairs(changes) do
		save(p,k,v)
		if v~="" and k~="guide" then save(p,"last",k) end
	end
	save(p,"revision",tostring((tonumber(f.revision) or 0)+1))
	local now=evidence(p)
	sync(p,now)
	settle(p,now)
	if changes.guide or changes.reviewJob or changes.corrected then guide(p,now) end
	return now
end

local function session(p)
	return S.screenplayName..":window:"..tostring(SceneObject(p):getObjectID())
end
function S:playerLoggedIn(p)
	if not p or not isZoneEnabled("moraband") or not SceneObject(p):isPlayerCreature() or not CreatureObject(p):getPlayerObject() then return end
	deleteData(session(p))
	if get(p,"reviewJob")~="1" then return end
	local f=evidence(p)
	sync(p,f,true)
	settle(p,f)
	guide(p,f)
end

function S:label(p)
	return get(p,"corrected")~="" and "The Last Catalogue - exhibition and signed proof." or "The Missing Entries - examine the exhibition proof."
end

function S:station(k)
	return D.stops[k] and R.posts[k]~=nil
end

-- A different filed source may replace a row while the window is open. Compare
-- public references as well as the docket revision before interpreting its index.
local function stamp(f)
	local refs={f.revision,f.manifest or "-"}
	local l=f.live or (f.ed and f.ed.src)
	if f.ed then
		refs[#refs+1]=f.ed.proof or "-"
		refs[#refs+1]=f.opened and "open" or f.bound and "bound" or "draft"
	end
	if l then
		refs[#refs+1]=l.valley or "-"
		refs[#refs+1]=l.paper
		refs[#refs+1]=l.cargo
		refs[#refs+1]=l.field or "-"
		for _,k in ipairs(A.order) do refs[#refs+1]=l.reports[k] or "-" end
	end
	return table.concat(refs,":")
end
local function page(k,id,f)
	if id:sub(1,2)=="e_" then return Press.page(k,id,f) end
	return D.page(k,id,f)
end
local function show(p,o,k,id,f)
	local text,rows=page(k,id,f)
	local ghost=CreatureObject(p):getPlayerObject()
	if not ghost or not text or #rows>16 then return end
	PlayerObject(ghost):closeSuiWindowType(window)
	local serial=S.screenplayName..":serial"
	local ticket=readData(serial)+1
	writeData(serial,ticket)
	writeData(session(p),ticket)
	local box=SuiListBox.new(S.screenplayName,"inspect")
	box.setWindowType(window)
	box.setTargetNetworkId(SceneObject(o):getObjectID())
	box.setForceCloseDistance(R.posts[k] and 4 or 7)
	box.setStoredData("owner",tostring(SceneObject(p):getObjectID()))
	box.setStoredData("ticket",tostring(ticket))
	box.setStoredData("site",k)
	box.setStoredData("page",id)
	box.setStoredData("stamp",stamp(f))
	box.setProperty("","Size","610,505")
	box.setTitle((id:sub(1,2)=="e_" and "The Last Catalogue - " or "The Missing Entries - ")..D.stops[k])
	box.setPrompt(text)
	for _,row in ipairs(rows) do box.add(row[1],row[2]) end
	local sent=box.sendTo(p)
	if not sent or sent==0 then deleteData(session(p)) end
end
function S:open(p,o)
	local k=R.identify(p,o)
	if not D.stops[k] or CreatureObject(p):isInCombat() then return end
	local f=evidence(p)
	sync(p,f)
	settle(p,f)
	guide(p,f)
	local hall=k=="east" or k=="west"
	show(p,o,k,hall and f.corrected and "e_edition" or "case",f)
end

function S:inspect(p,sui,event,row)
	if not p or not sui or not SceneObject(p):isPlayerCreature() then return end
	local raw=LuaSuiBoxPage(sui):getSuiPageData()
	if not raw then return end
	local data=LuaSuiPageData(raw)
	if data:getStoredData("owner")~=tostring(SceneObject(p):getObjectID()) then return end
	local ticket=readData(session(p))
	if ticket==0 or data:getStoredData("ticket")~=tostring(ticket) then return end
	deleteData(session(p))
	row=tonumber(row)
	if tonumber(event)~=0 or not row or row<0 or row>15 or row~=math.floor(row) then return end
	local o=getSceneObject(data:getTargetNetworkId())
	local k=R.identify(p,o)
	if not D.stops[k] or k~=data:getStoredData("site") or CreatureObject(p):isInCombat() then return end
	local f=evidence(p)
	if data:getStoredData("stamp")~=stamp(f) then
		CreatureObject(p):sendSystemMessage("The field register changed. Review your current proof.")
		self:open(p,o)
		return
	end
	fees(p,f)
	local _,rows=page(k,data:getStoredData("page"),f)
	local pick=rows and rows[row+1]
	if not pick or pick[2]~=data:getStoredData(tostring(math.floor(row))) or pick[2]=="exit" then return end
	if pick[3] then f=record(p,f,pick[3]) end
	if f then show(p,o,k,pick[2],f) end
end
