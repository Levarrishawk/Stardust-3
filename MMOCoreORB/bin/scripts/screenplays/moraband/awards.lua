-- Per-character awards. The originals stay with their owners. CT-212 issues the models.
local Journal = require("managers.quest.journal")
local W = require("screenplays.moraband.outpost")
local Court = require("screenplays.moraband.ragnos_agreement")
local C = require("screenplays.moraband.award_catalog")
MorabandAwards = ScreenPlay:new {screenplayName="MorabandAwards"}
local S = MorabandAwards
registerScreenPlay(S.screenplayName, false)
local window = 15326
local badge = 159
local root = "object/tangible/loot/misc/mora_display_"

-- Test the final, irrevocable decisions themselves. A waypoint, rehearsal,
-- old fee or a restored journal entry alone must never qualify a character.
local function filed(p)
	local function read(story)
		return setmetatable({}, {__index=function(t,k)
			local v=readScreenPlayData(p,"Moraband"..story,k)
			if v and v~="" then t[k]=v return v end
		end})
	end
	local m,v,a=read("Ministry"),read("Dreshdae"),read("Academy")
	local c,w,h=read("Cave"),read("Watchers"),read("House")
	local r,x,l=read("Repository"),read("XoXaan"),read("Reliquary")
	local b,n,g=read("Hord"),read("Sadow"),read("Ragnos")
	local show=n.showing=="audience" or n.showing=="operators"
	local skid=l.lifted
	local balanced=false
	if skid and skid:match("^[1235][1235][1235][1235]$") then
		local u,i,j,y=skid:match("(.)(.)(.)(.)")
		balanced=skid:find("1") and skid:find("2") and skid:find("3") and skid:find("5")
			and 2*tonumber(u)+tonumber(i)==tonumber(j)+2*tonumber(y)
	end
	return {
		valley=m.stage=="7" and (m.ending=="seal" or m.ending=="release"),
		cargo=m.cargo=="3", sky=m.sky=="3", roost=m.roost=="3", lesson=m.lesson=="3",
		village=v.filled=="1", class=a.filed=="1",
		cave=c.filed=="1", circuit=c.hammerReturned=="1",
		watchers=w.filed=="doorway" or w.filed=="carrier", pin=w.corrected=="1",
		house=h.returned=="1",
		ford=r.disposition=="seal" or r.disposition=="study" or r.disposition=="destroy",
		forgery=r.credit=="donor" or r.credit=="anon", courtesy=r.panel=="joint" or r.panel=="separate",
		receiving=r.mettReceipt=="whole" or r.mettReceipt=="face",
		disposal=r.escort=="mount" or r.escort=="rule", expedition=r.claims=="sealed" or r.claims=="numbers",
		bird=x.handover=="loan" or x.handover=="lesson",
		watch=x.watchJob=="1" and x.washer=="1" and (x.watchDuty=="visitor" or x.watchDuty=="ves"),
		sling=x.slingJob=="1" and x.returned=="1",
		bell=l.settlement=="bell" or l.settlement=="open", pack=l.packJob=="1" and balanced,
		vigil=l.sketchJob=="1" and (l.delivered=="ordinary" or l.delivered=="quiet" or l.delivered=="tell"),
		hord=b.taught=="drop" or b.taught=="relief", ground=b.watchJob=="1" and b.posted=="offset",
		yield=b.courtesyJob=="1" and (b.departed=="bow" or b.departed=="leave"),
		sadow=show, empty=show and n.viewing=="1" and (n.left=="stair" or n.left=="passage"),
		ragnos=g.interval=="1" and Court.load(g,false).filed,
		trays=g.dispatch=="1" and g.landing=="1" and g.delivered=="1"
	}
end

function S:discoveries(p)
	local result=filed(p)
	result.floor=MorabandPall and MorabandPall:floorComplete(p)
	return result
end

