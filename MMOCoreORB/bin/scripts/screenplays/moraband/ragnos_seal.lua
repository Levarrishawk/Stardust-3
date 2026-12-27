local S={key="seal",title="The Unbroken Seal",last="limit",paid="paidSeal",filed="sealFiled"}
local sequence={
	field="jointOrder",page="sealOrder",answer="321",
	pieces={"Split through the grain","Plaster coat","Lever nick"},
	prompt="I / Assemble the joint from oldest to newest. Plaster fills a lever cut. A single pale grain embedded in the coat is split, one half higher than the other.",
	errors={"The gouge was already there when wet plaster ran into it.","The pale grain had to be in place before it could split."},
	correct="The lever nick lay beneath the coat. The grain in that coat split later.",
	accept="Compare the three details.",after="sealLast",result="layered"
}
local limitations={
	rear="The rear of the joint was beyond the camera. Anything before the coat is also beyond this test.",
	before="The interval before the coat is undated. The camera also missed the rear joint."
}

function S.next(f)
	if not f.bridge then
		if f.jointView then return "Lift the top block on the copy from H. Choose a test that records movement." end
		return "From E take the right arch to H. Copy Bex's section drawing."
	end
	if not f.sample then
		if f.plasterView then return "Put the damage at I in order. Identify the last movement." end
		return "Go down the right stair from H to the plain ossuaries at I. Examine the joint."
	end
	if not f.corners then
		if f.sealView then return "Check both corners on the K photograph. Decide how much they prove." end
		return "Cross from I to the lower rings at J. At K examine the left side of the great lid."
	end
	return "Compare the repair stamp with the court edging. Answer Bex's requisition."
end

local function resume(f)
	if not f.bridge then return f.blockUp and "sealLift" or "sealSection" end
	if not f.sample then return f.layered and "sealLast" or "sealOrder" end
	if not f.corners then return "sealCorners" end
	return f.stamped and "sealLimit" or "sealStamp"
end

local function ready(f)
	return f.jointView and f.bridge and f.plasterView and f.sample and f.sealView
end

