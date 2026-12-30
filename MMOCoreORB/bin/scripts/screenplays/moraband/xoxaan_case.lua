-- The two demonstrations are public. Asking Seln to take the case is a separate act.
local B=require("screenplays.moraband.xoxaan_beds")
local T=require("screenplays.moraband.xoxaan_trials")
local G=require("screenplays.moraband.xoxaan_round")
local Q=require("screenplays.moraband.xoxaan_ward")
local A=require("screenplays.moraband.xoxaan_watch")
local D=require("screenplays.moraband.xoxaan_sling")
local C={hello=Q.hello,watchResult=A.result}
local atBird=Q.basin
local function contact(k)
	return atBird(k) or k=="xoxaan" or k=="orderly"
end

function C.valid(k,f,flag,value,page)
	if flag=="field" then return contact(k) end
	if flag=="perch" or flag=="screen" then return atBird(k) end
	if flag=="folded" then return f.field and f.perch and f.screen end
	if flag=="telling" then return true end
	return B.valid(k,f,flag) or T.valid(k,f,flag) or G.valid(k,f,flag,value)
		or Q.valid(k,f,flag,value,page) or A.valid(k,f,flag,value,page) or D.valid(k,f,flag,value,page)
end

local greeting={
	orderly="The orderly unfolds a sketch of a little bird with broad feet. 'Seln wants a volunteer who has never seen one of these before. Took me an hour to get a straight answer about the size of it.'",
	xoxaan="Temple of XoXaan  /  A separate field channel picks up the sounds of a woman counting, a brass click and a man saying, 'You can put it down now.'",
	gate="01  /  Two figures watch the doorway. A strip of packing canvas keeps the grit out of the field case. The basin is straight ahead. The way out is between the figures.",
	seln="Dr. Niva Seln  /  The clinic can afford a spring and a bit of brass. I'd like to know what the people who worked here managed to do with them.",
	ves="Ves Ard  /  Survey rigger. Winches, lifts and occasionally ornamental poultry. Look at the hinge. That's my third attempt.",
	table="02  /  A little brass bird sits on a split perch beside a folding screen. Only the tips of its wings show above the cloth. A mirror is clamped to the frame.",
	set="02  /  The basin field set carries Seln's instructions and a copy of Ves's demonstration. The switch below the receiver changes the view from one side of the screen to the other."
}
local notes={
	perch="Press the split perch and two wings rise together with a single brass click. Lifting one wing from above twists the hinge.",
	screen="A resting hand and an empty glove look the same over the screen. The observer sees only the wings.",
	folded="Eight folded birds. The print shows only the moment of the inspection. In the margin someone drew a bird in flight with a bent ribbon for a tail.",
	outer="Two outer couches in 03. Tray wear on top, clean lips underneath. From one end of the ward you can see a break in the light in this passage.",
	inner="Four beds facing four. All eight have pairs of dents under the inside lip, within reach of a hand hanging down. A rubbed line at either end.",
	well="Well copy  /  Pairs run out along eight strokes, a line returns beneath them. Ves left a receiver at the dry rim.",
	support="The next support carries two distinct knocks. At the well they run together. Suspended clear of the stone, the cup hears nothing.",
	relay="Two knocks pass from bed to bed. One scrape comes back. The last mark is a little kite with a crooked tail.\n\nUnderneath, in a small hand, 'Wait till he's gone.'"
}
local function nextStep(f)
	if f.joined then return Q.nextStep(f) end
	if f.bothWings then return G.nextStep(f) end
	if f.relay then return "The acoustic survey is complete. Open the left wing sheets for Fit to Be Kept. From the well in 05 take the gallery in 09 to the ring of slabs in 08. From the basin in 02 take the left passage to 06." end
	if not f.field then return "The expedition is taking visitors. Talk to Seln by the basin, call her through the orderly or use the XoXaan reader outside. Your own observations are kept even if you never take the work." end
	if not f.perch then return "A Bird in the Hand  /  Inside the temple, go straight past the entrance figures to the basin in 02. Take the holder's seat at the brass bird table. Find what moves both wings together." end
	if not f.screen then return "A Bird in the Hand  /  Take the observer's seat at the basin in 02. Compare the folded wings with what is underneath the cloth. Lift the screen on the last trial." end
	if not f.folded then return "Both trials are recorded. Open Seln's print. Tell her what the attendant could actually have seen." end
	if not f.sequence and not f.outer and not f.inner then return "Facing in from the entrance, choose either passage at the basin. Left to 06 for Fit to Be Kept. Right to 03 for Where Fingers Reach. Open the left wing sheets for the workroom, bays and slab ring." end
	if not f.outer and not f.inner then return "Where Fingers Reach  /  From 08 cross the gallery in 09 to well 05. Go into the ward in 04 or take the shortcut to the outer couches in 03. From the entrance take the right branch at the basin." end
	if not f.outer then return "Return from the ward to the two outer couches in 03. Look at both sides of the lip and try the sighting cord." end
	if not f.inner then
		if f.aisle and f.wall then return "At either row tray in 04, put the two wax sheets together and work out who could reach the marks." end
		if f.aisle then return "In 04, cross to the second row tray. Look beneath the opposite four beds." end
		if f.wall then return "In 04, go to the first row tray by the passage from the outer beds. Take the other impression." end
		return "Find the two inspection baskets in 04. Compare both rows, then test the marks from a patient's point of view."
	end
	if not f.well then return "Take the far exit from 04 to the dry well in 05. Stay off the rim. Copy the eight strokes at the well case and set the receiver." end
	if not f.support then return "Use the listening vessel on the case in 04 or the receiver in 05. Try the floor, the cup in the air and the bed support. Find a path for the paired knocks." end
	if f.far then return "The far bed heard both pairs. Use the listening vessel in 04 or the well receiver in 05 to send the answer back." end
	if f.middle then return "The middle bed has the warning. At the vessel in 04 or the receiver in 05, pass it on to the far end." end
	return "Start the relay at the 03 end of the ward. Use the listening vessel in 04 or the well receiver in 05. Let each hand hear the signal before acknowledging it."
