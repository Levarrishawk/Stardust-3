-- What the Stone Remembers. A survey strip is a saved observation, never a physical quest item.
local R=require("screenplays.moraband.watcher_sites")
local City=require("screenplays.moraband.watcher_city")
local March=require("screenplays.moraband.watcher_march")
local D={}

local function mainStop(f)
	if not f.signed or f.doors then return end
	if f.stand then
		if not f.shelter then return "a" end
		if not f.apron then return "b" end
		return
	end
	if not f.westDone then return "w" end
	if not f.cuts then return "s" end
	if not f.east then return "e" end
end

local function pinStop(f)
	if not f.pin or f.corrected then return end
	if not f.slip then return "w" end
	if not f.sleeve and not f.cuts then return "s" end
	if not f.call and not f.east then return "e" end
end

function D.nextSite(f)
	return mainStop(f) or March.nextSite(f) or pinStop(f)
end

local function progress(f)
	if not f.signed then return "The survey is unsigned. Inspecting the equipment carries no obligation." end
	if not f.camp then return "Find W, the abandoned camp, at 6580, -3060. The other instruments can be read on the way." end
	if not f.crew then return "At W read the return slate and the drill case. Account for the team." end
	if not f.west then return "At W orient the tripod plate using the old photograph." end
	if not f.cuts then return "Inspect the cuts at S, the quarry bench at 6836, -3292." end
	if not f.course then return "Rebuild the stone course on the quarry drawing in this book." end
	if not f.first then return "Clip the west strip to the lane in this book." end
	if not f.east then return "Read the frame at E, 7276, -2764. Bring the last strip into the comparison." end
	if not f.paired then return "Compare the three strips. What did the last crew miss?" end
	if not f.stand then return "Use the photographs to place the photographer." end
	if f.doors then return March.progress(f) end
	return City.progress(f)
end

local function pinProgress(f)
	if f.corrected then return "A Pin Short - returned as part of the radio. Tal's deduction has been reversed." end
	if not f.pin then return "The automatic requisition can be taken on separately at W." end
	if not f.slip then return "Read the issue slip at W, 6580, -3060." end
	local list={}
	if not f.sleeve then table.insert(list,f.cuts and "the saved packing print" or "the packing print at S") end
	if not f.call then table.insert(list,f.east and "the copied transmission" or "the last transmission at E") end
	if #list==0 then return "Reconcile the missing spare with the repair at any field set." end
	return "A Pin Short - check "..table.concat(list," and ").."."
end

local function compareLink(f,add)
	if not f.westDone then return end
	if f.cuts and not f.course then add("Rebuild the course on the saved drawing.","course")
	elseif f.course and not f.first then add("Clip the west strip to the lane.","clip")
	elseif f.first and f.east and not f.paired then add("Compare the three strips.","overlay")
	elseif f.paired and not f.stand then add("Place the photographer.","photo")
	elseif f.stand then add("Unfold the corrected plan.","court") end
end

local function book(f,add)
	compareLink(f,add)
	add("Read the equipment notes.","notes")
	add("A Pin Short - requisition and recordings.","pinBook")
	if f.signed then add("Ask Bex to talk me through the survey.","hint") end
	return progress(f).."\n\n"..pinProgress(f)
end

