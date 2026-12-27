-- This End Up. A board stores the lift position and four digits, with 0
-- for an empty socket. The paid run and the practice skid have separate sheets.
local P={}
local places={"outer left","inner left","inner right","outer right"}
local function localSet(k) return k=="p4" or k=="gate" or k=="liner" end

function P.open(k,f,add)
	if localSet(k) then add(f.lifted and "This End Up - practice skid." or "This End Up - help P4-K.","pCase") end
end

local function layout(f)
	local extra=f.lifted
	local labels=extra and "1245" or "1235"
	local key=extra and "practiceSkid" or "skid"
	local value=f[key] or "c0000"
	local state,slots=value:match("^([curmbn])(%d%d%d%d)$")
	local seen={}
	if slots then
		for digit in slots:gmatch("[1-9]") do
			if seen[digit] or not labels:find(digit,1,true) then slots=nil break end
			seen[digit]=true
		end
	end
	if not slots then state,slots="c","0000" end
	return state,slots,labels,key
end
local function reading(slots)
	local a,b,c,d=slots:match("(.)(.)(.)(.)")
	local left,right=2*tonumber(a)+tonumber(b),tonumber(c)+2*tonumber(d)
	local report=left>right and "Left sinks." or right>left and "Right sinks." or "Level."
	return left==right and not slots:find("0",1,true),
		"Outer   Inner  |  Inner   Outer\n   "..a.."          "..b.."     |      "..c.."          "..d
		.."\n2 x "..a.." + "..b.." = "..left.."     |     "..c.." + 2 x "..d.." = "..right..".  "..report
end

-- Moving a piece from another socket exchanges the occupants. Moving a
-- piece from the floor puts any displaced piece back on the floor.
local function put(slots,piece,to)
	local from=slots:find(piece,1,true)
	local t={slots:sub(1,1),slots:sub(2,2),slots:sub(3,3),slots:sub(4,4)}
	if from then t[from]=to and t[to] or "0" end
	if to then t[to]=piece end
	return table.concat(t)
end

local function board(id,f,add)
	local state,slots,labels,key=layout(f)
	local level,report=reading(slots)
	local free=state=="u"
	local floor=free or state=="c"
	local extra=f.lifted
	local function set(label,dest,mode,loads)
		add(label,dest,key,mode..(loads or slots))
	end
	local piece=id:match("^pMove([12345])$")
	if piece and free and labels:find(piece,1,true) then
		for i,name in ipairs(places) do
			local here=slots:sub(i,i)
			if here~=piece then
				set("To "..name..(here=="0" and "." or " (replace "..here..")."),"pBoard","u",put(slots,piece,i))
			end
		end
		if slots:find(piece,1,true) then set("Set it down on the floor.","pBoard","u",put(slots,piece)) end
		add("Leave it where it is.","pBoard")
		return "Load "..piece.." / Pick a socket. Two seated loads trade places. A loose load puts the old one on the floor.\n"..report
	end
	if id=="pReset" and floor then
		add("Keep this arrangement.","pBoard")
		set("Unload the skid and replace the chock.","pBoard","c","0000")
		return "Unload this skid? Your recorded measurements and previous lifts stay on file.\n"..report
	end
	if id=="pTutor" and free and not level then
		local example=extra and "2514" or "2351"
		for i=1,4 do
			local digit=example:sub(i,i)
			if slots:sub(i,i)~=digit then
				local arm=(i==1 or i==4) and 2 or 1
				set("Let P4-K make that one move.","pBoard","u",put(slots,digit,i))
				add("I'll try it myself.","pBoard")
				return "P4-K marks the arms. 'Put "..digit.." at "..places[i]..". It counts "..arm.." times there. We need the same turning effect on both sides.'\n"..report
			end
		end
	end
	if id~="pBoard" then return end
	local note
	if floor then
		if free then
			for digit in labels:gmatch(".") do
				add((slots:find(digit,1,true) and "Move load " or "Place load ")..digit..".","pMove"..digit)
			end
			if not level then add("Show me one placement.","pTutor") end
			set("Put the chock back.","pBoard","c")
			note="Chock out. Choose a load. The outer sockets count twice. A zero is empty."
		else
			set("Pull out the chock.","pBoard","u")
			note="Chock in. Remove it on the floor to change the load."
		end
		if level and not extra and not f.balanced then
			add("Record this level reading.","pBoard","balanced",slots)
			note=note.." All four aboard. Record the reading."
		elseif level then
			set("Take the weight.","pBoard",free and "m" or "r")
		end
		add("Start over with this skid.","pReset")
	elseif state=="m" then
		set("Lower the skid.","pBoard","u")
		note="One piece slides against the rail. P4-K catches it. Lower the load and replace the missing chock."
	elseif state=="r" then
		set("Send the broad face through.","pBoard","b")
		set("Send the narrow end through.","pBoard","n")
		set("Lower it again.","pBoard","c")
		note="Chock in. Both lifting points have taken the weight. P4-K waits at the door."
	elseif state=="b" then
		set("Lower the skid clear of the jamb.","pBoard","c")
		note="The handles catch on both sides of the doorway. 'An unusually narrow building.' Lower the skid and try the other end."
	elseif state=="n" and level then
		if extra then
			add("Enter the practice result.","pPractice","practiceResult",slots)
		elseif f.balanced then
			add("Report the trial lift to P4-K.","pReceipt","lifted",slots)
		end
		note="The handles clear the opening. P4-K sets the load down on the far side. No scratches."
	end
	if state=="n" and extra then set("Start a fresh practice load.","pBoard","c","0000") end
	return (extra and "Practice / " or "Trial / ")..report.."\n"..(note or "Check the skid with P4-K.")