end

local function book(k,id,f,add)
	if id=="book" then
		if f.joined then add("The Quiet Ward - visit and handover.","qBook") end
		if f.bothWings or f.orientation then add("The Attendant's Round - gallery notes.","rNotes") end
		if f.mould and f.relay then add(f.paired and "Review the kite marks." or "Compare the two kite marks.","tMarks") end
		add(f.folded and "Fit to Be Kept - left wing sheets." or "Workroom, bays and slab ring.","tFolder")
		if f.field and not f.folded and f.perch and f.screen then add("Read Seln's print.","print") end
		if contact(k) and not f.field then add("Ask about the commission.","offer") end
		if f.perch or f.screen or f.outer or f.inner or f.well or f.support then add("Bird and right wing observations.","sheets") end
		if f.relay then add("The kite and the line underneath.","note_relay") end
		add("First Watch - Ves's game at the well.","wNotes")
		add("A Dry Run - rescue drill.","sNotes")
		if f.returned then add("Show the nearest exit.","sExit") end
		if not f.joined and (f.aisle or f.wall) then add("Which rows have I copied?","rows") end
		if f.field then add("Turn the attendant's print over.","overlay") end
		add("Choose how to tell the story.","telling")
		return nextStep(f)
	end
	if id=="sheets" then
		for _,v in ipairs({{"perch","The split perch"},{"screen","The empty glove"},{"folded","The attendant's print"},
			{"outer","The two outer couches"},{"inner","The eight inner beds"},{"well","The well rubbing"},
			{"support","Listening test"},{"relay","The kite and the line underneath"}}) do
			if f[v[1]] then add(v[2]..".","note_"..v[1]) end
		end
		return "Your observations at the basin, the beds and the well."
	end
	if id=="overlay" and f.field then
		if atBird(k) then add("Try the bird against the drawing.","bird") end
		if f.perch and f.screen and not f.folded then add("Read the folded wings.","print") end
		return "Light passes through the copy. Fold the margin back and the bird in flight settles over the last bed by the well. A bent ribbon trails behind it. The ink on this side catches on the fold."
	end
	if id=="rows" then return "First row  /  "..(f.aisle and "On file." or "Still to copy.").."\nSecond row  /  "..(f.wall and "On file." or "Still to copy.") end
	local name=id:match("^note_(%a+)$")
	if name and notes[name] and f[name] then return notes[name] end
	if id=="telling" then
		if f.visit or f.incident or f.airCheck then
			add("Open the record of the visit.","qBook")
			return "Your choice is personal. You can review your own account without repeating the visit."
		end
		if f.telling=="incident" then add("Use field evidence only.","telling","telling","field")
		else add("Allow accounts of unexplained events.","telling","telling","incident") end
		return (f.telling=="incident" and "Include unexplained accounts." or "Field evidence only.").." This sets the first option for Seln's last check. You still choose before anything happens. All sounds and movements are described in words."
	end
end

