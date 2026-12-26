-- The Previous Expedition. Senna has the departure record. Only the two
-- records desks can join the return tracks to the temporary permits.
local E={}
local function hall(k) return k=="senna" or k=="tablets" end
local function security(k) return k=="appeal" or k=="nul" end
local function desk(k) return k=="returns" or security(k) end

function E.valid(k,f,flag,value)
	if flag=="crewJob" then return hall(k) end
	if flag=="roll" then return hall(k) and f.crewJob end
	if flag=="nearTrack" or flag=="farTrack" then return k=="returns" and f.roll end
	if flag=="spool" then return k=="returns" and f.nearTrack and f.farTrack end
	if flag=="marks" then return security(k) and f.roll end
	if flag=="permits" then return security(k) and f.marks end
	if flag=="transfer" then return desk(k) and f.spool and f.permits end
	if flag=="ritSigned" then return desk(k) and f.transfer end
	if flag=="claims" then
		return desk(k) and f.ritSigned and (value=="sealed" or value=="numbers")
	end
	return true
end

function E.isDraft(id)
	return id=="eSeal" or id=="eNumbers"
end

local function resume(k,f,add)
	if f.claims then
		add("Read the filed claim receipt.","eReceipt")
		if hall(k) or desk(k) then add("Has a family written back?","eReply") end
	elseif not f.roll then
		if hall(k) then add("Run the departure roll.","eRoll") end
	elseif f.spool and f.permits then
		if desk(k) then
			if f.ritSigned then add("Open the two claim forms.","eChoices")
			elseif f.transfer then add("Call Senna about her signature.","eWhy","ritSigned")
			else add("Lay the two records side by side.","eCompare") end
		end
	elseif k=="returns" and not f.spool then
		add("Thread the uncut spool.","eCut")
	elseif security(k) and not f.permits then
		if f.marks then add("Check the pay office ledger.","eLedger")
		else add("Open the pass and permit book.","ePass") end
	end
end

function E.site(k,f,add)
	if hall(k) and not f.crewJob then
		add("The Previous Expedition - ask Senna about the crew.","eOffer")
	elseif f.crewJob and (hall(k) or desk(k)) then
		add(f.claims and "The Previous Expedition - correspondence." or "The Previous Expedition - open the return.","eFile")
	end
end

local function census(p)
	local r=readScreenPlayData(p,"MorabandDreshdae","census")
	if r=="households" or r=="quarry" then return r end
end
local function academy(p)
	return readScreenPlayData(p,"MorabandAcademy","filed")=="1"
end
local function notes(p,k,f,add)
	resume(k,f,add)
	if f.roll then add("Play the departure roll again.","eRoll") end
	if f.spool then add("Read the return transcript.","eTranscript") end
	if f.permits then add("Read the four permit marks and balances.","eLedger") end
	if f.ritSigned then
		add("Read Senna's statement.","eWhy")
		add("Ask the clerk how numbered claims work.","eClerk")
	end
	if f.transfer and academy(p) then add("Ask Omor about the Academy roll.","eClass") end
	if f.claims then
		return "The Previous Expedition  /  Four claims filed. Ask Senna in the study hall or check the circuit at Returns or Security for correspondence."
	end
	if not f.roll then return "Hear the departure roll with Senna Rit at the translation table, east of the study hall issue board. Listen for the switch on the recorder." end
	local d="Returns D  /  Follow the west wall of the study hall north past the far directory. Turn west to the light table."
	local s="Security  /  Follow the east wall north past the directory. Bend west, then turn north to Nul's counter."
	if f.spool and f.permits then return "Both records are in. Compare them at either desk and speak to Senna over the circuit.\n\n"..d.."\n"..s end
	if f.spool then return "The uncut spool is on file. Check the passes and permits.\n\n"..s end
	if f.permits then return "Four permits on file. Check the return recording.\n\n"..d end
	return "Both desks have a copy of the departure roll. Visit in either order.\n\n"..d.."\n"..s
end

