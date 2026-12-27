-- Extend the last story frame on the field set. The four-beat practice board
-- has its own position, calls and records and is never used for this exercise.
local Ring=require("screenplays.moraband.hord_ring")
local F={}
local names={drop="Drop the load",relief="Post a relief"}
local proved={drop="dropDone",relief="reliefDone"}
local lanes={[4]="Tomb stair", [5]="Gilded row", [6]="Stone row"}

local function upper(k)
	return k=="brek" or k=="upper"
end

local function frame(f)
	if not f.scored or not f.held or not f.storySteps or #f.storySteps~=4 then return end
	local b=Ring.replay(f.storySteps,false)
	if b and b.at==5 and b.spent then return b end
end

local function covers(b,to,target)
	return Ring.distance(b.at,to)<=(b.spent and 1 or 2) and Ring.distance(to,target)<=1
end

local function position(n)
	return lanes[n].." ("..n..") covers "..(n-1)..", "..n..", "..((n+1)%8)
end

local function tried(f,kind)
	return proved[kind] and f[proved[kind]]
end

function F.apply(k,f,action,save)
	local b=frame(f)
	if not b or not f.boot or f.taught then return false end
	if k=="arena" and not f.gap then
		for to=b.at-1,b.at+1 do
			if covers(b,to,0) then return false end
		end
		if action~="predict" and not action:match("^run[456]$") then return false end
		save("gap",action)
	elseif k=="arena" and f.gap and names[action] then
		if action=="drop" and not covers(b,6,7) then return false end
		save(proved[action],"1")
		save("drilled",action)
	elseif upper(k) and f.gap and f.drilled then
		local kind=action:match("^select_(%a+)$")
		if tried(f,kind) then
			save("drilled",kind)
		elseif tried(f,f.drilled) and action=="teach_"..f.drilled then
			save("taught",f.drilled)
		else return false end
	else return false end
	return true
end

function F.status(f)
	if f.taught then return "Brek teaches "..names[f.taught]..". Both fifth-beat drills are available at F." end
	if not f.boot then return "The Fifth Beat. At I, unfold the print by the urns. From F go down to J and through the side opening." end
	if not f.gap then return "The Fifth Beat. Take the full print to the optical set at F. Run the crossing past the salute." end
	if not f.drilled then return "The Fifth Beat. At F, get Orris across on the fifth beat. Try either drill." end
	return "The Fifth Beat. Bring "..names[f.drilled].." to Brek or the upper line at A. You can still try both drills at F."
end

function F.options(k,f,add)
	if not f.scored then return end
	if k=="arena" and f.boot then
		if not f.gap then add("The Fifth Beat - run past the salute.","fifthStart")
		else add(f.taught and "Practise the fifth beat." or "The Fifth Beat - rehearse the crossing.","fifthDrills") end
	end
	if upper(k) and f.drilled and not f.taught then add("The Fifth Beat - choose a lesson for the next intake.","fifthChoose") end
	if f.taught then add("How is the new intake doing?","fifthAfter")
	elseif f.gap then add("Ask the crew which drill they'd teach.","fifthCrew")
	else add("Orris, what did you see?","fifthPrint") end
end

function F.reply(k,f)
	if f.taught=="drop" then
		if k=="taelan" then return "Taelan: Every harness has a quick release now. Count the crew first. I'll count the broken kit." end
		if k=="photo" then
			return f.freed=="fold" and "Tirsa: You saved my lens. You know exactly what it costs to leave it. I keep a spare in my coat now." or
				"Tirsa: I carry a spare lens in my coat. That one goes out with me. The one on the jib can look after itself."
		end
		if k=="boot" then return "Orris: One pull and I can get both hands free. I've made them put a release where the fellow at the back can reach it." end
		return "Brek: First lesson today. Let go. You'd be surprised how much practice that takes."
	elseif f.taught=="relief" then
		if k=="taelan" then return "Taelan: One more name on every heavy lift. If I can't fill the last place, the load waits." end
		if k=="photo" then return "Tirsa: An extra person on every lift. The lens gets a guard of its own. I ought to feel flattered." end
		if k=="boot" then
			return f.freed=="cut" and "Orris: I asked for first watch. Brek beat me to it. After what you cut loose for me, I can stand the second." or
				"Orris: First time anybody ever called me by name before they called for the kit. I could get used to it."
		end
		return "Brek: I've taken the first relief shift. My next class can wait. Half of them were going to be late anyway."
	end
end

