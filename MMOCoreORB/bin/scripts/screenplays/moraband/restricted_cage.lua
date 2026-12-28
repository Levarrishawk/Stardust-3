-- When the Cage Comes Up. All positions and orders belong to one operator.
local L={}
local function relay(k) return k=="A" or k=="dera" or k=="ct" end
function L.station(k)
	return relay(k) or k=="D" or k=="C" or k=="F" or k=="ista" or k=="E"
end
function L.destination(f)
	if not f.orders then return "D" end
	if not f.liftSignal then return "F" end
	return "C"
end

local list={"black","grey","ochre"}
local orders={
	black={
		symbol="Black / Ring",name="Inquisitorius",site="examination dock",plate=5,
		writ="Sivra Drail requires the next person to answer from below for examination. Keep the passage open until her party has inspected it.",
		question="Does the survey change your claim?",
		reply="Drail / 'You showed me how a sound got through. If she answers a second time, I want to ask her what she heard. In person. You may witness the examination of the chamber. Then I seal it.'",
		ista="Ista / 'I can tell her which tooth on that ratchet is worn. Anything else she can ask me here. If you land me in her dock, I go in irons.'",
		cost="Ista enters custody. Witness the inspection before Drail seals the chamber. The Ministry loses access.",
		scene="The gate rolls back. Ista takes off her tool belt before the guard can ask. 'There's a loose tooth on the third wheel. Tell them.' Two cuffs close.",
		record="Drail shows you the exposed throat by lamplight. She fixes her seal across the entrance and takes the Ministry key."
	},
	grey={
		symbol="Grey / Double chevron",name="Intelligence",site="survey tender",plate=6,
		writ="Dera Salk requisitions one technical witness for a survey tender. The order predates the test. The passenger will travel on a cover assignment.",
		question="Can the crew write to her?",
		reply="Dera / 'They can give a letter to me. I can't give them a return address. We'll keep the line open. Every call that goes down that pipe will reach a second desk.'",
		ista="Ista / 'They'll mark me away on survey. My apprentice will keep coming in early to hand me the keys. Who's going to tell him when to stop?'",
		cost="Ista leaves under cover. The crew gets no address. Intelligence keeps the passage in service and intercepts calls.",
		scene="A survey hand gives Ista a coat with somebody else's name sewn into it. She folds her own and leaves it on the cage floor. 'The keys are in the pocket.'",
		record="Dera signs for a technical witness. The address box stays empty. A second pickup goes on the line under the booth."
	},
	ochre={
		symbol="Ochre / Spanner",name="Ministry",site="repair bay",plate=7,
		writ="Eleth Kor has stopped ordinary lift traffic. Land the fitter at the repair bay for the local inquiry. Record the fault and fill the trench after inspection.",
		question="What will the inquiry preserve?",
		reply="Eleth / 'The section drawing and the witnessed test. The crew stays for questioning. Once we put the fill back, nobody runs another experiment this season. Drail will object in writing.'",
		ista="Ista / 'That's the stop I asked for. They'll have the lot of us in front of a board. Good. Give me a piece of chalk and I'll show them where to stand.'",
		cost="Ista stays with the crew under inquiry. The section survives. Backfill ends testing this season. Drail formally objects.",
		scene="The bay door lifts. Ista borrows a piece of chalk and draws a square on the brake housing. 'Anybody tells you to move it, you wait till you see that.'",
		record="Eleth retains the section and calls the crew to inquiry. The inspection ends, the trench fills and Drail's written objection arrives."
	}
}

-- Acknowledgements can arrive in any order. The rest is a sequence of safe stops.
local path={
	{"orders","witness"},{"liftSignal","square"},{"liftSight","high"},{"liftTest","held"},{"brake","below"},
	{"liftStop","vane"},{"liftClear","folded"},{"liftFlag","raised"},{"liftFork","locked"},{"junction","checked"}
}
local function receipt(f,key) return f.testStamp.."/"..key end
function L.read(f,get)
	if not f.finding then return end
	f.liftPaid=get("paidCage")=="15000"
	f.liftJob=get("liftJob")==f.testStamp
	if not f.liftJob then return end
	f.briefed=true
	for _,key in ipairs(list) do
		f[key]=get("writ_"..key)=="heard"
		if not f[key] then f.briefed=false end
	end
	if not f.briefed then return end
	for _,step in ipairs(path) do
		if get(step[1])~=step[2] then return end
		f[step[1]]=true
	end
	local key=get("liftDraft")
	if not orders[key] then return end
	f.liftDraft=key
	if get("landing")==receipt(f,key) then f.landing=key end
end

