-- Private readings. The shared room and its original entry effect never change.
local H={}
local replies={
	release={"You have leave to go, Senn. Your watch is over.","Senn reaches across you. For a moment you expect a hand on your shoulder. She takes the bowl.\n\n'Could you manage the door yourself? I have both hands full.'"},
	promise={"He sent word. He'll be home by morning.","'Morning.' She tries the word twice. 'I'll need the good cloth.'\n\nA corner of white linen slides across your reflection. 'You won't tell him I let it yellow?'"},
	quiet={"Leave without answering her.","You get as far as the latch before you hear her again.\n\n'There is no need to tip me, traveller. It's included in the price of the room.'"}
}
local after={
	release="The near bowl is back in its ring. It has a fine skin of dust. When you leave, the latch falls shut behind you without help.",
	promise="There is a fresh fold in the cloth each time you look. From the other side of the table, very softly, 'Has it gone light yet?'",
	quiet="The jug throws back one reflection. Something makes room for you all the same."
}
local advice={
	{"interview","Ask Den about the missing roll at the field set or through Reltha."},
	{"roll","At the house, look in the surveyor's basket just inside the door. Find Den's blue thread."},
	{"heard","Use the recorder in the surveyor's basket. Hear the sound after Den leaves."},
	{"pitcher","Examine the table set for two. Check whether anyone used the jug."},
	{"guestBowl","At the table, look underneath the two bowls. Which one gets used?"},
	{"setting","Reconstruct the places at the table. Who is expected to eat?"},
	{"order","Read the oldest order in the household chest opposite the table."},
	{"hands","Check the repairs inside the household chest. Follow the sewing."},
	{"authority","At the chest, fit the last repair to the original order. Who can end a watch?"},
	{"name","Open the visitors' register at the back of the room."},
	{"proof","Compare the entry with Den's copy in the basket by the door."},
	{"asked","Take the near place at the table. Look into the jug."},
	{"reply","At the table, decide how to answer Senn. You may leave the decision open."},
	{"threshold","Take Den's roll outside. Use the field set or speak to Reltha at the outpost."},
	{"returned","At the field set or Reltha's desk, return the roll and close Den's request."}
}
local function nextStep(f)
	for _,a in ipairs(advice) do if not f[a[1]] then return a[1],a[2] end end
	return nil,"Transfer approved. Den has his roll. You can visit the house again."
end

local function outside(id,f,add)
	if id=="offer" then
		add("Take the request. Put Den on the line.","accept","signed")
		return "Reltha Aiden  /  Den Iven catalogued the little house above Tulak Hord. He's asked for a transfer. Wants his sewing roll back first. Won't say why he left it.\n\nThe Ministry pays 500 credits for the field call. Watch the northern approach. Take company if you need it."
	end
	if id=="accept" or id=="call" then
		add("Why the transfer?","transfer")
		add("How will I know the roll?","thread","interview")
		return "Den  /  The room's been picked clean. I was sent to count the nail holes. Can you do me a kindness? There's a basket by the door. Don't sit down."
	end
	if id=="transfer" then
		add("Tell me about the roll, then.","thread","interview")
		return "Den  /  On the third night I took my supper on the step. On the fourth I walked all the way down to the port to eat.\n\nPlease. Just get the roll."
	end
	if id=="thread" then
		return "Den  /  Blue thread. My mother wound it round a tram ticket. I made a copy of the visitors' book on the recorder. Both in the basket.\n\nField set   -1108, -500. The house is just north of it."
	end
	if id=="outside" then
		add("Wrap the recorder in the sewing roll.","wrapped","threshold")
		return "Den is still on the line. For the first time since you met him you can hear the noise of the port behind him.\n\n'Is there any blue left?'"
	end
	if id=="wrapped" or id=="handover" then
		add("Send it back with the field mail. Close the request.","sent","returned")
		return "A whole tram ticket's worth. The roll fits in a standard sample sleeve. Den asks you to leave the space for reasons for transfer blank."
	end
	if id=="sent" or id=="receipt" then
		add("Ask Den where he's going.","posting")
		return "Reltha  /  I put 'field work complete'. He'll get his transfer. Your 500 credits are in the bank.\n\nDen has sewn the top button back on his coat. He's done it in blue."
	end
	if id=="posting" then
		if f.reply=="release" then return "Den  /  The day shift at Receiving. Reltha sent somebody up to close the house. Funny thing. All the linen had been put away." end
		if f.reply=="promise" then return "Den  /  Morning arrivals. Someone's been ringing the port every day at first light. Just wants to know if anybody came in overnight." end
		return "Den  /  Anywhere they have a mess hall. I don't much care for eating alone these days."
	end
end

