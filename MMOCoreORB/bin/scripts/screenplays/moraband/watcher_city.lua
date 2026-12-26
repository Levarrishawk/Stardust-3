-- A City Without Walls. Physical visits supply copies. The deductions travel with the reader.
local C={}

function C.progress(f)
	if f.doors then return "A City Without Walls complete. Tal has the width of the missing door. Both trays are in your book." end
	if not f.shelter and not f.apron then return "A City Without Walls - copy the shelter tray at A, 6812, -2932 and the dispatch case at B, 6900, -2924. Either order works." end
	if not f.shelter then return "Copy the shelter tray at A, 6812, -2932. The dispatch case is in your book." end
	if not f.apron then return "Copy the loading apron case at B, 6900, -2924. The shelter tray is in your book." end
	if not f.door then return "Fit the plan, annotate the jamb and try the fittings in the shelter drawing." end
	if not f.fracture then return "Match the old break on the dispatch slips in the apron case." end
	if not f.translated then return "Ask for the translator's reading of the joined slips." end
	if not f.transfer then return "Compare the order with the shelter. What was this place used for?" end
	return "Check the salvage tally against the empty thresholds. Tal is on the line."
end

function C.site(k,f,add)
	if k=="a" then
		if f.shelter then add("Reopen the shelter tray.","shelter")
		else add("Copy the shelter plan and sill impression.","shelter","shelter") end
		return "A  /  West of the road\nThe wind has picked out a row of sockets in the clay. A screen, a pen or the side of a house? The sampling tray holds three drawings of this patch of ground."
	elseif k=="b" then
		if f.apron then add("Reopen the dispatch case.","apron")
		else add("Copy the slips and the seal impression.","apron","apron") end
		return "B  /  East of the road\nA drainage cut under the loading apron caught two pieces of fired clay. Somebody bundled the field copies in the last clean sheet of a freight ledger."
	end
end

local function marks(f)
	if f.marks=="height" then return "Pencil note - possibly a child's height chart. No names or dates." end
	return "Pencil note - purpose unknown. A height chart is one possibility."
end

local function shelter(id,f,add)
	if not f.shelter then return end
	if id=="shelter" then
		add("Lay the old plan over the rake marks.","plan")
		add("Examine the jamb. Annotate the cuts.","jamb")
		if f.door then add("Read the hinge rubbing.","rubbing")
		elseif f.hearth and f.marks then add("Fit something into the empty rebate.","fit") end
		return "A  /  Shelter tray\nA crescent of wear sweeps out from one socket. Ankle-high on the drawing, the corner of a metal fitting has pressed into the sill. The wall above it has been patched three times."
	end
	if id=="plan" then
		if f.hearth then add("Review the three repairs.","hearth")
		else
			add("Register the plan against the newest hearth.","offset")
			add("Match the parallel rake marks across all three layers.","hearth","hearth")
		end
		return "Three outlines of a cooking ring. The wall stays on the same rake marks in all three drawings. The rings sit a handspan apart. What stayed put?"
	end
	if id=="offset" then
		add("Realign the drawings.","plan")
		return "The fires coincide, but the sockets wander through a solid wall. Try using the marks the plasterer left behind."
	end
	if id=="hearth" then
		add("Return to the shelter drawing.","shelter")
		return "The cooking ring moved twice. The third patch covers the rim of an earlier hearth. Somebody kept making supper while the wall came apart around them."
	end
	if id=="jamb" then
		if f.marks~="height" then add("Pencil in a possible child's height chart.","annotation","marks",nil,"height") end
		if f.marks~="unknown" then add("Leave the purpose unidentified.","annotation","marks",nil,"unknown") end
		return "Short cuts climb one side of the frame. The two lowest feel smooth in the mould, as if a thumb used to find them every day.\n"..(f.marks and marks(f) or "How would you label them?")
	end
	if id=="annotation" then
		add("Return to the shelter drawing.","shelter")
		return marks(f).." You can revise this note at any time."
	end
	if id=="fit" and f.hearth and f.marks and not f.door then
		add("Slide a roof rail into the recess.","rail")
		add("Drop a pen bar across the gap.","bar")
		add("Swing a door from the two hinge beds.","rubbing","door")
		return "Two recesses, one above the other. A shallow arc fans out from their base. Lay a fitting on the drawing that accounts for all three marks."
	end
	if id=="rail" or id=="bar" then
		add("Try another fitting.","fit")
		return id=="rail" and "The rail would rest in the upper socket. What would cut a curve in the floor?" or
			"The bar slips into one recess. Lift it out and the bottom edge clears the floor altogether. The wear follows a pivot."
	end
	if id=="rubbing" and f.door then
		add("Review the shelter tray.","shelter")
		return "The door sweeps the arc exactly. Keep the width and the spacing of both hinges. A bronze leaf stamped a bird into the sill clay. One fork of its tail is missing. Two gaps in the impression mark lost rivets.\n"..marks(f)
	end
