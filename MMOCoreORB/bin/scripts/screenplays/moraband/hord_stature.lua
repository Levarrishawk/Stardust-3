-- The instruments can be used before the crew sends the contact sheet.
local T={}

function T.ready(f)
	return f.sheet and f.span and f.shell and f.sight and not f.fitted
end

function T.instrument(k)
	return k=="drums" or k=="arena" or k=="guard"
end

function T.options(k,f,add)
	if k=="drums" then add(f.span and "Review the field rule." or "Set a span at the drums.",f.span and "spanView" or "rule") end
	if k=="arena" then add("Look inside the damaged figure.","figure") end
	if k=="guard" then add(f.sight and "Review the broken sun." or "Sight the guard beside the stone.",f.sight and "wrist" or "rank") end
	if T.ready(f) and T.instrument(k) then add("A Man of His Stature - fit the stand-in.","fit") end
end

function T.page(k,id,f,add)
	if k=="drums" and not f.span then
		if id=="rule" then
			add("Measure across the whole drum.","rim")
			add("Turn the image sideways.","profile")
			return "The drum is wider than your outstretched arms. Two bright crescents inside its rim nearly disappear in a head-on view. The field rule stays the same size as you turn the image."
		elseif id=="rim" then
			add("Turn the image sideways.","profile")
			return "Twenty-four divisions across the rim. Try to put a hand on each end of that line and neither hand comes near a polished surface."
		elseif id=="profile" then
			add("Set the rule between the outside rims.","rim")
			add("Measure between the two thumb hollows.","spanView","span")
			return "Edge on, the crescents resolve into grips. Each has a hollow worn smooth by a thumb. The outer rim is rough enough to take the skin off your palms."
		end
	end
	if id=="spanView" and f.span then
		return "Six divisions between the thumb hollows. The bar drops into both at once."..(f.shell and " Lay it on the enlargement from F. It fits both hand stops there, too." or " The rule is saved at this scale.")
	end
	if k=="arena" then
		if id=="figure" then
			add("Enlarge the outer gauntlets.","gauntlet")
			add("Read the chip in the plinth.","chip")
			add("Enlarge the stops inside the split arm.","shellView",not f.shell and "shell" or nil)
			return "Full view. The stone fist is nearly as large as the warden's head. A break at the elbow exposes the back of the carving. The viewer can hold the full figure beside one enlargement."
		elseif id=="gauntlet" or id=="chip" then
			add("Keep the full view. Try another detail.","figure")
			return id=="gauntlet" and "The great hands are eighteen divisions apart. Scale a person to those fists and their shoulders disappear through the sides of the shell." or
				"The break goes through the toe as well as the base. A chip gives you the size of a missing piece of stone."
		elseif id=="shellView" and f.shell then
			add("Go back to the full figure.","figure")
			return "The two prints sit side by side. Eighteen divisions between the great hands. Six between the little stops on the inside. Both views are saved."..(f.span and " Your rule from the drums drops neatly between the stops." or "")
		end
	elseif k=="guard" and not f.sight then
		if id=="rank" then
			add("Make the helmets the same size.","crowns")
			add("Match the field rules at their feet.","scale")
			return "Brek's gate photograph shows a small warden. Look past the sight at the great guard nearest the head of the sealed stone. In both views the crew laid the same survey rule against the base."
		elseif id=="crowns" then
			add("Align the field rules instead.","scale")
			return "The helmets line up. One of the two identical rules now seems twice as long as the other. Something is wrong with the enlargement."
		elseif id=="scale" then
			add("Look under the great guard's raised wrist.","wrist","sight")
			return "The rules match. Even the spread of the hands grows as the figures approach the place of honour. A fleck catches the light on the inside of the nearest wrist."
		end
	end
	if id=="wrist" and f.sight then
		return "One ray stops short of the edge. A neat groove runs round the stump. The broken sun was cut that way on purpose. The close view includes the raised wrist and the head of the sealed stone."..(f.touch and " The same device marks the sleeve in the arena." or "")
	end
	if not T.instrument(k) or not T.ready(f) then return end
	if id=="fit" then
		add("Scale the stand-in to the helmet.","tooTall")
		add("Set the hands on the inner stops.","inside")
		return "Tirsa has set the three plates to one scale. Six divisions between the grips. Eighteen across the outer fists. The closer the stone guards stand to the sealed stone, the grander they grow.\n\nTirsa: I need somebody Brek can fence with. Where would you put the hands?"
	elseif id=="tooTall" then
		add("Move the hands to the inner stops.","inside")
		return "The helmet fits. The stand-in's hands pass well beyond the controls. Brek: I'm willing to meet this fellow if you can get him through the door."
	elseif id=="inside" then
		add("Switch off the outer silhouette.","silhouette")
		return "The hands settle on both stops. The model can bend its elbows. Most of its head has disappeared inside the breastplate."
	elseif id=="silhouette" or id=="height" then
		if id=="silhouette" then add("That proves Hord was my height.","height") end
		add("An ordinary reach fits. Keep that stance.","fitted","fitted")
		return id=="height" and "Tirsa: Point to Tulak Hord in one of these photographs and I'll put a height to him." or
			"The whole monument vanishes. A person stands with hands resting on two worn handles. There is room to move.\n\nTirsa: How much of that can I tell Brek?"
	end
end
return T