function S.page(id,f,add,order)
	if id=="seal" then
		if not f.bridge then
			if f.jointView then add("H - test the section drawing.",resume(f)) end
		elseif not f.sample then
			if f.plasterView then add("I - calibrate on the plain band.",resume(f)) end
		elseif not f.corners then
			if f.sealView then add("K - examine the sealed lid.",resume(f)) end
		else add("Answer the requisition.",resume(f)) end
		if f.bridge then add("Review the before and after views.","sealTest") end
		if f.sample then add("Review the displaced grain and reversed writing.","sealSample") end
		if f.corners then add("Review the two corners.","sealRead") end
		return "The Unbroken Seal / 150 credits\nBex / You want to open it to find out whether it's ever been opened. Give me half a moment to enjoy that. Let's try a drawing first.\n\n"..S.next(f)
	elseif id=="sealSection" and f.jointView and not f.bridge then
		if not f.carving then add("Trace the carved line.","sealSection","carving") end
		if not f.coating then add("Trace the plaster band.","sealSection","coating") end
		if f.carving and f.coating then add("Lift the upper block on the drawing.","sealLift","blockUp") end
		return "H / Bex puts a second drawing over the first. You can lift the top half without touching the stone.\n\n"..(f.carving and "The carved stroke ends just short of the joint." or "A deep line on the top block.").."\n"..(f.coating and "A hair-thin tongue of repair plaster runs across the gap onto the lower block." or "A thin band across the face.")
	elseif id=="sealLift" and f.blockUp and not f.bridge then
		add("Use the deep carved line.","sealCarving")
		add("Use the plaster bridge.","sealTest","bridge")
		return "Before / Cut above the seam. Plaster crosses it.\nAfter / The carved stroke travels with its block. The fine band tears in two.\n\nBex / Lower the top block again. Which detail still tells you I lifted it?"
	elseif id=="sealCarving" then
		add("Look at the lifted drawing again.","sealLift")
		return "The line sits exactly where it began. It never joined the two blocks. Look for something which had to come apart."
	elseif id=="sealTest" and f.bridge then
		if not f.sample and f.plasterView then add("Use the plain joint at I.",resume(f)) end
		return "H / Before the lift, one strip of plaster joins both blocks. Afterwards two broken ends face each other. The carved line stays whole in both views.\n\n"..S.next(f)
	elseif id=="sealOrder" and f.bridge and f.plasterView and not f.layered then
		return order(f,add,sequence)
	elseif id=="sealLast" and f.layered and not f.sample then
		add("The lever nick records the last movement.","sealNick")
		add("The grain broke across the joint.","sealSample","sample")
		return "From the plain ossuary / Lever nick, coat, split grain. Which detail shows that this joint moved after the repair?"
	elseif id=="sealNick" then
		add("Compare the evidence again.","sealLast")
		return "Plaster runs to the very bottom of the nick. Whatever made it came first. Try following the two halves of the grain."
	elseif id=="sealSample" and f.sample then
		if f.sealView and not f.corners then add("Open the great lid photograph.","sealCorners") end
		return "I / The grain broke when the joint shifted after the repair. Later saves the reversed writing impressed in the wet coat. The clipped corner and half a ruled line survive.\n\nTallis / Somebody pressed a used petition form against that patch. Why would anyone keep it?\n\n"..S.next(f)
	elseif id=="sealCorners" and ready(f) and not f.corners then
		if not f.nearCorner then add("Enlarge the near corner.","sealCorners","nearCorner") end
		if not f.farCorner then add("Enlarge the far corner.","sealCorners","farCorner") end
		if f.nearCorner and f.farCorner then
			add("It has never been opened.","sealNever")
			add("Obviously robbed. There's a tool cut.","sealRobbed")
			add("No movement detected here since this coat.","sealRead","corners")
		end
		return "K / The lid sits square. The camera cannot see the rear edge.\n\n"..(f.nearCorner and "Near / Fine plaster runs across the seam in one piece." or "Near / A pale line.").."\n"..(f.farCorner and "Far / Another whole bridge covers a long dressed edge. Parallel trimming strokes end beneath the coat." or "Far / A tool mark.")
	elseif id=="sealNever" or id=="sealRobbed" then
		add("Look at both corners again.","sealCorners")
		return id=="sealNever" and "Bex / How old is that plaster? Would it remember something that happened before it was mixed?" or
			"Bex / Straight, even strokes. Someone trimmed the edge before the repair. Where's the torn bed you'd expect under a lever?"
	elseif id=="sealRead" and f.corners then
		add("Compare the repair marks.",resume(f))
		return "Both visible bridges are whole. The dressing cuts predate them. We found no displacement at either corner since the coat was laid. The back is hidden."
	elseif id=="sealStamp" and f.corners and not f.stamped then
		add("The first court edging was already down.","sealReverse")
		add("The repair came before the surviving edging.","sealLimit","stamped")
		return "Bex brings up the rubbing from B. The lid coat and a sliver of plaster beneath the earliest surviving court edging carry the same repair stamp, down to a bent tooth. The edging overlaps the stamped face. Which went down first?"
	elseif id=="sealReverse" then
		add("Put the two views together again.","sealStamp")
		return "The metal covers the bottom of the impression. A stamp pressed after the edging went down would have struck the metal too."
	elseif id=="sealLimit" and f.stamped then
		add("Lead with the inaccessible rear.","sealReview","sealDraft","rear")
		add("Lead with the time before the repair.","sealReview","sealDraft","before")
		return "The two marks fit one repair campaign. A court could have sat here again and again with the lid in place. Bex declines the request to lift it.\n\nWhich limitation should the next surveyor read first? Both stay on the record."
	elseif id=="sealReview" and f.stamped and limitations[f.sealDraft] then
		add("File this report for 150 credits.",S.filed,S.last,f.sealDraft)
		add("Change the emphasis.","sealLimit")
		return "Requisition declined. No movement detected at the two accessible corners since the repair. Contents unknown.\n\n"..limitations[f.sealDraft].."\n\nConfirm the wording for Bex."
	end
end

function S.valid(id,f,key,v)
	if not f.jointView then return false end
	if key=="carving" or key=="coating" then return id=="sealSection" and not f[key] end
	if key=="blockUp" then return id=="sealSection" and f.carving and f.coating end
	if key=="bridge" then return id=="sealLift" and f.blockUp end
	if not f.bridge or not f.plasterView then return false end
	if key=="jointOrder" then return id=="sealOrder" and not f.layered end
	if key=="layered" then return id=="sealOrder" and f.jointOrder==sequence.answer end
	if key=="sample" then return id=="sealLast" and f.layered end
	if not ready(f) then return false end
	if key=="nearCorner" or key=="farCorner" then return id=="sealCorners" and not f[key] end
	if key=="corners" then return id=="sealCorners" and f.nearCorner and f.farCorner end
	if not f.corners then return false end
	if key=="stamped" then return id=="sealStamp" end
	if key=="sealDraft" then return id=="sealLimit" and f.stamped and limitations[v] end
	return key==S.last and id=="sealReview" and f.stamped and limitations[v] and f.sealDraft==v
end

function S.report(f)
	return "The Unbroken Seal / Filed\nBex declined to lift the lid. The two visible bridges show no movement since the repair. The court could have met with the lid in place.\n\n"..limitations[f.limit].."\n\nThe contents remain unknown. Later kept the reversed petition impression."
end

return S
