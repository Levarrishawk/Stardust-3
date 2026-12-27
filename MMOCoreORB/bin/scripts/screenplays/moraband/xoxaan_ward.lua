-- One visitor's last check. None of the sounds, props or decisions are broadcast.
local B=require("screenplays.moraband.xoxaan_beds")
local Q={}

function Q.basin(k)
	return k=="seln" or k=="ves" or k=="table" or k=="set"
end

local function canCall(k)
	return B.inWard(k) or Q.basin(k)
end

function Q.valid(k,f,flag,value,page)
	if not f.joined or f.handover then return false end
	if not f.visit then
		if flag=="incident" then return B.inWard(k) and page=="qAlone" and not f.airCheck end
		if flag=="airCheck" then return B.inWard(k) and page=="qControl" and not f.incident end
		if flag=="response" then
			return canCall(k) and f.incident and (value=="leave" or value=="twice" or value=="ask")
		end
		if flag~="visit" then return false end
		if f.incident then return canCall(k) and f.response and (value=="told" or value=="private") end
		return B.inWard(k) and ((value=="packed" and page=="qPack") or
			(value=="control" and page=="qAir" and f.airCheck))
	end
	if not Q.basin(k) then return false end
	if flag=="sheet" then return value=="request" or value=="consent" end
	if flag=="wishes" then return value=="ask" or value=="perform" end
	if not f.sheet or not f.wishes then return false end
	if flag=="withdrawn" then return true end
	return flag=="handover" and f.withdrawn and
		((page=="qLoanDraft" and value=="loan") or (page=="qLessonDraft" and value=="lesson"))
end

function Q.nextStep(f)
	if f.handover=="loan" then return "Ves has the bird in a padded case. The Ministry paid 500 credits. Call the field crew from the orderly or visit the basin to see the new grip in use." end
	if f.handover=="lesson" then return "Ves signed the lesson. The Ministry paid 500 credits. Visit the basin for another turn at the screen or ask the orderly how the new trainee did." end
	if f.withdrawn then return "At the basin in 02, try either of Ves's plans for the bird. The final handover has its own confirmation. You can put the decision aside." end
	if f.sheet and f.wishes then return "At the basin in 02, return to the score box. What did you actually see Ves do?" end
	if f.visit then
		if f.sheet then return "Ask Ves what he wants. Speak to him at the basin in 02 or use the field set there." end
		if f.wishes then return "Ask Seln to show you the assignment sheet. She and the spare field set are beside the basin in 02." end
		return "Go from the ward in 04 through the outer couches in 03 to the basin in 02. Ask Seln and Ves about tomorrow's demonstration in either order. The field set carries both conversations."
	end
	if f.incident then return "Finish your private call with Ves in the ward or at the basin. You decide what to tell him." end
	if f.airCheck then return "Resume the control at any station in 04. Lower the cup to the support and let Ves identify the signal." end
	return "The Quiet Ward  /  Seln asks for one last check in 04. Use either row tray, the screen or the listening case. You can also pack up and leave."
end

function Q.hello(k,f)
	if not f.joined then return end
	if k=="seln" then
		if f.handover=="loan" then return "I drew the hinge from memory. Ves has corrected it twice." end
		if f.handover=="lesson" then return "I've had to borrow six chairs. The empty glove has quite a following." end
		if f.withdrawn then return "I've taken my name off the assessment. I can still teach the exercise." end
		if f.visit then return "The orderly wants a word about tomorrow. Somebody added a column to my sheet." end
	elseif k=="ves" then
		if f.handover=="loan" then return "If you're here for the bird, put your name on the case. I don't need a reason." end
		if f.handover=="lesson" then return "The first one to ask about the glove gets my chair." end
		if f.withdrawn then return "I made the bird. I'd like a say in where it goes." end
		if f.visit then return "I built that winch to work left-handed. Has anyone told the duty clerk?" end
	end
end

