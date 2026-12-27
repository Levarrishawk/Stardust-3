-- The Third Step. Long work belongs at a desk. Hall posts offer just the local camera.
local D=require("screenplays.moraband.pall_studies")
local F=require("screenplays.moraband.pall_floor")
local C={}
local warning="Danger. Eleven aggressive level 230 K'lor'slugs in the hall can return behind you. The approach has wildlife too. Bring a prepared party or use Omor's full copy at -1740, -669."
local cover="Omor holds a magnifier over a piece of basalt. A run of water turns a mill. Three steps lead to a little house. The door would fit under your thumbnail."
local opening="Omor / I can get as far as the door. I've been trying to get it open for three nights."
local home="Omor, Dessa and Pat are at the Archaeological Outpost. The folding bench and survey return in foyer A have the same working copy."
local archive="Ministry survey, 14 BBY. Recorded before withdrawal. "
local clueB="On the underside, a round pivot hole. A worn fan sweeps from it to the edge. Half a swallow-tail patch ends in a rough break. The later paving bed filled the hole."
local clueC="Silt thickens towards two kiln pits across the approach. The foundation bedding cuts through the drain. A repair crosses the foundation and the broken channel alike."
local finding="A street of houses served by a drain stood here before this part of the tomb approach. We can date the work in the ground. We still need a source for the people."
C.images={
	B={"Broken approach","A pale slab hangs over the break. One edge has a dark seam. A few crumbs of paving bed still cling to it.",clueB},
	C={"Drain section","A narrow channel vanishes under the bedding. There are two depressions off the ceremonial line.",clueC},
	D={"Near abutment","A band of lettering runs the width of the stone. Get the whole face, including the chipped slab at the start of the span."},
	E={"Foreman's spur","A low line of signs runs behind the upright. Tilt the camera to include the ruled column alongside it."},
	F={"Far abutment","Four naked mounts. Take in the empty shoulders, the patched socket and the chipped paving edge."},
	G={"Lowest shelf","A clay impression sits under the shelf. The loose cable cover in the foreground has a scalloped edge."},
	H={"Four hoods","A small scene runs under the figures. A lump of bedding survives beside it. Keep both in frame."},
	I={"Displaced lid","Something in the debris has lettering on it. Include the grain, the broken rebate and the edge of the lid."},
	J={"Mason's recess","The camera looks over the shards. Lower it to the little doorway. Two broken uprights fill the foreground."}
}

function C.desk(k)
	return k=="omor" or k=="desk" or k=="relay" or k=="pat" or k=="dessa"
end

function C.hello(k,f)
	if k=="pat" then
		if f.mounted then return "P4-T / All three cameras running. I have now gone an entire shift without being eaten." end
		if F.pending(f) then return "Pat / The bridge team is waiting. I've kept your place on the spare rig." end
		if f.handover then return "Pat / One padded stop in service. One spare under the bench. Two people on the duty sheet." end
		if f.reuse then return "P4-T / I have an answer from the insurer. An empty mount is a fixture. We were covered all along." end
		if f.hereG then return "P4-T / I recognise those teeth. I should like to exclude one pair from the record." end
		return "P4-T, survey crawler. Pat will do. The Ministry lists my missing cable as expendable. I should like a second opinion."
	end
	if f.handover then return "Dessa / I'm on with Omor next. I've left the house on the table if you want to turn it over." end
	if f.display then
		return f.display=="mill" and "Dessa / I've left the mill house facing the visitors. Lift it and there's Kiln Row." or
			"Dessa / Kiln Row faces the visitors. You have to open the street to see the mill."
	end
	if f.title then return "Dessa / Omor has the measurements. I have a little copper hinge and two feet that will walk wherever you put them." end
	if f.bothStudies then return "Dessa / Ilin has a printer waiting. Between us, I'd like to see how that title sits on the stone before he sets it in type." end
	if f.street then return "Dessa / I've cut the street out of the base. Now I can put it back before I build the approach." end
	return "Dessa / The architect drew a lovely door. If I make it open, it sweeps everything off the kitchen table."
end

