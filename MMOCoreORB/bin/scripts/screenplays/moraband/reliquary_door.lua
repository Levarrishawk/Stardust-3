-- The fitting in 10 is available before the claim. The field circuit can
-- compare that tracing anywhere. The press and the two rehearsals stay in 02.
local D={}

function D.hall(k)
	return k=="desk" or k=="radio" or k=="sera" or k=="tavi"
end

function D.status(f)
	if f.returned then return "The False Door / The messenger took a foil likeness home. The Ministry press in 02 is available for practice. See Low Quay's file for the cooperative's claim." end
	if not f.frameFit then return "The False Door / Fit the relief at the rear workboard in 10. Enter from 06 or 09. From 02 the short way is 07 - 09 - 10." end
	if not f.borderFit then return "The False Door / Compare the fitted frame with your tracing of the front seal here on the field circuit." end
	if not f.backing then return "The False Door / At the desk in 02, test the stone below the seal. Check the rule, pivots and both margins." end
	if not f.plate then return "The False Door / Work the Ministry press at the desk in 02. Try a thin sheet, roll it between the stops and read both faces." end
	if not f.taken then return "The False Door / Take the petitioner's turn in 02. Join the demonstration at the circle or use the scale hand at the desk." end
	return "The False Door / At the desk in 02 compare the two leaves with Sera. Check the number and the wave, then fit the foil to the picture."
end

function D.open(f,add)
	if f.bothLedgers then add(f.returned and "The False Door - review and practice." or "The False Door - continue the enquiry.","dDoor") end
end

local function worked(f) return f.rule and f.pivots and f.stops end

-- The same controls drive the roller and validate its changes on callback.
local function controls(f,add)
	local r=f.roller
	if not r then
		add("Set the reversed bell in the frame.","dRoll","roller","set")
	elseif r=="set" then
		add("Hand over a rigid blank.","dRigid","roller","rigid")
		add("Hand over a square of cloth.","dCloth","roller","cloth")
		add("Hand over thin packing foil.","dFoil","roller","foil")
	elseif r=="rigid" or r=="cloth" or r=="foil" then
		add("Run the roller from stop to stop.","dRoll","roller",r=="rigid" and "rim" or r=="cloth" and "loose" or "back")
	elseif r=="back" then
		add("Turn the sheet over.","dRoll","roller","front")
	elseif r=="front" then
		add("Keep the plate on my worksheet.","dPlate","plate")
		add("Look at the underside again.","dRoll","roller","back")
	end
	if r and r~="set" then add("Clear the bed and try another sheet.","dReset","roller","set") end
end
local function rollerPage(id)
	return id=="dRoll" or id=="dRigid" or id=="dCloth" or id=="dFoil" or id=="dReset"
end

function D.valid(k,f,flag,value,page)
	if not f.bothLedgers or not f.frameFit or f.returned then return false end
	if flag=="borderFit" then return page=="dDoor" and f.picture end
	if not D.hall(k) or not f.borderFit then return false end
	if not f.backing then
		if page~="dStone" then return false end
		return flag=="rule" or flag=="pivots" or flag=="stops" or (flag=="backing" and worked(f))
	end
	if not f.plate then
		if not rollerPage(page) then return false end
		local ok=false
		controls(f,function(_,_,name,v) if name==flag and v==value then ok=true end end)
		return ok
	end
	if flag=="rehearsal" then return page=="dTurn" and not f.spent and (value=="queue" or value=="desk") end
	if flag=="spent" then return page=="dCounter" and f.rehearsal end
	if flag=="pressed" then return page=="dBlank" and f.spent end
	if flag=="grip" then return page=="dHand" and f.pressed end
	if flag=="taken" then return page=="dCarry" and f.grip end
	if not f.taken then return false end
	if flag=="sameWave" or flag=="sameNumber" then return page=="dLeaves" end
	if flag=="aligned" then return (page=="dLeaves" or page=="dOverlay") and f.sameWave and f.sameNumber end
	if flag=="returned" then return page=="dProof" and f.aligned end
	return false
end