local exits={
	gate="01  /  Between the figures to leave. Go straight in for the basin.",
	outer="03  /  Return past the two couches to 02. Go straight on from the outer beds for the ward or take the side passage to the well.",
	aisle="04  /  The passage by the row trays leads out to the two outer couches in 03. The other exit, beyond the listening cup, leads to the dry well in 05.",
	well="05  /  Return to 04 by the bed passage, use the shortcut to 03 or head through the raised gallery in 09 and turn towards the basin."
}
local function directions(p,k,id,add)
	if id=="map" then
		add("Approach and wildlife.","approach")
		add("Room plan and way out.","rooms")
		add("Mark the temple reader.","markTemple",nil,nil,"xoxaan")
		add("Mark the Expedition Orderly.","markPort",nil,nil,"orderly")
		return exits[k] or G.exit(k) or T.exit(k) or (B.inWard(k) and exits.aisle) or (atBird(k) and "02  /  Leave by the paired figures in 01. Facing the basin from the entrance, the two outer couches are down the right passage. The gallery is straight across the hall.") or
			"Outpost  /  The orderly is at -1686, -696. Descend from the east gate. The temple reader is at -1230, -833. Keep to the terrain and watch for wildlife. The reader is outside the entrance."
	end
	if id=="approach" or id=="markTemple" then
		local spur=readScreenPlayData(p,"MorabandMinistry","roost")=="3" and "Use the bare spur you found for the orderly. " or ""
		return "Reader -1230, -833. "..spur.."Look east for the gate near -1202, -824. Hssiss and K'lor'slugs hunt here. Bring an escort if needed. Go between the figures and continue to the basin."
	end
	if id=="markPort" then return "Expedition Orderly  /  Archaeological Outpost, -1686, -696. Leave through 01 and follow the terrain back towards the western ridge." end
	if id=="rooms" then return "Enter 01. Face the basin in 02.\nRight: 03 outer beds, 04 ward, 05 well. Shortcut 03 to 05.\nLeft: 06 workroom, 07 bays, 08 remedies. Shortcut 06 to 08.\n05 and 08 meet at 09. The gallery leads to 10 or back to 02. Leave through 01." end
end

local function staff(k,id,f,add)
	if not contact(k) then return end
	if (id=="offer" or id=="danger" or id=="value") and not f.field then
		add("Has anybody been hurt?","danger")
		add("What is the bird worth? What does this pay?","value")
		add("I'll find out why the wings are down.","accept","field")
		add("Just looking today.","site")
		if id=="danger" then return "Seln  /  Nobody on this assignment. The dangerous part is getting here. Watch the creatures outside. Once inside, come straight to the basin. Leave the old fittings where you find them." end
		if id=="value" then return "Ves  /  The original went missing centuries ago. The copy cost me a spring, a strip of brass and three lunches. There's no fee for trying it. We pay 250 credits here for each wing. With the Ministry supplement, that's 10,000 credits per wing." end
		return "Seln  /  Eight beds. A brass bird for every hand. In the drawing every bird has its wings down. Someone drew one in flight in the margin. I have a working copy and I need a second observer."
	end
	if id=="accept" then
		add("Turn the print over against the light.","overlay")
		if atBird(k) then add("Take a place at the screen.","bird") end
		if f.perch and f.screen then add("Use my observations on the print.","print") end
		return "Seln  /  I've called the print 'Loss of movement'. Try the copy before deciding. The screen is beside the basin inside the temple. Use the field set if I'm busy. The field book remembers anything you have already tried."
	end
	if id=="clinic" then return "Seln  /  Our clinic loses its grant at the end of the season. If the Ministry sees what we can do with a spring and a bit of brass, we might get another year. I've booked our rigger to demonstrate it tomorrow. I must tell him." end
	if id=="winch" then return "Ves  /  I damaged this hand rigging a lift. They took me off the crew. Since then I've rebuilt the west gate winch, a kettle switch and absolutely nothing belonging to the shuttle crew. You can quote me on the last one." end
	if id=="mirror" then
		add("Look at the workroom sheets.","tFolder")
		return f.exercise and "Ves  /  See how much better that works? A mirror's more use to the person who can't see the bird." or
			"Ves  /  She's put the mirror on the wrong side. Try the copy on the bench in 06. Take the left passage at the basin as you come in."
	end
end

