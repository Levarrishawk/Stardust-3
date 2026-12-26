-- Private inspections. Closing a window never consumes a physical item or alters the scenery.
local function index(p,site,f,add)
	if site=="bowl" then
		if f.agreement and not f.filled then add("Fill the bowl for the next arrival.","filled","filled")
		elseif not f.drink and not f.filled then add("Drink and return the cup.","drink","drink")
		else add("Rinse the cup. Leave it upside down.","clean") end
		add("Find the water steward.","steward")
		add("Mark the Archaeological Outpost.","port")
		return "A stone bowl stands in the shade of the gate. A clean cup rests on its rim."
	elseif site=="first" and f.started then
		add("Test the salt crust.","salt")
		return "White salt has built up around the outlet. A steady leak would explain the missing water."
	elseif site=="second" and f.one then
		if not f.two then add("Catch the second draw.","two","two") end
		return "The second condenser rattles twice. Its measure is full. A short cough comes from the common pipe between fills."
	elseif site=="east" and f.two then
		if not f.valve then add("Tie a ribbon to the relief valve.","suction","valve") end
		return f.valve and "The ribbon pulls in toward the well." or "The east return has a relief valve. It should blow outward when the pump starts."
	elseif site=="skid" and f.gear then
		if not f.signal then
			add("The strong steady tone.","tower")
			add("The tone drifting in the wind.","signal","signal")
			add("The twin pulses every ten seconds.","tower")
			return "Jessa's receiver shows three traces. The broken cargo chute is still pulling against its cable. Which beacon belongs to the freight?"
		elseif not f.brake then
			if CreatureObject(p):hasSkill("crafting_artisan_novice") then add("Artisan - identify the seized pawl.","pawl","brake") end
			add("Examine the bent brake.","brake")
		elseif not f.serial then add("Wipe the grit off the shipping plate.","serial","serial")
		elseif not f.recovered then
			add("Hail the stranded pirates.","hail")
			add("Recover the skid under tow.","tow")
		else return "The pirates have stripped the chassis. A torn chute snaps in the wind." end
		return "A heavy skid lies on one runner. A voice on the open channel says, 'Hands off. Salvage. Ours.'"
	elseif site=="south" then
		if f.walk and not f.gate then
			add("Ask about the last shuttle.","gateTalk","gate","talk")
			add("Offer your arm.","gateArm","gate","arm")
			return "[Ula stops at the post and checks the kettle lid.] We used to come out here to see what the new arrivals were wearing."
		elseif f.shortcut and f.rule and not f.inward then
			add("Stand facing the desert.","outward")
			add("Face the houses as the returning guide.","inward","inward")
			return "Nemi's sketch shows the second shadow touching the cold wall. Try the rhyme from the gate. Whose way are you facing?"
		end
	elseif site=="channel" and f.inward then
		if not f.rubbing then add("Compare the marks to Nemi's survey rubbing.","rubbing","rubbing") end
		return "Two rows of handholds. One is almost at knee height. At regular intervals the wall has been cut to take the ends of carry poles."
	elseif site=="landing" and f.gate and not f.stop then
		add("Ask what she brought home.","stopTalk","stop","talk")
		add("Offer your arm and wait.","stopArm","stop","arm")
		return "[Ula stops beside a battered trunk.] My father met every shuttle. Count the bags, he'd say. People you can ask. Bags won't tell you one's missing."
	elseif site=="kitchen" and f.stop then
		if not f.stove then add("Put the kettle where the stove stood.","stove","stove")
		elseif not f.tea then
			add("Ask about the water now.","water","tea","water")
			add("Sit with her until she is ready.","tea","tea","story")
		else add("Look down the old service trench.","trench") end
		return f.stove and "Under the stove, a cold draught. A white crescent marks a heavy lid. Ula straightens the handle of her kettle." or "The kitchen wall has fallen away. A little stove still faces the road."
	end
	return "The dust has settled again. Ask a resident for directions to your next stop."
end

