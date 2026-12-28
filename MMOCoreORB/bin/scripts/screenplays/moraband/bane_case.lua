local R=require("screenplays.moraband.bane_rooms")
local Studies=require("screenplays.moraband.bane_studies")
local Witness=require("screenplays.moraband.bane_witness")
local C={}
-- Wide views and detail choices use the same readings on location and at the desk.
local views={
	A={"Standing threshold","Standing figure. A worn strip crosses the repairs inside the entrance. Short scratches end at the robbed mount.","Read the drag across the strip.","drag","Outer edges rounded. A fine drag runs inwards.","Inspect the socket."},
	B={"Kneeling threshold","The second mount casts a shadow over the last edge of the strip. Loose sand covers the centre.","Look under the second mount.","return","The overlap is reversed. The drag trails out into the Valley.","Examine loose sand."},
	C={"Paired rings","Two broken rings interrupt the crosshall. The columns repeat at equal intervals.","Align the breaks in the rings.","rings","The rings register the two tracings. Twin narrow scuffs continue beyond the hall.","Align the identical columns."},
	D={"Converging lines","Two ways round the throne and mounts meet above the long stair. Dust pools under two empty cases.","Trace both strips to the stair.","tracks","The same narrow strokes start down together. Follow the five figures to I.","Follow the dust."},
	E={"Five figures","The first, third and fifth plinths have shallow cuts. The figures face across the gallery.","Light the bases from one side.","bases","Three different versions of a saying. A faint register runs underneath.","Study the faces."},
	F={"Archive shelves","Six shelving bays surround a robbed case. Pecks recorded the shelving on two successive sweeps.","Compare the shelving bays.","bay","A succession strip in pieces. The collection sweep also shows a new rectangular gap.","Check the broken case."},
	G={"Stripped frames","Five frames have lost their contents. Repeated strokes hide under three lips. A polished strip continues past them.","Follow the rebates and floor strip.","frames","Three small cuts under the frames. The worn trail turns toward H.","Read the bare sockets."},
	H={"Vigil bench","Two rests on either side of the stone. Five little circles catch the light.","Trace the wear between rests.","rests","Two stopping places. One broad clamp and one narrow pin on Orla's replica.","Count the circles."},
	I={"Octagonal crossing","One broad skid runs down the short stair. Two narrow strokes cross the octagon.","Compare the paired strokes.","across","The scuffs turn toward G. The skid breaks at a single tread.","Take the wide skid."},
	J={"Displaced lid","An empty cavity. One edge of the lid is chipped.","Sight along the lever marks.","lid","One long gouge. No repeated foot scuffs. The vigil lies off the other gallery.","Examine the cavity."}
}
local survey="Ministry first sweep / "
function C.read(v)
	local f={guide=v.guide,revision=v.revision or "0",lead=v.lead}
	for k,x in pairs(views) do
		local src=v["photo"..k]
		f["photo"..k]=(src=="field" or src=="survey") and src
		f["detail"..k]=f["photo"..k] and v["detail"..k]==x[4] and x[4]
		f["here"..k]=v["here"..k]=="1"
	end
	Studies.read(f,v)
	Witness.read(f,v)
	return f
end
local function nextJob(f)
	if not f.caseTaken then return "contract","The Second Door - Reltha's offer" end
	if not f.route then return "doors","The Second Door" end
	if not f.bothStudies then
		if f.caption or (not f.instruction and f.lead=="cut") then return "cut","The Pilgrims' Cut" end
		return "many","The Last of the Many"
	end
	if not f.inventory then return "dust","Fresh Dust" end
	if not f.proof then return "witness","The Only Witness" end
	return "exhibit","Read the signed proof"
end
C.nextJob=nextJob
local function map(add,f)
	if not f.proof then
		add("Mark Reltha at the outpost.","site",{guide="desk"})
		add("Mark the Valley reader.","site",{guide="gate"})
		add("Remove my expedition marker.","site",{guide="off"})
	end
	return "Reltha (-1737, -669) has every view. Danger outside. Reader (-1353, -755). A (-1369, -740) or B (-1400, -746) leads to C. Through throne or six mounts to D. Descend to the turn.\n\nFive statues: E, archive F. Bare frames: G, vigil H. Both galleries meet at I. Short flight to J only. Leave by the long flight."
end
local function capture(f,k,live)
	local changes={["photo"..k]=f["photo"..k] or (live and "field" or "survey"),["detail"..k]=views[k][4]}
	if live then changes["here"..k]="1" end
	return changes
end
function C.hello(k,f)
	if k=="orla" then
		if f.proof=="pass" then return "My name is under the glass. Want to try the stranger's seat?" end
		if f.proof=="edit" then return "The board's in Methods. I can still lend it to you." end
		return "Six stones. If there's a seventh sheet it's office work. Get me the dispatch number."
	end
	return f.proof and "One more pair of hands. Shall I include yours?" or "PX-6. Six impressions received. Number of persons unspecified."