local function site(p,k,f,add)
	local line=March.site(p,k,f,add) or City.site(k,f,add)
	if k=="w" then
		add("Check the four bed spaces.","slate",not f.slate and "slate" or nil)
		add("Hold the plan in the drill case to the light.","case",not f.case and "case" or nil)
		add("Examine the tripod plate.","plate")
		if f.slate and f.case and not f.crew then add("Account for the survey team.","departure") end
		line=f.crew and "The stove is cold. A clean rectangle on the slate marks the photograph somebody took home." or
			"An aerial turns on a salvaged motor. The shelter has been struck. The only thing still on duty is a Ministry set asking for a replacement pin."
	elseif k=="s" then
		add("Compare cuts on the footing and the low course.","cuts")
		add("Check the kit packing impression.","packing")
		line="Fine drifts of sand have gathered at each knot in a measuring cord. Two casts sit beside it. Somebody has written UP on both."
	elseif k=="e" then
		add("Unwrap the survey frame.","frame")
		add("Play the last field call in full.","listen")
		line="A strip of cloth binds a buckle on the instrument case. The survey plate is still clamped in place."
	elseif k=="bex" then
		line=f.stand and "I signed the order to split the difference. I've put my initials on the correction too. Ona's keeping the original." or
			"There's a town on the first survey of the east. I sent a team out to photograph it. Would you like to see the pictures?"
	elseif k=="nemi" then
		line=f.corrected and "First quiet watch in weeks. Tal called once to see if I could hear the quiet." or
			"Third check in a row. Same voice, same request for a survey pin. The crew flew home weeks ago. Listen. Even the cough comes at the same time."
	end
	if not f.signed then
		if k=="w" or R.contacts[k] then add("Bex Delata - show me the photographs.","brief")
		else add("Whose equipment is this?","lead") end
	end
	if k=="w" or f.pin or k=="nemi" then add("A Pin Short - check the requisition.","pinBook") end
	compareLink(f,add)
	return line
end

local function west(id,f,add)
	if id=="slate" or id=="case" then
		if f.slate and f.case and not f.crew then add("What did the crew do last?","departure") end
		if id=="slate" then return "Two researchers, a pilot and Tal Aro. Four bed spaces signed back in. Four names on the same return flight. Somebody peeled a family picture off the slate." end
		return "Bex punched one large hole through the clean plan. Two finer holes show through from underneath. Along the fold, in her hand, 'Split the difference.' The core tray is empty."
	end
	if id=="departure" and f.slate and f.case and not f.crew then
		add("They fled an attack.","attack")
		add("They packed up after a negative test.","returnFlight","crew")
		add("They smuggled the core home.","smuggle")
		return "The hole on the clean plan marks a test pit. What can we say from the return slate and the core tray?"
	end
	if id=="attack" or id=="smuggle" then
		add("Look at the return again.","departure")
		return id=="attack" and "They took down a shelter and signed in every bed. All four left on the scheduled flight." or
			"The assay docket lists grit and a broken wheel rut. The drill crew logged the sample and tipped it out here."
	end
	if id=="returnFlight" then
		return "Bex  /  Nobody missing. No walls, no foundations. Just a wheel rut where I'd put the middle of a town."..(f.west and " Your west reading is on file." or " Check the tripod.")
	end
	if id=="plate" then
		if f.west then return "West strip filed. Three locating teeth put the dent on the left. Bearing 073 degrees." end
		add("Use the stamped transport lock.","lock")
		add("Seat the three worn teeth under the dent.","westStrip","west")
		return "The photograph shows a dent over three little shadows on the left. The plate fits two ways. One edge bears a clean transit stamp. Three teeth shine with wear on the other."
	end
	if id=="lock" then
		add("Turn the plate over.","plate")
		return "The dent is on the wrong side. This line runs out into unmarked country. The stamp kept the plate still in transit."
	end
	if id=="westStrip" then return "Three shadows, three teeth. West strip recorded at 073 degrees. On the photograph a dark cut crosses the road." end
end

local function quarry(p,id,f,add)
	if id=="cuts" then
		if not f.cuts then
			add("Seat a clamp in both pairs.","clamp","cuts")
			if CreatureObject(p):hasSkill("crafting_artisan_novice") then add("Artisan - read the breakout face.","breakout","cuts") end
		end
		add("Listen to Tovan's lesson with a scrap block.","tovan",not f.cuts and "cuts" or nil)
		if f.cuts and not f.course then add("Work on the course drawing.","course") end
		return "Both the statue footing and the low stone course have paired cuts. The footing is intact. One socket at the low course opens into empty space."
	end
	if id=="clamp" or id=="breakout" or id=="tovan" then
		if not f.course then add("Rebuild the course on paper.","course") end
		if id=="tovan" then return "Tovan  /  Set a clamp on my block. Both feet have to bite. Now lift the block next to it. See how much room you've got for a wedge? Work from the gap." end
		return id=="clamp" and "Both feet grip the statue footing. On the low course one hangs in air. The cast and packing print go in your book." or
			"The flake has a broad lip on the exposed side. Whoever struck here could stand in the neighbouring socket."
	end
	if id=="course" and f.cuts and not f.course then
		add("Drive a wedge from the outside.","flake")
		add("Work backwards from each empty socket.","southStrip","course")
		add("Ask Tovan to demonstrate.","tovan")
		return "The drawing shows six dressed blocks and the beds of six more. How would you get the stone out whole?"
	end
	if id=="flake" then
		add("Try the other side.","course")
		return "The split runs into the block. A cutter hoping to keep the stone would start in the space left by its neighbour."
	end
	if id=="southStrip" then
		compareLink(f,add)
		return "Each break fits the next in reverse. Someone stripped a finished course, block by block. Mortar bears the print of an older wall patch. A long run leads due north. South strip recorded at 000 degrees."
	end