end

local function cases(id,f,add)
	if id=="pInspect" then
		if f.bands then add("Review the long bands.","pBands") else add("Follow the bands on a closed lid.","pBands","bands") end
		if f.feet then add("Check the worn feet again.","pFeet") else add("Check the feet of the open chest.","pFeet","feet") end
		if f.bands and f.feet then add("Turn the model towards the doorway.","pTurn") end
		return "05 / One case is still strapped. The next lies open on two runners. A square of pale wood sticks out under the lid."
	end
	if id=="pBands" or id=="pFeet" then
		add("Compare the other case.","pInspect")
		if f.bands and f.feet then add("Test the travel position.","pTurn") end
		return id=="pBands" and "Two long bands run from end to end. The handles stand proud of the broad faces. Each one has a dent at the same height."
			or "The runners are polished along their length. Only the front edges are chipped. The pale block slides in a groove and stops a load running forward."
	end
	if not f.bands or not f.feet then return end
	if id=="pTurn" then
		add("Broad face towards the door.","pWide")
		add("Narrow end towards the door.","pBlock")
		return "The model sits on its runners. A pair of uprights gives you the width of the doorway. Which end goes first?"
	end
	if id=="pWide" then
		add("Turn it round.","pTurn")
		return "The dents on both handles line up with the uprights. P4-K makes a note. 'Prior damage.'"
	end
	if id=="pBlock" then
		if f.travel then add("Read the transport note.","pTravel")
		else add("Note the narrow end and removable chock.","pTravel","travel") end
		return "The runners point through the opening. The handles clear. Pull the block out on the floor to shift the load. Put it back before lifting."
	end
	if id=="pTravel" and f.travel then
		add("Call P4-K.","pCase")
		if f.packJob then add("Set out the skid.","pBoard") end
		return "Travel position / Narrow end first. Load on the floor, chock before lifting. Both the visitor case in 01 and the long case in 05 carry P4-K's exercise."
	end
end

