-- The survey standard belongs to the witness file. Neither the stool nor
-- its escort moves for other players when a recommendation is signed.
local D={}
local function bay(k)
	return k=="deep" or k=="survey" or k=="stool"
end
local function stores(k)
	return k=="q6" or bay(k)
end

local route="At Security take the northwest door behind Nul. Follow the bends west, north, then west again. Go all the way to the end, past the three side bays. Look for the low stool between the lamp and the stores terminal."
local ticket="First calibration ticket  /  From the knife cut to the end of the step, 300 mm. Check notch at 200 mm.\n\nPresent reading  /  Cut to end, 296 mm. Check notch still at 200 mm. The last 100 mm now measures 96 mm."

function D.valid(k,f,flag,value)
	if flag=="stoolJob" then return stores(k) end
	if flag=="stool" then return bay(k) end
	if flag=="scalePhoto" then return bay(k) and f.stoolJob and f.stool end
	if flag=="calibration" then return bay(k) and f.scalePhoto end
	if flag=="escort" then
		return stores(k) and f.stoolJob and f.calibration and (value=="mount" or value=="rule")
	end
	return true
end

function D.isDraft(id)
	return id=="dMountDraft" or id=="dRuleDraft"
end

function D.greeting(k,f)
	if not bay(k) then return end
	if f.escort=="mount" then return "A reference mount holds the old step clear of the floor. A line on the backing shows where the end used to be. The hook for the guard's key is empty." end
	if f.escort=="rule" then return "The original has gone to General Stores. A 300 mm field rule rests on a sample stool. The last guard has signed out." end
	if k=="stool" then return "Behind the strongest lock in the Repository stands a little wooden step stool. Someone has tied a movement label through a hole in the top. The string is nearly new." end
	if k=="survey" then return "A stack of excavation photographs, all printed to the very edge. The corners nearest the lamp are shiny with fingerprints." end
	return "Deep Storage  /  The last drawer contains eleven annual applications to dispose of one stool. Each bears the same refusal. 'Still in use.' Q6-M answers on the stores circuit."
end

local function work(k,f,add)
	if f.escort then
		add("Read the order that ended the escort.","dClosed")
		add("Ask Q6-M for the eleven-year expense total.","dBill")
	elseif f.calibration then
		add("Review the two recommendations.","dChoice")
		add("Read the original and present measurements.","dTicketCopy")
	elseif not bay(k) then
		add("How do I get to Deep Storage?","dMap")
	elseif f.scalePhoto then add("Compare the first ticket with the step.","dTicket")
	elseif f.stool then add("Try the stool in three positions.","dPlace")
	else add("Turn the stool over.","dFeet","stool") end
end

function D.site(k,f,add)
	if stores(k) then
		if f.stoolJob then work(k,f,add)
		else
			add("Pending Disposal - speak to Q6-M.","dOffer")
			if bay(k) then add("Look at the feet of the stool.","dFeet",not f.stool and "stool" or nil) end
		end
	end
	if k=="nul" or k=="appeal" then add("Where is Deep Storage?","dMap") end
end