end

local function east(id,f,add)
	if id=="frame" then
		if f.east then return "East strip filed at 258 degrees. Ona's pencil mark sits above the narrow jaw. The field call is in your book." end
		add("Set the plate level with the ground.","reverse")
		add("Keep Ona's mark above the narrow jaw.","eastStrip","east")
		return "Two clamp marks, one twice the width of the other. The ground tilts. Above the narrow mark Ona has written, 'Leave this end up even if the ground isn't level.'"
	end
	if id=="reverse" then
		add("Reverse the plate.","frame")
		return "The narrow jaw rattles in the wider scar. This reading runs right off the study area."
	end
	if id=="eastStrip" then
		compareLink(f,add)
		return "The jaws sit flush. East strip recorded at 258 degrees. The frame held a copy of Tal's last call. Both are in your book."
	end
end

local function overlay(p,id,f,add)
	if id=="hint" then
		if not f.westDone then return "Bex  /  At W count the people on the flight. Look through the drill plan. We left after a bad test. The three shadows on the tripod belong to the teeth." end
		if not f.first then return "Bex  /  Try a clamp at S. The empty socket gives you room to work backwards. Fit the tooth on the west strip into the notch beside the north line." end
		return "Bex  /  Keep the narrow jaw under Ona's mark. Lay all three strips down without turning them. Keep both holes. The photographer stood on the high step at the north end, looking south."
	end
	if id=="clip" and f.westDone and f.course and not f.first then
		add("Clip the tooth into the notch on the north line.","crossing","first")
		return "The west strip runs across the straight course. An old pinhole shows through where they cross. The paper still fits its original notch."
	end
	if id=="crossing" then
		compareLink(f,add)
		return "Bex  /  6857, -2963. That's 394 metres north of the southern figure. I thought that dark cut might be a gate. The Ministry has deposited 250 credits for the survey."..(f.east and " Try the east strip." or " Check E next.")
	end
	if id=="overlay" and f.first and f.east and not f.paired then
		add("Describe the strips.","describe")
		add("Use the midpoint as the last team did.","midpoint")
		add("Turn the east strip until the pins meet.","turn")
		add("Keep both pins. Look along the lane.","twoPins","paired")
		return "The west and east strips cross the south line at different places. Each tick sits on a fine pinhole. The large punched hole lies halfway between. How would you correct the survey?"
	end
	if id=="describe" or id=="midpoint" or id=="turn" then
		add("Try another arrangement.","overlay")
		if id=="describe" then return "Follow one line north. First you cross the west bearing by a deep socket. Next comes the drill hole. Last you cross the east bearing beside a high step. All three observations fit." end
		if id=="turn" then return "The pins meet. One locating tooth now hangs outside its socket. Nobody could have clamped the frame like that." end
		return "You have put the drill back in the old pit. Trampled grit, a wheel rut. They dug straight through a road."
	end
	if id=="twoPins" then
		add("Lay out the photographs.","photo")
		return "The two pinholes are 68 metres apart. A step and a gate, with the old test pit halfway along the road.\nOna Vesk  /  I put the pins back in three times. On the fourth morning they gave me a bigger pin."
	end
	if id=="photo" and f.paired and not f.stand then
		add("Stand by the southern gate and face north.","backwards")
		add("Stand on the northern step and face south.","surveyed","stand")
		return "Ona  /  There's a sliver of the high step under the lens. The gate socket is at the far end. The southern figure fills the gap above it. Where did I stand?"
	end
	if id=="backwards" then
		add("Reverse the view.","photo")
		return "From the gate you would see the step in the distance and the southern figure would be behind you."
	end
	if id=="surveyed" then
		add("Unfold the corrected plan.","court")
		return "Bex  /  We went looking for a point. Ona measured a length. I've signed the correction. Now let's look on either side of the road.\n250 credits deposited. A City Without Walls is open in your survey book."
	end
	if id=="court" and f.stand then
		if readScreenPlayData(p,"MorabandCave","hammer")=="1" then add("Compare Taelan's folded cave map.","height") end
		add("Read the marks on the margins.","margins")
		return "Corrected plan  /  Looking south from the high step\nNorth stand   6857, -2895\nOld test pit   6857, -2929\nSouth gate   6857, -2963\nThe crew tested the road. Check the two margins of the plan."
	end
	if id=="margins" then return "Ona's pencil  /  A, shelter side, 6812, -2932. B, loading apron, 6900, -2924.\nBex  /  The hole in the middle was a good place to lose a town. What was here long enough to need a repair?" end
	if id=="height" then return "Taelan had two readings at the same place on different floors. I had two places and made them one. I owe him an apology about that map." end
