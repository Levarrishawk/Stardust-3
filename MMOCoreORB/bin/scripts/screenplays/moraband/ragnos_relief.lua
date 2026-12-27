-- Adra's first sitting reconstructed at the existing stand. There is no
-- public court, actual convoy, timer or change to the historical call.
local A=require("screenplays.moraband.ragnos_agreement")
local U={key="relief",title="Until Relieved",last="relieved",paid="paidRelief",pay=300}

local function heading(s)
	return A.label("heading",s.heading) or "No agreed heading"
end

local function place(s)
	return s.one.." / Kova / "..s.two
end

local function cost(plan)
	if plan=="hold" then
		return "Hold the grain / All twelve go today. Three baking days lost down the line. The accounts say nothing about how much flour they had left."
	end
	return "Send the grain / The train keeps its schedule. Six keepers who have already given a season give three more paid days. Kova stays."
end

local function outcome(plan)
	if plan=="hold" then
		return "Otta / Did you see how quickly she went? Tallis had a whole speech ready for her.\n\nKova takes the low road with the others. On the third dawn the next escort takes the wagons out."
	end
	return "Otta / Kova wants to know if you mean three mornings counting this one. I told her I'd better ask. She has a piece of chalk in her hand.\n\nThe third dawn after the sitting. Six northern hands arrive. Kova makes her last mark and takes the low road."
end

local function schedule(plan)
	if plan=="hold" then
		return "Cup / One outrider beside Tesri, one escort beside Kova. Both keepers leave today. Repeat at all six fires. Twelve riders stay through the regular handover. The reserve buys three days of guarded storage."
	end
	return "Cup / A rider relieves Tesri today. Kova takes a separate paid watch. At the third dawn a northern hand relieves her. Repeat at all six fires. The reserve pays for the hires and three days. The escort rides with the grain."
end

local function history(f)
	local first=f.preference=="lamp" and "Lamp / Horn" or "Horn / Lamp"
	return "Historical leaf / "..first.." / Kova\nBoth staves fell. Adra took the disputed muster. The roll shows Kova arrived. Her hearing line is blank. All twelve work marks recur on the winter oil issue. The record tells us nothing of their later fate."
end

local function cue(s)
	if s.late then return "Wind back to the open interval. Read the release before the second stroke." end
	if not s.first then return "Call either officer to name the command. You can change the original order." end
	if not s.heard then return "Interrupt Tallis. Invite Kova while only one staff is down." end
	if not s.terms then
		return "Confer with "..(not s.horn and not s.lamp and "both houses" or not s.horn and "the Horn" or "the Lamp")..". Asking for terms leaves the second staff raised."
	end
	if s.issue then return s.why end
	if not s.coverage then return "Have Otta trace the handover at Cup. Apply it to all six fires." end
	if not s.witnessed then return "Read the protection for each house and obtain both marks on this copy." end
	if not s.read then return "Put the twelve aside by agreement. The two marks alone leave them on the roll." end
	if not s.closed then return "Now call the second house. The twelve names are already clear." end
	if not s.delivery then return "Give Kova the order aloud or folded. Both bind the officers." end
	return "Check the two leaves before signing this reading."
end

function U.next(f)
	local s=f.sitting
	local desk="Use the stand on the right rim of the court at E. "
	if not s.first then return "From B descend straight ahead. "..desk.."Take the staff for an alternate sitting." end
	return desk..cue(s)
end

local function status(s)
	if not s.first then return "No claim. The old watch is on duty." end
	if s.late then return "Both staves down. Adra holds the garrison and all twelve names." end
	if s.closed then return "Both staves down. Adra holds the garrison. The twelve are on a separate order." end
	if s.read then return "One staff down. The release was read. Twelve names are outside the suit." end
	return "One staff down. The "..s.one.." named the muster. Twelve names still on it."
end

