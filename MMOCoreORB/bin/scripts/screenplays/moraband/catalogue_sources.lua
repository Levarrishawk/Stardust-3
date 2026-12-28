-- Read only filed work. Keep a public reference to each lesson, never a conversation transcript.
local Court=require("screenplays.moraband.ragnos_agreement")
local Water=require("screenplays.moraband.waste_water")
local A={}
local bex="Bex Delata, -1679, -686"
local omor="Omor Rikan, -1740, -669"
local reltha="Reltha Aiden, -1737, -669"
local orderly="Expedition Orderly, -1686, -696"
-- Search term, place, present-day signer, contact, and the approved exercise for each outcome.
A.order={"village","class","cave","watchers","house","ford","bird","bell","hord","sadow","ragnos","pall","bane","trade"}
A.cards={
	village={"Water delivery","Dreshdae","Village water desk","CT-212, -1715, -656 for Dreshdae",{
		bore={"Trace the delivery chit to the deep draw.","Tovan / Here is the quarry guarantee. Follow the stamp to the Ministry bore. Fold the addresses underneath."},
		cistern={"Follow the count on a delivery chit.","Miren / That stroke is a delivery to the local cistern. We can count cups without counting doors."},
		chit={"Turn up the delivery count.","The village kept the count. Household particulars stay folded under."}}},
	class={"Teaching","Last Class","Omor",omor,{
		bench={"Turn the bench over.","Omor / Run your finger along the worn rail. It goes out. Leave all eight places in the drawing. I can show a way out. I can't tell you who took it."}}},
	cave={"Animal counting","Shyrack Cave","Survey desk",orderly,{
		hunt={"Match the forefoot to the sheltered plate.","Hunt on file. The sheltered plate carries a second print. Counting the fallen gives us no last animal."},
		protect={"Tilt the sheltered plate to meet the forefoot.","Permit withdrawn. See where the toes spread? Leave the bearings off the card."},
		plate={"Compare the sheltered plate with the forefoot.","Two prints can belong to one animal. Keep the bearings out."}}},
	watchers={"Door carrying","Three Watchers","Nemi",bex,{
		doorway={"Try the catch on the third patch.","Nemi / Hear the latch? Now try to get your fingers under it. Someone carried it up here before it could open."},
		carrier={"Spread the poles to fit the sockets.","Nemi / How heavy is a door? Lift the two poles together. The cutting yard made those fittings for us."}}},
	house={"Setting the table","House of Silence","House custodian",reltha,{
		bowl={"Move the second bowl into reach.","The copy stops at the ring on the table. A hand could reach it from either seat. Leave the place for a reply empty."}}},
	ford={"Baking","Red Ford","Conservation", "Iri Dast, Receiving 05 via -1753, -681",{
		seal={"Pass a teaching loaf back along the line.","The city oven supplied it. The lesson ends at the seal."},
		study={"Trace the study loaf to the oven.","The city oven. You may reverse the exercise here in private. We keep the witness number off the glass."},
		destroy={"Turn over Holl's copy.","Holl marked the city oven here. This is his copy. The original was destroyed."}}},
	bird={"Training the next shift","XoXaan","Seln",orderly,{
		loan={"Fold the corrected hinge drawing.","Seln / The bird went with Ves. My sheet catches on the hinge just where the next shift must lift."},
		lesson={"Pass an empty glove behind the screen.","Seln / I put the trainee there. She can see the glove change hands before she has to take it."}}},
	bell={"Answering the bell","Sith Reliquary","Low Quay",bex,{
		bell={"Strike the teaching bell once.","Tavi / We commissioned a replacement. The claim is closed. Put that on the card before somebody tries to pay us twice."},
		open={"Lay the impression beside the gap.","Tavi / No bell to answer. The original is missing. The claim stays open."}}},
	hord={"Load bearing","Tulak Hord","Drill instructor","Taelan Delar, -1682, -686",{
		drop={"Release the practice strap.","The weight drops clear. We teach that release now. Keep our drill separate from the inscription."},
		relief={"Call up a relief bearer.","The spare takes the strap. That was our decision in the drill. The carving gives no such order."}}},
	sadow={"Operating the sky","Naga Sadow","Vessa","Bray Terex, -1707, -668",{
		audience={"Let the departure finish without interruption.","Vessa / Let them watch it go before I show them the cord."},
		operators={"Stand behind the screen and pull cord four.","Vessa / That's my cue. Send them round the front for the departure now."}}},
	ragnos={"Relieving the watch","Marka Ragnos","Court desk",bex,{
		escort={"Move six off duty in pairs. Recall the escorts.","The witnessed agreement holds the grain under guard for three days while the escorts relieve the watch."},
		north={"Move six off duty in pairs. Read the timetable.","The northern keepers are due in three days. Paid cover until they arrive. The grain keeps its escort."}}},
	pall={"Street building","Ajunta Pall","Dessa",omor,{}},
	bane={"Copying","Darth Bane","Methods",reltha,{
		pass={"Lay Orla's modern copy over the stencil.","Orla Dask / Seven leaves. Count the nicks. Then count the knives."},
		edit={"Set the corrected order above the dispatch.","Sula Brell / The correction is mine. Leave the handler's box covered."}}},
	trade={"Packing","Antiquities Trade","Receiving","Freight Loader, -1722, -656",{
		repository={"Fit the cast to the reversible mount.","The original stays here. Pass the cast along the line and feel where the lid would catch."},
		yard={"Put the measured cast by the loan chit.","Tovan has the original under K-47. The cast fits our packing recess. Leave the loan in force."}}}
}
for _,walk in ipairs({"mill","kiln"}) do
	for _,title in ipairs({"later","tradition"}) do
		A.cards.pall[5][walk..title]={"Turn "..(walk=="mill" and "the mill" or "Kiln Row").." toward the visitor.",
			"Dessa / Walk it both ways before you read the title. "..(title=="later" and "A later assertion of precedence." or "An earlier tradition, possibly renewed here.")}
	end
