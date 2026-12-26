-- The Feeding Grounds and An Unnatural History. Readings live in the character's notebook.
local L={}
local sites={bundle=true,runners=true,gate=true,seal=true,vane=true,hide=true}
local field={lysa=true,radio=true,pack=true}
local models={sledge="loaded sledge",litter="prisoner litter",cart="ore cart"}
local returnRoute="Go back past the seal tray, keeper's recess and slide runners to the bundle. Return to Nara's torn pack and climb the two bends to the relay."
local lowWire="Follow the rim past the clawed opening. Take the low wire into the opposite passage. Find the slide runners just inside."
local crossing="Lysa  /  A second set of fresh prints on the plank. Same missing toe. Six has crossed the line again. Keep to the wire and leave the clawed opening alone."

function L.directions(f)
	if f.drawing then return returnRoute end
	if not f.slide then
		local action
		if not f.mask then action="Compare the mask."
		elseif not f.soles then action="Check the soles."
		elseif not f.ticket then action="Read the ticket in the boot."
		elseif not f.boots then action="Decide what to tell Bren."
		elseif not f.six then action="Match the three tracks."
		else action="Inspect the plank and bones." end
		return "From the torn pack, cross the lowest shelf to the other exit. Open Nara's bundle before the fork. "..action
	end
	if not f.runners then return lowWire end
	if not f.handler then return "Stay low. Pass the runners and follow the bend to the keeper's recess. Set the handler on the gate sketch." end
	if not f.seal then return "From the recess continue beneath the upper roost. Look for the seal tray beside the next passage." end
	if not f.vantage then return "Go through the opening beside the seal tray. Inspect the air vane just inside the nursery. Four shyracks live here." end
	if not f.nursery then
		local sign=not f.sheaths and "Study the wing sheaths." or not f.holds and "Measure the grips." or not f.fibres and "Inspect the fresh weave." or "Record the new nesting site."
		return "Stay near the entrance wall. Move from the vane to the sheltered nursery field set. "..sign
	end
	if not f.conclusion then return "At the sheltered field set, assemble the crate, barrier and slide on one drawing. Check your first reconstruction against the evidence." end
	return "Transmit the annotated drawing from the nursery field set. Lysa is waiting on the wire."
end

function L.notes(f,add)
	add("Trace the lower route and the way back.","lowerRoute")
	if f.mask then add("Read the missing-person reports.","reports") end
	if f.slide then add("Review Six and the feeding slide.","feedingNotes") end
	if f.runners then add("Unfold the enclosure drawing.","drawingNotes") end
	if f.drawing then add("Replay the return transmission.","secondCrossing") end
end

local function reports(f)
	local line="Tavi Orr, Dreshdae rigger. Mask identified by the folded copper patch. Fate unknown. Tovan Varo may recognise the repair."
	if f.boots then line=line.."\nSurveyor's boots. Returning to family in another crew's kit. Owner's presence unconfirmed." end
	return line
end

local function drawing(f)
	local line="Slide sketch  /  "..models[f.runners].."."
	if f.handler then line=line.." Handler behind the barrier." end
	if f.seal then line=line.." Ventilated crate under a Sith-period seal." end
	if f.nursery then line=line.." Shyracks nesting below the deserted roost." end
	if f.conclusion then line=line.." A live animal was kept and fed here. Species and ancestry unknown." end
	return line
end

local function bundle(f,add)
	if not f.mask then
		add("Compare the copper patch with the crew photographs.","photos")
		return "A breathing mask with a torn strap. Across the crack someone folded a copper patch and hammered it down in three little crescents. Bren sends the missing-person reports."
	elseif not f.boots then
		if not f.soles then add("Check the soles.","soles","soles") end
		if not f.ticket then add("Unroll the ticket tucked into the toe.","ticket","ticket") end
		if f.soles and f.ticket then
			add("Put the surveyor here with Tavi.","bootError")
			add("Exclude the boots. Equipment confirmed, fate unknown.","excluded","boots","self")
			add("Ask Bren why the boots should be excluded.","explain","boots","bren")
			return "Untouched soles. A return ticket from a later expedition. Whose presence does this second find establish?"
		end
		return "Two survey boots tied together by the laces. The surveyor on the missing list wore this size. There's paper inside one toe."
	elseif not f.six then
		add("Lay plate Four over the prints.","four")
		add("Try plate Five.","five")
		add("Fit plate Six to the split plank.","matched","six")
		return "Three steps. The outside toe of the left forefoot never touches down. Four has a short right foot. Five leaves a full fan. On Six the left outer toe curls clear of the ground."
	elseif not f.slide then
		add("Lift the plank on the drawing.","underPlank")
		return "A strip of stone ends at the turn. Move the lamp sideways and two grooves appear beneath the split plank. Little chips of bone fill the space between them."
	end
	add("Follow the low wire toward the nursery.","bearing")
	add("Read the feeding ground report.","feedingNotes")
	return L.directions(f)
