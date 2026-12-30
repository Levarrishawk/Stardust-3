-- Exhibit 44. The evidence stays on the witness slip. The original leaves play at handover.
local C={}

local function nextStep(f)
	if not f.signed then return "Ask Iri Dast in Receiving to take a witness slip." end
	if not f.recess then return "Open the padded box beside Iri. What used to fit in it?" end
	if not f.labels then return "Ask Q6-M across the aisle in Receiving for the sequence of labels." end
	if not f.ticket then return "Go straight past the grille to Conservation. Follow the passage opposite the entrance. Find the lamp on the proof bench." end
	if not f.identified then return "Take the side passage out of Receiving and down the slope. Turn into the galley before the next fork. Ask Holl about the teaching racks." end
	if not f.custody then return "Have Holl Brenn seal the chipped piece for Security. The original is still in the galley." end
	if not f.impression then
		if f.clean and f.rocked then return "Apply both saved impressions on your witness slip." end
		return "Try both lifts at the galley impression pad. Use the copy."
	end
	if not f.lesson then
		if f.viewed then return "Compare the public lesson with your proof on the witness slip." end
		return "Leave the galley. Turn down the hall away from Receiving. Either fork reaches the study hall. Look just north of the two directories for the model against the partition."
	end
	return "Exhibit 44 is in custody. Your two impressions and Omor's lesson are on file."
end

local function receiving(k,id,f,add)
	if k=="iri" then
		if id=="offer" then
			add("What am I destroying?","terms")
			add("I need directions first.","directions")
			return "Iri Dast  /  Have you ever witnessed the destruction of an antiquity? I have one on tomorrow's sheet and I need somebody from outside the Ministry."
		end
		if id=="terms" then
			add("Can I see it?","witness")
			add("What am I liable for?","liability")
			return "Iri  /  A bread stamp. Fired clay. About the size of my thumb. Original, number 44. Someone's put 'teaching duplicate' in the space where I'm supposed to say how we destroyed it."
		end
		if id=="liability" then
			add("Show me the object first.","witness")
			return "Iri  /  Whatever you sign for. There's 250 credits for recovering a mislaid original. I can hold the disposal order while you look."
		end
		if id=="witness" then
			add("Take the witness slip. Hold the disposal order.","signed","signed")
			add("Leave the slip unsigned.","site")
			return "Iri  /  That's why I need an independent witness. There isn't anything in the box. The workshop asked for thirty-six copies. I'd settle for finding the one they started with."
		end
		if id=="signed" then return "Iri  /  Disposal suspended. Start with the padded transport box beside this counter. Leave the paper on the bottom where it is." end
		if id=="signAway" then return "Weight of material destroyed    __________________\n\nIri  /  I've been staring at that line all morning." end
		if id=="audit" then
			if f.lesson then return "Iri  /  I'll keep the exhibit on hold. You've given me something to put in the space for method of destruction. 'None.'" end
			if f.custody then return "Iri  /  The sergeant called twice. Once for the stamp and once to say how pleased he was with the padding." end
			return nextStep(f)
		end
	end
	if k=="box" then
		if id=="packing" then
			add("A rack of student copies.","rackSize")
			add("One object, with a pad under the handle.","padded","recess")
			return "Folded paper covers the base. A single round hollow. Beside it, a narrow channel with a little square of felt pressed into one end. Count how many pieces could travel without knocking together."
		end
		if id=="rackSize" then
			add("Look at the recess again.","packing")
			return "A rack would have left parallel lines. There is just room for one handle and no seat for a second stamp."
		end
		if id=="padded" then return "The extra thickness kept a low handle level. Sketch saved. Q6-M has the movement labels across the aisle." end
	end
	if k=="q6" then
		if id=="route" or id=="drawer" or id=="delivery" or id=="fault" then
			add("Where is the original kept?","drawer")
			add("Where did the package go?","delivery")
			add("You sent an antiquity to the kitchen!","fault")
			add("Put the labels in the order you read them.","sequence","labels")
			if id=="drawer" then return "Q6-M  /  Restricted archive B. Drawer 44. An extremely secure location." end
			if id=="delivery" then return "Q6-M  /  Galley. Signed for by a man with flour on his thumb." end
			if id=="fault" then return "Q6-M  /  My instructions were to deliver teaching materials. The kitchen has acknowledged receipt. Would you like to see the thumb?" end
			return "Q6-M  /  I have two entirely satisfactory answers. Which question were you asking?"
		end
		if id=="sequence" then return "B, drawer 44. Original issued to Conservation. New label in repair queue. Teaching duplicate. Deliver with mould to galley.\n\nQ6-M  /  The conservator keeps a photograph under the lamp. Continue past us to the proof bench." end
	end
	if k=="proof" then
		if id=="photo" then
			add("Look for a missing corner on the face.","corner")
			add("Slide the pad under the repaired handle.","fit")
			return "Talla's intake photograph. A round stamp with a worn edge. Pale material fills a break in the low handle. Lay your sketch of the recess against the print."
		end
		if id=="corner" then
			add("Check the side view.","photo")
			return "The rim is worn all round. The little felt pad lies beyond it."
		end
		if id=="fit" then
			add("Read the work ticket. Stop the whole batch.","ticket","ticket")
			return "The patch lies directly over the pad. An old break, filled after firing. A cast will carry the shape of the patch. It won't have a break underneath."
		end
		if id=="ticket" then
			return "Talla  /  We took the mould, put the master back in its box and sent both off together. The galley got the lot.\n\nBack through Receiving, take the passage down the slope. Turn off for the galley before the fork."
		end
	end