end

local function one(v,a,b,c)
	if v==a or v==b or v==c then return v end
end

-- Match CT's main decisions, excluding independent work. A Trade hold is only a receipt.
function A.sources(p)
	local function read(story,k)
		return readScreenPlayData(p,"Moraband"..story,k)
	end
	local f={reports={},count=0}
	local t=f.reports
	if read("Ministry","stage")=="7" then f.valley=one(read("Ministry","ending"),"seal","release") end
	if read("Dreshdae","filled")=="1" then t.village=one(read("Dreshdae","agreement"),"bore","cistern") or "chit" end
	if read("Academy","filed")=="1" then t.class="bench" end
	if read("Cave","filed")=="1" then t.cave=one(read("Cave","order"),"hunt","protect") or "plate" end
	t.watchers=one(read("Watchers","filed"),"doorway","carrier")
	if read("House","returned")=="1" then t.house="bowl" end
	t.ford=one(read("Repository","disposition"),"seal","study","destroy")
	t.bird=one(read("XoXaan","handover"),"loan","lesson")
	t.bell=one(read("Reliquary","settlement"),"bell","open")
	t.hord=one(read("Hord","taught"),"drop","relief")
	t.sadow=one(read("Sadow","showing"),"audience","operators")
	if read("Ragnos","interval")=="1" then
		local court=Court.load(setmetatable({},{__index=function(_,k)
			local v=read("Ragnos",k)
			if v~="" then return v end
		end}),false)
		if court.filed then t.ragnos=court.second end
	end
	if MorabandPall and MorabandPall:completed(p) then
		t.pall=read("Pall","display")..read("Pall","title")
	end
	f.paper="blank"
	if MorabandBane then
		local proof,cap=MorabandBane:catalogue(p)
		if one(proof,"pass","edit") and one(cap,"reader","repair") then
			t.bane=proof
			f.paper=proof..cap
		end
	end
	f.cargo="sample"
	if MorabandTrade then
		local lot=MorabandTrade:catalogue(p)
		if lot then
			t.trade=lot.custody
			f.lot=lot
			f.cargo=lot.proof.."-"..lot.custody.."-"..lot.witness
		elseif MorabandTrade:completed(p) then f.cargo="hold" end
	end
	if MorabandWaste and MorabandWaste:ranger(p) then
		local plan,caller,line=MorabandWaste:catalogue(p)
		if one(plan,"pan","escort") and one(caller,"isha","harl") and line then
			f.field=plan.."-"..caller
			f.line=line
		end
	end
	for _,k in ipairs(A.order) do
		if A.cards[k][5][t[k]] then f.count=f.count+1 else t[k]=nil end
	end
	f.eligible=f.valley and f.count>=2
	return f
