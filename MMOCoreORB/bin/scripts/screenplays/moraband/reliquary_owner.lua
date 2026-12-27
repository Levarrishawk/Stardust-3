-- The Rightful Owner. Both practice sheets survive a change of draft.
-- The last instruction is always issued in person at the desk in 02.
local Door=require("screenplays.moraband.reliquary_door")
local O={}
local dockets={
	bell="Replacement accepted, claim closed",
	open="Impression delivered, original lost, claim open"
}

function O.open(f,add)
	if f.returned then
		add(f.settlement and "Low Quay - calls and docket." or "The Rightful Owner - field desk.","oCase")
	end
end

function O.status(f)
	if f.settlement then
		return "Low Quay / "..dockets[f.settlement]..". Take Tavi's call at 01, at the desk in 02 or from the forecourt reader."
	end
	local desk="The Rightful Owner / At the field desk in 02 "
	if not f.clause and not f.mandate then return desk.."ask Sera about the issue clause and hear Tavi's instructions. Either can speak first." end
	if not f.clause then return desk.."ask Sera what the Ministry can offer." end
	if not f.mandate then return desk.."ask what the cooperative empowered Tavi to sign." end
	if not f.draft then return desk.."try a new fitting or prepare a certified copy of the loss. Both are drafts." end
	if f.tried then
		return desk.."read back the "..(f.draft=="bell" and "replacement" or "open claim").." terms with Tavi. You can change them or leave unsigned."
	end
	if f.draft=="bell" then return desk.."test the old profile, shorten the hanger and check the tongue before dating the new pattern." end
	return desk.."pair the cutting order with the foil. Enter exactly what went home in the return box."
end

local function heard(f) return f.clause and f.mandate end
local function signable(f,value)
	if not heard(f) or f.draft~=value or not f.tried then return false end
	if value=="bell" then return f.profile and f.shortHanger and f.swing and f.bellTrial end
	if value=="open" then return f.pairedCopy and f.lossTrial end
	return false
end

function O.valid(k,f,flag,value,page)
	if not f.returned or f.settlement or not Door.hall(k) then return false end
	if flag=="clause" then return page=="oSera" end
	if flag=="mandate" then return page=="oTavi" end
	if not heard(f) then return false end
	if flag=="fileFoil" then return page=="oDraught" end
	if flag=="draft" then
		if value~="bell" and value~="open" then return false end
		if page=="oOptions" then return true end
		return (page=="oSignBell" and f.draft=="bell" and value=="open")
			or (page=="oSignOpen" and f.draft=="open" and value=="bell")
	end
	if flag=="settlement" then
		return signable(f,value) and ((value=="bell" and page=="oSignBell") or (value=="open" and page=="oSignOpen"))
	end
	if f.draft=="bell" then
		if flag=="profile" then return page=="oBell" end
		if flag=="shortHanger" then return f.profile and page=="oBell" end
		if flag=="swing" then return f.shortHanger and page=="oBell" end
		if flag=="bellTrial" then return f.swing and page=="oBell" end
	elseif f.draft=="open" then
		if flag=="pairedCopy" then return page=="oOpen" end
		if flag=="lossTrial" then return f.pairedCopy and page=="oBox" end
	end
	return false
end

