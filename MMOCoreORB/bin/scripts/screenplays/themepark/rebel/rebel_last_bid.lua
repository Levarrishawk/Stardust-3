-- In Good Hands 26. Vey and Cavo use the existing auction posts. Only Eri needs a new post.
RebelLastBid = ScreenPlay:new {screenplayName="RebelLastBid"}
registerScreenPlay("RebelLastBid",true)
local S = RebelLastBid
local Journal = require("managers.quest.journal")
local quest = Journal.key("crsc_rael_last_bid")
local file = "RebelAntiquities"
local function get(p,k) return readScreenPlayData(p,file,k) end
local function put(p,k,v) writeScreenPlayData(p,file,k,tostring(v)) end
local function stage(p) return tonumber(get(p,"lastBidStage")) or 0 end
local function ready(p) return RebelGoing:finished(p) end
local function oid(o) return SceneObject(o):getObjectID() end
local function tell(p,text) CreatureObject(p):sendSystemMessage(text) end
local function here(o)
	return o and SceneObject(o):getZoneName()=="coruscant" and SceneObject(o):getParentID()==0
end
local courier,post,runKey = "crsc_rael_last_bid_eri","RebelLastBid:eri","RebelLastBid:run"
local function isEri(o)
	return here(o) and SceneObject(o):isAiAgent() and AiAgent(o):getCreatureTemplateName()==courier
		and not CreatureObject(o):isDead()
end
function S:staff(_,run)
	if tonumber(run)~=readData(runKey) or not isZoneEnabled("coruscant") then return end
	local id = readData(post)
	if id==0 or not isEri(getSceneObject(id)) then
		local o = spawnMobile("coruscant",courier,0,-158.4,40,3225.2,166,0)
		if isEri(o) then
			AiAgent(o):addObjectFlag(AI_STATIONARY)
			writeData(post,oid(o))
		else
			if o then SceneObject(o):destroyObjectFromWorld() end
			printLuaError("RebelLastBid: missing baggage porter")
		end
	end
	createEvent(60000,self.screenplayName,"staff",nil,run)
end
function S:start()
	if not isZoneEnabled("coruscant") then return end
	local run = readData(runKey)+1
	writeData(runKey,run)
	self:staff(nil,tostring(run))
end
function S:atClaim(p,o)
	return here(p) and isEri(o) and oid(o)==readData(post) and SceneObject(p):isPlayerCreature()
		and not CreatureObject(p):isDead() and not CreatureObject(p):isIncapacitated()
		and SceneObject(p):getDistanceTo(o)<=4 and ready(p)
end

local path = "object/tangible/loot/misc/crsc_rael_visitor_pass.iff"
local function issued(p)
	local serial = tonumber(get(p,"visitorPassSerial"))
	local o = serial and getSceneObject(serial)
	if o and SceneObject(o):getTemplateObjectPath()==path then return o end
end
local function held(p)
	local o = issued(p)
	local bag = CreatureObject(p):getSlottedObject("inventory")
	if o and bag and SceneObject(o):isASubChildOf(bag) then return o end
end
local function label(o,amended)
	SceneObject(o):setCustomObjectName(amended and "Orison Visitor's Pass - Amended Boarding Card, Berth 12"
		or "Orison Visitor's Pass - Kord Consignment")
end
local function issue(p)
	if issued(p) or get(p,"visitorPassRetired")=="1" then return false end
	local bag = CreatureObject(p):getSlottedObject("inventory")
	if not bag or SceneObject(bag):isContainerFullRecursive() then return false end
	local o = giveItem(bag,path,-1)
	if not o then return false end
	label(o,stage(p)>=4)
	put(p,"visitorPassSerial",oid(o))
	return true
end
function S:hasPass(p)
	return ready(p) and stage(p)>0 and get(p,"visitorPassRetired")~="1" and held(p)~=nil
end
local marks = {
	[0]={"West Departures - Superintendent Vey",-119,40,3216},
	{"West Departures - Cavo's account",-119,40,3216},
	{"West Departures - Cavo's answer",-119,40,3216},
	{"West Departures - Cavo's private line",-119,40,3216},
	{"Last Boarding Gate - Passenger Comlink",-164,41,3143},
	{"done"},
	claim={"Baggage Claim 01 - Eri",-158.4,40,3225.2},
	replace={"West Departures - Replace visitor's pass",-119,40,3216}
}
function S:sync(p,refresh)
	if not ready(p) then return end
	local n = stage(p)
	RebelAppraisal.record(p,quest,n,5)
	if n==5 and RebelPassenger then RebelPassenger:sync(p,refresh) end
	local mark = marks[n]
	if n==3 and get(p,"cavoLink")=="lost" then mark=marks.claim end
	if n>0 and n<5 and not issued(p) then mark=marks.replace end
	if not mark or (not refresh and get(p,"lastBidMark")==mark[1]) then return end
	if n==5 then Journal.clearWaypoint(p,quest)
	elseif not Journal.waypoint(p,quest,"coruscant",mark[2],mark[3],mark[4],mark[1],"") then return end
	put(p,"lastBidMark",mark[1])
