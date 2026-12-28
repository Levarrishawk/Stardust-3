-- Personal Effects. The caller rebuilds this page from current character evidence before accepting an action.
local D={}
function D.read(get)
	local f={detail=get("detail")=="1",paused=get("paused")=="1",guide=get("guide"),revision=get("revision")}
	if f.guide~="off" and f.guide~="field" then f.guide="desk" end
	if not f.detail then return f end
	f.left=get("left")=="1"
	f.right=get("right")=="1"
	f.bag=f.left and f.right and get("bag")=="1"
	if not f.bag then return f end
	local method=get("method")
	if method=="index" or method=="cadence" or method=="local" then f.method=method end
	f.repair=f.method and get("repair")=="renn"
	f.stubs=get("stubs")=="1"
	f.bin=get("bin")=="1"
	f.drum=f.stubs and f.bin and get("drum")=="1"
	f.ration=f.repair and f.drum and get("ration")=="1"
	f.located=f.ration and get("located")=="1"
	f.paid=get("paidEffects")=="7500"
	return f
end

local function nextStep(f)
	if not f.bag then return "Receiving 05 / Iri Dast has the returns bag." end
	if not f.repair and not f.drum then return "Two checks, either order. Ask the fitter about the heel and Q6-M about the drum." end
	if not f.repair then return "Ista Vern has the repair book. Ask for the fitter's line." end
	if not f.drum then return "Q6-M in Receiving 05 has the intake drum." end
	if not f.ration then return "Security 14 / Ask Sergeant Nul which way the owner went." end
	return "Dera Salk is waiting for your account."
end