local function gap(id,f,b,add)
	if id=="fifthStart" then
		add("Predict where the runner gets through.","fifthPredict")
		add("Run the model for one more beat.","fifthRun")
		add("Review the original four frames.","ringReplay")
		return "Orris: Put me on the rear handle. Now let the runner come at me from Gate (0).\n\nYour four positions: "..table.concat({b.path:match("(.)(.)(.)(.)")},", ")..". The long step went on beat "..b.spent..". You finish at Gilded row (5). The socket is across. Orris is still outside."
	elseif id=="fifthPredict" or id=="fifthShort" then
		add("The gap is Gate (0). Even 6 only reaches 7.","fifthGap","fifth","predict")
		add("A step to Stone row (6) covers the gate.","fifthShort")
		add("Run the model instead.","fifthRun")
		return (id=="fifthShort" and "Brek: Seven touches zero, but you can't guard your neighbour's neighbour." or "You have one ordinary step. Look for the lane beyond your reach.").."\n\n"..position(4).."\n"..position(5).."\n"..position(6)
	elseif id=="fifthRun" then
		for to=b.at-1,b.at+1 do add(position(to)..".","fifthTry"..to) end
		add("Call it without running the model.","fifthPredict")
		return "The guard starts at 5. The runner comes from Gate (0). Preview the guard's position on the fifth beat. Only the counters move."
	end
	local to=tonumber(id:match("^fifthTry([456])$"))
	if to and not covers(b,to,0) then
		add("Play the fifth beat.","fifthGap","fifth","run"..to)
		add("Preview another position.","fifthRun")
		return position(to)..". Gate (0) is open. The runner will reach the rear bearer. No one is on the floor."
	end
end

local function again(add)
	add("Reset to the fourth beat. Choose either drill.","fifthDrills")
end

local function drills(id,f,b,add)
	if id=="fifthGap" then
		add("Change the drill.","fifthDrills")
		local line=f.gap=="predict" and "Brek checks each position. 'You're right. The runner has the gate whichever way I move.'" or
			"The runner comes through Gate before the guard can turn. The rear counter falls. The score still reads a successful crossing."
		return line.."\n\nOrris: Don't put a death in the history books on my account. We don't know what happened to him. I just want to know how we're getting the next fellow out."
	elseif id=="fifthDrills" then
		add("Drop the load. Use the crew you have.","fifthDrop")
		add("Post a relief. Keep the load.","fifthRelief")
		add("Hear the crew's advice.","fifthCrew")
		if f.drilled and not f.taught then add("Take the result to Brek.","fifthReturn") end
		local progress=f.taught and "Practice only. The lesson at A stays the same." or "Only a successful run changes the proposed lesson."
		local triedSoFar=(f.dropDone and "Drop the load proved. " or "")..(f.reliefDone and "Relief proved." or "")
		return "Reset to the salute. Guard at 5, long step spent. The last bearer is a stride short. Get him over the line.\n\n"..progress.."\n"..triedSoFar
	elseif id=="fifthDrop" or id=="fifthEarly" then
		add("Release the pole after the socket clears.","fifthInside")
		if id=="fifthDrop" then add("Drop it before the fourth stroke.","fifthEarly") end
		again(add)
		return id=="fifthEarly" and "The pole falls short of the bar. Brek: Let's start with the finish we actually saw. The socket has to cross first." or
			"Orris: I can't cut inside while I'm still holding this end. Give me a release and tell me when to pull it."
	elseif id=="fifthInside" or id=="fifthExposed" then
		for to=b.at-1,b.at+1 do
			if covers(b,to,7) then
				add(position(to)..".","fifthDropping",not f.taught and "fifth" or nil,"drop")
			else add(position(to)..".","fifthExposed") end
		end
		again(add)
		return (id=="fifthExposed" and "The runner gets to 7 first. Rewind to the release." or "The practice pole hits the stone beyond the line.")..
			"\n\nOrris lets go. With his hands free he can step inside the frame and cross at Rubble (7). Move the guard from 5 to cover him."
	elseif id=="fifthRelief" or id=="fifthLate" then
		add("Before the replay, post a relief at Gate (0).","fifthPosted")
		add("Double the guard at Gilded row (5).","fifthLate")
		add("Wait for the salute to send someone to Gate.","fifthLate")
		again(add)
		return id=="fifthLate" and "The fifth beat arrives before anyone else reaches Gate. Brek: Put them where they're needed before we run the finish." or
			"You have one extra guard. The pole has to come through intact. The runner goes for the rear handle from Gate (0). Where and when do you post the relief?"
	elseif id=="fifthPosted" or id=="fifthChase" then
		add("Leave the first guard at 5.","fifthSignal")
		add("Send both guards after the runner.","fifthChase")
		again(add)
		return (id=="fifthChase" and "Both guards turn away. The head of the column is exposed. Reset the counters." or "The relief is at Gate.")..
			"\n\nThe fourth beat plays again. The socket has only just cleared the bar. Who stays with the standard?"
	elseif id=="fifthSignal" or id=="fifthSilent" then
		add("Hand the fifth call to the relief at Gate.","fifthPosting",not f.taught and "fifth" or nil,"relief")
		add("End the watch at the salute.","fifthSilent")
		again(add)
		return id=="fifthSilent" and "The relief stands down at the salute. Orris: I can see his boots from here. Tell him he's still on duty." or
			"The first guard holds at 5. The relief is in position. The blade salutes. The runner turns. Who has the next call?"
	elseif id=="fifthDropping" or id=="fifthPosting" then
		again(add)
		if not f.taught then add("Take the result to Brek.","fifthReturn") end
		local outcome=id=="fifthDropping" and "The guard steps to 6. Orris crosses at 7 under cover. The standard lies on the far side. Nobody goes back for it." or
			"The relief takes the call at 0. The first guard holds at 5. Orris walks the last stride with both hands still on the pole."
		return outcome.."\n\n"..(f.taught and "Practice only. Brek's lesson stands." or F.status(f))
	end
