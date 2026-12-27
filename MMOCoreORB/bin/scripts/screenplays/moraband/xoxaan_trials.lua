-- The original exercise and the later fittings can be examined before Seln hires a visitor.
local T={}
local ring={casts=true,handCast=true,archCast=true,cupCast=true}
local function station(k) return k=="bench" or k=="bays" or ring[k] end
local function ready(f) return f.folded and f.exercise and f.fittings and f.faces end
local function both(f) return f.mould and f.relay end

function T.valid(k,f,flag)
	if flag=="paired" then return both(f) end
	if flag=="sequence" then return station(k) and ready(f) end
	if k=="bench" then
		if flag=="mould" or flag=="mirrorSet" then return true end
		if flag=="motion" then return f.mirrorSet end
		if flag=="exercise" then return f.motion and f.mould end
	elseif k=="bays" then
		if flag=="strip" or flag=="clasp" or flag=="escortNote" then return true end
		if flag=="fittings" then return f.strip and f.clasp and f.escortNote end
	elseif ring[k] then
		if flag=="reflection" or flag=="arch" or flag=="issue" then return true end
		if flag=="faces" then return f.reflection and f.arch and f.issue end
	end
	return false
end

local greetings={
	bench="06  /  Three work surfaces. On the nearest, a paper bird curls up at the edges. A mirror copied from the drawing lies face down beside a clay mould in a nest of shavings.",
	bays="07  /  Six high-sided bays. Ves has taken impressions of the fittings and hung them from a little bar. The seventh thing on the bar is a clay disc with a hole for a cord.",
	casts="08  /  Ten slabs stand in a ring. One comes up short. Seln has laid out all ten transfers here. Cases beside the ring mark three faces where the cuts still have an edge.",
	handCast="08  /  A hand holds a mirror on the nearest slab. A lighter line cuts through the thumb. A folder here holds copies of the rest of the ring.",
	archCast="08  /  A bird above a barred arch. In the light of the field lamp the bars cast a second set of shadows. The field tray index is tucked under the lid.",
	cupCast="08  /  A cup. A hand. The same cup again. There are more hands beneath the ledge. Copies of the other faces lie alongside."
}
function T.greeting(k) return greetings[k] end

function T.exit(k)
	if k=="bench" then return "06  /  Return past the stand to the basin in 02. The long passage leads to the six bays in 07. The side passage goes directly to the ring in 08." end
	if k=="bays" then return "07  /  Leave by the broad passage near the case for the workroom in 06. Go between the last bays for the slab ring in 08." end
	if ring[k] then return "08  /  Follow the outer walk to the workroom shortcut in 06 or the six bays in 07. The third passage leads through gallery 09 to the basin in 02 or the dry well in 05." end
end