end

local function gate(p,f,add)
	if not f.pulley then
		if CreatureObject(p):hasSkill("crafting_artisan_novice") then
			add("Artisan - read the return pulley.","artisan","pulley")
		end
		add("Fit a crossbar between the sockets.","sockets")
		return "Two sockets face each other across the passage. Beside them a person-sized recess has been worn smooth. One side of the chain shines."
	end
	add("Place the handler beside the food.","exposed")
	add("Place the handler in the recess.","keeper","handler")
	return "The chain drops down the back wall of the recess. Place the handler where one person could lift the gate, release the load and close it again."
end

local function seal(f,add)
	if not f.wingDust then add("Brush the fresh wing dust aside.","wingDust","wingDust") end
	if not f.cargo then add("Read the old cargo impression.","cargo","cargo") end
	if not f.wingDust or not f.cargo then
		return "The field set puts the old roost about 32 metres overhead. The upper perches emptied after the blows. Down here pale dust has settled over a hard oval in the stone."
	end
	add("A crate of spare tools.","tools")
	add("A live consignment. Leave the species blank.","living","seal")
	return "Reltha Aiden's catalogue matches the oval to a Sith-period transport fitting. The drawing has slats, a breathing aperture and a keeper outside. The lower corner with the cargo name has broken off."
end

local function threshold(p,add)
	if CreatureObject(p):hasSkill("outdoors_scout_novice") then
		add("Scout - locate the sheltered ledge by the drift.","shelter","vantage")
	end
	add("Read the airflow at the threshold.","airflow")
	return "Four shyracks use this dead end. Loose fibres run along the entrance wall and come to rest behind a low lip. A field set stands there. Watch for movement before you cross."
end

local function nursery(p,f,add)
	local c=CreatureObject(p)
	if not f.nursery then
		if not f.sheaths then add("Study the translucent wing sheaths.","sheaths","sheaths") end
		if not f.holds then
			if c:hasSkill("outdoors_creaturehandler_novice") then add("Creature Handler - compare the grip heights.","handlerEye","holds") end
			add("Measure the smaller grips.","holds","holds")
		end
		if not f.fibres then add("Look at the fresh weave under the lip.","fibres","fibres") end
		if f.sheaths and f.holds and f.fibres then
			add("Record a new nesting site. Leave it undisturbed.","nesting","nursery")
			return "Two sizes of grip, shed wing sheaths and fresh nesting fibres. A little clutch of down lifts in the draught. Nothing needs to come away with you."
		end
		return "The lip breaks the draught. You can see into the hollow without disturbing it. If the flock returns, your observations will still be here."
	end
	if f.conclusion then
		add("Transmit the drawing to Lysa. Receive 250 credits.","sent","drawing")
		return drawing(f)
	end
	if not f.crate then
		add("Draw the crate arriving with a live animal.","crateIn","crate")
		add("Draw the crate taking ore out.","ore")
		return "Fit the transport diagram to the enclosure. Its keeper stands outside the slats. Which way does the consignment travel?"
	elseif not f.barrier then
		add("Use the gate to hold the animal inside.","held","barrier")
		add("Put the keeper inside with the animal.","inside")
		return "Place the gate across the sockets. Remember where the chain came down."
	elseif not f.supply then
		add("Reconsider the slide sketch.","model")
		if f.runners=="sledge" then add("Draw the sledge delivering cut portions.","supplied","supply") end
		return "You pinned a "..models[f.runners]..". The runners went down heavy and came back light. Which load accounts for the identical cuts on the bones?"
	end
	if c:hasSkill("outdoors_bio_engineer_novice") then add("Bio-Engineer - assess what the seal proves.","lineage") end
	add("The Sith created the animals living here today.","created")
	add("An animal was brought here, confined and fed.","bounded","conclusion")
	return "The three pieces fit. Lysa has left one line blank on the drawing. What can she put under the keeper's hand?"
end

