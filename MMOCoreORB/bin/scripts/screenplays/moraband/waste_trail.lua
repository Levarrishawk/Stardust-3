-- The walker and the crawler use the same survey. Only saved observations cross sessions.
local T={}
local sites={
	A="West relay   -1800, -672", B="Last report   -1940, -732", C="The fork   -2136, -748",
	D="Sight head   -2152, -788", E="Wind comb   -2224, -712", F="Shutter   -2284, -772", G="Shade   -2316, -780"
}
local tabs={"F","E","C"}
local setting={F="shield",E="lip",C="east"}
local voices={isha="Isha Tebb",pella="Pella Ro",harl="Harl Sern"}
local function choose(v,a,b)
	if v==a or v==b then return v end
end

function T.read(v)
	local f={revision=v.revision,guide=v.guide,searchJob=v.searchJob=="1"}
	for _,k in ipairs({"eye","wire","heel","near","far","sweep","under","over","seam","slab"}) do
		f[k]=v[k]=="1"
	end
	if not f.searchJob then return f end
	f.collars=f.eye and f.wire and v.collars=="1"
	f.branch=f.collars and f.heel and v.branch=="north"
	f.section=f.branch and f.near and f.far and f.sweep and v.section=="rims"
	f.spoor=f.branch and f.under and f.over and f.seam and v.spoor=="shelf"
	f.studies=f.section and f.spoor
	f.challenge=f.studies and choose(v.challenge,"one","two")
	f.answer=f.challenge and ((f.challenge=="one" and v.answer=="two") or (f.challenge=="two" and v.answer=="one"))
	for k in pairs(voices) do f[k]=f.answer and v[k]=="1" end
	f.contact=f.isha and f.pella and f.harl
	f.caller=f.contact and choose(v.caller,"isha","harl")
	local ready=f.caller
	for _,k in ipairs(tabs) do
		f[k]=ready and v[k]==setting[k]
		ready=f[k]
	end
	f.readback=f.C and v.readback==f.caller
	f.print=f.readback and v.print==f.caller
	f.hold=f.print and v.hold==f.caller
	return f
end

function T.nextSite(f)
	if f.hold then return end
	if not f.collars then return "A" end
	if not f.heel then return "B" end
	if not f.branch then return "C" end
	if not f.section then return "D" end
	if not f.spoor then return "E" end
	if not f.answer then return "F" end
	if not f.caller then return "G" end
	for _,k in ipairs(tabs) do if not f[k] then return k end end
	return "C"
end

local replies={
	isha="Isha lifts her boot instead of covering the heel. 'If you can see that wire, you're close enough to tell me which way to point the shutter. Saw fresh pads on my way back for the tabs. We stayed put.'",
	pella="Pella stares at the walking distance. 'I put that on the walking channel? New handset. Cross it out. We walked the shoulder. Keep the light. I'll need both hands for the sled.'",
	harl="Three slow taps. 'It's a spoon. If you want a fourth, bring soup.' The shade frame caught Harl on the shin. They've lashed it to their sample runners. He can sit up, just low enough to lose sight of the signs."
}
local clues={
	eye="A single eye returns the distance to the next reflector. Wheels can verify it without turning a wheel.",
	wire="Two raised collars, with a tread stamped in each. The heels face opposite ways. A surveyor walked this leg in both directions.",
	heel="Out of the wind three soles survive. A broad bar, a studded toe and a smooth sole with a wire crescent in its heel. The boot repair chit bears Isha Tebb's name.",
	near="The near pole stands at 92 metres. The bar on the casing checks true.",
	far="The other pole stands at 92 metres, 164 metres away. The little red sight is steady.",
	sweep="The line stays level. The ground falls away under it to 62 metres before climbing back. Wheels stops a test wheel in midair.",
	under="Under the wire crescent lie several tuk'ata pads. The edges are rounded. Isha's heel cut clean through them.",
	over="At the other end a sharp pad breaks the wire mark. One outer claw leaves a double nick. It comes back over the saddle again.",
	seam="The nicked tracks arrive dry and leave scales of wet red silt. They meet a damp seam under a slab. A squared channel branches across the natural fall to a second, lower pan.",
	slab="The stone was turned over to use the unworn face. Old repairs line up with the low outlet. Someone kept both pans working. Who came to drink?"
}
local mistakes={
	short="Follow that eye and Harl would roll straight off the lip. The two rings belong to the walking party.",
	rag="A torn eyelet and a single bar tread heading south and back. Someone set a sight there. Where did the other two go?",
	dust="Wind has rounded the pads. Loose grit fills every claw. You can't find Isha's heel down there.",
	cross="Wheels runs a wheel along the section. For thirty metres down there's nothing to put it on.",
	fault="The sight checks true on the calibration bar. Both ends can be right. What lies between?",
	bed="Only rounded pads at the dust bed. Look for the double nick leaving wet.",
	camp="No damp scales go on toward the fly. Follow them back to the source.",
	echo="That's the mirror. It gives you exactly what you sent. Look for a smaller, crooked light.",
	glint="Harl sees one bright eye. 'You reckon the sled can fly?' Shield the walking side.",
	high="Isha can see the arrow. Harl can give you a very good description of the underside of a rock.",
	wet="The runners would sink into the soft channel. Try the other side of the ribs.",
	loose="In this wind the cloth points straight south to D. Harl would miss B.",
	move="Isha cuts in. 'Look at the foot you just set. It's been back since we tested the signs.'",
	pole="The level poles are thirty metres above the bottom of the cut. The crew stay under cover."
}
local back={short="A",rag="C",dust="C",cross="D",fault="D",bed="E",camp="E",echo="F",glint="turnF",high="turnE",wet="turnE",loose="turnC",move="call",pole="call"}
local function reset()
	return {readback="",print=""}