local function nextTrial(f)
	if f.sequence then return "The reconstruction is filed. Seln has paid 250 credits. You can still try the old settings at the workroom bench." end
	if f.exercise and f.fittings and f.faces then
		if f.folded then return "All three sheets are here. At any case in 06, 07 or 08, put the changes in order and explain what a successful exercise meant." end
		return "All three sheets are here. Try the brass bird with Seln by the basin in 02 to make sense of them."
	end
	local steps={}
	if not f.exercise then
		steps[#steps+1]=f.motion and (f.mould and "06  /  File the old setting." or "06  /  Lift the mould.") or
			(f.mirrorSet and "06  /  Try the light setting." or "06  /  Fit the paper bird.")
	end
	if not f.fittings then
		steps[#steps+1]=not f.strip and "07  /  Test the strip." or not f.clasp and "07  /  Try the loop."
			or not f.escortNote and "07  /  Turn the token over." or "07  /  Explain the fittings."
	end
	if not f.faces then
		local missing={}
		if not f.reflection then missing[#missing+1]="mirror" end
		if not f.arch then missing[#missing+1]="arch" end
		if not f.issue then missing[#missing+1]="cup" end
		steps[#steps+1]=#missing==0 and "08  /  Collate the transfers." or "08  /  Copy the "..table.concat(missing,", ").."."
	end
	return "Left from the basin in 02. Take the rooms in any order.\n"..table.concat(steps,"\n")
end

local function join(k,f,add)
	if station(k) and ready(f) and not f.sequence then add("Place the three changes in order.","tOrder") end
end

local function match(f,add)
	if both(f) then add(f.paired and "Review the two kite marks." or "Compare the two kite marks.","tMarks") end
end

function T.site(k,f,add)
	if k=="bench" then
		add("Fit the paper bird to the slots.","tFit")
		if f.mirrorSet then add("Try the exercise again.","tSeat") end
		add("Lift the mould out of its packing.","tMould",not f.mould and "mould" or nil)
		if f.mould and f.motion then add("Compare the mould with the mechanism.","tExercise",not f.exercise and "exercise" or nil) end
	elseif k=="bays" then
		add("Lay the iron strip over the old slots.","tFitStrip")
		add("Test the arm loop.","tLoop")
		add("Examine the clay token.","tToken")
		add("Compare all six bays.","tSix")
		if f.strip and f.clasp and f.escortNote then add("What do the three fittings establish?","tCustody") end
	elseif ring[k] then
		local near=({handCast="reflection",archCast="arch",cupCast="issue"})[k]
		if near then add("Copy the nearest face.","t_"..near,not f[near] and near or nil) end
		add("Read the three surviving scenes.","tTray")
		add("Examine the other seven surfaces.","tIndex")
		if f.reflection and f.arch and f.issue then add("Collate the three transfers.","tFaces",not f.faces and "faces" or nil) end
	end
	join(k,f,add)
end

local function bench(p,k,id,f,add)
	if k~="bench" then return end
	if id=="tFit" then
		add("Match the torn edges of the two sheets.","tEdges")
		local order=readScreenPlayData(p,"MorabandRepository","escort")
		if order=="mount" or order=="rule" then add("Use Q6-M's survey scale.","tScale") end
		return "Two slots, one under either foot. The paper bird seems too broad. The two halves of the drawing have been mounted with a gap between them."
	end
	if id=="tEdges" or id=="tScale" or id=="tAttendant" then
		add("Turn the mirror towards the attendant.","tAttendant")
		add("Angle it towards the seated figure.","tSeat",not f.mirrorSet and "mirrorSet" or nil)
		if id=="tAttendant" then return "The attendant gets a fine view of a sleeve. The seated figure can see only the frame. A thumb has polished the other end of the pivot." end
		local how=id=="tScale" and "Q6-M's rule puts both copies at the same scale." or "You butt the two torn edges together. The fibres interlock."
		return how.." The feet fit the slots. The little notches run up to the free hand. Which way should the mirror face?"
	end
	if id=="tSeat" and f.mirrorSet then
		add("Take the seat. Use the lightest setting.","tLight")
		add("Direct Ves on the field recording.","tVes")
		add("Start with the heaviest weight.","tHeavy")
		return "Both wingtips appear in the glass. With one hand on the perch you can still reach the notched weight with the other. A little arrow on the oldest drawing starts beside the smallest notch."
	end
	if id=="tHeavy" then
		add("Try the lightest notch.","tLight")
		return "The spring bows. The arrow is under your thumb now. There is no higher notch to move to."
	end
	if id=="tLight" or id=="tVes" then
		local ves=id=="tVes"
		add(ves and "Ves, start light. Close the perch." or "Press the perch and watch the mirror.",ves and "tVesUp" or "tUp")
		return ves and "Recording  /  Ves props the mirror against his case. 'Tell me where to put my hand. I'll do the rest.'" or
			"The smallest notch is smooth. The wings rest just inside the rim of the mirror."
	end
	if id=="tUp" or id=="tVesUp" then
		add(id=="tVesUp" and "Have Ves go up one notch." or "Move the weight up one notch.","tNotch",not f.motion and "motion" or nil)
		return id=="tVesUp" and "Recording  /  Two wings rise. Ves holds up his free hand. 'Nobody's come round the screen. Shall I change it myself?'" or
			"A single click. Both wings rise in the glass. Your free hand can change the setting without help."
	end
	if id=="tNotch" or id=="tMould" then
		if f.mould and f.motion then add("Compare the mould with the mechanism.","tExercise",not f.exercise and "exercise" or nil)
		elseif not f.motion then add("Try the old settings.","tFit")
		else add("Lift the mould and turn it over.","tMould","mould") end
		if id=="tNotch" then return "The next squeeze takes more effort. The wings still rise together. A groove on the mould follows the full travel of the weight." end
		match(f,add)
		return "On the reverse, a kite with a crooked tail. A nick halfway down and a loop of string drawn twice.\n\n'I can do both wings now.'\n\n"..
			(f.paired and "Seln  /  I had that down as a maker's mark." or "Seln  /  A maker boasting about the hinge, perhaps?")
	end
	if id=="tExercise" then
		join(k,f,add)
		return "The mould leaves a clear track for the weight. In the earliest drawing the seated person can see both wings, choose the next setting and try again. Ves turns the mirror round on the field copy."
	end
end

local function fittings(p,k,id,f,add)
	if k~="bays" then return end
	if id=="tSix" then
		for i=1,6 do add("Bay "..i..".","tBay"..i) end
		return "All six impressions face the corridor. Ves has taken a rubbing of the same corner each time. Only the third still has its pin."
	end
	local n=tonumber(id:match("^tBay([1-6])$"))
	if n then
		add("Check another bay.","tSix")
		return ({
			"The first frame has lost both feet. Two long slots run beneath the rust.",
			"A pad of woven fibre once lay under this loop. Its weave survives on the buckle.",
			"The pin still turns in the third bay. The head of it faces the passage.",
			"A second hole beside the first. A repairer moved the hinge a finger's width.",
			"The loop is missing. A little tongue of iron remains in the wood.",
			"Six shallow trays in the wall. The last contains the broken half of a clay disc."
		})[n]
	end
	if id=="tFitStrip" or id=="tFile" then
		add("Try to change the setting from the seat.","tLocked",not f.strip and "strip" or nil)
		if CreatureObject(p):hasSkill("crafting_artisan_novice") then add("Artisan - check the tool marks.","tFile") end
		return id=="tFile" and "The file ran across the old notches. A burr catches on the side away from the seat. The flat of the pin is outside." or
			"The iron strip spans both slots. Its teeth fit the cuts in the third bay. Lay it over the copy of the early frame. A pin sticks out through the cloth."
	end
	if id=="tLoop" then
		add("Try it as an arm support.","tPad")
		add("Try the guard's hasp.","tClasp",not f.clasp and "clasp" or nil)
		return "A padded loop, with a polished eye at the end. The impression of the guard's belt has an empty catch."
	end
	if id=="tPad" then
		add("Compare the eye with the belt hasp.","tClasp",not f.clasp and "clasp" or nil)
		return "It takes the weight of an arm very well. A padded loop alone tells you little about who was free to leave."
	end
	if id=="tToken" then
		add("Turn the movement token over.","tEscort",not f.escortNote and "escortNote" or nil)
		return "A barred arch stamped deep in the clay. Beneath it, three small holes in a triangle. The cord has worn through one side."
	end
	if id=="tLocked" or id=="tClasp" or id=="tEscort" then
		if not f.strip then add("Test the strip.","tFitStrip") end
		if not f.clasp then add("Examine the padded loop.","tLoop") end
		if not f.escortNote then add("Look at the clay disc.","tToken") end
		if f.strip and f.clasp and f.escortNote then add("What do the three fittings establish?","tCustody") end
		if id=="tLocked" then return "The free hand meets iron. Ves withdraws the pin from outside the screen and the weight slides again. The seated person has lost control of the setting." end
		if id=="tClasp" then return "The guard's hasp fits the eye exactly. Closed, it holds the loop against the frame. It would also have been possible to leave it open." end
		return "Reverse of movement token  /  'Remain under escort until returned to the ward.' The holes match the three fastening points on the outer face of the frame.\n\nOn the field circuit Seln turns her demonstration card face down."
	end
	if id=="tCustody" or id=="tLoopOnly" then
		add("The loop alone proves imprisonment.","tLoopOnly")
		add("The outside pin, hasp and escort order show custody.","tHeld",not f.fittings and "fittings" or nil)
		return id=="tLoopOnly" and "Ves rests his elbow in the open loop. 'Useful little thing. What do the people on the other side of the cloth have?'" or
			"One fitting can support an arm. Taken together, what do the three pieces tell you about the people brought into the bays?"
	end
	if id=="tHeld" then
		join(k,f,add)
		return "The change of setting, the fastening and the order to move were all in someone else's hands. By the time these fittings were in use the people in the bays were under guard."
	end
end

local scenes={
	reflection="Mirror  /  The seated figure chooses the next notch. The thumb survives under the edge of a later fixing. The hand was already there when the iron went on.",
	arch="Barred arch  /  'Both wings witnessed. Hold for the next series.' Three small holes form a triangle beneath the arch. A line from the clerk's mark leads back into a bay.",
	issue="Cup and hand  /  One person's mark repeats beside different issues. A grip is measured before and after each. A folded bird has been struck through. The same mark occurs again on the next round."
}
local other={
	"Two finishes show at the break. The lower coat takes the line of the mirror. The iron fixing cuts through it. The upper coat laps over the cut.",
	"Blank. A straightedge still fits the entire face.",
	"An oblong of clean stone. The little plugs have gone with the plate.",
	"Only the hem of a robe remains. The rest has worn flat.",
	"The hollow once held a cup. A chip of glaze sits too deep to prise out.",
	"A shallow groove runs out to the drain. Somebody has stopped the end with a bit of clay.",
	"Ves has labelled this one 'Undeciphered'. On the back he has written 'Probably upside down'."
}
local function casts(p,k,id,f,add)
	if not ring[k] then return end
	if id=="tIndex" then
		for i=1,7 do add(i==1 and "The broken slab." or "Surface "..(i+3)..".","tOther"..i) end
		add("Return to the three scenes.","tTray")
		return "Ten slabs. Three have readable scenes. Go round the ring from the broken edge or work from the copies at the tray. Numbers are Ves's, in chalk on the wrappers."
	end
	local n=tonumber(id:match("^tOther([1-7])$"))
	if n then
		add("Read another surface.","tIndex")
		add("Compare the scenes.","tTray")
		return other[n]
	end
	local name=id:match("^t_(%a+)$")
	if id=="tTray" or scenes[name] or id=="tDose" then
		for _,r in ipairs({{"reflection","Hand and mirror"},{"arch","Bird and barred arch"},{"issue","Cup and hand"}}) do
			local flag=r[1]
			if flag~=name then add(r[2]..(f[flag] and " - read again." or " - copy."),"t_"..flag,not f[flag] and flag or nil) end
		end
		if f.issue then add("Which preparation worked?","tDose") end
		if f.reflection and f.arch and f.issue then add("Collate the three transfers.","tFaces",not f.faces and "faces" or nil) end
		if id=="tDose" then return "Seln  /  I have a row of cups, a row of hands and no way to say what was in any cup. We know they kept measuring." end
		return scenes[name] or "The same wing appears on three faces. The mirror, the arch and the cup each have a separate transfer. Take them in any order."
	end
	if id=="tFaces" then
		join(k,f,add)
		return "The hand predates the fixing. The instruction under the arch keeps a witness's success on the books. The cup lists follow the same person through repeated tests. No preparation survives."
	end
end

local function sequence(k,id,f,add)
	if not station(k) or not ready(f) then return end
	if id=="tFiled" and f.sequence then
		match(f,add)
		if not f.relay then add("Find the other wing.","tRight") end
		return "Seln leaves the card face down.\n\n'They drew the bird very well. I took that rather personally. I thought whoever made the drawing must have cared for the person holding it.'"
	end
	if f.sequence then return end
	if id=="tOrder" or id=="tIronFirst" or id=="tCupFirst" then
		add("Start with the locking strip.","tIronFirst")
		add("Start with the cup lists.","tCupFirst")
		add("Start with the mould and the adjustable weight.","tOld")
		if id=="tIronFirst" then return "The fixing cuts through the thumb in the early scene. Something had to be there for the cut to spoil." end
		if id=="tCupFirst" then return "One of the lists is impressed in the upper finish. Look at the edge of the broken slab. The lower finish already bears the mirror." end
		return "Lay three sheets on the light. Seln has left the dates blank. Which arrangement belongs on the bottom?"
	end
	if id=="tOld" or id=="tLists" then
		add("Lay down the trial faces before the strip.","tLists")
		add("Fit the strip, then lay the trial faces over it.","tExplain")
		return id=="tLists" and "The finish carrying the lists runs into a hole made for the strip. Put the cutting before the plaster." or
			"The person holding the bird can choose the setting and see the result. What covers the slots next?"
	end
	if id=="tExplain" or id=="tReleased" or id=="tPunishment" then
		add("They released the recovered patients.","tReleased")
		add("Every treatment here was a punishment.","tPunishment")
		add("A practice device came to select captives for repeated trials.","tFiled","sequence")
		if id=="tReleased" then return "Seln follows the line from the clerk's entry with her thumbnail. It turns back into a bay. 'Hold for the next series.' What did a witness's mark buy them?" end
		if id=="tPunishment" then return "Seln shows you the older surface under the hasp. 'That person could choose a weight. We have no orders for that room from their time.'" end
		return "The exercise comes first. The strip takes the choice away. The later faces show what happened when somebody witnessed both wings rise. What can Seln put in the report?"
	end
end

local notes={
	{"exercise","The early setting","The seated person could see both wings in the mirror and adjust the resistance with a free hand."},
	{"mould","The back of the mould","A kite with a nick in the tail and a second loop of string.\n\n'I can do both wings now.'"},
	{"strip","The locking strip","An iron strip covers the slots. Only the person outside the screen can change the weight."},
	{"clasp","The padded loop","It supports an arm. It can also be locked with a guard's hasp."},
	{"escortNote","The movement token","'Remain under escort until returned to the ward.' Three holes below the barred arch."},
	{"reflection","Mirror face",scenes.reflection},
	{"arch","Arch face",scenes.arch},
	{"issue","Cup face",scenes.issue},
	{"sequence","Seln's finding","A device used for practice was later used to select captives for repeated trials. The sheets say nothing about the success of any preparation."}
}

function T.page(p,k,id,f,add)
	if id=="tFolder" then
		join(k,f,add)
		match(f,add)
		for _,row in ipairs(notes) do
			if f[row[1]] then add(row[2]..".","sheet_"..row[1]) end
		end
		if f.folded and not f.relay then add("Find the ward.","tRight") end
		return nextTrial(f)
	end
	if id=="tRight" then return "From the slabs in 08, take the passage to the raised gallery in 09, cross to the dry well in 05 and go into the ward in 04. Or return through 06 to the basin and take the other side to 03." end
	if id=="tLeft" then
		add("Review the left wing sheets.","tFolder")
		return "Go from the well in 05 through the raised gallery in 09 to the slab ring in 08. Continue to the bays in 07 or take the shortcut to the workroom in 06. You can also reach 06 directly from the basin."
	end
	if id=="tMarks" and both(f) then
		add("Turn the field copy of the mould over.","tPaired",not f.paired and "paired" or nil)
		return "The kite under the far bed leans away from the one on the mould. Ves holds the two sheets up to the lamp. 'Remember which side took the impression.'"
	end
	if id=="tPaired" and both(f) and f.paired then
		return "The nick halfway down each tail coincides. So does the extra loop where the string meets the frame. The same hand seems to have drawn both.\n\nUnder the bed  /  'Wait till he's gone.'\nOn the mould  /  'I can do both wings now.'"
	end
	if id:sub(1,6)=="sheet_" then
		for _,row in ipairs(notes) do
			if id=="sheet_"..row[1] and f[row[1]] then
				add("Review the other sheets.","tFolder")
				return row[3]
			end
		end
	end
	return bench(p,k,id,f,add) or fittings(p,k,id,f,add) or casts(p,k,id,f,add) or sequence(k,id,f,add)
end

return T