function Q.greeting(k,f)
	if not f.joined then return end
	if f.handover then
		if k=="table" then
			return f.handover=="loan" and "02  /  A padded carrying case lies open. A removable grip sits in the shallow pocket. Seln has pinned a drawing where the bird stood." or
				"02  /  The brass bird is back on the teaching table. A blank glove hangs beside it. The lesson bears the name of its designer, Ves Ard."
		end
		if k=="orderly" then return "The orderly picks up the field receiver. 'Word from the temple. You'll want to hear this one.'" end
		if k=="set" then return "02  /  The field circuit carries a message from Ves, a copy of the original trials and a direct line to Seln." end
	end
	if B.inWard(k) and f.visit=="packed" then return "04  /  The cup lies wrapped in packing cloth. Ves has left the exercise sheets here for practice." end
	return Q.hello(k,f)
end

local function checkIn(f,add)
	if f.incident then
		add("Finish the private call with Ves.",f.response and "qCall" or "qAfter")
	elseif f.airCheck then
		add("Resume the control with Ves.","qAir")
	else
		add("The Quiet Ward - finish the visit.","qVisit")
	end
end

local function hearing(f,add)
	if not f.sheet then
		add("Seln, show me the assignment sheet.","qSheet","sheet","request")
		add("Seln, did he agree to this?","qConsent","sheet","consent")
	end
	if not f.wishes then
		add("Ves, what do you want to do?","qAsk","wishes","ask")
		add("Ves, show us how you close the perch.","qPerform","wishes","perform")
	end
	if f.sheet and f.wishes then add("Look at the score box.","qScore") end
end

local function advance(k,f,add)
	if not f.visit then
		if B.inWard(k) or (f.incident and Q.basin(k)) then checkIn(f,add) end
	elseif not f.handover and Q.basin(k) then
		if f.withdrawn then add("Decide where the working copy goes.","qChoice")
		else add("The Quiet Ward - take the orderly's call.","qDuty") end
	end
end

function Q.site(k,f,add)
	if not f.joined then return end
	advance(k,f,add)
	if Q.basin(k) and f.visit and not f.withdrawn then hearing(f,add) end
	if f.handover and (Q.basin(k) or k=="orderly") then
		add(f.handover=="loan" and "Call Ves on the winch detail." or "Take the observer's seat with the trainee.","qReturn")
		add("Speak to Seln after the demonstration.","qSeln")
	end
end

local function departure(k,id,f,add)
	if not B.inWard(k) or f.visit or f.incident then return end
	if id=="qVisit" and not f.airCheck then
		local function alone() add("Try the empty ward. Review the optional incident.","qAlone") end
		if f.telling=="incident" then alone() end
		add("Run a control with Ves on the line.","qControl")
		add("Wrap the cup and leave.","qPack")
		if f.telling~="incident" then alone() end
		return "Ves  /  I'm taking the pickups back to the well. Do you want me on the line?\n\nSeln  /  One last check if you like. The sheets are safe. You can close the case now."
	end
	if id=="qPack" then
		add("Close the case. Take Kite's line with me.","qPacked","visit","packed")
		add("Leave the case open for now.","qVisit")
		return "A square of cloth fits the cup exactly. A little pocket in the lid takes the rubbing. The passage to the outer beds is clear."
	end
	if id=="qControl" then
		add("Suspend the cup clear of the slab. Tap twice.","qAir","airCheck")
		add("Go back to the three choices.","qVisit")
		return "Ves  /  I'm at the next bed. I'll keep talking so you can tell which sound is mine. Start with the cup in the air."
	end
	if id=="qAir" and f.airCheck then
		add("Lower the cup to the support and repeat.","qControlled","visit","control")
		return "You  /  Two taps with the cup suspended.\nVes  /  I saw your hand move. Nothing through the cup. Put the lip against the stone."
	end
	if id=="qAlone" then
		add("Go back to the three choices.","qVisit")
		add("Send two taps alone. Include the unexplained reply.","qSent","incident")
		return "Optional private scene  /  This check includes an unexplained sound described in words. It changes neither the evidence nor the fee. Ves packs the unused pickups at the well. Send the warning only if you want to hear what follows."
	end
end

local function disclose(add)
	add("Tell Ves what I heard.","qTold","visit","told")
	add("Keep it to myself.","qPrivate","visit","private")
end