local function get(p,key) return readScreenPlayData(p,S.screenplayName,key) or "" end
local function put(p,key,value) writeScreenPlayData(p,S.screenplayName,key,tostring(value)) end
local function tell(p,text) CreatureObject(p):sendSystemMessage(text) end
local Pay=require("screenplays.moraband.field_pay")
local chapters=Pay.index(C.groups,Journal)
C.titles.pall="Keeper of Two Houses"
C.titles.bane="Keeper of the Second Door"
C.titles.waste="Guide of the Red Waste"
C.titles.catalogue="Chronicler of Moraband"
C.items.catalogue={name="The Valley on Foot",lore="A mason in Dreshdae cut the road first. The Ministry sent back a list of six doors he had missed. He returned it with the names of three people they had walked past.",requires="Resolve the first reading in The Last Catalogue.",back="index"}
C.titles.trade="Of Questionable Provenance"
C.items.trade={name="Lot 47",lore="Three terracotta casts on packing felt. One thumb dragged through the clay before either break was made. The maker remains unknown.",requires="Seal the return in The Antiquities Trade.",back="index"}
C.items.waste={name="The Broken Sightline",lore="The wire measures the distance between two poles. The white line is how far we had to carry Harl. He disputes the word 'carry'.",requires="Rangers - mark the route and send the hold in The Red Waste. Novice Ranger is required to collect.",back="index"}
C.items.bane={name="The Seventh Copy",lore="Orla Dask folded a replica holocron frame around seven blank leaves. One side has fallen open. There was never a working core.",requires="Sign an exhibition proof in The Only Witness at the Tomb of Darth Bane.",back="index"}
C.items.pall={name="The Two Houses",lore="Dessa's folding model. One walk ends at the mill, the other at the kiln. The brass pin lifts so that the little door can open either way.",requires="Finish The Things We Leave Behind at the Tomb of Ajunta Pall.",back="index"}
C.items.pall_winder={name="Pat's Quiet Winder",lore="Three lamps burn above the traces. All three lines are flat. Pat has clipped two rubber collars to the guides and returned the rest of the repair kit, including the man in the harness.",requires="Finish Something Beneath the Floor. Pat takes calls through Omor or the equipment at A.",back="index"}
C.items.pall_step={name="The Third Step",lore="A pair of feet in enamel, a pause, then another pair. The third tread is polished smooth. Omor left room for one more name on the back.",requires="Finish The Things We Leave Behind at the Tomb of Ajunta Pall.",back="index"}
-- The callback comes from the screenplay, never from a player-supplied key.
function S:notice(p,key)
	local row=chapters[key]
	if not row then return end
	if not row.final then
		Pay.advance(p,row,get,put)
		return
	end
	local id=row.job.id
	if not filed(p)[id] then return end
	local amount=Pay.close(p,row.job,get,put)
	if amount>0 then tell(p,row.job.label.." - Ministry balance of "..amount.." credits deposited.") end
	if get(p,"piece_"..id)=="" then
		tell(p,"Moraband - "..C.items[id].name.." is available from CT-212 at the Archaeological Outpost (-1715, -656). Ask for field pay and keepsakes.")
	end
end

local function progress(p)
	local f=filed(p)
	local state={earned={},counts={},titles={},main=0,side=0,ready=0,issued=0}
	local function unlock(id)
		state.earned[id]=true
		if get(p,"piece_"..id)=="" then state.ready=state.ready+1 else state.issued=state.issued+1 end
	end
	for _,group in ipairs(C.groups) do
		local main=0
		for _,job in ipairs(group.jobs) do
			if f[job.id] then
				unlock(job.id)
				if job.main then main=main+1 else state.side=state.side+1 end
			end
		end
		state.counts[group.id]=main
		state.main=state.main+main
		if main==3 then
			unlock("badge_"..group.id)
			table.insert(state.titles,group.id)
		end
	end
	if state.main==12 then
		table.insert(state.titles,"valley")
		if state.side==19 then
			unlock("archive")
			table.insert(state.titles,"complete")
		end
	end
	-- Later expeditions never change the first collection thresholds.
	if MorabandPall and MorabandPall:completed(p) then
		unlock("pall")
		unlock("pall_step")
		table.insert(state.titles,"pall")
	end
	if MorabandPall and MorabandPall:floorComplete(p) then unlock("pall_winder") end
	if MorabandWaste and (get(p,"piece_waste")~="" or (MorabandWaste:ranger(p) and MorabandWaste:completed(p))) then unlock("waste") end
	if MorabandWaste then
		local plan,caller,line=MorabandWaste:catalogue(p)
		if plan then
			state.water=true
			state.crossing=line
			if MorabandWaste:ranger(p) then table.insert(state.titles,"waste") end
		end
	end
	if MorabandTrade then
		local lot=MorabandTrade:catalogue(p)
		if lot then
			unlock("trade")
			state.returnNote=lot.text
			table.insert(state.titles,"trade")
		end
	end
	if MorabandBane and MorabandBane:completed(p) then
		unlock("bane")
		table.insert(state.titles,"bane")
	end
	if MorabandCatalogue and MorabandCatalogue:opened(p) then
		unlock("catalogue")
		table.insert(state.titles,"catalogue")
	end
	return state