local replies={
	maskWrong="The surveyor's patch is round and held by four rivets. Check the folded edge in the other photograph.",
	maskFit="Bren  /  Tavi Orr. A Dreshdae rigger. That's the same repair. Something tore the strap in a struggle. All I can swear to is the mask. Tovan Varo at the quarry may know the family.",
	soles="The raised moulding seam on each sole is intact. One walk over this rock would have taken it off.",
	ticket="Repair ticket, second expedition. 'Return to surveyor's family. Tie the laces together this time.' The crew signed for the pair after the surveyor went missing.",
	bootError="Bren  /  Take another look at who signed the ticket. Those soles haven't even been outdoors.",
	excluded="You leave the surveyor off the list of people known to have reached this place. Under Tavi's name you enter 'Equipment confirmed, fate unknown.'",
	explain="Bren  /  Someone else carried those boots back for the family. They tell us where the searchers went. I'll put 'Equipment confirmed, fate unknown' against Tavi's name.",
	four="The short foot is on the wrong side. Four's trail ends deeper in the den.",
	five="Five leaves one mark too many. That trail also ends deeper in the den.",
	matched="Six. The same injured left foot you saw above. The plank has flexed under the weight. There is something pale beneath it.",
	scatter="A natural break leaves different edges. Turn the cut faces toward the light and try again.",
	portion="The cuts line up. Portion after portion travelled down the same two grooves before either expedition came here. Someone fed a captive predator.\nAn Unnatural History - follow the low wire past the fork.",
	clawed="Two level 100 terentateks guard the passage beyond the claw marks. Turn back. The investigation follows the rim around to the low wire. You can read everything from this side.",
	bearing=lowWire,
	sledgePin="You sketch a loaded sledge. Deep ruts downhill. Fine scratches on the return. Keep the sketch loose until the rest of the evidence is in.",
	litterPin="You pin a prisoner's litter over the runners. A short haul for a litter. Keep the sketch loose until you see the other end.",
	cartPin="You draw an ore cart on the runners. The grooves are smooth all the way along. Leave room to change the wheels.",
	artisan="The return pulley is oval with wear. Your thumb finds the polished side of the chain in the keeper's recess.",
	pulley="A cord through the return pulley hangs inside the recess. The chain is bright on the side that ran over the wheel.",
	exposed="From the feeding side you can touch the gate, but the chain is out of reach. Move the handler behind the stone.",
	keeper="From the recess a keeper could raise the barrier, send the load through and close it again. Continue round the bend to the lower roost and the seal tray.",
	wingDust="Fresh wing dust comes away on the brush. It has settled into every old cut on the seal.",
	cargo="You take an impression of the oval. A broken comb of five teeth circles the rim. Reltha finds the same missing tooth in her catalogue.",
	tools="Lysa  /  Stores can be fussy about a socket set. I've never seen them put a breathing hole in the box.",
	living="A live consignment. The name is lost. Go through the opening beside the tray and check the air vane. The nursery is a dead end.",
	draught="The centre of the passage takes the whole draught. Follow the fibres along the wall instead.",
	shelter="The fibres settle behind a low lip. Stay along the entrance wall and look for the upright nursery field set on the sheltered ledge.",
	sheaths="Thin, translucent sheaths catch on the rock. One still bends in the draught. No torn flesh or blood.",
	holds="Shallow grips sit a handspan below the deeper ones. The smallest toes barely scored the stone.",
	handlerEye="Two bands of wear. A small shyrack has been practising its grip beneath a larger one. At a later moult it will reach the higher band.",
	fibres="The inner layer is dusty. The outer fibres still have sap in them. One thread is from the torn glove at the fork.",
	nesting="Lysa  /  They're settling in. Leave them the thread. Bring up the drawing on the field set.",
	ore="The slatted crate has a breathing aperture and a keeper. What arrived in it needed air.",
	crateIn="You draw an arrow from the transport crate into the enclosure. The keeper stays outside.",
	inside="From inside the gate the keeper can't reach the chain. Look at the recess again.",
	held="With the bar down, the animal stays on the far side of the keeper's recess.",
	supplied="The sledge slides through the raised gate. The keeper hauls it back empty. The bone cuts match the width between its runners.",
	lineage="A transport seal tells you who shipped a crate. No surviving mark links its occupant to a living animal.",
	created="Lysa  /  Show me the mark that says the animal in that crate was an ancestor of Six. I'll wait.",
	bounded="Lysa  /  Someone paid to bring a living thing all the way out here. Then they cut a road through solid rock to keep it fed.\nYou  /  What was in the crate?\nLysa  /  I was hoping you'd tell me.",
	sent="Lysa  /  Drawing received. I've sent the 250 credits. Put my name beside the sounder. We drove the colony down here.\n\nHead back past the vane. Check the field set on the way to the bundle.",
	secondCrossing=crossing
}