end

local function pin(k,id,f,add)
	local field=R.stations[k]
	if id=="pinBook" then
		if not f.pin then
			if k=="w" then add("Take A Pin Short independently.","issue","pin") end
			return "A Ministry set keeps ordering a hollow survey pin. Tal Aro has been billed for it. The last flight carried two pins home. Take the job at the western camp, 6580, -3060."
		end
		if not f.slip and k=="w" then add("Read the original issue slip.","issue") end
		if f.slip then
			if k=="s" or f.cuts or f.sleeve then add("Compare the packing impression.","packing") end
			if k=="e" or f.east or f.call then add("Listen to the whole field call.","listen") end
			if f.sleeve and f.call then
				add("Ask Nemi to play it slowly.","slow")
				if field and not f.corrected then add("Reconcile the return.","reconcile") end
			end
		end
		return pinProgress(f)
	end
	if id=="issue" and f.pin and not f.slip and k=="w" then
		add("Copy both lists into the book.","pinBook","slip")
		return "Issued  /  Two steel pins. One hollow spare.\nReturned  /  Two steel pins. One repaired field radio.\nNemi  /  Tal mutters something at the end of the last call. I thought it was a confession."
	end
	if id=="packing" and (k=="s" or f.cuts or f.sleeve) then
		if not f.sleeve then
			add("Lay the outline over the broken aerial.","sleeved","sleeve")
			add("Fit it over a solid survey pin.","tooThin")
		end
		return "The spare was split lengthwise after issue. The curved edge in the packing felt is the same width as the radio stem. Both ends bear little ridges from wire."
	end
	if id=="tooThin" then
		add("Try the drawing again.","packing")
		return "The steel pin rattles inside the sleeve. There's no grip on it."
	end
	if id=="sleeved" then
		add("Check the requisition.","pinBook")
		return "The slit opens just enough to slip over the fracture. Bound with wire it would hold the aerial upright."
	end
	if id=="listen" and (k=="e" or f.east or f.call) then
		if not f.call then add("Compare the last frame with the voice.","recording","call") end
		return "Field transcript  /  A buckle knocks beside the microphone.\nTal  /  Hold that while I bind it.\nThe knocking stops. The pilot comes in clearly for the first time. Four seats confirmed."
	end
	if id=="recording" then
		add("Check the requisition.","pinBook")
		return "The last photograph shows cloth over the buckle and a thin tube bound around the aerial. Tal's hand is still on the wire."
	end
	if id=="slow" then
		add("Back to the requisition.","pinBook")
		return "Nemi  /  Knock, knock, then cloth over the buckle. That's him asking for both hands free. And there's the pilot, clear across the waste."
	end
	if id=="reconcile" and field and f.slip and f.call and f.sleeve and not f.corrected then
		add("Return the spare as part of the repaired radio.","repaid","corrected")
		add("Listen once more with Nemi.","slow")
		return "The spare kept the aerial up long enough to call the flight. Correct the equipment return and cancel the automatic order?"
	end
	if id=="repaid" then
		return "Tal  /  I've had six pay packets short over that pin. Now they want a receipt for the wire.\nThe requests stop. Tal gets his money back. Your service fee is 250 credits."
	end
