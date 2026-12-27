-- Pip's backlit table is shared by radio. The two physical inspections stay at D and E.
local D=require("screenplays.moraband.sadow_studies")
local C={}
local guess={
	course="A course for a ship.",
	rite="A ceremony.",
	open="Too little evidence."
}
local findings={
	memorial="A memorial is possible.",
	burial="We cannot exclude a burial."
}
local function ready(f)
	return f.copies and f.sheets and f.register and f.lid
end

local function nextStep(f)
	if f.burial then return D.status(f) end
	if not f.copies then return "Ivo Rusk is waiting on the expedition channel." end
	if not f.sheets then
		if f.pair then return "Give Ivo a first guess. You can change it in the folio." end
		if f.lift1 and f.lift2 and f.lift3 then return "Tell Pip which two points stayed put." end
		return "Use Pip's folio on any expedition set. Lift each of the three sheets."
	end
	if not f.register then return "Match the copies at D. Go down past the orrery and between the empty pools to the broken tripod." end
	if not f.lid then return "Read the bed of the lid at E. The survey case is past the tripod at the foot of the stone." end
	return "Give Bray your reading over this set. He wants to know what survived."
end

local entry="The reader is at -1495, -659. Enter near -1503, -664. Watch for wildlife."
local inward="Pass the rings at B. Go straight down the next stair and stay between the dry pools at C. The tripod with a broken fin is D. Beyond it lies the displaced lid at E."
local function route(k)
	local side=D.route(k)
	if side then return side end
	if k=="bray" then return "Take the Valley descent. "..entry.."\n\nVessa is inside at A. The first stair leads to Pip at the orrery." end
	if k=="sadow" then return "Follow the court towards the stone likeness. "..entry.."\n\nVessa is inside at A. Go straight down to Pip at B." end
	if k=="map" or k=="stone" then
		return "At the back wall, look towards the entrance. The lid case is at the near end of the stone. The Star Map viewer stands to the left of the tripod from here.\n\nTo leave, go between the dry pools, up to the orrery and up the next stair to Vessa."
	end
	return (k=="desk" or k=="vessa") and "Go down the first stair to Pip. "..inward.."\n\nThe door out is behind Vessa." or
		inward.."\n\nThe right passage loops to the map through the barred bays. The left ends in rubble. To leave, climb to Vessa at A."
end

local function bray(f)
	if f.annotation=="funeral" then return "Bray: I kept your title, A Funerary Sky. Tell me, could you hold a funeral without the dead?" end
	if f.annotation=="uncertain" then return "Bray: 'Purpose unknown.' Thank you for leaving me room to change my mind." end
	return "Bray: A tomb can be ready long before the man is. If Sadow came back to use it, he's left us precious little to go on."
end

local greetings={
	desk="Three lamps in a row. Vessa has sewn a fresh piece of velvet into the lid of the case for the lenses.",
	table="The great rings stand still. Pip's little table has a light under it and three clear slots on top.",
	map="Two fins still reach up around the stone globe. The third ends in a ragged stump.",
	stone="The lid overhangs one side. Grit fills the strip left bare on the other.",
	sadow="The chart on the wall is still here. The field channel carries a call from a ship at the outpost."
}
function C.hello(k,f)
	local greeting=D.greeting(k,f)
	if greeting then return greeting end
	if k=="bray" then return bray(f) end
	if k=="vessa" then
		if f.sent then return "The pilot asked for a print without my elbow in it. Pip insists that makes four versions." end
		if f.rise and not f.caption then return "Keep your eye on the shutters this time. Who puts them back?" end
		if f.caption then return "I kept your wording. There's just room for it under the drawing of the fourth bay." end
		if f.burial then return "I put your reading beside the photograph. Saves Bray having to tell people where to look." end
		return "Mind your sleeve. That lens took me half the morning. Have you met the pilot hired to follow five stars?"
	end
	if k=="pip" then
		if f.sent then return "The navigator has withdrawn her request to combine the originals." end
		if f.indexed and f.catch then return "Comet, Wing, Eye. I can now put a cord to every window." end
		if f.burial then return "Report on file. All originals retained. The captain has requested that I continue to retain them." end
		return "Three correct copies supplied. Request for one correct copy remains open."
	end
	return greetings[k] or D.hello(k)