end

local permissions={
	blank={stencil=true}, pass={demo=true,extract=true}, edit={masked=true,teach=true}
}
local function validCargo(code)
	if code=="hold" or code=="sample" then return code end
	local a,b,c=code:match("^(%a+)%-(%a+)%-(%a+)$")
	if one(a,"price","instruction","felt") and one(b,"yard","repository") and one(c,"carrier","packer") then return b end
end

-- Validate every link. A signed correction freezes only its approved public identifiers.
local function review(f,get,frozen)
	local r={guide=one(get("guide"),"field","off") or "desk",revision=get("revision")}
	r.reviewJob=get("reviewJob")=="1" and (frozen or f.eligible)
	r.left=get("left")=="dispatch"
	r.right=get("right")=="K"
	r.split=r.reviewJob and r.left and r.right and get("split")=="two"
	if not r.split then return r end
	local p=get("paper")
	local proof,cap
	if p=="blank" then proof="blank" else proof,cap=p:sub(1,4),p:sub(5) end
	if p=="blank" or one(proof,"pass","edit") and one(cap,"reader","repair") then
		if frozen or p==f.paper or p=="blank" and get("permission")=="stencil" then
			r.paper=p
			r.proof=proof
			r.cap=cap
			r.handler=get("handler")==p
			r.deposed=r.handler and get("deposed")==p
			r.readback=r.deposed and get("readback")==p
			local permission=get("permission")
			if r.handler and permissions[r.proof][permission] and (permission~="teach" or r.readback) then
				r.sheet=p.."/"..permission
				r.permission=permission
			end
		end
	end
	local c=get("cargo")
	local shelf=validCargo(c)
	if shelf and (frozen or c==f.cargo or get("limit")==c and (c=="sample" or c=="hold" and f.lot)) then
		r.cargo=c
		r.shelf=shelf
		if c==f.cargo then r.lot=f.lot end
		r.turned=get("turned")==c
		if r.turned and get("limit")==c then r.freight=c end
	end
	r.shut=get("shut")=="rim"
	r.open=get("open")=="lower"
	r.tested=r.shut and r.open
	local source=get("source")
	local plan,caller=source:match("^(%l+)%-(%l+)$")
	if source=="bench" or one(plan,"pan","escort") and one(caller,"isha","harl") and (frozen or source==f.field) then
		r.source=source
		if source~="bench" then r.line=Water.testimony({home=true,plan=plan,caller=caller}) end
	end
	r.label=one(get("label"),"history","remove")
	r.water=r.sheet and r.freight and r.tested and r.source and r.label and source.."/"..r.label
	local valley=one(get("valley"),"seal","release")
	if valley and (frozen or valley==f.valley) then
		r.valley=valley
		r.road=get("road")==valley
		local k,v=get("report"),get("lesson")
		local card=A.cards[k]
		if r.road and card and card[5][v] and (frozen or f.reports[k]==v) then
			r.report,r.lesson=k,v
			r.term=valley.."/"..k.."/"..v
			r.place=get("place")==r.term
			r.consent=r.place and get("consent")==r.term
			r.heading=r.water and r.consent and r.term
		end
	end
	if r.heading then
		r.manifest=table.concat({r.sheet,r.freight,r.water,r.heading},"|")
		r.answer=get("answer")==r.manifest
		r.corrected=r.answer and get("corrected")==r.manifest
	end
	return r
end

function A.read(p,get)
	-- Once filed, loss of a specialist skill cannot recall the signed field extract.
	if get("corrected")~="" then
		local signed=review({},get,true)
		if signed.corrected then
			-- Retrieve only the same public packet, never a later, different witness.
			if signed.shelf=="repository" or signed.shelf=="yard" then
				local lot=MorabandTrade and MorabandTrade:catalogue(p)
				if lot and lot.proof.."-"..lot.custody.."-"..lot.witness==signed.cargo then signed.lot=lot end
			end
			return signed
		end
	end
	local f=A.sources(p)
	local r=review(f,get,false)
	r.live=f
	return r
end
return A