local function bird(p,k,id,f,add)
	if id=="print" or id=="cure" or id=="loss" or id=="measure" then
		if not (f.field and f.screen and f.perch) or f.folded then return end
		add("Everyone was cured.","cure")
		add("Nobody could move a hand.","loss")
		add("At that moment the wings were down.","reading","folded")
		add("Line up the print with the beds.","overlay")
		if CreatureObject(p):hasSkill("science_medic_novice") then add("Medic - ask how she scored the last trial.","measure") end
		if id=="measure" then return "Seln  /  I put down a zero. Ves wrote 'absent' underneath. Then he took off the glove and scored me a zero for the hand I was writing with." end
		if id=="cure" then return "Seln  /  The bird in the margin is flying. Do we know who drew it, or when? Look at what the attendant could see over the screen." end
		if id=="loss" then return "Ves  /  You gave the empty glove the very same result. Shall we put it on sick leave?" end
		return "A drawing of eight perches behind a screen. All eight birds have folded wings. A ninth bird in the margin is aloft. Its tail looks like a bent ribbon. What could the observer establish?"
	end
	if id=="reading" then
		add("Find the outer couches and ward.","rooms")
		add("Ask about the workroom and mirror.","tFolder")
		return "Seln crosses out 'Loss of movement'. 'The beds are on the right, through 03. The mould came from the workroom in 06, on the left.' Ves leans in. 'She's put the mirror on the wrong side.' Take either passage first."
	end
	if not atBird(k) then return end
	if id=="bird" or id=="holder" or id=="observer" or id=="twist" or id=="wings" or id=="rest" or id=="glove" then
		if id=="holder" or id=="twist" or id=="wings" or id=="rest" then
			add("Lift one wing from above.","twist")
			add("Press the two halves of the perch.","wings",not f.perch and "perch" or nil)
			add("Let go.","rest")
			add("Change places. Watch over the screen.","observer")
		elseif id=="observer" then
			add("Lift the cloth for the last trial.","glove",not f.screen and "screen" or nil)
			add("Take the holder's seat.","holder")
		else
			add("Take the holder's seat.","holder")
			add("Take the observer's seat.","observer")
		end
		if f.perch and f.screen and not f.field then add("Call Seln about this print.","offer") end
		if f.perch and f.screen and f.field and not f.folded then add("Compare the trials with the print.","print") end
		if id=="holder" then return "Ves slides the perch into the glove. The two halves move a little under your fingers. Seln can see only the bird." end
		if id=="twist" then return "One wing twists. The other stays down. Ves resets the axle and points out a bright crosswise scratch. 'That was me, the first time.'" end
		if id=="wings" then return "Both wings rise together. One clear brass click.\n\nSeln  /  Good. Now I can write down that you can do it." end
		if id=="rest" then return "Both wings settle.\n\nVes  /  Open your hand. Ask her what she can write down now." end
		if id=="observer" then return "Ves takes the other seat.\nFirst trial, he presses. Two wings rise.\nSecond, he lets go. Both fold.\nThird, he slides the screen forward. Still folded. What is his hand doing now?" end
		if id=="glove" then return "The glove is empty. Ves is scratching his ear. From the observer's seat it looked exactly like the second trial." end
		return "A little brass bird perches over the cloth. Try the copy from both seats. Returning it to the table resets the spring."
	end
end

function C.page(p,k,id,f)
	local rows={}
	local function add(label,dest,flag,value,way)
		rows[#rows+1]={label,dest,flag,value,way}
	end
	local body
	if id=="site" then
		body=Q.greeting(k,f) or greeting[k] or B.greeting(k,f) or T.greeting(k) or G.greeting(k)
		Q.site(k,f,add)
		if contact(k) and not f.field then add("A Bird in the Hand - hear Seln's request.","offer") end
		if atBird(k) then
			add(f.handover and "Replay the recorded bird trials." or "Try the brass bird.","bird")
			if not f.joined then add("Why does Seln want a copy?","clinic") end
			add("What was Ves working on?","winch")
			if f.folded then add("Ask Ves about the mirror.","mirror") end
		end
		if f.field and f.perch and f.screen and not f.folded then add("Study the attendant's print.","print") end
		G.site(k,f,add)
		B.site(k,f,add)
		T.site(k,f,add)
		A.site(k,f,add)
		D.site(k,f,add)
	else
		body=book(k,id,f,add) or directions(p,k,id,add) or staff(k,id,f,add) or bird(p,k,id,f,add) or B.page(p,k,id,f,add)
			or T.page(p,k,id,f,add) or G.page(p,k,id,f,add) or Q.page(k,id,f,add)
			or A.page(k,id,f,add) or D.page(p,k,id,f,add)
	end
	if not body then return end
	if id=="rJoined" and f.joined then
		add("The Quiet Ward - Seln's last check.","qBook")
	end
	if f.bothWings and (id=="tFiled" or id=="kite") then add("Find the gallery model.","rNotes") end
	if id=="tPaired" and (k=="aisle" or k=="wall") and f.count and not f.joined then
		add("Set the impressions on this tray.","rPages")
	end
	if id~="book" then add("Field book and next step.","book") end
	if id~="map" then add("Directions and waypoints.","map") end
	if id~="site" then add("Continue here.","site") end
	return body,rows
end

return C