local function basket(id,f,add)
	if id=="search" then
		add("Take the sealed Ministry tool kit.","tools")
		add("Unwind the blue thread on the ticket.","found","roll")
		return "A black tool roll with a Ministry seal. Under it, a bit of cloth pinned round a fare stub. The blue stitches are so small they look like a printed line."
	end
	if id=="tools" then
		add("Leave the seals alone.","search")
		return "An issue number, six probes and an inventory in Reltha's hand. Den asked for something his mother made."
	end
	if id=="found" or id=="record" then
		add("Play the last few seconds at half speed.","sound","heard")
		return "The tram ticket has a child's fare punched in it. In the cloth, a recorder.\n\nDen counts the holes. A buckle clicks. His boots go down the steps. The recording runs on."
	end
	if id=="sound" then
		return "Pottery touching stone. A short scrape. Then another, twice as long.\n\nDen  /  That's the bit. Listen again when you're at the table. I only put out one bowl."
	end
	if id=="compare" then
		add("Look for a signature in yesterday's photograph.","ink")
		add("Match the little burn on the edge of the page.","matched","proof")
		return "Yesterday Den photographed an empty line by a small triangular burn. The same burn borders your entry today. A new sheet could have been slipped into the book."
	end
	if id=="ink" then
		add("Check the paper itself.","compare")
		return "There's no writing. That could be a different leaf. Find a mark that belongs to this one."
	end
	if id=="matched" then
		return "The singed fibres fit, down to a loose curl. In the photograph there's an empty space. Today it has your name.\n\nDen  /  I got as far as the chair. She pulled it out for me."
	end
end

local function rules(id,f,add)
	if id=="open" then
		add("Read the master's order sewn into the lid.","first","order")
		return "Den's note  /  The lord of this house rode out to settle a rival's claim to the Valley. His seal was sold a week later. No record of his return.\n\nThe lining goes over the lip of the empty chest and down the outside."
	end
	if id=="first" or id=="stitches" then
		add("Look at the joins between the patches.","patch")
		return "Lay for me and for one traveller. Keep the house until I return.\n\nThe following line has been turned under. Four lengths of thread cross the fold."
	end
	if id=="patch" then
		add("One servant kept mending a single lining.","one")
		add("Each keeper taught the next to copy the order.","keepers","hands")
		return "At each join a practiced line of stitches runs beside a child's first crooked attempts. A little farther on the crooked hand grows steady. At the next seam it is the teacher's."
	end
	if id=="one" then
		add("Follow the child's hand to the next seam.","patch")
		return "The two threads sometimes pass through a single hole. Someone was showing a second pair of hands how to do it."
	end
	if id=="keepers" or id=="fold" then
		add("Only the master can relieve the watch.","lord")
		add("The traveller seated nearest the door can speak for him.","leave","authority")
		return "Four generations. The last keeper has sewn a name. Senn.\n\nUnfold the hem. 'In my absence the guest at the lower place speaks with my voice and may send the household to rest.'"
	end
	if id=="lord" then
		add("Read the exception again.","fold")
		return "The master left instructions for the evenings when he could not be there. The second place has a purpose."
	end
	if id=="leave" then
		return "A traveller could send them home. In the bottom of the chest, a stack of unused place cards. The visitors' register is at the back of the room."
	end
end

local function meal(id,f,add)
	if id=="jug" then
		add("Run a finger round the lip.","seal","pitcher")
		return "Two bowls, one close to the door, one farther in. On the jug a thin plug of red wax. The glaze is dark enough to catch your reflection."
	end
	if id=="seal" or id=="bowls" then
		add("Turn over the bowl nearest the door.","near")
		add("Turn over the bowl against the wall.","far")
		return "The seal runs unbroken from the stopper to the lip. No water has been poured. Under the bowls the stone carries two arcs, one twice as long as the other."
	end
	if id=="far" then
		add("Check its companion.","near")
		return "The far bowl lifts with a little pull. The foot has settled deep into its bed of dust. A short scrape as you put it back."
	end
	if id=="near" then
		add("Check the far place.","far")
		add("Draw the near bowl along the long arc.","seat","guestBowl")
		return "A pale ring underneath. Someone has taken this bowl out and put it away so many times the maker's mark is worn flat. There is a fresh thumbprint in the dust below the rim."
	end
	if id=="seat" or id=="test" then
		add("Two people have just eaten here.","supper")
		add("One place stays laid. The other is offered to a visitor.","visitor","setting")
		return "A long scrape. The second sound on Den's recording. You can reproduce the whole supper without breaking the seal. Who is the second place for?"
	end
	if id=="supper" then
		add("Account for the untouched jug.","test")
		return "Both sounds came from setting the bowls down. No sound of a stopper being pulled. No wet ring on the stone."
	end
	if id=="visitor" then
		return "When you draw the near bowl towards you, something draws the other one back a finger's breadth.\n\nAcross the room, a thread has come loose from the household chest."
	end
	if id=="sit" then
		add("Ask her name.","senn")
		add("Listen without turning round.","question","asked")
		return "The bowl comes easily to hand. In the curve of the jug a woman in a clean apron stands behind your shoulder. Her mouth moves. The first sound comes from just beside your ear."
	end
	if id=="senn" then
		add("Let her ask her question.","question","asked")
		return "'Senn, if it pleases you. My mother used to do the evenings. You'll forgive me if I get it wrong.'\n\nShe takes the loose blue thread off your sleeve."
	end
	if id=="question" or id=="answer" then
		for _,k in ipairs({"release","promise","quiet"}) do add(replies[k][1],"consider_"..k) end
		add("Give me a moment.","defer")
		return "Senn  /  Is he coming home tonight?\n\nYou have the lower place. You can speak for the master. Choose an answer to consider before committing to it."
	end
	local k=id:match("^consider_(%a+)$")
	if k and replies[k] then
		add(k=="quiet" and "Go quietly. Leave her watch undisturbed." or "Say it to Senn.","spoken","reply",nil,k)
		add("Consider another answer.","answer")
		add("Leave the decision open.","defer")
		return replies[k][1].."\n\nThis decision is final. The fee is the same for every answer."
	end
	if id=="defer" then return "She has waited a long time. A few more minutes will make very little difference. Come back to the table when you are ready." end
	if id=="spoken" then return replies[f.reply][2].."\n\nTake the roll outside." end
	if id=="again" then return after[f.reply] end