end

local sheets={
	{"One","the lowest light at the foot","the middle and upper lights"},
	{"Two","the middle light at the bend","the low and upper lights"},
	{"Three","the upper light at the tip","the low and middle lights"}
}
local function folio(id,f,add)
	local lifted=tonumber(id:match("^lift(%d)$"))
	local text="Hold the stack to the light. Two white points sit wide apart, one at each edge. A crooked line of three smaller points climbs between them. The buyer calls it Sadow's Wake."
	if lifted then
		local q=sheets[lifted]
		text="Lift sheet "..q[1]..". You lose "..q[2]..". Both white points and "..q[3].." remain.\n\nPip slides the sheet back before each test."
	elseif id=="wrongPair" then
		text="Pip: That pair includes a light I can remove. Watch the edges when I lift a sheet."
	end
	for i,q in ipairs(sheets) do
		local mark="lift"..i
		local save=f.copies and not f[mark] and not f.sheets
		add("Lift sheet "..q[1]..(f[mark] and " again." or "."),mark,save and mark or nil)
	end
	if not f.copies then
		add("Ask Ivo about the copies.","call")
		return text.."\n\nPreview only. Ivo still has the working sheets."
	elseif f.sheets then
		add("Review my first guess.","guess")
	elseif f.pair then
		add("Give Ivo a first guess.","guess")
	elseif f.lift1 and f.lift2 and f.lift3 then
		add("The lowest and highest lights stay put.","wrongPair")
		add("Both white points at the edges stay put.","guess","pair")
		add("The bend and the white point on the left stay put.","wrongPair")
		text=text.."\n\nWhich two points never disappear?"
	else
		text=text.."\n\nLift all three, one at a time. Look for the two fixed points."
	end
	return text
end

local function align(id,f,add)
	if f.register then
		return "The V on each border meets the nick on the base of the broken fin. All three long strokes face the aisle. Pip kept the axis on a separate drawing."
	end
	if id=="registerView" or id=="photo" then
		add("Seat the three V-shaped cuts against the nick.","chip",not f.chip and "chip" or nil)
		add("Centre the stack on the stone globe.","globe")
		if id=="registerView" then add("Ask Vessa for the earlier photograph.","photo") end
		return id=="photo" and "Before a flake came off the base, a V-shaped nick divided the long guide stroke from the short one. You can still see the point of the V below the break." or
			"At D the viewer holds three working copies. Each border has a V-shaped cut. The broken fin has a nick near its base. Above it the globe is smooth."
	elseif id=="globe" then
		add("Try the edge instead.","registerView")
		return "The globe centres every copy. Turn them half a circle and it still fits. Vessa: Find me something that only fits one way."
	elseif f.chip then
		add("Turn sheet One over.","turned1")
		add("Turn sheet Two over.","turned2")
		add("Turn sheet Three over.","aligned","register")
		add("See the earlier photograph.","photo")
		local line=id=="turned1" and "Now only Two agrees. Vessa puts One back." or
			id=="turned2" and "Now only One agrees. Vessa puts Two back." or "The three cuts meet. One sheet was mounted face down."
		return line.."\n\nStone, One and Two have the long stroke toward the aisle, short toward the lid. Three shows short toward the aisle, long toward the lid."
	end
end

local function lid(id,f,add)
	if f.lid then return "The lever cut breaks through the old bed. Someone shifted a lid that had already been seated. Anything loose is long gone." end
	if id=="lidView" or id=="grit" then
		add("Follow the lever cut under the grit.","cut",not f.cut and "cut" or nil)
		add("Brush the top of the lid.","grit")
		return id=="grit" and "Wind has scoured the top clean. Vessa: Get the lamp down below the overhang. There's a groove in the bed." or
			"A pale band runs round the seat of the lid. A deep notch interrupts it beside the overhang. The opposite edge lies bare."
	elseif f.cut then
		add("The bed came first. Someone levered the lid aside.","compared","lid")
		add("They put the lid over an old cut.","oldCut")
		add("It's empty. No one was buried here.","empty")
		local hint=id=="oldCut" and "Bray: Then we'd find bedding in the bottom of the cut." or
			id=="empty" and "Bray: What would a thief have left you to measure?" or "Vessa tips the lamp. You can see right down to the bottom of the notch."
		return hint.."\n\nThe pale band breaks at both lips of the notch. Inside there's rough stone and no trace of bedding. What came first?"
	end