local function departure(k,id,f,add)
	if not hall(k) and not f.roll then return end
	if id=="eOffer" and not f.crewJob then
		add("Who took the photograph?","ePhoto")
		add("I'll trace the other four. Play the roll.","eRoll","crewJob")
		add("Put the photograph back.","site")
		return "Senna Rit  /  Six of us on the steps of that crawler. Two names on the return. I've spent years telling four families we didn't leave anyone out there. Pela's sister says she'd take my word for it if she could cash my word at the pay office. There's a 500-credit fee for tracing the claims."
	end
	if id=="ePhoto" and not f.crewJob then
		add("Look at the return again.","eOffer")
		return "Senna  /  The camera took it every time the gate went up. See the one boot on the bottom step? That's me. First time out, and the only picture of me arriving anywhere is of me leaving."
	end
	if id=="eRoll" and f.crewJob then
		add("Listen for the driver's answer.","eDriver")
		return "Porr  /  Evin Porr, leader. Present. Senna Rit?\n[click] Here. [click]\nPorr  /  Pela Nesh, driver?\n[click] Here. She's got both feet on the brake. [click]\nPorr  /  Tav Olt? Suri Dak? Jex Rill?\nThree voices in turn  /  Here. Here. Here.\n\nSenna is holding the thumb switch in the photograph."
	end
	if id=="eDriver" and f.crewJob then
		if not f.roll then
			add("Pela answered for herself.","eSelf")
			add("The leader counted an empty seat.","eAbsent")
			add("Senna answered twice. Check the return.","eReady","roll")
		else add("Return to the expedition file.","eFile") end
		return "Under the second pair of clicks a woman at the wheel shouts, 'Get the block under it, Rit!' The recorder stays in Senna's hand. Who answered Porr for the driver?"
	end
	if id=="eSelf" or id=="eAbsent" then
		add("Play the roll again.","eRoll")
		return id=="eSelf" and "The answer overlaps the shout from the wheel. Listen for who is close enough to click the recorder." or
			"Pela is in the photograph, leaning on the brake. A voice from the wheel asks Rit for the block."
	end
	if id=="eReady" then
		add("Open the two requests.","eFile")
		return "Senna  /  I put the block under it. She made me show her which side of the wheel before she'd let go. That's the last day we all went through the same gate. I've sent the roll to Returns D and Security. Either desk can put you through to me."
	end
end

local function playback(id,f,add)
	if id=="eCut" or id=="eNear" or id=="eFar" then
		add("Follow the rattle by the recorder.","eNear",not f.nearTrack and "nearTrack" or nil)
		add("Follow the rising whine on the left.","eFar",not f.farTrack and "farTrack" or nil)
		if f.nearTrack and f.farTrack then add("Put both tracks on the same clock.","eTranscript") end
		if id=="eNear" then return "16:08  /  Rattle under the recorder. Porr says, 'What?' Senna repeats, 'So they can deduct the rent!' Porr, still close, asks her to go back to the beginning. The rattle slows for the west gate." end
		if id=="eFar" then return "16:08  /  A whine draws level on the left. Tav shouts the end of a question. Suri yells, 'So they can deduct the rent!' Tav starts the question over. The whine climbs away to the east. Jex calls, 'Pela, our turn!'" end
		return "Returns D  /  Survey cut\nSuri  /  'So they can deduct the rent!'\nTav  /  'Why did they put a roof on our trench?'\n\nThe clerk marked it 'strips reversed'. The uncut spool has a second engine sound beneath the voices. Follow each sound through the fork."
	end
	if id=="eTranscript" and f.nearTrack and f.farTrack then
		if not f.spool then
			add("Reverse the two strips.","eReverse")
			add("One crawler changed gear at the fork.","eGear")
			add("Keep the order. Two crawlers parted here.","eSplit","spool")
		end
		return "16:08  /  Tav calls across the whine. Porr asks him to repeat it. Suri shouts the answer. Senna repeats it to Porr. Tav shouts the question again.\n16:09  /  The rattle slows west while the whine rises east. Both continue under Jex calling to Pela."
	end
	if id=="eGear" or id=="eReverse" then
		add("Run both tracks together.","eTranscript")
		return id=="eGear" and "One engine is still slowing as the other goes up the grade. The voices on the left get fainter. Porr is still close to the recorder." or
			"The time signal keeps ticking through the laugh. Cut it here and Porr asks to hear the beginning before anybody has spoken."
	end
	if id=="eSplit" then
		add("Open the expedition file.","eFile")
		return "The clerk keeps the strip intact. Porr and Rit went west with the recorder. Tav, Suri and Jex were calling from the eastbound crawler. Someone there called the driver's name. The recording alone cannot tell you who signed on at the next stop."
	end
end

