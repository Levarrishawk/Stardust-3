-- Restricted Material. The prior landing is evidence, never a choice at the hearing.
local M={}
function M.desk(k) return k=="ct" or k=="dera" end
function M.station(k) return M.desk(k) or k=="nul" or k=="iri" or k=="q6" end
local rulings={
	name={text="Enter Ralo Veyr as the custodian of packet 62.",cost="Tavil returns under observation. Ralo loses his placement and faces disciplinary review.",recipient="Tavil Renn",slip="The other consignment was collected in person."},
	seal={text="Seal the source of packet 62 with Intelligence.",cost="Ralo keeps his placement. Tavil goes offworld for examination with no release date.",recipient="the bonded driver",slip="The other consignment has gone on ahead."}
}
local sites={
	black={ista="Ista is in Inquisitorius custody. The examiner has sealed the chamber. The Ministry key has been surrendered.",
		name={"An Exchange","Tavil bends over the counter. 'Could you give me the left one first? There's a stone in the other.' He stops with one lace pulled tight. Under the counter is another pair. 'That's her green stitching. Where's Ista?'","A boot knocks on the floor. You hear a stone roll under the door. Then Tavil asks about a pair with green stitching."},
		seal={"Two Tickets","The driver lifts the sack. 'Two pairs going the same way. Put them in together?' Nul holds out a second ticket. 'Two people. Sign twice.'","The driver asks about a single sack. Nul tears one receipt off the roll. After a pause he tears off another."}},
	grey={ista="Ista left aboard the survey tender. Her crew has no address. Intelligence is listening to calls through the passage.",
		name={"No Forwarding Address","'Left one first, please. There's a stone in the other.' Tavil looks past the empty driver's stool. 'Where do I send her tools?' Dera takes the roll from him. 'Leave those with me.'","Tavil asks for an address. You hear the clink of spanners passing across the counter. Dera says she'll see to it."},
		seal={"On Assignment","Ralo signs the bonded docket. He checks the knot on Tavil's sack. On his slate, below the offworld departure time, somebody has already written in the next voice test.","Ralo asks the desk to shift the next voice test back an hour. He still has to take the boots to the transport."}},
	ochre={ista="Ista and the crew remain under local inquiry. The trench has been filled. Eleth kept the section and Drail's objection.",
		name={"Day Shift","'Left one first. There's a stone in the other.' Ista tips it out and helps Tavil lace the boot. They go to the same inquiry. By the time they reach the hall, a new driver has answered to Ralo's number.","You hear Ista tell Tavil to lift his heel. Two sets of steps go past. A stranger answers to Ralo's number."},
		seal={"Held Locally","'Wait.' Ista slips the lift from Tavil's spare boot into the parcel. 'He'll wear the first one through.' She signs for a shovel on her way back to the trench.","Paper crackles as Ista asks the driver to put the spare lift in with the boots. A shovel scrapes the wall on her way out."}}
}
local chain={
	{"packet61","jaw"},{"packet62","carrier"},{"packet63","test"},{"soundPath","both"},{"sequence","bounded"},
	{"standard","named"},{"objection","private"},{"answer","heard"},{"terms","report"}
}
local function mark(f) return f.testStamp.."/"..f.landing end
local function proof(f,key) return mark(f).."/"..key end
function M.read(f,get)
	if not sites[f.landing] then return end
	f.hearingJob=get("hearingJob")==mark(f)
	if not f.hearingJob then return end
	for _,step in ipairs(chain) do
		if get(step[1])~=step[2] then return end
		f[step[1]]=true
	end
	local key=get("closing")
	if not rulings[key] then return end
	f.closing=key
	if get("costs")~=proof(f,key) then return end
	f.costs=true
	if get("signature")~=proof(f,key) then return end
	f.signature=key
	if get("returned")~=proof(f,key).."/boots" then return end
	f.returned=true
	f.fee=get("paidMaterial")=="10000"
	f.bonus=get("paidWarrant")=="25000"
	f.issued=get("pieceHound")~=""
