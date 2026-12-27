-- A private lesson in stopping. Nothing on the floor or the other players changes.
local Y={}
local function set(k) return k=="arena" or k=="brek" or k=="upper" end
local route="At B take the intact left stair to the drums at D. Turn across to the optical set near the damaged arm at F."

function Y.status(f)
	if not f.salute then return "Learn the three signs with Brek at A or at the arena set at F." end
	if f.halt then return "Finish the courtesy at the arena set at F." end
	return "Call a halt at F. "..route
end

function Y.options(k,f,add)
	if set(k) then
		add(f.departed and "I Yield - practise the courtesy." or f.courtesyJob and "I Yield - continue the lesson." or
			"I Yield - ask Brek about the salute.","yieldLesson")
	end
end

local function private(f)
	return f.passLine and not f.passClosed and not f.departed
end

function Y.canOpen(k,f)
	return k=="arena" and f.courtesyJob and f.salute and not f.halt and not f.departed and not f.passLine
end

function Y.apply(k,f,action,save)
	if not set(k) or f.departed then return false end
	if not f.courtesyJob then
		if action~="take" then return false end
		save("courtesyJob","1")
	elseif not f.salute then
		if action~="model" then return false end
		save("salute","1")
	elseif action=="stop" and private(f) then
		save("passClosed","1")
	elseif k~="arena" then return false
	elseif not f.halt then
		if private(f) then
			if action=="yield" then save("halt","quiet")
			elseif (action=="feint" or action=="retreat") and f.passLine~=action then save("passLine",action)
			else return false end
		elseif action=="brek" then save("halt","brek")
		else return false end
	elseif not f.backed and action=="back" then save("backed","1")
	elseif f.backed and (action=="bow" or action=="leave") then
		if private(f) then save("passClosed","1") end
		save("departed",action)
	else return false end
	return true
end

local function model(id,f,add)
	if id=="yieldPalm" or id=="yieldParry" then
		add("Lift the open hand, palm out.","yieldStep")
		add("Raise the blade across the face.","yieldParry")
		return (id=="yieldParry" and "Brek: That's a guard. I'd keep coming.\n\n" or "")..
			"The little blade dips in answer to yours. Now ask for a halt. Brek holds up the hand with no weapon in it."
	elseif id=="yieldStep" or id=="yieldPress" then
		add("Stay in reach. Take the opening.","yieldPress")
		if f.departed then add("Take one pace back.","yieldAgain")
		else add("Take one pace back.","yieldReady","courtesy","model") end
		return (id=="yieldPress" and "Brek: If he has to defend himself, you haven't stopped.\n\n" or "")..
			"The other model shows you an empty palm. The blade has stopped. Give the other fencer room to get out."
	elseif id=="yieldAgain" then
		add("Reset the models.","yieldModel")
		return "The two figures step clear. Brek: A whole room can be shouting and you'll still see that hand."
	end
	add("Touch the hilt to the brow.","yieldPalm")
	add("Point the blade at the other figure.","yieldPoint")
	return (id=="yieldPoint" and "Brek: No hurry. You haven't introduced yourself.\n\n" or "")..
		"Brek sets two little fencers on the board. He brings a closed fist to his brow. 'First you let the other fellow know you're ready.'\n\nGive the salute on the model."
end

local function stop(add)
	add("Stop here.","yieldStopped","courtesy","stop")
end

local function ending(f,add)
	if not f.backed then
		add("Step back.","yieldExit","courtesy","back")
		if private(f) then
			stop(add)
			return "You: I yield.\n\nIt stops. At once. The line goes no farther."
		end
		return f.halt=="quiet" and "The pass is over. Brek waits on the line. Take the answering step when you're ready." or
			"Brek's blade stops well short. 'There. I'll wait for you to take the first step out.'"
	end
	add("Return the courtesy and leave.","yieldDone","courtesy","bow")
	add("Walk out without saluting.","yieldDone","courtesy","leave")
	if private(f) then
		stop(add)
		return "You step back. Something steps back with you.\n\nThere is room to leave."
	end
	return "Brek leaves the way out clear. You can offer a last salute or go as you are."