local function permits(id,f,add)
	if id=="ePass" or id=="eTwo" or id=="eFreight" then
		add("Close the return with the two passes.","eTwo")
		add("Check the four cases of instruments.","eFreight")
		add("Match the permits to the east transfer.","eManifest")
		if id=="eTwo" then return "The two pass holders had permanent posts. Nul lifts the blotter. Four temporary permits are still pinned underneath." end
		if id=="eFreight" then return "All four cases came through the west gate with Porr. Each has a serial number and a broken-handle report. No personal marks." end
		return "West gate  /  Two passes surrendered. Evin Porr and Senna Rit.\nTemporary labour permits  /  Pela Nesh, hook. Tav Olt, ladder. Suri Dak, eye. Jex Rill, fork.\n\nTwo entries for four units that day. Instruments received here. Equipment transferred east."
	end
	if id=="eManifest" or id=="eSwapped" then
		add("Read the permits again.","ePass")
		add("Hook and ladder are the two pass holders.","eSwapped")
		add("Match all four marks to the hired crew.","eMatched","marks")
		if id=="eSwapped" then return "Porr and Rit signed their passes in full. The clerk points to the hook by the driver's number and the ladder by the rigger's." end
		return "16:08  /  East fork. Crawler Nine requisitioned for the salt cut. Transfer, equipment, four units.\n17:22  /  Salt cut. Received aboard Nine. Each unit made a mark in the wet copy.\n\nA fork, an eye, a ladder and a hook. The marks run in the opposite order to the permits."
	end
	if id=="eMatched" then
		add("Trace the four permit numbers to payroll.","eLedger")
		return "Jex, Suri, Tav and Pela signed at the salt cut. Pela put her hook on the driver's line. A clerk copied the number four onto the equipment schedule and left the labour column empty."
	end
	if id=="eLedger" and f.marks then
		if not f.permits then add("Attach the four outstanding balances.","eBalances","permits") end
		return "Pay office  /  Unclaimed balances, in credits\nPela Nesh, hook, 84. Tav Olt, ladder, 72.\nSuri Dak, eye, 72. Jex Rill, fork, 66.\n\nAll four accounts stopped on the day of the transfer. The office needs a return showing that each person completed the first contract."
	end
	if id=="eBalances" then
		add("Open the expedition file.","eFile")
		return "Nul  /  When we pass a piece of equipment to another crew we leave the account open. Nobody asks a drill to come in and collect its wages. I've put the permit copies with your return."
	end
end

local function compare(k,id,f,add)
	if id=="eCompare" or id=="eLost" or id=="ePaid" then
		add("Report four missing at the fork.","eLost")
		add("Certify all six got home and were paid.","ePaid")
		add("Record a direct transfer of four workers.","eTransfer","transfer")
		if id=="eLost" then return "The west gate saw two people. At 17:22 another clerk watched the other four make their marks. Which crawler did that clerk receive?" end
		if id=="ePaid" then return "The last four marks are at the salt cut. The pay ledger still shows four balances. Keep the finding to what can be witnessed." end
		return "16:08  /  Two engines at the fork. The recorder and two permanent pass holders turn west. Nine goes east under requisition.\n17:22  /  Four marks at the salt cut, recorded as equipment received. Four labour accounts still open.\n\nReturn certified by S. Rit."
	end
	if id=="eTransfer" then
		add("Senna, why did you sign it?","eWhy","ritSigned")
		return "Porr and Rit came back here. The four hired hands finished their survey contract and went straight to another crew. The salt cut filed them with the equipment. The survey return names only two.\n\nSenna picks up on the first ring."
	end
	if id=="eWhy" and f.transfer then
		if desk(k) and not f.claims then add("What can we do for the families?","eChoices") end
		return "Senna  /  Porr was in a hurry. He said I could certify the return if I could do it before the gate shut. I was junior enough that I usually got to sharpen his pencils. I could see the empty lines. I could also see my name at the bottom of a report for the first time. I signed it."
	end
end

local function options(id,add)
	if id=="eChoices" then
		add("Ask how an independent clerk can help.","eClerk")
		add("Draft a named correction under seal.","eSeal")
		add("Draft four numbered family claims.","eNumbers")
		add("Leave the forms unsigned.","eFile")
		return "Pay office  /  We can accept a correction to the roll or four claims through an independent clerk. Either gives the families a way to ask for the balance. The Empire can still refuse. Your 500-credit tracing fee is separate from their wages."
	end
	if E.isDraft(id) then
		local seal=id=="eSeal"
		add(seal and "Sign the sealed correction." or "Issue four numbered claims.","eSigned","claims",nil,seal and "sealed" or "numbers")
		add("Change the draft.","eChoices")
		add("Leave this unsigned.","eFile")
		if seal then return "Unsigned  /  Send the four names, permits and transfer to the pay office under seal. Each family can cite the corrected roll. An authorised Imperial reader can see the four names together. No names go on public display. Signing is final." end
		return "Unsigned  /  An independent clerk keeps the key and sends one claim number to each family. Payroll receives four separate extracts. The survey roll stays as filed. A lost number must be traced through the clerk. Signing is final."
	end
