-- The Last Specimen. Only the player's order and their report change.
local R=require("screenplays.moraband.shyrack_sites")
local F={}
local station={lysa=true,radio=true,bren=true}
local retreat="Return through the pair's chamber to the bundle. Take the lower shelf to Nara's pack, climb both bends to the relay and retrace the wire to the mouth."
local danger="Two level 100 terentateks guard the way in and out. No rear exit. Bring a prepared party. Six is in the last chamber. The outer toe on the left never touches down. Defeat credit locks this order."
local foot="Three left prints. The outer toe curls clear every time. Only the animal from the deep den matches Six. The pair in the approach do not count."
local safety={
	height="Mark every drop by height.",
	line="Carry a second line.",
	listen="Listen before you start drilling."
}
local voices={
	bren="Bren  /  One set of prints across my men's route. One. Give me the junction and I'll put two riggers back to work. The other two animals can keep the rest.",
	lysa="Lysa  /  Compare the dates. Six crossed the boundary after we ran the sounder. I'll surrender the permit. It'll cost us the season, but we can pull the line out today.",
	nara="Nara  /  I saw the bad foot land beside me. Was it after me or the wings going past my head? I don't know. Put down who started the hammering. Promise me that."
}

function F.directions(f)
	if f.filed then return "The Ministry has your report. Read your copy in the notebook. From the bundle, go back to the pack and climb both bends to the relay." end
	if f.transmitted then return "Return by the two bends and the middle relay. Review and sign the report at the field station at 449, -228." end
	if not f.reviewed then return "At Nara's bundle in the feeding ground, hear all three accounts and compare the operations. The choice can wait." end
	if not f.order then return "Choose an individual order at the bundle. The hunt passes two level 100 guards in both directions. Protection stays out of the den." end
	if f.order=="hunt" then
		if not f.identified then
			if f.defeat then return "Your defeat is recorded. Confirm the uneven left print at the impression just inside the last chamber. No further kill is required." end
			return "Pass the pair beyond the clawed opening. Compare the threshold impression in the final chamber. Stay within 40 metres of Six when your party defeats it."
		end
		if not f.defeat then return "Your party must defeat Six. Stay in the den or its approach, within 40 metres. A previous kill never counts. You may still return to the bundle to change orders." end
		return "Retrace the passage past the guards. At Nara's bundle log the remaining pair and send the identification."
	end
	if not f.exposure then return "At the bundle recover Nara's passive plate from under the slide. Match the injured foot on last night's exposure." end
	if not f.coupler then return "Follow the cut line back to the torn pack on the lowest shelf. Take the weight off the wire before removing the coupler." end
	if not f.withdrawn then return "Climb both bends to the middle relay. Copy the route, disconnect the percussion lead and surrender the lower permit." end
	return "Send the signed withdrawal from the middle relay. The emergency route stays on file."
end

local function finding(f)
	if f.order=="hunt" then
		return "Six identified by the injured left forefoot. Defeat confirmed. Two other animals still guard the approach. Hand survey to the junction only."
	end
	return "Last night's exposure shows Six crossing the slide. The lower survey permit is surrendered. The route is retained for emergencies only."
end

local function report(f)
	local text="Ministry percussion tests displaced the colony. Nara could not tell what Six was pursuing.\n"..finding(f)
	if safety[f.safety] then text=text.."\nCrew note - "..safety[f.safety] end
	return text
end

function F.notes(f,add)
	if f.heardBren or f.heardLysa or f.heardNara then add("Replay the crew accounts.","accounts") end
	if f.order=="hunt" then add("Read the damaged-foot diagram.","diagram") end
	if f.transmitted then add("Read the personal field report.","report") end
end

local function options(f,add)
	if f.defeat or f.withdrawn then return end
	if f.order~="protect" then add("Protect the habitat - review withdrawal.","protection") end
	if f.order~="hunt" then add("Hunt Six - read the risk and terms.","huntTerms") end
end

