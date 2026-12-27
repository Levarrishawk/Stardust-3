-- Public handling is independent of the Low Quay claim. The cases beside
-- the carvings also carry the field circuit if an actor is unavailable.
local Wings=require("screenplays.moraband.reliquary_wings")
local Door=require("screenplays.moraband.reliquary_door")
local Owner=require("screenplays.moraband.reliquary_owner")
local Pack=require("screenplays.moraband.reliquary_pack")
local Vigil=require("screenplays.moraband.reliquary_vigil")
local C={}
local hall=Door.hall
local function contact(k)
	return hall(k) or k=="bex" or k=="reliquary" or k=="stands"
end
local function matched(f) return f.wave and f.dots and f.square end
local function ready(f) return f.claim and f.picture and f.supports and matched(f) and not f.paired end
local readings={little="A little bell",print="A picture of a bell",strong="A man of extraordinary strength"}

function C.valid(k,f,flag,value,page)
	if flag=="claim" then return contact(k) and page=="offer" end
	if flag=="paired" then return contact(k) and ready(f) and page=="count" end
	if hall(k) then
		if flag=="cord" then return page=="scale" end
		if flag=="thumb" then return f.cord and page=="cord" end
		if flag=="theory" then return f.thumb and not f.paired and page=="thumb" and readings[value]~=nil end
		if flag=="picture" then return f.theory and page=="border" end
	elseif k=="stands" then
		if flag=="turned" then return page=="hang" end
		if flag=="supports" then return f.turned and page=="rotated" end
		if flag=="wave" or flag=="dots" or flag=="square" then return f.supports and page==flag end
	end
	return Wings.valid(k,f,flag,value,page) or Door.valid(k,f,flag,value,page) or Owner.valid(k,f,flag,value,page)
		or Pack.valid(k,f,flag,value,page) or Vigil.valid(k,f,flag,value,page)
end

function C.hello(k,f)
	if k=="p4" then
		if f.lifted then return "The door has passed inspection. Another skid has been authorised.","Show me the practice load." end
		if f.packJob then return "The piece marked UP is still on the floor. Is that correct?","Let's check the load." end
		return "The Ministry has given me one crate. I have requested a definition of 'everything' suitable for transport.","What have you been asked to pack?"
	end
	if k=="sera" then
		if f.settlement then return "I have three replies to write. I can show you what I sent to Low Quay.","May I see the file?" end
		if f.returned then return "I've sent out three of those forms this week. I'll need their addresses again.","Go over the entry with me." end
		if f.bothLedgers then return "The bell was already in pieces. What did the man in the picture carry away?","Show me the return." end
		if f.paired then return "Two entries for one bell. I'm going to need a longer desk.","May I see the inventory?" end
		return "I've found the man who signed for it. Now I need someone to explain the size of his hand.","Show me the Low Quay claim."
	end
	if f.settlement then
		return f.settlement=="bell" and "I sent you the sound of the first practice call." or "Did you get my message about the other landing?","Put Low Quay through."
	end
	if f.returned then return "I can fold a bell small enough to post now. Try calling the night crew with it.","Show me what came back." end
	if f.shortfall and not f.reply then return "Was the iron tongue mentioned anywhere?","Let's check the iron entry." end
	if f.paired then return "Leave the tongue out and the bell just sits there, looking expensive.","How do the two pieces fit?" end
	return "A boat can call till it runs out of air. The chain crew need to hear it up on the quay.","What's the cord for?"
end