local function tracing(k,id,f,add)
	if id=="dDoor" then
		if f.returned then
			add("Read the return with Sera.","dFiled")
			if D.hall(k) then
				add("Use the press again.","dPractice")
				add("Turn the press over.","dInventory")
			end
		elseif not f.frameFit then
			if k=="frame" then add("Inspect the rear frame.","wFrame") end
		elseif not f.borderFit then
			add("Lay the front border over the frame.","dBorder","borderFit")
		elseif D.hall(k) then
			if not f.backing then add("Test the great door.","dStone")
			elseif not f.plate then add("Take the attendant's place.","dRoll")
			elseif not f.taken then add("Take my turn as petitioner.","dTurn")
			else add("Read the attendant's copy.","dReceipt") end
		end
		if f.borderFit then add("Review the issue instruction.","dBorder") end
		if f.frameFit and not f.borderFit then
			return "The plinth reads 'Fit the face. Issue one skin. Return through the great door.' Sera unrolls your copy of the border from 02. 'I've got both ends of the building on the same table.'"
		end
		return D.status(f)
	end
	if id=="dBorder" and f.borderFit then
		if D.hall(k) and not f.backing then add("Stand at the foot of the seal.","dStone") end
		add("Review the rear rubbing.","wFit")
		return "The clipped corners meet. The border sits flush. The messenger's palm spans the whole recess.\n'Fit the face. Issue one skin. Return through the great door.'\nBex: 'Bring a rule to the desk in 02. I'll lend you mine.'"
	end
	if id=="dFiled" and f.returned then
		if D.hall(k) then
			add("Turn the press over.","dInventory")
			add("Make a practice impression.","dPractice")
		end
		add("Look at the two leaves again.","dRecord")
		return "Low Quay / The bell had already been cut up. The messenger took home its likeness on a sheet of metal. The clerk marked the bell RETURNED.\nSera: 'That form is still in use.'\nTavi: 'I know. You sent me one.'"
	end
	if id=="dRecord" and f.returned then
		add("Read the finding.","dFiled")
		return "Forked wave / 47. The earlier leaf orders four lots of bronze. The later one issues one skin. The rim and wave fit the picture. We cannot tell what the man was promised, or what anyone else took away."
	end
end

local function stone(id,f,add)
	if id=="dStone" then
		local function test(label,dest,flag)
			if f[flag] then add("Review - "..label,dest) else add(label,dest,flag) end
		end
		test("Stand the rule against the stone.","dRule","rule")
		test("Check the floor for pivots.","dPivots","pivots")
		test("Compare the two margins.","dStops","stops")
		add("Look for a way through.","dPassage")
		if worked(f) then
			add("A sliding door.","dSlide")
			add("A surface to work against.","dBacking","backing")
		end
		return "02 / The bottom of the gilt circle is worn away. Bex has brought a folding rule and a section through the hall. 'You can borrow the rule. The wall stays here.'"
	end
	if id=="dRule" or id=="dPivots" or id=="dStops" or id=="dPassage" or id=="dSlide" then
		add("Go back to the stone.","dStone")
		if id=="dRule" then return "The rule lies flat below the seal. A line of bright stone runs straight down its edge. A dragging leaf would have cut an arc." end
		if id=="dPivots" then return "No socket at either foot and no track across the floor. Bex's section shows solid stone behind the worn face." end
		if id=="dStops" then return "Two thin tracks, exactly one frame apart. Both start at the same height. Both end against a low stop. The stone between them has been rubbed smooth." end
		if id=="dSlide" then return "Bex puts a finger under each stop. 'That's as far as it slides. A petitioner would have to come through sideways, in instalments.' The tracks run down the face." end
		return "The backing is solid. To reach 10 walk round it. From 02 go right through 03, 04, 05 and 06 or left through 07 and 09. Neither passage goes under the seal."
	end
	if id=="dBacking" and f.backing then
		add("Set out the Ministry copy.","dRoll")
		return "Lay the little frame flat against the stone. The stops catch its feet. Tavi rolls the handle down the worn lines. 'You could do that all day without moving the door an inch.'"
	end
end

local function prior(p,story,key)
	local v=readScreenPlayData(p,story,key)
	return v and v~=""
end