end
function M.prepare(f,c,clear)
	if c.hearingJob and (not f.landing or f.hearingJob or c.hearingJob~=mark(f)) then return false end
	if c.closing and (not f.terms or f.signature or not rulings[c.closing]) then return false end
	if c.costs and (not f.closing or f.signature or c.costs~=proof(f,f.closing)) then return false end
	if c.signature and (not f.costs or f.signature or c.signature~=proof(f,f.closing)) then return false end
	if c.returned and (not f.signature or f.returned or c.returned~=proof(f,f.signature).."/boots") then return false end
	local changed=c.detail or c.landing or c.hearingJob
	if changed then clear("hearingJob") end
	local function invalidate(k)
		if changed then clear(k) end
		if c[k] then changed=true end
	end
	for _,step in ipairs(chain) do invalidate(step[1]) end
	for _,key in ipairs({"closing","costs","signature","returned"}) do invalidate(key) end
	return true
end

local function sequence(id,f,add,back)
	if id=="matFile" then
		if not f.packet61 then
			add("61 - the jaw took a named respondent's report.","material",{packet61="jaw"})
			add("61 - the driver hid the cylinder.","matTeeth")
			return back("Nul turns the boot over. 'Start with the morning watch. What happened to 61?'\n\nMarda's stub names Renn. Two hooked teeth bit into the neck.")
		elseif not f.packet62 then
			add("62 - Drail took the photograph.","matAir")
			add("62 - the courier diverted it before the fork.","material",{packet62="carrier"})
			return back("Afternoon / Ista's two readings and the uncropped plate. An intact seal. The retired carrier weighed two kilos over tare. Who took the report off the road?")
		elseif not f.packet63 then
			add("63 - another cutter answered in person.","matSample")
			add("63 - a recorded test, collected under KX-8.","material",{packet63="test"})
			local view=f.lookout=="C" and "You saw the crossed strap. The instrument registered the jaw." or "You saw the receiving jaw. The fixed scale recorded the empty cradle."
			return back("Next shift / "..view..(f.tail=="driver" and " Nul witnessed the order." or " Drail gave you the order number.").."\n\nWhose voice went on 63?")
		elseif not f.soundPath then
			add("The horn broadcast the first list.","matHorn")
			add("The open passage carried speech both ways.","material",{soundPath="both"})
			return back("Drail / 'Renn answers. The horn calls Vern. Show me how.'\n\nThe draft reached the ear with the horn off. Felt left only the footfalls. The booth received the return call.")
		else
			add("The makers intended to give orders from above.","matAge")
			add("The print places him there. First use is unknown.","matDates",{sequence="bounded"})
			return back("Nul / 'Two squares. One round repair. Left heel beside the opening. What exactly does that establish?'")
		end
	end
	local errors={matTeeth="Nul sets the jaw impression for 61 against Drail's receipt for 63. Both hooks fit.",matAir="The teeth closed on air for 62. The intact sleeve came out of the removable shoe.",matSample="The strip ends in mid-word when Marda lifts the needle. No respondent was named.",matHorn="The wire was disconnected for the first reading.",matAge="The same pipe carried a reply in the other direction. Nothing on the plate dates it."}
	if errors[id] then
		add("Reconsider the evidence.","matFile")
		return back(errors[id])
	end
end

