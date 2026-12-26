-- Dialogue is evaluated again on selection. Only links still offered can record a decision.
local D = {}
local greeting = {
	eda="Leave your cup upside down. Otherwise the wind puts a finger of sand in it before you've swallowed.",
	siv="Welcome to the Seventh Cup. That's the name of the place. You get one.",
	tovan="Tovan Varo. If you've come for a headstone, have the decency to bring the spelling.",
	apprentice="I can cut a square block now. The trick's to find the square bit before you start.",
	vossik="You have the eye of a collector. Here, hold this. How old do you think it is?",
	dorun="Mind the wire. I have the only cold cupboard in Dreshdae and I'd like it to stay that way.",
	jessa="Freight's late. You can wait in the Cup or you can wait out here and help me swear at it.",
	miren="Miren Sol. Supply registrar to the Imperial Ministry of Archaeology. I can release equipment against a properly witnessed return.",
	nemi="When the weather turns we hear the landing beacon from the old field. That port closed before I was born.",
	ula="Put your feet up. Siv thinks she's got a drinking house. That was my sitting room.",
	pell="Stand on that end of the pipe for me. If you hear a whistle, let go.",
	porter="West for the dead starport. Five and a half klicks northwest for the working one. Walk if you like sand."
}
local food = "object/tangible/food/monument_square/"
D.stock = {
	caf={"Seventh Cup caf",10,food.."caf.iff","siv"},
	stew={"Cup of fire stew",20,food.."stew.iff","siv"},
	sweet={"Wrapped bofa sweet",12,food.."bofa.iff","dorun"},
	cake={"Trail puffcake",15,food.."puffcake.iff","dorun"}
}

local function village(p,r,f,add)
	local line = greeting[r]
	if r=="eda" then
		if not f.started then
			add("Why are you measuring every cup?","debt")
		elseif f.agreement then
			line=f.agreement=="bore" and "First deep draw on the next freight day. I kept the old dipstick. I want my own reading." or "I put my name first on the digging rota. I know what happens if you let a foreman pick."
		elseif f.tea then
			add("Where do we decide about the water?","meetingWay")
		elseif f.fixed then
			line="Miren's got a drill head. Jessa needs a hand with the freight. I need a way to pay for one without selling the other."
		end
	elseif r=="pell" then
		if f.valve and not f.fixed then add("The ribbon pulled inward.","diagnose") end
		if f.recovered and not f.delivered then add("Fit the spindle from skid seven.","installed","delivered") end
		if f.delivered then line="Valve's tight. I can hear the pump taking great gasps of air." end
		if f.agreement=="bore" then line="Two spindles. There's one in the pump and one in the box. Would you look at that." end
		if f.agreement=="cistern" then line="The intake's off. First night I could hear someone snoring over the pump. It was me." end
	elseif r=="miren" then
		if f.fixed and not f.brief then add("What has the Ministry offered?","brief","brief")
		elseif f.brief and not f.census then
			if f.beds and f.consent and f.licence then add("Check the return before I send it.","forms")
			else line="Bring the keeper's bed count, the runner's consent and the quarry's guarantee. I'll wait by the radio." end
		elseif f.census then
			line=f.census=="households" and "Individual addresses on file. I gave the unregistered beds temporary numbers." or "Headcount accepted against Varo's licence. The next stone consignment stands surety."
			if f.agreement=="bore" then line=line.." The inspector comes with the first service crew."
			elseif f.agreement=="cistern" then line=line.." I've sent the refusal. The paperwork takes longer to clear." end
		end
	elseif r=="jessa" then
		if f.brief and not f.consent then add("What may I put on Miren's return?","consent","consent") end
		if f.fixed and not f.radio then add("What happened to the last shipment?","radio","radio") end
		if f.recovered then line=f.recovered=="tow" and "The pirates called back. Wanted to know how we got the brake off." or "That lot sent their compliments to the cook. I think they meant the man who gave them air." end
	elseif r=="tovan" then
		add("Do you know Kess Varo?","kess")
		if MorabandWatchers and readScreenPlayData(p,"MorabandWatchers","filed")=="carrier" then
			add("The Last Procession - how did the carrier trial go?","carrier_trial")
		end
		if MorabandCave and readScreenPlayData(p,"MorabandCave","mask")=="1" then
			add("I matched Tavi Orr's breathing mask in Shyrack Cave.","tavi")
		end
		if f.brief and not f.licence then add("Can the yard guarantee the count?","licence","licence") end
		if f.census=="quarry" then line="That row of white slabs is spoken for. Still sitting in my yard, mind." end
		if f.agreement=="cistern" then line=line.." Tomorrow's a digging day. We lose a whole order." end
	elseif r=="dorun" then
		if f.radio and not f.gear then add("Jessa needs a jack and a length of cable.","gear","gear") end
		if f.recovered=="trade" then line="[The fan winds down as Dorun lets go of the crank.] Speak quickly. The cream's turning."
		elseif f.recovered=="tow" then line="[The compressor hums.] Think I'll put the spare in the water office. They have the windows painted shut." end
	elseif r=="nemi" then
		if f.census and f.delivered and not f.tape then add("What's that tune on the recording?","tape","tape") end
		if f.tape then add("Play the skipping rhyme again.","rhyme") end
		if f.filled and MorabandAcademy and readScreenPlayData(p,"MorabandAcademy","filed")=="1" then
			add("Show Nemi the words inside Vassa's cup.","lookout")
		end
		if f.home then line="I recorded Gran singing it right through. There are three verses after the bit where we always stopped." end
	elseif r=="apprentice" then
		if f.tape and not f.shortcut then add("How did you play Red Sands?","shortcut","shortcut") end
		if f.filled and f.agreement=="cistern" then line="First cup from the repaired channel. Careful. It's colder than you think." end
	elseif r=="ula" then
		if f.tape and not f.rule then add("Tell me the rules of Red Sands.","rule","rule") end
		if f.rubbing and not f.home then add("Show her the crescent on the rubbing.","home","home") end
		if f.home and not f.walk then add("May I carry your kettle?","walk") end
		if f.walk and not f.tea then line="Meet me at the next stop. Ask for directions if you lose your way." end
		if f.tea then
			add("Did you decide where to scatter them?","ashes")
			if f.tea=="story" then line="Did I tell you why I kept that kettle? Your face says I did. Have a seat anyway." end
		end
	elseif r=="siv" then
		if not f.started then add("Who gets the water you put outside?","cup") end
		if f.brief and not f.beds then add("How many people live here?","beds","beds") end
		if f.tea and not f.agreement then add("Call the village meeting.","meeting") end
		if f.agreement=="bore" then line="Same price as yesterday. Do you want it with or without a receipt?" end
		if f.agreement=="cistern" then line="The back room's full of shovels. I hope somebody remembers where the beds went." end
		add("Any news from the lunch table?","news")
	elseif r=="vossik" then add("Appraise the stone.","stone") end
	for _,id in ipairs({"caf","stew","sweet","cake"}) do
		local item=D.stock[id]
		if item[4]==r then add(item[1].." ("..item[2].." cash)",id) end
	end
	add("Directions and my next stop.","directions")
	return line
