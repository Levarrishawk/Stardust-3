local B={}
local function tray(k) return k=="aisle" or k=="wall" end
local function station(k) return k=="cup" or k=="well" end
function B.inWard(k) return tray(k) or k=="cup" or k=="screen" end

-- Store physical observations on the first visit, even before employment.
function B.valid(k,f,flag)
	if flag=="outer" then return k=="outer" end
	if flag=="aisle" or flag=="wall" then return k==flag end
	if flag=="inner" then return tray(k) and f.aisle and f.wall end
	if flag=="well" then return k=="well" end
	if flag=="support" then return station(k) and f.folded and f.inner and f.outer and f.well end
	if not (station(k) and f.support and not f.relay) then return false end
	if flag=="middle" then return not f.middle end
	if flag=="far" then return f.middle and not f.far end
	return flag=="relay" and f.far
end

local greetings={
	outer="03  /  Two couches flank the passage. A sighting cord stretches between the ends. Nobody has bothered to take the stone. Even the little brass hooks are gone.",
	aisle="04  /  First row. Four couches with bare stone pillows. Ves has laid four wax impressions on the tray, in order from the passage to the well.",
	wall="04  /  Second row. Four more couches facing the first. The light barely reaches under the lip of the nearest bed.",
	screen="04  /  The folding screen stands between the last beds. Seln has pinned a drawing of the two rows to the cloth. An empty space beneath it is headed 'Interpretation'.",
	cup="04  /  A drinking vessel, a loose test slab and a receiver. A note in Ves's hand reads, 'Please do not strike the furniture. I am tired of repairing the furniture.'",
	well="05  /  A broad dry basin edged with broken pillars. A waxed sheet lies on a case well back from the rim. The pickup has a long lead and a label marked 'Far end'."
}
function B.greeting(k,f)
	if k=="screen" and f.relay then return "04  /  Seln has taken down the blank sheet. The two rows are linked in pencil. A question mark hangs over the last bed." end
	return greetings[k]
end

local function listen(f,add)
	if not (f.folded and f.inner and f.outer) then return end
	if not f.well then add("Where is the second pickup?","findWell")
	elseif not f.support then add("Compare the listening tests.","test")
	elseif not f.relay then add("Continue the relay.","relay")
	else
		add("Play the relay from the other end.","reverse")
		add("Practise from the passage.","forward")
		add("Read the inscription again.","kite")
	end
end

function B.site(k,f,add)
	if k=="outer" then add("Examine both outer couches.","cord") end
	if tray(k) then
		add("Copy the four impressions on this tray.","wax",not f[k] and k or nil)
		if f.aisle and f.wall then add("Compare the impressions from both rows.","marks") end
	end
	if B.inWard(k) then
		add("Where am I among the eight beds?","plan")
		add("Slide a mirror under a bed.","glass")
	end
	if k=="outer" or k=="screen" then add("What happened to all the lids?","lids") end
	if k=="well" then
		add("Look into the dry well.","rim")
		add("Read the rubbing and set the receiver.","pickup",not f.well and "well" or nil)
	end
	if station(k) then listen(f,add) end
end

