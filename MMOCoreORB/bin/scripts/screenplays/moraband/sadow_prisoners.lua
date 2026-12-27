local P={}
local captions={
	worked="Attendants worked behind locked bars.",
	could="Enclosures could be locked from outside."
}
function P.captionText(f)
	return captions[f.caption]
end
function P.next(f)
	if not f.hoods then return "I. Face into the tomb at B. Turn right to the four urn stands." end
	if not f.catch then return "J. Take the stair from the urns. Use the model in the aisle beside the barred bays." end
	if not f.returnCord then return "K. Go past the bars to the damaged altar among the great jars." end
	return "J. Take the fourth operator's place, answer Pip and give Vessa a caption."
end

local function hoods(id,f,add)
	if f.hoods then return "Three sooty hoods hold wicks. The clean one holds a cord guide. Pip: I have withdrawn the request for a week's supply of tuk'ata feed." end
	add("Fit the feeding spout.","feed",{feed="1"})
	add("Fit a wick holder.","wick",{wick="1"})
	if f.feed and f.wick then
		add("Try a cord guide on the fourth hood.","clean",{hoods="1"})
		add("Fit a fourth wick.","lastWick")
	end
	return "The first survey says 'animal pens'. Vessa: Find me a feeding trough.\n\nThe photographs show four ceramic hoods from below. Three have black throats. The fourth is clean, with a smooth groove."..
		(f.feed and "\nSpout. Too wide for any rim." or "")..(f.wick and "\nWick. Seats in the three blackened rims." or "")..
		(id=="lastWick" and "\nThe groove cuts straight through the seat." or "")
end

local function bars(id,f,add)
	if not f.inside then
		add("Try to leave from inside the bay.","shut",{inside="1"})
		return "Vessa's model puts you behind the bars. Polished finger marks run up the inside of the slot. The catch is on the aisle side."
	elseif not f.outside then
		add("Reach through the slot again.","short")
		add("Ask Pip to lift the catch from the aisle.","openBay",{outside="1"})
		return (id=="short" and "Your wrist hits the stop. " or "The door holds. ").."Your fingers can reach a worn pull through the slot. The catch lies a handspan beyond it."
	end
	add("Copy the marks and heights into the folio.","pulls",{catch="1"})
	return "Pip lifts the catch with one finger. The door swings open.\n\nAt the worn ends of the three pulls you make out a Comet on the high line, a Wing halfway up and an Eye on the low one."
end

local function cords(id,f,add)
	if f.returnCord then return "K. One notch holds one cord. The fourth pull empties the notch and closes all three shutters. Below a fresh tally the same three cuts begin again." end
	if not f.channels then
		add("Lay the three pulls along the worn channels.","channels",{channels="1"})
		return "Vessa has stretched cord across a cast from the altar. Three grooves run straight to a row of shutters. A fourth crosses all three."
	end
	add("Pull the line across all three channels.","returned",{returnCord="1"})
	add("Seat two pulls together.","jammed")
	return (id=="jammed" and "The second pull knocks the first one out. Its shutter drops." or
		"One shutter opens. A sliding catch has room for one cord in its notch.").."\n\nThe fourth line loops over the catch. Below the worn edge are three cuts, a tally and three more cuts."
end

-- Pip calls the spare lines out of performance order. A player can only see their heights.
local calls={{"Wing",2},{"Eye",3},{"Comet",1}}
local labels={"high","middle","low"}
local function operator(id,f,add)
	local n=tonumber(f.calls) or 0
	if n==3 then
		add("Open another shutter.","another")
		add("Lift the door catch.","latch")
		add("Pull the fourth cord across the three.","dark",{resetBay="1"})
	else
		for i,name in ipairs(labels) do
			if calls[n+1][2]==i then add("Pull the "..name.." line.","answered"..i,{calls=tostring(n+1)})
			else add("Pull the "..name.." line.","miss"..i) end
		end
		add("Pull the fourth cord now.","earlyDark")
	end
	if n>0 then add("Begin the calls again.","operator",{calls=""}) end
	if id~="sketch" then add("Read my sketch.","sketch") end
	local missed=tonumber(id:match("^miss(%d)$"))
	local note=id=="sketch" and "Your sketch. High Comet, middle Wing, low Eye." or
		id=="another" and "One shutter closes. A different one opens." or id=="latch" and "The catch opens the bay. A shutter is still up." or
		id=="earlyDark" and "All dark, too soon. Pip restores the last cue." or
		missed and ("Pip: That would be "..({"Comet","Wing","Eye"})[missed]..". Try again.") or
		"A strip of floor, three pulls and the back of a screen. The fourth cord runs across your feet."
	return note.."\n\nPip: "..(n==3 and "Darkness, please." or "Practice call "..(n+1)..". "..calls[n+1][1]..".").."\nYou hear a click with each change. You can't see a light from here."
end

local function caption(id,f,add)
	if f.caption then return "Vessa reads it back. '"..captions[f.caption].."'\n\nI'll keep that under the drawing. Whoever finished the show had the worst seat in the house." end
	if id=="worked" or id=="could" then
		add("Send this caption for 200 credits.","signed",{caption=id})
		add("Choose different wording.","wording")
		return captions[id].."\n\n"..(id=="worked" and "Vessa: That's a reading of the wear. We can't say who they were." or
			"Vessa: Anyone can check that with a hand on the latch.").."\n\nYour caption will stay with the drawing."
	end
	add(captions.worked,"worked")
	add(captions.could,"could")
	return "The cross cord clears the notch. All three shutters drop. The floor looks exactly as it did before.\n\nVessa: I know what the hardware can do. I don't know what happened to the hands on those cords. What shall I put under the drawing?"
end

function P.ready(f)
	return f.burial and f.hoods and f.catch and f.returnCord
end

function P.page(k,id,f,add)
	if k=="urns" then return hoods(id,f,add) end
	if k=="altar" then return cords(id,f,add) end
	if k~="bars" then return end
	if not f.catch then return bars(id,f,add) end
	if f.resetBay then return caption(id,f,add) end
	if id=="pulls" or not P.ready(f) then
		if P.ready(f) then add("Take the fourth operator's place.","operator") end
		return "J. The occupant can work a pull. Someone outside can lock the door. High Comet, middle Wing, low Eye.\n\n"..
			(f.indexed and "Pip: Those are my three windows in order." or "Pip has saved your sketch.")..
			(not P.ready(f) and (f.burial and " "..P.next(f) or " Finish the survey for Bray first.") or "")
	end
	return operator(id,f,add)
end
return P
