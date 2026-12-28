-- One player's radio circuit. Keep the travelling party, water and animal off the shared spawn list.
local W={}
local callers={isha="Isha Tebb",harl="Harl Sern"}
local routes={pan="Give it the lower pan",escort="Walk them through"}
local function valid(value,a,b)
	if value==a or value==b then return value end
end

-- All downstream evidence depends on the held party and the chosen treatment of the cap.
function W.read(v,f)
	f.waterJob=f.hold and v.waterJob=="1"
	if not f.waterJob then return f end
	f.cap=v.cap=="one"
	f.basin=f.cap and v.basin=="split"
	f.rig=f.basin and valid(v.rig,"pan","escort")
	if f.rig=="pan" then
		f.grit=v.grit=="lower"
		f.board=f.grit and v.board=="upper"
		f.plan=f.board and v.plan=="pan" and "pan"
		f.flow=f.plan and v.flow=="pan"
		f.clear=f.flow and v.clear=="down"
		f.together=f.clear and v.together=="three"
		f.crossed=f.together and v.crossed=="pan"
	elseif f.rig=="escort" then
		f.lookout=v.lookout=="isha"
		f.farView=f.lookout and v.farView=="comb"
		f.plan=f.farView and v.plan=="escort" and "escort"
		f.nearPrint=f.plan and v.nearPrint=="nick"
		f.screen=f.nearPrint and v.screen=="wait"
		f.clear=f.screen and v.clear=="away"
		f.sled=f.clear and v.sled=="wall"
		f.fork=f.sled and v.fork=="pair"
		f.crossed=f.fork and v.crossed=="escort"
	end
	if not f.crossed then return f end
	for _,key in ipairs({"cook","chief","rear"}) do f[key]=v[key]==f.plan end
	f.roll=f.cook and f.chief and f.rear
	f.west=f.roll and v.west==f.caller
	f.home=f.west and valid(v.home,"soup","radio")
	return f
end

function W.nextSite(f)
	if not f.waterJob or f.home then return end
	if f.roll then return "A" end
	if f.crossed then return "B" end
	if f.rig=="escort" then
		if not f.lookout then return "F" end
		if not f.farView then return "C" end
		if not f.plan then return "E" end
		if not f.screen then return "F" end
		if not f.clear then return "C" end
		if not f.sled then return "F" end
		return "C"
	end
	if f.together then return "C" end
	return "E"
end

function W.testimony(f)
	if not f.home then return end
	local quote=f.caller=="isha" and "Isha Tebb - I checked every sign from the height of his boots." or
		"Harl Sern - You could see the whole bend from down there. You just couldn't see the sign."
	local trace=f.plan=="pan" and "Pella's wet line shows the lower pan worked. The flush took the fine silt with it." or
		"The water stayed under the cap. The crew kept a clean silt impression and a record of the tuk'ata circuit."
	return quote.."\n"..trace
end

local directions={
	A="West relay (-1800, -672)", B="Last report (-1940, -732)", C="The fork (-2136, -748)",
	E="Wind comb (-2224, -712)", F="Shutter (-2284, -772)"
}
local card="Shade to Shutter. Northeast to Wind comb. East along the shoulder, southeast to the fork, then east via Last report to the west relay. Never cross to the sight head."
local function scene(f)
	if not f.cap then return "cap" end
	if not f.basin then return "split" end
	if not f.rig then return "plans" end
	if f.roll then return f.west and "arrival" or "count" end
	if f.crossed then return "roll" end
	if f.rig=="pan" then
		if not f.grit then return "mouth" end
		if not f.board then return "board" end
		if not f.plan then return "release" end
		if not f.flow then return "outlet" end
		if not f.clear then return "tracks" end
		return f.together and "tails" or "party"
	end
	if not f.lookout then return "lookout" end
	if not f.farView then return "second" end
	if not f.plan then return "seal" end
	if not f.nearPrint then return "near" end
	if not f.screen then return "screen" end
	if not f.clear then return "away" end
	if not f.sled then return "wall" end
	return f.fork and "last" or "pair"
end

