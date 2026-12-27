-- Each rubbing keeps one lid number. Zero means the rubbing is loose.
local D={}
local pieces={"Hooked tip","Fork","Square heel"}
local slots={"hook","fork","heel"}
local lids={"Reed","Cup","Moon","Eye","Gate"}
local fits={3,1,5}
local details={
	"One stem ends in two narrow points. The gap runs straight down the middle.",
	"A curve closes on itself. Look closely and you can see a handle on each side.",
	"The point turns back on itself. There is light between the tip and the straight edge.",
	"Two fine lines meet again at both ends. A little circle sits between them.",
	"Two corners at the base of a blade. The last cut runs straight across between them."
}

local function positions(f)
	local a,b,c=(f.layout or ""):match("^([0-5])([0-5])([0-5])$")
	if not a or (a~="0" and (a==b or a==c)) or (b~="0" and b==c) then return {0,0,0} end
	return {tonumber(a),tonumber(b),tonumber(c)}
end

local function move(at,i,lid)
	local nextAt={at[1],at[2],at[3]}
	for j,n in ipairs(at) do
		if lid~=0 and n==lid then nextAt[j]=at[i] end
	end
	nextAt[i]=lid
	return table.concat(nextAt)
end

local function board(id,f,add)
	local at=positions(f)
	if id=="board" then
		local text="Three lids on the long side, Reed, Cup and Moon. Two opposite, Eye and Gate. Each rubbing shows one blade in the same column. Fit its outline to a lid.\n"
		for i,label in ipairs(pieces) do
			local row=label.." - "..(lids[at[i]] or "loose")
			add(row,slots[i])
			text=text.."\n"..row
		end
		add("Read the five outlines.","outlines")
		for i,lid in ipairs(fits) do
			if at[i]~=lid then
				add("Check the matches.","mismatch")
				return text
			end
		end
		add("Check the matches.","matched","blades")
		return text
	elseif id=="outlines" then
		local text=""
		for i,label in ipairs(lids) do text=text..label..". "..details[i].."\n" end
		add("Return to the rubbings.","board")
		return text
	elseif id=="mismatch" then
		add("Read the outlines.","outlines")
		add("Move a rubbing.","board")
		for i,lid in ipairs(fits) do
			local n=at[i]
			if n==0 then return pieces[i].." is still loose. Your other placements are undisturbed." end
			if n~=lid then return pieces[i].." slips past the edge of "..lids[n]..". "..details[n].." Try a different outline. All placements are saved." end
		end
	end
	for i,key in ipairs(slots) do
		if id==key then
			for n,label in ipairs(lids) do
				if n~=at[i] then
					local action="Place on "..label
					for j,v in ipairs(at) do
						if v==n then action=(at[i]==0 and "Replace " or "Swap with ")..pieces[j].." on "..label end
					end
					add(action..".","board","layout",move(at,i,n))
				end
			end
			if at[i]~=0 then add("Lift this rubbing off the lid.","board","layout",move(at,i,0)) end
			add("Leave it as it is.","board")
			return pieces[i].." rests "..(at[i]==0 and "on the table" or "on "..lids[at[i]])..". A displaced rubbing moves to the place you left. If you started with a loose rubbing, the other comes loose."
		end
	end
end

function D.ready(f)
	return f.sheet and f.touch and f.blades and f.finish and f.sight and not f.explained
end

function D.options(k,f,add)
	if k=="arena" then add(f.touch and "Review the cut on the sleeve." or "Turn the damaged impression.",f.touch and "cutView" or "impression") end
	if k=="stone" then add(f.blades and "Review the three matches." or "Compare the three blade rubbings.",f.blades and "matched" or "board") end
	if k=="gold" then add("Trace the finish on the gilded row.",f.finish and "standard" or f.firstPanel and "lastPanel" or "panels") end
	if k=="urns" then
		add(f.scored and "The Fifth Beat - check the back foot." or "Look beyond the edge of the print.",f.fullFrame and "edge" or "margin")
	end
	if D.ready(f) then add("Three Defeats - explain the place of honour.",f.bladeScore and "crossing" or "score") end
end

