-- The Long Way Round. The search party's red rope is separate from Bren's safety line.
local C={}
local station={radio=true,lysa=true,bren=true}
local posts={outward=true,sounding=true,highSplice=true,lowSplice=true,homeward=true}
local function offers(k) return station[k] or k=="rope" end
local risk="The right fork holds 36 level 70 tuk'ata. Four guard the first chamber. Bring a group prepared for bleeding and attacks that hit several people. Both arms lead back here. For Nara's rescue, follow the wire on the left."
local outward="Beyond the rope, take the shallower eastern arm. Outward mark (7) > search shelf (9 upper) > high splice (16 upper) > long bend through 17 and 18 > low splice > homeward mark (14). Follow the lower galleries back to the fork."
local reverse="Beyond the rope, take the deeper southern arm. Homeward mark (14) > low splice (16 lower) > long bend through 18 and 17 > high splice > search shelf (9 upper) > outward mark (7). The shallow arm returns to the fork."
local function ready(f) return f.hammer and f.splices and f.bearings end

local function folded(f)
	local lower=f.level and "The relay is 15 m below the search. Nara's shelf is another 16 m down." or "The search party stood 15 m above the relay."
	return "Taelan's folded map\nSearch shelf    /    hammer above the relay\n"..lower.."\nRed rope    /    two cut ends, 16 m apart vertically. Walk the long bend between them. Never drop."
end

local function progress(f)
	if f.hammerReturned then return "Hammer returned. Taelan has replaced the flat plan with a folded map. Your original five readings are on file." end
	if ready(f) then return "Five readings complete. Return by either arm to the fork, climb to the mouth and hand in the hammer at the field station, 449, -228." end
	local missing={}
	if not f.outBearing then table.insert(missing,"outward bearing (7)") end
	if not f.hammer then table.insert(missing,f.altitude and "pick up hammer (9 upper)" or "hammer and altitude (9 upper)") end
	if not f.redUpper then table.insert(missing,"upper splice (16)") end
	if not f.redLower then table.insert(missing,"lower splice (16)") end
	if not f.homeBearing then table.insert(missing,"homeward bearing (14)") end
	return "Still to record\n"..table.concat(missing,"\n").."\nEither direction works. Leave and resume at any mark."
end

-- Add choices after the local conversation so both expeditions can use the same gear.
function C.links(k,id,f,add)
	if id=="site" and not f.circuit and offers(k) then
		add("The Long Way Round - Taelan's search rope.","ropeOffer")
	elseif id=="site" and k=="taelan" and not f.circuit then
		add("What happened to your search rope?","ropeLead")
	elseif f.circuit and (id=="notes" or id=="site") then
		if id=="site" and f.hammerReturned and (k=="rope" or k=="taelan" or station[k]) then
			add("Unfold Taelan's corrected map.","foldedMap")
		elseif id=="site" and ready(f) and station[k] then
			add("The Long Way Round - return the hammer.","handoff")
		end
		if id=="notes" or posts[k] or offers(k) or k=="taelan" or not f.hammerReturned then
			add("The Long Way Round - route book.","routeBook")
		end
	end
end

local function book(k,f,add)
	add("Go by the upper gallery first.","upperArm")
	add("Go by the lower galleries first.","lowerArm")
	add("Read the survey coordinates and heights.","ropeGrid")
	if f.redUpper or f.redLower then add("Compare the splice rubbings.","rubbings") end
	if f.altitude then add("Look up the first search.","firstSearch") end
	if f.outBearing or f.homeBearing then add("Check the bearings.","waymarks") end
	if f.hammer and f.rescued then add("Play the double blow for Nara.","twoBlows") end
	if f.hammerReturned then add("Unfold Taelan's corrected map.","foldedMap")
	else
		if ready(f) and station[k] then add("Return the hammer to Taelan's crew.","handoff") end
		add("Mark the field station at the mouth.","circuitMarker")
	end
	return progress(f)
end

local function splice(high,f,add)
	local side=high and "upper" or "lower"
	if (high and f.redUpper) or (not high and f.redLower) then
		add("Compare the rubbings.","rubbings")
		return "The "..side.." splice is already in the book. Reach the other height by walking the bend through the two connecting passages."
	end
	if high then add("Rub the upper splice onto the route sheet.","upperRub","redUpper")
	else add("Rub the lower splice onto the route sheet.","lowerRub","redLower") end
	return "Taelan's red search rope. A copper thread passes twice round the core. The cut has gone through the middle of a splice. The height tag reads "..(high and "34" or "50").." metres below the survey datum."
end