local sheets={
	set="The reversed bell sits below the lip of the frame. Tavi holds out a hand. 'One skin, please.'",
	rigid="The hard blank bridges the recess. The roller stands at the upper stop.",
	cloth="The threads run straight across the forked wave. Tavi holds two corners taut.",
	foil="The packing foil settles into the shallowest cut under its own weight.",
	rim="The roller comes up against the lower stop. The hard blank took a bright ring from the high rim. Inside it there is nothing.",
	loose="For a moment the weave holds every line of the bell. Tavi lets go. The threads spring straight and the bell is gone.",
	back="The foil holds. On this side the rim is hollow and the forked wave runs backwards. The short branch points away from the messenger's thumb.",
	front="The rim stands up under your nail. The short branch of the wave points back at your thumb, just as it does in the picture."
}
local function attendant(p,id,f,add)
	if rollerPage(id) and not f.plate then
		controls(f,add)
		if f.roller=="back" then
			add("Check it in the polished field plate.","dMirror")
			if prior(p,"MorabandXoXaan","handover") then add("Show Tavi how Ves used a mirror.","dVes") end
		end
		return sheets[f.roller] or "Attendant's side / The Ministry frame has a clipped corner like the one on your sheet. The reversed copy of the bell fits between the two stops."
	end
	if (id=="dMirror" or id=="dVes") and f.roller=="back" then
		add("Go back to the foil.","dRoll")
		if id=="dVes" then return "You show Tavi the trick from the Quiet Ward. She props up the plate as Ves did. 'There it is. You know, I'd have had the whole thing apart by now.'" end
		return "In the polished plate the wave forks towards your thumb. Tavi puts the drawing beside the reflection. 'Right way round in there. Which side are we looking at out here?'"
	end
	if id=="dPlate" and f.plate then
		add("Walk round to the other side.","dTurn")
		return "Sera slips the good impression into your worksheet. 'One for us. Now come and ask me for your bell.' She moves her cup off the gilded circle."
	end
end

local function petitioner(id,f,add)
	local desk=f.rehearsal=="desk"
	if id=="dTurn" then
		if f.grip then add("Check the messenger's grip.","dCarry")
		elseif f.pressed then add("Pick up the loose sheet.","dHand")
		elseif f.spent then add("Go back to the fresh foil.","dBlank")
		else
			add("Queue at the edge of the gilded circle.","dCounter","rehearsal","queue")
			add("Use the scale hand at the desk.","dCounter","rehearsal","desk")
		end
		if f.rehearsal then
			return (desk and "Desk / The wooden hand is laid across the drawing. " or "Circle / Tavi keeps your place at the seal. ")
				..(f.spent and "The counter is in Sera's dish. Carry on where you left off." or "You still have the demonstration counter. You can change places.")
		end
		return "Sera slides a demonstration counter across the desk. 'It gets you one turn. You can stand where he did, or we'll do the whole thing here with the little hand.'"
	end
	if id=="dCounter" and f.rehearsal and not f.spent then
		add("Put the counter in Sera's dish.","dBlank","spent")
		add("Change places first.","dTurn")
		return desk and "The counter lies in the palm of the scale hand. Sera sets her dish beside it. A flat sheet waits under the roller."
			or "Your heels meet the rim of the circle. You can see the bell above the attendant's shoulder. Sera holds out a shallow dish."
	end
	if id=="dBlank" and f.spent then
		add("Press the foil between the stops.","dHand","pressed")
		return desk and "Sera sets the small frame against a stone offcut. The flat sheet is in place. The roller runs freely."
			or "The counter rattles once. The attendant puts the frame against the stone at the foot of the seal. You hold the foil by its edges."
	end
	if id=="dHand" and f.pressed then
		add("Fold the corner into the grip.","dCarry","grip")
		return desk and "The forked wave stands clear. A square corner sticks out between the wooden fingers. No such corner shows in the picture."
			or "The roller meets the stop. Sera lets go. You catch the sheet before it falls. One corner digs into your palm where the man's fingers close."
	end
	if id=="dCarry" and f.grip then
		add("Take my bell home.","dReceipt","taken")
		return desk and "Folded over the wooden thumb, the foil fits the outline of the man's hand. The bell faces out."
			or "You close your hand as the messenger did. The corner disappears. Tavi steps aside. The way back to the landing is clear."
	end
end

