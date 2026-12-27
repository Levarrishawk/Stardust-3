-- Left wing. The two weights and the model belong to the visitor's sheet.
local K={}
function K.ready(f) return f.paired and f.allowance and f.cases and f.balance end
local function cargo(f) return f.firstLid and f.middleLid and f.lastLid and f.torn end

local function loadState(f)
	local mode,n=(f.panLoad or "g0"):match("^([gzd])([0-4])$")
	return mode or "g",tonumber(n) or 0
end

-- Use the same transitions to draw the menu and to verify a change of load.
local function controls(f,add)
	local mode,n=loadState(f)
	if n<4 then
		add(n==3 and "Try one more equal parcel." or "Add a state parcel.","sPlus","panLoad",mode..(n+1))
	end
	if n>0 then add("Remove one parcel.","sMinus","panLoad",mode..(n-1)) end
	if mode=="g" or mode=="z" then add("Deduct the carrier.","sTare","panLoad",mode=="g" and "z"..n or "d"..n) end
	add("Zero the empty carrier and clear the pan.","sZero","panLoad","z0")
end
local function weighing(page)
	return page=="sPan" or page=="sPlus" or page=="sMinus" or page=="sZero" or page=="sTare"
end

function K.valid(k,f,flag,value,page)
	if flag=="shortfall" then return K.ready(f) and page=="sProof" end
	if flag=="suspicion" then return f.shortfall and page=="sPrivate" and (value=="theft" or value=="order" or value=="open") end
	if flag=="reply" then return f.shortfall and page=="sTavi" and (value=="separate" or value=="unknown") end
	if k=="dues" then
		if flag=="lower" then return page=="sRule" end
		if flag=="allowance" then return f.lower and page=="sUpper" end
	elseif k=="store" then
		if flag=="firstLid" or flag=="middleLid" or flag=="lastLid" or flag=="torn" then return page=="sStore" end
		if flag=="cases" then return cargo(f) and page=="sCut" end
	elseif k=="scale" then
		if flag=="packed" or flag=="empty" then return page=="sScale" end
		if not f.packed or not f.empty then return false end
		if flag=="panLoad" and weighing(page) then
			local ok=false
			controls(f,function(_,_,_,v) if v==value then ok=true end end)
			return ok
		end
		if flag=="balance" then return (weighing(page) and f.panLoad=="z4") or page=="sFourth" end
	end
	return false
end

local stations={dues={"07 - Check the allowance","sRule"},store={"08 - Trace the shipment","sStore"},scale={"09 - Weigh the parcels","sScale"}}
function K.site(k,f,add)
	local v=stations[k]
	if v then add(v[1],v[2]) end
end

local function rule(id,f,add,look)
	if id=="sRule" then
		add("Read only the deep top cut.","sDeep")
		look("Slip the tally under the rule. Read below.","sLower","lower")
		return "The rule beside the ruined altar lists the keeper's due. One parcel in four of ownerless wreck. On the issue tally two cuts run across one another."
	end
	if id=="sDeep" then
		add("Go back to the edge of the cut.","sRule")
		return "WRECK. The stroke is deep, but a smaller groove runs into one side and out the other. The top cut alone won't tell you what was here first."
	end
	if id=="sLower" then
		add("Now read the crossing stroke.","sUpper")
		return "The shallow cut ends at the deep one, then picks up on the far side. Join the two ends. A slender wave forks in two beside an accession number."
	end
	if id=="sUpper" then
		look("Record both cuts in order.","sDues","allowance")
		return "The deep stroke clips the wave and the number. Its label reads WRECK. For the first time the keeper's allowance fits the entry."
	end
	if id=="sDues" then return "Allowance sheet / One in four of ownerless wreck. Someone cut that classification over a named accession. The old number is still legible." end
end