local function transcript(s)
	local lines={status(s)}
	if s.first then
		if s.heard then
			lines[#lines+1]="Kova heard. Terms / Horn "..(s.horn and "given" or "pending")..", Lamp "..(s.lamp and "given" or "pending").."."
		else lines[#lines+1]="Kova waits beside the aisle." end
		if s.terms then
			lines[#lines+1]="Copy "..s.version.." / "..heading(s).."."
			lines[#lines+1]="Readback "..(s.coverage and "checked" or "pending")..". Marks / "..(s.markHorn and "Horn " or "")..(s.markLamp and "Lamp" or "")..(not s.markHorn and not s.markLamp and "none" or "")
		end
		if s.delivery then lines[#lines+1]="Separate order / "..s.delivery.."." end
	end
	return table.concat(lines,"\n")
end

local function hearing(s,add)
	if s.filed then
		add("Rehearse another sitting.","aidRun","restart")
		add("Review the filed leaves.","relief")
		return "Unpaid rehearsal / "..place(s).."\n"..cost(s.plan).."\n\n"..outcome(s.plan)
	end
	if s.late then
		add("Wind back one stroke.","aidRun","rewind")
		add("Try to read the release now.","aidLate")
		add("Order a patrol. Then discharge the twelve.","aidMarshal")
		return status(s).."\n\n"..(s.heard and "The sheet stayed on the desk. No release was read before the second staff." or "Tallis calls Kova. The docket already reads 'Kept for the king'.")
	end
	if not s.first then
		add("Call the Horn first.","aidCall","first","horn")
		add("Call the Lamp first.","aidCall","first","lamp")
		add("Hear Kova before either house.","aidEarly")
		add("Compare the two appointments.","aidTitles")
		return "Adra's court / Alternate sitting\nThe chair unfolds. Your staff fits the shallow hollow. Two officers face the crown. By the door a woman with one empty hand has been on her feet since before daylight."
	end
	if s.closed then
		if s.delivery then add("Check this reading with Bex.","aidConfirm") end
		add("Read the relief order aloud.","aidDelivery","delivery","aloud")
		add("Give Kova the order folded.","aidDelivery","delivery","folded")
		add("Test the Marshal's orders.","aidMarshal")
		add("Return to the interval and withdraw the reading.","aidRun","rewind")
	elseif not s.heard then
		add("Stop Tallis. Invite the empty hand.","aidKova","invite")
	elseif not s.terms then
		if not s.horn then add("Confer with the Horn. Ask for terms.","aidHorn") end
		if not s.lamp then add("Confer with the Lamp. Ask for terms.","aidLamp") end
	elseif not s.coverage then
		add("Arrange relief. Open the working sheet.","aidDraft")
		add("Ask Otta to check coverage.","aidCheck")
	elseif not s.witnessed then
		if not s.markHorn then add("Read the Horn's protection.","aidHornMark") end
		if not s.markLamp then add("Read the Lamp's protection.","aidLampMark") end
	elseif not s.read then
		add("Put a matter aside by agreement.","aidRelease")
	else
		add("Withdraw the reading before the stroke.","aidRun","rewind")
	end
	if not s.closed then
		add("Call the "..s.two..". Strike the second staff.",s.read and "aidClosed" or "aidMissed","stroke")
	end
	if s.terms then
		if s.coverage or s.closed then add("Amend the agreement.","aidDraft") end
		if not s.issue then add("Preview Kova's answer and the cost.","aidPrice") end
	end
	add("Change the first speaker.","aidRestart")
	return transcript(s).."\n\n"..(not s.heard and "Tallis / And now, by ancient right, the house of the..." or cue(s))
end

local fields={
	crew={"aidCrew","First six","Otta / Two by two at Cup. Who can stand beside the first keeper today? The next depot escort is three days away."},
	second={"aidSecond","Other six","Horn / Six escort the grain train. I can recall them today. Six northern keepers can come at the third dawn if you can cover the watch till then."},
	purse={"aidPurse","Reserve","Lamp / I'll spend it once. The depot needs guards for three days if the train stays. The northern hire includes three paid days for the keepers who hold over."},
	change={"aidChange","Handover","Otta / Tesri has nine hours to walk. Kova has one. The light must be tended by two people until the regular change. Who goes first and when?"},
	heading={"aidHeading","Heading","The Horn offers the field appointment as your heading. The Lamp offers the hereditary grant. Each officer still claims command."}
}
local order={"crew","second","purse","change","heading"}

local function draft(id,s,add)
	if id=="aidDraft" then
		local lines={"Working copy "..s.version.." / Changes cancel assent, readback, marks and any later call."}
		for _,k in ipairs(order) do
			local d=fields[k]
			add(d[2].." / "..(A.label(k,s[k]) or "choose"),d[1])
		end
		if s.issue=="consent" or s.consent then add("Ask the six through Kova.","aidConsent") end
		add("Trace Cup with Otta.","aidCheck")
		if s.consent then lines[#lines+1]="Six volunteers. Fixed paid watch to the third dawn." end
		lines[#lines+1]=s.why or schedule(s.plan)
		return table.concat(lines,"\n\n")
	end
	for _,k in ipairs(order) do
		local d=fields[k]
		if id==d[1] then
			for _,v in ipairs(A.options[k]) do
				if v[1]~=s[k] then add(v[2],"aidDraft",k,v[1]) end
			end
			add("Keep the present entry.","aidDraft")
			if k=="change" then add("Read the walking list.","aidWalk") end
			return d[3].."\n\nCurrent / "..(A.label(k,s[k]) or "open")
		end
	end
	if id=="aidConsent" and (s.issue=="consent" or s.consent) then
		if s.consent then
			add("Withdraw assent and reopen the sheet.","aidDraft","consent","withdraw")
		else
			add("Record six individual agreements on this copy.","aidDraft","consent","accept")
			add("Leave the agreement unsigned.","aidDraft")
		end
		return "Kova / Ask them one at a time.\n\nKova, Henn, Nama, Olun, Jori and Edd each agree to three paid days, ending at the third dawn after this sitting. A separate watch. Free to go on relief.\n\nThe train leaves under escort."
	elseif id=="aidCheck" then
		if s.issue then
			add("Correct this part only.",s.issue=="consent" and "aidConsent" or fields[s.issue][1])
			add("Return to the sheet.","aidDraft")
			if s.change=="endless" then add("See the twelve still on the roll.","aidWalk") end
			return "Coverage check / "..s.why
		end
		if not s.coverage then add("Apply the paired change to all six fires.","aidBack","back") end
		add("Review the working sheet.","aidDraft")
		return "Otta's readback / "..heading(s).."\n"..schedule(s.plan).."\n\n"..cost(s.plan)
	elseif id=="aidBack" and s.coverage then
		return "Otta / Cup, Flint, Cradle, Fork, Thorn, Hook. Two on duty at each, today and on the third dawn. Every outgoing keeper waits for a hand beside them.\n\n"..cost(s.plan)
	elseif id=="aidPrice" and not s.issue then
		return (s.plan=="hold" and "Kova / All twelve? Now? I must tell the others. They'll have put the kettle on." or "Kova / I'll mark the third dawn here. Tell the ones with a long way to go to start walking.").."\n\n"..cost(s.plan)
	end
end

local function proceedings(id,s,add,silent)
	if id=="aidRun" then return hearing(s,add) end
	if id=="aidEarly" then
		return "Kova / Relieve us.\n\nSentry / Release from which command?\n\nThe clerk has a clean sheet and nothing to write at the top. Keep the petition ready. Call the first claimant."
	elseif id=="aidTitles" then
		return "Horn / I lead until the army comes home. Our tents are still outside the gates.\n\nLamp / The siege ended yesterday. In peacetime my family keeps the fires.\n\nWhichever claim you call first will name the muster."
	end
	if not s.first then return end
	if id=="aidCall" and not s.heard then
		add("Interrupt. Call the empty hand.","aidKova","invite")
		add("Let Tallis call the "..s.two..".","aidMissed","stroke")
		local line=s.first=="horn" and "Six Fires. Still in the field. Still mine." or "I ask the court to honour my mother's grant. I claim the Six Fires."
		return (silent and "[First staff] " or "First staff / ")..s.one.." / "..line.."\n\nThe sentry unrolls the muster. Tallis takes another breath. 'And now, by ancient right, the house of the...'\n\nAn empty hand moves beside the door."
	elseif id=="aidMissed" and s.late then return hearing(s,add)
	elseif id=="aidLate" and s.late then
		add("Back up one stroke.","aidRun","rewind")
		return "The clerk lays your reading under tomorrow's business. Today's muster is already in Adra's bag. The two houses cannot strike a name off it now."
	elseif id=="aidMarshal" and (s.late or s.closed) then
		return "The Marshal orders six riders out. They go.\n\n"..(s.closed and "The twelve keepers are missing from his roll. Their relief is binding under a separate agreement. He cannot countermand it." or "He orders the twelve discharged. The sentry returns the muster with every name still there. The royal dismissal never came.")
	elseif id=="aidRestart" then
		add("Start again before the first staff.","aidRun","restart")
		return "Changing the first house starts a new sitting. Both interviews and the whole working sheet will be put away. Tallis keeps the historical call intact."
	elseif id=="aidKova" and s.heard then
		return (silent and "[Kova's sheet]" or "Kova, read by Otta").."\nThere are twelve of us. We came for one watch. Give us a day we can count to and let each of us go when relief comes. Don't send another village up here in our place.\n\nTallis / I can ask both houses for terms. The second staff stays up until you call it."
	end
	if not s.heard or s.late then return end
	if id=="aidHorn" and not s.horn then
		add("Record the field conditions.","aidRun","horn")
		return "Confer / Horn\nTwo on each hill. Put your relief beside the man whose place he's taking. Then he can walk. Six outriders are yours now. Six more ride with the grain. Guard it if you recall them. I give up no title."
	elseif id=="aidLamp" and not s.lamp then
		add("Record the household conditions.","aidRun","lamp")
		return "Confer / Lamp\nI'll spend the reserve once. I won't have you call up another village. I can pay for storage or for willing northern hands in three days. And I won't put my name under the Horn's command."
	end
	if not s.terms then return end
	if id=="aidHornMark" and s.coverage and not s.markHorn then
		add("Ask the Horn to mark this copy.","aidRun","markHorn")
		return "Horn / Copy "..s.version.." / "..heading(s).."\nMy field appointment stays in dispute. Two keepers on every hill throughout the change.\n\n"..schedule(s.plan)
	elseif id=="aidLampMark" and s.coverage and not s.markLamp then
		add("Ask the Lamp to mark this copy.","aidRun","markLamp")
		return "Lamp / Copy "..s.version.." / "..heading(s).."\nNo precedence conceded. One charge against the reserve. No new levy.\n\n"..schedule(s.plan)
	elseif id=="aidRelease" and s.witnessed and not s.read then
		add("Read the release into the opening.","aidRead","read")
		add("Call the second staff without reading.","aidMissed","stroke")
		add("Amend the draft.","aidDraft")
		return "Copy "..s.version.." / Both marks / "..heading(s).."\nSet aside these twelve on the agreed relief. Give each leave to go on handover. Preserve both claims to command.\n\n"..cost(s.plan)
	elseif id=="aidRead" and s.read and not s.closed then
		add("Call the "..s.two.." now.","aidClosed","stroke")
		add("Withdraw this reading.","aidRun","rewind")
		add("Change the agreement.","aidDraft")
		return "The clerk takes a second sheet and copies twelve names onto it. He draws a line below the last. The "..s.two.." is still waiting for your call."
	elseif id=="aidClosed" and s.closed then
		add("Read the order aloud.","aidDelivery","delivery","aloud")
		add("Fold the order and hand it to Kova.","aidDelivery","delivery","folded")
		add("Try giving the Marshal an order.","aidMarshal")
		return "Second staff / The "..s.two.." claims the garrison. Adra takes the disputed muster and the army goes with him. The clerk keeps the shorter sheet. Kova holds out her hand."
	elseif id=="aidDelivery" and s.delivery then
		add("Take the two leaves to Bex.","aidConfirm")
		add("Change the agreement.","aidDraft")
		return (s.delivery=="aloud" and "You call the names by the length of the walk. Udo gets the first start." or "Kova folds the sheet once more so the corner won't catch in her sleeve.").."\n\n"..outcome(s.plan)
	elseif id=="aidConfirm" and s.delivery then
		add(s.practice and "Finish the rehearsal. No fee." or "File these two leaves with Bex. 300 credits.",s.practice and "aidRun" or "relief","filed",s.leaf)
		add("Check the historical leaf.","aidHistory")
		add("Amend this copy instead.","aidDraft")
		return (s.practice and "Rehearsal" or "Bex / The old roll stays as we found it. Your reading goes on the next leaf.").."\n"..place(s).." / Copy "..s.version.." / "..heading(s).."\nBoth marks. Read before the second stroke. Order given "..s.delivery..".\n\n"..cost(s.plan)
	end
	return draft(id,s,add)
end

local function archives(id,f,add)
	local s=f.sitting
	if id=="aidHistory" then return history(f) end
	if id=="aidEvidence" then
		return "Tallis / The admission list, both rosters and the expenses survive. Otta worked out what the purse could buy. Those replies are our reading. Would either officer have signed? I can tell you what it would have cost them. That's as far as I can go."
	end
	if id=="aidWalk" then
		return "First away / Udo, Fennel, Sool, Tesri, Lirr, Marra.\nOther hands / Olun, Edd, Henn, Nama, Jori, Kova.\n\nOne pair per fire. Kova has the shortest walk. She is the last name Tallis calls."
	end
	if id=="aidRoles" then
		add("Stand for the Horn.","aidRoleHorn")
		add("Stand for the Lamp.","aidRoleLamp")
		add("Carry the chair.","aidRoleMarshal")
		add("Wait beside the line.","aidRoleKova")
		return "Tallis / Take one part. I'll cover the other three. Each person gets only the instructions they came in with."
	end
	local instructions={
		aidRoleHorn="Horn / Claim the garrison until it comes home. Guard the train. Keep two trained hands at every fire.",
		aidRoleLamp="Lamp / Assert your mother's grant. Spend the reserve once. Accept no new levy and concede no title.",
		aidRoleMarshal="Marshal / Appointment date ______. Unfold the chair. On the second stroke take the disputed muster. Give it up when the king raises his hand.",
		aidRoleKova="Kova / Stand off the line. Show an empty hand. Ask for all twelve. If they keep you waiting, ask for a man at the lowest fire."
	}
	if instructions[id] then
		add("Take another part.","aidRoles")
		return (f.style=="silent" and "[Silent sheet] " or "Tallis reads / ")..instructions[id]
	end
	if not s.filed then return end
	if id=="aidBex" then
		return "Bex / Who got the army? Adra. Exactly as before. It's the second sheet that changed.\n\n"..(f.limit=="rear" and "We still can't see behind that seal." or "We still can't date what came before that coat.").." "..(f.succession=="conceal" and "How much would you pay for a monument your name would never appear on?" or "Routine replacements, you thought. Who kept commissioning them?")
	elseif id=="aidOtta" then
		return "Otta / On the winter issue I count twelve old work marks. On your sheet...\n\n"..outcome(s.plan)
	elseif id=="aidTranscript" then
		return "Later / Personal transcript, copy "..s.version.."\n"..place(s).." / "..heading(s).."\nHorn and Lamp signed. Twelve set aside before the second staff. Order given "..s.delivery..".\n\n"..schedule(s.plan)
	elseif id=="aidOther" then
		local other=s.plan=="hold" and "send" or "hold"
		return "Tallis / Unpaid rehearsal of the other result\n"..cost(other).."\n\n"..outcome(other)
	end
end

function U.page(id,f,add,k)
	local function option(label,target,field,value)
		add(label,target,field and {job=U,field=field,value=value})
	end
	local s=f.relieved and A.load(f,true) or f.sitting
	local text=archives(id,f,add)
	if id=="relief" then
		if f.relieved then
			add("Later / Read the filed agreement.","aidTranscript")
			add("Bex / Who got the army?","aidBex")
			add("Otta / Compare the winter issue.","aidOtta")
			add("Tallis / Try the other ending.","aidOther")
			if k=="court" then add("Rehearse at the stand. No fee.","aidRun") end
			text="Until Relieved / Filed reconstruction\n"..place(f.sitting).."\n"..cost(f.relieved).."\n\nThe original admission list is on a separate leaf."
		else
			if k=="court" then add("Take the staff. Continue the sitting.","aidRun") end
			text="Adra's court / Alternate sitting\nTallis / You found the opening. Let's see what we could put through it. The replies are our conjecture. Bex offers 300 credits for a full reconstruction.\n\n"..U.next(f)
		end
		add("Read the historical leaf.","aidHistory")
		add("Would they really have agreed?","aidEvidence")
		add("Tallis / Read an individual part.","aidRoles")
		add("Directions from here.","route")
	elseif text then
		if k=="court" then add("Return to the stand.","aidRun") end
		add("Back to Until Relieved.","relief")
	elseif k=="court" then
		if id=="aidHint" then text="Tallis / "..cue(s)
		elseif id=="aidLog" then text=transcript(s)
		else text=proceedings(id,s,option,f.style=="silent") end
		if not text then return end
		if s.practice then text="Practice / "..text end
		if not s.filed and id~="aidHint" then add("Show me the next move.","aidHint") end
		if not s.filed and id~="aidLog" then add("Read back the sitting.","aidLog") end
		if id~="aidRun" then add("Return to the stand.","aidRun") end
		add("Until Relieved / Both leaves.","relief")
	else return end
	add("Expedition channel.","site")
	return text
end

function U.apply(f,action,k,save)
	if k~="court" or not f.interval then return false end
	local s=A.load(f,not not f.relieved)
	return A.apply(s,action.field,action.value,save)
end

return U