end

local function apron(id,f,add)
	if not f.apron then return end
	if id=="apron" then
		if f.fracture then add("Examine the joined seal.","joined")
		else add("Match the break across the dispatch slips.","breaks") end
		local line=f.corrected and "Tal  /  You sorted out my missing pin. Let me earn that favour. Put the impressions face up." or
			"Tal  /  Payroll wants to know how much a pin weighs. I'll ask them when they last carried one. Let's see those slips."
		return "B  /  Loading apron\n"..line
	end
	if id=="breaks" and not f.fracture then
		add("Line up the straight edges.","trim")
		add("Join the pale, freshly chipped corners.","chip")
		add("Fit the dark forked fracture through the seal.","joined","fracture")
		return "Straight ruled margins, two pale chips and a dark branching break. A split seal crosses the old surface. One small corner is still missing. Which edges went together?"
	end
	if id=="trim" or id=="chip" then
		add("Try another join.","breaks")
		return id=="trim" and "The ruling looks tidy. The two halves of the seal face away from one another." or
			"Fresh chips from the sampling tool. The clay inside the old break has had time to darken."
	end
	if id=="joined" and f.fracture then
		if f.stand then add("Ask for the translator's reading.","order",not f.translated and "translated" or nil) end
		return "The dark branches interlock. The impression closes around the seal of a Sith labour office. Keep the broken corner open."..
			(f.stand and " The two pins on the corrected plan orient the dispatch." or " File the copy. You need the corrected survey to orient the dispatch.")
	end
	if id=="order" and f.stand and f.translated then
		if f.trays and not f.transfer then add("Compare the order with the shelter.","purpose") end
		add("Hear the translator explain the blank.","blank")
		return "Intake by household. Issue by trade.\nQuarry train to form beyond the north rise. Release beasts and carts to the stone detail.\nThose unable to make the march remain at south gate. Next collection ______."
	end
	if id=="blank" then
		add("Read the order again.","order")
		return "The clay is smooth after 'next collection'. There was room for a date. Nobody entered one. We can't say whether anyone came back."
	end
end

