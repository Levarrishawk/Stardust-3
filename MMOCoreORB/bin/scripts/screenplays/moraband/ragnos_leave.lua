-- The papers belong to Adra's first sitting. Moving the hand on a copy
-- identifies an opportunity. It cannot give the keepers a hearing in the record.
local L={key="leave",title="Leave to Speak",last="interval",paid="paidLeave",filed="appealFiled"}

-- These three details are outside the framing of the old title photographs.
-- Any visitor can collect them. Interpretations require the Marshal's report.
L.copies={
	line={"waitingStrip","Trace the narrow stop beside the stripes.",
		"B / A shallow cut leaves the processional edge. At the end, well clear of both staff pits, there is a little open hand. The entry beside it is indented one space."},
	horn={"oilReturn","Copy the Horn's lamp-oil return.",
		"C / The quartermaster has stitched a pay strip to the oil return. Six posts, two cuts beside each. A folded rider schedule is caught in the stitches."},
	lamp={"expenseLeaf","Copy the Lamp's torn request and accounts.",
		"D / The left edge of the request is gone. Half a ruling and the lower part of a clipped corner survive. The accounts are still attached."}
}

function L.offer(k,f,add)
	local copy=L.copies[k]
	if copy and not f[copy[1]] then add(copy[2],"appealCopy",copy[1]) end
end

local fires={
	{"Cup","Kova",1,"Tesri",9},
	{"Flint","Henn",4,"Udo",12},
	{"Cradle","Nama",3,"Lirr",8},
	{"Fork","Olun",6,"Fennel",11},
	{"Thorn","Jori",2,"Marra",7},
	{"Hook","Edd",5,"Sool",10}
}

local riders="Horn / Six trained outriders can ride today. Six more guard the grain train. Recall the escort and the wagons must stay under guard in the depot for three days."
local costs="Lamp / One reserve. Enough for three days of guarded storage, or the hire of six willing keepers from the northern stations. They can reach the fires in three days. The purse will pay for one expense."
local rule="'What both release before the stroke shall stand outside the suit.'"
local appeal="There are twelve of us. I was chosen because I can get here and back between lights. If I am to wait, send a man to the lowest fire."

local function houses(f)
	if f.preference=="lamp" then return "Lamp","Horn" end
	return "Horn","Lamp"
end

function L.next(f)
	if not f.palm then
		if not f.waitingStrip then return "From E climb to the speaking line at B. Trace the narrow stop beside the stripes." end
		if not f.formulaView then return "Examine the palm at J, down the middle stair from E." end
		return "Compare B's waiting place with the large palm at J on your copies."
	end
	if not f.voice and not f.request then
		return "Facing down the steps at B, take the left opening to C or the right to D. Work in either order. Saved copies travel with you."
	end
	if not f.voice then return f.oilReturn and "Match the oil marks at C to the pay strip." or "Return to B. Facing down the steps, go left to C for the oil return." end
	if not f.request then
		if not f.expenseLeaf then return "Return to B. Facing down the steps, go right to D for the torn request." end
		if not f.plasterView then return "Examine the plain band at I. From E descend through the right gallery at H." end
		return "Fit the impression from I against the request at D and check the accounts."
	end
	if not f.deposition then return "Ask Otta to read the petition in Kova's own words." end
	if not f.docket then return "Lay the admission strip against the two staff marks on your copy of B." end
	if not f.between then return "Find the opening for the petition on a copy of the call." end
	return "File the historical order and the opening you found with Bex."
end

local function history(f)
	local first,second=houses(f)
	return "Adra's first sitting / Admission strip\n1. "..first.." / Claim entered.\n2. "..second.." / Kept for the king.\n3. Kova, Cup / Arrived. Heard ______. Walk home, one hour.\n\nTallis / I can tell you exactly where she stood. I can't find a mark to say they ever heard her."
end

local function papers(f,add)
	if f.voice then add("Horn / Pay line and rider schedule.","appealRiders") end
	if f.request then
		add("Lamp / Exception and expenses.","appealCosts")
		add("Read the twelve names.","appealNames")
	end
	if f.deposition then
		add("Kova / Read the transcript.","appealWords")
		add("Otta / How far did they have to walk?","appealWalk")
	end
	if f.docket then add("Review the historical order.","appealHistory") end