local function detail(k,id,f,add)
	if k=="bundle" then
		if id=="photos" and not f.mask then
			add("Survey crew - four round rivets.","maskWrong")
			add("Tavi Orr - three hammered crescents.","maskFit","mask")
			return "Turn the mask until the strap hangs down. The copper wraps around the rim. Which repair fits the photograph?"
		elseif id=="underPlank" and f.six and not f.slide then
			add("Scatter the bones where a carcass fell.","scatter")
			add("Align the cut ends along the grooves.","portion","slide")
			return "The bones are deep in old mineral crust. Each has one flat end. Fit the pieces onto the drawing without shifting the plank."
		end
	elseif k=="gate" and id=="sockets" and f.runners and not f.pulley then
		add("Run a cord through the worn pulley.","pulley","pulley")
		return "The crossbar runs between the sockets. Raising it clears a space as wide as the slide."
	elseif k=="vane" and id=="airflow" and f.seal and not f.vantage then
		add("Stand in the centre of the draught.","draught")
		add("Follow the fibres to the lee of the lip.","shelter","vantage")
		return "The vane spins in the middle of the passage. At the wall, loose threads lie still. Where could you watch without blowing grit into the nests?"
	end
	if id=="model" and (k=="runners" or (k=="hide" and f.nursery)) and f.slide and not f.supply then
		if f.runners~="sledge" then add("Pin a loaded sledge.","sledgePin","runners","sledge") end
		if f.runners~="litter" then add("Pin a prisoner litter.","litterPin","runners","litter") end
		if f.runners~="cart" then add("Pin an ore cart.","cartPin","runners","cart") end
		return "The deep scoring runs down toward the feeding ground. The return side is barely scratched. The load went down heavy and came back light. Pin a reconstruction."
	end
end

local function inspect(p,k,f,add)
	if k=="bundle" then
		local text=bundle(f,add)
		add("Inspect the clawed opening from here.","clawed")
		return text
	end
	if not f.slide then return L.directions(f) end
	if k=="runners" and not f.supply then
		add(f.runners and "Revise the reconstruction." or "Trace the runners.","model")
		return "Upper track frame about 23 metres above. You are on the low wire. Deep grooves face the feeding ground. The return side is barely marked."..(f.runners and " Pinned sketch - "..models[f.runners].."." or "")
	end
	if k=="gate" and f.runners and not f.handler then return gate(p,f,add) end
	if k=="seal" and f.handler and not f.seal then return seal(f,add) end
	if k=="vane" and f.seal and not f.vantage then return threshold(p,add) end
	if k=="hide" and f.vantage then return nursery(p,f,add) end
	return L.directions(f)
end

function L.page(p,k,id,f,add)
	if sites[k] and not f.survey then
		if id=="site" then
			if k=="bundle" then add("Check the claw marks from a distance.","clawed") end
			if f.rescued then return "Nara marked the bundle. Take The Feeding Grounds at her pack or the field station before opening it." end
			return "Ministry survey site. The rescue crew works from the station at 449, -228. Keep away from the clawed passage."
		end
		if id=="clawed" then return replies.clawed end
	end
	if not f.rescued then return end
	if field[k] and not f.survey and (id=="site" or id=="below" or id=="safe") then
		add("Hear Lysa's offer - The Feeding Grounds.","offer")
	end
	if id=="offer" and field[k] and not f.survey then
		add("Take The Feeding Grounds.","undertake","survey")
		return "Lysa  /  Nara marked a bundle where she fell. Bren needs two names checked. I need a match for that foot. Will you take the survey book down? Keep out of the clawed passage."
	end
	if not f.survey then return end
	if id=="undertake" then return L.directions(f) end
	if id=="lowerRoute" then
		return "Torn pack > other end of the shelf > bundle > around the rim past the clawed opening > low wire > runners > recess > seal tray > vane > nursery set. Reverse the route to leave. No drops or jumps."
	end
	if id=="reports" and f.mask then return reports(f) end
	if id=="feedingNotes" and f.slide then return "Six crossed the plank on the injured left forefoot. The other trails end in the den. Cut portions slid down the paired grooves long before the Ministry surveys." end
	if id=="drawingNotes" and f.runners then return drawing(f) end
	if id=="site" and field[k] then
		add("Read the route from Nara's pack.","lowerRoute")
		add("Put Nara through from the infirmary.","infirmary")
		add("Ask about the feeding ground.","below")
		if f.drawing then
			add("Listen to the latest track report.","secondCrossing")
			if k=="pack" then return "Bren has signed for the report. To get out, take the steep passage up two bends to the middle relay. Retrace the wire past the roost." end
			return "Lysa has clipped your drawing to the survey order. Under 'Cause of disturbance' she has written 'Ministry percussion tests'. Her name is underneath."
		end
		add("Replace the field station marker.","mark")
		return L.directions(f)
	end
	if id=="site" and sites[k] then
		local text
		if f.drawing then
			add("Read the filed drawing.","drawingNotes")
			if k=="bundle" then add("Check the clawed opening from here.","clawed") end
			text=k=="hide" and returnRoute or crossing
		else
			text=inspect(p,k,f,add)
		end
		add("See the route and the way back.","lowerRoute")
		return text
	end
	if replies[id] then return replies[id] end
	return detail(k,id,f,add)
end

return L
