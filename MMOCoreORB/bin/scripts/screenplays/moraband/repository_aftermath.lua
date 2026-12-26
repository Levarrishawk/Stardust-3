-- The signed order changes one character's records and return visits only.
local A={}
local record={
	seal="Returned under seal. RF-7/44 restored as the original municipal bread stamp. Finding attached to the restricted entry. Witness copy surrendered.",
	study="Original returned under seal. Extra impression, surrender extract and full plate lodged in the teaching files under your witness number.",
	destroy="Original destroyed as a teaching duplicate. The material is gone. The written finding, photographs and signed receipt survive."
}
local visits={
	seal="Ask Iri for the corrected accession. The old lesson is still playing.",
	study="Play the second lesson on the Red Ford model. Ask Nul about the audit.",
	destroy="Check drawer 44 in B. Tell Talla what came away first. Holl kept a copy."
}

function A.nextStep(f)
	local result=f.disposition
	if not result then return end
	return "Case closed. "..record[result].."\n\n"..visits[result].." Eleth is at the outpost. See Holl in the galley."
end

function A.greeting(k,f)
	local result=f.disposition
	if not result then return end
	if k=="archive" then
		if result=="destroy" then return "B  /  A box of surveyor's pegs now occupies the space marked 44. The old drawer cards are available on film. The recording ends when the clerk takes the empty sleeve away." end
		return "B  /  Accession RF-7/44. The sealed original is back in the restricted drawer. The reader carries the old catalogue cards and the signed finding."
	end
	if k=="nul" or k=="appeal" then
		if result=="study" then return "Nul  /  Somebody's asked for a specimen of your signature. They gave me the number of a set of teaching files. You can probably guess which set." end
		return "Nul  /  The receipt's in your file. My copy's in the safe. The guard can finally go to lunch."
	end
	if k=="orsen" or k=="office" then
		if result=="seal" then return "Orsen  /  The exhibition left on time. I put the corrected accession on the packing list, in case anybody asks." end
		if result=="study" then return "Orsen  /  One of the trainees came in here to ask why the cart goes the wrong way. She had the photograph with the thumb." end
		return "Orsen  /  The clerk asked me how much the fragments weighed. I'd forgotten the little square of felt. We had to weigh the empty sleeve again."
	end
	if k=="tray" or k=="copies" or k=="chute" then return "Both trays are empty. The chute is locked. Nul has countersigned the last line on the receipt." end
	if k=="iri" or k=="q6" or k=="box" then return "Receiving  /  Case "..f.heard.." closed. "..record[result] end
	if k=="holl" and result=="destroy" then return "Holl turns a teaching copy over in his palm. 'Kept one. You can still get a clean impression off it. I put a nick on the back so nobody mistakes it for the one we lost.'" end
	if k=="talla" and result=="destroy" and f.breakNote then return "Talla has turned the intake photograph over. Your account is on the back, in the space she used to leave for the next repair." end
end

function A.site(k,f,add)
	local result=f.disposition
	if not result then return end
	if k=="holl" then add("Tell Holl how the bread was issued.","supper") end
	if k=="iri" and result=="seal" then add("Show me the corrected accession.","accession") end
	if k=="model" and result=="study" then add("Play the second lesson backwards.","reverse") end
	if (k=="nul" or k=="appeal") and result=="study" then add("What did you tell the auditor?","auditRequest") end
	if k=="talla" and result=="destroy" then
		if f.breakNote then add("Read the back of the photograph.","back")
		else add("Talla wants to know what broke first.","fracture") end
	end
end

local function reverse(id,f,add)
	if id=="reverse" or id=="front" then
		add("Wind the commander's cart back over the ford.","front")
		add("Trace the last loaf back through the bars.","lastLoaf")
		if id=="front" then return "The cart rolls away empty. The little soldier still has his bread. The trainee points to the hand on the other side of the hatch." end
		return "Teaching file "..f.heard..". The wide photograph is clipped over the painted river.\n\nTrainee  /  The little fellow at the back's got a loaf. Can we run this backwards and see where he got it?"
	end
	if id=="lastLoaf" or id=="watchMeal" then
		add("Put it back on the guard's supper plate.","watchMeal")
		add("Follow the empty sling back to the city oven.","bakehouse")
		if id=="watchMeal" then return "There are already eight suppers on the side counter. The trainee lifts the loaf off the ninth plate and gives it back to you." end
		return "The bars lift a fraction. The bread goes back into a sling. In reverse, the soldier takes his hands away first. You can just see a watch badge on the other wrist."
	end
	if id=="bakehouse" then return "The sling empties onto the baker's table. The trainee slides the wide print down until the fourth stroke lines up with the hatch.\n\nTrainee  /  Can I leave it like that for the next class?" end
