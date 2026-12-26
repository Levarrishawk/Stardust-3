-- What Sleeps Below. The same kit stays in the world for every rescue party.
local Lower=require("screenplays.moraband.shyrack_history")
local Final=require("screenplays.moraband.shyrack_specimen")
local C={}
local function directions(f)
	if f.specimen then return Final.directions(f) end
	if f.survey then return Lower.directions(f) end
	if not f.started then return "Ask Lysa Dren or use the field set at 449, -228, west of the cave mouth." end
	if not f.wire then
		if f.rope and f.glove then return "At either coil in the fork, decide which line to follow. The pack tunnel is dangerous." end
		if f.rope then return "Cross the fork to the instrument wire. Look for the torn glove." end
		if f.glove then return "Check the search rope across the fork. Stop at the coil. There are tuk'ata beyond it." end
		return "Go east from the field set. Descend to the fork. Inspect both lines before taking a tunnel. Beware the pack on the right."
	end
	if not f.dust then return "From the fork take the wire on the left as you enter. Keep to the rim around the drop. Check the perch samples on the far lip." end
	if not f.contact then
		if f.cut and not f.isolated then return "Reseat the thin plug at the instrument case just past the roost. Leave the thick one out." end
		if f.isolated then return "Someone is tapping. Take the call at the silent instrument case beyond the roost." end
		return "Follow the rim past the perch samples to the opposite exit. Find the instrument case partway down the bend."
	end
	if not f.track then return "Descend past the silent case. Inspect the track frame by the wire in the next broad chamber." end
	if not f.level then return "Follow the crossing cable into the narrow gallery. Find the upright middle relay near the far end." end
	if not f.reached then return "Pass the relay and follow the switchback down both bends. Look for a torn pack under the relay. Never jump." end
	if not f.rescued then return f.method and "Confirm the handover at Nara's torn pack on the lowest shelf." or "Nara is at the torn pack under the relay. Arrange the lift there." end
	return "Nara is out. For the surface, take the steep bends back up to the relay. Retrace the wire past the case and perch."
end

local function notes(f,add)
	if f.specimen then Final.notes(f,add) end
	if f.survey then Lower.notes(f,add) end
	if f.wire then add("Unfold the route sketch.","sketch") end
	if f.dust then add("Compare the colony sketches.","colony") end
	if f.map or f.contact or f.altitude then add("Look at Taelan's plan.","plan") end
	if f.level then add("Read the three heights.","section") end
	if f.rescued then add("Call the infirmary.","infirmary") end
	return directions(f)
end

local function surface(k,f,add)
	if k=="orderly" or k=="taelan" then
		add("Mark the Shyrack Cave field station.","mark")
		if k=="taelan" then
			if not f.map then add("Take a copy of the search map.","plan","map")
			else add("Read the search map.","plan") end
			if f.hammerReturned then return "[Taelan turns the map on its edge.] The fold puts the search party above the relay. I've struck the straight line off every crew copy." end
			if f.rescued then return "I was standing right over her. Crossed out the word 'attack' on my report. I wish I could take back the hammering." end
			return "We followed the rope. Pack prints all round us. Her signal was so strong I could hear it in my teeth. I told the men to break through."
		end
		if f.rescued then return "Peth's in the infirmary. She's taken my call button apart. Says the contacts were dirty." end
		local old=f.oldRoost and "You told me to look where the dust was falling. This morning it stopped. " or ""
		return old.."Nara Peth is missing in Shyrack Cave. Lysa has a field set west of the entrance. Take help. We lost the first party's trail among the tuk'ata."
	elseif k=="bren" then
		if f.rescued then
			add("Ask about the spanner.","spanner")
			return "[Bren winds a short piece of line round his good hand.] I'll keep this bit. She cut it so I could get clear."
		end
		add("What cut your line?","cutLine")
		return "[Lysa puts her boot on the loose end. Bren pulls the knot tight one-handed.] Thumb came out of its socket. I could still climb. I thought she was behind me."
	elseif k=="lines" then
		return "The search rope has gone furry with wear. The instrument wire shines through a split in its jacket. Only the wire carries a signal."
	elseif k=="litter" then
		return "The stretcher folds twice to get round a bend. Someone has padded the buckles so they won't knock against the rock."
	elseif k=="table" then
		return "Two prints in the sample tray. A hundred hooked toes overlap in the first. In the second you can count every last one of them. Lysa has written the exposure times on the backs."
	end
	if f.rescued then
		add("Put Nara through from the infirmary.","infirmary")
		add("What did she see below?","below")
		return "Lysa has crossed out the word 'missing'. Beside it she's put the time of the lift, right down to the second."
	end
	if not f.started then
		add("I'll follow the wire. Open The Empty Roost.","start","started")
		add("Play the last transmission.","log")
		add("What am I walking into?","danger")
		local voice=k=="radio" and "Lysa over the field set" or "Lysa Dren"
		return voice.."  /  Yesterday you couldn't see the stone for wings. Today, two sets of prints. Our fitter went down to check the sounder. Now she's missing too. Will you find Nara?"
	end
	add("Play the last transmission.","log")
	add("Review the route from the mouth.","sketch")
	add("Replace the field station marker.","mark")
	return directions(f)