local function incident(k,id,f,add)
	if not canCall(k) or not f.incident or f.visit then return end
	if not f.response and (id=="qSent" or id=="qAfter") then
		add("Leave the slab immediately.","qLeave","response","leave")
		add("Tap a second time.","qTwice","response","twice")
		add("Ask, 'Is he gone?'","qAskRoom","response","ask")
		if id=="qAfter" then return "The field receiver is still open. You can step away now." end
		return "You tap the loose slab twice.\n\nKnock. Knock.\n\nThe next support answers. A pause. Two knocks from the bed beyond it. The pairs travel all the way down the empty row.\n\nOne long scrape comes back."
	end
	if not f.response then return end
	if id=="qLeave" or id=="qTwice" or id=="qAskRoom" or id=="qCall" then
		add("Which end were you at?","qWell")
		add("Check the cup recording.","qPlayback")
		disclose(add)
		local line=id=="qLeave" and "You step into the passage." or id=="qTwice" and "Two more taps. Nothing follows." or
			id=="qAskRoom" and "'Is he gone?' There is no answer." or "You pick up the receiver."
		return line.."\n\nA buckle clicks on the field circuit.\nVes  /  Ready when you are."
	end
	if id=="qWell" or id=="qPlayback" then
		if id=="qWell" then add("Play the recording from the cup.","qPlayback")
		else add("Ves, where were you?","qWell") end
		disclose(add)
		if id=="qWell" then return "You  /  Which end were you at?\nVes  /  I'm still at the well. Do you want me to come in?\n\nThe buckle slips again. He swears at it." end
		return "Cup pickup, beside your hand  /  Two taps. Yours. The recording ends there."
	end
end

local function result(k,id,f,add)
	if not f.visit then return end
	local text
	if id=="qPacked" then text="You close both catches. Kite's last line goes into your field book. The orderly is calling the basin."
	elseif id=="qControlled" then text="Ves  /  Two. I can tell them apart this time. Here's my ring on the edge.\n\nOne scrape. Ves lifts the cup and shows you the bright line on the lip."
	elseif id=="qTold" then text="Ves listens to the end. 'Wait there. I'll walk back with you.' He takes the loose slab under one arm and keeps pace beside you."
	elseif id=="qPrivate" then text="You put the receiver down. Ves gives you time to finish packing. The only entry in the public file is the signal test you ran together." end
	if not text then return end
	if Q.basin(k) then advance(k,f,add) else add("Find the basin.","map") end
	return text.."\n\nMeet Seln and Ves at the basin in 02."
end

local function duty(k,id,f,add)
	if not Q.basin(k) or not f.visit or f.withdrawn then return end
	if id=="qDuty" then
		hearing(f,add)
		return "Orderly  /  Tomorrow's demonstration. Winch detail wants a list of every hand on site that can close reliably. Can the doctor have the scores ready by noon?\n\nSeln holds a new sheet against her clipboard."
	end
	if id=="qSheet" or id=="qConsent" or id=="qAsk" or id=="qPerform" then
		hearing(f,add)
		if id=="qSheet" then return "Seln  /  The clinic needs a good showing. I asked for a room and six chairs. They sent this.\n\nThe sheet lists the field crew by name. Beside each score is a blank for a winch assignment. Ves is first." end
		if id=="qConsent" then return "Seln looks at the first name. 'I told him he was down for tomorrow. I didn't ask.' She unclips the sheet. A supervisor has added a winch roster beside the scores." end
		if id=="qPerform" then return "Ves  /  You've got the bird. You've got a screen. Now you've got a man sitting in front of you saying no. What does that make his score?\n\nHe lays his left hand on the winch diagram." end
		return "Ves  /  I want to show them the switch. I rebuilt the winch to run left-handed. They can watch me lift half a shuttle with it. As for closing that perch for the duty clerk, no."
	end
	if not f.sheet or not f.wishes then return end
	if id=="qScore" or id=="qFailed" or id=="qUnfit" then
		add("Write 'failed'.","qFailed")
		add("Recommend 'unfit for work'.","qUnfit")
		add("Leave the score empty. Withdraw the assessment.","qBlank","withdrawn")
		if id=="qFailed" then return "Ves  /  Did you see me try? I told you I wouldn't. Which bit of that did the bird measure?" end
		if id=="qUnfit" then return "Ves  /  The left switch is the one with the new brass cap. Ever seen me work it? What would you write in the box if the machine were here?" end
		return "Ves's line is empty. The duty clerk wants a score. Seln turns the pencil round and offers you the eraser. What belongs beside his name?"
	end