end

local answers={
	course="Ivo: I plotted it too. Then I counted the copies.",
	rite="Ivo: A ceremony? If they sell tickets, put me down for one.",
	open="Ivo: Good. Too many people have told me to point a ship that way and see."
}
local function report(id,f,add)
	if f.burial then
		add("See the three investigations.","studies")
		local note=f.burial=="memorial" and "Bray: A place to remember him. I'll put a question mark after it." or
			"Bray: There was room for a body. That's about as far as I'd go myself."
		return "Your report: "..findings[f.burial].."\n\n"..note.."\n\nIvo: Could anyone have seen all five lights at once?"..
			(id=="filed" and "\nBray: Try the orrery, the dry pools and the barred rooms. Pick any one to start. I'll pay for each result." or "")
	end
	if id=="answer" then
		add("A memorial is possible.","fileMemorial")
		add("We cannot exclude a burial.","fileBurial")
		return "Bray: I'll enter the copies against the broken fin and the lever cut against the displaced lid. How far would you go about the occupant?\n\nI'll preserve your wording."
	elseif id=="fileMemorial" or id=="fileBurial" then
		local value=id=="fileMemorial" and "memorial" or "burial"
		add("File this reading with Bray.","filed","burial",value)
		add("Change my wording.","answer")
		return "The copies fit the tripod. The lid was disturbed. The earlier contents are unknown.\n\n"..findings[value].."\n\nThis wording is permanent. Either conclusion pays 200 credits."
	end
	add("The sheets fit the tripod. The lid was pried up.","answer")
	add("The lid proves the tomb was always empty.","missing")
	add("A sealed tomb and a route we can fly.","missing")
	return id=="missing" and "Bray: A lever mark under the lid and three sheets in a stack. Which of those puts a man in his grave or gives you a course?" or
		"Bray: The collector wants a course. Our survey wants a burial. Give me two things you can show me with a lamp."
end