end

local function fork(k,f,add)
	if f.wire then return "The glove is tied to the wire. Follow it round the upper rim. The rope leads to the tuk'ata pack." end
	if f.rope and f.glove then
		add("Follow the search rope.","packWarning")
		add("Take the instrument wire.","trail","wire")
		return "The search rope is scored by claws. The wire carries fresh wing dust. Which line leads back to the missing colony?"
	end
	if k=="rope" then
		if not f.rope then add("Turn the coil over.","cuts","rope") end
		return "Search rope. Deep parallel cuts run up the sheath. Stop here. A pack of tuk'ata hunts the tunnel beyond."
	end
	if not f.glove then add("Lift the glove by its cuff.","wings","glove") end
	return "A torn glove keeps the wire from sawing against the rock. Pale grit collects in the seams."
end

local function perch(p,f,add)
	if f.dust then return "The empty perches run all along this rim. A scrap of insulation clings to the far exit. The instrument case is in the next bend." end
	if not f.under then add("Feel beneath the perch.","grips","under") end
	if not f.top then add("Read the dust on top.","prints","top") end
	if not f.under or not f.top then return "Lysa set a basket here to catch whatever fell from the perch. Two fresh flecks. The rest is old and dry." end
	add("A predator stripped the roost.","kill")
	add("The colony flew away.","departure","dust")
	add("It leaves every season.","season")
	local scout=CreatureObject(p):hasSkill("outdoors_scout_novice") and " You can pick out the little backward kick a shyrack makes as it takes wing." or ""
	return "Hundreds of old grips. Dust lies unbroken over them except for two prints facing inwards. No drag marks. What can you tell Lysa?"..scout
end

local function sounder(f,add)
	if f.contact then return "The head is cold. Down the wire you can hear someone counting the gaps between falling stones." end
	if f.isolated then
		add("Tap back once.","tap","contact","tap")
		add("Read the automatic transcript.","decode","contact","decode")
		add("Let Lysa answer.","lysaAnswers","contact","lysa")
		return "The head stops. Three taps, a pause, then two more. The wire indicator flashes with each one. Somebody is still down there."
	end
	if f.cut then
		add("Reseat just the thin plug.","quiet","isolated")
		return "Bren  /  You've lost the wire too. See the nick in the small plug? Match it to the nick on the socket. Leave the heavy lead out."
	end
	if not f.times then
		add("Lay the photographs along the vibration strip.","strip","times")
		return "Two plugs feed the case. A thick lead runs to the hammer bolted to the rib. A thin one carries the survey signal."
	end
	add("Pull the heavy percussion lead only.","quiet","isolated")
	add("Disconnect both leads.","silent","cut")
	return "Each blow comes just before a flight. The heavy lead powers the percussion head. The thin plug carries the wire. How do you stop the blows?"
end

local function relay(f,add)
	add("Show the crossing in section.","section")
	if f.altitude then add("Compare the hammer's dial with the relay.","firstSearch") end
	if f.level then return "The cable goes past this box, down two bends and back beneath your feet. Nara's pack is below." end
	add("Send Taelan back along the search rope.","upper")
	add("Lower a test line from here.","weight")
	add("Follow the cable around the rock.","bends","level")
	return "Taelan's party was fifteen metres above this relay. Its loose contact flashes under your hand. Nara can see the same flash sixteen metres over her head. All three marks lie on top of each other on the plan."