end

function A.page(k,id,f,add)
	local result=f.disposition
	if not result then return end
	if id=="signedOrder" then
		add("Read the signed receipt.","receipt44")
		local actor=(k=="iri" or k=="q6") and "On the viewer, Nul " or "Nul "
		if result=="destroy" then return actor.."opens the chute and tips the stamp into the press. The pale repair comes off in one piece. For a moment it holds the shape of the handle. Then the red clay breaks. Nul shows you the empty sleeve.\n\nWitness fee deposited. 500 credits." end
		if result=="study" then return actor.."reseals the original. The numbering wheel stamps "..f.heard.." on the extra impression, surrender extract and full photograph. The teaching tray slides shut.\n\nWitness fee deposited. 500 credits." end
		return actor.."attaches your finding to the corrected accession, seals the original and takes back the witness copy. Through the partition you hear Omor begin the old lesson again.\n\nWitness fee deposited. 500 credits."
	end
	if id=="receipt44" or id=="audit" then
		add("Read the entered finding.","entered")
		add("See what changed.","returns44")
		return "Receipt "..f.heard.."   /   Countersigned by Sergeant Nul\n"..record[result].."\nWitness fee paid. 500 credits."
	end
	if id=="returns44" then return A.nextStep(f) end
	if id=="facts" or id=="finding" then
		add("Read the entered finding.","entered")
		add("Read the Ministry sequence.","report")
		return "Filed correction  /  The guarded issue carries a bar below the reeds. Red Ford fed four surrendered companies. "..record[result]
	end
	if id=="doubts" then return "The terms stop at the ford. Orsen admitted ordering the downgrade. Her two earlier amendments still leave open who carried the shield and who received the kiln deliveries." end
	if k=="holl" then
		if id=="supper" then
			add("The same.","sameMeal")
			return "Holl  /  Ninety-six loaves. Eight for the watch. I could do that if I started early.\n\nWhat did they feed them the next day?"
		end
		if id=="sameMeal" then return "Holl  /  Poor devils." end
	end
	if k=="iri" and id=="accession" and result=="seal" then return "Iri  /  RF-7/44. Municipal bread stamp, repaired handle. I checked the drawer myself. Your finding is in there with it. The crate with the exhibition was already on the ship." end
	if result=="study" then
		if k=="model" then return reverse(id,f,add) end
		if (k=="nul" or k=="appeal") and id=="auditRequest" then return "Nul  /  I told them to put the request in writing. You signed the extra set as "..f.heard..". They'll find the number on all three pieces. It's a request for a signature. Nobody's issued a warrant." end
	end
	if result=="destroy" and k=="talla" then
		if id=="fracture" and not f.breakNote then
			add("The pale repair lifted free before the clay broke.","back","breakNote",nil,"patch")
			add("I couldn't be certain. Leave the order open.","back","breakNote",nil,"unclear")
			add("Let me think about it.","site")
			return "Talla  /  I've still got the intake picture. Which part broke first? If the old filler came clear in one piece I'd like the next conservator to know it."
		end
		if id=="back" and f.breakNote then
			return "On the back of the photograph, in Talla's hand  /  "..(f.breakNote=="patch" and
				"Witness saw the pale repair separate intact before the clay fractured. Keep the old adhesive samples." or "Witness uncertain of the order of separation. Leave the repair drawing as received.")
		end
	end
end

function A.links(k,id,f,add)
	if not f.disposition then return end
	if id=="site" or id=="slip" or id=="returns44" then add("Read the signed receipt for 44.","receipt44") end
end

return A
