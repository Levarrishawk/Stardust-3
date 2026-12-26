-- The first statement is witnessed in room 17. Only the finding and the
-- disposition can be entered on the sealed circuit back at Receiving.
local H={}
local officeRoute="At Security, take the northeast passage behind Nul. At the bend turn east. Pass the first side door. At the far end go north, then east into the large office. Orsen's desk is to the north."
local statement="Orsen  /  I signed it. I needed the original classified as expendable. Conservation was supposed to destroy it before that box ever got to Holl. I thought the photograph would be enough."
local findings="Red Ford held the crossing. Four companies surrendered. The city fed the prisoners. After acknowledging the corrected translation, Orsen separated the lot and ordered the original reclassified for disposal."

local function office(k)
	return k=="orsen" or k=="office"
end
local function remote(k)
	return k=="iri" or k=="q6"
end
local function filing(k)
	return office(k) or remote(k) or k=="tray" or k=="copies" or k=="chute"
end

function H.valid(k,f,flag,value)
	if flag=="heard" then return office(k) and f.revisions and f.custody end
	if flag=="findingFiled" then return filing(k) and f.heard and not f.disposition end
	if flag=="disposition" then
		return filing(k) and f.heard and f.findingFiled and f.revisions and f.custody
			and (value=="seal" or value=="study" or value=="destroy")
	end
	if flag=="breakNote" then return k=="talla" and f.disposition=="destroy" and (value=="patch" or value=="unclear") end
	return true
end

function H.nextStep(f)
	if not f.revisions then return end
	if not f.heard then return "In the Emperor's Name. Attend Leth Orsen's hearing in the review office, room 17.\n\n"..officeRoute end
	return (f.findingFiled and "Finding entered. Review the three dispositions before signing." or "Orsen's testimony is on file. Enter a finding that accounts for both the crossing and the Ministry orders.")..
		" Use the desk in room 17 or ask Iri or Q6-M in Receiving to call up the sealed case."
end

function H.greeting(k,f)
	if k=="schedule" then return "Office register  /  Enquiries and appointments. The interview room opens off the passage. Leave a request here for a certified copy of an ordinary receipt." end
	if k=="chute" then return "Disposal chute  /  Two locks. The sergeant holds one key. A signed order is needed to release the other. Looking through the inspection window leaves both locks in place." end
	if k=="tray" or k=="copies" then
		if not f.heard then return "A pair of trays under glass. One is lined with felt. The other has a slot for a sheet of paper. A clerk asks you to leave them clear for the next hearing." end
		return k=="tray" and "Nul has placed sealed sleeve 44 on the felt. The old repair shows through the inspection flap." or
			"The witness tray holds an impression, the wide print and a folded extract. A numbering wheel stands at the edge."
	end
	if office(k) then
		if not f.revisions then return "Leth Orsen  /  We're packing a teaching exhibition. If you have an appointment, check the register by the entrance. For a new case, ask Iri Dast at Receiving." end
		if f.heard then return "Orsen  /  You've heard my statement. Sergeant Nul will keep the sleeve in the tray until you sign. I can wait." end
		return "Orsen stands up and offers you her chair. A second print of the photograph lies on the seat. The assistant's thumb is still in it.\n\nOrsen  /  I had another made. They asked me if I wanted it cropped."
	end
	if not f.heard then return end
	if k=="nul" or k=="appeal" then return "Nul  /  Sleeve 44 is in the review tray. You can sign in the office or call me from Receiving. I won't turn a key until you've made up your mind." end
	if k=="archive" then return "Drawer 44  /  The earlier description and the signed papers are available here. The original is under seal in the review tray." end
	if remote(k) then return "Receiving  /  Security circuit ready. Iri can bring up your hearing. Nul will show you the seal, handle the original and countersign at the other end." end
end

local function resume(f,add)
	if f.findingFiled then add("Review the three dispositions.","options")
	else add("Enter the finding.","ruling") end
end

function H.site(k,f,add)
	if k=="schedule" then add("Ask about an ordinary receipt.","ordinary") end
	if not f.revisions or f.disposition then return end
	if office(k) and not f.heard then add("In the Emperor's Name - take the chair.","chairOffer") end
	if filing(k) and f.heard then
		if remote(k) then add("Call up the sealed case from the review office.","circuit")
		else resume(f,add) end
	end
end

