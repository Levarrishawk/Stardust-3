-- The live channel, the player's notebook and the Ministry copy are separate.
-- Persist decisions, never free text. Only a retained note can show a transcript.
local R={}
local replies={
	welcome={
		label="No. Go on in.",
		answer="One small scuff follows, like the bottom of a door opening outwards.",
		note="Pickup / Did I wake him?\nMy answer / No. Go on in.\nOne short scuff. The camera shows no movement.",
		later="Omor / I've drawn that street from outside so many times. I'd forgotten there might be somebody on the inside listening for the children."
	},
	ask={
		label="Who are you?",
		answer="Your own words come back through the pickup, a little thinner. Nothing answers them.",
		note="Question left unanswered / Who are you?\nReturn / My own words. Speaker line left blank.",
		later="Omor / The form wanted a name. I left the line empty. I could tell you who asked the second question. That's as far as I could get."
	},
	listen={
		label="Listen without answering.",
		answer="Another pair of feet follows the first. One, two, a long stride over the third. Four.",
		note="First interval / One. Two. Long pause. Four.\nSecond interval / One. Two. Long pause. Four.",
		later="Dessa / I made a second pair of feet. Here. I haven't fastened them to anything. I don't think I will."
	},
	clean={
		note="Equipment check / The new pad stops the return spring striking the frame. Both feet accounted for. Room channel closed.",
		later="Pat / The stop has a new pad. I have ordered a spare.\n\nOmor / Did you ever try the door the other way? It took me three nights to think of lifting it."
	}
}

function R.read(f)
	local open=f.presentation=="full" or f.presentation=="trace"
	f.channel=f.crossing and (f.channel=="closed" or (open and f.channel=="open")) and f.channel or false
	f.outcome=false
	if f.channel=="closed" then
		f.outcome="clean"
	elseif f.channel=="open" and (f.reply=="welcome" or f.reply=="ask" or f.reply=="listen") then
		f.outcome=f.reply
	end
	f.watchNote=f.outcome and (f.watchNote=="keep" or f.watchNote=="omit") and f.watchNote or false
	f.pair=f.watchNote and f.pair=="omor_dessa"
	f.handover=f.pair and f.handover=="filed"
end

local function report(f)
	local title=f.title=="later" and "A later assertion of precedence." or "An earlier tradition, possibly renewed here."
	local front=f.display=="mill" and "Mill house first." or "Kiln Row first."
	return "Ministry copy  /  "..front.." Vadr paid for a mill house. Ruva drew Kiln Row on the back of the stone cut from her doorstep after six families were evicted.\n\nThe expanded title crosses a repair. "..title.."\n\nThe second knock came from the modern return spring striking its stop. Padding the stop removed it.\n\nNext watch  /  Omor Rikan and Dessa Marrin."
end

local function question(id,f,add)
	add("Close the channel and finish quietly.","wPrivacy","channel","closed")
	for _,k in ipairs({"welcome","ask","listen"}) do
		add(replies[k].label,"wAnswer","reply",k)
	end
	if id=="wPending" then
		return "The controls are where you left them. The question is still on the pad.\n\n'Did I wake him?'\n\nYou can close the line without answering."
	end
	if f.presentation=="trace" then
		return "Room channel  /  Written trace\n\nStep 1    Step 2    [long interval]    Step 4\nPickup, close / Did I wake him?\nCamera / No movement.\n\nBoth model feet are on the bench."
	end
	return "Two steps cross the empty burial room.\n\nA long interval.\n\nA fourth.\n\nA small voice, quite close to the pickup. 'Did I wake him?'\n\nNothing on the camera moves. Both little feet lie on the bench."
end

local function revisit(id,f,add)
	if id=="wFiled" then
		add("Read the Ministry copy.","wPublic")
		add("Ask how the next watch went.","wLater")
		if f.watchNote=="keep" then add("Open my private note.","wPrivate") end
		add("Try the spring on the spare bench.","wPractice")
		add("Walk either street again.","hWalks")
		add("Hear the other catalogue introduction.","wOther")
		add("Ask Dessa to turn the house over.","wTurn")
		local photo=f.hereJ and f.framing=="share"
		if photo then add("See Omor's last photograph.","wPhoto") end
		return "Omor writes a second name on the duty sheet and moves his chair along a little.\n\nOmor / Dessa's taking the next one with me. She says she needs the end of the table with the good light.\n\nThe report has gone to the Ministry."..
			(photo and "\n\nYour copy ends with a photograph taken at the height of the little door, looking out." or "")
	elseif id=="wPublic" then
		add("Back to the case.","wFiled")
		return report(f)
	elseif id=="wLater" then
		add("Back to the case.","wFiled")
		return replies[f.outcome].later
	elseif id=="wPrivate" and f.watchNote=="keep" then
		add("Close my notebook.","wFiled")
		return "Personal notebook  /  Kept off the Ministry copy\n\n"..replies[f.outcome].note
	elseif id=="wOther" then
		add("Hear the other opening of the translation, too.","tAlternate")
		add("Back to the case.","wFiled")
		local alt=f.title=="later" and "An earlier tradition, possibly renewed here." or "A later assertion of precedence."
		return "Ilin turns over the unused proof. '"..alt.."'\n\nIlin / The repair dates the lettering. It can't tell us who first used the words. I've left your printed entry as it was."
	elseif id=="wPhoto" and f.hereJ and f.framing=="share" then
		add("Back to the case.","wFiled")
		return "Your copy ends with a view out of the recess. Omor used your low angle. The two broken uprights look like gateposts. Beyond them, at the height of somebody sitting down to work, the whole way out."
	elseif id=="wTurn" then
		add("Open the folding model.","hWalks")
		return "You ask Dessa to turn the little house over for you.\n\nThis time she puts it in your hands.\n\nDessa / You know the way."
	end