local function status(f)
	if f.street then return D.status(f) end
	if not f.caseTaken then return "Strangers in a Strange Land. Preview the case or take the job." end
	if f.flow then return "The drain runs. Tell Dessa which came first." end
	if f.sill and f.drain then return "Both copies are here. Fit the channel to the broken ends at the water tray." end
	if f.sill then return "Sill saved. Follow the silt in section C." end
	if f.drain then return "Drain saved. Turn over the slab at B." end
	return "Start with either the slab at B or the channel at C."
end

local function notebook(f)
	local a={"Field book  /  "..status(f)}
	for _,key in ipairs({"B","C"}) do
		local src=f["photo"..key]
		if src then
			local which=src=="field" and "Field" or "Survey"
			table.insert(a,which.." "..key.."  /  "..C.images[key][3])
		end
	end
	if f.flow then table.insert(a,"Section  /  The cross-street fall joins the spout to the kiln outlet.") end
	if f.street then table.insert(a,f.translation and "Ilin  /  Six households on Kiln Row were put out." or "Dessa  /  Street, approach, repair. Residents unidentified.") end
	return table.concat(a,"\n\n")
end

local function field(k,id,f,add)
	local localView=F.field(k,id,f,add)
	if localView then return localView end
	local plate=C.images[k]
	local label=k.."  /  "..plate[1]
	if id=="site" then
		if f["here"..k] then
			add("Check my field copy.","saved")
		elseif k=="B" then
			add("Turn over the paving cast. Save its underside.","saved","photo",k)
		elseif k=="C" then
			add("Follow the silt to its deep end. Save the section.","saved","photo",k)
		else
			add(k=="J" and "Save a low view looking out." or "Save this view for the desk.","saved","photo",k)
		end
		add("Leave the camera.","exit")
		return "Live station "..label.."\n\n"..plate[2].."\n\nSave the image and move on. Comparisons can wait until you reach A or Omor."
	elseif id=="saved" and f["here"..k] then
		add("Stow the camera.","exit")
		return label.." recorded in person.\n\n"..(plate[3] or plate[2]).."\n\nPat / Copy safe. Come back by the same stairs and span. The exit is through A."
	end
end

local function survey(id,f,add)
	local key=id:match("^wide([BC])$")
	if key and f.caseTaken then
		local saved=f["photo"..key]
		if saved then add("Review the saved detail.","detail"..key)
		elseif key=="B" then
			add("Follow the wheel marks on the upper face.","wear")
			add("Turn the cast over. Save the reverse.","detailB","photo","B")
		else
			add("Trace the topmost repair.","cap")
			add("Follow the silt under the bedding. Save the section.","detailC","photo","C")
		end
		add("Back to the survey plan.","survey")
		return (saved=="field" and "Your field image. " or archive)..key.."  /  "..C.images[key][1].."\n\n"..C.images[key][2]
	end
	key=id:match("^detail([BC])$")
	if key and f["photo"..key] then
		if f.caseTaken and not f.street then
			if f.sill and f.drain then add(f.flow and "Give Dessa my reading." or "Try the water tray.",f.flow and "report" or "tray")
			elseif f.sill then add("Open the survey of C.","wideC")
			else add("Open the survey of B.","wideB") end
		end
		return (f["photo"..key]=="field" and "Your field image. " or archive)..key.."  /  "..C.images[key][3].."\n\n"..(key=="B" and
			"Dessa / Something swung here often enough to wear the stone. How would you swing it once the pivot was packed with mortar?" or
			"Dessa / Run your finger along the bottom. It falls away from the spout. Feel where the builders cut it short?")
	end
	if id=="wear" then
		add("Lift the edge and turn it over.","wideB")
		return "Two straight ruts run towards the monument. These date the traffic on the paving. Try the face that the pavers hid."
	elseif id=="cap" then
		add("Look below the repair.","wideC")
		return "The pale cap seals both cuts. It's the youngest thing in the section. Pat has a lower exposure with a dark line of silt."
	end
end