local function beds(p,k,id,f,add)
	if k=="outer" then
		if id=="cord" then
			add("Look for the marks of a tray.","tray")
			add("Sight along the cord.","sight")
			return "The stone is worn on the upper edges. Both undersides are smooth. Ves has strung a line at the height of someone lying in the inner ward."
		end
		if id=="tray" then
			add("Try the sighting cord.","sight")
			return "Two straight scratches on top, a tray's width apart. A tray can wear a groove here. It could never reach under the ledge."
		end
		if id=="sight" then
			add("Keep both edges and the sight line.","outside",not f.outer and "outer" or nil)
			return "From the first inner bed you could see light between these two couches. Someone passing would break that light before reaching the ward."
		end
		if id=="outside" then return "Outer pair on file. Worn above, smooth below. Continue through the passage into 04. The branch towards the well bypasses the ward." end
	end
	if (k=="outer" or k=="screen") and id=="lids" then
		return "Ves  /  See the ends of those two little pins? Bronze hinges. Take the lid away and you can work the pins out at home. I counted eleven boxes on the way in. Whoever did it missed one."
	end
	if B.inWard(k) and id=="glass" then
		add("Check the row plan.","plan")
		return "The lamp washes out the glass. Tilt it a little and the bottom of the ledge appears. Two small dents hide in the shadow of the lip. On the bed opposite you have to turn the mirror round."
	end
	if B.inWard(k) and id=="plan" then
		return "From the passage (03) towards the well (05)\nFirst tray       1     2     3     4\nSecond tray   5     6     7     8\n\nEach basket covers one row. Take either first. The listening vessel is at the well end. The far door leads to the second receiver."
	end
	if not tray(k) then return end
	if id=="wax" then
		if f.aisle and f.wall then add("Put the wax sheets together.","marks") end
		return (k=="aisle" and "First row. Each of the four undersides has a run of paired dents. A long line lies beside the pairs at the passage end." or
			"Second row. The beds face the other way. The dents change sides with them. At the well end there is a long rubbed line.")..
			(f.wall and f.aisle and " Both rows are ready." or " Cross to the other basket to complete the set.")
	end
	if not (f.aisle and f.wall) then return end
	if id=="marks" or id=="trolley" or id=="pin" or id=="tool" or id=="angle" then
		add("Someone pushed a trolley down the aisle.","trolley")
		add("Try a retaining pin from the wall side.","pin")
		add("Look up from the pillow. Reach under the edge.","reach",not f.inner and "inner" or nil)
		if CreatureObject(p):hasSkill("crafting_artisan_novice") then add("Artisan - check the spacing.","tool") end
		add("Have Ves show me the angle.","angle")
		if id=="trolley" then return "A trolley wheel would scrape the aisle face. All eight impressions lie underneath, even where a trolley could never get past a pillar." end
		if id=="pin" then return "A fixed pin would leave one socket. Here the marks wander along the lip. There is nothing to meet them on the wall." end
		if id=="tool" or id=="angle" then return "Ves rests his elbow on the pillow and lets a hand hang down beside the ledge. The arc of the fingers takes in the whole line. No two pairs are quite the same distance apart." end
		return "Four beds facing four. All eight have paired dents on the inside lip. Two end beds have a scrape as well. What could reach all those places?"
	end
	if id=="reach" then return "With your head on the pillow your fingers drop straight onto the marks. A ring or a nail could reach the stone without a hand ever rising above the bed. One long scrape at each end." end
end

local function acoustics(k,id,f,add)
	if not station(k) then return end
	if id=="findWell" then return "Go past the listening case to the far door in 04. Stay on the outer walk in 05. Open the survey case by the dry well and set the pickup there." end
	if id=="rim" and k=="well" then return "Sand in the bottom, a few flakes of old glaze and one of the expedition's lens caps. A clean crescent shows where someone tried to fish it out." end
	if id=="pickup" and k=="well" then
		listen(f,add)
		return "Eight strokes in the rubbing. Dots in pairs run along the top. One groove runs back along the bottom. You fasten the pickup to the case. Ves can work the cup in 04 if you stay here. Both stations carry both readings."
	end
	if not (f.folded and f.inner and f.outer and f.well) then return end
	if id=="test" or id=="floor" or id=="air" or id=="cupHelp" then
		add("Tap the loose slab on the floor.","floor")
		add("Hold the cup clear of the stone.","air")
		add("Rest the cup against the next bed support.","carry","support")
		add("Ves, show me how to compare them.","cupHelp")
		if id=="floor" then return "Two taps. The floor takes the edge off them. The nearest receiver gives a broad thud and the far one a little grit sliding down the rim. Can the next person count two?" end
		if id=="air" then return "Two taps. Silence in the cup. Ves lowers it a finger's breadth at a time. It catches something just as the lip touches stone." end
		if id=="cupHelp" then return "Ves holds the cup still. 'Don't listen for loud. I want to know if the person in the next bed can tell a pair of knocks from the single click of my bird. Try the stone nearest their pillow.'" end
		return "Ves brings the test slab up to the first support. He strikes it twice. A listener is ready at the next bed. A pickup waits at the well. Where would you put the drinking cup?"
	end
	if id=="carry" then
		add("Try to carry the pair all the way.","relay")
		return "Next support  /  Knock. Knock.\nDry well  /  A single rumble.\n\nA listener on the next couch can count two. At the far end the signal has already run together. Someone in the middle would have to repeat it."
	end