end

local function meeting(f,id,add)
	if id=="meeting" then
		if not f.terms then add("Hear Miren's terms and Pell's figures.","terms","terms")
		elseif not f.objections then add("Hear the objections.","objections","objections")
		else
			add("Ask the people who signed the return.","voices")
			add("Review the two agreements.","vote")
		end
		return "[Siv takes the cups off the table. Eda puts a valve spindle in the middle.] You did the measuring. Tell us which risk you'd take. We do the voting."
	elseif id=="terms" then
		add("Who objects?","objections","objections")
		return "Miren: A deep intake. Parts and regular freight in exchange for dressed stone and access to production records.\nPell: The hotel's cistern can store our surplus by gravity. One dry season, yes. Two back to back? I wouldn't sign my name to that."
	elseif id=="objections" then
		add("Who already has a stake in this?","voices")
		add("Review both agreements.","vote")
		return "Tovan: An inspector can call my apprentices Imperial labour. How do I get them back?\nEda: Give me two dry summers and I'll have to pull every fruit tree in that lane. What jobs do we give them then?"
	elseif id=="voices" then
		add("Review both agreements.","vote")
		local a = f.census=="households" and "Siv: They have our addresses. I'd like something to arrive at mine besides a letter." or "Tovan: The Ministry already has a claim on my next shipment. It stays until the figures clear."
		local b = f.recovered=="trade" and "[Dorun stops cranking his fan.] I spent my spare to get us here. How many more do you think we have?" or "Dorun: There's a spare recycler for the well office. We saved that much."
		return a.."\n"..b
	elseif id=="vote" then
		add("Consider the Ministry bore.","bore")
		add("Consider the common cistern.","cistern")
		return "Eda: We can put a drill in the ground by next month. We can start digging the old channel tomorrow. Which would you put your name to?"
	elseif id=="bore" or id=="cistern" then
		local bore=id=="bore"
		add(bore and "Recommend the bore. Put it to a vote." or "Recommend the cistern. Put it to a vote.","signed","agreement",id)
		add("Read both offers again.","vote")
		return bore and "Regular freight, a deep intake and spares. The Ministry inspects production records and takes a regular allotment of dressed stone. The census stands." or "Local control of water and freight. Everyone takes a turn digging. Less planted land and no guaranteed delivery in a second drought. The census stands."
	elseif id=="signed" then
		local bore=f.agreement=="bore"
		local result=bore and "The hands go up. Eda signs the Ministry order." or "The hands go up. Eda passes the digging rota round."
		local mail=f.census=="households" and (bore and "Each registered house gets a delivery chit." or "Each registered house gets a letter acknowledging the refusal.") or (bore and "Tovan opens a service invoice against the quarry." or "Tovan reads the schedule for releasing his collateral.")
		return result.." "..mail.."\nSiv presses a clean cup into your hand. 'One more job. Fill the bowl at the north gate.'"
	end