local function hearing(id,f,add)
	if id=="chairOffer" then
		add("Why ship the exhibition with the old caption?","contracts")
		add("I want your account of the change.","questions")
		return "Orsen  /  I said leave the thumb in. If we ever have to find the original negative, at least we'll know which one to ask for.\n\nNul puts the sealed sleeve in the review tray. Orsen turns the shipping manifest towards you."
	end
	if id=="contracts" then
		add("And if you change the caption?","captionCost")
		return "Orsen  /  I had a hundred and forty people paid to put that exhibition on a ship. If I stop it, every one of them goes home on Friday.\n\nFour sheets of names. Beside each one, the last day of the contract."
	end
	if id=="captionCost" then
		add("Ask about her part in the record.","questions")
		return "Orsen  /  Then someone will ask how many of the other captions I wrote.\n\nShe folds the last page over. Her own name is at the bottom."
	end
	if id=="questions" then
		add("What did the first translation say?","firstText")
		add("Did you choose the galley?","kitchenOrder")
		add("What about the shield and the kiln ledger?","twoOrders")
		add("Who signed the instruction to split the lot?","signature")
		add("What happens to the people on these sheets?","contracts")
		add("Help me get the wording right for the record.","requestStatement")
		add("You knew. You ordered the evidence destroyed.","challenge")
		return "Orsen  /  Sergeant, leave the seal where our witness can see it.\n\nYou can ask about the files in any order or go straight to her statement."
	end
	if id=="firstText" or id=="kitchenOrder" or id=="twoOrders" or id=="signature" then
		add("Ask another question.","questions")
		if id=="firstText" then return "Orsen  /  'Bread issued at the commander's crossing.' He was the only person in it with a name. We put him on the cart. By the time we had the terms, the cart had a little motor." end
		if id=="kitchenOrder" then return "Orsen  /  I sent the order to Conservation. Q6-M read 'teaching duplicate' and put the box in the galley run. I didn't know Holl had it until I got a bill for thirty-six lumps of clay." end
		if id=="twoOrders" then
			add("Inspect the earlier amendments.","earlier")
			return "Orsen  /  The shield had half a name. The ledger had a list of deliveries. I used the same instruction on both. If you'd like me to tell you who won another battle from that, I can't."
		end
		return "Orsen  /  Mine. The clerk tried to bring it back to me. She thought I'd written the same number twice. I initialled it in the margin and sent her away."
	end
	if id=="requestStatement" or id=="challenge" then
		add("Witness the statement and record the seal.","witnessed","heard")
		add("I have another question first.","questions")
		return (id=="challenge" and "She pushes the manifest aside." or "She waits until Nul has a fresh sheet.").."\n\n"..statement
	end
end

local function evidence(id,f,add)
	if id=="evidence" then
		add("44 - intake photograph, repair and galley receipt.","chain")
		add("Both impressions and the public lesson.","marks")
		add("Chart, ties, watch suppers and daily issue.","issueProof")
		add("Uncropped frame.","margin")
		add("Translation of the surrender terms.","treaty")
		add("Signed revisions and earlier amendments.","report")
		if f.heard then add("Orsen's recorded statement.","admission") end
		if f.findingFiled then add("Read the entered finding.","entered") end
		return "Witness file  /  Red Ford. These are photographs, extracts and your own observations. The clerk leaves the seal register open beside them."
	end
	if id=="chain" then return "One padded recess. Filler over an old break in the low handle. Holl's copies carried the shape of the repair. Only the master had the break beneath it. Both the movement record and the receipt for the original bear number 44." end
	if id=="marks" then return "Rocking the teaching copy smudged the bar away. A straight lift gave three reeds over a bar. Omor's model uses the smudged mark on the commander's cuff and every loaf. The city used the full mark for a guarded issue." end
	if id=="issueProof" then return "Hook, ladder, split ring, long tooth. Twenty-four men each. Eight guards ate at the side counter. Two slings of twelve went through the hatch per company. The weapons stayed outside. Eight daily leaves record the same issue." end
	if id=="admission" and f.heard then return statement end
	if id=="entered" and f.findingFiled then return findings end
end

local previews={
	sealDraft={"seal","Sign the sealed return.",
		"Restore 44 as the municipal bread stamp. Attach the finding and surrender your witness copy. The restricted record will be complete. The exhibition can ship with the old caption."},
	studyDraft={"study","Sign and retain the extra teaching file.",
		"Return the original. Route an extra impression, the surrender extract and the full print to the teaching files. This copy is unauthorised. The audit can identify you by witness number "},
	destroyDraft={"destroy","Sign and witness permanent destruction.",
		"Accept the downgrade and destroy original 44. The clay and its old repair will be lost permanently. The written finding, photographs and signed receipt survive."}
}