end

local function pass(f,add)
	add("I yield.","yieldHalt","courtesy","yield")
	stop(add)
	if f.passLine~="retreat" then add("Give ground.","yieldPass","courtesy","retreat") end
	if f.passLine~="feint" then add("Try a feint.","yieldPass","courtesy","feint") end
	if f.passLine=="retreat" then return "A pace back costs you a pace of floor. The distance between your sleeve and the empty air stays exactly the same." end
	if f.passLine=="feint" then return "You show an opening at the wrist. A little curl of dust turns the wrong way for the wind. The line moves a finger's breadth." end
	return "The lead lies loose on the sand. You take two steps. In between them a second heel scuffs the dust.\n\nA narrow line starts across your sleeve."
end

local function choice(id,f,add)
	if private(f) then
		if id=="yieldPass" then return pass(f,add) end
		add("Resume at the last line of the private pass.","yieldPass")
		stop(add)
		return "The lead is still out. Resume only if you want to. Stop here to put Brek back on the line. You owe him no explanation."
	elseif id=="yieldBrek" then
		add("Show the open palm.","yieldHalt","courtesy","brek")
		add("I yield.","yieldHalt","courtesy","brek")
		add("Stop here.","yieldStopped")
		return "Brek: I'll make one slow pass. Stop me when you're ready.\n\nOn the board his point comes forward."
	elseif id=="yieldConsent" and not f.passLine then
		add("Disconnect the set. Begin one private pass.","yieldPass","openPass")
		add("Keep the lead in. Practise with Brek.","yieldBrek")
		add("Stop here.","yieldStopped")
		return "One private, potentially unsettling encounter. The set will be off. You may sense another fencer and see a line on your sleeve. You can stop at any time. Nothing will hurt you or mark your gear.\n\nBegin the pass?"
	end
	add("Practise with Brek.","yieldBrek")
	if not f.passLine then add("Stay for one pass with the set disconnected.","yieldConsent") end
	add("Stop here.","yieldStopped")
	local offer=f.passLine and "Brek has the lead back in. No questions." or
		"The disconnected pass is a private, potentially unsettling scene. You'll be asked again before it starts. Either lesson counts."
	return "Brek: A good fencer can end a bout with either hand.\n\n"..offer
end

function Y.page(k,id,f,add)
	if not set(k) then return end
	if id=="yieldStopped" then
		add("Return to the lesson.","yieldLesson")
		return "Brek: All right. As long as you like. I'll be here."
	end
	if f.departed then
		if id~="yieldLesson" and id~="yieldDone" then return model(id,f,add) end
		add("Practise on the two models.","yieldModel")
		local last=f.departed=="bow" and "You salute and leave the ring." or "You walk out with your hands at your sides."
		local answer=f.halt=="quiet" and "Brek: Nothing on the set. Of course there isn't. I'll take your word for it." or
			"Brek: Good. You knew when to stop. I wish I'd learnt it younger."
		return last.."\n\n"..answer
	elseif not f.courtesyJob then
		add("Show me the courtesy.","yieldModel","courtesy","take")
		return "Brek: Everybody asks how to start a bout. You're the first one today to ask how to get out of one.\n\nA short lesson on the models. Brek supplies the equipment. The Ministry pays 10,000 credits for the completed exercise."
	elseif not f.salute then return model(id,f,add)
	elseif k~="arena" then
		if private(f) then stop(add) end
		return "Brek: Take the set by the ring. I'll talk you through it from here.\n\n"..route
	elseif f.halt then
		if private(f) and id=="yieldLesson" then
			add("Finish leaving the ring.","yieldResume")
			stop(add)
			return "The pass has stopped. You can finish in silence or let Brek guide you out."
		end
		return ending(f,add)
	end
	return choice(id,f,add)
end
return Y