function L.prepare(f,c,clear)
	if c.liftJob and (not f.finding or f.liftJob or c.liftJob~=f.testStamp) then return false end
	if c.liftDraft and (not f.junction or f.landing or not orders[c.liftDraft]) then return false end
	if c.landing and (not f.junction or f.landing or not f.liftDraft or c.landing~=receipt(f,f.liftDraft)) then return false end
	local reset=c.detail or c.finding or c.liftJob
	if reset then clear("liftJob") end
	local changed=reset
	for _,key in ipairs(list) do
		if reset then clear("writ_"..key) end
		if c["writ_"..key] then changed=true end
	end
	for _,step in ipairs(path) do
		if changed then clear(step[1]) end
		if c[step[1]] then changed=true end
	end
	if changed then clear("liftDraft") end
	if changed or c.liftDraft then clear("landing") end
	return true
end

local function station(f)
	if not f.orders then return "D / Read all three orders and ask Ista for her decision." end
	if not f.liftSignal then return "F / Agree on a signal at the head of the cage." end
	if not f.liftSight then return "C / Check the signal from the brake console." end
	if not f.liftTest then return "C / Witness the brake test. The cage is empty." end
	if not f.brake then return "C / Brake proved. Ista awaits permission to descend." end
	if not f.liftStop then return "C / Below the rim. A shout reaches the booth." end
	if not f.liftClear then return "C / Brake on. A vane lies across the guide." end
	if not f.liftFlag then return "C / Vane folded. Inspect the guide." end
	if not f.liftFork then return "C / Square up. The brake is still on." end
	if not f.junction then return "C / Junction locked. Ask for the fitter's check." end
	return "C / Junction locked. One passenger. Choose the receiving authority."
end

local function briefing(id,f,add,back)
	if id=="liftPapers" then
		for _,key in ipairs(list) do
			local d=orders[key]
			add(d.symbol.." - "..d.name..(f[key] and " (heard)" or ""),"liftWrit_"..key)
		end
		if f.briefed and not f.orders then add("Ask Ista whether she still wants to go.","liftConsent") end
		return back("Three orders carry the same shift number. Each wants the only occupied cage.\n\nRead each order, question the signer and hear Ista's answer. Choosing a landing comes later.")
	elseif id=="liftConsent" and f.briefed and not f.orders then
		add("Take command. Keep the cage locked.","cage",{orders="witness"})
		add("Go over the orders again.","liftPapers")
		return back("Ista / 'They'll be sending the next shift down on a shout unless a fitter strikes that rule under load. I'll go. Take me to the repair bay when I come up. I won't promise Drail a word.'")
	end
	local action,key=id:match("^lift(%a+)_(%a+)$")
	local d=orders[key]
	if not d then return end
	if action=="Writ" then
		add(d.question,"liftAsk_"..key)
		add("Check the other orders.","liftPapers")
		return back(d.symbol.." / "..d.name.."\n\n"..d.writ,d.plate)
	elseif action=="Ask" then
		add("Ask Ista what that means for her.","liftHear_"..key)
		return back(d.reply)
	elseif action=="Hear" then
		if f[key] then add("Return to the orders.","liftPapers")
		else add("Record that both were heard.","liftPapers",{["writ_"..key]="heard"}) end
		return back(d.ista)
	end
end

local function signal(id,f,add,back)
	if id=="liftSignal" then
		add("Raise the square above the guide.","cage",{liftSignal="square"})
		add("Call up through the opening.","liftPipe")
		add("Move when the warning vane folds.","liftVane")
		return back("Ista / 'I can reach the flag from inside, even with the brake on. Pick something you can recognise from the ramp. Something that pipe can't say for me.'",1)
	elseif id=="liftPipe" or id=="liftVane" then
		add("Agree another signal.","liftSignal")
		return back(id=="liftPipe" and "Ista / 'You just showed me how to give that order from the wrong end.'" or "Ista / 'The vane tells you the guide is clear. It can't tell you where my hands are.'")
	end
end

-- Training pages never write evidence or move the loaded cage.
local function drill(id,add,back)
	if id=="liftDrill" then
		add("Raise on the call.","liftMiss")
		add("Hold. Inspect the guide.","liftTrain")
		return back("Practice / Empty cage. The speaker calls 'Raise!' A striped vane cuts across the guide. The flagstaff is bare.",2)
	elseif id=="liftMiss" then
		add("Reset the empty cage.","liftDrill")
		return back("Practice / The stop catches the frame against the striped vane. No load. The square must be up and the guide clear.",2)
	elseif id=="liftTrain" then
		add("Ease off the brake. Lift to the junction.","liftRehearsed")
		add("Reset the empty cage.","liftDrill")
		return back("Practice / The vane folds aside. The fitter raises the square above the guide. The track is clear.",1)
	elseif id=="liftRehearsed" then
		add("Run the empty cage again.","liftDrill")
		return back("Practice / The empty cage locks at the junction and returns to the rim. The witnessed run still requires its own signal and brake test.",4)
	end