end

local function more(k,id,f,add)
	if id=="lead" then
		add("Mark the abandoned camp.","mark_w",nil,"w")
		return "Imperial Ministry of Archaeology. Your observations are safe in the instrument log. Take the commission at W, 6580, -3060, or ask Bex at the outpost or Nemi in Dreshdae."
	end
	if id=="brief" and not f.signed and (k=="w" or R.contacts[k]) then
		add("Where did they stand?","risk")
		return "Three views of empty red ground. A boot has just crept into the corner of one picture.\nBex Delata  /  The chart says settlement. I sent Ona to find it. She sent me these."
	end
	if id=="risk" and not f.signed and (k=="w" or R.contacts[k]) then
		add("Sign on for the survey.","book","signed")
		return "Bex  /  Good. You're the first person who's asked me that. Begin at W. Both other instruments can be read in either order. No supplies out there. Take transport for the return and an escort if you need one. Watch for tuk'ata and larger predators."
	end
	if id=="book" then return book(f,add) end
	if id=="notes" then
		local notes={
			f.slate and "Four returned." or "Return slate unread.",
			f.case and "One hole over two fine pricks." or "Drill case unread.",
			f.west and "W  073 degrees. Three teeth." or "W  Tripod unset.",
			f.course and "S  000 degrees. Blocks lifted." or "S  Course unresolved.",
			f.east and "E  258 degrees. Narrow jaw uppermost." or "E  Frame unset."
		}
		if f.cuts then add("Play Tovan's quarry lesson.","tovan") end
		return table.concat(notes,"\n")
	end
	if id=="ways" then
		local nextSite=D.nextSite(f)
		if nextSite then add("Next stop - "..R.routes[nextSite].label,"next",nil,nextSite) end
		local routes={"w","s","e","village","port"}
		if f.stand then routes={"w","s","e","a","b","village","port"} end
		if f.march then routes={"gate","rest","north","w","s","e","a","b","village","port"} end
		for _,r in ipairs(routes) do
			local d=R.routes[r]
			add(d.label.."  "..d.x..", "..d.y,"mark_"..r,nil,r)
		end
		if f.march then return "Walk north from the south gate via the basket at the rest. File at the north stand or W. You can detour around wildlife and leave between stops." end
		if f.stand then return "The two sites straddle the road. A lies west of it, B to the east. From camp W head northeast. From the quarry bench head north. From the survey frame head southwest." end
		return "Camp W lies 8.6 km east and south of the outpost or 5.9 km east and north of Dreshdae. S lies southeast of W. E lies northeast of both. Allow for rough ground and wildlife. Carry supplies for the journey home."
	end
	if id=="next" or id:sub(1,5)=="mark_" then
		local d=R.routes[id=="next" and D.nextSite(f) or id:sub(6)]
		if d then return d.label.."\nMoraband   "..d.x..", "..d.y.."\nFollow the terrain." end
	end
end

function D.page(p,k,id,f)
	local rows={}
	local function add(label,dest,flag,way,value)
		rows[#rows+1]={label,dest,flag,way,value}
	end
	local text
	if id=="site" then text=site(p,k,f,add)
	else
		text=March.page(p,k,id,f,add) or City.page(p,k,id,f,add) or more(k,id,f,add) or pin(k,id,f,add)
			or (k=="w" and west(id,f,add)) or quarry(p,id,f,add)
			or (k=="e" and east(id,f,add)) or overlay(p,id,f,add)
	end
	if not text then return end
	if id=="packing" and not f.sleeve and CreatureObject(p):hasSkill("crafting_artisan_novice") then
		add("Artisan - identify a split sleeve repair.","sleeved","sleeve")
	end
	March.links(k,id,f,add)
	if id~="city" and (f.stand or f.shelter or f.apron) then
		add(f.stand and "A City Without Walls - open the case." or "Review saved field copies.","city")
	end
	if id~="site" then add("Continue here.","site") end
	if id~="book" then add("Survey book and saved readings.","book") end
	if id~="ways" then add("Directions and waypoints.","ways") end
	return text,rows
end

return D