local function register(p,id,f,add)
	if id=="dReceipt" then
		add("Unfold the two leaves.","dLeaves")
		add("Ask Iri for a blank receipt.","dIri")
		return "Attendant's copy / Low Quay harbour bell. Forked wave, 47. RETURNED, ticked in the keeper's hand.\nThere is a box for the object and a box for the petitioner. There is nowhere to write what the attendant handed over."
	end
	if id=="dIri" then
		add("Compare the leaves with Sera.","dLeaves")
		return "Iri sends a blank from Receiving. 'Did he sign for the bell, or did he sign in the box with the bell on it?' The lines on her copy fall in precisely the same places."
	end
	if id=="dLeaves" then
		if not f.sameWave then add("Match the forked waves.","dWave","sameWave") end
		if not f.sameNumber then add("Check both accession numbers.","dNumber","sameNumber") end
		add("Put the return before the cutting order.","dDates")
		if f.sameWave and f.sameNumber then
			if f.aligned then add("Review the fit against the picture.","dProof")
			else add("Lay the foil over the messenger's hand.","dProof","aligned") end
			if prior(p,"MorabandWatchers","filed") then add("Borrow Bex's clear procession sheet.","dOverlay") end
		end
		return "Earlier leaf / Forked wave, 47. Cut across the sign. Four equal lots of bronze.\nLater leaf / Forked wave, 47. Issue one skin. A man walks away with his bell.\n"
			..(f.sameWave and "Wave matched. " or "")..(f.sameNumber and "Number matched." or "")
	end
	if id=="dWave" or id=="dNumber" or id=="dDates" then
		add("Set the leaves side by side.","dLeaves")
		if id=="dWave" then return "The short branch ends in the same tiny hook on both leaves. It even shows on the strip that went to the household." end
		if id=="dNumber" then return "Both entries carry 47. Sera checks the margin twice. 'They kept the number even after they cut through the mark.'" end
		return "A corner of the dispatch is sewn under the receipt. The cutting order was already bound in when the clerk drew the messenger."
	end
	if id=="dOverlay" and f.sameWave and f.sameNumber then
		if f.aligned then add("Review the fit against the picture.","dProof")
		else add("Lay the foil over the clear sheet.","dProof","aligned") end
		return "Bex lends you the clear sheet from the Three Watchers. You trace the hand and lift the sheet. The original can stay safely under glass."
	end
	if id=="dProof" and f.aligned then
		add("Record the return of a likeness.","dFiled","returned")
		add("Leave the two leaves open.","dLeaves")
		return "Your thumb covers half the rim. Just beyond the nail, the wave forks. Every line agrees down to the fold.\nSera: 'What went home to Low Quay?'\nTavi turns the sheet edge on. 'Something you could slip under a door.'"
	end
end

local practice={
	dBell="Forked wave / A bell with a mouth as wide as your thumb. The tongue beside it is a raised sliver of foil.",
	dBeam="Three dots / The beam rises out of the foil. The little cups of the nested weights catch a drop of tea.",
	dStaff="Split square / A short staff with its seal turned a quarter turn. The two halves of the square meet.",
	dBlankRim="Only the border comes up. Sera has left the centre of the copy blank. Six stands are still unassigned."
}
local function practicePage(id,add)
	if id=="dInventory" then
		add("Set the press upright.","dPractice")
		return "A small plate is screwed to the underside. Imperial Ministry of Archaeology. Demonstration press. Property of Receiving.\nSomeone has scratched 'Please bring it back' under the last line."
	end
	if id=="dPractice" then
		add("Roll a bell and tongue.","dBell")
		add("Roll a beam and weights.","dBeam")
		add("Roll a staff and seal.","dStaff")
		add("Try one of the unknown stands.","dBlankRim")
		add("Look under the press.","dInventory")
		return "Sera hands you a stack of scrap foil. Pick a face and run the roller. P4-K smooths each sheet flat for the next visitor."
	end
	if practice[id] then
		add("Smooth it flat and try another.","dPractice")
		return practice[id]
	end
end

function D.page(p,k,id,f,add)
	if not f.bothLedgers then return end
	local text=tracing(k,id,f,add)
	if text then return text end
	if not D.hall(k) or not f.borderFit then return end
	if f.returned then return practicePage(id,add) end
	if not f.backing or id=="dBacking" then return stone(id,f,add) end
	if not f.plate or id=="dPlate" then return attendant(p,id,f,add) end
	if not f.taken then return petitioner(id,f,add) end
	return register(p,id,f,add)
end

return D