local function fork(f,add)
	if not f.reviewed then
		if not f.heardBren then add("Call Bren Kord.","brenCase","heardBren") end
		if not f.heardLysa then add("Call Lysa Dren.","lysaCase","heardLysa") end
		if not f.heardNara then add("Call Nara Peth.","naraCase","heardNara") end
		if f.heardBren and f.heardLysa and f.heardNara then add("Compare both operations.","comparison","reviewed") end
		return "Bren has set a little stone on each corner of the survey sheet. The only fresh print over the old line is the one with the missing toe. Hear the crew before deciding."
	end
	if f.order=="protect" and not f.exposure then
		if not f.plate then add("Use Nara's sketch to locate the plate.","locatePlate")
		else add("Compare the exposure to the survey book.","readPlate") end
	elseif f.order=="hunt" then
		if f.fieldwork then
			if not f.pair then add("Log the two animals in the approach.","pairLog","pair")
			else add("Transmit the identification and route limit.","huntSent","transmitted") end
		else
			add("Read the damaged-foot diagram.","diagram")
			if not f.defeat then add("Review the route out.","retreat") end
		end
	end
	options(f,add)
	if not f.defeat and not f.withdrawn then add("Compare the two operations again.","comparison") end
	if f.order=="hunt" and not f.defeat and not R.denOccupied() then
		return "No live target on the den reading. A previous party's kill cannot fill this order. Wait for the normal return or reconsider here. Do not take either guard."
	end
	return F.directions(f)
end

local function withdrawal(k,f,add)
	if k=="pack" and f.exposure and not f.coupler then
		if not f.slack then
			add("Pull the coupler first.","rattle")
			add("Take the strain on the lower anchor.","slack","slack")
			return "Bren's cut line ends under the torn pack. Its last loop is tight as a bowstring. A brass coupler bites into the insulation."
		end
		add("Lift the coupler clear.","uncoupled","coupler")
		return "The loop hangs loose. You can turn the coupler with two fingers."
	end
	if k=="relay" and f.coupler then
		if not f.backup then add("Transfer the last reading and emergency route.","copied","backup")
		elseif not f.unplugged then add("Disconnect the percussion lead at the relay.","unplugged","unplugged")
		elseif not f.withdrawn then
			add("Surrender the permit. Commit to protection.","withdrawn","withdrawn")
			return "Lysa has signed. Countersigning closes the lower galleries to ordinary Ministry work for the season. You can still turn back to the bundle before you sign."
		else add("Transmit the signed withdrawal.","protectSent","transmitted") end
		return "The head has been silent since the rescue. Its feed still runs through this relay. The little contact flashes in the dark below."
	end
	return F.directions(f)
end

local function den(f,add)
	if f.order~="hunt" then return "Danger. This is the end of the den. Retrace the passage past the two guards. There is no second exit." end
	if not f.identified then
		add("Match the left forefoot to plate Six.","confirmed","identified")
		add("Use the full fan from plate Five.","wrongFoot")
		return "A print on the inside of the threshold. The outer mark is missing on the left. Match the impression here even if your party has already won the fight."
	end
	if not f.defeat and not R.denOccupied() then
		return "The track matches. There is no live target here now. Wait for its return or go back to the fork to change orders. A corpse cannot fill the order."
	end
	return F.directions(f)
end

local function mouth(f,add)
	if f.filed then
		add("Ask about the next survey.","laterNews")
		add("Read my filed report and crew note.","report")
		add("Replay Nara's last call.","spannerCall")
		if f.order=="hunt" then
			return "[Lysa puts the old plate beside your impression and draws a line through the sixth entry.] I used to recognise that foot before the image had finished coming up."
		end
		return "[Bren puts the cut knot in your palm.] Lost a contract today. Next time somebody offers me work in a place like this, I'll take my crew somewhere else."
	end
	if f.transmitted then
		add("Review the cause and the final finding.","reviewReport")
		return "Nara is waiting on the field set. The cause of the accident goes on the same page as your recommendation."
	end
	add("Replace the station marker.","mark")
	return F.directions(f)