local function inspection(k,id,f,add)
	if not bay(k) then return end
	if id=="dFeet" then
		if f.stoolJob then work(k,f,add)
		else add("Call Q6-M about the marks.","dOffer") end
		return "Two little crescents on the front feet. The same distance apart, the same way round. The wood between them is quite clean. You copy their outline onto the back of a spare label."
	end
	if not f.stoolJob or not f.stool then return end
	if id=="dPlace" or id=="dWall" or id=="dLock" then
		add("Set it against the wall.","dWall")
		add("Stand it below the lock.","dLock")
		add("Fit the outline to the intake photograph.","dPrint")
		if id=="dWall" then return "Both feet sit flat. A wall would rub the back of the step. The only marks are underneath, on the two front feet." end
		if id=="dLock" then return "The lock is easy to reach from the stool. The guard points out that it is also easy to reach from the floor. There are no fittings here to leave those two crescents." end
		return "A pale line crosses the top step. Try to match the marks on the feet before guessing what the line means."
	end
	if id=="dPrint" then
		add("Keep the frame. Check the other photographs.","dSeries","scalePhoto")
		add("Try another position.","dPlace")
		return "Two curved clips on the survey camera's baseboard. Each grips a front foot exactly where the wood is worn. In the bottom corner of the first excavation print you can just see the top step."
	end
	if id=="dSeries" then
		add("Pull the first calibration ticket.","dTicket")
		return "The same step in the same corner, hundreds of times. The first surveyor wrote on the sleeve, 'Rule broke at the ford. Cut a length into the step before we moved the camera.' Every measurement in the series starts at that cut."
	end
	if not f.scalePhoto then return end
	if id=="dTicket" or id=="dShrink" or id=="dRound" then
		add("The whole step shrank evenly.","dShrink")
		add("Use 296 mm for every photograph.","dRound")
		add("Keep the 300 mm record. Mark 4 mm of end wear.","dChecked","calibration")
		if id=="dShrink" then return "The first 200 mm still measures 200 mm. Only the length beyond the check notch changed. The grain at the end is polished smooth." end
		if id=="dRound" then return "The intake photograph shows the full 300 mm. Using today's 296 mm would shorten the old measurements on paper. Later prints need their own checks." end
		return ticket.."\n\nWhich change can the clerk document?"
	end
	if id=="dChecked" then
		add("Decide how to protect the reference.","dChoice")
		return "Wear recorded. The 200 mm check span survives. The old ticket describes the full 300 mm. Later photographs can be checked against the notch before anyone changes their measurements.\n\nQ6-M  /  Now I can ask you a question about furniture."
	end
end

local function recommendation(id,f,add)
	if not f.calibration or f.escort then return end
	if id=="dChoice" then
		add("Design a fixed reference mount.","dMountDraft")
		add("Prepare a certified field replacement.","dRule")
		add("Leave the requisition open.","dNotes")
		return "Q6-M  /  Regulations allow an unescorted measuring standard. They also allow an unescorted stool. At present I am moving both under one number. Which one shall I keep here?"
	end
	if id=="dRule" or id=="dShort" then
		add("Copy the worn edge at 296 mm.","dShort")
		add("Set 300 mm from the ticket. Check at 200 mm.","dRuleDraft")
		add("Consider the mount instead.","dChoice")
		if id=="dShort" then return "The gauge stops 4 mm short of the ticket. Copying the end would put eleven years of wear on a rule made this morning." end
		return "The clerk brings a blank field rule and a bench gauge. The ticket reads 300 mm. The worn step reads 296 mm. The check notch is still at 200 mm. Choose the length to certify."
	end
	if D.isDraft(id) then
		local mount=id=="dMountDraft"
		add(mount and "Sign for the permanent mount." or "Certify the new rule and release the stool.","dSigned","escort",nil,mount and "mount" or "rule")
		add("Change my recommendation.","dChoice")
		add("Leave this unsigned.","dNotes")
		if mount then return "Unsigned  /  Support the original step on a fixed mount. Mark the 200 mm notch, the present end at 296 mm and the recorded end at 300 mm. The step stays here. Field teams receive the reference image. The guard detail ends." end
		return "Unsigned  /  The gauge agrees at 200 mm and 300 mm. Send the certified replacement into the field. File the old photographs and ticket together. Return the wooden stool to General Stores. The guard detail ends."
	end
end

local function settled(id,f,add)
	if not f.escort then return end
	if id=="dSigned" or id=="dClosed" then
		add("May I have the total cost of the escort?","dBill")
		add("Where can I use the new scale?","dAid")
		local order=f.escort=="mount" and "Original retained on a reference mount. Current end 296 mm. Recorded end 300 mm." or
			"Certified 300 mm rule issued. The stool has been returned to General Stores. A requisition has already come in for someone to stand on it."
		return order.."\n\nQ6-M  /  Guard requisition closed. I have added the survey scale to your comparison sheets. The Ministry pays 10,000 credits for the completed assignment."
	end
	if id=="dBill" then
		add("Wait for the second page.","dTotal")
		return "Escort expense account   /   Page 1\n\nFirst ten years, 100 monthly charges at 30 credits each. Subtotal 3,000 credits. Price of a new stool, 18 credits.\n\nQ6-M  /  You did specify the total. I shall require a second page."
	end
	if id=="dTotal" then
		add("Check the first page.","dBill")
		return "Page 2   /   Eleventh year, 10 more monthly charges. Subtotal 300 credits. Eleven-year escort total, 3,300 credits.\n\nQ6-M  /  There is also a charge for the second page. I have taken the liberty of leaving that off."
	end
	if id=="dAid" then
		return "The 300 mm survey scale is available at the public drawer of doorway nails, the Conservation proof bench and the mask case. You can also check a full print in Returns. All readings are on your own worksheet."
	end
