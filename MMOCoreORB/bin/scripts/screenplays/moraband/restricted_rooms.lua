-- Separate Rooms. Only the case officer's line carries the interview record.
local I={}
function I.station(k)
	return k=="dera" or k=="ct" or k=="nul" or k=="schedule"
end

local function watch(f) return f.lookout.."/"..f.tail end
local function method(p)
	local proof=MorabandBane and MorabandBane:catalogue(p)
	if proof=="pass" or proof=="edit" then return proof end
	return "direct"
end

-- Each punch can occupy one socket. Keep even a mistaken order until corrected.
local tiles={B="Booth",R="Spoil ramp",F="Fork"}
local function validRoad(s)
	if #s>3 then return false end
	local seen={}
	for i=1,#s do
		local mark=s:sub(i,i)
		if not tiles[mark] or seen[mark] then return false end
		seen[mark]=true
	end
	return true
end

function I.read(f,get)
	if not f.intercepted then return end
	f.roomPaid=get("paidRooms")=="10000"
	local m=get("comparison")
	f.interviewJob=get("interviewJob")==watch(f) and (m=="direct" or m=="pass" or m=="edit")
	if not f.interviewJob then return end
	f.comparison=m
	f.calls=get("calls")=="renn/vern"
	f.forewoman=f.calls and get("forewoman")=="booth/62"
	f.challenge=get("challenge")==watch(f)
	f.driver=f.challenge and get("driver")=="fork/62"
	if not (f.forewoman and f.driver) then return end
	local road=get("road")
	f.road=validRoad(road) and road or ""
	f.interval=f.road=="BRF" and get("interval")=="ramp/62"
	if not f.interval then return end
	local a=get("authority")
	if a=="private" or a=="weigh" then f.authority=a end
end

-- Retaking a missing statement invalidates the conclusion, never the other line.
-- The two confirmations are distinct page actions. Only a signature earns a fee.
function I.prepare(p,f,c,clear)
	if c.interviewJob then
		if not f.intercepted or f.interviewJob or c.interviewJob~=watch(f) then return false end
		c.comparison=method(p)
	elseif c.authority then
		if not f.interval or f.authority or (c.authority~="private" and c.authority~="weigh") then return false end
	end
	local reset=c.detail or c.located or c.watchJob or c.intercepted or c.interviewJob
	if reset then
		for _,k in ipairs({"interviewJob","comparison","calls","challenge"}) do clear(k) end
	end
	if reset or c.calls then clear("forewoman") end
	if reset or c.challenge then clear("driver") end
	local changed=reset or c.calls or c.challenge or c.forewoman or c.driver
	if changed then clear("road") end
	if changed or c.road then clear("interval") end
	if changed or c.road or c.interval then clear("authority") end
	return true
end

local function question(f)
	if f.tail=="driver" then
		return "On run 63 I followed you. What did you look for under that carrier?"
	end
	return "At the gate I read KX-8. What would have gone with 62 if the examiner had taken it?"
end

local function exhibit(f)
	if f.lookout=="C" then
		return "63 / I saw your hand open. The strap stayed crossed. The jaw print puts the cylinder on the other sledge."
	end
	return "63 / I saw the jaw lift the ribbed cylinder. The cradle scale says the case came back four kilos. I couldn't see your hands."
end

local function account(f)
	if f.authority=="private" then
		return "Ralo / 'I stopped on the spoil ramp. Slid 62 under old Limpet. Ask a fitter. It's the one with the scallops where they patched the paint.'\n\n'I'd seen them take Renn. Her name was on the next one. Tell Ista the truth about what I did. Let her be angry with me.'"
	end
	return "Nul / 'Compulsory return, run 62. Veyr stopped at the spoil ramp. One tipped carrier, bed empty. Tare 18 kg. After the stop, 20 kg. Signed by the weigh guard, P. Doss.'\n\nRalo / 'You have your two kilos. Send a representative if you want another word out of me.'"
end