end

function R.resume(f,add)
	if f.handover then add("Read the filed report and revisit the bench.","wFiled")
	elseif f.pair then add("Check the handover before sending.","wProof")
	elseif f.watchNote then add("Put two names on the duty sheet.","wPair")
	elseif f.outcome then add("Decide what to keep in my notebook.","wPrivacy")
	elseif f.channel=="open" then add("Return to the unanswered question.","wPending")
	else add("Finish at the bench.","wClear") end
end

function R.page(id,f,add)
	if not f.crossing then return end
	if f.handover then return revisit(id,f,add) end
	if not f.channel then
		if id~="wClear" then return end
		add("Finish here. Close the room channel.","wPrivacy","channel","closed")
		if f.presentation~="quiet" then
			add("Leave the room channel open a moment.","wHeard","channel","open")
		end
		return "Dessa unhooks the walking arm. You put away the instrument. Both feet of the model are lying on the bench, one beside the other.\n\nOmor / That's all I needed you to try. Thank you for staying."
	end
	if not f.outcome then
		if id=="wHeard" or id=="wPending" then return question(id,f,add) end
		return
	end
	if id=="wAnswer" and f.channel=="open" and not f.watchNote then
		add("Close the line. Put away the watch sheet.","wPrivacy")
		if f.presentation=="trace" then
			local result=({welcome="One short scuff. The picture stays still.",ask="Your question returns. No further words.",listen="Second set / One. Two. Long interval. Four."})[f.outcome]
			return "Written trace  /  "..result.."\n\nSpeaker line left blank."
		end
		return replies[f.outcome].answer.."\n\nOmor takes his hand off the controls. Neither of you writes a name."
	elseif id=="wPrivacy" and not f.watchNote then
		add("Keep no personal note.","wPair","watchNote","omit")
		add("Keep a private note in my own case.","wPair","watchNote","keep")
		local kind=({welcome="a transcript and your answer",ask="your unanswered question",listen="the two intervals",clean="the equipment check"})[f.outcome]
		return "The room channel is closed. The Ministry gets the findings and the repair. The watch stays out of the public copy either way.\n\nWould you like to keep "..kind.." in your own case?"
	elseif id=="wPair" and f.watchNote and not f.pair then
		add("Assign the next watch to Omor and Dessa.","wProof","pair","omor_dessa")
		return "Omor / I used to put ditto marks down this column. Took me longer to ask for another chair than it took them to bring it.\n\nDessa / Give me the pencil. I can spell my own name."
	elseif id=="wProof" and f.pair then
		add("Confirm the handover. Receive 10,000 credits plus a 25,000 bonus.","wFiled","handover","filed")
		add("Leave the report on the desk for now.","things")
		return report(f).."\n\nOmor waits for you to sign."
	end
end

function R.apply(id,f,action,value,save)
	if not f.crossing or f.handover then return false end
	if action=="channel" and not f.channel and id=="wClear" and
		(value=="closed" or (value=="open" and f.presentation~="quiet")) then
		save(action,value)
	elseif f.channel=="open" and not f.outcome and (id=="wHeard" or id=="wPending") then
		if action=="channel" and value=="closed" then save(action,value)
		elseif action=="reply" and (value=="welcome" or value=="ask" or value=="listen") then save(action,value)
		else return false end
	elseif action=="watchNote" and id=="wPrivacy" and f.outcome and not f.watchNote and
		(value=="omit" or value=="keep") then
		save(action,value)
	elseif action=="pair" and id=="wPair" and f.watchNote and not f.pair and value=="omor_dessa" then
		save(action,value)
	elseif action=="handover" and id=="wProof" and f.pair and value=="filed" then
		save(action,value)
	else return false end
	return true
end
return R
