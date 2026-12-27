-- The sack stays at the last checked stop. Only the counters on the board
-- travel through the taped doors. The real building is always open.
local B=require("screenplays.moraband.xoxaan_beds")
local Q=require("screenplays.moraband.xoxaan_ward")
local D={}
local function desk(k) return k=="orderly" or k=="gate" end

-- One digit per room, A for room 10. The first character of the saved
-- route distinguishes the drill (d) from an unsecured or strapped replay.
local links={["1"]="2",["2"]="1936",["3"]="245",["4"]="35",["5"]="439",
	["6"]="278",["7"]="68",["8"]="769",["9"]="2A58",A="9"}
local rooms={["1"]="entrance",["2"]="basin",["3"]="outer beds",["4"]="ward",
	["5"]="well",["6"]="workroom",["7"]="bays",["8"]="slab ring",["9"]="gallery",A="screen"}
local function number(c) return c=="A" and "10" or "0"..c end
local function blocked(mode,a,b)
	local edge=a..b
	if mode=="d" and (edge=="43" or edge=="34") then return "dDoor" end
	if mode~="d" and (edge=="32" or edge=="23") then return "dTape" end
	if b=="9" and mode~="s" then return "dSlip" end
end
local function board(f)
	local line=f.routeBoard
	local mode=line and line:sub(1,1)
	if f.returned then
		if mode~="u" and mode~="s" then return "u4" end
	elseif mode~="d" then return "d4" end
	return line
end
local function diagram(line)
	local stops={}
	for i=2,#line do stops[#stops+1]=number(line:sub(i,i)) end
	return table.concat(stops," - ")
end

-- Both display and callback validation use the same possible moves.
local function options(f,add)
	local line=board(f)
	local mode,here=line:sub(1,1),line:sub(-1)
	if here~="1" then
		for dest in links[here]:gmatch(".") do
			local label="To "..number(dest).." - "..rooms[dest].."."
			local snag=blocked(mode,here,dest)
			if snag then add(label,snag)
			elseif line:find(dest,2,true) then add(label,"dLoop"..dest)
			elseif dest=="1" and not f.returned then add(label,"dPlanned","extraction",line:sub(2).."1")
			else add(label,"dTo"..dest,"routeBoard",line..dest) end
		end
		if mode=="u" then add("Fit the retaining strap.","dStrap","routeBoard","s"..line:sub(2)) end
	end
	if #line>2 then add("Back up one stop.","dBack","routeBoard",line:sub(1,-2)) end
	if #line>2 or mode=="s" then add("Reset the board.","dReset","routeBoard",f.returned and "u4" or "d4") end
	add("Show me the route.","dShow")
end
local function atBoard(k,f)
	return f.returned or (k=="well" and f.shortcut and not f.extraction)
end
local function boardPage(id)
	return id=="dBoard" or id=="dBack" or id=="dStrap" or id=="dReset" or id:match("^dTo[%dA]$")
end

function D.valid(k,f,flag,value,page)
	if flag=="slingJob" then return desk(k) and page=="dOffer" end
	if not f.slingJob then return false end
	if flag=="routeBoard" or flag=="extraction" then
		if not atBoard(k,f) or not boardPage(page) then return false end
		local ok=false
		options(f,function(_,_,action,v) if flag==action and value==v then ok=true end end)
		return ok
	end
	if f.returned then return false end
	if flag=="sling" then return desk(k) and page=="dGrip" end
	if flag=="exitsMarked" then return B.inWard(k) and f.sling and page=="dWard" end
	if flag=="shortcut" then return k=="well" and f.exitsMarked and page=="dRim" end
	if flag=="turn" then return k=="outer" and f.extraction and (page=="dTeach" or page=="dScout") end
	if flag=="basinStop" then return Q.basin(k) and f.turn and page=="dCarry" end
	if flag=="returned" then return k=="gate" and f.basinStop and page=="dCase" end
	return false
end

local function step(f)
	if not f.slingJob then return "Ask the Expedition Orderly at the outpost or use the entrance case in 01. Allow room for two people carrying a sack." end
	if not f.sling then return "Check the folded sling at the entrance case in 01 or with the orderly. Practise changing hands." end
	if not f.exitsMarked then return "Go past the basin in 02 and the two couches in 03. Mark both ways out on a ward tray or case in 04." end
	if not f.shortcut then return "Follow the bed passage to the dry well in 05. Check the rim for the shortcut to 03." end
	if not f.extraction then return "Use the well case in 05. Walk the load out on the board. The tape is only for the drill." end
	if not f.turn then return "Take the short passage from 05 to the two outer couches in 03. Use the case to practise the turn." end
	if not f.basinStop then return "Carry the load to 02. Check in with the team or use the basin field set." end
	if not f.returned then return "Bring the sling back to the entrance field case in 01." end
	return "Sling checked in. You can try the gallery exercise here. The route board keeps your last move."