local text = {
	drink="The water tastes of warm metal. The porter turns the cup over to dry. 'If you're looking for work, see Eda between the houses.'",
	clean="Someone has left a second cup beside the first.",
	suction="The ribbon pulls inward. Water is running back toward the failing well intake. Show Pell the readings at the north service path.",
	two="A full cup. The sound came from downstream. Test the return at number four, outside the eastern wall.",
	pawl="The pawl has jammed under load. Take the strain off the runner before touching the brake.",
	serial="Skid seven. A replacement valve spindle for Pell Orro and the matching manifest. Dorun's recycler would buy the lot. Or you can try his jack.",
	trade="The pirates take the spare recycler. You leave with the spindle and manifest. Bring both to Pell. Dorun will have to crank his own fan.",
	release="The brake comes free. Jessa takes the marked cases and calls the pirates over to claim the empty chassis. Bring the spindle to Pell.",
	inward="The second shadow falls along a buried water line. The sheltered side leads past harvester five to a survey basket south of the wall.",
	rubbing="The oldest cuts match the profile of a Sith-period refuge route. Someone kept coming back for the next group. Nobody wrote down who. A white crescent stains the last rest. Show Ula the rubbing at the Cup.",
	gateTalk="Ula: 'The last one? Didn't watch it. We still thought there'd be another.' She points southwest to the luggage by the old landing.",
	gateArm="She accepts your arm. Together you look past the gate to a trunk at the old shuttle landing, southwest of here.",
	stopTalk="Ula: 'A kettle. No, not this one. This one never left.' She nods toward the old hotel stove to the west.",
	stopArm="Ula counts the missing bags on her fingers. When she is ready she points west to the hotel kitchen.",
	trench="The channel runs back to the village. There is still a piece of string tied to a nail.",
}
local function field(p,site,id,f,add)
	if id=="hello" then return index(p,site,f,add) end
	if id=="filled" then
		return "Beside every visitor in Eda's ledger is a deduction from a household's share. "..(f.drink and "Siv paid for your first cup." or "Siv set aside a measure for you. It goes to the next arrival.").." You fill the gate bowl. Somebody has already washed the cup."
	elseif id=="salt" then
		if not f.one then add("Wipe the lip and draw again.","dry","one") end
		return "The crust flakes away easily. There is a clean line underneath."
	elseif id=="dry" then
		return "The lip stays dry. Salt from an old spill. Try the second harvester to the northeast."
	elseif id=="brake" then
		add("Trace the teeth under the load.","pawl","brake")
		return "The runner is bent. A row of teeth disappears under the cable drum."
	elseif id=="tower" then
		add("Check the other signals.","hello")
		return "An empty landing tower answers. Both old signals keep perfect time."
	elseif id=="signal" then
		return "The tone rises as a gust takes the silk. A freight transponder bumps against the chest."
	elseif id=="hail" then
		add("Trade Dorun's recycler for the spindle and manifest.","trade","recovered","trade")
		return "The voice comes back, thin and breathless. 'You brought a working recycler? Leave it by the cable. Take the valve and papers. We keep the rest.'"
	elseif id=="tow" or id=="jam" then
		add("Release the brake.","jam")
		add("Raise the runner with the jack.","jack")
		return id=="jam" and "The brake bites harder. Jessa resets the pawl. 'Support the runner, take the strain, then let go.'" or "The brake is jammed under the weight of the runner. Jessa stands by the cable."
	elseif id=="jack" then
		add("Release the brake.","jam")
		add("Take the load on the cable.","cable")
		return "The jack lifts the runner. The drum still carries the weight."
	elseif id=="cable" then
		add("Release the brake and recover the cargo.","release","recovered","tow")
		return "The cable draws tight. The pawl lifts clear."
	elseif id=="outward" then
		add("Turn back to the houses.","hello")
		return "The line runs straight into the open desert. Where would you leave the children while you fetched the others?"
	elseif id=="stove" then
		return "Ula: 'Here. This was the view I wanted.'\n'When you're gone?'\n'For my tea. Put it down before you spill it.'\nCold air rises through a crack by your feet."
	elseif id=="water" or id=="tea" then
		local memory=id=="water" and "Ula: 'Dad hung bottles on a string in there. Still cold enough, isn't it?'" or "Ula pours two cups. 'My father kept that kettle full for people off the last ship. I kept it because he never got to finish a cup himself.' She shows you where he lowered bottles to cool."
		return memory.." Beneath the lid is a gravity cistern. The channel still reaches town. It could store the condensers' surplus.\n'Come on. We're going home for supper.' Ask Siv to call the meeting."
	end
	return text[id]
end
return field