end
local function align(k)
	local t=reset()
	t[k]=setting[k]
	return t
end
local function revise(k)
	local t=reset()
	t[k]=""
	if k=="F" then t.E="" end
	if k~="C" then t.C="" end
	return t
end

function T.page(site,id,f)
	local text,rows="",{}
	local function add(label,dest,t) table.insert(rows,{label,dest,t}) end
	local function look(k,label)
		add((f[k] and "Read again - " or "")..label,"look_"..k,{[k]="1"})
	end
	local function done(k) return f[k] and "  [recorded]" or "" end
	local function turn(k)
		add("Set the return tab at "..sites[k],"turn"..k)
	end
	local nextSite=T.nextSite(f)
	local caller=voices[f.caller]
	local view=id:match("^look_(%a+)$")
	local voice=id:match("^reply_(%a+)$")
	if id=="site" then
		if f.hold then return T.page(site,"closed",f) end
		if not f.searchJob then
			text="Orderly - Find me three people. I've got a perfectly good line between two of their poles. I'd like to know how much of it has ground underneath.\n\nPella Ro, Isha Tebb and Harl Sern are overdue west of the outpost. Rangers only. Dangerous wildlife beyond the gate. Walk the line or work the survey crawler from here."
			add("Listen to the repeating distress call.","tape")
			if site=="orderly" or site=="A" then
				add("Take the search. I'll walk the line.","A",{searchJob="1",guide="field"})
				add("Take the search. Connect me to Wheels.","A",{searchJob="1",guide="desk"})
				add("Take the search without a waypoint.","A",{searchJob="1",guide="off"})
			else
				text=text.."\n\nReport to the Expedition Orderly (-1686, -696) or WR-6 at the west relay (-1800, -672)."
			end
			if site=="B" or site=="D" or site=="E" then add("Save a field observation.",site) end
		else
			text="WR-6   /   Western survey line\n"..(f.contact and "All three located. Holding at Shade." or "Replies received"..(f.isha and "   Isha" or "")..(f.pella and "   Pella" or "")..(f.harl and "   Harl" or "")..(not (f.isha or f.pella or f.harl) and "   None yet" or "")).."\n"..(f.C and "Check the readback and call Shade." or "Next - "..sites[nextSite]).."\n\nA to B to C. Visit D from C only. Return to C and take the north shoulder through E and F to G. Never cross from D to G."
			if sites[site] then add("Here - "..sites[site],site) end
			if f.contact then add("Return route"..(caller and " - "..caller or " - choose a caller"),"route") end
			if not f.C and site~=nextSite then add("Wheels - "..sites[nextSite],nextSite) end
			if f.branch and not f.section and not f.spoor and site~="E" then add("Study the wind comb first.","E") end
			add("Open the seven station views.","map")
			add("Waypoint - "..(f.guide or "off"),"guide")
			add("Play the original message.","tape")
		end
	elseif id=="tape" then
		text="'One sixty-four. Level both ends.' A cough, a spoon against a tin, then a click. Wheels plays the second call. Even the cough is identical. The receiver counted two check-ins. The recorder counted one."
	elseif id=="copy" and f.hold then
		text=caller.." - Shade to Shutter. Northeast to the dry lip. East along the shoulder, southeast to the fork. East to Last report and back to the west relay. D is for signals only."
	elseif f.hold then
		if id~="closed" then return end
		text="Three located. Route marked. Hold at Shade.\n\nOrderly - Do I put three tins back on?\nHarl - Two. I'm bringing mine.\n\n"..caller.." has the return card. The crew have drinking water and shelter. Collect The Broken Sightline from CT-212 at -1715, -656."
		add("Read the return card.","copy")
	elseif id=="map" and f.searchJob then
		text="Select a linked view. Walk to the same station for a local inspection. Use the paired collars around the north shoulder."
		for _,k in ipairs({"A","B","C","D","E","F","G"}) do add(k.." - "..sites[k],k) end
	elseif id=="guide" and f.searchJob then
		text="Set one route marker. Keep to the shoulder when leaving the sight head. The desk at the outpost can reach every view."
		add("Mark my next field stop.","site",{guide="field"})
		add("Mark the Expedition Orderly.","site",{guide="desk"})
		add("Turn off the search marker.","site",{guide="off"})
	elseif view and clues[view] then
		text=clues[view]
		local where={eye="A",wire="A",heel="B",near="D",far="D",sweep="D"}
		local at=where[view] or "E"
		if view=="heel" and f.collars then add("Compare at the fork.","C") end
		add("Back to "..sites[at],at)
	elseif mistakes[id] and f.searchJob then
		text=mistakes[id]
		add("Look again.",back[id])
	elseif id=="A" and f.searchJob then
		text="Wheels - Which stake should the stretcher party follow? Run the sample line through both."
		look("eye","Test the single eye.")
		look("wire","Feel the two raised collars.")
		if f.eye and f.wire and not f.collars then
			add("Follow the bright sight.","short")
			add("Use the paired collars.","marked",{collars="1"})
		end
	elseif id=="marked" and f.collars then
		text="Wheels returns the two tread impressions. 'Request for a different measurement received.' The last clear report came from B."
	elseif id=="B" and (f.searchJob or site=="B") then
		text="A boot lace holds the way pole straight. The open ground has been swept clean."
		look("heel","Lift the flap on the sheltered side.")
	elseif id=="C" and f.searchJob then
		text="South, a red strip blows in the wind. Broad pads crowd the dust below. Northwest, a fine wire arc cuts the pads beside two collars. Two more sets of soles cross it farther up."
		if not f.heel then add("Find the soles at B.","B")
		elseif not f.collars then add("Check the marks at A.","A")
		elseif not f.branch then
			add("Follow the strip.","rag") add("Go by the broad tracks.","dust")
			add("Take all three soles northwest.","north",{branch="north"})
		else
			add("Check the southern sight.","D") add("Follow the shoulder.","E")
			if f.E and not f.C then turn("C") end
		end
	elseif id=="north" and f.branch then
		text="All three walked round the shoulder. Check the sight and study the drinking tracks in either order."
		add("Turn south to D.","D") add("Go northwest to E.","E")
	elseif id=="D" and (f.searchJob or site=="D") then
		text="A brass head with a single eye. Keep your feet by the pole. Wheels can take a section through the cut."
		look("near","Measure the near foot.") look("far","Measure the far foot.") look("sweep","Sweep below the line.")
		if f.branch and f.near and f.far and f.sweep and not f.section then
			add("Send it as a crossing.","cross") add("Report a broken sight.","fault")
			add("Keep the sight between rims. Strike the walking leg.","rims",{section="rims"})
		end
	elseif id=="rims" and f.section then
		text="Wheels - Shall I enter 164 under walking distance?\nRanger - Put it under flying.\n\nBack to C. Follow the paired marks northwest."
	elseif id=="E" and (f.searchJob or site=="E") then
		text="Shade the prints with a board. Work out what crossed last and where it stopped."
		look("under","Look under the heel.") look("over","Trace the double nick.") look("seam","Lift the stone cap.")
		look("slab","Study the repairs.")
		if f.branch and f.under and f.over and f.seam and not f.spoor then
			add("Old pads at the dust bed.","bed") add("Scrape near the shelter.","camp")
			add("The shallow shelf. It left wet after Isha passed.","shelf",{spoor="shelf"})
		end
		if f.F and not f.E then turn("E") end
	elseif id=="shelf" and f.spoor then
		text="An ancient catchment. One narrow branch feeds the shoulder, the other a lower pan. The returning tuk'ata came to drink. The tracks tell you nothing about the crew beyond here."
	elseif id=="F" and f.searchJob then
		text="A reflector is lashed to an empty kit stand. Two hand-cut stops. In Isha's tool roll, 'Ask me for the other one.'"
		if not f.studies then text=text.." Check the cut and the drinking place before calling."
		elseif f.answer then
			add("Turn the pickup toward Shade.","G")
			if f.caller and not f.F then turn("F") end
		elseif f.challenge then add("Check both flashes.","flashes")
		else
			add("Send one long opening. Ask for the opposite.","flashes",{challenge="one"})
			add("Send two short openings. Ask for the opposite.","flashes",{challenge="two"})
		end
	elseif id=="flashes" and f.challenge and not f.answer then
		local one=f.challenge=="one"
		local sent,reply=one and "one long" or "two short",one and "two short" or "one long"
		text="Sent "..sent..". Which light answers Isha's challenge?"
		add("Bright fixed mirror - "..sent,"echo")
		add("Crooked light under the fly - "..reply,"G",{answer=one and "two" or "one"})
	elseif id=="G" and f.searchJob then
		text="A broken frame under a sun fly. "..(f.answer and "One live light. Get a reply from each surveyor." or "No contact. Try the shutter at F.")
		if f.answer then
			add("Isha - cover your repaired heel."..done("isha"),"reply_isha",{isha="1"})
			add("Pella - read back the walking distance."..done("pella"),"reply_pella",{pella="1"})
			add("Harl - make a different sound."..done("harl"),"reply_harl",{harl="1"})
			if f.contact then add("Look back from the sled.","route") end
		end
	elseif voice and replies[voice] and f[voice] then
		text=replies[voice]
		if f.contact then add("Three located. Check the way home.","route") end
		add("Back to the crew.","G")
	elseif id=="route" and f.contact then
		text="Read the posts from runner height. "..(caller and caller.." calls the turns." or "Who calls the turns?").."\n\nChanging the caller or a tab requires a fresh readback."
		if f.caller~="isha" then add("Isha scouts ahead with the shutter.","route",{caller="isha",readback="",print=""}) end
		if f.caller~="harl" then add("Harl calls from the sled.","route",{caller="harl",readback="",print=""}) end
		if f.caller then
			if not f.C then turn(nextSite)
			elseif not f.readback then add("Relay the route through B to A.","check",{readback=f.caller})
			elseif not f.print then add("Review the last view from E.","check")
			else add("Call the party.","call") end
			for _,k in ipairs(tabs) do
				if f[k] then add("Reopen "..k.." and the following turns.","turn"..k,revise(k)) end
			end
		end
	elseif id=="turnF" and f.caller and not f.F then
		text="From the runners a bright eye points straight at D. The backs of the paired signs face the sled."
		add("Use the bright eye.","glint")
		add("Shield the eye below. Turn the collars northeast to E.","route",align("F"))
	elseif id=="turnE" and f.F and not f.E then
		text=(f.caller=="isha" and "Isha - I can see the arrow. Oh. Hang on. I'm standing up." or "Harl - I can give you a very good description of the underside of that rock.").."\nThe high clip vanishes behind the stone ribs."
		add("Raise it on the inner wall.","high") add("Pin it low in the channel.","wet")
		add("Low on the dry lip. East, then southeast to C.","route",align("E"))
	elseif id=="turnC" and f.E and not f.C then
		text="Loose cloth flaps south toward the sight head. B answers from the east with the double mark."
		add("Let the cloth lead.","loose") add("Tie it down. Face the broad arrow east to B.","route",align("C"))
	elseif id=="check" and f.readback then
		text=caller.." - Shade, Shutter, Wind comb, Fork, Last report, West relay. B repeats the collars. A answers.\n\nJust before the crossing, something moves at E."
		add("Inspect the foot of the tab I just set.","call",{print=f.caller})
	elseif id=="call" and f.print then
		text="A fresh double nick in damp silt on the new foot. It's been back since you marked the bend. "..caller.." is waiting for your call."
		add("Bring them through.","move") add("Send them toward the far pole.","pole")
		add("Keep them under cover. Review my transmission.","confirm")
	elseif id=="confirm" and f.print then
		text="To "..caller.." at Shade. Three located. Route marked via Shutter, Wind comb and Fork to Last report and West relay. Hold at Shade.\n\nThe search pays 25,000 credits. Extraction is separate."
		add("Transmit the hold.","closed",{hold=f.caller})
		add("Change the route or caller.","route")
	else return end
	if id~="site" then add(f.searchJob and "Search card" or "Back","site") end
	add("Close the channel.","exit")
	return text,rows
end

return T