end

local stops={
	interview={"out","Speak to Den Iven.","call"},
	roll={"basket","Look for the sewing roll.","search"},
	heard={"basket","Listen to Den's recorder.","record"},
	pitcher={"meal","Examine the jug.","jug"},
	guestBowl={"meal","Compare the bowls.","bowls"},
	setting={"meal","Reconstruct the two sounds.","test"},
	order={"rules","Lift the lid.","open"},
	hands={"rules","Trace the stitching.","stitches"},
	authority={"rules","Turn back the last seam.","fold"},
	name={"ledger","Find the last visitor.","read"},
	proof={"basket","Check Den's photograph.","compare"},
	asked={"meal","Take the lower place.","sit"},
	reply={"meal","Answer Senn.","answer"},
	threshold={"out","Call Den from outside.","outside"},
	returned={"out","Return the sewing roll.","handover"}
}
local places={
	field="Ministry field set. The Sith house is just north of here. Reltha Aiden and Den Iven can be reached on the outpost channel.",
	reltha="Reltha  /  Den's on the other line. He asked me to keep this between the three of us.",
	basket="A Ministry basket. Someone has tucked a tram ticket into the weave.",
	meal="Two bowls, a table and a jug with a dark glaze.",
	rules="A linen chest with a thread hanging out of the lid.",
	ledger="A book lies open on the case. No dust on the last page."
}
local function notes(f,add)
	local _,step=nextStep(f)
	if f.heard then add("Recall the last sounds on the recorder.","sounds") end
	if f.authority then add("Read Senn's copy of the order.","copy") end
	if f.name then add("Check the visitors' book.","entry") end
	if f.reply then add("Remember the last exchange.","memory") end
	return step
end

function H.page(p,k,id,f,add)
	local out=k=="field" or k=="reltha"
	local current,step=nextStep(f)
	local text
	if id=="site" then
		text=places[k]
		if not f.signed then
			if out then add("A Request for Transfer - read the request.","offer")
			else text=text.."\nThe Ministry field set outside at -1108, -500 has the survey brief." end
		else
			local action=stops[current]
			if action and (action[1]==k or (action[1]=="out" and out)) then add(action[2],action[3]) end
			if out and f.returned then add("Ask Reltha about Den.","receipt") end
			if k=="meal" and f.reply then add("Look at the jug again.","again") end
			text=text.."\n\n"..step
		end
	elseif id=="markHouse" or id=="markPort" then
		text=id=="markHouse" and "Ministry field set   -1108, -500. The house stands just north at -1103, -486." or "Reltha Aiden   -1737, -669. Records and packing, Archaeological Outpost."
	elseif id=="notes" and f.signed then text=notes(f,add)
	elseif id=="sounds" then text="Pottery on stone. One short scrape, then a second twice as long. Den says he left only one bowl out."
	elseif id=="copy" then text="In my absence the guest at the lower place speaks with my voice and may send the household to rest.\n\nLast copy in the hand of Senn."
	elseif id=="memory" then text=replies[f.reply][2]
	elseif id=="entry" or (k=="ledger" and id=="read") then
		if not f.name then add("Read the line beside the burn.","entry","name") end
		if f.name then
			local name=CreatureObject(p):getFirstName()
			text="Guest at the lower place   /   "..((name and name~="") and name or "the bearer").."\nTime of arrival   /   Before supper\n\nThere is a thumbprint in blue ink beside the entry. You never signed."
		else text="Empty leaves. The book falls open near the back. The last line runs right up against a triangular burn." end
	elseif out then text=outside(id,f,add)
	elseif f.signed then
		if k=="basket" then text=basket(id,f,add)
		elseif k=="rules" then text=rules(id,f,add)
		elseif k=="meal" then text=meal(id,f,add) end
	end
	if not text then return end
	if id~="site" then add("Continue here.","site") end
	if f.signed and id~="notes" then add("Case notes and next step.","notes") end
	if out then add("Mark the house and field set.","markHouse",nil,"field") end
	add("Mark Reltha at the outpost.","markPort",nil,"reltha")
	return text
end

return H
