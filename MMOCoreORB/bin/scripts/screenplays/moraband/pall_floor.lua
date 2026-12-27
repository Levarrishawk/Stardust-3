-- Pat's survey rig. The pickups are separate from the archaeological plates.
local F={}
local letters={"B","D","G"}
local frames={
	B="01   /   B   /   Broken approach\nThe lamp has warmed a circle in the dust. The grains lie level. A pale grub goes the long way round it.",
	D="02   /   D   /   Near abutment\nThe drum takes up the slack. The cable jumps against its guide. At that instant a ridged back lifts out of the dust and a tooth scrapes the cover.",
	G="03   /   G   /   Lowest shelf\nFresh furrows turn towards the line. In the corner of the split view the first animal is still biting the cover at D. Two animals. One signal."
}
local sockets={"F","R","B","D","G"}
local labels={F="Feed guide",R="Return guide",B="Pickup B",D="Pickup D",G="Pickup G"}
local function has(pair,k) return pair:find(k,1,true)~=nil end

-- Each local collar protects only its own pickup. D touches both loops.
local function check(pair,unplugged)
	if unplugged then return false,"Three black frames. The motor plug also feeds the cameras. Pat / I can achieve this result by staying in bed." end
	local feed,returning=not has(pair,"F"),not has(pair,"R")
	local noisy={}
	if feed and not has(pair,"B") then table.insert(noisy,"B") end
	if (feed or returning) and not has(pair,"D") then table.insert(noisy,"D") end
	if returning and not has(pair,"G") then table.insert(noisy,"G") end
	if #noisy==0 then return true,"B, D and G live. The drum winds. All three traces stay flat. On D a flake of dust slips from a tooth mark and lies still." end
	return false,"B, D and G live. A pulse still reaches "..table.concat(noisy,", ")..". The wire taps the edge of the cover on every turn."
end

function F.read(f)
	f.faultCall=f.faultCall=="1"
	for _,k in ipairs(letters) do
		local key="pickup"..k
		local v=f[key]
		f[key]=f.faultCall and (v=="field" or v=="survey") and v or false
	end
	f.feeds=f.pickupB and f.pickupD and f.pickupG and true or false
	f.lampOnly=f.feeds and f.lampOnly=="still"
	f.drumOnly=f.feeds and f.drumOnly=="both"
	f.pulse=f.lampOnly and f.drumOnly and f.pulse=="line"
	f.lampOn=f.rigLamp=="1"
	f.drumOn=f.rigDrum=="1"
	local pair=f.collars or ""
	if not f.pulse or not pair:match("^[FRBDG][FRBDG]?$") or pair:sub(1,1)==pair:sub(2,2) then pair="" end
	f.collars=pair
	f.disconnected=f.rigPlug~="in"
	f.proven=f.pulse and #pair==2 and f.rigPlug=="in" and check(pair,false) and f.cameraTest==pair.."/BDG"
	f.staleMount=f.mounted=="sent" and not f.proven
	f.mounted=f.proven and f.mounted=="sent"
end

function F.menu(f,add)
	add((f.mounted and "Review" or f.faultCall and "Resume" or "Pat's fault call").." - Something Beneath the Floor","cable")
end

function F.field(k,id,f,add)
	if not frames[k] or not f.faultCall or f.mounted then return end
	if id=="site" then
		if f["pickup"..k]=="field" then add("Read Pat's local pickup.","cLocal")
		else add("Photograph the scored cable cover for Pat.","cLocal","cFeed",k) end
	elseif id=="cLocal" and f["pickup"..k]=="field" then
		add("Stow the camera.","exit")
		return frames[k].."\n\nField pickup saved. Review the three stills at foyer A or through Omor. Stay off the underside of the bridge."
	end
end

function F.status(f)
	if f.proven then return "Pat / All three cameras are live. Send me the mounting sheet." end
	if f.pulse then return "Pat / Two collars, five sockets. Which pair will stop the tapping?" end
	if f.feeds then return "Pat / The three views are in. Try the controls on the bench." end
	return "Pat / I've stopped the descent. We need the cable views at B, D and G."
end

function F.pending(f)
	return f.faultCall and not f.mounted
end

local function bench(f)
	local line=f.drumOn and "The line shivers on both branches. All three needles jump." or "Neither branch moves. All three needles stay down."
	return "Bench copy   /   Lamp "..(f.lampOn and "lit" or "dark").."   /   Drum "..(f.drumOn and "turning" or "stopped")..
		"\n"..line.."\n\nLamp alone   "..(f.lampOnly and "still" or "untested").."\nDrum alone   "..(f.drumOnly and "pulse on both loops" or "untested")