end

local replies = {
	beds="Five at lunch. Two sleeping off night shift. Count those two as berths and I'll vouch for them. Ask for their names and you'll be here when they wake up.",
	consent="Jessa Rinn on a freight manifest. Nowhere else. The name I was born with has a warrant attached. I trust we understand each other.",
	licence="Count heads against my trading licence. My apprentices eat here and draw a share when we ship stone. We get the count wrong, the quarry pays.",
	radio="Pilot got out. Freight came down on chutes west of here. Now a pirate crew with a broken air recycler claims salvage. Ask Dorun for tackle. Follow the signal that moves when the wind picks up.",
	gear="Jack, cable and a spare recycler. Trade them the spare if you have to. If you tow the skid, support the runner before you put the load on the cable. Brake comes off last. Look for the chest east of the dead starport.",
	tape="Red Sands. The apprentice says you run away from the houses. My grandmother swears that's cheating. Ask them both. I'd like to finish the recording while there's still somebody to correct me.",
	rhyme="Face the cold wall. Walk until the second shadow. Leave your place for the one who comes back.",
	lookout="Nemi: 'Leave your place for the one who comes back. We used to play it until the last child was home.'\n'And if you couldn't find them?'\n'Then everybody went back.'\nShe copies the two lines side by side. She leaves the space for a date empty.",
	shortcut="Run straight out the south gate. I always got there first. Ula used to make me sit out the next game. Said I'd left half the children behind.",
	rule="You're the one going back. You get the little ones under the wall, then turn and fetch the rest. Start where you can see the whole house.",
	home="[Ula runs a finger along the white crescent.] We used to stand the kettle there. Would you walk me back? I've paid for my funeral. I'd like to choose the view before they scatter me.",
	ashes="On the path between the house and the hotel. Nemi says that's a lot of walking for a woman who asked to be left in peace.",
	meetingWay="Siv has the papers in the Seventh Cup. The big house southwest of here. Come in when you're ready.",
	news="[Two regulars are sharing a chair.] He says the freight whistle's gone sharp. She says he's gone deaf. They've been coming in to settle it every day for eleven years.",
	stone="[Vossik turns it over.] Genuinely ancient. You can tell by the way it's been outside since the planet cooled. I'd give you something for the case.",
	isolate="That shuts off half the village. We need a reading while the line's under pressure. Try again.",
	fixed="Pell: I've fixed that valve four times.\nEda: You told me three.\nPell: The first time I was still sure I'd fixed it.\nThe bypass holds. Ask Miren about emergency equipment and Jessa about the missing spindle, in either order."
}