end

local function followup(id,f,add)
	local seal=f.claims=="sealed"
	if id=="eSigned" or id=="eReceipt" then
		local receipt=seal and "Correction R-61 under seal. Four names restored on the pay office copy. The families may quote the return number." or
			"Four separate claims, 61-A through 61-D. The independent clerk has the key. Each family receives only its own number. The survey copy still lists two."
		return receipt.."\n\nTracing fee, 500 credits. Wages outstanding. Ask Senna about replies when you next open the file."
	end
	if id=="eReply" then
		add("Senna, play the whole joke.","eJoke")
		add("No, leave it there. Thank you.","eQuiet")
		local note=seal and "They let me quote R-61. I asked them to read her name back to me. They did." or "The clerk brought 61-A. I put it inside the clock where she used to leave the rent."
		return "First reply, from Pela's sister  /  '"..note.." No money yet. Tell Rit she always did use both feet.'\n\nSenna  /  I've found the beginning of that joke. Do you want it?"
	end
	if id=="eQuiet" then return "Senna takes her thumb off the switch. She folds the letter along its old creases and lays it on top of the photograph." end
	if id=="eJoke" then
		return "Tav  /  Why did the Ministry put a roof on our trench?\nPorr  /  What?\nSuri  /  So they can deduct the rent!\nSenna  /  So they can deduct the rent!\nPorr  /  From the beginning!\nTav  /  Why did they put a roof on our trench?\nPela  /  Are they charging us for the roof too?\n\nSenna lets the laughter run on."
	end
end

function E.page(p,k,id,f,add)
	if not id:match("^e%u") then return end
	if id=="eFile" then
		if not f.crewJob then return "The Previous Expedition  /  Ask Senna Rit about the field photograph. Follow either ramp down to the study hall. Her translation table is east of the bread issue board, beside Aven Pellis." end
		return notes(p,k,f,add)
	end
	if not f.roll or id=="eRoll" or id=="eDriver" or id=="eReady" then return departure(k,id,f,add) end
	if id=="eTranscript" or id=="eSplit" or k=="returns" and not f.spool then
		local text=playback(id,f,add)
		if text then return text end
	end
	if id=="eLedger" or id=="eBalances" or security(k) and not f.permits then
		local text=permits(id,f,add)
		if text then return text end
	end
	if not (f.spool and f.permits) then return end
	if id=="eClass" and f.transfer and academy(p) then
		add("Play the gate and salt cut answers together.","eAnswers")
		return "Omor, on the study circuit  /  The Academy account closes when the last departure is entered. Try closing this one at the west gate. You lose four voices. Now splice in the salt cut roll from the tail of the return spool."
	end
	if id=="eAnswers" and f.transfer and academy(p) then
		return "West gate  /  Porr, present. Rit, here.\nSalt cut  /  Olt, here. Dak, here. Rill, here. Nesh?\n[An engine stops.]\nPela  /  Here. I've put the block under it myself this time."
	end
	if id=="eWhy" and f.ritSigned then return compare(k,id,f,add) end
	if id=="eClerk" and f.ritSigned then
		if census(p) then add("What about the Dreshdae census?","eCensus") end
		if desk(k) and not f.claims then add("Review the forms.","eChoices") end
		return "Independent clerk  /  I take a permit to the family. They give me a mark. The pay office gets a number and a certified extract. If it wants the address it has to come and ask me. I keep the key in a separate book."
	end
	if id=="eCensus" and f.ritSigned and census(p) then
		local entry=census(p)=="households" and "You filed the household addresses in Dreshdae. I don't need a second list." or "Dreshdae put its count against the quarry licence. Here you can do it without anyone pledging a shipment."
		return "Clerk  /  "..entry.." Give me a place where someone will take a letter. I can leave four sealed envelopes there. Each family can answer separately."
	end
	if f.claims then
		if hall(k) or desk(k) or id=="eReceipt" then return followup(id,f,add) end
		return
	end
	if not desk(k) then return end
	if not f.ritSigned then return compare(k,id,f,add) end
	return options(id,add)
end

return E
