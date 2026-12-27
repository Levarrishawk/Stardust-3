local F={key="family",title="A Family Resemblance",last="succession",paid="paidFamily",filed="famFiled"}

local matches={
	field="portraitOrder",page="famMatch",answer="312",
	pieces={"Adra / two nicks","Neth / three nicks","Kelvi / one nick"},
	prompt="Fit a name to each portrait in the photographer's order. Match the cuts beside the chair to the nicks on the backs of the bands.",
	positions={"Plate A. Clasp on the far shoulder. One nick.","Plate B. Two shortened fingers. Two nicks.","Plate C. Whole hand. Three nicks."},
	errors={"The border beside the shifted clasp has only one nick.","Look at the short fingers again. Two cuts by the chair leg."},
	correct="All three borders line up. Which name did the public see last?",
	accept="Keep the matches. Examine the layers.",after="famLayers",result="matched"
}

local sequence={
	field="bandOrder",page="famOrder",answer="231",
	pieces={"Kelvi / cover band","Adra / first sockets","Neth / second pins"},
	prompt="Rebuild the public face from oldest to newest. Adra's sockets take Neth's pins. Kelvi's strip conceals the pin heads.",
	errors={"That band covers a fastening you still need. Start at the bare sockets.","The cover hides the holes for Neth's pins. It has to go on last."},
	correct="Adra, then Neth, then Kelvi. The same title stands above each name.",
	accept="Read the three appointments in order.",after="famKin",result="kin"
}

local notes={
	routine="Routine succession. The next officeholder needed a place for a name.",
	conceal="Concealment is plausible. A visitor saw only one temporary appointment."
}

function F.next(f)
	if not f.hands and f.portraitView then return "Compare all three hands on the saved F photograph." end
	if not f.backs and f.bandView then return "Read the recessed ends on the saved G photograph." end
	if not f.hands then return "From E take the left arch to F. Copy the portraits. The gilt bands at G can come first." end
	if not f.backs then return "Go down the left stair from F to G. Examine the gold bands." end
	if not f.matched then return "Fit the three names to the photographs by the chair." end
	if not f.lifted then return "Peel back the public name bands on the copy." end
	if not f.kin then return "Rebuild the public names, earliest first." end
	return "Give Bex the finding and choose your marginal note."
end

local function ready(f) return f.hands and f.backs end