function H.isDraft(id)
	return previews[id]~=nil
end

local function file(k,id,f,add)
	if id=="witnessed" or id=="circuit" or id=="hold" then
		resume(f,add)
		if id=="hold" then return "Left under review. Nul locks the tray. No disposition signed. You can continue at Orsen's desk or through Iri or Q6-M in Receiving." end
		if id=="circuit" then return "Nul, over the circuit  /  I'll turn the sleeve for you. There's the number. Still sealed. Whatever you sign here, I'll carry out in front of the viewer." end
		return "Statement witnessed. Number "..f.heard..". Nul checks the seal on sleeve 44. The tray stays locked. You may now resume here or at Receiving."
	end
	if not f.findingFiled then
		if id=="ruling" or id=="conquest" or id=="lostLabel" then
			add("The city defeated the entire army and won the war.","conquest")
			add("A single lost label explains the discrepancy.","lostLabel")
			add("Local surrender, followed by deliberate suppression.","findingFiled","findingFiled")
			add("Leave the case under review.","hold")
			if id=="conquest" then return "The terms name four companies. Neither the surrendered standards nor the bread account can tell us what happened beyond the ford." end
			if id=="lostLabel" then return "A routing error explains why Holl received the box. It cannot explain why Orsen signed for the correction and then instructed the clerk to separate the lot." end
			return "Enter the finding that accounts for both the ancient record and the later Ministry orders. You will choose what happens to the stamp separately."
		end
		return
	end
	if id=="findingFiled" or id=="options" then
		add("Preview returning the original under seal.","sealDraft")
		add("Preview keeping an unauthorised study copy.","studyDraft")
		add("Preview witnessing destruction.","destroyDraft")
		add("Leave the case under review.","hold")
		return (id=="findingFiled" and "Finding entered. "..findings or "The signed finding will stay on the record. Nul is waiting for instructions.").."\n\nPreview any outcome. Only a signature releases the tray."
	end
	local choice=previews[id]
	if choice then
		add(choice[2],"signedOrder","disposition",nil,choice[1])
		add("Change my decision.","options")
		add("Leave the case under review.","hold")
		local actor=remote(k) and "Nul will act on the viewer." or "Nul will act here."
		local trace=choice[1]=="study" and f.heard.."." or ""
		return "Unsigned  /  "..choice[3]..trace.."\n\n"..actor.." The signature is final. Witness fee 500 credits."
	end
end

function H.page(k,id,f,add)
	if id=="officeMap" then return officeRoute end
	if id=="ordinary" and k=="schedule" then return "The clerk checks the register. For a copy of a receipt, take the number to Nul at Security. For an appointment about an object, bring the movement record as well." end
	if not f.revisions then return end
	local body=evidence(id,f,add)
	if body then return body end
	if f.disposition then return end
	if not f.heard then
		if office(k) then return hearing(id,f,add) end
		return
	end
	if id=="facts" or id=="audit" then
		add("Read the Ministry sequence.","report")
		return "Sealed sleeve 44 is in the review tray. Orsen has acknowledged her instruction to make the original expendable. "..(f.findingFiled and "The finding is on file." or "The finding is still open.").." Nul is awaiting a signed disposition."
	end
	if id=="doubts" then return "The hearing establishes why the original was downgraded. The damage to the other two records still cannot establish another battle or the outcome of the war." end
	if filing(k) then return file(k,id,f,add) end
end

local exhibits={evidence=true,chain=true,marks=true,issueProof=true,margin=true,treaty=true,report=true,
	earlier=true,marked=true,shield=true,kilnBook=true,admission=true,entered=true,facts=true,doubts=true}

function H.links(k,id,f,add)
	if not f.revisions then return end
	if not f.heard and (id=="revisions" or id=="interview" or id=="slip" or id=="site" and (k=="nul" or k=="appeal")) then
		add("Find Orsen's office from Security.","officeMap")
	end
	if id~="evidence" and (exhibits[id] or id=="slip" or filing(k) and (office(k) or f.heard)) then
		add("Review the Red Ford evidence.","evidence")
	end
	if exhibits[id] or id=="slip" then
		if office(k) and not f.heard then add("Return to the interview.","questions")
		elseif filing(k) and f.heard and not f.disposition then resume(f,add) end
	end
end

return H