local lids={
	sFirst="The first lid carries half a curve and the state furnace stamp. A saw tooth has left a little stair in the cut.",
	sMiddle="The second carries the bend of the same curve, the same furnace stamp and the other half of that stair.",
	sLast="The third has the top branch of the wave. Another state furnace stamp. The other branch runs off the edge.",
	sTorn="A torn strip at the low end fills the gap. The lower branch turns up beside a small household mark. This strip has no furnace stamp."
}
local function store(id,f,add,look)
	if id=="sStore" then
		look((f.firstLid and "Review" or "Trace").." the first lid.","sFirst","firstLid")
		look((f.middleLid and "Review" or "Trace").." the middle lid.","sMiddle","middleLid")
		look((f.lastLid and "Review" or "Trace").." the last lid.","sLast","lastLid")
		look((f.torn and "Review" or "Trace").." the torn strip at the low end.","sTorn","torn")
		if cargo(f) then add("Lay the four tracings over the instruction.","sCut") end
		return "The loose sheets reproduce three adjacent lids and a strip from an empty case. The stone fall is unstable. All four copies are within reach here."
	end
	if lids[id] then
		add("Return to the copies.","sStore")
		if cargo(f) then add("Lay the four tracings over the instruction.","sCut") end
		return lids[id]
	end
	if id=="sCut" then
		add("Line up the furnace stamps.","sGap")
		look("Fit the irregular cut through the wave.","sCases","cases")
		return "The instruction reads 'Cut the bronze bell across the sign. Four equal lots.' Try placing the copies edge to edge."
	end
	if id=="sGap" then
		add("Realign the copies.","sCut")
		return "Three neat stamps in a row. The wave breaks at the bend and the torn strip sticks out sideways."
	end
	if id=="sCases" then return "The wave runs straight through the join. Three parcels went to the state furnace. A fourth was addressed to a household. The seal on the dispatch copy predates the damage across it." end
end

local function pan(f,add,look)
	local mode,n=loadState(f)
	local left=({g=14,z=12,d=10})[mode]
	local right=n*3
	local high=left>right and "Dispatch rises." or left<right and "Receipt rises." or "Pans level."
	local note
	if mode=="g" then note="Receipt still includes the carrier. Weigh the bronze alone."
	elseif mode=="d" then note="Carrier deducted twice. Even four parcels disagree by two units. Zero the carrier once."
	elseif n<3 then note="Three furnace parcels are listed. Add them one at a time."
	elseif n==3 then note="All three furnace parcels. Three units of bronze still missing."
	else
		note="Three for the furnace and one more of equal weight."
		look("Record the weight of the missing parcel.","sBalanced","balance")
	end
	controls(f,add)
	add("Try the loose iron weight.","sIron")
	add("Have Q6-M line the loads up.","sDroid")
	return "Receipt "..left.."  /  dispatch "..right.." ("..n.." parcels). "..high.."\n"..note
end
local function scale(id,f,add,look)
	if id=="sScale" then
		look("Weigh the packed bronze.","sGross","packed")
		look("Weigh an empty carrier.","sEmpty","empty")
		if f.packed and f.empty then
			add("Set the two pans side by side.","sPan")
			add("Have Q6-M mark out the loads.","sDroid")
		end
		return "The field balance has two pans, receipt and dispatch. The store sent up four equal test loads and a loose iron weight.\nPacked "..(f.packed and "14" or "?").."  /  empty "..(f.empty and "2" or "?").."."
	end
	if id=="sGross" or id=="sEmpty" then
		add("Back to the scale.","sScale")
		if f.packed and f.empty then add("Compare the dispatch parcels.","sPan") end
		return id=="sGross" and "The packed bronze weighs fourteen units, carrier included." or "The empty carrier weighs two units. The handle is riveted on. Count it with the carrier."
	end
	if weighing(id) then return pan(f,add,look) end
	if id=="sIron" then
		add("Put the iron back on its own sheet.","sPan")
		return "The loose weight is marked IRON. The tongue has its own entry. Put it with the bronze and even a level balance would give a false account."
	end
	if id=="sDroid" then
		add("Slide the fourth block into the gap.","sFourth")
		add("Go back to my pans.","sPan")
		return "Q6-M takes a strip as long as the packed load and folds the empty carrier out of sight. Three equal blocks with furnace marks fit along it. One block's width is bare."
	end
	if id=="sFourth" then
		look("Copy the four marks onto the sheet.","sBalanced","balance")
		return "'The fourth fits exactly,' says Q6-M. 'I can tell you what it weighed. You will have to tell me where it went.' Your own pans are undisturbed."
	end
	if id=="sBalanced" then return "Balance sheet / Fourteen gross, two for the carrier, twelve bronze. Three state parcels of three account for nine. One parcel of three remains to be traced." end