local function water(id,f,add)
	if not f.sill or not f.drain then return end
	if id=="tray" or id=="axis" or id=="up" then
		if not f.flow then
			add("Fit it along the ceremonial axis.","axis")
			add("Fit it across the street towards the kilns.","running","flow","cross")
			add("Reverse it. Put the deep end at the spout.","up")
			add("Ask Dessa for a hand.","hint")
		else add("Run the fitted channel again.","running") end
		add("Read the two impressions.","book")
		local result="The tray has a spout on one side of the approach and an outlet beside the kilns on the other. The rubbing has a shallow end, a deep end and two ragged joins. Fit it and tip in a cup of water."
		if id=="axis" then result="Water stops in a dark pool at the first join. The rubbing follows the parade route beautifully. The outlet is a hand's breadth off to one side."
		elseif id=="up" then result="Water backs up at the spout and spills over your thumb. The two breaks meet, but the little channel climbs all the way to the kilns." end
		return "Dessa's water tray\n\n"..result
	elseif id=="hint" and not f.flow then
		add("Let Dessa hold the shallow end. Lower the deep end towards the kilns.","running","flow","cross")
		add("Try it myself.","tray")
		return "Dessa / I'll hold the spout. Find the other break across the approach. Which way did that silt travel?"
	elseif id=="running" and f.flow then
		if not f.street then add("Tell Dessa what the section dates.","report") end
		return "A bead runs across the ceremonial line. It hesitates where the mould broke, slips through the second join and drops into the kiln outlet.\n\nDessa / I had the whole thing facing the tomb. A drain has its own ideas about importance."
	elseif not f.flow or f.street then return
	elseif id=="report" then
		add("The street served the tomb builders.","late")
		add("A domestic street was here before this approach.","confirm")
		add("We have found the house of Ajunta Pall.","owner")
		add("Read my evidence again.","book")
		return "Dessa / We have a hinge, a torn patch and a piece of the water supply. What goes on the label?"
	elseif id=="late" or id=="owner" then
		add("Read the section again.","report")
		return id=="late" and "Dessa / Set the drain down after the foundations and it has to run through solid stone. Put the work that cuts the channel second." or
			"Omor / Point to the part of the hinge that tells you his name. I spent most of yesterday looking for it."
	elseif id=="confirm" then
		add("File that limited finding with Dessa. Receive 5,000 credits.","filed","street")
		add("Wait. Let me check the label.","report")
		return finding.."\n\nDessa / There's room on the label for a name. I'd rather leave the space."
	end
end