end

local function survivor(p,f,add)
	if f.rescued then
		add("Call Nara at the infirmary.","infirmary")
		add("Ask about the feeding ground.","below")
		return "The buckle has left a square in the dust. The crew took the stretcher back up the bends. Nara left the field set on."
	end
	if not f.reached then
		add("Speak softly and wait for her answer.","answer","reached")
		return "A torn pack lies under the flickering junction box. A Sullustan woman holds a finger up. Three pebbles fall. She lowers it."
	end
	if f.method then
		add("Confirm handover to Bren's crew. Receive 250 credits.","safe","rescued")
		return "Bren appears round the bend with the relief party. The crew have her weight. Nara counts the gap between stones and gives you a nod."
	end
	if CreatureObject(p):hasSkill("science_medic_novice") then add("Medic - check her improvised splint.","splint") end
	if CreatureObject(p):hasSkill("outdoors_scout_novice") then add("Scout - trace the scuffs to the ascent.","scuffs") end
	add("Secure the leg and call the litter crew.","litterLift","method","litter")
	add("Anchor the sling. Let Nara direct the lift.","slingLift","method","sling")
	return "Nara  /  I cut Bren free. The line went round my boot and I went down hard. That strap's the only thing keeping my leg straight. You've got a sling there, haven't you?"
end

local replies={
	danger="Four tuk'ata just inside the rope passage. Stay on the wire side. You'll meet shyracks there. They can knock you dizzy. Bring company if you can.",
	log="Taelan  /  We're standing on your signal. Can you see our lamps?\nNara  /  No. Can you do me a favour?\nTaelan  /  Anything.\nNara  /  Stop hammering. You're bringing the roof down.",
	cutLine="Clean cut. A tooth would have frayed it. I keep thinking about the click her knife makes when she opens it.",
	spanner="[He checks his left pocket.] Oh. Tell her I've been keeping it warm.",
	cuts="Four cuts to a set. The rope crew walked straight into a hunting pack. Don't go any further that way.",
	wings="The grit comes away in a fine film. Wing dust. The line hums against the rock.",
	packWarning="Bren  /  Hold it. That's Taelan's rope. You'll walk straight into the pack. Check the dust on the other line.",
	trail="Lysa  /  Take the glove side, left as you enter. Follow the rim round the drop to my sample basket. Watch for stragglers.",
	grips="The grips underneath have been polished smooth by generations of hooked toes.",
	prints="Two sets of prints face into the roost. Between them and the lip even the finest dust is undisturbed.",
	kill="Lysa  /  Where are the scraps? Even a very tidy eater would have marked the dust.",
	season="Lysa  /  We only got here last month. Ask me again in a year. What can you see today?",
	departure="Lysa  /  They took wing. Hundreds of them. I've got the times on the backs of the photographs. Check those against the sounder just beyond the ledge.",
	strip="First burst at 06.12, first flight at 06.13. Second burst at 06.24, bare stone at 06.25.\nLysa  /  That's my signature on the work order. Shut it down.",
	silent="Both lamps go out. Bren calls on the short-range set. The instrument wire needs power. He can talk you through the connector.",
	quiet="The head comes to rest against its stop. A small green lamp flickers on the wire circuit.",
	wide="The print spans the whole cable trench. Three left prints in a row lack the same outer mark. Take the narrow gallery to the upright relay.",
	packTracks="Lysa  /  Pack feet fit inside that print. Check the outside of the left foot, then look at the next two.",
	upper="Taelan  /  My boots were bone dry. So was that pack trail. She's telling you she's sitting in a puddle. I took them too high.",
	weight="The weight clacks against a projecting shelf and rolls back under the relay. You reel it in. There's no clear shaft.",
	bends="Nara  /  Two bends. Steep on the second. You'll come out underneath the box. Look for my pack. Keep your feet on the path.",
	answer="Nara Peth  /  First face I've seen since Bren went up. You're taller than you sounded. Mind where you put your knee.",
	splint="Two stays from a sample frame and the shoulder strap from her pack. She left room for swelling.",
	scuffs="Twin heel scuffs lead back to the steep bends. The other way the tracks get wider and deeper.",
	litterLift="You bind the stays in place. The crew answers on the wire. Bren has the narrow litter for the return through the bends.",
	slingLift="Nara  /  Pass it under my shoulders. Good. On three. One, two... wait for it. [A stone rattles away.] Three.",
	below="Nara  /  Past the turn there's a strip of stone worn smooth as a kitchen floor. Something big walked across it. If Lysa goes down again, tell her to take a good lamp."
}