function D.page(p,r,id,f,add)
	if id=="hello" then return village(p,r,f,add) end
	if r=="tovan" and id=="carrier_trial" and readScreenPlayData(p,"MorabandWatchers","filed")=="carrier" then
		local extra=" Nemi says she's next."
		if readScreenPlayData(p,"MorabandCave","rescued")=="1" then
			local method=readScreenPlayData(p,"MorabandCave","method")
			if method=="sling" then extra=" Nara told us how you let her direct the sling. Now the rider calls the lift."
			elseif method=="litter" then extra=" Nara showed us how you splinted her leg. We tried the litter with that extra width." end
		end
		return "Four apprentices carried a sack of stone to the gate. Second trip, one volunteered to ride. I took his corner."..extra
	end
	if r=="tovan" and id=="tavi" then
		add("Will you take the news to the family?","taviHome")
		return "[Tovan traces the little copper patch on the photograph.] My mother taught Tavi that fold. Three taps with the back of a spoon. She'd hear a leak before a gauge would."
	elseif r=="tovan" and id=="taviHome" then
		return "I'll go round after shift. I'll tell them where you found the mask. If they ask what happened to Tavi, I'll tell them we don't know."
	end
	if id=="home" and not f.walk then
		add("May I carry your kettle?","walk")
		return replies.home
	elseif id=="directions" then
		if f.started and not f.filled then add("Mark my next stop.","next") end
		if f.fixed and not f.census then add("Mark the next census contact.","countWay") end
		if f.fixed and not f.delivered then add("Mark the next freight stop.","freightWay") end
		add("The water steward.","steward")
		add("The Seventh Cup.","bar")
		add("Archaeological Outpost.","port")
		return "The Cup's in the big house. Eda works between the houses. The radio's by the antenna, the quarry crew beside the shed. No public shuttle here. I can mark one stop at a time."
	elseif id=="meetingWay" then
		add("Mark the Seventh Cup.","bar")
		return replies.meetingWay
	elseif id=="cup" then
		add("Who keeps the water running?","steward")
		return "Whoever gets here next. "..(f.drink and "You drank yours at the gate." or "Yours is still out there.").." Ask Eda how we keep it full."
	elseif id=="debt" then
		add("I'll check the three outlets.","start","started")
		return "We've lost a day's water. The quarry says they took their usual share. Before I call Tovan a liar, would you check the line for me? Two hundred and fifty credits for the fault."
	elseif id=="start" then
		return "[Eda gives you a dented measuring cup.] Use the service panels at the first two northern harvesters. Then try the return at number four, east of the wall. Take the readings to Pell outside the north gate."
	elseif id=="diagnose" or id=="isolate" then
		add("Isolate the well.","isolate")
		add("Shut off the condensers.","isolate")
		add("Test the bypass under pressure.","fixed","fixed")
		return replies[id] or "Then the well's taking water back from the condensers. Nobody stole it. We need to prove it before we open the common line. What shall I try?"
	elseif id=="brief" then
		return (f.recovered and "Skid seven. I have the serial." or "The shipment is overdue.").." I can put a bore head on the next transport. I need names, occupations and addresses or a licensed guarantor. Speak to Siv, Jessa and Tovan before sending me anything."
	elseif id=="forms" then
		add("Review the household return.","households")
		add("Review the quarry guarantee.","quarry")
		add("Put down the same address twice.","invent")
		return "The antenna's live. You can still leave without sending anything."
	elseif id=="invent" then
		add("Check the figures again.","forms")
		return "Same plot number. Unless the entire second shift sleeps in the chimney, I'll need that corrected."
	elseif id=="households" or id=="quarry" then
		add("Transmit this return.","sent","census",id)
		add("Go back without sending.","forms")
		return id=="households" and "Names, occupations and addresses of consenting householders. Two temporary berths. Jessa stays off the return. Individual deliveries become possible. Addresses stay on file even if the village refuses aid." or "Headcount only, secured against Tovan Varo's trading licence. Names stay local. Part of the next stone shipment remains pledged until the count clears, even if the village refuses aid."
	elseif id=="sent" then
		return "Transmission acknowledged. "..(f.delivered and "Nemi's been waiting to get back on the radio. She wants you to hear a recording." or "Check with Jessa about that spindle.")
	elseif id=="installed" then
		return "[Pell lets the pump run. A cough. Another.] Valve holds. Well's drawing air. We'll need another source before the dry season. "..(f.census and "Nemi wants you to hear a recording." or "See Miren by the antenna about the return.")
	elseif id=="walk" then
		add("Walk with Ula from the south gate.","depart","walk","together")
		add("Meet her at each stop.","depart","walk","meet")
		return "South gate first, then the shuttle landing southwest of town. The kitchen was just beyond. I'll get there in my own time."
	elseif id=="depart" then
		return "Take the kettle. Both hands. And if you tell anybody I'm doing this for the exercise I'll make you polish it. Look for the survey post at the south gate."
	elseif id=="kess" then
		local file=readScreenPlayData(p,"MorabandMinistry","ending")
		if file=="release" then return "[Tovan calls eight names. The apprentice answers to the ninth.] That's how we did it when she brought the copy home." end
		if file=="seal" then return "She wrote to say the Ministry sealed it. Do you happen to know whether a tradesman can apply for reading clearance?" end
		return "My daughter. First cast she brought me was a little plaster thumb. Pulled the whole thing out of the mould before she thought to take her hand out."
	end
	return replies[id] or meeting(f,id,add)
end

return D
