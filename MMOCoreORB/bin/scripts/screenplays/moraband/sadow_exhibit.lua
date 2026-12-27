-- The travelling exhibit belongs to this visitor. Playback has no world effects.
local P=require("screenplays.moraband.sadow_prisoners")
local X={}
local programmes={
	audience={
		name="Let them see him leave.",preview="depAudience",check="depCheckAudience",seen="sawAudience",
		scene="The work lamps fade. Two white points hang in the water. A third stirs at the foot of the lid. For a breath it hangs between the other two. Then there's only the pair.\n\nAs the work lamps come up, Vessa steps out from behind the screen with the cord still in her hand.",
		response="Bray: I knew it was in the tray. I looked up at the ceiling anyway.\nVessa puts the operator's account immediately after the show. Pip keeps the audience copy in one piece."
	},
	operators={
		name="Bring the operators out front.",preview="depOperators",check="depCheckOperators",seen="sawOperators",
		scene="Full light. A hand lifts a shutter. Another takes its place. The visitor behind the screen feels the fourth cord twitch with every change. One pull and the lights go out together.\n\nNow the visitor changes places. From the walk, those three movements make one light climb.",
		response="Vessa: I've rigged a second tray where the fourth operator can see.\nBray adds the first few seconds he missed. Pip starts each visit behind the screen."
	}
}
local answers={
	grave={"He expected a burial.","Bray: Somebody certainly went to the trouble of making room for one."},
	show={"A show like this would do without him.","Bray: An empty place and a full house. Yes, I can see it."},
	witness={"We know what the audience saw.","Bray: And what the person on the other side couldn't see. I'll leave it there."}
}
local function evidence(f)
	if not P.captionText(f) then return "The fourth bay caption is missing from the folio." end
	return "The numbered windows match the pulls. Lower lamps lift the reflection. The common cord clears all three shutters.\nJ. "..P.captionText(f)..
		"\nIvo's correction. Five points on the print, three in each exposure. No course established."
end

function X.office(k)
	return k=="desk" or k=="vessa" or k=="bray"
end

function X.greeting(k,f)
	if not f.showing then return end
	local front=f.showing=="operators"
	if k=="vessa" then
		return front and "There's a second tray for the operator now. Nobody has to take the audience's word for it." or
			"The minute the lamps come up I bring the fourth operator out. People always look down at those hands."
	elseif k=="pip" then
		return front and "Starting position saved. Behind the screen, with the fourth cord underfoot." or
			"Audience copy ready. One uninterrupted departure, followed by Vessa's account."
	elseif k=="bray" then
		if answers[f.homecoming] then return answers[f.homecoming][2] end
		return front and "Bray: I've put back the part I missed. You can see the first hand move." or
			"Bray: The image was in a tray. I still caught myself looking at the ceiling."
	end
end

function X.draft(id,f,add)
	if not P.captionText(f) then return "Pip: The signed caption from J is missing. I cannot file this copy." end
	local choice=f.exhibitDraft
	local item=programmes[choice]
	if id=="depLater" then
		add("Return to the proposals.","depExhibit")
		return "Pip: The previews are still here. I have left the name of the first showing blank."
	end
	if item and id==item.preview then
		add("Read the exhibit notes before filing.",item.check)
		add("Hear the other proposal.","depExhibit")
		add("Decide later.","depLater")
		return "Preview. "..item.name.."\n\n"..item.scene
	elseif item and id==item.check and f[item.seen] then
		add("Confirm this first showing. 300 credits.","depSigned",{showing=choice})
		add("Change the programme.","depExhibit")
		add("Leave it unsigned.","depLater")
		return item.name.."\n\n"..evidence(f).."\n\nBoth versions can be replayed. Your first showing is permanent."
	end
	for _,key in ipairs({"audience","operators"}) do
		local option=programmes[key]
		add((f[option.seen] and "Preview again. " or "Preview. ")..option.name,option.preview,
			{exhibitDraft=key,[option.seen]="1"})
	end
	if item and f[item.seen] then add("Review my draft. "..item.name,item.check) end
	add("Decide later.","depLater")
	return "The Ministry wants a travelling exhibit. Which part should a visitor see first?\n\nBray: Give them the dark. Let them see him leave before they know there's a trick.\n\nVessa: Let them take the fourth cord first. They'll know whose hands to look for."
end

function X.file(p,id,f,changes,save)
	if not P.captionText(f) then return false end
	if changes.showing then
		local item=programmes[changes.showing]
		if not item or f.showing or id~=item.check or f.exhibitDraft~=changes.showing or not f[item.seen] then return false end
		save("showing",changes.showing)
		if not f.paidDeparture then
			save("paidDeparture","1")
			CreatureObject(p):addBankCredits(300,true)
			CreatureObject(p):sendSystemMessage("The Last Departure - the Ministry deposited 300 credits for your travelling exhibit.")
		end
	elseif changes.exhibitDraft then
		local item=programmes[changes.exhibitDraft]
		if not item or not changes[item.seen] then return false end
		save("exhibitDraft",changes.exhibitDraft)
		save(item.seen,"1")
	else return false end
	return true
end

local function question(f,add)
	local answer=answers[f.homecoming]
	if answer then return "Bray asked whether he meant to come back.\n\nYou: "..answer[1].."\n"..answer[2] end
	for _,key in ipairs({"grave","show","witness"}) do
		add(answers[key][1],"depReply"..key,{homecoming=key})
	end
	return "Bray: Do you suppose he meant to come back?\n\nIf you answer, Bray will remember it. The exhibit is already paid for."
end

function X.answer(id,f,changes,save)
	if id~="depQuestion" or f.homecoming or not answers[changes.homecoming] then return false end
	save("homecoming",changes.homecoming)
	return true
end

function X.archive(id,f,add)
	local item=programmes[f.showing]
	if not item then return end
	if id=="depQuestion" or id:match("^depReply") then
		add("Return to the exhibit.","depArchive")
		return question(f,add)
	end
	if id=="depNotes" then
		add("Return to the exhibit.","depArchive")
		return evidence(f)
	end
	if id=="depPilot" then
		add("Return to the exhibit.","depArchive")
		if f.firstGuess=="course" then return "Ivo: I plotted that course too. I still have the line. Today I watched it lift off the lid and disappear." end
		if f.firstGuess=="rite" then return "Ivo: You said a ceremony. All right, how much for a ticket to the next performance?" end
		return "Ivo: You wanted more evidence. I've got a fourth sheet for you. It's the bill for three days on the ground."
	end
	local mode=id=="depReplayO" and "operators" or id=="depReplayA" and "audience" or f.showing
	local other=mode=="audience" and "operators" or "audience"
	add("Replay privately. "..programmes[mode].name,mode=="audience" and "depReplayA" or "depReplayO")
	add("Replay privately. "..programmes[other].name,other=="audience" and "depReplayA" or "depReplayO")
	add("Read the evidence and Ivo's correction.","depNotes")
	add("Ask Ivo about my first guess.","depPilot")
	add(f.homecoming and "Recall my answer to Bray." or "Hear Bray's last question.","depQuestion")
	add("Rehearse the lights privately.","depDry")
	if id=="depReplayO" or id=="depReplayA" then
		return "Private replay. "..programmes[mode].name.."\n\n"..programmes[mode].scene
	end
	return "First showing. "..item.name.."\n\n"..item.response
end
return X
