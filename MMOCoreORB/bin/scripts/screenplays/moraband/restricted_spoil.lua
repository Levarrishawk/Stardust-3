-- The Spoil Line. All movements of the carrier bench belong to the caller.
local P={}
local function relay(k) return k=="ct" or k=="dera" or k=="A" or k=="marda" end
function P.station(k)
	return relay(k) or k=="C" or k=="D" or k=="ista"
end
function P.offer(k) return relay(k) end

local cars={
	H={name="New handle",frame=0,flag="The bright handle has sprung all the way back. The return cam punched a circle.",bed="empty",shoe="18",scale="Bed clean. Frame and shoe 18 kg. Tare 18 kg. The shoe balances level."},
	L={name="Scalloped patch",frame=1,flag="A curl of new paint runs down the side. A manual reset tag hangs from the lever.",bed="empty",shoe="20",scale="Bed clean. Frame and shoe 20 kg. Tare 18 kg. Two kilos pull down on the removable shoe."},
	B={name="Diagonal bar",frame=2,flag="The tip flag is still up. The ram stopped with a bed full of red stone.",bed="loaded",shoe="18",scale="Red stone still aboard. With the load isolated the frame and shoe balance at the 18 kg tare."}
}
local function valid(s)
	local seen={}
	for i=1,#s do
		local c=s:sub(i,i)
		if not cars[c] or seen[c] then return false end
		seen[c]=true
	end
	return true
end
local function lead(f)
	if f.authority=="private" then return "Ralo called it Limpet. Look for scallops in the paint." end
	return "Signed return / Tare 18 kg. Empty at 20 kg after the stop."
end

-- Freeze only the public disposition when Marda issues the work ticket.
local function method(p)
	local function filed(k) return readScreenPlayData(p,"MorabandRepository",k) end
	local v=filed("disposition")
	if (v=="seal" or v=="study" or v=="destroy") and filed("revisions")=="1" and filed("custody")=="1"
		and filed("heard")=="1" and filed("findingFiled")=="1" then return v end
	return "gauge"
end

-- The proof is cumulative. A fresh reading invalidates every later step, but
-- the bed and balance can be checked in either order on any of the three cars.
local chain={
	{"weight","L/2"},{"prop","bed"},{"slack","shoe"},{"pin","free"},{"neck62","three/62"},
	{"seal62"},{"recovered","intact/62"},{"heel62","left"},{"peg62","morning"},
	{"spot62","ear"},{"account62","twice"},{"told62","custody"},{"placed","ear/62"}
}
local function proof(step,f)
	return step[2] or f.sealMethod
end

function P.read(f,get)
	if not f.authority then return end
	f.spoilPaid=get("paidSpoil")=="10000"
	local m=get("sealMethod")
	f.spoilJob=get("spoilJob")==f.authority and (m=="seal" or m=="study" or m=="destroy" or m=="gauge")
	if not f.spoilJob then return end
	f.sealMethod=m
	f.loads=get("loads")=="auto/hand/full"
	if not f.loads then return end
	local line=get("lineup")
	f.lineup=valid(line) and line or ""
	f.order=f.lineup=="HLB" and get("order")=="HLB"
	if not f.order then return end
	f.checked=true
	for c,car in pairs(cars) do
		for _,part in ipairs({"bed","shoe"}) do
			local key=part..c
			f[key]=get(key)==car[part]
			if not f[key] then f.checked=false end
		end
	end
	if not f.checked then return end
	for _,step in ipairs(chain) do
		local key=step[1]
		if get(key)~=proof(step,f) then return end
		f[key]=true
	end
end

function P.prepare(p,f,c,clear)
	if c.spoilJob then
		if not f.authority or f.spoilJob or c.spoilJob~=f.authority then return false end
		c.sealMethod=method(p)
	end
	if c.placed and (not f.told62 or f.placed or c.placed~="ear/62") then return false end
	local reset=c.detail or c.authority or c.spoilJob
	if reset then clear("spoilJob") clear("sealMethod") clear("loads") end
	if reset or c.loads then clear("lineup") end
	if reset or c.loads or c.lineup then clear("order") end
	reset=reset or c.loads or c.lineup or c.order
	local invalidate=reset
	for code in pairs(cars) do
		if reset then clear("bed"..code) clear("shoe"..code) end
		if c["bed"..code] or c["shoe"..code] then invalidate=true end
	end
	for _,step in ipairs(chain) do
		local k=step[1]
		if invalidate then clear(k) end
		if c[k] then invalidate=true end
	end
	return true