end

local function kitchen(p,k,id,f,add)
	if k=="holl" then
		if id=="batch" then
			add("How can I test a copy?","reject")
			return "Holl  /  Thirty-six for the students. One to show them what a good one looks like. I thought that was the arrangement. Look along the three racks opposite me. Mind the ones that are still warm."
		end
		if id=="sleeve" then
			add("Check the number. Hand it over to Q6-M.","receipt","custody")
			add("Wait. Let me check the repair again.","site")
			return "Holl lays the chipped original in the padded sleeve. The repair settles level.\n\n44   /   Galley to Security   /   Original   /   Disposal on hold"
		end
	end
	if k=="rack" then
		if id=="racks" then
			add("Set aside every piece with a continuous mould seam.","shortlist")
			add("Discard everything chipped or worn.","wear")
			add("Ask Holl to break a reject.","reject")
			if CreatureObject(p):hasSkill("crafting_artisan_novice") then add("Artisan - read the firing marks.","kiln") end
			return "Holl  /  Thirty-six copies and one example. Three racks. You can sort most of them just by running a nail down the join.\n\nFind the original in Talla's photograph."
		end
		if id=="wear" or id=="kiln" then
			add("Sort by the mould seam.","racks")
			if id=="wear" then return "Every copy has the same worn rim. The mould took that too." end
			return "The mould reproduces the repair in one firing. The master's handle was patched after the body had cooled. Look below the pale patch."
		end
		if id=="shortlist" then
			add("Test the darkest piece.","smoke")
			add("Weigh the heaviest piece.","heavy")
			add("Look under the chipped handle.","chip")
			return "Thirty-four clean seams. Three pieces need a closer look. The photograph shows a pale patch over a break in the handle."
		end
		if id=="smoke" or id=="heavy" then
			add("Return to the three candidates.","shortlist")
			if id=="smoke" then return "A damp cloth takes off the smoke. The patch is paint. The mould seam runs right through it." end
			return "A small weight rattles beneath the handle. A teaching aid. The seam continues around the plug."
		end
		if id=="chip" then
			add("Match the separate filler to the photograph.","identified","identified")
			add("Compare another candidate.","shortlist")
			return "A chip exposes old red clay. The seam stops at the patch. A thin tongue of pale filler runs into a fracture under it, exactly where Talla photographed the repair."
		end
		if id=="identified" or id=="checkChip" then return "Original identified. The chipped handle fits the pad. Have Holl seal it for Security across the galley. Only the student copies go on the proof pad." end
	end
	if id=="reject" then
		add("Back to the work.","site")
		return "Holl snaps a reject across the white patch. Solid red all the way through. 'See? That one's baked in one piece. Look for two.'"
	end
	if k=="pad" then
		if id=="test" or id=="rock" or id=="lift" then
			add("Rock the copy from side to side.","rock",not f.rocked and "rocked" or nil)
			add("Press flat. Lift straight up.","lift",not f.clean and "clean" or nil)
			if id=="rock" then return "Three reeds. The rocking motion smears a short stroke below them. A very handsome badge. Keep the spoiled proof for comparison." end
			if id=="lift" then return "Three reeds over a short bar. The clay lifts cleanly. You can feel the line below the stems with a fingertip." end
			return "Use a teaching copy on the soft pad. Try both lifts and keep the results. Holl keeps food on the other side of the room."
		end
	end
end