end

function D.site(k,f,add,inBook)
	if not f.slingJob then
		if desk(k) then add("A Dry Run - ask about the sling.","dOffer") end
	elseif f.returned then
		if desk(k) or k=="well" then add("A Dry Run - gallery exercise.","dBoard") end
	elseif not f.sling and desk(k) then add("Unfold the sling.","dSling")
	elseif f.sling and not f.exitsMarked and B.inWard(k) then add("Mark the ward exits.","dWard")
	elseif f.exitsMarked and not f.shortcut and k=="well" then add("Trace the shortcut from the rim.","dRim")
	elseif f.shortcut and not f.extraction and k=="well" then add("Open the route board.","dBoard")
	elseif f.extraction and not f.turn and k=="outer" then add("Turn the load at the pillar.","dTurn")
	elseif f.turn and not f.basinStop and Q.basin(k) then add("Bring the sling through the basin.","dCarry")
	elseif f.basinStop and k=="gate" then add("Return the rescue sling.","dCase")
	elseif desk(k) and not inBook then add("Check the drill sheet.","sNotes") end
end

local function nearest(k)
	local path
	if k=="gate" then path="01"
	elseif Q.basin(k) then path="02 - 01"
	elseif k=="outer" then path="03 - 02 - 01"
	elseif B.inWard(k) then path="04 - 03 - 02 - 01"
	elseif k=="well" then path="05 - 03 - 02 - 01"
	elseif k=="bench" then path="06 - 02 - 01"
	elseif k=="bays" then path="07 - 06 - 02 - 01"
	elseif k=="casts" or k=="handCast" or k=="archCast" or k=="cupCast" then path="08 - 06 - 02 - 01"
	elseif k=="gallery" or k=="tracks" then path="09 - 02 - 01"
	elseif k=="sanctum" then path="10 - 09 - 02 - 01"
	else return "You're outside. The temple exit is between the paired figures near -1202, -824." end
	return path..". Leave through the paired figures in 01. All real passages are open."
end

local snags={
	dDoor="The handles strike the crossbar at 04 - 03. The doorway is blocked for this exercise. Try the other exit.",
	dTape="Tape across 03 - 02 catches the handles. Take the secured load through 09.",
	dSlip="The sack slides towards the lower handle on the gallery ramp. An unsecured load stays off 09."
}
local function outside(p)
	if readScreenPlayData(p,"MorabandMinistry","roost")=="3" then
		return "'We'll wait on the bare spur you found. And thanks for the clean filters. We can breathe through those again.'"
	end
	return "'Keep the stretcher party clear of the roost outside.'"
end