end

-- Settle separately from physical delivery. A missing template, full pack
-- or unloaded title cannot invalidate a paid fee or consume a parcel.
local function settle(p,state)
	local creature=CreatureObject(p)
	local player=PlayerObject(creature:getPlayerObject())
	local total=0
	for _,group in ipairs(C.groups) do
		for _,job in ipairs(group.jobs) do
			if state.earned[job.id] then total=total+Pay.close(p,job,get,put) end
		end
	end
	if total>0 then tell(p,"CT-212 deposited "..total.." credits in additional Moraband field pay.") end
	local pending=false
	for _,key in ipairs(state.titles) do
		local skill="social_mora_"..key
		if not creature:hasSkill(skill) then
			awardSkill(p,skill)
			if creature:hasSkill(skill) then
				tell(p,"New selectable title - "..C.titles[key])
			else pending=true end
		end
	end
	if state.main==12 and not player:hasBadge(badge) then
		player:awardBadge(badge)
		if not player:hasBadge(badge) then pending=true end
	end
	if pending then tell(p,"Some honours are pending. Return to CT-212 to retry.") end
end

local function issue(p,id)
	if not C.items[id] or not progress(p).earned[id] then return "That piece has not been earned." end
	local key="piece_"..id
	if get(p,key)~="" then return "That piece was already issued." end
	local bag=CreatureObject(p):getSlottedObject("inventory")
	if not bag or SceneObject(bag):isContainerFullRecursive() then
		return "Make room for one item. I'll hold this piece here."
	end
	local o=giveItem(bag,root..id..".iff",-1)
	if not o then return "The parcel could not be issued. It is still yours to collect." end
	put(p,key,SceneObject(o):getObjectID())
	tell(p,"Field collection - received "..C.items[id].name..".")
	return "Issued to your inventory. Set it on display in your home."
end

function S:issueCatalogue(p)
	return issue(p,"catalogue")
end

local function receipt(p,id,state)
	if not state.earned[id] then return "Locked" end
	return get(p,"piece_"..id)=="" and "Ready" or "Issued"
end