end
local function wiring(f)
	local a,b=f.collars:sub(1,1),f.collars:sub(2,2)
	return "Feed runs to B and D. Return runs to D and G.\nA guide collar quiets its whole loop. A local collar quiets just that pickup.\n\nCollars   /   "..
		(labels[a] or "free").."   /   "..(labels[b] or "free").."\nPower   /   "..(f.disconnected and "unplugged" or "connected")
end

function F.page(id,f,add)
	if id=="cable" then
		if not f.faultCall then
			add("Take the fault call. Hold the bridge team.","cFeeds","cStart")
			add("Where are the cameras?","route")
			return "Something Beneath the Floor   /   10,000 credits\n\nPat / Three cables bitten through. One nest, according to the work order. They want to lower a man under the bridge. Before he fastens that belt, look at the interval between alarms.\n\nIndependent job. Use the survey here or at foyer A. All three cameras can be checked without entering the hall."
		elseif f.mounted then
			add("Wind last year's bare rig.","cOld")
			add("Try the repaired mounting.","cNew")
			return "Pat / The bridge team sent back the belt. I've put a chair in the space they cleared for it.\n\nThe instruction sheet is filed. The spare rig is yours to try."
		end
		if f.proven then add("Review the live check and send the repair.","cProof") end
		if f.pulse then add("Refit the two collars.","cFit")
		elseif f.feeds then add("Try the lamp and winding drum.","cBench") end
		add(f.feeds and "Review the stills." or "Compare the three pickups.","cFeeds")
		add("Directions and optional waypoint.","route")
		return "Pat / The bridge team is standing by.\n\n"..(f.proven and "Three good pictures. Send the mounting instructions." or f.pulse and wiring(f) or f.feeds and bench(f) or "Save the three cable views at this desk or use the cameras at B, D and G.")
	end
	if not f.faultCall then return end
	if f.mounted then
		if id=="cSent" then
			add("For the animals?","cFeet")
			return "The order to go under the bridge is cancelled. A hand writes TWO COLLARS on the work order and crosses out ONE NEST.\n\nPat / I have requested a softer pair of feet."
		elseif id=="cFeet" then
			add("Check on the repair.","cable")
			return "Pat / I have no jurisdiction over their feet.\n\nCT-212 has a model of the quiet winder for you at the outpost."
		elseif id=="cOld" or id=="cNew" then
			local old=id=="cOld"
			local _,result=check(old and "" or "FR",false)
			add(old and "Fit the repair." or "Remove the practice collars.",old and "cNew" or "cOld")
			add("Put the rig away.","cable")
			return "Spare rig   /   "..(old and "Last year's mounting" or "Two insulated guides").."\n\n"..result.."\n\nPractice only. Your instructions stay on file."
		end
		return
	end
	if id=="cFeeds" then
		if f.feeds and not f.pulse then add("Take the traces to Pat's bench.","cBench") end
		for _,k in ipairs(letters) do
			local src=f["pickup"..k]
			local label=src=="field" and "Field copy" or src=="survey" and "Survey copy" or "Save survey pickup"
			add(k.." - "..label,"cStill"..k,not src and "cFeed" or nil,k)
		end
		add("Trace the route to the pickups.","route")
		return "Return monitor   /   B, D, G\n\nPat has stopped the descent. The three clocks share a wire. Read each frame here or take a fresh camera reading in the hall. The old excavation photographs don't show the line."
	end
	local k=id:match("^cStill([BDG])$")
	if k and f["pickup"..k] then
		local more=k=="B" and "D" or k=="D" and "G"
		if more then add("Advance to "..more..".","cStill"..more,not f["pickup"..more] and "cFeed" or nil,more) end
		if f.feeds and not f.pulse then add("Go to Pat's bench.","cBench") end
		add("Back to the three pickups.","cFeeds")
		return frames[k].."\n\n"..(f["pickup"..k]=="field" and "Your field photograph." or "Survey return.")
	end
	if not f.feeds then return end
	if not f.pulse then
		if id=="cBench" then
			add(f.lampOn and "Switch the lamp off." or "Light the lamp.","cBench","cSwitch","lamp")
			add(f.drumOn and "Stop the drum." or "Start the drum.","cBench","cSwitch","drum")
			if f.lampOnly and f.drumOnly then add("What brought them to the covers?","cCause") end
			add("Ask Pat how to separate the two tests.","cHelp")
			add("Review the three stills.","cFeeds")
			return bench(f).."\n\nPat / They sent me a lamp and a drum. I should like to know which one I'm feeding them."
		elseif id=="cHelp" then
			add("Have Pat run the lamp alone.","cBench","cAlone","lamp")
			add("Have Pat run the drum alone.","cBench","cAlone","drum")
			return "Hold one switch down and leave the other off. Watch both branches. Then exchange switches."
		elseif id=="cCause" and f.lampOnly and f.drumOnly then
			add("The warmth of the lamps.","cHeat")
			add("One animal runs between all three stations.","cNest")
			add("A moving line gives several animals the same signal.","cFit","cTrace")
			return bench(f).."\n\nPat / One order says remove the nest. What would you put in its place?"
		elseif id=="cHeat" or id=="cNest" then
			add("Look at the evidence again.","cCause")
			return id=="cHeat" and "The lamp is still warm as the drum slows. The needles fall with the speed of the drum." or "At G the tracks turn towards the cable while the animal at D is still in view."
		end
		return
	end
	if id=="cFit" or id=="cTest" then
		local result=""
		if id=="cTest" then
			local ok,line=check(f.collars,f.disconnected)
			result="\n\n"..line
			if ok and f.proven then add("Review the instructions.","cProof") end
		end
		if #f.collars==2 then add("Run the live camera check.","cTest","cCheck") end
		for _,key in ipairs(sockets) do
			local used=has(f.collars,key)
			if used or #f.collars<2 then add((used and "Unclip - " or "Clip - ")..labels[key],"cFit","cClip",key) end
		end
		add(f.disconnected and "Reconnect the plug." or "Pull the plug.","cFit","cPlug")
		add("Ask Pat to hold one end.","cHint")
		return wiring(f)..result
	elseif id=="cHint" then
		add("Have Pat hold both guides while I fit the collars.","cFit","cGuide")
		add("Let me refit them myself.","cFit")
		return "Pat / Pinch the line at B. Can you still feel it at D? Now pinch it before the fork. Do the same on the way back. Keep the current on."
	elseif id=="cProof" and f.proven then
		add("Send the instructions. Receive 10,000 credits.","cSent","cSend")
		add("Change the mounting.","cFit")
		return "Feed and return guides insulated. Power connected. Three live pictures, no vibration.\n\nPat / If I send this sheet now, the man on the bridge can go to lunch."
	end