end

-- These optional readings never advance a case or substitute for its evidence.
local measures={
	nails="The first two nail holes are 90 mm apart. The next two are 60 mm apart. The carpenter put more nails where the hinges pulled on the timber.",
	proof="The felt pad spans 12 mm. The repair under the handle spans the same 12 mm. The fit explains the packing. You still need the object to distinguish the master from a cast.",
	mask="Ten ticks span 45 mm on the mask and on the printed plate. Each of the nine gaps is 5 mm. Even the two longer cuts coincide.",
	returns="The wide print preserves 18 mm beyond the exhibition crop. The photographer's thumb covers 6 mm of that margin. Readings are on the print itself."
}
local function canMeasure(k,f)
	return f.escort and measures[k] and (k~="proof" or f.labels) and (k~="mask" or f.seam) and (k~="returns" or f.wide)
end

function D.links(k,id,f,add)
	if id=="securityMap" then add("Continue to Deep Storage.","dMap") end
	if id=="site" and f.stoolJob and not f.escort and not stores(k) then add("Pending Disposal - Q6-M's notes.","dNotes") end
	if canMeasure(k,f) and (id=="site" or id=="height" or id=="photo" or id=="fit" or id=="scratch" or id=="ritual" or id=="wide") then
		add("Check with the survey scale.","dMeasure")
	end
end

function D.page(k,id,f,add)
	if id=="dMap" then
		add("How do I reach Security?","securityMap")
		return route
	end
	if id=="dMeasure" and canMeasure(k,f) then
		if k=="mask" and f.job and not f.mask then add("Compare the marks again.","scratch") end
		if k=="proof" and not f.ticket then add("Check Talla's photograph again.","photo") end
		local source=f.escort=="mount" and "Reference mount" or "Certified field rule"
		return source.."   /   300 mm\n\n"..measures[k]
	end
	if id=="dNotes" and f.stoolJob then
		if stores(k) then work(k,f,add) else add("Find the stool.","dMap") end
		if f.escort then return "The escort is off the books. The comparison sheets remain available." end
		if f.calibration then return "Prepare a recommendation at the stores terminal in Deep Storage or with Q6-M at Receiving. Either can release the escort." end
		if f.scalePhoto then return "In the end bay, check the old calibration ticket against the surviving step." end
		if f.stool then return "The crescents are on file. Try the three positions at the photographic bench in Deep Storage." end
		return route
	end
	if not stores(k) then return end
	if not f.stoolJob and (id=="dOffer" or id=="dWhy") then
		add("Why does it need an escort?","dWhy")
		add("I'll check why the stool is still in use.","dAccept","stoolJob")
		add("Leave it for now.","site")
		if id=="dWhy" then return "Q6-M  /  It goes out with the survey party. Anything from Deep Storage must have a guard. A guard costs 30 credits a month. A stool costs 18 credits. I am authorised to replace the stool." end
		return "Q6-M  /  For eleven years I have applied to dispose of a wooden step stool. For eleven years I have received a refusal on the grounds that it is still in use. Could you tell me what for? I can offer you the use of our measuring equipment."
	end
	if id=="dAccept" then
		work(k,f,add)
		if bay(k) then return "Q6-M  /  I have the terminal open. The stool, the photographs and the first ticket are all in this bay." end
		add("How do I reach Security?","securityMap")
		return "Q6-M  /  Start at the end of Deep Storage.\n\n"..route
	end
	if id=="dTicketCopy" and f.calibration then return ticket end
	return inspection(k,id,f,add) or recommendation(id,f,add) or settled(id,f,add)
end

return D
