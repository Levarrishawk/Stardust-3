-- The eight spokes belong to Pip's scale model. Store positions in front coordinates.
local H={}
local rims={
	{"inner","zero",0,"F. Set the pointer on the doubled cut itself."},
	{"middle","middle",2,"G. Count clockwise from zero. One, two."},
	{"outer","outer",5,"H. Count back from zero. Seven, six, five."}
}
local function read(n,rear)
	return rear and (8-n)%8 or n
end

local function loose(f)
	for _,r in ipairs(rims) do
		if tonumber(f["dial_"..r[1]])~=r[3] then return r end
	end
end

function H.fits(f)
	return f.burial and f.zero and f.middle and f.outer and not f.rear and not loose(f)
end

local function dial(f,add,r)
	local name=r[1]
	for i=0,7 do
		local front=read(i,f.rear)
		add("Set "..name.." to "..i..(i==0 and " (double cut)." or "."),"dial"..i,{["dial_"..name]=tostring(front)})
	end
	add("Keep the pointer where it is.","model")
	return "The "..name.." hoop. "..(f.rear and "Back scale. Zero at the top, numbers clockwise. A turn here reads in reverse from the front." or
		"Front scale. Zero at the top. One to seven run clockwise.").."\n\n"..r[4]
end

local function model(f,id,add)
	if f.indexed then
		return "One cut, Comet. Two, Wing. Three, Eye. Pip kept the order in the folio.\n\n"..
			(f.catch and "Pip: Your sketch from J gives me a cord for each window. Comet high, Wing in the middle, Eye low." or
			"Bray: There must be a second set of those marks somewhere. Have a look in the barred rooms.")
	end
	local complete=f.zero and f.middle and f.outer
	local wrong=loose(f)
	local description=f.rear and "Rear view. Read clockwise from the back." or "Front view. Read clockwise from the double cut."
	local values={}
	for _,r in ipairs(rims) do
		local name,found=r[1],f[r[2]]
		if id=="set_"..name and found then return dial(f,add,r) end
		local n=tonumber(f["dial_"..name])
		values[#values+1]=name.." "..(n and tostring(read(n,f.rear)) or "-")
		if found then add("Adjust the "..name.." pointer.","set_"..name) end
	end
	add(f.rear and "Walk around to the front." or "Look from behind.","flip",{rear=f.rear and "" or "1"})
	if complete then
		if H.fits(f) then add("Test and record the setting for 200 credits.","windows",{indexed="1"})
		else add("Test the three pointers.","slip") end
	end
	if id=="slip" then
		description=f.rear and "Pip: You're looking at the backs of the shutters. Come round to the front." or
			(wrong and "Pip: The "..wrong[1].." rim slips. I'll leave the others alone." or description)
	elseif id=="resetDials" then
		add("Yes, clear the pointers.","model",{dial_inner="",dial_middle="",dial_outer="",rear=""})
		add("Keep this setting.","model")
		return "Return the model to the front and clear all three settings? Your rubbings stay in the folio."
	end
	if id=="count" then
		if f.rear then description="Pip: Turn the model round before counting."
		elseif wrong and f[wrong[2]] then
			description="Pip: "..wrong[4]
			add("Let Pip set that pointer.","model",{["dial_"..wrong[1]]=tostring(wrong[3])})
		elseif not wrong then description="Pip: Three pointers seated. Try the windows."
		else description="Pip: I need the next rubbing. "..H.next(f) end
	else add("Show me one step.","count") end
	add("Start the model again.","resetDials")
	return description.."\n"..table.concat(values,", ")..".\n\n"..(complete and "Use the three rubbings. Test from the front." or H.next(f))
end

function H.next(f)
	if not f.zero then return "F. Face into the tomb at B. Turn left to the floor rings." end
	if not f.middle then return "G. Take the stair down from F to the gilded row." end
	if not f.outer then return "H. Continue past the gilded row to the near edge of the collapse." end
	return "B. Set the three pointers on Pip's model by the orrery."
end

function H.page(k,id,f,add)
	if k=="rings" then
		if f.zero then return "F. The doubled cuts agree on all three rims. The inner pointer sits at zero. Pip numbers the other seven spokes clockwise." end
		add("Align the three double cuts. Put the inner pointer there.","zeroed",{zero="1"})
		add("Start with the largest stud on each rim.","stud")
		return (id=="stud" and "The studs point three different ways. Vessa: Somebody liked big studs. Look at the edges instead." or
			"Bray: Three rings and eight places to start. I made it eight different skies.").."\n\nOn the tracing, one spoke crosses two fine cuts in each rim. Pip calls the common start zero."
	elseif k=="strip" then
		if f.middle then return "G. The strip fits the middle hoop. With the shaded edge down the arrow runs two spokes clockwise from the double cut." end
		if id=="reverseStrip" or id=="wrongRim" then
			add("Match the shaded edge to the middle hoop.","middleFit",{middle="1"})
			add("Use the wide outer band.","wrongRim")
			return (id=="wrongRim" and "The wide groove leaves daylight along the edge. " or "")..
				"The rubbing shows a reused border. On the hidden face an arrow starts at the double cut and runs two spokes clockwise. The shaded edge has the width of the middle hoop."
		end
		add("Turn the rubbing over.","reverseStrip")
		return "One edging strip on the gilded cases has been cut down. Half a dedication runs off the end. The paper is black on both sides."
	elseif k=="fall" then
		add("Back to the rings.","route")
		if f.outer then return "H. The outer pointer lies three spokes anticlockwise from zero on the front. The back reads three. The break rules out a second join." end
		if id=="join" or id=="backReading" then
			add("Record three spokes anticlockwise on the front.","outerFit",{outer="1"})
			add("Record three clockwise as seen from behind.","backReading")
			return (id=="backReading" and "Pip: Your number is legible. So is the maker's name, backwards.\n\n" or "")..
				"The bevel fits the outer hoop. On the back the witness mark lies three spokes clockwise from zero. On the face the same mark is three spokes to the left."
		end
		add("Fit the torn ends, keeping the bevel on one side.","join")
		add("Match the two smooth edges.","longStrip")
		return id=="longStrip" and "A neat join, with a ragged end sticking out at either side. The bevel changes sides halfway." or
			"Two pieces lie just short of the rockfall. Each has one torn end and a bevel along its length. Vessa has casts of both. There's no way through."
	elseif (k=="pip" or k=="table") and f.burial then
		return model(f,id,add)
	end
end
return H