local function drum(road)
	local names={}
	for i=1,3 do names[i]=tiles[road:sub(i,i)] or "___" end
	return table.concat(names,"  >  ").."\n\nOutbound / Match the edge punches. Start at the smooth edge and finish at the stop.\nFork / notch to stop\nBooth / smooth to two dots\nSpoil ramp / two dots to notch"
end

function I.page(p,id,f)
	if not f.intercepted or f.paused then return end
	local rows={}
	local function add(label,target,c) rows[#rows+1]={label,target,c} end
	local function back(text)
		add("Return to the switchboard.","rooms")
		return text,rows
	end
	if not f.interviewJob then
		if id~="rOffer" then return end
		add("Open two separate lines.","rooms",{interviewJob=watch(f)})
		add("Keep the appointment open.","exit")
		return "Sergeant Nul / 'I can put them through together if you like. Then you'll get the same answer twice.'\n\nAsk the forewoman and the driver what went down the road on the afternoon shift. Security 14, the office register in Review 17 and both Outpost lines have the circuit. 10,000 credits for a verified stop.",rows
	end
	if id=="rooms" then
		local status
		if f.authority then
			add("Read the signed finding.","rFiled")
			add("Read Dera's acknowledgement.","rSource")
			status="Both lines closed. The signed accounts and Dera's acknowledgement are on file."
		elseif f.interval then
			add("Determine how to obtain the stop.","rChoice")
			status="Only one stop fits. Choose how to establish it."
		elseif f.road then
			add("Fit the road drum.","rRoad")
			status="Both statements are in. Take the road drum off the spindle."
		else
			status="Keep the lines apart. Ask about the afternoon run, 62."
		end
		add(f.forewoman and "Recall the forewoman's statement." or "Line one - Marda Ceth.","rMarda")
		add(f.driver and "Recall the driver's statement." or "Line two - Ralo Veyr.","rRalo")
		add("Read back my watch report.","sReview")
		if not f.authority then add("Directions and waypoint.","rRoute") end
		add("Close the circuit.","exit")
		return "Nul / "..status.."\n\nForewoman / "..(f.forewoman and "Filed" or "Waiting").."\nDriver / "..(f.driver and "Filed" or "Waiting"),rows
	elseif id=="rRoute" and not f.authority then
		add("Field - Repository north door.","rooms",{guide="field"})
		add("Desk - Dera Salk.","rooms",{guide="desk"})
		add("Off - clear this marker.","rooms",{guide="off"})
		return back("North door -1753, -681. Follow Security signs to Nul in 14 or use the office register in Review 17.\n\nOutpost relays / Dera -1733, -669 or CT-212 -1715, -656. Both carry the full interviews.\nWaypoint / "..f.guide)
	end

	if id=="rMarda" then
		if f.forewoman then
			add("Read the two calls back.","rCalls")
			return back("Line one / 'What did you see him take at the booth on 62?'\n\nMarda / 'A full case. I held the cylinder steady while he did up the strap. I lost sight of him at the door.'")
		end
		if f.calls then add("Put the dispatch stub for 62 in front of her.","rStub") end
		add("Read the draft, then the horn copy.","rCalls")
		if f.comparison=="pass" then add("Lay Orla's stencil over the two slips.","rStencil")
		elseif f.comparison=="edit" then add("Use Brell's correction marks.","rEdit") end
		add("You sent two people to the same cage.","rBlame")
		add("Let me hear the correction up close.","rRepeat")
		if CreatureObject(p):hasSkill("force_title_jedi_novice") then
			add("Sometimes. Tell me the part you heard with your ears.","rSeat")
		end
		return back("Marda / 'I called the wrong man. I changed it. He answered anyway.'\n\nShe turns a stool round with her foot.\n\n'Ever heard an answer before you knew the question?'")
	elseif id=="rCalls" or (id=="rStencil" and f.comparison=="pass") or (id=="rEdit" and f.comparison=="edit") then
		local line="Marda smooths the draft on her knee and holds the horn copy under it."
		if id=="rStencil" then line="The stencil masks the words both copies share. Marda puts a thumb through each opening. 'Just the names. I can read those.'"
		elseif id=="rEdit" then line="Marda boxes the change in Brell's manner. 'There. After the tally droid took my draft. Before I stepped on the horn switch.'" end
		if not f.calls then
			add("Enter Vern first, Renn on the horn.","rWrongCall")
			add("Enter Renn first, Vern on the horn.","rMarda",{calls="renn/vern"})
		end
		add("Back to line one.","rMarda")
		return back(line.."\n\n'Draft. Renn to the cage. Horn. Vern to the cage. Tavil called up from the cut before I got my foot on the switch. That's the morning report, 61.'")
	elseif not f.forewoman then
		if id=="rBlame" or id=="rWrongCall" then
			add("Ask her to read the slips again.","rCalls")
			return back("Marda / 'One job. One fitter. Vern. Renn was cutting stone below me. If I'd called him on the horn, why would I have filed a report?'")
		elseif id=="rRepeat" or id=="rSeat" then
			local seat=id=="rSeat"
			if seat and not CreatureObject(p):hasSkill("force_title_jedi_novice") then return end
			add("Now read both versions.","rCalls")
			return back((seat and "She puts you at the caller's end of the line. Her next words come under her breath." or "She brings the pickup close to the tally droid.").."\n\n'Vern. I said Vern. With a V.'\n\n'You can hear the little click after I say it. That's my heel on the switch.'")
		elseif id=="rStub" and f.calls then
			add("What did you see him take at the booth on 62?","rFull")
			add("You saw him take a full case through the fork?","rSight")
			return back("Marda / 'Afternoon. Ista Vern comes up from the same spot and gives me the correction, right down to the V. We compared both readings. I put her name on 62 and sealed it. There's my thumb on your stub.'")
		elseif id=="rSight" and f.calls then
			add("Ask where she was standing.","rStub")
			return back("Marda / 'Through two walls and a heap of spoil? Give me the question you want me to sign.'")
		elseif id=="rFull" and f.calls then
			add("File her account of the load at the booth.","rooms",{forewoman="booth/62"})
			add("Read the question back.","rStub")
			return back("Marda / 'Full. I held the cylinder steady while he did up the strap. That's the last I saw of him. There's a spring on the booth door. You only get a second.'")
		end
	end

	if id=="rRalo" then
		if f.driver then
			add("Read the opening question and exhibit.","rExhibit")
			return back("Line two / 'What went through the fork on 62?'\n\nRalo / 'An empty case. I said through the fork. I felt the pull of it coming out of the booth.'")
		end
		if f.challenge then add("When did you last feel the weight?","rPull") end
		add(question(f),"rOpening")
		add("Show him the watch exhibit.","rExhibit")
		add("The examiner took 62 from you.","rJaw")
		return back("Ralo / 'I drove two cases down that road. Did she ask if there was anything in them?'\n\nNul reads him the question. 'What went through the fork on 62?'\n\n'An empty case. Put that down.'")
	elseif id=="rExhibit" then
		add("Back to line two.","rRalo")
		return back(exhibit(f).."\n\n"..question(f))
	elseif not f.driver then
		if id=="rJaw" then
			add("Read the exact question back.","rRalo")
			return back("Ralo / 'Get the pickup strip for 62. See that line down the middle? Teeth together. She'd have had to take it between her fingers.'")
		elseif id=="rOpening" then
			add("Put the watch exhibit beside the 62 strip.","rStrip")
			if f.tail=="driver" then
				return back("Ralo / 'You could see me looking under a bed. Did you see me put anything there?'\n\nHe waits.\n\n'I'd driven 62 the shift before. On 63 I wanted to see if they'd tipped again.'")
			end
			return back("Ralo / 'The report and the one who answered. That's as far as KX-8 goes. Your recorder could go alone. A name on the form, though...'\n\nHe looks down at the two strips. 'Ask them where they took Renn.'")
		elseif id=="rStrip" then
			add("Separate the two runs. Ask him again about 62.","rRalo",{challenge=watch(f)})
			return back(exhibit(f).."\n\nRalo / 'That's what a pickup looks like. Now show me one on the afternoon strip.'\n\nThe two teeth on 62 meet.")
		elseif id=="rPull" and f.challenge then
			add("File an empty case at the fork.","rooms",{driver="fork/62"})
			add("File an empty case at the booth.","rTwist")
			add("Read the exact question back.","rRalo")
			return back("Ralo / 'Coming off the booth apron. The handle bit into the split in this glove. Here.'\n\nHe threads a finger through the tear.\n\n'By the time I went through the fork I could swing it with that finger.'")
		elseif id=="rTwist" and f.challenge then
			add("Ask when he felt the weight.","rPull")
			return back("Ralo / 'Read it back. The fork. You've moved my answer up the road.'")
		end
	end

	if not f.road then return end
	if not f.interval then
		local road=f.road
		if id=="rRoad" then
			for _,tile in ipairs({"F","B","R"}) do
				if not road:find(tile,1,true) then add("Fit the "..tiles[tile].." punch.","rRoad",{road=road..tile}) end
			end
			if #road==3 then add("Roll the drum forward.","rRoll") end
			if #road>0 then add("Lift the last punch.","rRoad",{road=road:sub(1,-2)}) end
			return back(drum(road))
		elseif id=="rRoll" and #road==3 then
			if road~="BRF" then
				add("Return to the punches.","rRoad")
				if road:sub(1,1)~="B" then return back("The first piece rides up on the hub. Only a smooth edge will seat against the start.") end
				return back("Two raised dots on the first punch strike a single notch. Find the socket with two pits.")
			end
			add("Before the booth. The forewoman lied.","rBefore")
			add("Between booth and fork. Ask about the spoil ramp.","rStop")
			add("Beyond the fork. The driver lied.","rAfter")
			add("Inspect the punches again.","rRoad")
			return back("Outbound / Booth   >   Spoil ramp   >   Fork\n\n'What did you see him take at the booth?'   A full case.\n'What went through the fork?'   An empty case.\n\nWhere could the load have changed if both swore true?")
		elseif road=="BRF" then
			if id=="rBefore" or id=="rAfter" then
				add("Run the drum again.","rRoll")
				return back(id=="rBefore" and "Marda taps the dispatch stub. 'My thumb was on the seal when the strap went over it. How much earlier do you need me there?'" or "Ralo / 'The fork. Remember? It was empty when I got there. Whatever you're looking for, you've gone too far.'")
			elseif id=="rStop" then
				add("Mark the missing interval on run 62.","rooms",{interval="ramp/62"})
				return back("Nul / 'A full case out of the booth. An empty one in the fork. One place between where a sledge can pull off the road. That's a question worth asking.'")
			end
		end
		return
	end

	if f.authority then
		if id=="rFiled" then
			add("Read Dera's acknowledgement.","rSource")
			return account(f),rows
		elseif id=="rSource" then
			local fee=f.roomPaid and "10,000 credits deposited." or "10,000 credits due. Make room in the bank and see Dera or CT-212."
			return back("Dera / 'Ralo was my observer. I told him to watch the transfers. He took it on himself to keep 62 away from the examiner.'\n\n'If you want to use that cylinder to get Renn back, you'll need to name its custodian. Think about who else will hear the name.'\n\n"..fee)
		end
	elseif id=="rChoice" then
		add("Ask Ralo for a private account.","rPrivate")
		add("Ask Nul for the compulsory return.","rWeigh")
		return back("Nul / 'There's an empty chair on this line. I can leave it empty, or I can put the weigh guard in it.'\n\nReview either course before signing. Only the signed request goes out. Neither sends a name to the examiner.")
	elseif id=="rPrivate" or id=="rWeigh" then
		local private=id=="rPrivate"
		add(private and "Confirm the private interview." or "Compel the signed weighing.","rFiled",{authority=private and "private" or "weigh"})
		add("Reconsider.","rChoice")
		return back((private and "Keep the guard off the line. Ask Ralo how to recognise the carrier. Make no promise about a future hearing." or "Require the guard's signed figures. The driver can insist on representation before answering another question.").."\n\nThis closes the other route. Dera will settle 10,000 credits either way.")
	end
end

return I