function F.page(id,f,add,order)
	if id=="family" then
		if f.portraitView and not f.hands then add("F - enlarge the three portraits.","famHands") end
		if f.bandView and not f.backs then add("G - turn the bands over.","famBacks") end
		if ready(f) then
			if not f.matched then add("Match the border nicks.","famMatch")
			elseif not f.lifted then add("Lift the bands on the copy.","famLayers")
			elseif not f.kin then add("Put the names back.","famOrder")
			else add("Give Bex the finding.",f.familyFinding and "famNote" or "famFinding") end
		end
		if f.hands then add("Review the three hands.","famHands") end
		if f.backs then add("Review the fitter's lines.","famBacks") end
		return "A Family Resemblance / 150 credits\nTallis / One cloak, one clasp, three pictures. The catalogue calls all three Adra. I'd like to see what he's doing with his hands.\n\n"..F.next(f)
	elseif id=="famHands" and f.portraitView then
		if not f.hands then
			add("Turn plate A over. Could one man fit all three?","famMirror")
			add("The short fingers rule out a simple reversal.","famHandCopy","hands")
		end
		return "F / The chair bearer\nA. Clasp on the other shoulder. One nick beside the chair.\nB. Two fingers end at the first joint. Two nicks.\nC. All the fingers on that hand are whole. Three nicks.\n\nThe short hem and the bundle of staves are identical."
	elseif id=="famMirror" and f.portraitView and not f.hands then
		add("Compare the fingers again.","famHands")
		add("Keep the different hands with the border marks.","famHandCopy","hands")
		return "The clasp changes sides. The bundle changes hands. Turn B over as well and you still come up two fingertips short. A reversed print alone cannot explain the difference."
	elseif id=="famHandCopy" and f.hands then
		return "Later / Cataloguer's correction pending. I have retained all three borders.\n\n"..F.next(f)
	elseif id=="famBacks" and f.bandView then
		if not f.backs then
			add("Read the smooth public panels.","famFronts")
			add("Copy the recessed lines with their nicks.","famBackCopy","backs")
		end
		return "G / Fitter's lines on the inward ends\nTwo nicks. Adra of Tel Oss.\nThree nicks. Neth, daughter of Adra.\nOne nick. Kelvi, daughter of Neth.\n\nEach band turns a corner. The bright public face has a flat rectangle where a name would fit."
	elseif id=="famFronts" and f.bandView and not f.backs then
		add("Check the inward ends instead.","famBacks")
		return "Parallel strokes run the full width of each rectangle and stop exactly at its edge. The fitter left the metal on the return untouched."
	elseif id=="famBackCopy" and f.backs then
		return "Bex / An expensive way to put your daughter's name where only the man fitting the band could read it.\n\n"..F.next(f)
	elseif id=="famMatch" and ready(f) and not f.matched then
		return order(f,add,matches)
	elseif id=="famLayers" and f.matched and not f.lifted then
		if not f.topBand then
			add("Lift Kelvi's cover strip.","famLayers","topBand")
			return "The shifted clasp belongs to Kelvi. Her name is the last one visible. One corner of the copy lifts clear. Above it the word MARSHAL runs unbroken across the stone."
		end
		add("Lift Neth's band off the sockets.","famBare","lifted")
		return "Under Kelvi's strip are the heads of two pins and the name Neth. The face of the old band was levelled before the new one went on. The title still stands above both."
	elseif id=="famBare" and f.lifted then
		add("Replace the bands, oldest first.","famOrder")
		return "Two empty sockets flank Adra's name. Tallis reads the words above the exposed line. 'Marshal for the present sitting.' Somebody had a very long afternoon."
	elseif id=="famOrder" and f.lifted and not f.kin then
		return order(f,add,sequence)
	elseif id=="famKin" and f.kin then
		add("Put the finding to Bex.","famFinding")
		return "Adra of Tel Oss, Marshal for the present sitting.\nNeth, daughter of Adra, Marshal for the present sitting.\nKelvi, daughter of Neth, Marshal for the present sitting.\n\nTallis / Shall I keep reading 'present'?"
	elseif id=="famFinding" and f.kin and not f.familyFinding then
		add("One man, three different copies.","famOne")
		add("We can identify the remains in all three boxes.","famBones")
		add("Three relatives held the same temporary office.","famNote","familyFinding")
		return "Bex / The faces have been levelled by hand. The backs survived. What can I put in the index and stand by tomorrow?"
	elseif id=="famOne" or id=="famBones" then
		add("Reconsider the finding.","famFinding")
		return id=="famOne" and "Reversing a photograph moves a clasp. It cannot give a man two generations of daughters with commissions of their own." or
			"Bex / I can identify the name on a box. I can't tell you who's inside it. Keep to the hands, the family lines and the office."
	elseif id=="famNote" and f.familyFinding then
		add("Routine succession.","famReview","familyDraft","routine")
		add("Concealment is plausible.","famReview","familyDraft","conceal")
		return "The index will name three generations of Marshals. Each new name covered the last. Was replacement ordinary practice or did the family prefer its tenure to be hard to see? Choose a marginal note. Neither motive can be proved."
	elseif id=="famReview" and f.familyFinding and notes[f.familyDraft] then
		add("File this reading for 150 credits.",F.filed,F.last,f.familyDraft)
		add("Change the marginal note.","famNote")
		return "Adra, Neth and Kelvi each held temporary command. The names were deliberately replaced. The title survived. Occupants unknown.\n\n"..notes[f.familyDraft].."\n\nBex will keep this note with your name."
	end
end

function F.valid(id,f,key,v)
	if key=="hands" then return f.portraitView and not f.hands and (id=="famHands" or id=="famMirror") end
	if key=="backs" then return f.bandView and not f.backs and id=="famBacks" end
	if not ready(f) then return false end
	if key=="portraitOrder" then return id=="famMatch" and not f.matched end
	if key=="matched" then return id=="famMatch" and f.portraitOrder==matches.answer end
	if not f.matched then return false end
	if key=="topBand" then return id=="famLayers" and not f.topBand end
	if key=="lifted" then return id=="famLayers" and f.topBand end
	if not f.lifted then return false end
	if key=="bandOrder" then return id=="famOrder" and not f.kin end
	if key=="kin" then return id=="famOrder" and f.bandOrder==sequence.answer end
	if not f.kin then return false end
	if key=="familyFinding" then return id=="famFinding" end
	if key=="familyDraft" then return id=="famNote" and f.familyFinding and notes[v] end
	return key==F.last and id=="famReview" and f.familyFinding and notes[v] and f.familyDraft==v
end

function F.report(f)
	local comment=f.succession=="routine" and "Who kept ordering the replacements?" or "How much would a man pay for a monument that left his name off?"
	return "A Family Resemblance / Filed\nAdra, Neth and Kelvi each served as Marshal for the present sitting. The names changed. The title stood. The remains are unidentified.\n\n"..notes[f.succession].."\n\nBex / "..comment
end

return F
