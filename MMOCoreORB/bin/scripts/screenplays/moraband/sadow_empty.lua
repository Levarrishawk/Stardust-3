-- An Empty Sky. Only the owner reads the field pages. There is no shared scene.
local Departure=require("screenplays.moraband.sadow_departure")
local E={}
local offers={vessa=true,desk=true,pip=true,table=true,pool=true}
local replies={
	skySaw={"I saw you.","I told the voice, 'I saw you.'"},
	skyRise={"Describe the rising light.","I described the light climbing from the foot of the lid."},
	skyAsk={"Who's there?","I asked who was there."}
}
local function finishedScene(f)
	return f.skyEnd or replies[f.skyLine]
end

function E.eligible(f)
	return f.showing=="audience" or f.showing=="operators"
end

local function nextStep(f)
	if not f.swap then return "C. At the far end of the walk between the dry pools, give Vessa the centre view." end
	if not f.cold then return "C. Extinguish both guides, check the three lamps and disconnect the supply." end
	if finishedScene(f) then return "C. Choose the stair or side passage to leave the walk." end
	return "C. Return to the lamp case at the end of the dry walk."
end
E.job={key="empty",title="An Empty Sky",next=nextStep}

function E.offer(k,f,add)
	if not E.eligible(f) then return end
	if not f.viewing then
		if offers[k] then add("An Empty Sky - a favour for Vessa.","skyOffer") end
	elseif not f.left then
		if k=="pool" then add("An Empty Sky - return to the tray.","skyWalk")
		else add("An Empty Sky - find the tray.","skyRoute") end
	elseif k=="pool" then add("Read the way out.","skyWalk")
	elseif k=="pip" or k=="table" then add("Ask Pip for a side-by-side comparison.","skyCopies") end
end

function E.greeting(k,f)
	if not f.left then return end
	if k=="vessa" then
		if f.skyEnd=="packed" then return "Thanks for staying to pack. I keep thinking of that last little gap between the lights." end
		return "I left the last case to you. Thanks for giving me the good seat."
	elseif k=="pip" then return "Final entry. Three cold lamps. Shall I put all three sheets together for the next visitor?"
	elseif k=="desk" then return "Pip: Shall I put the three sheets together for the next visitor?\nVessa thinks for a moment. 'Give them one. Wait until they ask for the other two.'" end
end

