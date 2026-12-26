-- By Order of the Victor. A reading docket belongs to one witness.
-- The archive checks it independently of physical access to the room.
local V={}

local function security(k)
	return k=="nul" or k=="appeal"
end

local route="From the east directory walk north along the study hall wall. Pass the Security directory and enter the corridor. Turn west, then north for Nul. The east door leads to B. Go south at the junction to return to the study hall."

function V.nextStep(f)
	if not f.docket then return "By Order of the Victor. Ask Sergeant Nul about sleeve 44.\n\n"..route end
	if not f.lot then return "Reading docket 44. Leave the Security counter by the south passage. Turn east, straight past the study hall turn. Open the old catalogue at the lamp inside B and put the cards back on their cord." end
	if not f.translated then return "Lot RF-7. Open the field packet under the lamp in B. Read the translation against the wide photograph." end
	if not f.terms then return "Compare the four standards with the issue board on your slip. Correct the account of the crossing. You can use the photographic copy here." end
	if not f.revisions then return "Put the three Ministry papers in order at the reading desk in B or the requests terminal beside Nul. Look for what the writer already had in hand." end
	return "Nul has offered an interview with Deputy Curator Leth Orsen in the review office. The case is under review. Security holds the original. You can flag the shield and kiln ledger on your copy of the record."
end

function V.greeting(k,f)
	if k=="security" then return route end
	if k=="archive" then
		if not f.docket then return "B  /  Drawer 44. The shelf mark is all that shows through the shutter. Individual reading requests go to Sergeant Nul. Leave west, go straight past the turn for the study hall, then turn north to Security." end
		return "B  /  Drawer 44. The lamp comes on over the reading copy. A short piece of cord lies in the groove along the bottom of the tray. The original stays with Security."
	end
	if security(k) then
		if f.revisions then return "Nul  /  The sleeve is here. The record's here. If the curator wants to see either of them, she can come down and sign like everybody else." end
		if f.docket then return "Nul  /  Your docket lets you see what was in the drawer before the last entry. Leave by the south passage and turn east. Keep going past the study hall turn. First desk inside B." end
		if f.caption then return "Nul  /  I have the returns sleeve. I have your correction. All I need now is the number of the piece that replaced yours." end
		return "Security  /  Sergeant Nul counts the receipts again. The records guard waits with one hand out.\n\nNul  /  You can ask how to read a file. You'll need a case of your own before I can open one."
	end
end

local function authority(id,f,add)
	if id=="permit" then
		return "Nul  /  Bring me a witness number and a reason to reopen a description. If somebody's already sent me the object, all the better. You'll find Iri at Receiving and the public exhibit in the study hall."
	end
	if not f.caption or not f.custody or f.docket then return end
	if id=="checkSeal" or id=="keepIt" or id=="whoOrdered" then
		add("Take the original off my hands.","keepIt")
		add("Who authorised the change in the catalogue?","whoOrdered")
		add("Lay the movement record beside the sealed sleeve.","numbers")
		if id=="keepIt" then return "Nul  /  I did. The kitchen sent it up in a padded sleeve. Found a little square of felt in there too. Had to give that a receipt of its own." end
		if id=="whoOrdered" then return "Nul  /  The authority goes with the old description. What I've got on my screen is the new one. Find me the entry you want to appeal." end
		return "Nul  /  A teaching copy went to the cook. An original came back. If someone substituted a copy, there ought to be two numbers. Shall we have a look?"
	end
	if id=="numbers" or id=="nextNumber" or id=="copyList" then
		add("Find a second object under the next number.","nextNumber")
		add("Put all thirty-six student copies on hold.","copyList")
		add("Request the previous description of item 44.","docket","docket")
		if id=="nextNumber" then return "Nul  /  Forty-five is a hinge. Been a hinge every day since it came in. Compare the numbers on the two lines again.\n\n44   Original received\n44   Teaching duplicate issued" end
		if id=="copyList" then return "Nul  /  Holl will be delighted to count them for you. Which of the thirty-six has a handle patched after firing? Both of these entries carry the same number, 44." end
		return "Security receipt   44   Original, handle repaired. Seal intact.\nMovement record   44   Teaching duplicate. Send to Conservation for disposal.\n\nNul  /  There. Where would you like me to look?"
	end
end