local function hearing(id,f,add)
	if id=="oCase" then
		add(f.clause and "Review the Ministry clause." or "Ask Sera what she can offer.","oSera")
		add(f.mandate and "Review the cooperative's instructions." or "Hear Tavi's mandate.","oTavi")
		if heard(f) then
			if f.draft then add("Resume my unsigned draft.",f.draft=="bell" and "oBell" or "oOpen") end
			add("Compare both arrangements.","oOptions")
			add("Return the impression.","oFoil")
		end
		return O.status(f)
	end
	if id=="oSera" then
		if f.clause then add("Read the issue clause.","oClause")
		else add("Check the issue clause.","oClause","clause") end
		return "Sera turns over the modern form. 'One small casting allowance. Enough to cast a harbour bell if the foundry uses the old bronze profile. The trouble is what I have to write across the bottom.'"
	end
	if id=="oTavi" then
		if f.mandate then add("Read the signed instructions.","oMandate")
		else add("Read the signed instructions.","oMandate","mandate") end
		return "Tavi unfolds a page with six greasy thumbprints. 'The cooperative keeps the landing. I can sign for the night crew. I can't sign for everyone who ever lived along that water.'"
	end
	if id=="oClause" or id=="oMandate" then
		if heard(f) then
			add("Try the two arrangements.","oOptions")
			add("Return the impression.","oFoil")
		elseif f.clause then add("What can Tavi sign?","oTavi")
		else add("What does the Ministry offer?","oSera") end
		if id=="oClause" then
			return "IN FULL SATISFACTION OF THE CLAIM.\nSera: 'She signs, I release the pattern. They get a bell and I close the file. If she wants a certified finding of loss instead, I keep the allowance and the petition stays open.'"
		end
		return "Tavi: 'I can accept a working bell if the foundry puts the real year on it. Or I can take a signed account of what was lost and keep asking. I haven't leave to call a new bell the old one.'"
	end
end

local function options(id,f,add)
	if id=="oOptions" then
		add(f.bellTrial and "Review the new fitting." or "Try a working replacement.","oBell","draft","bell")
		add(f.lossTrial and "Review the certified copy." or "Try leaving the claim open.","oOpen","draft","open")
		add("Return the impression.","oFoil")
		add("Leave unsigned.","oPause")
		return "Tavi lays her survey beside the cutting order. 'A working bell ends our claim. A certified loss keeps it alive, but we get no bell.' Try either sheet. Nothing goes to the Ministry until you confirm."
	end
	if id=="oFoil" then
		add("Hold the foil up in the draught.","oDraught")
		return "Tavi takes the impression between finger and thumb. 'Suppose I hang this up on the quay. Hold it there a moment. Just over the vent.' She waits."
	end
	if id=="oDraught" then
		if not f.fileFoil then add("Keep the impression on the claim sheet.","oKept","fileFoil") end
		add("Consider the other arrangements.","oOptions")
		return "A loose strip at the edge trembles. You can hear Sera put her cup down.\nTavi: 'Our first boat comes in before the fog lifts. How close would you have to get to hear that?'"
	end
	if id=="oKept" then
		add("Compare the two arrangements.","oOptions")
		return "Sera slips the foil under a paper clip. 'Evidence.' She leaves the settlement box empty."
	end
	if id=="oPause" then
		add("Return to the field desk.","oCase")
		return "Sera puts the unsigned papers under her cup. Tavi keeps both sets of instructions. You can leave and resume at the desk in 02."
	end
end

local function alternatives(add)
	add("Compare the arrangements.","oOptions")
	add("Leave unsigned.","oPause")
end
local function fitting(id,f,add)
	if id=="oBell" then
		local text
		if not f.profile then
			add("Lay the old profile between the knots.","oBell","profile")
			text="Tavi ties the cord across the drawing at the height of the new crossbeam. 'We raised the landing twice after the floods. This is all the room we have now.'"
		elseif not f.shortHanger then
			add("Keep the original hanger.","oStrike")
			add("Fit a shorter hanger.","oBell","shortHanger")
			text="The outside profile fits between the uprights. Above it, the old suspension ears run into the later crossbeam."
		elseif not f.swing then
			add("Pin the tongue beside the bell.","oSilent")
			add("Hang the tongue inside and swing it.","oBell","swing")
			text="The shorter hanger clears the beam. Tavi holds the pattern off the paper. 'Where do you want the iron?'"
		elseif not f.bellTrial then
			add("Copy the ancient date.","oOldDate")
			add("Stamp this year's date on the drawing.","oBell","bellTrial")
			text="The tongue reaches both sides. The rim clears the uprights. A rectangle on the drawing is labelled YEAR OF CASTING."
		else
			add("Read Tavi's replacement terms.","oTerms")
			text="Trial drawing / Short hanger. Tongue free to swing. This year's foundry stamp sits beside the forked wave. The release line is blank."
		end
		alternatives(add)
		return text
	end
	if id=="oStrike" or id=="oSilent" or id=="oOldDate" then
		add("Go back to the drawing.","oBell")
		if id=="oStrike" then return "The first swing drives the hanger into the beam. Tavi points to a fresh hole in the paper. 'That's where I stand.'" end
		if id=="oSilent" then return "Both tally marks show beautifully. Tavi tries to ring it. 'We've had one like that already.'" end
		return "Tavi takes the stamp out of your hand. 'They sent me to collect a bell. They didn't send me to make another false entry.'"
	end
