local R=require("screenplays.moraband.hord_ring")
local M={}
local lanes={[0]="Gate","Left stair","Drums","Chapel","Tomb stair","Gilded row","Stone row","Rubble"}
local scenes={
	"The first bearer steps off the mark.",
	"The pole is halfway across.",
	"The runner slips along the rim. The guard turns with him.",
	"The socket clears the line. The picture stops."
}

local function name(i)
	return lanes[i].." ("..i..")"
end

local function cover(i)
	return ((i+7)%8)..", "..i..", "..((i+1)%8)
end

local function opening(f)
	if f.scored then return "ringPractice" end
	if not f.oriented then return "ringStart" end
	if not f.point then return "ringAttack" end
	if not f.held then return "ringTurn" end
	return f.touchCall and "ringBanner" or "ringResult"
end

function M.options(k,f,add)
	if not f.bothStudies then return end
	if k=="arena" then
		if f.scored then
			add("Practise with Brek or review your records.","ringPractice")
			add("Replay the guard's original crossing.","ringReplay")
		else
			add("The Measure of a Warrior - take the floor.",opening(f))
		end
	else
		add(f.scored and "Where can I practise?" or "The Measure of a Warrior - find the ring.","ringDirections")
	end
end

function M.status(f)
	if f.scored then return "Brek saluted the guard. Practice and the original crossing are available at F." end
	local nextStep="Take your bearings."
	if f.held then nextStep="Call the two scores."
	elseif f.point then nextStep="Hold the crossing for four beats."
	elseif f.oriented then nextStep="Take the offered point." end
	return "The Measure of a Warrior. Use the optical set beside the damaged arm at F. "..nextStep
end

local map="Looking in from Gate (0), count round the ring toward the drums.\n1 Left stair   2 Drums   3 Chapel\n4 Tomb stair, opposite the gate\n5 Gilded row   6 Stone row   7 Rubble\nLane 7 meets lane 0."
local function lesson(id,f,add)
	if not f.oriented then
		if id=="ringStart" then
			add("Face the gate. Show the eight lanes.","ringMap")
			add("Have Brek talk me round the floor.","ringTalk")
			return "Brek: There he is. Tirsa's little man inside all that stone. I'll give him two opponents. A fencer who wants a point and a runner who wants the standard.\n\nOn the survey set, eight cuts divide the arena. Only the counters move. There is no clock."
		elseif id=="ringMap" or id=="ringTalk" or id=="ringBreak" then
			add("The intact stair down to the tomb, lane 4.","ringDrums")
			add("The broken stair above the arena.","ringBreak")
			local text=map
			if id=="ringTalk" then
				text="Brek: The gate is zero. Count past the left stair, the drums at two and the chapel. Four is the intact flight down to the stone. Come back by the gilded row, the plain row and the rubble."
			elseif id=="ringBreak" then
				text="Brek: The broken flight is above you on the gate side. Look across the ring for the flight that still reaches the floor below."
			end
			return text.."\n\nWhich stair lies opposite the gate?"
		elseif id=="ringDrums" or id=="ringStone" then
			add("Lane 2, between the left stair and the chapel.","ringAttack","ring","orient")
			add("Lane 6, beside the plain lids.","ringStone")
			return (id=="ringStone" and "Six is the stone row. Look back across the floor toward the figure with the broken arm." or map).."\n\nBrek: Put the next marker at the drums. Which lane?"
		end
	elseif not f.point then
		if id=="ringAttack" then
			add("I'll fence. Take the offered wrist.","ringPoint","ring","player")
			add("Direct Brek's counter to touch the wrist.","ringPoint","ring","brek")
			add("Where is the runner?","ringRunner")
			return "The guard takes the gate. Behind him two bearers lift the standard. The challenger steps in close enough to offer a bare wrist.\n\nBrek: First lesson. Win the bout. You can handle the counter or give me the order."
		elseif id=="ringRunner" then
			add("Return to the offered wrist.","ringAttack")
			return "The runner waits a lane off your shoulder. He has no blade. His eyes are on the pole."
		end
	elseif id=="ringPoint" then
		add("Reset the counters. Defend the standard.","ringRules")
		local who=f.point=="brek" and "Brek moves the guard on your word." or "You step in under the challenger's guard."
		return who.." A perfect touch. Brek salutes you.\n\nFrom the far side of the floor comes the clatter of the pole on stone. The runner went straight past.\n\nYou win the touch. The runner takes the standard.\n\nBrek: I'd have done it too. Try it his way."
	end
end

local function best(f,course,guided)
	return f[R.bestKey(course,guided)] or "-"
end