local function page(p,id,state)
	local rows={}
	local function add(label,dest) table.insert(rows,{label,dest}) end
	local function piece(k,label) add(receipt(p,k,state).."  /  "..label,k) end
	if id=="index" then
		for _,group in ipairs(C.groups) do
			add(group.area.."   "..state.counts[group.id].."/3",group.id.."_list")
		end
		add("My titles and badges","titles")
		piece("archive",C.items.archive.name)
		piece("pall",C.items.pall.name)
		piece("pall_step",C.items.pall_step.name.." - commemorative badge")
		piece("pall_winder",C.items.pall_winder.name)
		piece("bane",C.items.bane.name)
		piece("waste",C.items.waste.name.." - Ranger")
		piece("trade",C.items.trade.name.." - The Antiquities Trade")
		piece("catalogue",C.items.catalogue.name.." - The Last Catalogue")
		add("Leave the rest with CT-212.","exit")
		return "Moraband - Field collection",
			"Main chains "..(state.main+(state.earned.pall and 1 or 0)+(state.earned.bane and 1 or 0)+(state.water and 1 or 0)+(state.earned.trade and 1 or 0)).."/16     Independent jobs "..(state.side+(state.earned.pall_winder and 1 or 0)).."/20\nReady "..state.ready.."     Issued "..state.issued.."/43 including The Valley on Foot\n\nTotal pay including local fees is 75,000 per main chain and 10,000 per independent job. The two finale chapters pay 100,000 together. I'll settle any outstanding balance on finished work and hold your parcels.",rows
	end
	if id=="titles" then
		local lines={}
		local function line(key,condition)
			local earned=CreatureObject(p):hasSkill("social_mora_"..key)
			table.insert(lines,(earned and "Earned" or condition).." - "..C.titles[key])
		end
		for _,g in ipairs(C.groups) do line(g.id,g.area) end
		line("valley","All 12 chains")
		line("complete","Original 86 quests")
		line("pall","Ajunta Pall")
		line("bane","Darth Bane")
		line("waste","The Last Water (Ranger)")
		line("trade","The Antiquities Trade")
		line("catalogue","The Last Catalogue")
		table.insert(lines,(state.earned.catalogue and "Earned" or "The Last Catalogue").." - The Dead Remember")
		table.insert(lines,(state.earned.pall and "Earned" or "Ajunta Pall").." - The Third Step")
		add("Back to the collection","index")
		return "CT-212 - Honours",table.concat(lines,"\n").."\n\nComplete the original 12 chains for The Valley Remembers. Choose an earned title in Community. Your current title stays selected.",rows
	end
	for _,g in ipairs(C.groups) do
		if id==g.id.."_list" then
			for _,job in ipairs(g.jobs) do piece(job.id,(job.main and "* " or "")..job.label) end
			piece("badge_"..g.id,C.items["badge_"..g.id].name)
			add("Back to the collection","index")
			return g.area,"Complete all three starred chains for a display badge and the title "..C.titles[g.id]..". Each other entry is an independent assignment.",rows
		end
	end
	local item=C.items[id]
	if not item then return end
	local status=receipt(p,id,state)
	if status=="Ready" then add("Issue one display piece to my inventory.","take") end
	add("Back",item.back)
	add("View all collections","index")
	local note=id=="waste" and state.crossing and ("\n\n"..state.crossing) or ""
	if id=="trade" and state.returnNote then note="\n\n"..state.returnNote end
	return item.name,item.lore..note.."\n\n"..item.requires.."\n\n"..status..". One per character. These are personal decorations. Lost or destroyed pieces cannot be replaced.",rows
end

local function session(p) return S.screenplayName..":session:"..tostring(SceneObject(p):getObjectID()) end
local function show(p,o,id,message)
	local title,text,rows=page(p,id,progress(p))
	if not title or #rows>16 then return end
	local ghost=CreatureObject(p):getPlayerObject()
	PlayerObject(ghost):closeSuiWindowType(window)
	local serial=S.screenplayName..":next"
	local ticket=readData(serial)+1
	writeData(serial,ticket)
	writeData(session(p),ticket)
	local box=SuiListBox.new(S.screenplayName,"choose")
	box.setWindowType(window)
	box.setTargetNetworkId(SceneObject(o):getObjectID())
	box.setForceCloseDistance(7)
	box.setStoredData("owner",tostring(SceneObject(p):getObjectID()))
	box.setStoredData("ticket",tostring(ticket))
	box.setStoredData("page",id)
	box.setProperty("","Size","605,495")
	box.setTitle(title)
	box.setPrompt((message and message.."\n\n" or "")..text)
	for _,row in ipairs(rows) do box.add(row[1],row[2]) end
	local sent=box.sendTo(p)
	if not sent or sent==0 then deleteData(session(p)) end
end

function S:open(p,o)
	if W.identify(p,o)~="ct" then return end
	if MorabandPall then MorabandPall:recoverPay(p) end
	if MorabandBane then MorabandBane:recoverPay(p) end
	if MorabandWaste then MorabandWaste:recoverPay(p) end
	if MorabandTrade then MorabandTrade:recoverPay(p) end
	settle(p,progress(p))
	show(p,o,"index")
end

function S:choose(p,sui,event,row)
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
	if not o or W.identify(p,o)~="ct" then return end
	local id=data:getStoredData("page")
	local _,_,rows=page(p,id,progress(p))
	local choice=rows and rows[row+1]
	if not choice or choice[2]~=data:getStoredData(tostring(math.floor(row))) then return end
	local dest=choice[2]
	if dest=="exit" then return end
	if dest=="take" then show(p,o,id,issue(p,id)) else show(p,o,dest) end
end