end

local function operate(id,f,add,back)
	if not f.liftSight then
		if id=="liftConsole" then
			add("Confirm the square above the guide.","cage",{liftSight="high"})
			add("Confirm the striped vane.","liftWrong")
			return back("Ramp sight / A square rises on the short staff above the guide. The striped arm hangs at the hinge. Which mark comes from the fitter?",1)
		elseif id=="liftWrong" then
			return back("Ista / 'That's bolted to the guide. Watch the top of the staff. I'll lift it again.'")
		end
	elseif not f.liftTest then
		if id=="liftConsole" then
			add("Release the brake on the call.","liftSlip")
			add("Keep the brake on. Compare the two marks.","liftProved",{liftTest="held"})
			return back("Witness test / The square drops. Ista hangs a proof weight in the empty cage. The speaker shouts 'Raise!' Two chalk marks meet across the drum and its housing.",0)
		elseif id=="liftSlip" then
			return back("The catch bites. The marks have separated. Ista resets the drum. Hold it steady through the call with the square down.",0)
		end
	elseif not f.brake then
		if id=="liftProved" then
			return back("The chalk line stays whole. Eleth witnesses the test. Ista unhooks the weight and steps inside. 'Last chance to ask the people upstairs.'",0)
		elseif id=="liftConsole" then
			add("Authorise the witnessed descent.","liftBelow",{brake="below"})
			add("Keep the brake on. Review the orders.","liftPapers")
			return back("Ista secures the door. 'I'll be under the projecting lip. Don't haul me out on a voice. Wait for my square.'\n\nLower her to the working stop? You will choose the landing at the junction.")
		end
	elseif not f.liftStop then
		if id=="liftBelow" or id=="liftConsole" then
			add("Raise on the call.","liftTrip")
			add("Hold the brake and check the guide.","cage",{liftStop="vane"})
			return back("The cage settles below the rim. From the hound's mouth comes a perfectly distinct 'Raise!'\n\nA striped vane crosses the guide. The top of the staff is bare.",2)
		end
	elseif not f.liftClear then
		if id=="liftConsole" then
			add("Pull the vane clear with the brake on.","cage",{liftClear="folded"})
			add("Lift past it.","liftTrip")
			return back("The brake is holding. The striped arm projects into the cage track. The clearance lever is within reach.",2)
		end
	elseif not f.liftFlag then
		if id=="liftConsole" then
			add("Lift on the clear track.","liftTrip")
			add("Inspect the guide. Wait for the square.","liftRaised",{liftFlag="raised"})
			return back("The vane folds into its recess. The track is clear. The flagstaff is still bare. A second 'Raise!' reaches the ramp.",3)
		end
	elseif not f.liftFork then
		if id=="liftRaised" or id=="liftConsole" then
			add("Ease the brake and lift to the junction.","cage",{liftFork="locked"})
			add("Run straight through to a landing.","liftTrip")
			return back("The guide stays clear. A square climbs above it and holds. The voice from the cut has stopped. The cage is ready to move.",1)
		end
	elseif not f.junction and id=="liftConsole" then
		add("Ask Ista for her final check.","liftCheck")
		add("Throw the points without a check.","liftTrip")
		return back("The cage clears the lip. The junction lock engages with a double knock. Three exit gates are shut. One hand rests on the mesh.",4)
	elseif not f.junction and id=="liftCheck" then
		add("Enter her check and hold at the junction.","cage",{junction="checked"})
		return back("Ista / 'Door fast. Both hands inside. Mark the voice rule unsafe under load. I heard the order twice. Neither time was it mine.'\n\nShe wipes the dust off the inspection glass. 'Repair bay, if it's still you up there.'")
	end
	if id=="liftTrip" then
		if not f.liftClear then return back("The stop catches. The striped arm is in the path of the cage. Ista is safe below the lip. Hold the brake and clear the vane.",2) end
		if not f.liftFlag then return back("The stop holds. The guide is clear but the square is down. Give Ista time to signal. She is safe at the working stop.",3) end
		return back(f.liftFork and "All exits remain locked. Take the fitter's check before selecting a landing." or "The selector locks. You have to stop at the junction for the fitter's check.",f.liftFork and 4 or 1)
	end
end