local function nextStep(f)
	if f.paired then return Wings.status(f) end
	if not f.claim then return "Sera is taking enquiries about the Low Quay bell. Ask at the desk in 02, the table in 03, the reader or Bex's station. Handling the copies costs nothing." end
	if not f.picture then
		if f.theory then return "At the desk in 02 take a rubbing of the great seal's border." end
		if f.thumb then return "Give Sera a first reading of the picture at the desk in 02. You can change your mind." end
		if f.cord then return "Use the man's fingers for scale at the desk in 02." end
		return "Go straight through 01. At the desk in 02 lay Tavi's cord across the messenger's picture."
	end
	if not f.supports then
		if f.turned then return "At the tracing table in 03 check the opposite row for a second fitting." end
		return "Facing the great seal in 02, turn right. Use the tracing table in 03 to test the supports."
	end
	if not matched(f) then return "At the tracing table in 03, match the three surviving marks across the aisle. Ask Tavi to hold one piece still if you like." end
	return "Compare the two wave entries with Sera. Use the tracing table, claims desk, reader or Bex's circuit."
end

local function evidence(f,add)
	if f.picture then add("Picture and border.","picture") end
	if f.supports then add("The two rows.","opposite") end
	if f.wave or f.dots or f.square then add("Review the matched fittings.","findings") end
end

local function actions(k,f,add)
	Owner.open(f,add)
	Door.open(f,add)
	if contact(k) then
		if not f.claim then add("The Empty Pedestals - hear the claim.","offer")
		elseif ready(f) then add("Compare Sera's two wave entries.","count")
		elseif f.paired then add("Review the Low Quay finding.","filed") end
	end
	if hall(k) then
		add("Compare the picture with Tavi's cord.","scale")
		if f.theory and not f.picture then add("Copy the border of the seal.","border") end
		if f.thumb and not f.paired then add("Consider another reading.","thumb") end
	elseif k=="stands" then
		add("Read the supports.","templates")
		if f.turned then add("Review the turned tracing.","rotated") end
		if f.supports then add("Pair the fittings across the aisle.","pairs") end
	end
end

local function desk(k,id,f,add)
	if id=="offer" then
		add("Hear Sera's account.","registrar")
		add("Hear Tavi's account.","engineer")
		add("Let them talk it over.","together")
		add("Look at the picture.","preview")
		add("Examine Tavi's cord.","knot")
		if not f.claim then add("I'll trace the Low Quay offering.","accepted","claim") end
		return "Sera Venn, a registrar from the Repository, has a receipt for a bell. Tavi Orl has come from the ferry landing at Low Quay on Delren to collect it. Sera says the town already did."
	end
	if id=="accepted" then
		actions(k,f,add)
		return "Sera puts your name on a fresh claim sheet. 'Tell me what went on those stands. The account can wait.'\n"..nextStep(f)
	end
	if id=="registrar" or id=="engineer" or id=="together" or id=="preview" or id=="knot" then
		if contact(k) then add("Back to the Low Quay claim.","offer") end
		if id=="registrar" then
			add("Ask to see the picture.","preview")
			return "'The Repository sent me to clear the oldest claims. I find a return, I send a letter, one family comes off the waiting list. First time anybody's come all this way to tell me I was wrong.'"
		elseif id=="engineer" then
			add("Show me the knot.","knot")
			return "'A boat in trouble calls at the chain. Our bell used to turn out the crew. The cooperative sent me with the measurements. I brought enough cord to take a second set.'"
		elseif id=="together" then
			return "Tavi: 'I've come for our bell.'\nSera: 'I'm afraid your people collected it.'\n'When?'\n'It doesn't say. I have a picture of the man taking it home.'\n'How many men?'\n'One.'\n'It took eight of us to get the FRAME down.'"
		elseif id=="preview" then
			if hall(k) then add("Lay out the original field sheet.","scale") end
			return "A little figure walks out beneath a great seal. In one hand he carries a bell. Beneath it the registrar has pencilled a single word. RETURNED."
		end
		return "Tavi ties a knot against the desk, leaving a short tail. 'You leave it long and it catches on the chain. This one here is the width between the uprights at home.' Sera slides her cup inside the knot."
	end
	if id=="filed" and f.paired then
		add("See the three matches.","findings")
		add("Read the opening exchange again.","together")
		return "One offering in two entries. Sera opens the harbour ledger beside the keeper's accounts. She marks six places unknown.\nSera: 'Two entries for a bell. How many did they make for a man?'\nTavi: 'Try looking him up under boats.'"
	end
	if id=="count" and ready(f) then
		add("Two entries must mean two bells.","twins")
		add("One offering in two entries.","filed","paired")
		add("Assign a pair to every stand.","guess")
		add("Leave the sheet unsigned.","book")
		return "Sera reads down the inventory. 'Forked wave, one. Forked wave, one. That's twice I've counted Low Quay.' Tavi lays the three matches beside it. What belongs on your claim sheet?"
	end
	if id=="twins" or id=="guess" then
		add("Try the inventory again.","count")
		return id=="twins" and "Tavi sets one heavy support beside one very narrow pivot. 'Hang the second bell from that pin and it'll be on the floor by supper.'"
			or "Half the positions have no readable partner. Sera leaves the spaces blank. 'If you put a name there I'll have to send somebody a letter.'"
	end