local function drawer(id,f,add)
	if not f.docket then return end
	if id=="cord" or id=="byNumber" or id=="waxFirst" then
		add("Sort by the new department numbers.","byNumber")
		add("Start with the tie. Its right edge is sealed.","waxFirst")
		add("Start with the stamp. The cord begins there.","knot","firstCard")
		if id=="byNumber" then return "C-8, D-19, 44. The cord would have to pass through the wax seal and start all over again. Try the edges of the cards." end
		if id=="waxFirst" then return "The seal closes over the free end of the cord. That was the last thing the recorder did. Look for the starting knot on the left." end
		return "Three cards, one cut cord. Read from the fixed knot on the left to the seal on the right.\n\nReturns D-19   Plate, holes on both sides.\nMilitary C-8   Standard tie, wax on the right.\nConservation 44   Bread stamp, knot on the left."
	end
	if id=="knot" or id=="closeEarly" then
		add("Thread the standard tie next.","closeEarly")
		add("Thread the plate, then seal with the tie.","lot","lot")
		if id=="closeEarly" then return "That shuts the register with the photograph still on the table. Which card can take a cord on both sides?" end
		return "The knot holds. There is the start of an R on the stamp card. The plate card has a hole at either end. The standard tie still carries the recorder's seal. Which goes in the middle?"
	end
	if id=="lot" or id=="oldLot" then
		if not f.translated then add("Open RF-7 and read the translation.","translation","translated") end
		return "Stamp, plate, tie. A single line of ink runs across their top edges. RF-7.\n\nExcavation lot RF-7  /  Red Ford, east gate. Original bread stamp, photograph of issue board, tie from a company standard. See also the folded sheet filed under the lot number."
	end
end

local translation="RF-7  /  Terms accepted at the ford\n\nThe city keeps the crossing. The four companies of the advance guard lay down arms. Their standards remain with the city until the men are exchanged.\n\nFour impressions close the sheet. Hook, ladder, split ring, long tooth."

local function crossing(id,f,add)
	if not f.translated then return end
	if id=="translation" or id=="treaty" then
		if not f.terms then add("Lay the full photograph beside the terms.","crossing") end
		return translation
	end
	if not f.terms and (id=="crossing" or id=="wholeWar" or id=="relief") then
		add("The city won the entire war.","wholeWar")
		add("The commander crossed and relieved the city.","relief")
		add("The city held the ford and fed the prisoners.","terms","terms")
		add("Check the four signs on the terms again.","treaty")
		if id=="wholeWar" then return "The agreement binds four companies at one crossing. The rest of the army could have fought again the very next morning." end
		if id=="relief" then return "The commander's own advance guard gave up its weapons here. The city kept the crossing and took charge of feeding the men. The little cart in the lesson goes the wrong way." end
		return "The same four signs sit below a crossed weapon on eight daily leaves. The bakehouse sent ninety-six loaves through the guarded hatch each day. The eight collectors ate separately.\n\nWhat happened at Red Ford?"
	end
	if id=="terms" then
		return "Correction  /  The city held Red Ford. Four companies surrendered there. For eight days the city fed ninety-six prisoners. It held their standards pending exchange.\n\nA second envelope is tucked inside the file. The seal is modern."
	end
end

local function papers(id,f,add)
	if not f.terms or f.revisions then return end
	if id=="papersOrder" or id=="tooSoon" or id=="noProof" then
		add("Begin with Orsen's receipt for the translation.","noProof")
		add("Begin with the instruction to split the lot.","tooSoon")
		add("Begin with approval of the exhibition proof.","printFirst","printFirst")
		if id=="noProof" then return "The translator wrote 'correction to the printed lesson' across the top. A clipping of the approved caption is pinned to it. That clipping had to exist already." end
		if id=="tooSoon" then return "The order tells the clerk to detach the translation acknowledged below. The clerk folded the receipt up inside it. What did the translator have to correct?" end
		return "Three papers have slipped out of their fasteners. Put them in order.\n\nAn instruction to detach an acknowledged translation.\nA receipt for a correction to the printed lesson.\nA proof marked 'Approved. Release to printer.'"
	end
	if id=="printFirst" or id=="skipReceipt" then
		add("Send the splitting order straight to the clerk.","skipReceipt")
		add("Place Orsen's signed receipt for the translation next.","ackNext","ackNext")
		if id=="skipReceipt" then return "The order quotes the receipt number and calls the translation 'acknowledged'. Someone had signed for it by then." end
		return "First  /  The exhibition copy went to print. The commander breaks the blockade. A grateful city receives bread.\n\nThe translator attached that caption to the new reading. The splitting order quotes an acknowledgement number."
	end
	if id=="ackNext" then
		add("Place the signed splitting order last.","orderLast")
		return "Second  /  'Received the corrected reading of RF-7. The city retained the ford.' Signed Leth Orsen, Deputy Curator.\n\nHer pencil has gone through the paper at the word 'retained'."
	end
	if id=="orderLast" or id=="allPlanned" or id=="clerical" then
		add("The first lesson was a deliberate lie.","allPlanned")
		add("Q6-M made the whole thing happen.","clerical")
		add("Record a later, deliberate change to the catalogue.","revisions","revisions")
		if id=="allPlanned" then return "The exhibition proof predates the receipt. We know when Orsen saw the correction. We have no record of what she knew when she sent the first version to print." end
		if id=="clerical" then return "Q6-M followed the description on the order. The droid sent the box on to Holl. Somebody had already given the clerk a new description and signed it." end
		return "Third  /  'Separate the lot. Plate to Returns. Tie to Military. Enter 44 as a modern teaching duplicate. Send to Conservation for disposal.' Signed Leth Orsen. The order cites her receipt for the translation.\n\nWhat can you put on the record?"
	end