local function choose(id,f,add,back)
	if f.landing then
		local d=orders[f.landing]
		if id=="liftReceipt" then
			local fee=f.liftPaid and "15,000 credits deposited." or "15,000 credits due. Make room in the bank and return to Dera or CT-212."
			return back("Receipt / "..d.name.." / "..d.site.."\nIsta Vern received alive.\n\n"..d.record.."\n\n"..fee)
		elseif id=="liftSeal_"..f.landing then
			add("Read the signed receipt.","liftReceipt")
			return back(d.symbol.." / "..d.site.."\n\n"..d.scene,d.plate)
		end
		return
	end
	if id=="liftChoose" then
		for _,key in ipairs(list) do
			local d=orders[key]
			add(d.symbol.." - "..d.site..".","liftRead",{liftDraft=key})
		end
		return back("Cage locked at the junction. Read back any landing before committing. Only one gate can open. The later hearing concerns Tavil's transfer. It cannot undo this one.",4)
	elseif id=="liftRead" and f.liftDraft then
		local key=f.liftDraft
		local d=orders[key]
		add("Confirm "..d.site..". Open this gate only.","liftSeal_"..key,{landing=receipt(f,key)})
		add("Leave it locked. Compare the other landings.","liftChoose")
		return back(d.symbol.." / "..d.name.."\n"..d.site.."\n\n"..d.cost.."\n\nFinal on confirmation. Fee 15,000 credits.",d.plate)
	end
end

function L.page(k,id,f)
	if not f.finding or f.paused or not L.station(k) then return end
	local rows={}
	local function add(label,to,c) rows[#rows+1]={label,to,c} end
	local function back(text,n)
		add("Return to the lift circuit.","cage")
		return text,rows,n
	end
	if not f.liftJob then
		if id~="liftOffer" then return end
		add("Accept command of the safety run.","cage",{liftJob=f.testStamp})
		add("Leave the cage at the rim.","exit")
		return "Ista / 'They've still got it in the book. One shout from below and up she comes. Only a fitter can strike that rule under load. I'll ride. You take the brake.'\n\nRead the three orders before authorising descent. One witnessed run. 15,000 credits on receipt.",rows
	end
	local board=relay(k)
	local papers=board or k=="D" or f.orders
	local head=board or k=="F"
	local ramp=board or k=="C"
	if id=="cage" then
		local text
		if f.landing then
			local d=orders[f.landing]
			text=d.symbol.." / "..d.site.."\nIsta Vern received alive. The other exits are sealed."
			add("Review the handoff.","liftSeal_"..f.landing)
			add("Read the receipt.","liftReceipt")
		else
			text=station(f)
			local here=board or k==L.destination(f)
			if not here then text=text.."\n\nUse the marked post, A or either Outpost desk." end
			if not f.brake and papers then add("Read the orders and question the signers.","liftPapers") end
			if f.orders and not f.liftSignal and head then add("Set a signal with Ista.","liftSignal") end
			if ramp then
				if f.junction then
					if f.liftDraft then add("Read back the selected landing.","liftRead") end
					add("Compare the three landings.","liftChoose")
				elseif f.liftSignal then add("Work the lift controls.","liftConsole") end
				if not f.brake then add("Practise with the empty cage.","liftDrill") end
			end
			add("Directions and waypoint.","liftRoute")
		end
		if k=="C" or k=="D" then add("Review the recovery record.","spoil")
		else add("Review the sound survey.","hound") end
		add("Close the line.","exit")
		return text,rows
	elseif id=="liftRoute" and not f.landing then
		add("Field - mark the next post.","cage",{guide="field"})
		add("Desk - mark Dera Salk.","cage",{guide="desk"})
		add("Off - remove the marker.","cage",{guide="off"})
		return back("D / Orders at the lamp trestle -1750, -870\nF / Signal at the lower cut -1719, -912\nC / Brake at the ramp -1775, -881\n\nFull circuit / A at -1790, -772, Dera at -1733, -669 or CT-212 at -1715, -656.\nWaypoint / "..f.guide)
	end
	if f.landing then return choose(id,f,add,back) end
	if not f.brake then
		if papers then
			local text,opts,n=briefing(id,f,add,back)
			if text then return text,opts,n end
		end
		if f.orders and not f.liftSignal and head then
			local text,opts,n=signal(id,f,add,back)
			if text then return text,opts,n end
		end
		if ramp then
			local text,opts,n=drill(id,add,back)
			if text then return text,opts,n end
		end
	end
	if not ramp or not f.liftSignal then return end
	if f.junction then return choose(id,f,add,back) end
	return operate(id,f,add,back)
end

return L
