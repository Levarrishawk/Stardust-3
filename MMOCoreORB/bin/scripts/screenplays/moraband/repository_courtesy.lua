-- Professional Courtesy. The published copies are public. Only a signed
-- display changes the two researchers' follow-up for this visitor.
local C={}
C.text={
	aven="Aven Pellis  /  The man died in the eleventh year. If Senna can spare the time to retract her paper before lunch, I've saved her a chair.",
	senna="Senna Rit  /  We dug the fellow up. The date was under his head. Have Aven withdraw that paper of his and I'll buy us all lunch.",
	tablets="Two translations, two envelopes addressed to the same editor. The spare chair has a coat on it. Somebody has put a sandwich in the pocket."
}

local function atTable(k)
	return k=="aven" or k=="senna" or k=="tablets"
end

local joint="Year 11. The office of governor died in law. The man who held it lived another nineteen years and was buried in Year 30."
local separate="Pellis  /  'In Year 11 the governor died.' Titles erased, staff dismissed, household struck from the rolls.\n\nRit  /  'In Year 30 we buried him.' The year of the man's death, recorded under his head. Each author disputes the other's use of 'governor'."

function C.site(k,f,add)
	if not atTable(k) then return end
	if not f.dispute then
		if k~="tablets" then add("Professional Courtesy - hear both complaints.","dispute") end
		add("Read the two published dates.","copies")
	elseif not f.dates then add("Compare the two published dates.","copies")
	elseif not f.exchanged then
		if k=="aven" and not f.avenRead then add("Aven, read Senna's translation aloud.","sennaText","avenRead") end
		if k=="senna" and not f.sennaRead then add("Senna, read Aven's translation aloud.","avenText","sennaRead") end
	elseif not f.panel then add("Lay out a proposed display.","layout")
	else add("Read the finished display.","signedPanel") end
end

function C.greeting(k,f)
	if not f.panel then return end
	if k=="aven" then return "Aven has taken Senna's seat. He is adding a footnote to her paper.\n\nAven  /  She left out the bit about the pillow. Best evidence in the whole trench. I put it back." end
	if k=="senna" then return "Senna has taken Aven's seat. His proofs lie open on her knee.\n\nSenna  /  His fourth footnote goes to a paper I withdrew six years ago. I've lent him a pencil. I'm keeping the eraser." end
	if k=="tablets" then return "They've traded seats. Aven is correcting Senna's footnotes and Senna is correcting his. Both envelopes are still here. Someone has eaten the sandwich." end
end

function C.page(k,id,f,add)
	if id=="dispute" and (k=="aven" or k=="senna") then
		add("I'll compare the tablets. Keep both papers for now.","mediate","dispute")
		add("I'll leave you to lunch.","site")
		return "Two papers give different years for the death of the same governor. Aven wants Senna's retracted. Senna wants Aven's. Both have offered you the same sandwich. The Ministry pays 10,000 credits for the review."
	end
	if id=="mediate" or id=="copies" then
		if f.dispute and not f.dates then add("Try switching the dates.","swap") end
		return "Aven's copy  /  In Year 11 the governor died. The seal was broken.\nSenna's copy  /  In Year 30 we buried him. His daughter folded a cloak beneath his head.\n\nSame valley. Same family seal. Both call him the last governor."
	end
	if id=="swap" then
		add("Keep both original dates. Exchange translations.","dates","dates")
		return "Put Year 30 on the office tablet and the new date runs across a clay seal impressed in Year 11. Put Year 11 on the burial tablet and the stone names a daughter who wasn't born yet. Each date belongs where it is."
	end
	if id=="dates" then return "Ask each researcher at the study table to read the other's words aloud. Neither has had a chance to do that. They keep interrupting." end
	if id=="sennaText" then return "Aven, reading Senna  /  'In Year 30 we buried him. My father died at dawn. I folded my cloak beneath his head.'\n\nAven  /  Her field copy keeps the line break. That last bit is in the daughter's hand. Mine leaves it out." end
	if id=="avenText" then return "Senna, reading Aven  /  'In Year 11 the governor died. Strike his titles. Dismiss his staff. Strike his household from the rolls. Deliver the order to him in person.'\n\nSenna  /  In person. Oh, I should like to have seen that." end
	if id=="papers" and f.dispute then
		if f.panel then add("Read my signed display.","signedPanel") return "Both papers remain in print. Visit the translation table east of the Red Ford board to see how the scholars are getting on." end
		if not f.dates then return "Compare the dates at the translation table east of the issue board. Try transposing them." end
		if f.avenRead then add("Read Aven's field quotation again.","sennaText") end
		if f.sennaRead then add("Read Senna's legal quotation again.","avenText") end
		if not f.avenRead then return "Bring Senna's copy to Aven Pellis at the study table. Ask him to read the burial entry aloud." end
		if not f.sennaRead then return "Ask Senna Rit at the study table to read Aven's order aloud." end
		if atTable(k) then add("Lay out the two versions.","layout") end
		return "A legal death in Year 11 and a burial in Year 30. Choose how to present the dates at the translation table."
	end
	if id=="signedPanel" and f.panel then return "The last governor   /   "..(f.panel=="joint" and joint or separate) end
	if not atTable(k) or not f.exchanged or f.panel then return end
	if id=="layout" then
		add("Preview one joint caption.","together")
		add("Preview the two disputed translations.","apart")
		return "In Year 11 the office died. Its last holder lived another nineteen years. Aven and Senna have left you room on the table for one large card or two small ones."
	end
	if id=="together" or id=="apart" then
		local one=id=="together"
		add(one and "Sign the joint caption." or "Sign the two separate cards.","signedPanel","panel",nil,one and "joint" or "separate")
		add("Change the layout.","layout")
		return "Unsigned proof\n\n"..(one and joint or separate)
	end
end

return C