local mistakes={
	taste="Pella - Brackish. We have canteens. It's the animal that needs a reason to move.",
	force="That lip has been patched on both faces. Use the cut beside it. Levering the old slab up would lose the charge here.",
	spill="Pella catches the board. 'That's the feeder. Close that and you've got a perfectly dry pan below a perfectly full one.'",
	empty="You have water at the far end. You don't have a position on the animal. Look for the near print's split outer claw.",
	coming="Those claws face up the slope. Follow the edge of the wet fan where the water has just run over the old trail.",
	unseen="The sled is still under cover. Wheels can repeat the distance to the sight head. He cannot see the one place the track turns.",
	many="Old pads, different animals. Look for the single claw which stamps twice.",
	back="Isha shuts the light. A streak of red goes past the runners the wrong way. Nobody has moved. Wait for the second view.",
	blind="The near frame is empty. The stone ribs can hide a full-grown tuk'ata between the two views.",
	rush="Pella plants a boot under the runner. 'Round here the ground tilts. Give me a place to turn the nose.'",
	early="Isha - If I take the shutter down now, who watches the blind side while you turn?",
	replay="A cough. A spoon. Exactly the interval on the old recording. Ask for something that can only happen at B.",
	short="Wheels - Two runners. One sled. Please count the surveyors."
}

local function crossing(f,step,add)
	local function take(label,key,value)
		add(label,"work",{[key]=value})
	end
	if step=="cap" then
		take("Lift the inspection plug. Measure the wet line.","cap","one")
		add("Offer the crew a drink from the stone.","taste")
		return "The split claw breaks the silt on your new tab. The next print is under the stone lip. Something is lapping at the upper spill. Pella hands you a thin dip rod."
	elseif step=="split" then
		add("Pry out the old repairs.","force")
		take("Trace the downhill cut beneath the shoulder.","basin","split")
		return "One finger of brackish water under the cap. Enough for one short run. A squared groove forks under a repaired sill. One lip opens onto the sled route. The second disappears below it."
	elseif step=="mouth" then
		take("Brush loose grit from the lower mouth.","grit","lower")
		add("Wedge the inlet shut.","spill")
		return "The lower cut emerges above a dry pan. Sand has banked against the mouth. A darker seam underneath holds the record of earlier runs."
	elseif step=="board" then
		add("Cover the downhill feeder.","spill")
		take("Seat the survey board across the upper spill.","board","upper")
		return "Grit rolls clear of the lower branch. The board will cover one opening. You need the water to run away from the runners."
	elseif step=="release" then
		take("Release the single charge down the lower cut.","plan","pan")
		return "Pella - The board's in. Pull that plug and we'll find out what this thing carried. We'll also wash out every fine layer under the sill. There isn't another run in it.\n\nThis commits the party to the lower pan."
	elseif step=="outlet" then
		add("Call the party on the sound of running water.","empty")
		take("Turn the outlet view down to the fresh fan of silt.","flow","pan")
		return "The plug comes free. The hiss turns into a brief rattle of gravel, then silence. A tongue of red spreads through the lower pan. A plug of fine seams goes with it. The cap is empty."
	elseif step=="tracks" then
		add("Trust the paired notches pointing uphill under the wash.","coming")
		take("Follow the double nick cut into the wet fan, toes downhill.","clear","down")
		return "Two trails cross. The stream has softened the uphill prints. The downhill toes cut through the fresh fan and a split claw stamps the wet edge twice. Which trail came after the water?"
	elseif step=="party" then
		take("Send all three together along the dry lip.","together","three")
		return "Wheels holds the lower view. The same paw comes down at the pan. The bend is clear. Isha clips the shutter to the sled. Pella takes the front."
	elseif step=="tails" then
		take("Check the back of the sled and the three figures at C.","crossed","pan")
		return "The sled rounds the comb. From the fork two shadows have merged behind the runners. Ask the rear walker to lift the shutter clear of the load."
	elseif step=="lookout" then
		add("Watch the long sight from D.","unseen")
		take("Leave Isha at F with the shutter facing the near blind spot.","lookout","isha")
		return "Pella and Harl can manage the runners between them. One person must stay behind until the sled is through. The shoulder hides the animal as it turns."
	elseif step=="second" then
		take("At C, line up the last stone ribs with the outer lip.","farView","comb")
		add("Aim across the cut at the survey pole.","unseen")
		return "Isha can watch the approach from F. Wheels needs a second view of the same trail beyond the screen. At the fork the polished eye gleams above the stone ribs."
	elseif step=="seal" then
		take("Take a clean impression and leave the charge sealed.","plan","escort")
		return "The two views meet behind the wind screen. Pella holds a strip of impression film to the fine seams below the cap. No water has moved.\n\nCommit to walking them through. Isha comes last."
	elseif step=="near" then
		add("Count the broad pads in the dust bed.","many")
		take("Pick up the split outer claw at the foot of the tab.","nearPrint","nick")
		return "Through Isha's shutter a fan of old pads runs away over the flat. One sharp double nick breaks the fresh impression of the new foot. Which trail belongs to the animal at the crossing?"
	elseif step=="screen" then
		add("The near view is clear. Start the sled.","back")
		take("Hold behind the wind screen. Check the return sweep.","screen","wait")
		return "The nicked paw passes out of the near view. The far view is empty. Isha gives the shutter a half turn. A ripple runs back along the dust against the wind."
	elseif step=="away" then
		add("Clear the bend because Isha has lost sight of it.","blind")
		take("Follow the fresh double cut past the last rib, away from E.","clear","away")
		return "The animal doubles back past the screen and turns again. At C, Wheels picks up the double nick beyond the last rib. The toes point out along the old circuit. The near view stays clear."
	elseif step=="wall" then
		add("Go straight to the fork in one push.","rush")
		take("Bring the sled as far as the low wall. Turn the nose east.","sled","wall")
		return "The first stretch is open. The runners have to turn at the end of the comb. A dry wall gives Pella somewhere to brace a foot."
	elseif step=="pair" then
		add("Call Isha in now.","early")
		take("Keep Isha watching. Bring Pella and Harl through to C.","fork","pair")
		return "Both runners stop against the low wall. Isha holds the near view. The second tab is visible from Harl's seat."
	elseif step=="last" then
		take("Hold the far view for Isha. Bring the lookout through last.","crossed","escort")
		return "Pella blocks the runners at the fork. Harl raises his spoon to the pickup. One person still has to cross. Wheels can cover the bend from here."
	end