local function lesson(k,id,f,add)
	if id=="receipt" then
		return "Q6-M  /  Security acknowledges one original, sleeve 44. Recovery fee, 250 credits deposited.\n\nHoll  /  Take one of the copies to the pad beside the stove. Try both lifts."
	end
	if id=="proofs" then
		return "Witness slip   /   Rocked, three reeds. Straight lift, three reeds above a bar. Compare the baking mark with Omor's lesson on the public model in the study hall."
	end
	if k=="model" then
		if id=="play" then
			add("Look at the commander's badge.","badge")
			add("Follow the loaves on the cart.","loaves")
			add("Trace the river.","river")
			return "The Relief of Red Ford   /   Public lesson\n\nOmor Rikan, recorded  /  The commander broke the blockade and crossed the river. Here he returns grain to a grateful city.\n\nChoose a detail to follow."
		end
		if id=="badge" or id=="loaves" or id=="river" then
			add("Finish the lesson and save the caption.","viewed",not f.viewed and "viewed" or nil)
			add("Play another detail.","play")
			if id=="badge" then return "The commander's raised arm turns towards the city. Three reeds shine on the cuff. Nothing beneath them." end
			if id=="river" then return "A ribbon of blue stone. A cart travels along it on a little brass rail. By the time it reaches the gate the wheels have ceased to turn." end
			return "Each loaf bears a little spray of three reeds. A strip of plain crust under every one. The cart carries no other mark."
		end
		if id=="viewed" then return "Omor  /  The first bread in eight days, bearing the commander's badge.\n\nCaption saved. The three reeds on the bread have no line below them." end
	end
	if id=="compare" or id=="same" or id=="blame" then
		add("The two impressions prove the commander owned the ovens.","same")
		add("The cook tampered with the original.","blame")
		add("The model leaves out the bar on a clean impression.","lesson","lesson")
		if id=="same" then return "Only the spoiled impression matches the badge. We still don't know whose ovens these were." end
		if id=="blame" then return "You made the bar disappear yourself, using a copy. The original was already under seal." end
		return "Approved display   /   Three reeds on the bread and cuff.\nYour proofs   /   Reeds alone when rocked. Reeds over a bar when lifted cleanly.\n\nWhich correction can you support?"
	end
	if id=="lesson" or id=="finding" then
		return "Omor  /  I spent all morning saying 'three reeds' into that machine. Nobody showed me the fourth stroke.\n\nObjection recorded. Exhibit 44 is safe in custody. The public caption stands pending review."
	end
end

function C.site(k,f,add)
	if k=="iri" then
		if not f.signed then add("Missing from Stores - hear Iri's request.","offer")
		else
			add("Check the disposal order.","audit")
			if not f.custody then add("Try signing for destruction now.","signAway") end
		end
	elseif k=="box" and f.signed and not f.recess then add("Inspect the transport recess.","packing")
	elseif k=="q6" and f.recess and not f.labels then add("Trace both labels for exhibit 44.","route")
	elseif k=="proof" and f.labels and not f.ticket then add("Compare the packing with Talla's photograph.","photo")
	elseif k=="holl" and f.ticket and not f.custody then
		if f.identified then add("Seal the original for Security.","sleeve") end
		add("How many did they send you?","batch")
	elseif k=="rack" and f.ticket then
		if not f.identified then add("Sort the teaching racks.","racks")
		elseif not f.custody then add("Check the repaired handle again.","checkChip") end
	elseif k=="pad" then add("Try the public stamp demonstration.","test")
	elseif k=="model" then add("Play The Relief of Red Ford.","play") end
end

function C.page(p,k,id,f,add)
	if id=="slip" then
		if f.recess then add("What have I established?","facts") end
		if f.signed then add("What am I assuming?","doubts") end
		if f.lesson then add("Read the correction.","finding") end
		return nextStep(f)
	end
	if id=="facts" then
		if f.custody then return "Security holds original 44, red clay under a pale repair. Q6-M returned the numbered receipt. Recovery fee paid. Disposal on hold." end
		if f.identified then return "The chipped handle has separate filler over a break. It is the original. Holl still has it." end
		if f.ticket then return "Talla photographed a pale repair over old clay. The mould and master went to the galley together. Inspect the three teaching racks." end
		if f.labels then return "B released an original. Someone changed the description in the repair queue. The kitchen received a teaching duplicate. Check Conservation." end
		return "One recess. A piece of felt kept the handle level. Q6-M should have the labels."
	end
	if id=="doubts" then
		if f.impression then return "An impression can tell you how a mark was made. It cannot tell you who owned the oven or who ate the bread." end
		if f.ticket then return "Receiving a box marked 'teaching duplicate' tells us nothing about what the cook knew." end
		return "A missing object is not proof of theft. Start with what fitted in the box and follow the labels." end
	return receiving(k,id,f,add) or kitchen(p,k,id,f,add) or lesson(k,id,f,add)
end

function C.links(id,f,add)
	if f.custody and f.rocked and f.clean and not f.impression then
		add("Apply both impressions to the witness slip.","proofs","impression")
	elseif f.impression and f.viewed and not f.lesson and id~="compare" and id~="same" and id~="blame" then
		add("Compare Omor's caption with both proofs.","compare")
	end
	if f.signed and id~="slip" then add("Witness slip and next step.","slip") end
end

return C