local function conclusion(id,f,add)
	if not f.stand or not f.trays or not f.translated then return end
	if id=="purpose" and not f.transfer then
		add("A quarry village.","quarryTown")
		add("A market beside a freight road.","market")
		add("A holding and transfer camp.","campOrder","transfer")
		add("Ask for the translator's reading again.","order")
		return "A patched wall. Three hearths. On one side of the lane, people lived together. On the other, someone issued them by trade. What accounts for both trays?"
	end
	if id=="quarryTown" or id=="market" then
		add("Try another interpretation.","purpose")
		add("Read the order again.","order")
		return id=="market" and "The apron could serve a market. But the office assigns the people themselves to the train. Where are the prices?" or
			"That explains the stone and the hearths. Why would a village take in whole families and send them on in separate trades?"
	end
	if not f.transfer then return end
	if id=="campOrder" then
		add("Compare the salvage tally and thresholds.","salvage")
		return "Bex  /  They lived here long enough to move a hearth twice. Then a clerk divided up the households to fill a quarry train. Our drill went through the road between the two desks."
	end
	if id=="salvage" then
		add("Check what went on the carts.","tally",not f.tally and "tally" or nil)
		add("Check the empty hinge beds.","pins",not f.pins and "pins" or nil)
		if f.doors then add("Replay Tal's question.","width")
		elseif f.tally and f.pins then add("Account for the missing doors.","account") end
		return "The order assigned every cart to the stone and sent the people on foot. The roofing was stacked for salvage. Turn the freight sheet over. Someone used the back for a drawing of the thresholds."
	end
	if id=="tally" or id=="pins" then
		add("Turn the sheet over.","salvage")
		if f.tally and f.pins and not f.doors then add("Account for the missing doors.","account") end
		return id=="tally" and "Dressed blocks by the cartload. Roof panels in stacks. Two bundles of long rafters short. There's a line for doors. The clerk has written zero." or
			"Every sampled threshold is empty. The leaves are intact in the impressions. On the inside edge of each pin bed, a small crescent where the punch slipped. Someone drove the pins out from inside."
	end
	if id=="account" and f.tally and f.pins and not f.doors then
		add("The doors went with the stone.","cart")
		add("The doors rotted off the hinges.","rot")
		add("Someone inside took the doors down. Show Tal the width.","width")
		return "The timber has gone. Which conclusion fits the tally and the punch marks? Leave the question of where the doors went open."
	end
	if id=="cart" or id=="rot" then
		add("Reconsider the thresholds.","account")
		return id=="cart" and "The stone is counted down to the last broken block. The door count is zero." or
			"The wood could decay. That would leave the pins in place. Look at the punch marks."
	end
	if id=="width" and f.tally and f.pins then
		add("For what?","question",not f.doors and "doors" or nil)
		return "You send the shelter drawing. Tal holds a length of packing cord against the scale.\nTal  /  That's about right."
	end
	if id=="question" and f.doors then
		add("Keep both trays in the book.","city")
		return "Tal  /  Depends. Can you get your hand through the hinge?\n\nA City Without Walls complete. The door drawing, the broken slip and the two missing bundles are on file."
	end
end

local function replies(p,id,f,add)
	if not f.transfer then return end
	local census=readScreenPlayData(p,"MorabandDreshdae","census")
	local school=readScreenPlayData(p,"MorabandAcademy","filed")=="1"
	local filed=readScreenPlayData(p,"MorabandMinistry","ending")
	if id=="calls" then
		add("Ask Jessa Rinn about the freight order.","freightOrder")
		if census=="households" or census=="quarry" then add("Compare Nemi's village return.","villageOrder") end
		if school then add("Ask Bex about the Academy's orders.","schoolOrder") end
		if filed=="seal" or filed=="release" then add("Ask Bex what will go in the archive.","archiveOrder") end
		return "Dreshdae has the dispatch on the radio. Bex is listening from the outpost."
	end
	if id=="freightOrder" then return "Jessa  /  I sign under the line that says I'll carry the freight. Their names would have gone on the line above it." end
	if id=="villageOrder" then
		return census=="households" and "Nemi  /  We sent addresses. If the Ministry writes back, the letter comes to your house. This is the first form I've seen where the house goes away." or
			"Nemi  /  We gave them a number against Tovan's licence. The quarry owes stone. This clerk would have counted the cutters as part of the shipment."
	end
	if id=="schoolOrder" then return "Bex  /  Just like the Academy exercise. The instruction tells you exactly what to do. Try finding the name of the person who gave it." end
	if id=="archiveOrder" then
		return filed=="seal" and "Bex  /  The Valley file is still sealed. Anyone on this survey can read these slips. That includes Tal." or
			"Bex  /  The cutters had names we could give back. This office left us trades. I'll leave the space for a name on the copy."
	end
end

function C.page(p,k,id,f,add)
	if id=="city" then
		if f.shelter then add("A - open the shelter tray.","shelter")
		else add("Mark A - shelter, 6812, -2932.","mark_a",nil,"a") end
		if f.apron then add("B - open the loading apron case.","apron")
		else add("Mark B - loading apron, 6900, -2924.","mark_b",nil,"b") end
		if not f.stand then return "Your field copies are safe. Finish the Three Watchers survey to compare the two sides of the road." end
		if f.fracture then add("Read the translated order.","order",not f.translated and "translated" or nil) end
		if f.transfer then
			add("Review the camp and salvage sheet.","campOrder")
			if not f.doors then add("Account for the missing doors.","salvage") end
			add("Call the outpost and Dreshdae.","calls")
		elseif f.trays and f.translated then add("Interpret the order.","purpose") end
		return C.progress(f)
	end
	return shelter(id,f,add) or apron(id,f,add) or conclusion(id,f,add) or replies(p,id,f,add)
end

return C