end

local responses={
	cook="Harl tilts the tin. 'Tell the Orderly the spoon is accounted for. So am I.'",
	chief="Pella turns the dip rod upside down. She points at the patched bend on the strip.",
	rear="Isha sets her heel in the sheltered dust. A fresh wire crescent lies on top of the outward one."
}
local function prepare(kind)
	return {rig=kind,grit="",board="",lookout="",farView=""}
end

function W.page(site,id,f)
	local who=callers[f.caller]
	local text,rows="",{}
	local function add(label,dest,t) table.insert(rows,{label,dest,t}) end
	local function again() add("Return to the crossing.","work") end
	local function tell(label,k)
		if not f[k] then add(label,"heard_"..k,{[k]=f.plan}) end
	end
	local step=scene(f)
	local place=W.nextSite(f)
	local ready=id:match("^heard_(%a+)$")
	if id=="site" then
		if f.home then
			text="All three home. "..routes[f.plan]..".\n\n"..W.testimony(f).."\n\nAsk CT-212 about field pay and honours at -1715, -656."
			add("Remember the homecoming.","welcome")
		elseif not f.waterJob then
			text=who.." has the card. Three under cover at Shade. The double nick on the brand new tab means the animal is still using the bend.\n\nOrderly - I can keep three people on the supper list. Can you get them here?"
			add("Ask about The Last Water.","offer")
		else
			text=who.." on the return channel. "..(f.plan and routes[f.plan].."." or "The crew are waiting under cover.").."\nNext - "..directions[place]..".\n\n"..card
			add((site==place and "Here - " or "Wheels - ")..directions[place],"work")
			add("Waypoint - "..(f.guide or "off"),"waterGuide")
		end
		add("Read the return card.","copy")
	elseif id=="offer" and not f.waterJob then
		text="The Last Water   /   Ranger extraction\n\nGet the crew past the drinking shelf. Direct the party here through Wheels or use the field posts. Wildlife beyond the gate is dangerous. No need to kill the animal.\n\n25,000 credits plus the 25,000 expedition bonus and Guide of the Red Waste."
		add("Take the extraction. Put "..who.." through.","brief",{waterJob="1"})
	elseif id=="welcome" and f.home then
		local close=f.home=="soup" and "The Orderly slides you a bowl. Harl tries to pay you for carrying him with a second helping." or
			"The Orderly leaves the channel open. This time the clicks are different. Someone's scraping the bottom of a bowl."
		text="Three through the west relay. Pella draws the missing bend on the wall copy. Isha turns it round to check the other side. Harl slides his tin into the empty clip, spoon and all.\n\n"..close.."\n\nCollect Guide of the Red Waste from CT-212 at -1715, -656."
	elseif not f.waterJob or f.home then return
	elseif id=="brief" then
		text=who.." - "..card.."\n\nThe split claw is on the foot of the new tab. Check the cap at E before we move. We have water for the crew. What would bring the animal back?"
		add("Open the wind comb inspection.","work")
	elseif id=="waterGuide" then
		text="One personal marker. Use the paired collars around the shoulder. Open each post for the next bearing or work the circuit from the Orderly."
		add("Mark the next field post.","site",{guide="field"})
		add("Mark the Orderly.","site",{guide="desk"})
		add("Turn guidance off.","site",{guide="off"})
	elseif mistakes[id] then
		text=mistakes[id]
		again()
	elseif (id=="plans" or id=="pan" or id=="escort") and f.basin and not f.plan then
		if id=="plans" then
			text="The board and the shutter are still ours to move. You can compare both plans. Changing plans puts the gear back. Only releasing or sealing the cap commits the party."
			add("Preview - "..routes.pan,"pan")
			add("Preview - "..routes.escort,"escort")
		else
			text=id=="pan" and "Pella - Send the charge downhill and we can watch the animal go to drink. We'll prove the channel carried water. We'll lose the fine seams at the outlet." or
				"Isha - If I keep the shutter, Wheels can see the other end. You'll have to bring me through after them. We can lift a clean impression and leave the water alone."
			if f.rig~=id then add("Prepare - "..routes[id],"work",prepare(id)) end
			add("Compare both plans.","plans")
		end
		if f.rig then add("Keep preparing - "..routes[f.rig],"work") end
	elseif ready and responses[ready] and f[ready] then
		text=responses[ready]
		add(f.roll and "Three replies. Call the west relay." or "Continue the count at B.","work")
	elseif id=="work" then
		if step=="plans" then return W.page(site,"plans",f) end
		if step=="roll" then
			text="Last report. The pole starts playing the old cough. The Orderly wants three live replies before the party leaves B."
			add("Count the voice on the recorder.","replay")
			tell("Harl, show me the inside of that tin.","cook")
			tell("Pella, turn the rod over.","chief")
			tell("Isha, stamp beside the old wire mark.","rear")
		elseif step=="count" then
			text=who.." takes the west relay. "..(f.caller=="isha" and "'I sent the flash. Pella pulled. Harl gave directions all the way.'" or "'I count two people on their feet. Would you mind including the fellow sitting down?'")
			add("Two past the post.","short")
			add("Three through. Ask the Orderly for the wall copy.","work",{west=f.caller})
		elseif step=="arrival" then
			text="The Orderly checks off all three names. "..who.." has the "..(f.plan=="pan" and "wet mark on the dip rod." or "impression of the fine seams.").."\n\nClose the expedition for 50,000 more credits including the bonus. Either reply earns the same title."
			add("Stay for soup.","welcome",{home="soup"})
			add("Take the homecoming over the field channel.","welcome",{home="radio"})
		else
			text=crossing(f,step,add)
			if not text then return end
			if f.rig and not f.plan then add("Reconsider the crossing.","plans") end
		end
		text=(site==place and "Here - " or "Linked view - ")..directions[place].."\n"..who.." on the line.\n\n"..text
	else return end
	if id~="site" then add("Return channel","site") end
	add("Close the channel.","exit")
	return text,rows
end

return W
