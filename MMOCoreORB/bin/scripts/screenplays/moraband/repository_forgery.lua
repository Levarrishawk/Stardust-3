-- An Excellent Forgery is independent of exhibit 44.
local F={}

local function nextStep(f)
	if not f.job then return "Talk to Talla Dey in Conservation or inspect the funerary mask under her care." end
	if not f.mask then return "At the mask case, compare the seam and the scratch with the published plate." end
	if not f.cloth then return "Look in the textile drawer next to the mask. Match the stitched mark to a lead laundry tag." end
	if not f.credit then return "Agree a credit line with Talla. You can still change it before filing." end
	return "Refund approved. The cloth has a mount and the mask has a new occupation. Your fee was 250 credits."
end

function F.site(k,f,add)
	if k=="mask" or k=="talla" then
		if not f.job then add("An Excellent Forgery - hear the complaint.","complaint")
		elseif f.credit then add("How did the new display turn out?","display")
		elseif k=="mask" and not f.mask then add("Inspect the funerary mask.","face")
		elseif k=="talla" and f.cloth then add("Discuss the credit line.","creditLine") end
	end
	if k=="cloth" and f.mask and not f.cloth then add("Match the pad to a laundry tag.","tags") end
	if k=="mask" and not f.seam and not f.credit then add("Trace the casting seam.","seam","seam") end
end

function F.page(p,k,id,f,add)
	if id=="job" then
		if f.seam then add("Review the casting seam.","seam") end
		if f.mask then add("Read the finding on the mask.","verdict") end
		if f.cloth then add("Read the textile note.","weave") end
		if f.credit then add("Read the accession card.","display") end
		return nextStep(f)
	end
	if id=="complaint" then
		add("Take the comparison. What did he send?","acceptJob","job")
		add("Leave the complaint with Talla.","site")
		return "Talla  /  A collector wants a refund on a funerary mask. I'm for giving it to him. I need a second opinion and I need the packing back. He used a very good bit of cloth. The fee is 250 credits."
	end
	if id=="acceptJob" then
		if k=="mask" then add("Turn the mask over.","face") end
		return "Talla  /  Inspect the mask case. The sales sheet calls it a death cast. Look at the seam and the scratch inside the cheek. I've left a copy of the published plate beside it."
	end
	if id=="seam" or id=="face" then
		if not f.seam then add("Trace the casting seam.","seam","seam")
		elseif f.job and not f.mask and k=="mask" then
			add("Compare the scratch on the inside.","scratch")
			if CreatureObject(p):hasSkill("crafting_artisan_novice") then add("Artisan - inspect the mould joint.","joint") end
		end
		if id=="face" then return "A polished face, rather a good one. A thin ridge runs under the ear. Inside, a line of little cuts across the cheek." end
		return "The seam runs across the edge of a crack. Even the damage was cast into this face. A workshop could have made an old copy. You need a date."
	end
	if id=="joint" then
		add("Follow the little cuts.","scratch")
		return "The maker cast from a positive model. Someone went to the trouble of cutting every nick into it by hand."
	end
	if id=="scratch" or id=="ritual" then
		add("Identify a row of ritual cuts.","ritual")
		add("Lay Talla's transparent comparison sheet over it.","overlay")
		return id=="ritual" and "Every fifth cut is long. The row stops exactly where the illustration ends. Find something else on the page with the same spacing." or
			"Ten ticks, two longer than the rest. The seller says they count the dead. The plate shows the same marks at the foot of the illustration."
	end
	if id=="overlay" then
		add("The maker copied the illustrator's scale.","verdict","mask")
		add("Lift the sheet and look again.","scratch")
		return "Every tick lines up. Through the sheet you can read the little unit printed beside the last one. The drawing was published six years ago."
	end
	if id=="verdict" then
		return "Modern cast. Refund supported.\n\nTalla  /  Now the packing. See that fork of dark thread around a little square? Our textile drawer has three lead tags from the burial laundry."
	end
	if id=="tags" or id=="miss" then
		add("A square with a single cord.","miss")
		add("A fork of thread around an open square.","match")
		add("A fork inside a closed circle.","missCircle")
		return id=="miss" and "The first cord never divides. Check which side of the square the second thread passes." or
			"Both dark threads pass outside the little square before joining again. The tags record which workshop washed a bundle of burial cloths."
	end
	if id=="missCircle" then
		add("Check the tag outlines.","tags")
		return "The thread is enclosed by the circle. On the cloth the fork encloses the mark."
	end
	if id=="match" then
		add("Record the workshop. Leave its date open.","weave","cloth",nil,"open")
		add("Add a tentative date from the tag, with a question mark.","tentative","cloth",nil,"tentative")
		return "The same open square between the branches. The ledger names the burial laundry. Until today we had its weights, hooks and tags. This is the first piece of its washing. The tag has a date. The cloth has none."
	end
	if id=="weave" or id=="tentative" then
		return (f.cloth=="open" and "Burial laundry. Cloth undated." or "Burial laundry. Date of the lead tag? Attribution provisional.").."\nTalla  /  The collector would rather lose his name than his refund. Come and help me word the label."
	end
	if id=="creditLine" then
		add("Credit the collector by name.","donor")
		add("Honour his request for an anonymous lot.","anon")
		return "Talla  /  Deren Voss sent it in. He's entitled to the credit. He'd rather people didn't ask him about the mask. Both labels keep his receipt on file and both authorise his refund."
	end
	if id=="donor" or id=="anon" then
		add("File this credit line and collect 250 credits.","filed","credit",nil,id)
		add("Change the wording.","creditLine")
		add("Keep thinking.","site")
		return (id=="donor" and "Gift of Deren Voss." or "Anonymous gift.").."\nFragment of a burial cloth. Laundry mark in dark thread.\nThe credit is final once filed."
	end
	if id=="filed" then
		add("Look at the new mount.","display")
		return "Refund authorised. 250 credits deposited.\n\nTalla  /  I told him the best thing in his collection was the wrapping. He asked me to look at the box."
	end
	if id=="display" and f.credit then
		return (f.credit=="donor" and "Gift of Deren Voss." or "Anonymous gift.").." The little cloth has the finest mount in the room. "..(f.cloth=="tentative" and "Talla kept your question mark." or "The space for the date is blank.").."\nThe mask holds a spool of thread. On the back, the seller's mark. A wheel with one spoke missing."
	end
end

return F