function P.page(p,k,id,f,add)
	if id:sub(1,1)~="p" then return end
	if id=="pCase" then
		if not localSet(k) then return "This End Up / Find P4-K or the visitor case in 01. The other set is on the long case in 05 through 03 and 04." end
		if k=="liner" then add("Inspect the travelling cases.","pInspect") end
		if not f.packJob then add("Volunteer for the trial lift.","pStart","packJob") end
		add("Tip the empty model.","pTip")
		if f.packJob and f.travel then
			add(f.lifted and "Try the second skid. No fee." or "Work on the trial skid.","pBoard")
		end
		if f.lifted then add("Read the paid lift report.","pReceipt") end
		if f.practiceResult then add("Review the last practice lift.","pPractice") end
		if p then
			local order=readScreenPlayData(p,"MorabandRepository","escort")
			if order=="mount" or order=="rule" then add("Who checked the length of the arms?","pMeasure") end
		end
		if f.lifted then return "P4-K / 'The door survives. I have been given leave to try again.' Loads 1, 2, 4 and 5. Practice only." end
		if not f.packJob then return "P4-K / 'The four pieces are within the weight limit. The skid still leans. The registrar would like her door to survive until supper.' The Ministry pays 250 credits for one successful trial." end
		if not f.travel then return "P4-K needs a travel position. From 01 go into 02 and turn right at the seal. Follow 03 and 04 to the long case in 05. Compare the bands and feet." end
		return "P4-K / 'Four loads. One door.' Balance 1, 2, 3 and 5 on the marked skid. Record a level reading and make the lift. Either set can take the report."
	end
	if not localSet(k) then return end
	if id=="pTip" then
		add("Put the empty skid straight.","pStraight")
		return "Press down on the left corner. The opposite end comes up. P4-K reads the scale again. 'Exactly the same weight.'"
	end
	if id=="pStraight" then
		add("Go back to P4-K.","pCase")
		return "The empty skid hangs level. The two lifting points are equally far from the centre. A piece twice as far out has twice the leverage."
	end
	if id=="pMeasure" and p then
		local order=readScreenPlayData(p,"MorabandRepository","escort")
		add("Return to the load.","pCase")
		if order=="mount" then return "Q6-M / 'Both arms were checked against the line on the reference mount you kept. I measured to the old mark. Measuring to the worn end would have given the machine two short arms.'" end
		if order=="rule" then return "Q6-M / 'I used the certified 300 mm field rule you issued. The stool has gone back to Stores. P4-K is authorised to measure without an escort.'" end
	end
	if k=="liner" then
		local body=cases(id,f,add)
		if body then return body end
	end
	if not f.packJob then return end
	if id=="pStart" then
		add("Try tipping the empty skid.","pTip")
		add("Review the assignment.","pCase")
		if k=="liner" then add("Compare the cases.","pInspect") end
		if f.travel then add("Begin loading.","pBoard") end
		return f.travel and "Your travel note is already on file. P4-K brings up the four numbered loads."
			or "P4-K accepts your assistance. Check the long case in 05. From the great seal in 02 turn right through 03 and 04. You can do the rest of the job there."
	end
	if not f.travel then return end
	if id=="pReceipt" and f.lifted then
		add("Try the practice skid.","pBoard")
		local _,report=reading(f.lifted)
		return "Trial accepted. 250 credits paid. P4-K writes DOOR UNDAMAGED in the space for the consignee's name.\n"..report
	end
	if id=="pPractice" and f.practiceResult then
		add("Go back to the practice skid.","pBoard")
		local _,report=reading(f.practiceResult)
		return "P4-K / 'A perfect lift.' The droid puts its empty crate on top. One end sinks slightly. 'An additional problem.'\n"..report
	end
	return board(id,f,add)
end

-- Regenerate the same permitted changes at this station with the current
-- sheet. Only the optional Q6-M line depends on another screenplay.
local fields={packJob=true,bands=true,feet=true,travel=true,skid=true,practiceSkid=true,balanced=true,lifted=true,practiceResult=true}
function P.valid(k,f,flag,value,page)
	if not fields[flag] or not localSet(k) then return false end
	local ok=false
	P.page(nil,k,page,f,function(_,_,name,v) if flag==name and value==v then ok=true end end)
	return ok
end

return P