function D.page(k,id,f)
	local rows={}
	local function add(label,target,data) rows[#rows+1]={label,target,data} end
	local function back(text)
		add("Return to the case.","case")
		return text,rows
	end
	local text
	if not f.detail then
		if id=="intro" then
			add("Who do you work for?","employer")
			add("Accept the Imperial secondment.","case",{detail="1"})
			add("Leave the ticket face down.","exit")
			text="Dera Salk turns a claim ticket face down.\n\n'This came back without a signature. Find me the person who ought to have signed it. I'll give you a line to Receiving, the fitters and Security. Seven thousand five hundred credits for a proper account.'"
		elseif id=="employer" then
			add("Return to the offer.","intro")
			add("Decline.","exit")
			text="Dera / 'The Ministry pays me to move things. This is an Imperial secondment. Whoever takes it reports to me alone. You can still walk away.'"
		end
	elseif f.paused then
		if id=="resume" then
			add("Resume secondment.","case",{paused=""})
			add("Leave the case closed.","exit")
			text="Dera / 'I've still got your place marked. Shall I put you back on the circuit?'"
		end
	elseif f.located then
		if id=="filed" or id=="case" then
			text="Dera closes the returns bag.\n\n'Imperial Intelligence. Yes, both the desk and the pay are real. Now I know what to watch for when the next collection comes through.'\n\nTavil Renn drew a ration after his boots were booked. Reports 61 and 62 never entered the Repository.\n\n"..(f.paid and "7,500 credits paid." or "7,500 credits due. Make room in the bank and reopen this account with Dera or CT-212.")
			add("Leave the boots with Iri.","exit")
		end
	elseif id=="case" then
		text=nextStep(f).."\n\n"..(f.bag and "61 / Effects only. Left lift, two square nails and a round repair." or "The work is private. Use the local desks or their certified calls here.")
		if not f.bag then
			add(k=="iri" and "Ask Iri for the bag." or "Open Iri's returns line.","boots")
		else
			if not f.repair then
				add(f.method and "Reopen the repair book." or "Ask Ista for the repair book.","fit",not f.method and {method=true} or nil)
			else text=text.."\nFitter / Tavil Renn, cutter." end
			if not f.drum then add("Compare the intake drum with Q6-M.","receipts")
			else text=text.."\nQ6-M / Both cylinders missing." end
			if f.repair and f.drum then add("Ask Sergeant Nul to trace the owner.","nul") end
			if f.ration then add("Report to Dera Salk.","brief") end
			add("Look at the boots again.","boots")
		end
		add("Directions and my waypoint.","guide")
		add("Set the case aside.","exit")
	elseif id=="guide" then
		add("Mark the Repository north door.","case",{guide="field"})
		add("Mark Dera's desk.","case",{guide="desk"})
		add("Remove this waypoint.","case",{guide="off"})
		return back("Dera -1733, -669 or CT-212 -1715, -656 can put you through to every station. At the north door -1753, -681 follow the ramp to Receiving 05. For Nul, go down to the study hall and follow Security to 14. Ista works the lift at -1722, -892. You can call her from here.\n\nWaypoint / "..f.guide)
	elseif id=="boots" then
		add(f.left and "Check the left sole again." or "Lift out the left boot.","sole",not f.left and {left="1"} or nil)
		add(f.right and "Check the ticket again." or "Empty the right boot.","ticket",not f.right and {right="1"} or nil)
		if f.left and f.right and not f.bag then add("Take a rubbing and copy the ticket.","case",{bag="1"}) end
		return back("Iri / 'If you know where he is, tell him his boots are here.'\n\n'Whose boots?'\n\n'That's what I'd like you to find out. They've sent the man on under the number.'\n\n"..(f.bag and "Rubbing and ticket on file." or "Inspect both boots. Leave the pair at Receiving."))
	elseif id=="sole" or id=="ticket" then
		add("Back to the bag.","boots")
		text=id=="sole" and "A wedge under the LEFT heel. Two square nail heads. A third hole has been repaired with one round nail. Red clay still clings to all three." or "A pebble rattles out. The paper curled round it reads '61 / EFFECTS ONLY'. No signature. The number is in the space for the owner's name."
	elseif id=="fit" and f.bag and f.method and not f.repair then
		if f.method=="index" then
			add("Ask Nul to cross-index the work orders.","match")
			text="Nul / 'I remember your sealed filing. Use the cutter index the same way. Start with the repair and read across to the name.'"
		elseif f.method=="cadence" then
			add("Tap the cutters' cadence for Ista.","match")
			text="Ista / 'You know the rhythm? Then do the last stroke on the bench. I'll show you how we drive the repair home.'"
		else
			add("Lay the rubbing across all three cards.","match")
			text="Ista / 'I have three orders for that size. I can give you the lot. Mind you keep left and right straight. You're looking at the soles.'"
		end
	elseif id=="match" and f.bag and f.method and not f.repair then
		add("The cook's order.","cook")
		add("The rigger's order.","rigger")
		add("The cutter's order.","owner",{repair="renn"})
		local note=f.method=="cadence" and "Ista drives a round nail on the answering beat. 'There's your repair.'" or f.method=="index" and "Nul slides the right-hand repairs into a separate column." or "Ista turns the three cards to face you."
		return back(note.."\n\nYour rubbing / LEFT, two square, one round.\nCook / Left, one square, two round.\nRigger / Right, two square, one round.\nCutter / Left, two square, one round.")
	elseif id=="cook" or id=="rigger" then
		add("Compare the three cards again.","match")
		text=id=="cook" and "Ista / 'I put two round ones in for the cook. Count them again.'" or "Ista / 'Right pattern. Wrong foot. That's the rigger's good boot.'"
	elseif id=="owner" and f.repair then
		return back("Ista / 'Tavil Renn. He says that lift makes the whole Valley level. You can tell him I still owe him a square nail.'")
	elseif id=="receipts" and f.bag and not f.drum then
		add("Fit the dispatch stubs against the drum.","teeth",not f.stubs and {stubs="1"} or nil)
		add("Check the separate effects bin.","bin",not f.bin and {bin="1"} or nil)
		if f.stubs and f.bin then
			add("Count 61 as received.","one")
			add("Record two missing reports.","missing",{drum="1"})
		end
		return back("Q6-M / 'The drum punches a tooth for each cylinder. Personal property travels by a different chute.'\n\n"..(f.stubs and "60 punched / 61 smooth / 62 smooth" or "Two stubs to check.").."\n"..(f.bin and "Effects bin / 61, one pair of boots." or "Bin unchecked."))
	elseif id=="teeth" or id=="bin" or id=="one" then
		add("Back to the intake drum.","receipts")
		text=id=="teeth" and "Marda / 'I sealed both loads.'\n\nHer dispatch stubs for 61 and 62 line up with smooth brass. The last punch was 60." or id=="bin" and "The return under 61 weighs less than two kilos. Iri lifts the lid. The only contents are the boots." or "Q6-M / 'A boot cannot be admitted as an excavation report. I have checked the regulations twice.'"
	elseif id=="missing" and f.drum then
		return back("Q6-M / 'Two dispatched. None received. The receipt for the effects remains valid.'")
	elseif id=="nul" and f.repair and f.drum then
		add("Ask for the living transfer under 61.","meal")
		add("Report a death.","death")
		return back("Nul / 'Tavil Renn, cutter. Ticket 61. His effects came in on the first lift. What do you think that tells you about him?'")
	elseif id=="death" then
		add("Turn the ration chit over.","meal")
		text="Nul / 'That's a very serious thing to tell a family on the strength of a pair of boots. Read the back of this.'"
	elseif id=="meal" and f.repair and f.drum then
		add("Certify that he was alive in custody.","brief",not f.ration and {ration="1"} or nil)
		return back("Custody issue / 61. Tavil Renn. One hot meal, second lift. The thumb mark crosses the time punch.\n\nNul / 'He signed for his supper after I signed for his boots. Where they took him next isn't on my copy.'")
	elseif id=="brief" and f.ration then
		add("One report and a missing cutter.","recheck")
		add("Two reports missing. Renn alive in custody.","confirm")
		return back("Dera / 'Before I send anyone out on that road, tell me exactly what failed to arrive.'")
	elseif id=="recheck" then
		add("Try the account again.","brief")
		text="Dera / 'Iri took a pair of boots. Q6-M took how many cylinders?'"
	elseif id=="confirm" and f.ration then
		add("Sign and return the account.","filed",{located="1"})
		return back("Reports 61 and 62 never arrived. The boots belonged to Tavil Renn. His mark proves he lived through the transfer. Destination unknown.\n\nSign this finding for 7,500 credits?")
	end
	return text,rows
end
return D