end

local notes={theft="I suspect the keeper took it.",order="I suspect someone gave an order.",open="I cannot tell who ordered the cut."}
local function after(id,f,add)
	if id=="sFiled" then
		add("Make a private note.","sPrivate")
		add(f.reply and "Review Tavi's question." or "Call Tavi back.","sTavi")
		if f.reply then return "The sealed dispatch records a household delivery under a false classification. Neither the keeper nor the final destination of the bronze is named." end
		return "A named bell entered as ownerless wreck. One parcel in four went to the keeper's household under that entry.\nTavi: 'They cut right through the wave? Give me a moment. I'll call you back.'"
	end
	if id=="sPrivate" or id=="sSaved" then
		add("Personal theft.","sSaved","suspicion","theft")
		add("An order from above.","sSaved","suspicion","order")
		add("Leave it open.","sSaved","suspicion","open")
		return "Private margin / "..(notes[f.suspicion] or "Who gave the order?").."\nOnly the household mark and the false classification go into the finding."
	end
	if id=="sTavi" then
		if f.reply then add("Review our call.","sReply")
		else
			add("The iron was entered separately.","sReply","reply","separate")
			add("There is no record of its disposal.","sReply","reply","unknown")
		end
		return "Tavi: 'Sorry. I keep seeing the cut. Something I meant to ask you. Was there anything about the iron tongue?'"
	end
	if id=="sReply" then
		return f.reply=="separate" and "'A separate entry for the iron, then. At least I can tell the crew which sheet to look for.'"
			or "'No record of where it went. That's fair. I'll leave the space for it in the drawing.'"
	end
end
function K.page(k,id,f,add,look)
	local body
	if k=="dues" then body=rule(id,f,add,look)
	elseif k=="store" then body=store(id,f,add,look)
	elseif k=="scale" then body=scale(id,f,add,look) end
	if body then return body end
	if not K.ready(f) then return end
	if f.shortfall then return after(id,f,add) end
	if id=="sCompare" then
		add("Compare the keeper's household seal.","sHouse")
		add("Use the furnace mark.","sFurnace")
		return "Sera puts the strip beside the issue tally. A fourth parcel would account for all the missing bronze. Whose delivery mark is on it?"
	end
	if id=="sFurnace" then
		add("Try the private mark.","sCompare")
		return "The furnace mark fits the other three copies. This little mark has a roof over it."
	end
	if id=="sHouse" then
		add("A tomb robber took it later.","sRobber")
		add("The keeper stole the bell.","sKeeper")
		add("The household received a share as wreck.","sProof")
		return "The roof fits the household seal. Sera lays the four copies against the recut tally. 'How much of this could you swear to?'"
	end
	if id=="sRobber" or id=="sKeeper" then
		add("Narrow the finding.","sHouse")
		return id=="sRobber" and "The damage cuts across a sealed dispatch. The household parcel was already on its way."
			or "'Which keeper?' Sera tips the rule towards the light. Someone has planed the name panel flat. A household is as close as you can get."
	end
	if id=="sProof" then
		add("File the household delivery.","sFiled","shortfall")
		add("Leave the finding open.","ledgers")
		return "The rule allowed a quarter of ownerless wreck. Someone cut WRECK over a named accession. One quarter of the bronze went to the keeper's household. The person responsible remains unknown."
	end
end

return K