end

local function choices(f,add)
	for _,kind in ipairs({"drop","relief"}) do
		if tried(f,kind) then add("Consider "..names[kind]..".","fifthReview_"..kind,"fifth","select_"..kind) end
	end
	add("Listen to the crew.","fifthCrew")
	add("Return to F to practise either drill.","fifthReturn")
end

local function lesson(id,f,add)
	if id=="fifthChoose" then
		choices(f,add)
		return "Brek: I have one lesson before the next intake hauls its first camera down there. Which one am I teaching?\n\nCurrent proposal: "..names[f.drilled]..". Brek will teach only a drill you have completed. You can change your mind until the last call."
	end
	local kind=f.drilled
	if not tried(f,kind) then return end
	local drop=kind=="drop"
	if id=="fifthReview_"..kind then
		add("Make the last call for "..names[kind]..".","fifthCall_"..kind)
		add("Reconsider the lesson.","fifthChoose")
		add("Return to the floor.","fifthReturn")
		local cost=drop and "Fit quick releases and teach a small crew to leave the load. They can get everyone out, but valuable gear stays behind." or
			"Put an extra guard on every heavy lift. You can keep the load, but the lift waits for a full crew. Brek will take the first shift and delay his class."
		local line=""
		if drop and f.freed=="fold" then line="\n\nTirsa: You saved that lens. You know what you're asking me to leave."
		elseif not drop and f.freed=="cut" then line="\n\nOrris: You cut the lens loose to get me out. Put me down for first watch." end
		return cost..line.."\n\nTaelan will pay 350 credits for either lesson."
	elseif id=="fifthCall_"..kind then
		add("Call Orris. Teach "..names[kind].." permanently.","fifthEnd_"..kind,"fifth","teach_"..kind)
		add("Hold the call. Reconsider.","fifthChoose")
		add("Return to the floor.","fifthReturn")
		return "The last rehearsal plays on the upper set. Brek keeps the line open.\n\nTaelan: Standard?\nYou: "..(drop and "Left it." or "Across.").."\nTaelan: And?\n\nCall the rear bearer to confirm this lesson for the next intake."
	end
end

function F.page(k,id,f,add)
	if not f.scored then return end
	if id=="fifthPrint" then
		if f.gap then return F.status(f) end
		if f.boot then
			if k=="arena" then add("Set the counters.","fifthStart") end
			return "Orris: You caught the heel on the full exposure. Put me in that fellow's boots. Play it one beat past the salute at F."
		end
		if k=="urns" then add("Open Tirsa's proof.","margin") end
		return "Orris: The neat copy stops where the standard crosses. Tirsa keeps the whole plate. Look in the case among the urns at I. Come down the lower stair from F and take the side opening at J, or follow the gilded row past H."
	end
	if not f.boot then return end
	local b=frame(f)
	if not b then return end
	if id=="fifthAfter" and f.taught then
		return F.reply("taelan",f).."\n\n"..F.reply("brek",f).."\n\nBrek salutes the guard. He waits. A pair of dusty boots comes over the line. Only then does he lower his hand."
	elseif not f.gap then
		if k=="arena" then return gap(id,f,b,add) end
		return
	end
	if id=="fifthCrew" then
		if k=="arena" then again(add) end
		if upper(k) and f.drilled and not f.taught then add("Choose the lesson.","fifthChoose") end
		return "Tirsa: Leave the kit. I can take another picture.\n\nOrris: Sometimes the load is a man on a stretcher. Give me the extra guard.\n\nBrek: I can teach either. What will they do when they think no one's watching?"
	elseif id=="fifthReturn" then
		if k=="arena" then
			again(add)
			return "Cross to the drums at D, go up the intact stair and head out past the broken flight. Speak to Brek at A or use the upper safety line. Both have the rehearsal."
		end
		return "Go in to the overlook, take the intact left stair to D and turn across to the arena at F. Both drills are on the optical set. Your proposal stays on the line until you complete another drill."
	elseif k=="arena" then
		return drills(id,f,b,add)
	elseif upper(k) and f.drilled then
		if not f.taught then return lesson(id,f,add) end
		if id=="fifthEnd_"..f.taught then
			add("Watch Brek teach the new intake.","fifthAfter")
			return "You: Orris Doss?\n\nOrris: Across.\n\nTaelan: Right. Now we're done.\n\n"..F.reply("brek",f)
		end
	end
end

return F