end

local function relay(k,id,f,add)
	if not station(k) or not f.support then return end
	if f.relay then
		if id=="kite" then
			if f.mould then add("Compare the kite on the mould.","tMarks") end
			if not f.sequence then add("Find the left wing.","tLeft") end
			add("Play the return journey.","reverse")
			return "The pair goes away. The scrape comes back. At the well end, under the long scrape, a kite with a crooked tail. A nick halfway down, an extra loop where the string meets the frame.\n\n'Wait till he's gone.'\n\nVes  /  I'd like to know who he was."
		end
		-- Practice uses the open page only. Neither direction can write evidence.
		for _,way in ipairs({"reverse","forward"}) do
			local start,finish="passage","well"
			if way=="reverse" then start,finish=finish,start end
			if id==way or id==way.."Again" then
				add("Send two knocks from the "..start..".",way.."Pair")
				if id==way then add("Try a scrape before the pair.",way.."Again") end
				return id==way and "Practice  /  Ves sets the cup at the "..start.." end. The middle hand waits. Send the signal towards the "..finish.."."
					or "A scrape. Ves looks round. Nobody at the far end has had a signal to answer. Start with the pair."
			elseif id==way.."Pair" then
				add("Repeat the pair towards the "..finish..".",way.."Far")
				add("Start over.",way)
				return "Two knocks at the "..start..". The middle hand counts both. The listener by the "..finish.." hears one low rumble."
			elseif id==way.."Far" then
				add("Send the scrape back.",way.."Back")
				add("Start over.",way)
				return "The middle hand repeats the signal. Two clear knocks at the "..finish.."."
			elseif id==way.."Back" then
				add("Change ends.",way=="reverse" and "forward" or "reverse")
				return "One long scrape travels back to the "..start..". Ves lays down the ring. Nothing in the rubbing tells you why they needed the signal."
			end
		end
		return
	end
	if id~="relay" and id~="early" and id~="click" and id~="wait" and id~="hint" and id~="again" then return end
	if f.far then
		add("Keep passing the pair.","again")
		add("Drag a ring back along the lip.","kite","relay")
	else
		add(f.middle and "Repeat the pair to the far end." or "Send two knocks from the passage end.","relay",f.middle and "far" or "middle")
		add("Scrape once along the edge.","early")
	end
	add("Try one clear click.","click")
	add("Wait for the next hand.","wait")
	add("Show me what the next listener needs.","hint")
	local step=f.far and "Far hand" or f.middle and "Middle hand" or "Near hand"
	local text
	if id=="early" then text="The near hand stops. The last patient is still practising. You have sent back an answer to a warning they never heard."
	elseif id=="click" then text="One sharp tick. Ves raises a wing on the brass bird. It sounds exactly the same. Nobody passes it on."
	elseif id=="again" then text="There is no other bed beyond this one. The long mark here runs back towards the passage."
	elseif id=="wait" then text="The model waits. The mark at your position is still lit. Nothing depends on how quickly you answer."
	elseif id=="hint" then text=f.far and "Both pairs arrived. Now let the passage end know. Follow the long groove back with a single scrape." or "Ves shows you the pairs of dots. Send two knocks to the next hand. Save the long scrape until the far end answers."
	elseif f.far then text="Two knocks from the middle reach the last bed. The pair has travelled the length of the ward. What goes back?"
	elseif f.middle then text="Knock. Knock. The middle hand hears both. At the far end the brass bird still clicks. Pass the signal on or send an answer?"
	else text="Start by the passage from 03. One hand at the near bed, one in the middle, one by the well. The dots go out in pairs. The groove comes back." end
	return step.."  /  "..text
end

function B.page(p,k,id,f,add)
	return beds(p,k,id,f,add) or acoustics(k,id,f,add) or relay(k,id,f,add)
end

return B