end

local spanner="Nara  /  Tell Bren to look in his left pocket.\nBren  /  I've had this the whole time?\nNara  /  You've had it since the day I lent it to you. I want it back."
local replies={
	brenCase=voices.bren, lysaCase=voices.lysa, naraCase=voices.nara,
	diagram=foot,
	hunting="Your individual hunt order is open. Read the left print at the den threshold before or after the fight. Stay within 40 metres of Six, in the den or its approach. The return is through the same pair.",
	protecting="The withdrawal is in your name. Use last night's plate at this bundle, then follow the cut line back to the torn pack. Change your mind here any time before surrendering the permit.",
	runnerGlare="Dust coming down the runner has scoured the glass white. The sketch shows an unbroken view from below the lip.",
	openGlare="A falling chip has starred the centre of the test glass. The open ground offers no cover.",
	sheltered="The plate slides out of a slot beneath the runner. Its time stamp is from last night, before the rescue. The lowest edge of the print is sharp.",
	rightFoot="The right print is whole. Compare the left forefoot against the plate from the split plank.",
	exposedSix="The left outer toe never touched down. Six crossed the old slide last night. Take the cut line back to Nara's pack on the lowest shelf.",
	rattle="[The wire rattles against the stone.] Nara  /  Stop. It's still carrying the weight. Take the strain on the anchor first.",
	slack="The anchor holds. The wire stops singing and the loop drops loose.",
	uncoupled="You take the coupler off the cut line. Climb both bends to the relay. The crew can wind in the line behind you.",
	copied="The last exposure and the three heights are in the emergency file. The relay still has one feed connected.",
	unplugged="The heavy lead comes free. Lysa sends down the permit with her signature on it.",
	withdrawn="Lysa  /  That's a season's work gone. Leave the emergency route on file. Send the withdrawal from this relay.",
	protectSent="The Ministry has the signed withdrawal. Keep to the wire past the instrument case and the upper rim. File your report at the field station.",
	wrongFoot="Five would have left a full fan. Read the outside edge of the left foot again.",
	pairLog="Two more animals use the approach. The deeper chambers stay closed to survey crews, even if the passage looks empty now.",
	huntSent="Bren has the identification and the limit of work. No drills below the roost. Return by the torn pack and both bends. File at the field station.",
	spannerCall=spanner
}

local function atFork(id,f,add)
	if id=="comparison" then
		options(f,add)
		return "Protection  /  Recover the plate here, remove the lower coupler and withdraw the permit at the relay.\nHunt  /  Pass two level 100 guards, identify and defeat Six, then return here. There is no rear exit. Take time to find help."
	elseif id=="protection" and f.reviewed and not f.defeat and not f.withdrawn and f.order~="protect" then
		add("Take the withdrawal order.","protecting","order","protect")
		return "The colony gets the lower galleries for the season. Your work stays on the rescue route. The galleries are still hostile. The choice becomes final when you surrender the permit."
	elseif id=="huntTerms" and f.reviewed and not f.defeat and not f.withdrawn and f.order~="hunt" then
		add("Review the way out first.","retreat")
		add("Accept my own hunt order.","hunting","order","hunt")
		return danger
	elseif id=="locatePlate" and f.order=="protect" and not f.plate then
		add("Check the worn runner.","runnerGlare")
		add("Reach into the shelter beneath it.","sheltered","plate")
		add("Try the open centre of the junction.","openGlare")
		return "Nara drew the underside of the slide across the top of her picture. The lens was low and clear of falling stone. Where did she leave the plate?"
	elseif id=="readPlate" and f.order=="protect" and f.plate and not f.exposure then
		add("Match a short right foot.","rightFoot")
		add("Match the uneven left print to Six.","exposedSix","exposure")
		return "The right forefoot left a full print. A little crescent of unbroken dust covers the outside of the left. Compare the plate with the survey book."
	end