end

-- Drafts are pages on the current private ticket. No proposal is saved as a decision.
local function handover(k,id,f,add)
	if not Q.basin(k) or not f.withdrawn or f.handover then return end
	if id=="qBlank" or id=="qChoice" then
		add("Preview a loan to the crew.","qLoan")
		add("Preview a lesson taught by Ves.","qLesson")
		add("Leave it open.","qLater")
		if id=="qBlank" then return "Seln draws a line through the heading 'Fitness'. 'No scores for the duty office. I can still teach the exercise.'\n\nVes  /  We've one working bird. Let me show you two things we could do with it." end
		return "Ves  /  I can take the bird round with the tool kit, or I can teach the room how to use that screen. Try either. I'll do my part in both."
	end
	if id=="qLater" then return "Ves puts the copy back on the table. The duty sheet stays off the board. Come back to either proposal at the basin." end
	if id=="qLoan" then
		add("Move the mirror to the holder's side.","qMirror")
		add("Compare the two proposals.","qChoice")
		return "Loan rehearsal  /  Ves opens the padded case he used to carry the spare receiver. There is room for the bird if you take the grip off."
	end
	if id=="qMirror" then
		add("Fit a rough grip that slides off.","qGrip")
		return "You turn the glass until both wingtips show from the seat. Ves tries the smooth perch in a work glove. It slips. He offers you a strip of rough canvas."
	end
	if id=="qGrip" or id=="qLoanCost" then
		if id=="qGrip" then add("What would the clinic lose?","qLoanCost") end
		add("Agree a loan with Ves. Review the handover.","qLoanDraft")
		add("Try the lesson instead.","qLesson")
		add("Leave it open.","qLater")
		if id=="qLoanCost" then return "Seln  /  He'll have the only working copy. I can teach from the drawings. I can't send one of those down the row and let the class feel the spring." end
		return "The new grip holds. One pull on the tab frees it for the case. Ves can lend the bird privately, a shift at a time."
	end
	if id=="qLesson" then
		add("Set the screen between Ves and the assessors.","qScreen")
		add("Compare the two proposals.","qChoice")
		return "Lesson rehearsal  /  Ves asks for two things. A glove that will stand up by itself and a visiting assessor willing to take notes."
	end
	if id=="qScreen" then
		add("First trial. Have Ves squeeze the perch.","qSqueeze")
		return "The class can see the bird above the cloth. Ves asks the assessor to call out each observation. You take a seat in the back row."
	end
	if id=="qSqueeze" then
		add("Second trial. Let his hand rest.","qRest")
		return "One click. Two wings rise.\nAssessor  /  Closed his hand.\nVes  /  Put down what the wings did. We'll come back to the hand."
	end
	if id=="qRest" then
		add("Third trial. Use the empty glove.","qGlove")
		return "The wings fold. The assessor writes 'down'. Ves moves the glove out of sight."
	end
	if id=="qGlove" or id=="qLessonCost" then
		if id=="qGlove" then add("What would the crew lose?","qLessonCost") end
		add("Agree the lesson with Ves. Review the handover.","qLessonDraft")
		add("Try the loan instead.","qLoan")
		add("Leave it open.","qLater")
		if id=="qLessonCost" then return "Ves  /  We can teach every visitor who comes through that door. The crew will have to come here too. That's a long walk before a shift." end
		return "Down again. Ves lifts the screen with both hands. The glove stands up on its own.\n\nAssessor  /  Wait. I've three lines and only two different entries. Which of the last two had a hand in it?"
	end
	if id=="qLoanDraft" or id=="qLessonDraft" then
		local loan=id=="qLoanDraft"
		add("Hold the handover. Look at both proposals.","qChoice")
		add(loan and "Confirm the field loan." or "Confirm Ves's teaching copy.","qSigned","handover",loan and "loan" or "lesson")
		add("Leave the decision open.","qLater")
		local terms=loan and "Ves carries the copy on loan. The clinic teaches from drawings." or "Ves teaches with the copy here. The field crew must visit the temple to use it."
		return "Unsigned handover  /  "..terms.."\n\nNo fitness scores. Ministry fee 500 credits. Confirm to make this arrangement final."
	end