end

local function review(id,f,add)
	if not f.revisions then return end
	if id=="revisions" or id=="interview" then
		add("Read the sequence in my report.","report")
		add("Check the two earlier revisions.","earlier")
		return "Nul, on the desk circuit  /  The curator wants an interview. I can put you down for the review office, room 17. I'll keep the sleeve here.\n\nCase under review. Two other files carry the same instruction."
	end
	if id=="report" then
		add("Check the two earlier revisions.","earlier")
		return "Exhibition approved and printed. Orsen signed for the corrected translation. She then split RF-7 and reclassified the original for disposal. Q6-M routed the supposed duplicate to the galley.\n\nThe initial error could have been honest. The later change was deliberate."
	end
	if id=="earlier" or id=="marked" then
		add("Read the shield amendment.","shield")
		add("Read the kiln amendment.","kilnBook")
		return "Earlier orders signed by Leth Orsen\n\nDamaged shield   /   "..(f.shieldNote and "Marked for review" or "Unmarked")..
			"\nKiln ledger   /   "..(f.kilnNote and "Marked for review" or "Unmarked").."\n\nA review mark preserves the question. It adds no finding to the Red Ford case."
	end
	if id=="shield" or id=="kilnBook" then
		local shield=id=="shield"
		local flag=shield and "shieldNote" or "kilnNote"
		if not f[flag] then add("Mark this amendment for review.","marked",flag) end
		add("Leave the entry as it is.","earlier")
		local entry=shield and "A shield with a cut through the owner's name. The rubbing went to another drawer. No record of who carried it." or
			"A kiln ledger. Three pages of deliveries. The sheet naming the recipients went to another drawer. Nothing locates a battle."
		return entry.."\n\n'Separate the lot. Enter as teaching duplicate.' Signed Leth Orsen."..(f[flag] and "\nMarked for review." or "")
	end
end

function V.site(k,f,add)
	if security(k) then
		if not f.caption or not f.custody then add("How do I get permission to read a file?","permit")
		elseif not f.docket then add("By Order of the Victor - check the returns sleeve.","checkSeal")
		elseif not f.lot then add("Read my docket.","docket") end
	elseif k=="archive" and f.docket then
		if not f.firstCard then add("Restore the old drawer order.","cord")
		elseif not f.lot then add("Continue threading the three cards.","knot")
		else add("Check the old excavation lot.","oldLot") end
	end
end

function V.page(k,id,f,add)
	if id=="securityMap" then return route end
	if security(k) then
		local body=authority(id,f,add)
		if body then return body end
	end
	if not f.caption then return end
	if id=="facts" then
		local receipt="Security holds original 44. The city fed four disarmed companies under guard."
		if f.revisions then add("What did Orsen change?","report") end
		if f.terms then return receipt.."\n\nRF-7 confirms the city's control of the ford. Four companies surrendered. The city held the standards pending exchange. The issue board records eight days of bread for ninety-six men." end
		if f.lot then return receipt.."\n\nRF-7 joins the plate, the standard tie and the bread stamp." end
		if f.docket then return receipt.."\n\nThe same item number appears on both records. Security authorised a reading of the old entry." end
		return receipt
	end
	if id=="doubts" and f.terms then
		return "The terms concern a single crossing. We do not know who won the war or what became of the commander."..
			(f.revisions and " The evidence dates the intervention. It cannot tell us why Orsen signed the order." or " We still need to establish when the Ministry received the correction.")
	end
	if not f.docket then return end
	if id=="docket" then return "Nul  /  One object, two descriptions. Reading docket B, drawer 44. Your signature opens the earlier entry. The seal on the sleeve stays intact.\n\nLeave the counter by the south passage. Turn east and keep going past the study hall turn for B." end
	if k=="archive" then
		local body=drawer(id,f,add)
		if body then return body end
	end
	if k=="archive" or security(k) then
		local body=papers(id,f,add)
		if body then return body end
	end
	return crossing(id,f,add) or review(id,f,add)
end

function V.links(k,id,f,add)
	if id=="caption" or id=="slip" and f.caption or id=="site" and (k=="east" or k=="far") then
		add("Where are Security and Archive B?","securityMap")
	end
	if not f.docket then return end
	if f.translated and (id=="slip" or id=="site" and (k=="archive" or k=="model" or k=="issue" or security(k))) then
		add("Read the terms alongside the issue board.","treaty")
	end
	if f.revisions then
		if id=="slip" or id=="site" and (security(k) or k=="archive") then
			if f.heard then add("Review the sequence and earlier orders.","report")
			else add("Nul's offer and the earlier revisions.","interview") end
		end
	elseif f.terms and (security(k) or k=="archive") and (id=="terms" or id=="site" or id=="slip") then
		if f.ackNext then add("Resume with Orsen's receipt.","ackNext")
		elseif f.printFirst then add("Resume after the printed proof.","printFirst")
		else add("Put the Ministry papers in order.","papersOrder") end
	end
end

return V