local function practice(id,f,add)
	if id=="ringPractice" then
		local b=R.board(f)
		if b then add(#b.path==4 and "Review the last practice run." or "Resume the saved practice run.",#b.path==4 and "ringWin" or "ringTurn") end
		add("New practice - original calls.","ringStandard")
		add("New practice - mirrored calls.","ringMirror")
		add("Replay the story crossing.","ringReplay")
		local function record(course)
			return "Solo "..best(f,course,false).."   Guided "..best(f,course,true)
		end
		return "Brek's practice board. Fewest takebacks. A dash means no finish yet.\n\nOriginal     "..record("standard").."\nMirrored   "..record("mirror").."\n\nA miss or an undo counts once. Asking for a move puts this run in the guided column. Practice pays no credits."
	elseif id=="ringStandard" or id=="ringMirror" then
		local mirror=id=="ringMirror"
		add("Begin a fresh run.","ringRules","ring",mirror and "mirror" or "standard")
		add("Keep the current run.","ringPractice")
		return (mirror and "Mirrored calls. 7, 5, 3, 2." or "Original calls. 1, 3, 5, 6.").."\n\nA fresh run replaces your last practice attempt. Your original story crossing and best scores stay on the board."
	end
end

local function replay(id,f,add)
	if not f.held or not f.storySteps or #f.storySteps~=4 or not R.replay(f.storySteps,false) then return end
	if id=="ringReplay" then
		for i=1,4 do add("Beat "..i.." - "..name(tonumber(f.storySteps:sub(i,i))),"ringFrame"..i) end
		add(f.scored and "Back to practice." or "Call the result.",opening(f))
		return "Tirsa: I kept the four frames just as you left them. Pick one. Watch what the blade does when the guard takes a long step."
	end
	local i=tonumber(id:match("^ringFrame([1-4])$"))
	if i then
		local b=R.replay(f.storySteps:sub(1,i),false)
		add("See the four frames.","ringReplay")
		add(f.scored and "Back to practice." or "Call the result.",opening(f))
		local cut=b.spent==i and "Long step. The blade catches the sleeve." or b.spent and "The cut is already on the sleeve." or "The sleeve is still whole."
		return "Beat "..i..". The rush is at "..name(b.calls[i])..". The guard at "..name(b.at).." covers "..cover(b.at)..".\n\n"..cut.." "..scenes[i]
	end
end

local function result(id,f,add)
	if id=="ringSalute" and f.scored then
		add("View the original crossing.","ringReplay")
		add("Open Brek's practice board.","ringPractice")
		return "Brek turns to the little figure and gives it a formal salute.\n\nBrek: Point against you. Duty performed. I'd have put you by the door too.\n\nOrris: Could you run it on a bit?\nBrek: That's the end.\nOrris: It's the end of the pole. Where's the rest of me?"
	end
	if not f.held or f.scored then return end
	if not f.touchCall and (id=="ringResult" or id=="ringSleeve") then
		add("Give the touch to the opposing blade.","ringBanner","ring","blade")
		add("Give the touch to the guard.","ringSleeve")
		add("Review the four beats.","ringReplay")
		local line=id=="ringSleeve" and "Brek: Check the sleeve on the long step. Whose blade put that cut there?" or
			"The socket passes the bar. The guard's sleeve hangs open. Brek lays two counters on the rail.\n\nBrek: One for the blade. One for the standard. Who took the touch?"
		return line
	elseif f.touchCall and (id=="ringBanner" or id=="ringConfused") then
		add("Give the crossing to the broken sun.","ringSalute","ring","sun")
		add("The blade won both.","ringConfused")
		add("Review the four beats.","ringReplay")
		return id=="ringConfused" and "Brek: I gave the blade its point. Show me the frame where that runner got a hand on the standard." or
			"Brek slides the first counter to the challenger. 'Now the other one. The runner got four chances. Whose standard is still standing?'"
	end
end


local function moveLabel(b,to)
	local verb=to==b.at and "Hold" or R.distance(to,b.at)==2 and "Long" or "Step"
	return verb.." - "..name(to).." covers "..cover(to)
end

local function playMove(b,to,f,add)
	local nextBoard,reason=R.step(b,to)
	if not nextBoard and not reason then return end
	local dest="ringMiss"..to
	if nextBoard then
		dest=#nextBoard.path<4 and "ringTurn" or (f.scored and "ringWin" or "ringResult")
	end
	add("Commit. "..moveLabel(b,to),dest,"ring","move"..to)
end

local function board(id,f,b,add)
	local n=#b.path
	if n==4 then
		if id=="ringWin" and f.scored then
			add("Choose another run or view records.","ringPractice")
			add("Replay the story crossing.","ringReplay")
			local mode=f.course=="mirror" and "Mirrored" or "Original"
			return mode.." practice. "..(f.practiceHelp and "Guided" or "Solo")..".\nPositions: "..table.concat({b.path:match("(.)(.)(.)(.)")},", ")..".\n\nThe blade got the touch on beat "..b.spent..". The guard brought the standard through.\n\nTakebacks: "..R.backs(f)..". Personal best: "..best(f,f.course,f.practiceHelp).."."
		end
		return
	end
	local beat=n+1
	local rush=b.calls[beat]
	local info="Beat "..beat.." of 4. Guard at "..name(b.at)..". Rush at "..name(rush)..".\nCalls: "..table.concat(b.calls,", ")..". "
	local status=b.spent and "The blade scored on beat "..b.spent..". Long step spent." or "Long step available. Sleeve intact."
	if id=="ringRules" then
		add("Take the guard's position.","ringTurn")
		add("Review the lane names.","ringKey")
		return "Turn the runner away for four beats. Calls: "..table.concat(b.calls,", ")..". Hold or step one lane either way. Once, you may go two lanes. That gives the blade its touch. Play continues.\n\nAfter moving you cover your lane and both neighbours. Lane 7 touches 0. Preview freely. A miss takes you back to the last good position."
	elseif id=="ringKey" then
		add("Back to the exercise.","ringTurn")
		return map
	elseif id=="ringTurn" then
		local last=n>0 and scenes[n].."\n\n" or ""
		for _,delta in ipairs({0,1,-1,2,-2}) do
			if not b.spent or math.abs(delta)<2 then
				local to=(b.at+delta)%8
				add(moveLabel(b,to),"ringTry"..to)
			end
		end
		if n>0 then add("Undo beat "..n..".","ringTurn","ring","undo") end
		add("Ask Brek for a move (guided).","ringGuide","ring","guide")
		add("Read the rules.","ringRules")
		add("Show the lane names.","ringKey")
		if f.scored then add("Practice board and records.","ringPractice") end
		local mode=f.scored and ((f.practiceHelp and "Guided" or "Solo").." practice. Takebacks: "..R.backs(f)..".\n") or ""
		return mode..last..info..status.."\n\nSelect a move to preview it."
	elseif id=="ringGuide" then
		local to=R.suggest(b)
		if to then
			playMove(b,to,f,add)
			add("Make my own choice.","ringTurn")
			local nextBoard=R.step(b,to)
			local note=nextBoard.spent==beat and "You'll give away the touch. Keep your eye on the pole." or "That leaves a way to cover the next rush."
			if beat==4 then note="Stay with the socket until it clears." end
			return info..status.."\n\nBrek: Take "..name(to)..". That covers "..cover(to)..". "..note
		end
		if n>0 then add("Undo beat "..n.." and ask again.","ringGuide","ring","undo") end
		add("Keep this position.","ringTurn")
		return info..status.."\n\nBrek: You stopped the last rush. But from here you can't stop all the ones to come. Give me that last step back."
	end
	local to=tonumber(id:match("^ringTry([0-7])$"))
	if to then
		local nextBoard,reason=R.step(b,to)
		if not nextBoard and not reason then return end
		playMove(b,to,f,add)
		add("Cancel the preview.","ringTurn")
		return info..status.."\n\n"..moveLabel(b,to).."."..(R.distance(to,b.at)==2 and " The long step gives your opponent the touch." or "").."\nNothing moves until you commit."
	end
	local miss=tonumber(id:match("^ringMiss([0-7])$"))
	if miss then
		add("Retry beat "..beat..".","ringTurn")
		if n>0 then add("Undo beat "..n..".","ringTurn","ring","undo") end
		add("Ask Brek for a move (guided).","ringGuide","ring","guide")
		return "The standard hits the stone. From "..name(miss).." you covered "..cover(miss)..". The runner slipped through at "..name(rush)..".\n\nRewound to "..name(b.at).." before beat "..beat..". "..status
	end
end

function M.page(k,id,f,add)
	if not f.bothStudies then return end
	if id=="ringDirections" then
		return "The optical set is beside the figure with the broken arm on the rim at F. From the gate take the intact left stair to the drums at D and turn across to the ring. From the honour guard at J come up the lower central stair."
	end
	if k~="arena" then return end
	if not f.point or id=="ringPoint" then return lesson(id,f,add) end
	if f.scored then
		local text=practice(id,f,add)
		if text then return text end
	end
	local text=replay(id,f,add) or result(id,f,add)
	if text then return text end
	local b=R.board(f)
	if b then return board(id,f,b,add) end
end

return M