end

local function picture(k,id,f,add)
	if id=="picture" and f.picture then
		add("Look at the messenger again.","preview")
		if k=="stands" then add("Read the supports.","templates") end
		if contact(k) and ready(f) then add("Read the wave entries.","count") end
		return "The messenger's thumb covers half the rim. A forked wave shows beyond his nail. Your field sheet holds the border of the great seal.\nProvisional reading: "..readings[f.theory].."."
	end
	if not hall(k) then return end
	if id=="scale" then
		if f.cord then add("Compare the knots again.","cord") else add("Lay the cord across the drawing.","cord","cord") end
		add("Why this knot?","knot")
		return "The messenger walks under a great seal. Tavi uncoils a length of cord on the desk. Two knots mark the width of the new bell frame at Low Quay."
	end
	if id=="cord" and f.cord then
		if f.thumb then add("Look at the man's fingers.","thumb") else add("Use the man's fingers for scale.","thumb","thumb") end
		return "The second knot falls well past the edge of the page. 'That's a modern frame,' says Sera. 'And I couldn't tell you how tall the gate was.' Tavi taps the hand round the bell. 'Use something we both have.'"
	end
	if id=="thumb" and f.thumb then
		if not f.paired then
			add("A little bell.","reading","theory","little")
			add("A picture of a bell.","reading","theory","print")
			add("A man of extraordinary strength.","reading","theory","strong")
		else add("See your original reading.","picture") end
		return "His thumb covers half the width of the rim. Just beyond the nail a wave forks in two. Tavi knows the short end of the knot in his sleeve. What could he be carrying?"
	end
	if id=="reading" and f.theory then
		add("Try another reading.","thumb")
		add(f.picture and "Check my field sheet." or "Take the seal's border.","border")
		if f.theory=="strong" then return "'Big lad,' says Tavi. 'Where do you suppose he bought gloves?' Sera adds a question mark in the margin." end
		if f.theory=="little" then return "'A handbell would fit,' says Tavi. 'I'd like to see where they'd hung the big one.' Sera marks the reading provisional." end
		return "Sera turns the drawing edge on. 'A picture of a man holding a picture. I'd want to see the other side before I put that in a letter.'"
	end
	if id=="border" and f.theory then
		if f.picture then add("Review the tracing.","picture") else add("Rub the clipped corner onto the sheet.","picture","picture") end
		return "Tavi holds the field paper against the low edge of the great seal. The border runs straight and then clips one corner. The same turn shows above the messenger's head."
	end
end