end

local function filing(id,f,add)
	if id=="reviewReport" and not f.filed then
		if not f.safety then
			add(safety.height,"noteHeight","safety","height")
			add(safety.line,"noteLine","safety","line")
			add(safety.listen,"noteListen","safety","listen")
			add("Leave the personal note blank.","blankNote","safety","blank")
		else add("Sign and file. Receive 750 credits.","filedCase","filed") end
		return report(f)..(f.safety and "" or "\nLeave a safety note for the next crew?")
	elseif (id=="noteHeight" or id=="noteLine" or id=="noteListen" or id=="blankNote") and f.safety and not f.filed then
		add("Sign and file. Receive 750 credits.","filedCase","filed")
		return report(f)
	elseif id=="filedCase" then
		add("Answer Nara on the field set.","spannerCall")
		return (f.order=="hunt" and "Lysa lays the new impression beside the old one and rules a line through entry six." or "Bren hands you the knot he cut from the safety line. The lower permit is closed.").."\nThe Ministry has deposited 750 credits. Nara wants a word."
	elseif id=="laterNews" and f.filed then
		if f.order=="hunt" then
			return "Bren hired two riggers for a hand survey. Another large print turned up at the edge of the den. Lysa has left the space for its number empty."
		end
		return "Young shyracks have been trying their wings on the upper ledge. Nara's last plate still shows Six crossing the slide. No one has gone back to check the trail."
	end
end

function F.page(p,k,id,f,add)
	if k=="den" and id=="site" then return den(f,add) end
	if not f.drawing then return end
	if not f.specimen then
		if k=="bundle" and id=="site" then
			add("Begin The Last Specimen. Hear the crew.","openCase","specimen")
		elseif (station[k] or k=="pack") and id=="site" then
			add("Where can I discuss Six?","toFork")
		elseif id=="toFork" then
			return "The crew are on the wire at Nara's bundle, beyond the torn pack on the lowest shelf. Hear all three accounts there before entering the clawed passage."
		end
		return
	end
	if id=="openCase" then return fork(f,add) end
	if id=="clawed" then
		if f.order=="hunt" and not f.defeat then return danger end
		return "The two level 100 guards range on the far side of the claw marks. You can reach the pack and the exit without entering their passage."
	end
	if id=="site" then
		if k=="bundle" or k=="relay" or k=="pack" or station[k] then
			local text
			if station[k] then text=mouth(f,add)
			elseif f.transmitted then text=F.directions(f)
			elseif k=="bundle" then text=fork(f,add)
			elseif f.order=="protect" then text=withdrawal(k,f,add)
			else text=F.directions(f) end
			if k=="pack" or station[k] then add("Call the infirmary.","infirmary") end
			if k=="bundle" then add("Check the clawed opening from here.","clawed") end
			return text
		end
		if k=="runners" or k=="gate" or k=="seal" or k=="vane" or k=="hide" then
			add("Read the enclosure drawing.","drawingNotes")
			return F.directions(f)
		end
	end
	if id=="accounts" then
		if f.heardBren then add("Bren Kord","brenCase") end
		if f.heardLysa then add("Lysa Dren","lysaCase") end
		if f.heardNara then add("Nara Peth","naraCase") end
		return "Recorded on the wire at the bundle. Collect any remaining statements there."
	elseif id=="report" then return report(f)
	elseif id=="confirmed" then return "Six. The outer toe curls up on the left. "..F.directions(f)
	elseif id=="retreat" then
		local c=CreatureObject(p)
		local tip=c:hasSkill("science_medic_novice") and "Medic  /  Keep a clear line to the wounded at the turn. " or c:hasSkill("outdoors_scout_novice") and "Scout  /  The doubled tracks mark the only exit. " or ""
		return tip..retreat
	end
	if replies[id] then return replies[id] end
	if k=="bundle" then return atFork(id,f,add) end
	if station[k] and f.transmitted then return filing(id,f,add) end
end

return F