local function inspect(k,f,add)
	if not f.circuit then return "Search-party equipment on the tuk'ata circuit. Ask for The Long Way Round at the entrance rope or the field station. Beware the pack on the way out." end
	if k=="highSplice" or k=="lowSplice" then return splice(k=="highSplice",f,add) end
	if k=="sounding" then
		if not f.altitude then
			add("Read the hammer's locked height dial.","dial","altitude")
			return "The hammer lies in its case behind the sounding mark. Its handle is split in two places. A little brass needle stopped at the height of the last blow."
		elseif not f.hammer then
			add("Recover the hammer for Taelan.","recoveredHammer","hammer")
			return "The last strike was fifteen metres above the relay. There are two blows on the recorder, so close together they sound like one."
		end
		if f.rescued then add("Play the two blows for Nara.","twoBlows") end
		return "The dial reading is in your route book. The search shelf has no path straight down. Take the gallery towards the splice or go back past the outward mark."
	end
	if k=="outward" then
		if f.outBearing then return "Outward mark recorded. The worn steps lead down to the first search. The opposite slope leads back to the fork." end
		add("Mark the descending steps toward the search.","outMarked","outBearing")
		add("Mark the climb to the fork.","backwards")
		return "Outward waymark. A row of square heel prints leads down the slope. A heavy tool dragged beside the right boot. Which way did the hammer travel on the way in?"
	end
	if f.homeBearing then return "Homeward mark recorded. Follow the empty-handed crew into the lower galleries for the long route back, or retrace your steps." end
	add("Point back to the cut rope.","wrongBend")
	add("Mark the prints leaving the splice for the galleries.","homeMarked","homeBearing")
	return "Homeward waymark. The outgoing prints leave the cut rope behind. No tool mark. A few loose copper threads trail into the lower galleries. Mark the route back to the entrance."
end

local function rubbings(f)
	if f.splices then return "The copper loops join exactly. One search rope, cut through the same splice. The top and bottom tags differ by 16 metres. Two passages connect them around the rock." end
	return (f.redUpper and "Upper end recorded. Take the long bend down through 17 and 18." or "Lower end recorded. Follow the bend up through 18 and 17.").." The other end shares this map position at a different height. Never jump."
end

function C.page(k,id,f,add)
	if id=="site" and posts[k] then return inspect(k,f,add) end
	if id=="ropeLead" then return "I drew a straight line between two cut ends. My crew spent an hour looking for a turn that wasn't there. Ask at the station or the coil in the fork. That passage is full of tuk'ata." end
	if id=="ropeOffer" and not f.circuit and offers(k) then
		add("Read the danger and both approaches.","ropeRisk")
		add("Replay the last recorded call.","log")
		return "Taelan Delar  /  Find the hammer, take rubbings of both ends of my red line and give me two bearings. I want the next crew to get home."..(f.contact and "" or "\nThe locator flickers. Only the last recording is available.")
	end
	if id=="ropeRisk" and not f.circuit and offers(k) then
		add("Accept the independent survey.","ropeStart","circuit")
		add("Trace the shallower arm.","upperArm")
		add("Trace the deeper arm.","lowerArm")
		return risk
	end
	if id=="upperArm" then return outward end
	if id=="lowerArm" then return reverse end
	if not f.circuit then return end
	if id=="ropeStart" or id=="routeBook" or id=="circuitMarker" then return book(k,f,add) end
	if id=="ropeGrid" then
		return "Map X, Y  /  depth below survey datum\nOutward mark     594, -303  /  25 m\nHammer case     630, -333  /  30 m\nRed rope ends     545, -335  /  34 and 50 m\nHomeward mark     547, -317  /  49 m\nWalk around the bend between the rope ends."
	end
	if id=="upperRub" or id=="lowerRub" or id=="rubbings" then return rubbings(f) end
	if id=="dial" then
		if k=="sounding" and not f.hammer then add("Take the hammer back to the station.","recoveredHammer","hammer") end
		return "Last strike at the locator mark, 15 metres above the middle relay. The two instruments share a map reference. The party was standing on a different floor."
	end
	if id=="recoveredHammer" or id=="firstSearch" then
		if f.hammer and f.rescued then add("Ask Nara about the double blow.","twoBlows") end
		return "First search  /  Hammer above the relay by 15 metres. The second blow came a fraction after the first. The locator light flashed between them."
	end
	if id=="twoBlows" and f.rescued and f.hammer then
		return "Nara  /  There. Hear that little second knock? I felt it through my teeth. Who was swinging it?\nTaelan  /  I was. I had my ear against the rock between blows. I thought I could hear you."
	end
	if id=="backwards" then return "That takes the party back to the entrance. Follow the scrape beside the heel marks down the slope." end
	if id=="wrongBend" then return "That line ends at the splice. Trace the copper threads away from the cut." end
	if id=="outMarked" or id=="homeMarked" or id=="waymarks" then
		return (f.outBearing and "Outward  /  Descend the worn steps to the search shelf." or "Outward  /  Missing.").."\n"..(f.homeBearing and "Homeward  /  Leave the splice for the lower galleries." or "Homeward  /  Missing.")
	end
	if id=="handoff" and station[k] and ready(f) and not f.hammerReturned then
		add("Hand in the hammer and five readings. Receive 250 credits.","ropeFiled","hammerReturned")
		return "Taelan has the two rubbings side by side. He folds the sheet until the copper loops meet. The old search line disappears into the crease."
	end
	if id=="ropeFiled" then
		add("Study the folded map.","foldedMap")
		if f.rescued then add("Play the double blow for Nara.","twoBlows") end
		return "Taelan  /  I was a whole floor out. Next time, we write down the height before anyone lifts a hammer.\nThe station deposited 250 credits. A copy of the map stays at the rope."
	end
	if f.hammerReturned and (id=="foldedMap" or id=="plan") then return folded(f) end
end

return C