function D.page(p,k,id,f,add)
	if id=="sExit" and f.returned then return nearest(k) end
	if id=="sNotes" then
		if f.returned then
			add("Run the gallery exercise.","dBoard")
			add("Show the nearest exit.","sExit")
		else D.site(k,f,add,true) end
		return "A Dry Run  /  "..step(f)..(f.shortcut and "\nTravel sheet: 04 to 03 or 05. Short passage from 05 to 03." or "")
	end
	if id=="dOffer" and desk(k) then
		add("I'll take the drill.","dSling","slingJob")
		add("Can I volunteer as the casualty?","dSand")
		local wait=readScreenPlayData(p,"MorabandMinistry","roost")=="3" and "We'll muster on your bare spur." or "We'll muster clear of the roost."
		return "The orderly drops a sack of sand on a folded sling. 'Visitor asked how we'd get a casualty out of the far ward. Six of us pointed. Six different directions. Help us agree on one? "..wait.." Two hundred and fifty credits for a checked route.'"
	end
	if id=="dSand" and desk(k) then
		add("Back to the briefing.","dOffer")
		return "'If you would like to volunteer as the casualty, the sack of sand has asked for the afternoon off.' The orderly holds out the heavy end."
	end
	if not f.slingJob then return end
	if id=="dSling" then
		add("Pass a handle to the orderly.","dGrip")
		add("Who gets the heavy end?","dWeight")
		return "Canvas folded round two handles. You pull it open. One end has a dark patch where the sand has settled. There's a loop for the relief carrier beside each grip."
	end
	if id=="dWeight" then
		add("Back to the sling.","dSling")
		return "'The visitor,' says Ves over the circuit. The orderly had barely drawn breath."
	end
	if id=="dGrip" then
		add("Wait for the call, then let go.","dReady","sling")
		add("Release the handle now.","dDrop")
		return "The orderly puts a hand through the relief loop. Two fingers are still feeling for the grip. When do you let go?"
	end
	if id=="dDrop" then
		add("Try the handover again.","dGrip")
		return "The sack hits the case. 'Give me a chance to say I've got it.'"
	end
	if id=="dReady" then return "'Mine.' The handle leaves your hand without a jolt. "..step(f) end
	if id=="dWard" then
		add("Mark 03 and 05 on the travel sheet.","dMarked","exitsMarked")
		return "From the row trays you can see the two couches in 03. From the listening cup you can see light on the lip of the well in 05. Either opening will take the handles."
	end
	if id=="dMarked" then return "Both exits marked. "..(f.well and "Your rubbing shows the bend beyond the cup. " or "")..step(f) end
	if id=="dRim" then
		add("Save the short passage to 03.","dFound","shortcut")
		return (f.well and "You recognise the far edge of your well rubbing. " or "Sight along the well rim from the case. ").."Behind the case a strip of pale floor leads straight back to the outer couches. You can cut out the ward altogether."
	end
	if id=="dFound" then
		add("Test the route on the board.","dBoard")
		return "05 to 03 marked. The orderly puts two pegs and a sandbag on a plan of the building. 'Get me to the entrance. One door is out and I've left the strap behind.'"
	end
	if atBoard(k,f) then
		if boardPage(id) then
			local line=board(f)
			options(f,add)
			local text=diagram(line).."\n"
			if line:sub(-1)=="1" then
				local report="Straight over the gallery."
				if line~="s45921" then
					local beds=line:sub(2,3)=="43" and " You reached the well by the outer beds." or ""
					local wing=line:find("98",2,true) and " You came down through the slab ring and workroom." or ""
					report="A longer carry."..beds..wing.." The strap held on the ramp. You missed the tape."
				end
				return text.."Both handles clear. "..report.." Exercise only. No second payment."
			end
			if not f.returned then return text.."04 - 03 blocked. No strap for the raised gallery. Bring the sack to 01." end
			return text.."Gallery exercise. 03 - 02 taped off. "..(line:sub(1,1)=="s" and "Strap fitted." or "Fit a strap before climbing to 09.").." Simulate the return to 01."
		end
		if id=="dShow" or snags[id] or id:match("^dLoop") then
			add("Resume at the last clear stop.","dBoard")
			if id=="dShow" then
				return f.returned and "Strap the load. From 04 take 05, climb to 09 and descend to 02. Leave by 01. You can also pass the outer beds on your way to the well."
					or "04 - 05 - 03 - 02 - 01. Take the well exit, double back through the shortcut and make the turn by the outer beds. Stay on the lower floor."
			end
			add("Watch a demonstration.","dShow")
			return (snags[id] or "You've already passed that mark. Back up on the board to change direction.").."\nLast clear route: "..diagram(board(f))
		end
	end
	if id=="dPlanned" then return "04 - 05 - 03 - 02 - 01. The orderly lifts the sack. 'Let's try that with some weight on it.' "..step(f) end
	if id=="dTurn" then
		add("Ask the orderly to show the turn.","dTeach")
		if CreatureObject(p):hasSkill("outdoors_scout_novice") then add("Scout - call the turn yourself.","dScout") end
		return "The lead handle clears the pillar. The rear carrier is about to walk the sack into it."
	end
	if id=="dTeach" or id=="dScout" then
		add("Hold the inside end. Walk the outside round.","dClear","turn")
		return (id=="dScout" and "You call a pack turn." or "The orderly puts a boot by the inside handle.").." 'Keep this end here. Let the other carrier swing wide. Now both together.'"
	end
	if id=="dClear" then return "The sand shifts a handspan. Neither handle touches the wall. "..step(f) end
	if id=="dCarry" then
		add("Call the handover by the basin.","dHome","basinStop")
		return "The relief carrier at the basin reaches for your handle. This time the call comes before you even feel the weight go."
	end
	if id=="dHome" then return "Basin checked. "..step(f) end
	if id=="dCase" then
		add("Fold the sling and sign the sheet.","dPaid","returned")
		return "Both handles are back at the entrance. The orderly draws a line under your route. "..outside(p)
	end
	if id=="dPaid" then
		add("Try the gallery exercise on the board.","dBoard")
		add("Show the nearest exit.","sExit")
		return "'Next time someone asks, we'll all point the same way.' The orderly files the sheet. Your field book now shows the nearest exit. The spare strap is here if you want a second run."
	end
end

return D