function D.page(k,id,f,add)
	if k=="arena" and not f.touch then
		if id=="impression" then
			add("Put the long blade on top.","reverse")
			add("Turn until the short blade crosses over.","overlap")
			return "Brek's demonstration pair is still on the viewer. The short blade covers a nick in the long one where they cross. A torn impression lies face down. The sleeve at one end bears a little sun with a ray missing."
		elseif id=="reverse" then
			add("Turn the impression over.","overlap")
			return "The nick shows. The stroke appears to end on an intact sleeve. Turn the impression until the short blade hides the nick, as it does on the demonstration pair."
		elseif id=="overlap" or id=="wrongPoint" then
			if id=="overlap" then add("Give the point to the sun.","wrongPoint") end
			add("Give the point to the opposing blade.","cutView","touch")
			return id=="wrongPoint" and "Brek's recorded lesson: See the stitches across the sleeve? That's the end that got cut. Give the point to the blade that reached it." or
				"The nick vanishes. A shallow stroke runs from the challenger's edge to a cut through the sun's sleeve. The other sleeve is whole. Which column gets the touch?"
		end
	elseif k=="stone" and not f.blades then
		local text=board(id,f,add)
		if text then return text end
	elseif k=="gold" and not f.finish then
		if id=="panels" and not f.firstPanel then
			add("Begin with the pole below the starting notch.","lastPanel","firstPanel")
			add("Begin with the guard on one knee.","fallen")
			return "The four panels have been set out of order. A line of four strokes begins under a deep notch and ends at a bar. In one view the pole socket is under the notch. In another, a kneeling guard covers the second stroke."
		elseif id=="fallen" then
			add("Put the socket at the starting notch.","lastPanel","firstPanel")
			return "The guard is already down by the second stroke. There is an earlier position for the pole."
		elseif id=="lastPanel" and f.firstPanel then
			add("End where the blade rises in salute.","salute")
			add("End at the bar across the fourth stroke.","sequence")
			return "The first image is fixed. A blade goes up above the third stroke. On the remaining piece a socket is level with the bar. Set the last image."
		elseif id=="salute" then
			add("Fit the image with the bar instead.","sequence")
			return "There is still a stroke left over after the salute. Someone has kept moving."
		elseif id=="sequence" or id=="wrongTrack" then
			if id=="sequence" then
				add("Track the fallen guard.","wrongTrack")
				add("Track the victorious blade.","wrongTrack")
			end
			add("Track the socket of the standard.","standard","finish")
			return id=="wrongTrack" and "The guard stays down. The blade lifts and goes out of the frame. Look for the part that advances one stroke at a time." or
				"The last image locks into place. Three copies of the crossing appear side by side. The people change places. What can you follow from the notch to the bar in all three?"
		end
	elseif k=="urns" and id=="margin" and not f.fullFrame then
		add("Align the socket and pull the edge out.","edge","fullFrame")
		return "The proof in this case is wider than the neat print at H. Both show the same pole socket. Someone has folded the extra strip underneath."
	end

	if id=="edge" and f.fullFrame then
		local line="A heel in the margin. The socket is over the bar. A boot at the back is still outside it. The whole exposure goes into your field set."
		if f.scored and not f.gap then
			return line.."\n\nOrris: Put me on the back handle. Take this to the optical set at F and give me one more beat."
		end
		return line
	elseif id=="cutView" and f.touch then
		return "The challenger's blade took the point. The cut is in the sleeve marked with the broken sun."..(f.sight and " The missing ray ends in the same little groove you saw at J." or "")
	elseif id=="matched" and f.blades then
		return "The hook fits Moon, the fork Reed, the square heel Gate. Cup and Eye belong to other carvings. The three blades are different. Opposite every one of them is the same broken sun."..(f.touch and " Three touches against the sun." or " The arena impression can tell you which column won.")
	elseif id=="standard" and f.finish then
		return "Four strokes under each upright standard. Three different challengers. Three sockets over the same bar. The last picture stops exactly there."
	end

	if not D.ready(f) then return end
	if not f.bladeScore then
		if id=="score" or id=="gilding" or id=="guardWon" then
			add("Three challengers. Each took a touch.","crossing","bladeScore")
			if id=="score" then
				add("The guard won. Look where he's standing.","guardWon")
				add("Read the order off the gilded lids.","gilding")
			end
			if id=="gilding" then return "Brek: The blades were on the plain row. All that gold and you couldn't buy a point with it." end
			if id=="guardWon" then return "Brek: I'd have said that too. But it's his sleeve that's cut, and three different blades in the scoring column." end
			return "Brek sets the close view from J beside the three matches. 'Nearest the master's right hand. Look at that same little sun on the losing side, three times over. Before you tell me why he's down there, who won the bouts?'"
		end
	elseif id=="crossing" or id=="duelOnly" or id=="oneMan" then
		add("The guard got the standard through every time.","explained","explained","guard")
		add("The standard got through. Several guards may have worn the sun.","explained","explained","post")
		if id=="crossing" then
			add("The cutters must have put him in the wrong place.","duelOnly")
			add("One man. We could write his life now.","oneMan")
		end
		if id=="duelOnly" then return "Brek: Once, perhaps. Three wrong pictures, all ending at the same line? What did they care enough to count four times?" end
		if id=="oneMan" then return "Brek: I've had five assistants in this coat. If you find it in my grave, which one's life will you write?" end
		return "Brek: Three defeats. I would have put him by the door.\n\nBrek lays a finger over the winning blades. Three identical finishes remain. 'What did the guard bring home?'"
	end
end
return D