function C.page(k,id,f)
	local rows={}
	local function add(label,dest,flag,value)
		rows[#rows+1]={label,dest,flag,value}
	end
	local function back(text)
		if not text then return end
		add("Return to the expedition channel.","site")
		return text,rows
	end
	local function work(here)
		if not f.copies then add("A Tomb Without a Body - hear Ivo's call.","call")
		elseif not f.sheets then
			if f.pair then add("Give Ivo a first guess.","guess") end
			add("Separate the sheets on Pip's table.","stack")
		elseif ready(f) then add(f.burial and "Review my report." or "Tell Bray what survived.","report") end
		if k=="map" and (here or not f.register) then add(f.register and "Review the guide axis." or "Match the cuts at the broken fin.",f.chip and "chip" or "registerView") end
		if k=="stone" and (here or not f.lid) then add(f.lid and "Review the lid survey." or "Read the bed of the lid.",f.cut and "cut" or "lidView") end
	end
	if id=="site" then
		if f.burial then D.options(k,f,add) end
		work(true)
		if not f.burial then D.options(k,f,add) end
		if not f.copies or f.sheets then add(f.copies and "Open the three sheets." or "Preview the stack.","stack") end
		add("Consult the field notes.","notes")
		add("Who's on the expedition?","crew")
		add("Directions and the way out.","route")
		if not f.burial or D.trail(f) then
			add("Mark the tomb entrance.","marked","mark")
			if f.marked=="1" then add("Clear my Sadow marker.","unmarked","unmark") end
		end
		return C.hello(k,f).."\n\n"..nextStep(f),rows
	elseif id=="call" and not f.copies then
		add("Take Ivo's three copies.","taken","copies")
		add("Look at the stack first.","stack")
		return back("Ivo Rusk: I brought you the original.\nBray: You brought me three.\nIvo: Yes. Hold them up together.\n\nA collector hired me to fly the course he bought. Before I take anyone up, could somebody have seen all five stars at once?\n\nBray: Check the sheets against the tomb and tell me what survived. Ministry pay is 200 credits.")
	elseif id=="taken" and f.copies then
		add("Put them together.","stack")
		return back("Pip: The surveyor traced three sets of punched lines from the same face of the tripod. Each copy has its own margin. The buyer trimmed his print.\n\nIvo: He calls it Sadow's Wake. Help yourself to the light table.")
	elseif id=="stack" or id=="wrongPair" or id:match("^lift[123]$") then
		return back(folio(id,f,add))
	elseif id=="guess" and f.pair then
		for _,name in ipairs({"course","rite","open"}) do
			if name~=f.guess then add(guess[name],"noted","guess",name) end
		end
		local note=f.guess and "Your current note: "..guess[f.guess] or "Ivo: Two fixed points and three loose ones. What would you call it?"
		return back(note.."\n\nThis is a working guess. You can change it in the folio.")
	elseif id=="noted" and f.guess then
		work()
		return back(answers[f.guess].."\n\n"..nextStep(f))
	elseif k=="map" and (id=="registerView" or id=="photo" or id=="globe" or id=="chip" or id=="turned1" or id=="turned2" or id=="aligned") then
		if f.register then
			work()
			return back(align(id,f,add).."\n\n"..nextStep(f))
		end
		return back(align(id,f,add))
	elseif k=="stone" and (id=="lidView" or id=="grit" or id=="cut" or id=="oldCut" or id=="empty" or id=="compared") then
		if f.lid then
			work()
			return back(lid(id,f,add).."\n\n"..nextStep(f))
		end
		return back(lid(id,f,add))
	elseif ready(f) and (id=="report" or id=="missing" or id=="answer" or id=="fileMemorial" or id=="fileBurial" or id=="filed") then
		return back(report(id,f,add))
	elseif id=="notes" then
		if f.viewing and f.left and f.skyLine then add("Read my private note from the walk.","skyNote") end
		add("See the investigation drawings.","studies")
		local list={
			f.guess and "Working guess: "..guess[f.guess] or "The buyer's print shows five lights.",
			f.register and "D. Three copies aligned. Pip has the guide axis." or "D. Missing the edge of the broken fin.",
			f.lid and "E. A lever cut crosses the old bedding." or "E. The seat of the lid needs a close view."
		}
		if f.copies and not f.sheets then add("Work on the sheets.","stack") end
		if f.pair then add("Change the working guess.","guess") end
		if ready(f) then add(f.burial and "See the signed wording." or "Speak with Bray.","report") end
		return back(table.concat(list,"\n").."\n\n"..nextStep(f))
	elseif id=="crew" then
		add("Bray Terex, Ministry archaeologist.","bray")
		add("Ivo Rusk, charter navigator.","ivo")
		add("Vessa Tern, contract illuminator.","vessa")
		add("P7-F4, survey droid.","pip")
		return back("Bray takes reports at the outpost. Ivo is aboard ship. Vessa works the lamps at A. Pip keeps the plates at B. They all answer through these sets.")
	elseif id=="bray" then return back(bray(f))
	elseif id=="ivo" and f.sent then return back("Ivo: I lost the course commission. I kept my crew. The owner is paying us for the three photographs.")
	elseif id=="ivo" then return back("Ivo: He paid for a route. I get paid for a course survey. There's a crew in the back who'd quite like to get paid too.")
	elseif id=="vessa" then return back("Vessa: I lit a coronation once. They gave me a seat afterwards. First time I found out what colour the king was.")
	elseif id=="pip" then return back("Pip: The collector asked me for a copy without the edges. What is to keep the middle in?")
	elseif id=="marked" or id=="route" then return back(route(k))
	elseif id=="unmarked" then return back("The Sadow marker is off. The desk and the directions are still available.") end
	return back(D.page(k,id,f,add))
end
return C