function C.page(p,k,id,f,add)
	local lower=Lower.page(p,k,id,f,add)
	if lower then return lower end
	if id=="notes" then return notes(f,add) end
	if id=="start" or id=="mark" then return directions(f) end
	if id=="colony" then
		local line="Old grips all along the underside. Two fresh prints facing in. The colony took wing."
		if f.times then line=line.." Both flights followed bursts from the Ministry sounder." end
		if f.track then line=line.." Lower down, a wide left print is missing the same outer mark at every step." end
		return line
	end
	if id=="sketch" then
		if not f.wire then return "Mouth > fork. Stop at the two coils. The search rope leads into the hunting ground of a tuk'ata pack." end
		local trail="Mouth > fork > glove on the left > rim > perch basket > instrument case."
		if f.contact then trail=trail.."\nCase > track frame > middle relay." end
		if f.level then trail=trail.."\nRelay > two bends down > torn pack. Reverse the route to leave." end
		return trail
	end
	if id=="plan" then
		if f.altitude then return "Taelan's plan  /  The top line now carries your reading. The hammer was fifteen metres above the relay. Two heights shared one pencil cross." end
		return "Taelan's plan  /  The rope and the wire part at the fork. The pack tracks, relay and locator share a single pencil cross."..(f.level and " The folded edge shows three separate shelves." or "")
	end
	if id=="section" then
		local top=f.altitude and "Hammer height confirmed by your survey" or "Search rope and dry pack prints"
		return "TOP     "..top.."\n          15 metres down\nMIDDLE     Flashing relay\n          16 metres down and around the bends\nBOTTOM     Nara and the torn pack"
	end
	if id=="tap" or id=="decode" or id=="lysaAnswers" then
		local first=({tap="You tap once. An answer comes at once.",decode="The indicator spells out a reply.",lysaAnswers="Lysa gives her call sign. The wire answers."})[id]
		return first.."\nNara  /  If that's Bren, tell him I want my spanner back.\nBren  /  That's her.\n\nA Natural Predator - follow the wire down to the track frame."
	end
	if id=="safe" or id=="infirmary" then
		local line=f.method=="sling" and "First time anyone's let me run a lift lying down." or "That splint held all the way up. I barely felt the turns."
		if id=="safe" then
			add("Listen to Nara's private message.","infirmary")
			return "Expedition Orderly  /  Peth is clear. Two hundred and fifty credits released.\nNara  /  "..line
		end
		return "Nara  /  "..line.." One last job. Bring up my spanner? ... Hang on. Ask Bren to check his left pocket."
	end
	if replies[id] then return replies[id] end
	if id~="site" then return end
	if k=="orderly" or k=="taelan" or k=="lysa" or k=="radio" or k=="bren" or k=="table" or k=="lines" or k=="litter" then
		return surface(k,f,add)
	end
	if not f.started then
		if k=="rope" then return "Danger. Tuk'ata pack beyond the coil. The search party has withdrawn to the field set at 449, -228." end
		return "Ministry survey gear. For the search party, contact Lysa Dren at the cave mouth, 449, -228."
	end
	if k=="rope" or k=="wire" then return fork(k,f,add) end
	if k=="perch" and f.wire then return perch(p,f,add) end
	if k=="sounder" and f.dust then return sounder(f,add) end
	if k=="print" and f.contact then
		if f.track then return replies.wide end
		add("Accept the report of a tuk'ata attack.","packTracks")
		add("Compare three successive left prints.","wide","track")
		return "The report says the pack got Nara. On this side of the wire a single print spans the entire trench. One edge is blurred."
	end
	if k=="relay" and f.track then return relay(f,add) end
	if k=="pack" and f.level then return survivor(p,f,add) end
	return directions(f)
end

return C
