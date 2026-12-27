local W={}
function W.next(f)
	if not f.waterline then return "C. Go straight down from B. Compare the dry pools at the far end of the centre walk." end
	if not f.axis then return "D. Check the guide axis at the broken fin, just beyond the pools." end
	if not f.audience then return "C. Line up the two guides from the three viewing positions." end
	return "C. Try the lamps over "..(f.firstTray and "the second" or "Vessa's first").." tray."
end

local function lines(id,f,add)
	add("Trace the left basin.","leftLine",{leftLine="1"})
	add("Trace the right basin.","rightLine",{rightLine="1"})
	if f.leftLine and f.rightLine then
		add("Set the tray at the continuous lines.","level",{waterline="1"})
		add("Set it at the lower deposits.","silt")
	end
	local view=id=="silt" and "Vessa: We'd have to tip one pool on its side to make that work." or
		"Vessa: The Ministry lent me two trays of water. I signed for the water separately."
	return view.."\n\n"..(f.leftLine and "Left. Pale line level with the corner socket. Low crust dips behind a fallen block." or "Left basin still to trace.")..
		"\n"..(f.rightLine and "Right. Same pale line at the socket. Low crust rises with the rubble." or "Right basin still to trace.")
end

local function seats(id,f,add)
	add("Stand on the outside edge.","edgeView",{edgeView="1"})
	add("Look from behind the rack.","handView",{handView="1"})
	add("Stand on the centre walk.","walkView",{walkView="1"})
	if f.edgeView and f.handView and f.walkView then
		add("Seat the audience on the centre walk.","seat",{audience="1"})
		add("Stand them along the outside edge.","edgeSeat")
		add("Put them beside the attendant.","handSeat")
	end
	local line=id=="edgeSeat" and "One guide sits on the rim from there." or id=="handSeat" and "The rack hides half the drawing." or
		"Pip lays the long stroke from D along the aisle. Match both fixed lights to the two white points."
	return line.."\n\n"..(f.edgeView and "Outside. Left on its point, right on the rim.\n" or "")..
		(f.handView and "Attendant. The frame cuts off the left guide.\n" or "")..
		(f.walkView and "Centre. Each point holds one steady light.\n" or "").."Vessa: Try all three. Where would you sell seats?"
end

local lamps={
	{"high","far below the guides"},
	{"middle","halfway up to the guides"},
	{"low","in the gap between the guides"}
}

local function tray(id,f,add)
	if f.rise then
		return "Both trays give the same rising point. High lamp, low image. Middle lamp, halfway up. Low lamp, between the guides.\n\nVessa: And we can do it without that crack in the first tray. I'd like to know what they told the people standing here."
	end
	local n=tonumber(f.lampStep) or 0
	local trayName=f.firstTray and "Second tray, unbroken." or "First tray, cracked at one end."
	local line=id=="seat" and "Vessa: If you want the star to go up, which way do I move the lamp?" or
		"Keep the two guides fixed. Raise the reflection in three steps."
	for i,lamp in ipairs(lamps) do
		local result="The "..lamp[1].." lamp puts the reflection "..lamp[2].."."
		if id=="try"..i then
			line=result.." "..(n==0 and "Start lower in the water." or i<=n and "That takes us back down or holds us still." or "A jump. We lost the middle light.")
		elseif id=="lamp"..i then line=result end
		if n<3 then
			if i==n+1 then
				add("Use the "..lamp[1].." lamp.","lamp"..i,{lampStep=tostring(i)})
			else add("Use the "..lamp[1].." lamp.","try"..i) end
		end
	end
	if n==3 then
		if f.firstTray then add("Record both trials for Vessa. 150 credits.","risen",{rise="1"})
		else add("Change trays and repeat without the crack.","secondTray",{firstTray="1",lampStep=""}) end
	elseif id=="lampHint" then
		line="Vessa: A high lamp hangs deep in the water. Bring the lamp down and its twin comes up. Try the "..lamps[n+1][1].." lamp now."
	else add("Show me one step.","lampHint") end
	if n>0 then add("Darken this tray and start it again.","retryTray",{lampStep=""}) end
	return trayName.." "..n.."/3. "..(n>0 and "Last good image "..lamps[n][2].."." or "Only the guides are lit.").."\n\n"..line
end

function W.page(k,id,f,add)
	if k~="pool" then return end
	if not f.waterline then return lines(id,f,add) end
	if not f.burial then return "The continuous lines agree at the corner sockets. The tray is level. Neither basin holds water. Pip will keep the drawing until you've reported to Bray." end
	if not f.axis then return W.next(f) end
	if not f.audience then return seats(id,f,add) end
	return tray(id,f,add)
end
return W