local function hearing(p,id,f,add,back)
	if id=="matDates" then
		return back("Nul's custody record\n\nMorning / 61 collected. Renn detained.\nAfternoon / 62 dispatched. No collector entered.\nNext shift / 63 collected. No living respondent.\n\nRenn's transfer is old enough to challenge. The new landing stands.")
	elseif id=="matTerms" then
		if not f.standard then
			add("Ask what will reopen Renn's case.","matQuestion")
			return back("Drail / 'The sleeve was sealed when you found it. I accept that nobody changed the contents. Show me who held it before you found it.'")
		elseif not f.objection then
			add("Enter Intelligence's objection.","material",{objection="private"})
			return back("Dera / 'I can certify a reliable source in private. A name on that form gives the Inquisitorius my observer. His orders were to watch. He had no authority to take 62.'")
		elseif not f.answer then
			add("Hear his answer. Leave the choice open.","material",{answer="heard"})
			return back(f.authority=="weigh" and "Ralo's representative / 'A weight proves two extra kilos. It doesn't name the hand.'\n\nRalo / 'Enter me and I'll answer under compulsion, with her beside me. They won't let me drive again.'" or "Ralo / 'You kept me off the first sheet. If you put me on this one, I'll sign it. I thought if I kept her name out of that jaw they'd leave her alone. I never thought about his boots.'")
		end
		add("Acknowledge the report on Ista.","material",{terms="report"})
		return back(sites[f.landing].ista.."\n\nNul / 'That receipt is final. We're here about the man on the earlier one.'")
	elseif id=="matQuestion" then
		add("I can account for what the instruments showed.","matRule")
		add("Some things are mine to keep.","matRule")
		if CreatureObject(p):hasSkill("force_title_jedi_novice") then add("I know what it is to be listened for.","matQuiet") end
		return back("Drail / 'Was the demonstration a complete account of what you experienced?'")
	elseif id=="matQuiet" and CreatureObject(p):hasSkill("force_title_jedi_novice") then
		add("Return to the evidence.","matRule")
		return back("Drail reaches across and stops her recorder. 'Then you understand why I asked about the demonstration.'")
	elseif id=="matRule" and not f.standard then
		add("Record the standard for release.","material",{standard="named"})
		return back("Drail / 'Name the missing custodian and let him answer for 62. I'll accept the photograph and withdraw the transfer. A private assurance gets the warning corrected. It won't bring Renn back.'")
	end
end

local function closing(id,f,add,back)
	if id=="matDraft" then
		add("Rehearse naming the courier.","matRehearse",{closing="name"})
		add("Rehearse sealing the source.","matRehearse",{closing="seal"})
		return back("Nul puts a blank form on top of the original. 'Say it to me first.'\n\nBoth findings correct the unsafe rule. Only a named custodian completes the account for 62.")
	elseif id=="matRehearse" and f.closing then
		local other=f.closing=="name" and "seal" or "name"
		add("Acknowledge both costs. Read back my statement.","matSign",{costs=proof(f,f.closing)})
		add("Try the other statement.","matDraft")
		return back("Draft / "..rulings[f.closing].text.."\n"..rulings[f.closing].cost.."\n\nAlternative / "..rulings[other].text.."\n"..rulings[other].cost)
	elseif id=="matSign" and f.costs then
		add("Sign this exact statement.","matRuling",{signature=proof(f,f.closing)})
		add("Leave it unsigned. Change the draft.","matDraft")
		return back("Final statement / "..rulings[f.closing].text.."\n\n"..rulings[f.closing].cost.."\n\nYou cannot revise a signed finding. Ista's landing stands.")
	end
end

local function delivery(id,f,add,back)
	local named=f.signature=="name"
	if id=="matRuling" then
		add("Call the bonded desk at Receiving.","matBoots")
		local source=f.authority=="weigh" and "Ralo gives his compelled account beside his representative." or "Ralo signs his own account."
		return back(named and (source.." Drail accepts the photograph. Tavil returns under observation. Ralo's placement ends pending discipline. Nul promises him nothing.") or "Dera seals the account. The Ministry can correct the rule. Drail retains Renn for offworld examination. His release date is blank. Ralo keeps his placement.")
	elseif id=="matBoots" then
		for _,key in ipairs({"name","seal"}) do
			local label="Hand the boots to "..rulings[key].recipient.."."
			if key==f.signature then add(label,"matReceipt",{returned=proof(f,key).."/boots"})
			else add(label,"matRefuse") end
		end
		return back("Receiving 05 / Iri puts the lift back in the left boot. 'I can take them off the shelf. You have to put them in the right hands.'\n\n"..(named and "Transfer withdrawn. Local collection by the owner." or "Transfer confirmed. Only a bonded carrier may sign for the parcel."))
	elseif id=="matRefuse" then
		add("Check the docket again.","matBoots")
		return back(named and "Iri / 'The transfer was struck out. Look at the man waiting for his boots.'" or "Iri / 'He's on the offworld manifest. Find the carrier with the bond.'")
	end
end