end

function F.apply(k,id,f,action,value,save,desk)
	if action=="cStart" then
		if not desk or id~="cable" or f.faultCall then return false end
		for _,key in ipairs({"pickupB","pickupD","pickupG","rigLamp","rigDrum","lampOnly","drumOnly","pulse","collars","cameraTest","mounted"}) do
			save(key,"")
		end
		save("rigPlug","in")
		save("faultCall","1")
		return true
	end
	if not f.faultCall or f.mounted then return false end
	if action=="cFeed" and frames[value] then
		local src=f["pickup"..value]
		if desk then
			if src or not (id=="cFeeds" or id=="cStillB" and value=="D" or id=="cStillD" and value=="G") then return false end
		elseif k~=value or id~="site" or src=="field" then return false end
		save("pickup"..value,desk and "survey" or "field")
		return true
	end
	if not desk or not f.feeds then return false end
	if not f.pulse then
		if action=="cTrace" then
			if id~="cCause" or not f.lampOnly or not f.drumOnly then return false end
			save("pulse","line")
			return true
		end
		if value~="lamp" and value~="drum" then return false end
		local light,turn=f.lampOn,f.drumOn
		if action=="cSwitch" and id=="cBench" then
			if value=="lamp" then light=not light else turn=not turn end
		elseif action=="cAlone" and id=="cHelp" then
			light,turn=value=="lamp",value=="drum"
		else return false end
		save("rigLamp",light and "1" or "0")
		save("rigDrum",turn and "1" or "0")
		if light and not turn then save("lampOnly","still") end
		if turn and not light then save("drumOnly","both") end
		return true
	end
	if action=="cSend" then
		if id~="cProof" or not f.proven then return false end
		save("mounted","sent")
		return true
	end
	local pair=f.collars
	if action=="cGuide" and id=="cHint" then
		save("cameraTest","")
		save("collars","FR")
		save("rigPlug","in")
		return true
	end
	if id~="cFit" and id~="cTest" then return false end
	if action=="cCheck" and #pair==2 then
		save("cameraTest",check(pair,f.disconnected) and f.rigPlug=="in" and pair.."/BDG" or "")
	elseif action=="cClip" and labels[value] then
		if has(pair,value) then pair=pair:gsub(value,"")
		elseif #pair<2 then pair=pair..value
		else return false end
		save("cameraTest","")
		save("collars",pair)
	elseif action=="cPlug" then
		save("cameraTest","")
		save("rigPlug",f.disconnected and "in" or "out")
	else return false end
	return true
end

return F