end

local function loss(id,f,add)
	if id=="oOpen" then
		local text
		if not f.pairedCopy then
			add("Pair the foil with the cutting order.","oOpen","pairedCopy")
			text="Sera lays out two leaves marked 47. The cutting order carries the forked wave. A crease in the foil runs exactly where the messenger held it."
		elseif not f.lossTrial then
			add("Fill in the return box.","oBox")
			text="The order sent four parcels of bronze away before the messenger called. The foil matches his grip. Sera rules a new line beside RETURNED. 'Put down what he carried.'"
		else
			add("Read Tavi's open claim terms.","oTerms")
			text="Draft certificate / The man received a metal impression. The original bell had been cut up. The claim for its loss is outstanding. The certification line is blank."
		end
		alternatives(add)
		return text
	end
	if id=="oBox" and f.pairedCopy and not f.lossTrial then
		add("The Low Quay harbour bell.","oOriginal")
		add("Nothing was returned.","oNothing")
		add("One metal impression of the bell.","oOpen","lossTrial")
		return "The cutting order and the picture are side by side. What went back to Low Quay in the messenger's hand?"
	end
	if id=="oOriginal" or id=="oNothing" then
		add("Correct the return box.","oBox")
		if id=="oOriginal" then return "Sera covers the heading with her finger. 'That's what he asked for. What do you see under his thumb?'" end
		return "Tavi lifts a corner of the foil. 'This little thing kept us off the books for a very long time. I'd like it on the books now.'"
	end
end

local function terms(id,f,add)
	if not signable(f,f.draft) then return end
	local bell=f.draft=="bell"
	if id=="oTerms" then
		add(bell and "Recommend the replacement." or "Recommend keeping the claim open.",bell and "oSignBell" or "oSignOpen")
		alternatives(add)
		return bell and "Tavi: 'A new bell, stamped with its own year. We could call a crew out in fog again. If I accept it, we give up any further recovery. Even if somebody walks in tomorrow with the iron.'"
			or "Tavi: 'I take the first certified copy. We can challenge the old entry. The Ministry keeps the money and I'll have to put two people on the landing for hand signals. Every watch.'"
	end
	if id==(bell and "oSignBell" or "oSignOpen") then
		add("Leave unsigned.","oPause")
		if bell then
			add("Commission the new bell and close the claim.","oCommission","settlement","bell")
			add("Read the other arrangement.","oOpen","draft","open")
		else
			add("Certify the loss and forgo the new bell.","oCertified","settlement","open")
			add("Read the other arrangement.","oBell","draft","bell")
		end
		return bell and "Unsigned / Tavi will accept the dated replacement in full settlement. Sera will release the pattern to the foundry. Low Quay loses the right to further recovery on this claim.\nTavi: 'Shall I sign?'"
			or "Unsigned / Tavi will decline the casting allowance. Sera will certify the loss and leave the claim open. Low Quay can challenge the entry but gets no new bell.\nTavi: 'Shall I sign?'"
	end
end