local sets={
	wave={"Forked wave","suspension ears","worn iron pivot","Two ears carry the bell. The pivot is worn on the inside where the tongue swung."},
	dots={"Three dots","balance beam","nested weights","A beam and its little stack of weights. The smallest nests inside the next."},
	square={"Split square","staff foot","square seal","The seal turns a quarter turn and locks into the foot of a magistrate's staff."}
}
local order={"wave","dots","square"}
local function pairsPage(k,id,f,add)
	if id=="findings" then
		local lines={}
		for _,mark in ipairs(order) do
			if f[mark] then lines[#lines+1]=sets[mark][1].." - "..sets[mark][4] end
		end
		if k=="stands" then add("Return to the tracings.","pairs") end
		if contact(k) and ready(f) then add("Compare the two wave entries.","count") end
		return table.concat(lines,"\n")
	end
	if id=="opposite" and f.supports then
		if k=="stands" then add("Match the maker marks.","pairs") end
		return "Across the aisle a thin iron pivot has worn a narrow channel. Its mark is a wave with two tips. The same fork appears on the support with two ears."
	end
	if k~="stands" then return end
	if id=="templates" then
		add("Try a vessel resting on its base.","heel")
		add("Try an object hung between two ears.","hang")
		add("Try a staff standing on its end.","socket")
		return "Three templates lie over the drawing of a pedestal. Pressure shows as a dark line. Most of the centre is clear. The tracing is upside down."
	end
	if id=="heel" or id=="socket" then
		add("Take another template.","templates")
		return id=="heel" and "The vessel needs a continuous heel. Here the ring fades to nothing between two dark patches."
			or "The staff would leave a deep central socket. The point skates across smooth stone. Keep that template for another stand."
	end
	if id=="hang" then
		if f.turned then add("Turn the tracing again.","rotated") else add("Rotate the tracing half a turn.","rotated","turned") end
		return "The ends of the hanging template catch two pressure marks. The heavy edge of the tracing is still on top."
	end
	if id=="rotated" and f.turned then
		add("Assume the opposite stand held another vessel.","second")
		if f.supports then add("Check the far row again.","opposite") else add("Check the far row.","opposite","supports") end
		return "Turned round, the two opposed scars sit high on either side of a clear centre. Something hung here. What about its neighbour across the aisle?"
	end
	if id=="second" then
		add("Look back at the two high scars.","rotated")
		return "'I'd want another set of ears before I promised Sera a second vessel,' says Tavi."
	end
	if not f.supports then return end
	if id=="pairs" or id=="guided" then
		for _,mark in ipairs(order) do
			local m=sets[mark]
			if not f[mark] then add(m[1].." - hold the "..m[2].." still.",mark) end
		end
		if f.wave or f.dots or f.square then add("Read my matches.","findings") end
		if matched(f) then
			if contact(k) and ready(f) then add("Compare Sera's two wave entries.","count")
			elseif not f.claim then add("Call Sera about the Low Quay claim.","offer") end
			return "Three pairs occupy six positions. The other six have no readable partner. "..nextStep(f)
		end
		if id=="guided" then
			return "Tavi pins the near sheet in place. 'Watch the cut, not the size. Follow the wave to a swinging tongue, the dots to smaller and smaller weights, and the square to a seal.'"
		end
		add("Have Tavi guide the comparison.","guided")
		return "Six readable marks across two rows. Hold one fitting steady. Choose its partner on the other side. Each pair goes on your own sheet."
	end
	if sets[id] then
		local m=sets[id]
		for _,other in ipairs(order) do
			local label="Try the "..sets[other][3].."."
			if id==other then add(label,"fit_"..id,id)
			else add(label,"miss_"..id.."_"..other) end
		end
		add("Ask Tavi to hold the sheet.","guided")
		return m[1].." / The "..m[2].." is pinned down. Across the aisle a wave curls around a thin groove, three dots sit inside a little stack of rings and a square ends in a locking notch."
	end
	local mark=id:match("^fit_(%a+)$")
	if mark and f[mark] then
		add("Back to the two rows.","pairs")
		if contact(k) and ready(f) then add("Compare the two wave entries.","count") end
		return sets[mark][4]..(matched(f) and "\n"..nextStep(f) or "")
	end
	local near,far=id:match("^miss_(%a+)_(%a+)$")
	if near then
		add("Keep the "..sets[near][2].." in place.",near)
		add("Ask Tavi for a hand.","guided")
		if near=="wave" and far=="square" then return "The seal looks just the right size. Give it a turn. It spins in the socket and leaves a gap wide enough for a finger." end
		return "The "..sets[far][3].." carries a different mark. Tavi brings the two cuts edge to edge. One continues past the other."
	end
end

local welcome={
	bex="Bex Delata / 'I've measured that wall from both sides. If you open the great door I'll have to put quite a lot of the building back up. Want the registrar on the line?'",
	reliquary="Sith Reliquary / Sera Venn is on the field circuit. Look west and a little south for the four stone custodians. Watch for Wraids and Tuk'ata on the approach.",
	gate="01 / Four keepers, two ochre lines and a visitor case. Follow the lines to Sera's desk in 02. Turn back between the keepers to leave.",
	p4="P4-K / 'One crate. I am making a list of the things that won't fit.'",
	sera="Sera Venn / 'Registrar, on loan from the Repository. Tavi, if I move this knot, can I have my cup back?'",
	tavi="Tavi Orl / 'Ferry engineer. Low Quay, Delren. If you need to know how wide something is, I've got a piece of cord.'",
	desk="02 / Hall of the Four. The registrar's desk holds a picture, a coil of cord and a cup of tea. Both visitors are on the field circuit.",
	radio="02 / Spare field transmitter. Call Sera Venn or Tavi Orl and use the copies beside the set.",
	stands="03 / Twelve stands in two rows. Tavi's tracing board spans the aisle on paper. The scratches on the stone are much easier to see here."
}
local function directions(k,id,add)
	if id=="map" then
		add("Approach and wildlife.","approach")
		add("Mark the forecourt reader.","reader",nil,nil,"reliquary")
		add("Mark Bex Delata at the outpost.","bexPost",nil,nil,"bex")
		add("Show the way out.","exit")
		return "Face into the building. Go straight through 01 to 02. Right: 03 - 04 - 05 - 06 - 10. Left: 07 - 08 - 09 - 10. A direct passage joins 07 and 09. Both wings reach the rear. The great door in 02 is solid."
	end
	if id=="approach" or id=="reader" then return "Forecourt reader -1452, -941. Look west and a little south for the four keepers near -1482, -949. Wraids and Tuk'ata roam the ruins. Take an escort if you need one. The desk is straight through 01." end
	if id=="bexPost" then return "Bex Delata, Archaeological Outpost, -1679, -686. Leave through 01 and follow the terrain northwest." end
	if id=="exit" then
		if k=="bex" or k=="reliquary" then return "You are outside. Bex is at -1679, -686." end
		local path=Wings.exit(k) or k=="stands" and "03 - 02 - 01" or hall(k) and "02 - 01" or "01"
		return path..". Follow the ochre lines out between the keepers. The great seal in 02 is a dead end."
	end
end

function C.page(p,k,id,f)
	local rows={}
	local function add(label,dest,flag,value,way)
		rows[#rows+1]={label,dest,flag,value,way}
	end
	local body
	if id=="site" then
		body=welcome[k] or Wings.greeting(k)
		Wings.open(k,f,add)
		actions(k,f,add)
		Pack.open(k,f,add)
		Vigil.open(k,f,add)
		if k=="gate" or k=="p4" then
			add("Read P4-K's packing list.","list")
			add("Where is the registrar?","station")
		end
		if hall(k) or k=="gate" or k=="p4" then
			add("Ask about the four keepers.","keepers")
			add("Press an ordinary seal in packing foil.","foil")
		end
		if contact(k) then
			add("Speak to Sera Venn.","registrar")
			add("Ask Tavi about her knot.","knot")
			add("Hear the two accounts together.","together")
		end
	elseif id=="xIndex" then
		add(f.lifted and "P4-K's practice skid." or "This End Up - P4-K.","pCase")
		add(f.delivered and "The porter's sketch and letter." or "A Place in the Queue - sketch.","vCase")
		if f.returned and hall(k) then add("Make a practice impression.","dPractice") end
		if f.settlement then
			if hall(k) or k=="gate" or k=="p4" or k=="reliquary" then add("Hear Tavi's call.","oCall") end
			add("Sera's three letters.","oLetters")
			add("Review Low Quay's docket.","oDocket")
		end
		if f.plate then add("Hold the little bell up to the light.","xRim") end
		body="Visitor case / P4-K's skid is in 01 and 05. Sera's sketch is in 01 and 02. You can do either job without taking the Low Quay claim. The field desk and press are in 02."
	elseif id=="xRim" and f.plate then
		add("Slide my thumb over half the rim.","xHand")
		body="Raise the foil against the lamp. Light gets through a pinhole just above the fork of the wave."
	elseif id=="xHand" and f.plate then
		add("Close the field book.","site")
		body="The wave shows just beyond your nail. For a moment your hand is the one in the picture."
	elseif id=="list" then
		Pack.open(k,f,add)
		add("Where is the registrar?","station")
		body="P4-K / 'Refused for carriage: one hot drink without a lid. Four custodians, owing to their weight. One Sith Reliquary, owing to the difficulty of putting it inside its own crate.'"
	elseif id=="station" then
		body="Follow the two ochre lines into the next room. Look left of the gilded circle for the claims desk. The spare transmitter there can reach both Sera and Tavi."
	elseif id=="keepers" then
		Vigil.open(k,f,add)
		body="The stone custodians stand in fours, outside and in. Sera's first instruction was to take down the name of the person in charge. 'They've been wonderfully discreet.'"
	elseif id=="foil" then
		add("Smooth it flat and try again.","foil")
		body="Press the Ministry stamp into a scrap of soft packing foil. Turn it over. The little freight crate on the stamp stands out just enough to catch a fingernail. P4-K wants its packing back."
	elseif id=="book" then
		actions(k,f,add)
		if not contact(k) and f.paired then add("Review the Low Quay finding.","filed") end
		evidence(f,add)
		body=nextStep(f)
	elseif id=="help" then
		if k=="stands" and f.supports and not matched(f) then add("Have Tavi hold a tracing.","guided") end
		body=Wings.hint(k,f) or nextStep(f).."\n"..(k=="stands" and "Try the hanging template. Rotate the sheet, then compare the marks on the far side." or "The two knots are a guess. Compare the bell with the man's own hand and copy the clipped border.")
	else
		body=directions(k,id,add) or desk(k,id,f,add) or picture(k,id,f,add) or pairsPage(k,id,f,add)
			or Wings.page(p,k,id,f,add) or Door.page(p,k,id,f,add) or Owner.page(k,id,f,add)
			or Pack.page(p,k,id,f,add) or Vigil.page(k,id,f,add)
	end
	if not body then return end
	if id=="dFiled" or id=="ledgers" then Owner.open(f,add) end
	if id=="book" or id=="help" or (id=="oCase" and f.settlement) then
		add("P4-K, the sketch and return visits.","xIndex")
	end
	if id~="ledgers" and id~="gFiled" and id~="sFiled" and id~="gTerms" and id~="sProof" and (f.paired or id=="book" or Wings.exit(k)) then
		add(f.paired and "Open the two Low Quay ledgers." or "Review wing observations.","ledgers")
	end
	if id~="book" then add("My field book.","book") end
	if id~="help" then add("Show me.","help") end
	if id~="map" then add("Directions and waypoints.","map") end
	if id~="map" and id~="exit" then add("Find the way out.","exit") end
	if id~="site" then add("Continue here.","site") end
	return body,rows
end

return C