end

local function after(k,id,f,add)
	if not f.handover then return end
	local loan=f.handover=="loan"
	if id=="qSigned" then
		add("Stay for a word with Seln.","qSeln")
		add("See what happened afterwards.","qReturn")
		return (loan and "Ves signs the loan slip and closes the padded case. Seln unrolls a drawing over the space where the bird stood." or
			"Ves writes his name beside 'Lesson designer'. The bird stays on the table. Seln sends the blank duty form back to the clerk.")..
			"\n\nThe Ministry deposits 500 credits for the reconstruction."
	end
	if id=="qSeln" then
		return "Seln  /  It turns out I can fill a room with people by advertising a test that doesn't work.\n\n"..
			(loan and "She hands you a drawing of the new grip. 'Do you think they'd lend me the bird on my afternoon off?'" or
			"She adds one more chair to the back row. 'That's for the duty clerk. He asked to sit in.'")
	end
	if not Q.basin(k) and k~="orderly" then return end
	if loan then
		if id=="qReturn" then
			add("Try the left-hand winch control.","qWinch")
			add("Ask who has the bird today.","qTrainee")
			return (k=="orderly" and "The orderly passes you the receiver. 'He wants another grip. Two sizes smaller, he says.'\n\n" or "")..
				"Ves  /  I've got the practice switch here. The new brass cap's on the left. Want a go?"
		end
		if id=="qWinch" then
			add("Who has the bird today?","qTrainee")
			return "The practice switch travels under your left thumb. The little cargo light climbs the scale. Ves has filed a notch in the cap so it can be found in a glove."
		end
		if id=="qTrainee" then return "A trainee at the edge of the picture asks if the case is free. Ves reaches past the lens. 'I'll turn this off.' The picture goes dark before he hands over the bird." end
	else
		if id=="qReturn" then
			add("Ask the trainee to lift the cloth.","qLift")
			add("Ask how many wings rose.","qObserver")
			return "A trainee takes the pencil. The bird stays folded. 'Failed,' she says. From behind the screen Ves offers you the examiner's chair."
		end
		if id=="qObserver" then
			add("Ask the trainee to lift the cloth.","qLift")
			return "Trainee  /  None. I can put zero for the wings. What goes in the box for the hand?"
		end
		if id=="qLift" then return "The empty glove topples over. The trainee laughs and rubs out 'failed'. Ves signs the bottom of the sheet, under the title of the lesson." end
	end
end

local function file(k,id,f,add)
	if id=="qBook" then
		advance(k,f,add)
		if f.visit then add("Read the record of the last visit.","qRecord") end
		if f.incident and f.visit then add("Recall the private incident.","qMemory") end
		if f.handover then add("Call Seln about the demonstration.","qSeln") end
		add("Review the two row copies.","rows")
		return Q.nextStep(f)
	end
	if id=="qRecord" and f.visit then
		local line=({control="You ran the control with Ves. He identified the contact and returned the scrape.",
			packed="You packed the cup and took Kite's line with you.",
			told="You told Ves about your visit. He offered to walk back with you.",
			private="You kept your own account of the visit."})[f.visit]
		if f.withdrawn then line=line.." The assessment sheet went back without a score." end
		if f.handover then line=line..(f.handover=="loan" and " Ves signed for the field loan." or " Ves signed the lesson.") end
		return line
	end
	if id=="qMemory" and f.incident and f.visit then
		local line=f.response=="ask" and "You asked if he had gone." or f.response=="twice" and "You tapped a second time." or "You stepped away."
		return "Personal note  /  Pairs of knocks crossed the empty beds. A scrape came back. "..line.." There was no second answer. The recording held only your first two taps. Ves was at the well."
	end
end

function Q.page(k,id,f,add)
	if not f.joined then return end
	return file(k,id,f,add) or departure(k,id,f,add) or incident(k,id,f,add) or result(k,id,f,add)
		or duty(k,id,f,add) or handover(k,id,f,add) or after(k,id,f,add)
end

return Q