local function later(k,id,f,add)
	local bell=f.settlement=="bell"
	local docket=dockets[f.settlement]
	local call=Door.hall(k) or k=="gate" or k=="p4" or k=="reliquary"
	if id=="oCase" then
		if call then add("Take Tavi's call from Low Quay.","oCall") end
		add("Ask Iri at Receiving for my docket.","oDocket")
		add("Ask Sera about the three letters.","oLetters")
		if Door.hall(k) then add("Use the demonstration press.","dPractice") end
		add("Read the ancient return.","dRecord")
		return O.status(f)
	end
	if (bell and id=="oCommission") or (not bell and id=="oCertified") then
		add("What about the other three letters?","oLetters")
		add("Check my docket with Iri.","oDocket")
		return (bell and "Tavi signs for the cooperative. Sera sends the dated pattern to the foundry and closes the claim. Tavi pockets the cord. 'I'll need this when we hang it.'"
			or "Tavi declines the casting. Sera certifies the false return, keeps the allowance and slides the first copy across to Tavi. 'For once, I'm taking home what it says on the paper.'")
			.."\nSera reopens three other files. Take Tavi's call in 01 on your way out."
	end
	if id=="oDocket" then
		add("Go back to Low Quay's file.","oCase")
		return "Iri Dast / Receiving. Low Quay, 47.\n"..docket..".\nField fee paid, 500 credits. "..(bell and "Modern casting ordered. Pattern sent with the new date." or "Certified copy issued to the cooperative. No casting ordered.")
	end
	if id=="oLetters" then
		add("Check my own docket.","oDocket")
		add("Go back to Low Quay's file.","oCase")
		return "Sera crosses out three words on each of last week's letters. 'Previously returned. Refused.' She puts all three addresses back on the waiting list. 'I can ask each of them what came home. It'll take a little longer.'"
	end
	if not call then return end
	if id=="oCall" then
		if bell then
			add("Start with the six boats.","oBoats")
			add("Start with the messenger's hand.","oMessenger")
			return "Low Quay / First practice call. One low note, then running feet on planks. The chain crew are out before the second stroke.\nTavi: 'Our youngest wants to know what happened to the old one. Where would you start?'"
		end
		add("Show Sera how to check the second slip.","oCheck")
		return "Tavi: 'First watch is mine. One hand up to stop, two out to lower the chain. You ought to see the gloves they've given me.'\nA second landing has sent its own slip. A harbour light, marked RETURNED."
	end
	if bell and (id=="oBoats" or id=="oMessenger") then
		add("Listen to the practice call again.","oCall")
		return id=="oBoats" and "Tavi: 'Six boats waiting for a chain to drop. I'll start there. He'll want to know who went out to meet them.' A small voice is already counting."
			or "Tavi: 'Hold up your thumb. About that wide.' The boy asks to see the folded corner. 'Good thing we kept the drawing.'"
	end
	if not bell and id=="oCheck" then
		add("Treat it like the Low Quay bell.","oAssume")
		add("Ask for the number, issue leaf and drawing.","oCompare")
		return "Sera: 'All I've got is a seal, a tick and the word RETURNED. What do we ask the landing for?'"
	end
	if not bell and id=="oAssume" then
		add("Ask for evidence first.","oCheck")
		return "Sera: 'They might have got their lamp. They might have got a picture. I'd rather ask before I write this one.'"
	end
	if not bell and id=="oCompare" then
		add("Hear Tavi's message again.","oCall")
		return "Sera puts a blank sheet under the slip. 'We'll match the number first. And if they have a picture, I want the hand left in.' The second landing gets a request for evidence."
	end
end

function O.page(k,id,f,add)
	if not f.returned then return end
	if f.settlement then return later(k,id,f,add) end
	if not Door.hall(k) then
		if id=="oCase" then return O.status(f) end
		return
	end
	local body=hearing(id,f,add)
	if body or not heard(f) then return body end
	body=options(id,f,add)
	if body then return body end
	if f.draft=="bell" then body=fitting(id,f,add)
	elseif f.draft=="open" then body=loss(id,f,add) end
	return body or terms(id,f,add)
end

return O