end
local function advance(p,n)
	put(p,"lastBidStage",n)
	S:sync(p,false)
end
function S:finished(p)
	return ready(p) and stage(p)==5 and get(p,"inspectionGate")=="confirmed" and get(p,"orisonBerth")=="12"
end
local recalls = {lie="bid_lie",decline="bid_decline",artist="bid_artist"}
function S:greeting(p,r)
	local n = stage(p)
	if r=="vey" then
		if n==0 then return recalls[get(p,"veyOsa")] end
		if get(p,"visitorPassRetired")~="1" then
			if not issued(p) then return "bid_replace" end
			if not held(p) then return "bid_stored" end
		end
		return n==5 and "bid_clear" or n==4 and "bid_gate" or "bid_receipt"
	end
	if r=="eri" and (n~=3 or get(p,"cavoLink")~="lost") then return "public" end
	if n==0 then return "hold" end
	if n==5 then return "bid_clear" end
	if not held(p) then return "bid_missing" end
	if r=="eri" then return "bid_claim" end
	if n==1 then return "bid_book" end
	if n==2 then return "bid_account" end
	if n==3 then return get(p,"cavoLink")=="intact" and "bid_wire" or "bid_detour" end
	return "bid_gate"
end

-- Entry screen and previous screen must agree with the live actor and the player's saved step.
local function validLink(first,from,id)
	if first=="bid_lie" or first=="bid_decline" or first=="bid_artist" then
		if from==first then return id=="bid_terms" end
		if from=="bid_terms" then return id=="bid_name" end
		if from=="bid_name" then return id=="bid_decide" end
		if from=="bid_decide" then return id=="bid_public" or id=="bid_paper" end
		if from=="bid_public" then return id=="bid_refused" or id=="bid_paper" end
		if from=="bid_paper" then return id=="bid_signed" or id=="bid_public" end
	elseif first=="bid_book" then
		return (from==first and id=="bid_sailing") or (from=="bid_sailing" and id=="bid_risk")
			or (from=="bid_risk" and id=="bid_account")
	elseif first=="bid_account" then
		return (from==first and (id=="bid_fare" or id=="bid_stay"))
			or (from=="bid_fare" and (id=="bid_ticket" or id=="bid_account"))
			or (from=="bid_stay" and (id=="bid_circuit" or id=="bid_fare"))
	elseif first=="bid_claim" then
		return (from==first and id=="bid_coat") or (from=="bid_coat" and id=="bid_card")
	elseif first=="bid_wire" then return from==first and id=="bid_direct"
	elseif first=="bid_replace" then return from==first and id=="bid_copy" end
	return false
end
function S:handle(t,p,first,from,screen,id)
	local function show(k) return LuaConversationTemplate(t):getScreen(k) end
	if id==first or id=="bid_pause" then return screen end
	if not validLink(first,from,id) then return show(first) end
	if id=="bid_signed" or id=="bid_refused" then
		if not issue(p) then return show("bid_full") end
		put(p,"veySettlement",id=="bid_signed" and "representative" or "public_refusal")
		put(p,"kordDelivery",id=="bid_signed" and "ordered" or "unclaimed")
		advance(p,1)
	elseif id=="bid_copy" then
		if not issue(p) then return show("bid_full") end
		self:sync(p,false)
	elseif id=="bid_account" then
		advance(p,2)
	elseif id=="bid_ticket" or id=="bid_circuit" then
		-- cavoPassage is the old request in 23. Preserve it for the journal chain.
		local leaves = id=="bid_ticket"
		put(p,"cavoDecision",leaves and "passage" or "circuit")
		put(p,"galleryFare",leaves and "paid" or "reserved")
		advance(p,3)
		tell(p,get(p,"cavoLink")=="intact" and "Speak to Cavo again. His private line is still open."
			or "Cavo's line was cut. Find Eri outside at the turn of Baggage Claim 01.")
	elseif id=="bid_card" or id=="bid_direct" then
		local pass = held(p)
		if not pass then return show("bid_missing") end
		label(pass,true)
		put(p,"berthSource",id=="bid_card" and "eri" or "cavo")
		put(p,"orisonBerth",12)
		advance(p,4)
	end
	return screen
end

-- Called only by the existing last gate's validated radial. Preserve the CT-71 replay.
function S:atGate(p)
	return ready(p) and stage(p)==4 and get(p,"orisonBerth")=="12"
end
function S:scan(p)
	if not self:atGate(p) then return end
	if not self:hasPass(p) then
		self:sync(p,false)
		tell(p,"Bring your amended visitor's pass in your pack. Vey can replace a lost pass at the sale in West Departures.")
		return
	end
	put(p,"inspectionGate","confirmed")
	advance(p,5)
	tell(p,"ORISON   /   BERTH 12   Visitor recorded. The inspection hold covers both passenger decks. Keep your pass and wait here for the rest of your party.")
end