end
function C.page(k,id,f)
	local rows={}
	local function add(label,dest,changes) rows[#rows+1]={label,dest,changes} end
	local function done(text)
		if not text then return end
		if id~="site" then add("Back to the expedition.","site") end
		add("Close.","exit")
		return text,rows
	end
	if k=="bane" or k=="ct" then
		if id=="site" then return done("Tomb of Darth Bane / In My Own Hand\n"..map(add,f)) end
		return
	end
	local live=R.field(k)
	local crosshall=k=="C" and id=="fieldC"
	local station=(live or crosshall) and k or id:match("^view([A-J])$")
	local nextId,label=nextJob(f)
	if station and views[station] then
		local x=views[station]
		if crosshall or (live and id=="site") or (not live and id=="view"..station and f.caseTaken) then
			add(x[3],"taken"..station,capture(f,station,live or crosshall))
			add(x[6],"miss"..station)
			return done(((live or crosshall) and "Field / " or survey)..station.." - "..x[1].."\n\n"..x[2])
		end
	end
	local saved=id:match("^taken([A-J])$")
	if saved and f["detail"..saved] and (not live or saved==k) then
		if not live then
			add("Continue - "..label,nextId)
			if f.route and not f.bothStudies then add("Switch investigations.","site") end
			if f.caseTaken then add("Another survey view.","survey") end
		end
		return done(views[saved][1].." / "..views[saved][5]..(live and "\n\nSaved. Open the case at C or speak to Reltha at the outpost." or "\n\nReading saved."))
	end
	local missed=id:match("^miss([A-J])$")
	if missed and (not live or missed==k) then
		if not live then add("Look again.",k=="C" and missed=="C" and "fieldC" or "view"..missed) end
		return done("That mark stops here. Look for a detail you can compare with the next view.")
	end
	if live then return end
	if id=="site" then
		add(label,nextId)
		if f.route and not f.bothStudies and not f.caption and not f.instruction then
			if nextId=="many" then add("The Pilgrims' Cut","cut",{lead="cut"})
			else add("The Last of the Many","many",{lead="many"}) end
		end
		if f.caseTaken then add("Survey - first sweep, A to J","survey") end
		if k=="C" then add("Inspect C here.","fieldC") end
		add("Directions and waypoint.","map")
		add("Speak to the expedition staff.","staff")
		if f.hereH or f.hereJ then add("My field notes.","notes") end
		local text="In My Own Hand / Six impressions in different hands. Each begins 'I saw'. The packing list says seven sheets.\n\nOne reading: 'I saw Bane stand alone when the Many fell.'"
		if f.proof then text="Reltha / Room for six. I left a space in front for the reader."
		elseif f.route then text="Reltha / We know the route. I want to know what they carried away.\n\nHall report: "..(f.caption and "filed" or "open").."    Pilgrims: "..(f.instruction and "filed" or "open") end
		return done(text)
	elseif id=="contract" and not f.caseTaken then
		add("Take the case. Open the tracings.","doors",{caseTaken="1",guide=f.guide or (k=="reltha" and "desk" or "gate")})
		return done("Reltha / How many people saw Darth Bane standing at the end of the old Order? I need to know how big a case to order. They've sent me six witnesses.\n\nTomorrow's label reads 'Six witnesses to the fall of the Many.' Check both entrances. 7,500 credits for the route, 75,000 for the expedition. All views are available here.")
	elseif id=="map" then return done(map(add,f))
	elseif id=="survey" and f.caseTaken then
		for n=65,74 do
			local t=string.char(n)
			add(t.." - "..views[t][1]..(f["here"..t] and " / field" or f["detail"..t] and " / saved" or ""),"view"..t)
		end
		return done("First sweep. Choose a wide view and examine a detail. Saved field observations remain in the case.")
	elseif id=="staff" then
		add("Orla Dask - Ministry copyist","orlaTalk")
		add("PX-6 - registration droid","pecksTalk")
		if f.dispatch and not f.inventory then add("Call Brell about dispatch 47.","editor") end
		local text="Reltha / There's a difference between a sheet and a witness."
		if f.roll=="here" then text=text.." We counted voices here once."
		elseif f.roll=="quiet" then text=text.." I'll give you the paper record first." end
		if f.ending=="seal" then text=text.." I remember how to find a file under a worker's name."
		elseif f.ending=="release" then text=text.." I remember why the cutters needed a copy." end
		return done(text)
	elseif id=="orlaTalk" then
		if f.dispatch and not f.inventory then add("Ask about sheet seven.","packer") end
		return done(f.proof and "Orla / Turn the light sideways before you press. That little shadow is the shallow stroke everyone loses." or f.dispatch and "Orla / The seventh sheet was my test." or C.hello("orla",f))
	elseif id=="pecksTalk" then
		if f.proof then add("Count my hand.","hands") end
		return done(C.hello("pecks",f))
	elseif id=="hands" and f.proof then return done("Pecks / Added one hand to the count. Eyewitness total unchanged.")
	elseif id=="notes" then
		return done((f.hereH and "H / A second, smaller droid in the measuring tab. Pecks: 'One unit. One reflection. Please do not requisition a second charger.'\n\n" or "")..(f.hereJ and "J / Looking back, the octagon frames the crossing and hides both side rooms. Reltha added your reverse view." or ""))
	end
	return done(Studies.page(id,f,add) or Witness.page(id,f,add))
end
return C