end

function P.destination(f)
	if not f.loads then return "D" end
	if not f.recovered then return "C" end
	if not f.spot62 then return "D" end
	return "ista"
end

local function nextStep(f)
	if not f.loads then return "D / Take the last three movements off the lamp repeater." end
	if not f.order then return "C / Match the three tip flags to the repeater." end
	if not f.weight then return "C / Inspect each bed and its balance separately." end
	if not f.pin then return "C / Free the pin on the heavy shoe." end
	if not f.recovered then return "C / Match the sleeve to the stub before breaking the seal." end
	if not f.spot62 then return "D / Rebuild the original plate at the lamp trestle." end
	return "Call Ista privately or speak to her at the brake flag."
end

local repeater="First / Complete tip. Automatic return.\nNext / Tip closed by hand.\nLast / Stopped under load."
local function queue(line)
	local names={}
	for i=1,3 do
		local car=cars[line:sub(i,i)]
		names[i]=car and car.name or "___"
	end
	return table.concat(names,"  >  ")
end

local function yard(id,f,add,back)
	if not f.order then
		local line=f.lineup
		if id=="tipLine" then
			for _,code in ipairs({"B","L","H"}) do
				if not line:find(code,1,true) then add("Inspect the flag - "..cars[code].name..".","tipFlag"..code) end
			end
			if #line==3 then add("Run the repeater against the line.","tipRun") end
			if #line>0 then add("Roll the last carrier back out.","tipLine",{lineup=line:sub(1,-2)}) end
			return back(repeater.."\n\n"..queue(line).."\n\n"..lead(f))
		elseif id=="tipRun" and #line==3 then
			if line=="HLB" then
				add("Lock the departure order.","spoil",{order=line})
				return back("The new handle trips the return. A fitter shuts the patched lever by hand. The barred bed stops high. All three teeth fall into place.")
			end
			local i=line:sub(1,1)=="H" and 2 or 1
			local car=cars[line:sub(i,i)]
			add("Inspect the line again.","tipLine")
			return back((i==1 and "First slot needs an automatic return. " or "Second slot needs a hand reset. ")..car.flag,car.frame)
		end
		local code=id:match("^tipFlag([HLB])$")
		if code and #line<3 and not line:find(code,1,true) then
			local car=cars[code]
			add("Roll into slot "..(#line+1)..".","tipLine",{lineup=line..code})
			add("Leave it in the siding.","tipLine")
			return back(car.flag.."\n\n"..lead(f),car.frame)
		end
		return
	end
	if not f.weight then
		if id=="tipScale" then
			for _,c in ipairs({"L","H","B"}) do
				local a=f["bed"..c] and "bed" or "-"
				local b=f["shoe"..c] and "balance" or "-"
				add(cars[c].name.." / "..a.." / "..b,"tipCar"..c)
			end
			if f.checked then add("Locate the extra weight.","tipFind") end
			return back(lead(f).."\n\nCheck the beds and balance shoes independently. The hoist can isolate a full bed without tipping it.")
		end
		local key=id:match("^tipCar([HLB])$")
		if key then
			local car=cars[key]
			local bed,shoe="bed"..key,"shoe"..key
			if not f[bed] then add("Look over the lip.","tipCar"..key,{[bed]=car.bed}) end
			if not f[shoe] then add("Weigh the frame. Check the balance.","tipCar"..key,{[shoe]=car.shoe}) end
			add("Back to the scales.","tipScale")
			local text=f[bed] and (car.bed=="loaded" and "Red stone up to the bar." or "Nothing in the bed but grit.") or "Bed unchecked."
			local scale=f[shoe] and car.scale or "Balance unchecked."
			return back(car.name.." / "..text.."\n\n"..scale,car.frame)
		end
		if id=="tipFind" and f.checked then
			add("Under the stones in the barred carrier.","tipStone")
			add("In the patched carrier's balance shoe.","spoil",{weight="L/2"})
			add("Inside the replacement handle.","tipHandle")
			add("Check the machines again.","tipScale")
			return back("New handle / Empty. 18 kg.\nPatch / Empty. 20 kg. Shoe pulls low.\nBar / Loaded. 18 kg clear of stone.\n\nEach frame is marked 18 kg. Where did the two extra kilos go?")
		elseif (id=="tipStone" or id=="tipHandle") and f.checked then
			add("Compare the readings again.","tipFind")
			return back(id=="tipStone" and "The hoist takes the stone. The needle settles exactly on tare." or "The handle is solid. Its frame balances exactly at tare.")
		end
	end
end


local checks={
	gauge={"Request Q6-M's calibration sleeve.","Q6-M / 'Turn the sample ring. Two halves of a crescent cross the seam. If you part the sleeve, what happens to the cut?'", "It breaks across the seam.","It stays on the lid."},
	seal={"Ask Nul to certify the sleeve in place.","Nul / 'Remember sealing the Red Ford original? I can witness the same here. Follow the scratch from the cap to the felt. Can either edge have turned?'", "No. Certify the continuous scratch.","Yes. The cap turns freely."},
	study={"Try a practice seal from the study bench.","The fitter stamps a test strip as she did for the study impression. When you turn the cap, the crescent splits. On 62 its tips meet. Which can you certify?", "The sleeve with the unbroken crescent.","The opened practice sleeve."},
	destroy={"Challenge the weight with Holl's example.","Holl / 'After Red Ford I weighed the mould as well as the thing I broke. A copy can weigh two kilos. Show me what the mould can't give you.'", "One cut continuing onto the original sleeve.","The reading on the scales."}
}

local function recovery(id,f,add,back)
	if not f.pin then
		if id=="tipBench" then
			if not f.prop then add("Seat the bed on the prop.","tipBench",{prop="bed"}) end
			if not f.slack then
				if f.prop then add("Wind the shoe onto its rest.","tipBench",{slack="shoe"})
				else add("Wind the shoe onto its rest.","tipBind") end
			end
			if f.slack then add("Slide the pin out.","spoil",{pin="free"})
			else add("Try the pin.","tipBind") end
			local state=f.slack and "The shoe is resting on the stop. Daylight shows round the pin." or f.prop and "Bed supported. The shoe still hangs on the pin." or "The bed leans on the linkage. The pin is under load."
			return back("Patched carrier / "..state,3)
		elseif id=="tipBind" then
			add("Return to the bench.","tipBench")
			return back(f.prop and "The pin turns a fraction, then bites. The shoe needs its own rest." or "The safety dog catches. The empty bed is still pushing the linkage. Set the prop first.",3)
		end
		return
	end
	local check=checks[f.sealMethod]
	if id=="tipSleeve" then
		if not f.neck62 then
			add("Match the three ribs and the cut-out 62.","tipSleeve",{neck62="three/62"})
			add("Use the 61 return ticket.","tipTicket")
			return back("The shoe slides off. A felt sleeve lies inside.\n\nThree ribs. The cut-out under your thumb reads 62. The stub carries a crescent with a nick on the lower edge.",4)
		elseif not f.seal62 then
			add(check[1],"tipTest")
			return back("Neck matched. The nick on the stub fits the bottom of the crescent. A fine scratch crosses the cap and the felt. Leave it closed until the check is witnessed.",4)
		end
		add("Read the authority to open.","tipPermit")
		return back("62 / Three ribs. Unbroken crescent. Nick matched to the stub. Nul records the condition of the sleeve before opening.",4)
	elseif id=="tipTicket" and not f.neck62 then
		add("Feel the neck again.","tipSleeve")
		return back("Iri / 'That claim is for a pair of boots. Try the afternoon dispatch stub.'")
	elseif id=="tipTest" and f.neck62 and not f.seal62 then
		add(check[3],"tipSleeve",{seal62=f.sealMethod})
		add(check[4],"tipCopy")
		return back(check[2],4)
	elseif id=="tipCopy" and f.neck62 and not f.seal62 then
		add("Repeat the check.","tipTest")
		return back("The two ends of the scratch would move apart on opening. The weight alone would tell you nothing about the seal.")
	elseif id=="tipPermit" and f.seal62 then
		add("Witness the opening and retain the full negative.","spoil",{recovered="intact/62"})
		add("Leave the sleeve sealed for now.","tipSleeve")
		return back("Nul / 'Ministry recovery warrant, packet 62. Open for comparison in my presence. Preserve both readings, the statement and the full plate. I can swear how it came out of that shoe. I can't swear who put it in.'")
	end
end

local function survey(id,f,add,back)
	if id=="tipPlate" then
		if not f.heel62 then
			add("Turn the left rubbing until both squares straddle the crack.","tipPlate",{heel62="left"})
			add("Use the clean edge of the right heel.","tipMirror")
			return back("Marda's print ends at the crack. The sleeve holds the missing edge of the negative. Two square pits cross the break. A small round pit lies behind them.\n\nLeft boot / Two square nails and one round repair.",5)
		elseif not f.peg62 then
			add("Align the single-band peg with the morning survey.","tipPlate",{peg62="morning"})
			add("Use the deeper afternoon cut.","tipLate")
			return back("The round repair settles behind the two nails. At the edge of the plate a peg has one pale band. The morning section shows one band above the clay. The afternoon drawing shows two.",6)
		end
		add("At the booth door.","tipWrongSpot")
		add("Beside the hole under the hound's ear.","tipLocate")
		add("On the spoil ramp.","tipWrongSpot")
		return back("The peg lines up. The heel rests beside a dark hole below the ear of a fired-clay hound. Above it the lip is still intact.\n\nWhere was Tavil when he answered?",7)
	elseif id=="tipMirror" or id=="tipLate" or id=="tipWrongSpot" then
		add("Set the plate back under the lamp.","tipPlate")
		local why=id=="tipMirror" and "The clean heel leaves all three pits uncovered." or id=="tipLate" and "The second band would already be visible. Marda took this before clearing the lip." or "Both surface sites lie above the depth peg. Trace the edge below the ear."
		return back(why)
	elseif id=="tipLocate" and f.peg62 then
		add("File the position. Keep the witness off the public copy.","spoil",{spot62="ear"})
		return back("Marda / 'I took that just before we cleared the lip. Look where he had his ear.'\n\nThe photograph puts Tavil at the opening on the first shift. It cannot tell you what made the sound.",7)
	end
end

local function statement(id,f,add,back)
	if id=="tipNote" then
		add("Keep her statement on the private circuit.","spoil",{account62="twice"})
		return back("62 / Ista Vern, afternoon shift\n\n'I heard my name twice down there. First it went Renn, then Vern, with a V. I could hear her getting cross with the droid. Then the horn gave it out clean. Vern to the cage. When I got up I made her read both slips to me.'")
	elseif id=="tipCall" and f.account62 then
		add("Tell Ista where the boots came from.","tipTruth")
		add("Ask her to run the lift first.","tipRefuse")
		local source=f.authority=="private" and "You tell her Ralo hid her report after seeing Tavil taken. 'He could have asked me.'" or "You read her the weigh guard's figures. 'Then my report never went down the tip.'"
		return back(source.."\n\nIsta / 'His boots are back in Receiving. Where's Tavil?'")
	elseif id=="tipRefuse" and f.account62 then
		add("Answer her question.","tipTruth")
		return back("Ista / 'No. You know what happened to the last man who put his head down there. I want to know too.'")
	elseif id=="tipTruth" and f.account62 then
		add("Tell her what the custody record proves.","tipAnswer",{told62="custody"})
		return back("The examiner took Tavil for questioning after he answered. He was alive when he signed for a meal. His boots went on ahead. No one here has a release order.")
	elseif id=="tipAnswer" and f.told62 then
		add("Confirm the position and close the recovery.","tipFiled",{placed="ear/62"})
		add("Leave the finding open.","spoil")
		return back("Ista takes the brake flag off her belt.\n\n'I'll work the lift for a test. First I'd like to hear what he heard. From up here.'\n\nFile the position and collect 10,000 credits? Her statement stays sealed. No descent has been authorised.")
	end
end


function P.page(k,id,f)
	if not f.authority or f.paused or not P.station(k) then return end
	local rows={}
	local function add(label,target,c) rows[#rows+1]={label,target,c} end
	local function back(text,frame)
		add("Back to the field circuit.","spoil")
		return text,rows,frame
	end
	if not f.spoilJob then
		if id~="tipOffer" or not relay(k) then return end
		add("Accept Marda's recovery ticket.","spoil",{spoilJob=f.authority})
		add("Leave the carriers where they are.","exit")
		return "Marda / 'We tipped twenty loads yesterday. You'll be lucky if you find the right hill.'\n\n"..lead(f).."\n\nTry the retired carriers before you start digging. Read the lamp repeater at D first. The desk and shift board carry the field circuit. Recovery fee of 10,000 credits.",rows
	end
	local all=relay(k)
	local target=P.destination(f)
	local here=all or k==target
	if id=="spoil" then
		if f.placed then
			add("Review the recovery.","tipFiled")
		elseif here then
			if not f.loads then add("Read the last three movements.","tipLoads")
			elseif not f.order then add("Rebuild the departure order.","tipLine")
			elseif not f.weight then add("Inspect the carriers.","tipScale")
			elseif not f.pin then add("Work the balance shoe.","tipBench")
			elseif not f.recovered then add("Examine the sleeve.","tipSleeve")
			elseif not f.spot62 then add("Fit the negative to the survey.","tipPlate")
			elseif not f.account62 then add("Read the second account.","tipNote")
			elseif not f.told62 then add("Put Ista on the private line.","tipCall")
			else add("Return to Ista's reply.","tipAnswer") end
		end
		if f.spot62 then add("Review the matched plate.","tipView") end
		if k=="ct" or k=="dera" then add("Review the interview lines.","rooms") end
		if not f.placed then add("Directions and waypoint.","tipRoute") end
		add("Disconnect.","exit")
		local status=f.placed and "Position filed. The field plate is available for review." or nextStep(f)
		if not f.placed and not here then status=status.."\n\nUse A or either Outpost desk for the full circuit." end
		return status.."\n\n"..lead(f),rows
	elseif id=="tipRoute" and not f.placed then
		add("Field - mark the next station.","spoil",{guide="field"})
		add("Desk - mark Dera Salk.","spoil",{guide="desk"})
		add("Off - remove this marker.","spoil",{guide="off"})
		return back("D / Lamp trestle -1750, -870\nC / Spoil ramp -1775, -881\nBrake flag -1722, -892\n\nFull circuit / A at -1790, -772, Dera at -1733, -669 or CT-212 at -1715, -656.\nWaypoint / "..f.guide)
	elseif id=="tipView" and f.spot62 then
		return back("Morning cut / Single band. Two square nails and one round repair. The print lies beside the opening under the hound's ear.",7)
	elseif f.placed then
		if id=="tipFiled" then
			local fee=f.spoilPaid and "10,000 credits deposited." or "10,000 credits due. Make room in the bank and see Dera or CT-212."
			return back("Dera / 'So the hill's innocent. I have a field seal, a photograph and a hole in a wall. I still need to know how a man at the bottom of a cut heard the draft list.'\n\nIsta has offered to work the lift from the rim.\n\n"..fee)
		end
	elseif here then
		if not f.loads then
			if id=="tipLoads" then
				add("Take the strip to the ramp.","spoil",{loads="auto/hand/full"})
				return back("Lamp repeater / Last three departures\n\n"..repeater.."\n\nMarda / 'The stamp's on the lever. Follow the flags, not the order I parked them in.'")
			end
		elseif not f.weight then return yard(id,f,add,back)
		elseif not f.recovered then return recovery(id,f,add,back)
		elseif not f.spot62 then return survey(id,f,add,back)
		else return statement(id,f,add,back) end
	end
end

return P