local function margins(id,f,add)
	if id=="plates" then
		local labels={}
		for _,key in ipairs({"B","C","D","E","F","G","H","I","J"}) do
			if f["here"..key] then
				table.insert(labels,key)
				add(key.." - "..C.images[key][1],"live"..key)
			end
		end
		if f.hereD and f.hereF then add("Lay D against F.","join") end
		return "Pat's register of visits  /  "..(#labels==0 and "No local photographs." or table.concat(labels,"  ")).."\n\nPhotographs made inside the tomb stay here, even if you used the earlier survey first."
	end
	local key=id:match("^live([B-J])$")
	if key and f["here"..key] then
		local line=C.images[key][3] or C.images[key][2]
		if D.studyFor(key,f) then add("See the study copy.","detail"..key) end
		if key=="G" then
			line=line.."\n\nPat / The old cover was smooth. Those scallops fit a mouth. The small square bite on the other end fits... my cutters. I withdraw one allegation."
		elseif key=="J" then
			line=line.."\n\nOmor / From down here the shards look like gateposts. May I use your angle for the last photograph?"
			add("Yes. Keep the view from the little door.","angle","framing","share")
			add("Let me keep this one.","angle","framing","keep")
		end
		add("Return to my field photographs.","plates")
		return "Your local photograph  /  "..key.."\n\n"..line
	elseif id=="angle" and f.hereJ then
		return f.framing=="share" and "Omor marks the low angle on the mount. 'About the height of somebody sitting down to work.'" or "Omor hands the photograph back, face down."
	elseif id=="join" and f.hereD and f.hereF then
		if f.overlap then return "Thirteen slabs. The chipped edge sits in both pictures. Dessa has shortened the bridge on her model." end
		add("Count both chipped slabs. Fourteen.","extra")
		add("Overlap the matching chips. Thirteen.","short","overlap")
		return "D shows seven paving stones, the last with a chip shaped like a tooth. F shows seven, the first with exactly the same chip. Dessa has fourteen slabs on her bridge."
	elseif id=="extra" then
		add("Try lining up the pictures.","join")
		return "The two tooth marks have the same tiny crack running through them. Check the overlap."
	elseif id=="short" and f.overlap then
		return "Dessa slides a slab out. 'I was wondering where that last two metres went.'"
	end
end

local function company(id,f,add)
	if id=="visitors" then
		if f.handover then
			add("Ask Dessa to turn the house over.","wTurn")
			add("Ask about the next watch.","wLater")
		end
		add("Try Dessa's scrap hinge.","hinge")
		add("Ask Pat what a missing Sith sword is worth.","sword")
		add("Call Ilin Dorr. Why say Korriban?","ilin")
		if f.recording then add("Ask Omor privately about the breath on the recording.","breath") end
		if f.graduate then add("Ask Omor if he kept his first drawing of the Academy.","academy") end
		return "Dessa makes copies people can read with their fingertips. P4-T keeps the cameras running. Ilin Dorr is on the Repository translation channel. Omor has put a scrap hinge well away from the survey casts."
	elseif id=="hinge" then
		add("Swing it into the room.","table")
		add("Swing it out over the step.","outside")
		return "Dessa / This is a bit of packing wood. The pencil square is my kitchen table. The two pins give you a choice of swing."
	elseif id=="table" or id=="outside" then
		add("Try the other pin.","hinge")
		return id=="table" and "The table goes over. Pat / Four fewer place settings to carry." or "It clears the table and strikes Pat neatly on the chassis. Pat / I shall dine elsewhere."
	elseif id=="sword" then
		return "Pat / A sword with a history can be insured. A hole with a history is part of the building. I have just spent an hour on the wrong form."
	elseif id=="ilin" then
		add("What's the hardest word to translate?","bowl")
		return "Ilin Dorr / When I read their words I use the name they used for their world. Korriban. When I want somebody to deliver a parcel I write Moraband. I learnt that the expensive way."
	elseif id=="bowl" then
		return "Ilin / Give. I have grand dedications by the hundred. The one example I trust is a child saying 'Give me the bowl before he eats it all.' Nobody has to guess which way the bowl went."
	elseif id=="breath" and f.recording then
		return "You ask why he gave his name after that long breath at the mixing trough.\n\nOmor / I was hoping somebody would say theirs.\n\nHe winds the recording back to the beginning and leaves it there."
	elseif id=="academy" and f.graduate then
		return "Omor / I did. I drew every bench and left out the class. Here I am doing it again. I've drawn a door without asking who had the key."
	end
end

local function work(id,f,add)
	if id=="site" then
		if F.pending(f) then F.menu(f,add) end
		if f.street then
			D.menu(f,add)
			add("Read the filed section.","filed")
		elseif f.caseTaken then
			add("Resume Strangers in a Strange Land.",f.flow and "report" or f.sill and f.drain and "tray" or "survey")
		else add("Have you tried lifting it on the hinges?","offer") end
		if not F.pending(f) then F.menu(f,add) end
		if f.caseTaken then add("Survey plan and saved impressions.","survey") end
		add("Meet the expedition. Try the scrap hinge.","visitors")
		add("Field photographs and margins.","plates")
		add("Directions, hazards and optional waypoint.","route")
		local summary=not f.caseTaken and cover.."\n\n"..opening or status(f)
		if F.pending(f) then summary=F.status(f).."\n\n"..summary end
		return summary.."\n\n"..warning
	elseif id=="offer" and not f.caseTaken then
		add("Take the magnifier. What do you need?","contract")
		return "Omor / Would you come and show me?\n\nHe puts a magnifier in your hand. On the third step a minute line of daylight separates the tread from its bed. The great entrance on his scale drawing has neither a step nor a hinge in the right place."
	elseif id=="contract" and not f.caseTaken then
		add("Accept Strangers in a Strange Land.","survey","caseTaken")
		add("Check the approach first.","route")
		return "Omor / Before we start inventing another planet, would you see if we can find the street?\n\nCompare B and C, run the channel and file your reading with Dessa. 5,000 credits. The survey here is complete enough to do all the work safely.\n\n"..warning
	elseif id=="survey" and f.caseTaken then
		if f.sill and f.drain then add(f.flow and "Run the working copy." or "Lay the drain rubbing on the tray.","tray") end
		if f.flow and not f.street then add("Report to Dessa.","report") end
		add(f.sill and "B - inspect my saved paving cast." or "B - open the survey of the paving.","wideB")
		add(f.drain and "C - inspect my saved drain section." or "C - open the survey of the channel.","wideC")
		add("Open my field book.","book")
		add("Find the tomb or Omor.","route")
		return "Strangers in a Strange Land\n\n"..status(f).."\n\nOmor / The broken approach is straight ahead of the entrance at B. Turn right for the drain at C. Choose a view here to work from the survey. Pat will keep any photographs you took yourself."
	elseif id=="book" and f.caseTaken then
		add("Back to the working copy.","survey")
		return notebook(f)
	elseif id=="filed" and f.street then
		add("The people who lived here.","next","lead","people")
		add("What became of their metal?","next","lead","metal")
		add("Read my field book.","book")
		return finding.."\n\nDessa takes a thin strip out of the model, puts the drain down first and lays the approach over it. 'People or metal? Which folder shall I leave on top?' This only changes the order of the folders."..(f.lead and "\n\nOn top now - "..(f.lead=="people" and "people." or "metal.") or "")
	elseif id=="next" and f.street then
		D.menu(f,add)
		return f.lead=="people" and "Ilin puts a child's drawing of a bowl on the folder so she can find it again." or "Pat places a requisition for four swords on the folder, then turns it face down."
	end
	return F.page(id,f,add) or survey(id,f,add) or water(id,f,add) or margins(id,f,add) or company(id,f,add) or D.page(id,f,add,C.images,archive)
end

function C.page(k,id,f)
	local rows={}
	local function add(label,dest,action,value) table.insert(rows,{label,dest,action,value}) end
	if C.images[k] then return field(k,id,f,add),rows end
	local text
	if k=="pall" and id=="site" then
		add("Route and directions to Omor.","route")
		text="P4-T / Survey channel. The entrance is about thirty metres from this reader, towards -1153, -1019. Enter straight ahead for the two sets at A. The mixing trough is on the original reader menu.\n\n"..warning
	elseif id=="route" then
		if not f.handover or F.pending(f) then
			add("Mark Omor's outpost desk.","marked","guide","desk")
			add("Mark the tomb entrance.","marked","guide","gate")
			add("Remove my Pall waypoint.","marked","guide","off")
		end
		add("Read the descent and return route.","map")
		local route="Only B and C are needed for this section."
		if f.display then route="Omor's watch is on the field link at every desk. You can use the outpost at any hour."
		elseif f.title then route="Pass the displaced lid at I. Look between the fallen uprights at J. The survey includes the mirror view."
		elseif f.bothStudies then route="From F descend the far stair to H. Pass the four hoods to the displaced lid at I. The survey includes this view."
		elseif f.street then route="D and E for Ilin. F, G and H for Pat. Work in either order. Every view is also in the survey." end
		if F.pending(f) then
			local cable="Pat needs cable covers B, D and G. All three are available through Omor."
			route=f.caseTaken and not f.handover and route.." "..cable or cable
		end
		text=warning.."\n\n"..home.." The entrance is near -1153, -1019. "..route
	elseif id=="map" then
		add("Back to directions.","route")
		text="A to B straight ahead. Face the break. Go right to C. Stay on that side down the first stair to D. Visit E and return to D. Cross the intact span to F. Go back towards the entrance for the shelves at G and retrace to F. Descend the far stair to H. Turn past the lid at I for the recess at J.\n\nExit by I, H, F, D, C, B, A. There is no other exit. No station on the span. Do not jump."
	elseif id=="marked" then
		add("Back to directions.","route")
		text=f.guide=="off" and "Pall guidance off." or f.guide=="desk" and "Omor Rikan at -1740, -669." or "Entrance near -1153, -1019.\n\n"..warning
	elseif C.desk(k) then text=work(id,f,add) end
	if not text then return end
	if id~="site" then add("Return to the expedition channel.","site") end
	add("Close.","exit")
	return text,rows
end
return C