local function after(p,k,id,f,add,back)
	local ending=sites[f.landing][f.signature]
	if id=="matReceipt" then
		add("Stay at the counter.","matStay")
		add("Listen from the hall.","matHall")
		add("Leave after the receipt.","exit")
		return back("Effects received by "..rulings[f.signature].recipient..".\n\nHearing / 10,000 credits "..(f.fee and "paid" or "due").."\nCompletion / 25,000 credits "..(f.bonus and "paid" or "due").."\n\nDera or CT-212 can settle the account and show you the reproduction.")
	elseif id=="matStay" or id=="matHall" then
		return back(ending[1].."\n\n"..ending[id=="matStay" and 2 or 3])
	elseif id=="matCourier" and k=="ct" and MorabandCatalogue and MorabandCatalogue:opened(p) then
		return back("Private courier slip / "..rulings[f.signature].slip)
	elseif id=="matStaff" then
		local named=f.signature=="name"
		local line=f.authority=="weigh" and (named and "They took my key before I got a copy of my statement." or "Next time you want a weight, ask me before you call the guard.") or
			(named and "I signed it. They can send the new driver round for the keys." or "I can still get a letter aboard. No promises about a reply.")
		return back((named and "Tavil returned under observation. Ralo is off the roster." or "Tavil went on ahead. Ralo still drives the route.").."\n\nRalo / '"..line.."'\n\n"..sites[f.landing].ista.."\n\nMarda has the droid show her the list in silence.")
	end
end

function M.page(p,k,id,f)
	if not f.landing or f.paused or not M.station(k) then return end
	local rows={}
	local function add(label,to,c) rows[#rows+1]={label,to,c} end
	local function back(text)
		add("Return to the private account.","material")
		return text,rows
	end
	if not f.hearingJob then
		if id~="matOffer" or not (M.desk(k) or k=="nul") then return end
		add("Accept the hearing.","material",{hearingJob=mark(f)})
		add("Leave the boots with Nul.","exit")
		return "Nul turns a boot over. 'The man who put this in my hand can say where he got it. Can you give me the same for that photograph?'\n\nReview Renn's transfer at Security 14 or through either Outpost desk. Return the effects for 10,000 credits and a 25,000-credit completion payment.",rows
	end
	if id=="material" then
		local text
		if f.returned then
			text=sites[f.landing][f.signature][1].." / Effects returned. The hearing is closed."
			add("Review the receipt and the last scene.","matReceipt")
			add("Read the private staff report.","matStaff")
			if k=="ct" and MorabandCatalogue and MorabandCatalogue:opened(p) then add("Read the private courier slip.","matCourier") end
			if M.desk(k) then add("Inspect The Listening Hound.","matPiece")
			else text=text.."\n\nAsk Dera or CT-212 to see the reproduction." end
		elseif f.signature then
			text="Signed / "..rulings[f.signature].text.."\n\nTake the boots to Receiving 05 or call the bonded desk."
			add("Check the ruling.","matRuling")
			add("Return the boots.","matBoots")
		elseif not f.sequence then
			text="Security 14 / Place the three packets on the record, then explain the sound test."
			add("Continue the evidence.","matFile")
		elseif not f.terms then
			text="Security 14 / Hear the terms and obtain the report on the landing."
			add("Continue the hearing.","matTerms")
			add("Read the dated custody record.","matDates")
		else
			text="Nul has set out two forms. Only one can go on the record."
			if f.closing then add("Resume my draft.",f.costs and "matSign" or "matRehearse") end
			add("Choose a statement to rehearse.","matDraft")
			add("Read the dated custody record.","matDates")
		end
		if not f.returned then add("Directions and waypoint.","matRoute") end
		if M.desk(k) then add("Review the lift receipt.","cage") end
		add("Close the line.","exit")
		return text,rows
	elseif id=="matRoute" and not f.returned then
		add("Field - Repository north door.","material",{guide="field"})
		add("Desk - Dera Salk.","material",{guide="desk"})
		add("Off - remove this marker.","material",{guide="off"})
		return back("Repository north door / -1753, -681\nSecurity 14 / Sergeant Nul\nReceiving 05 / Iri Dast or Q6-M\n\nFull circuit / Dera at -1733, -669 or CT-212 at -1715, -656.\nWaypoint / "..f.guide)
	end
	if f.returned then return after(p,k,id,f,add,back) end
	if f.signature then return delivery(id,f,add,back) end
	if not f.sequence then return sequence(id,f,add,back) end
	if not f.terms or id=="matDates" then return hearing(p,id,f,add,back) end
	return closing(id,f,add,back)
end
return M