end

-- Read-only leaves stay available after filing. Keep the names on a page
-- of their own so even the expanded list fits the sixteen selection slots.
function L.read(id,f,add)
	if id=="appealRiders" and f.voice then
		return "Pay line / Cup, the lowest fire. The broken lip is Kova's mark. The second belongs to Tesri.\n\n"..riders
	elseif id=="appealCosts" and f.request then
		add("Read the two columns.","appealNames")
		return rule.."\n\n"..costs
	elseif id=="appealNames" and f.joinedForm then
		local lines={"Request / 'Relieve us.' The last word spans both columns."}
		for i,fire in ipairs(fires) do
			lines[#lines+1]=fire[1].." / "..fire[2].." and "..fire[4]
			add(fire[2],"appealName"..(2*i-1))
			add(fire[4],"appealName"..(2*i))
		end
		if not f.allTwelve then add("Compare the two columns.","appealScope") end
		return table.concat(lines,"\n")
	elseif id:sub(1,10)=="appealName" and f.joinedForm then
		local index=tonumber(id:match("^appealName(%d+)$"))
		if not index or index<1 or index>12 then return end
		local fire=fires[math.ceil(index/2)]
		local col=index%2==1 and 2 or 4
		add("Back to all twelve.","appealNames")
		return fire[col].." / "..fire[1]..", "..(col==2 and "first" or "second").." column. Other keeper, "..fire[6-col]..".\n\nWalk home, "..fire[col+1]..(fire[col+1]==1 and " hour." or " hours.").." The mark for this hand is on the winter issue."
	elseif id=="appealWords" and f.deposition then
		return "Kova / Expedition transcript\n"..appeal
	elseif id=="appealWalk" and f.deposition then
		add("How far did Kova have to go?","appealDistance")
		add("Unfold the walking list.","appealHours")
		return "Otta / One hour to twelve. The six longest walks start at six different fires. Send those six first and every post still has somebody who knows that hill."
	elseif id=="appealDistance" and f.deposition then
		add("Unfold the walking list.","appealHours")
		return "Otta / Of the twelve? Least far. That's how you draw these jobs.\n\nOne hour on foot from Cup to her door."
	elseif id=="appealHours" and f.deposition then
		local lines={"Otta's walking list / Hours home on foot"}
		for _,fire in ipairs(fires) do
			lines[#lines+1]=fire[1].." / "..fire[2].." "..fire[3].."  |  "..fire[4].." "..fire[5]
		end
		add("Ask Otta about Kova.","appealDistance")
		return table.concat(lines,"\n").."\n\nTallis / I could call them by the length of the walk. Just this once."
	elseif id=="appealHistory" and f.docket then
		if not f.between then add("Try a place on a separate copy.","appealPlace") end
		return history(f)
	end
end

local function waiting(id,f,add)
	if id=="appealTrace" and not f.offLine then
		add("Follow the broad stripes to the court.","appealAisle")
		add("Follow the narrow cut out of the procession.","appealCompare","offLine")
		return "B / Tallis left out a line. It's set in from the edge, where he expected a direction to the caller.\n\n'One empty hand, from the lowest fire.'\n\nOne track runs down the stairs. A shallower cut turns aside and stops. Where should the entrant wait?"
	elseif id=="appealAisle" then
		add("Follow the other track.","appealTrace")
		return "There are two staff pits on this line. The entrant has no staff. Look to one side, where the shallow cut ends."
	elseif id=="appealCompare" and f.offLine then
		add("A second royal dismissal.","appealKing")
		add("An empty hand asks leave to speak.","appealPalm","palm")
		return "B / A palm the size of your own, out of the officers' way.\nJ / A palm as long as your arm. 'Give it up when the king raises his hand.'\n\nTallis / One gives leave. What does the little one do?"
	elseif id=="appealKing" then
		add("Compare the two hands again.","appealCompare")
		return "Tallis / I'd be surprised if the king had to wait beside the door. Read the entry as an arrival, with no staff and no claim to command."
	end
end

local function oil(id,f,add)
	if id=="appealOil" and not f.cupMatch then
		add("The crescent cut at Cradle.","appealCradle")
		add("The nicked cup at the lowest fire.","appealPay","cupMatch")
		add("The curved hook at the highest fire.","appealHook")
		return "C / Six posts, two work marks apiece. The cut beside the empty hand is a little cup with a chip out of its lip.\n\nLow to high / Cup, Flint, Cradle, Fork, Thorn, Hook. Two of the other cuts curve round too."
	elseif id=="appealCradle" or id=="appealHook" then
		add("Line up the cuts again.","appealOil")
		return id=="appealCradle" and "The crescent is smooth. It lacks the chip. Check the first fire." or "This mark has one open end. Look for the broken lip on the low hill."
	elseif id=="appealPay" and f.cupMatch then
		add("Enter Kova and keep the rider schedule.","appealVoice","voice")
		return "Cup / Pay to Kova. The same nick cuts the rim on the admission slip. She's the keeper they sent to the door.\n\n"..riders
	end
end

local function form(id,f,add)
	if id=="appealForm" and not f.reversedForm then
		add("Keep the writing as it lies in the plaster.","appealMirror")
		add("Reverse the impression from I.","appealFit","reversedForm")
		return "D / Only the right side of the request remains. Later brings up the used form pressed into the wet coat at I. The letters run backwards. At the edge of the print a thin line stops."
	elseif id=="appealMirror" then
		add("Try the print again.","appealForm")
		return "The clipped corners face away from each other and the hand runs backwards. Turn the print over."
	elseif id=="appealFit" and f.reversedForm then
		add("Line up the outer edges of the sheets.","appealEdges")
		add("Join the half rulings at the clipped corner.","appealScope","joinedForm")
		return "The copies now read the same way. A pen line slopes down to the cut on I. At the clipped corner on D another descends at the same angle. The sheets are different widths."
	elseif id=="appealEdges" then
		add("Try the join again.","appealFit")
		return "One half of the ruling ends a finger above the other. Bring the clipped corners together."
	elseif id=="appealScope" and f.joinedForm then
		add("Read all twelve names.","appealNames")
		add("Only the hand who carried it.","appealOne")
		add("Both columns. All twelve keepers.","appealBudget","allTwelve")
		return rule.."\n\nOn the face, 'Relieve us.' The word 'us' starts over the first column and ends over the second. Six names under each.\n\nWhom did the empty hand speak for?"
	elseif id=="appealOne" then
		add("Read the whole line.","appealScope")
		return "One hand carried the paper. Both columns stand under the request. Follow the last word all the way across."
	elseif id=="appealBudget" and f.allTwelve then
		add("Keep the request and the Lamp's accounts.","appealRequest","request")
		add("Check the names.","appealNames")
		return costs.."\n\nLater / It's the same sum entered twice in pencil. Once in ink."
	end
end

local function call(id,f,add)
	local first,second=houses(f)
	if id=="appealOtta" and f.deposition then
		add("Lay the admission strip against the staff marks.","appealHistory","docket")
		add("Ask Otta about the walk home.","appealWalk")
		return "Kova, read by Otta\n"..appeal.."\n\nTallis / I put that line in with 'stand straight' and 'take breath'. I didn't call her."
	elseif id=="appealPlace" then
		add("Before the "..first..".","appealBefore")
		add("Between the two staves.","appealBetween","between")
		add("After the "..second..".","appealAfter")
		add("Tallis, read me the rule.","appealHint")
		add("Look at the original order.","appealHistory")
		return "Working copy / "..first.." first. "..second.." second.\n\nThe first staff names the command. The second puts the disputed roll in the Marshal's keeping. Where could both houses have set the twelve aside?"
	elseif id=="appealBefore" or id=="appealAfter" or id=="appealHint" then
		add("Move the empty hand on the copy.","appealPlace")
		if id=="appealBefore" then return "Release from which command? The first claim has yet to name it. Let the first officer speak." end
		if id=="appealAfter" then return "That's where Kova stood. The roll was already in Adra's hands. Go back one stroke." end
		return rule.."\n\nTallis / One officer has to name the garrison. Stop me before I call the other."
	elseif id=="appealBetween" and f.between then
		add("File the two orders separately with Bex. 150 credits.","appealFiled","interval")
		add("Check the historical order first.","appealHistory")
		return "Original / "..first..", "..second..", Kova. No hearing recorded.\nWorking copy / "..first..", Kova, "..second..". Both houses could have agreed to release the twelve before the second stroke.\n\nBex / Could have. Keep those words in."
	end
end

function L.page(id,f,add)
	if id=="leave" then
		if not f.palm then
			if f.waitingStrip and f.formulaView then
				if f.offLine then add("Compare the two palms.","appealCompare")
				else add("Follow the track at B.","appealTrace") end
			end
			return "Tallis / I've been over Adra's first sitting. There's a line I never called. Bex offers 150 credits if we can put it back in the right place.\n\n"..L.next(f)
		end
		if not f.voice and f.oilReturn then
			if f.cupMatch then add("C / Read the pay line.","appealPay")
			else add("C / Match the oil marks.","appealOil") end
		end
		if not f.request and f.expenseLeaf and f.plasterView then
			if f.allTwelve then add("D / Read the accounts.","appealBudget")
			elseif f.joinedForm then add("D / Read the joined request.","appealScope")
			elseif f.reversedForm then add("D / Fit the ruling.","appealFit")
			else add("D / Compare the impression from I.","appealForm") end
		end
		if f.voice and f.request then
			if not f.deposition then add("Ask Otta to read Kova's appeal.","appealOtta","deposition")
			elseif not f.docket then add("Set the admission strip against the staff marks.","appealHistory","docket")
			elseif not f.between then add("Try a place on the working copy.","appealPlace")
			else add("Compare the two orders for Bex.","appealBetween") end
		end
		papers(f,add)
		local line=f.voice and "Kova, Cup" or "One empty hand, from the lowest fire"
		return "Admission list / "..line..".\n\n"..L.next(f)
	elseif id=="appealPalm" and f.palm then
		return "Tallis / One empty hand, from the lowest fire.\n\nHe copies it back onto the admission list. There's no name beside it. There is a cut like a cup with a chip in the lip.\n\n"..L.next(f)
	elseif id=="appealVoice" and f.voice then
		return "Later / Entered against the empty hand. Kova, keeper at Cup. I have the escort schedule.\n\n"..L.next(f)
	elseif id=="appealRequest" and f.request then
		return "Bex / Both houses, before the stroke. Keep that line with the twelve names. We'll need the accounts too.\n\n"..L.next(f)
	end
	if not f.palm then
		if f.waitingStrip and f.formulaView then return waiting(id,f,add) end
	elseif f.voice and f.request then
		return call(id,f,add)
	else
		if not f.voice and f.oilReturn then
			local text=oil(id,f,add)
			if text then return text end
		end
		if not f.request and f.expenseLeaf and f.plasterView then return form(id,f,add) end
	end
end

function L.valid(id,f,field,value)
	if not f.inheritance or f.interval or value~="1" or f[field] then return false end
	if not f.palm then
		return f.waitingStrip and f.formulaView and (field=="offLine" and id=="appealTrace"
			or field=="palm" and id=="appealCompare" and f.offLine)
	end
	if field=="cupMatch" or field=="voice" then
		return not f.voice and f.oilReturn and (field=="cupMatch" and id=="appealOil"
			or field=="voice" and id=="appealPay" and f.cupMatch)
	end
	if not f.request then
		return f.expenseLeaf and f.plasterView and (field=="reversedForm" and id=="appealForm"
			or field=="joinedForm" and id=="appealFit" and f.reversedForm
			or field=="allTwelve" and id=="appealScope" and f.joinedForm
			or field=="request" and id=="appealBudget" and f.allTwelve)
	end
	if not f.voice then return false end
	if field=="deposition" then return id=="leave" end
	if not f.deposition then return false end
	if field=="docket" then return id=="leave" or id=="appealOtta" end
	if not f.docket then return false end
	return field=="between" and id=="appealPlace" or field=="interval" and id=="appealBetween" and f.between
end

function L.report(f,add)
	local first,second=houses(f)
	papers(f,add)
	return "Leave to Speak / Filed\nThe register puts Kova after the "..second..". It records her arrival and leaves the hearing blank.\n\nOn your copy she stands between the "..first.." and the "..second..". That was the opening for an agreement. The record says nothing about whether the officers would have made one."
end

return L