local function watch(f,add)
	local saved=Departure.savedTake(f)
	if not saved then return "Pip: I can't find both complete takes in the exhibit record. I'll leave the lamp case open." end
	if not f.exchanged then
		add("Take the fourth operator's place. Give Vessa the centre.","skyTrade",{exchanged="1"})
		return "Vessa: I can tell you exactly when each shutter lifts. There's one thing I can't tell you. What does it look like from the good seat?\n\nPip has set the field lens on the centre walk. Take the controls behind the model screen."
	end
	local done=f.lastTake or ""
	local lines={
		[""]="You can see three pulls and the toe of your boot. From the other side comes a scrape as Vessa settles herself.",
		C="The high line goes taut.\n\nVessa: That's low. I thought it would be right up by the guides.",
		CW="One pull slips out from under your fingers. The next takes its weight.\n\nFor once Vessa has nothing to say.",
		CWE="The last lamp catches. There's a little intake of breath from the walk. Your boot is resting against the fourth cord."
	}
	local labels={C="Give Pip Comet.",W="Call Wing.",E="Call Eye.",X="Pull the fourth cord."}
	local cue=saved:sub(#done+1,#done+1)
	if not lines[done] or not labels[cue] then
		add("Ask Pip to cue the saved take again.","skyTrade",{lastTake=""})
		return "The cue strip has slipped out of place. Pip can start Vessa's viewing again."
	end
	add(labels[cue],"skyCue"..cue,{lastTake=done..cue,swap=cue=="X" and "1" or nil})
	return lines[done].."\n\nPip's saved calls: Comet, Wing, Eye, common return."
end

local lamps={
	{"highCold","high","Comet"},
	{"midCold","middle","Wing"},
	{"lowCold","low","Eye"}
}
local function counted(f)
	return f.guideWest and f.guideEast and f.highCold and f.midCold and f.lowCold
end

local function pack(id,f,add)
	if not f.guideWest or not f.guideEast then
		if not f.guideWest then add("Extinguish the left guide.","skyWest",{guideWest="1"}) end
		if not f.guideEast then add("Extinguish the right guide.","skyEast",{guideEast="1"}) end
		if f.guideWest or f.guideEast then return "One point remains in the water. With the other gone, it seems much farther away." end
		add("Wait a little longer.","skyWait")
		if id=="skyWait" then return "You let the water settle.\n\nVessa: All right. You can take them down now." end
		return "The notch lifts. A moment later Vessa speaks.\n\n'Leave the two guides for a minute, would you?'\n\nFrom behind the screen you listen to the water lapping against the tray."
	end
	local packed={}
	for _,lamp in ipairs(lamps) do
		if f[lamp[1]] then packed[#packed+1]=lamp[3]
		else add("Check the "..lamp[2].." lamp and stow it.","skyPack"..lamp[3],{[lamp[1]]="1"}) end
	end
	if counted(f) then add("Disconnect the supply.","skyUnplug",{cold="1"}) end
	return "Both guides are out. Pip has cut power at the rack.\n\nCold lamps in the case: "..#packed.." of 3. "..
		table.concat(packed,", ").."\nLeave the supply lead until all three are accounted for."
end

local exits={
	stair="Go back between the pools. Climb to Pip at the orrery (B), then up the first stair to Vessa's desk (A) and the door out.",
	passage="Go to the broken tripod (D). Take the side opening to the jars (K), pass the barred bays (J) and climb to the urns (I). Follow the gallery to Pip, then climb to the foyer and the door out."
}
local function leave(id,f,add)
	if f.left then return "Pip's last entry reads 'Three cold lamps.'\n\n"..(exits[f.left] or exits.stair) end
	add("Go up the stair.","skyStair",{left="stair"})
	add("Leave by the side passage.","skyPassage",{left="passage"})
	if f.skyEnd=="packed" then
		return "Vessa takes the far end of the case.\n\n'From behind the screen I always wondered why they went so quiet. Now I know. I knew exactly when it was going to happen. I still looked up.'\n\nShe waits for you to choose the way back."
	end
	local reply=replies[f.skyLine]
	if reply and id==f.skyLine then
		add("Stop here.","skyWalk")
		local words=id=="skyRise" and "You describe the little light, how it lifted from the stone and came to rest between the two guides." or
			"You: "..reply[1]
		return words.."\n\nSomewhere behind the screen a little metal catch lifts.\n\nThe walk is clear."
	end
	return "The case is shut. The way back is clear."
end

local lines={
	skyGleam="The lamp case shuts. On the dry bed of the nearer pool, something shines in a crack between two flakes of mud.",
	skyMotion="It moves once. It moves again.",
	skyVoice="A voice behind the screen asks, very quietly, 'Did I do it right?'"
}
local following={skyGleam="skyMotion",skyMotion="skyVoice"}
local function private(id,f,add)
	local last=f.skyLine
	if id~=last and id~="skyAnswers" then
		if last=="skyVoice" then add("Resume at my answer.","skyAnswers")
		elseif following[last] then add("Resume from where I stopped.",following[last],"skyLine") end
		add("Leave quietly. End the scene.","skyStopped",{skyEnd="quiet"})
		return "The field channel is off. Your private viewing is paused. You can leave without seeing anything else."
	end
	if last=="skyVoice" then
		for _,key in ipairs({"skySaw","skyRise","skyAsk"}) do add(replies[key][1],key,"skyLine") end
		add("Leave in silence.","skySilent",{skyEnd="silent"})
	else add(last=="skyGleam" and "Watch the crack." or "Listen.",following[last],"skyLine") end
	add("Stop here. End the scene.","skyStopped",{skyEnd="quiet"})
	add("Pause and decide later.","skyPause")
	if id=="skyAnswers" then return "The question still hangs in the air. What do you do?" end
	return lines[last]
end

local function choice(id,add)
	if id=="skyConsent" then
		add("Stop here.","skyChoice")
		add("Yes. Stay alone for the private scene.","skyGleam","skyLine")
		return "Stay alone beside the dry pool?\n\nThis is one brief, potentially unsettling scene, visible only to you. Pause to resume later. Stop here ends the scene once it begins. You cannot replay it. Both paths earn the same 10,000 credits.\n\nVessa is still here if you change your mind."
	end
	add("Pack up with Vessa.","skyTogether",{skyEnd="packed"})
	add("Stay alone beside the dry pool.","skyConsent")
	return "The supply lead comes free. Pip signs off with three cold lamps.\n\nVessa: Shall we carry the case up together, or would you like a minute?\n\nStaying alone offers a brief, potentially unsettling private scene. You'll be asked to confirm."
end

-- Render a proposed line in temporary state. The caller persists it only if
-- Core3 accepts this page. No action can return to an earlier line.
function E.advance(k,from,to,f)
	if k~="pool" or not E.eligible(f) or not f.viewing or not f.cold or f.left or finishedScene(f) then return false end
	local last=f.skyLine
	if not last then return from=="skyConsent" and to=="skyGleam" end
	if last=="skyVoice" then return (from==last or from=="skyAnswers") and replies[to]~=nil end
	return (from==last or from=="skyWalk" or from=="skyPause") and following[last]==to
end

local function copies(id,add)
	local sheets={
		{"One","Comet","at the foot of the stone"},
		{"Two","Wing","halfway up"},
		{"Three","Eye","between the guides"}
	}
	for i,s in ipairs(sheets) do add("Compare the print with sheet "..s[1]..".","skySheet"..i) end
	add("Rehearse the lamps privately.","depDry")
	local sheet=sheets[tonumber(id:match("^skySheet([123])$"))]
	local right=sheet and ("Sheet "..sheet[1]..". Both guides and one point "..sheet[3].." ("..sheet[2]..").") or
		"Pip: Which original shall I put beside it?"
	return "Buyer's print. Two guides and three lights together.\n"..right..
		"\n\nTo lift the point, call Comet, Wing, Eye, then the common cord. To bring it down, start with Eye and reverse the lamps."
end

function E.page(k,id,f,add)
	if not E.eligible(f) then return end
	if id=="skyOffer" and offers[k] and not f.viewing then
		add("Stay for the last viewing.","skyAccepted",{viewing="1"})
		add("Another time.","skyDecline")
		return "Vessa: Before we put the lamps away, can I have the good place? Just once. I'll give you the fourth cord.\n\nAn Empty Sky is optional. The Ministry pays 10,000 credits for the watch. You can stay with Vessa to the end."
	end
	if id=="skyDecline" and not f.viewing then return "Vessa: I'll leave the rack up a little longer." end
	if not f.viewing then return end
	if f.left and id=="skyNote" then
		local reply=replies[f.skyLine]
		return reply and "Personal note. "..reply[2] or "Personal note. I left without speaking."
	end
	if f.left and (k=="table" or k=="pip") then return copies(id,add) end
	if k~="pool" then
		add("Directions from here.","route")
		return nextStep(f).."\n\nDescend past Pip at the orrery. Stay on the centre walk."
	end
	if not f.swap then return watch(f,add) end
	if not f.cold then return pack(id,f,add) end
	if finishedScene(f) then return leave(id,f,add) end
	if f.skyLine then return private(id,f,add) end
	return choice(id,add)
end

function E.apply(k,id,f,changes,save)
	if not E.eligible(f) or f.left then return false end
	if changes.viewing then
		if f.viewing or id~="skyOffer" or not offers[k] then return false end
	elseif k~="pool" or not f.viewing then return false
	elseif changes.left then
		if not f.cold or not finishedScene(f) or not exits[changes.left] then return false end
	elseif finishedScene(f) then return false
	elseif changes.skyEnd then
		if not f.cold then return false end
		if changes.skyEnd=="packed" then
			if f.skyLine then return false end
		elseif not f.skyLine or (changes.skyEnd=="silent" and f.skyLine~="skyVoice") then return false end
	elseif changes.cold then
		if not f.swap or not counted(f) then return false end
	elseif changes.lastTake then
		local saved=Departure.savedTake(f)
		local before=f.lastTake or ""
		if not saved or not f.exchanged or f.swap or #before>=#saved
			or changes.lastTake~=saved:sub(1,#before+1) or (changes.swap and changes.lastTake~=saved) then return false end
	end
	for key,value in pairs(changes) do save(key,value) end
	return true
end
return E
