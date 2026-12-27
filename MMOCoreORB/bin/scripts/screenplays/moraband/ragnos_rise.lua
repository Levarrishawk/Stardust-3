-- These are private survey copies and modern readings. The public court stays empty.
local D=require("screenplays.moraband.ragnos_studies")
local L=require("screenplays.moraband.ragnos_leave")
local T=require("screenplays.moraband.ragnos_trays")
local C={}
local title={horn="Horn",lamp="Lamp"}
local opposite={horn="lamp",lamp="horn"}
local desk={tallis=true,later=true,desk=true,dispatch=true}
local location={
	bex="Archaeological Outpost. Take the Valley descent to the crowned guardians. Watch for wildlife.",
	ragnos="Forecourt. Walk southwest between the crowns to the entrance near -1433, -1191.",
	line="B / The speaking line. Face down the steps. Turn left for C, right for D or go straight to E.",
	horn="C / Horn. Return to the striped walk at B. The Lamp is directly across the hall.",
	lamp="D / Lamp. Return to the striped walk at B. The Horn is directly across the hall.",
	court="E / Court of the eight rays. Go up to B or down the middle stair to J.",
	portraits="F / Left gallery. Return through the side arch to E or descend to G.",
	gilt="G / Gilt ossuaries. Follow the cross aisle to J or take the side stair up to F.",
	section="H / Right gallery. Return through the side arch to E or descend to I.",
	plain="I / Plain ossuaries. Follow the cross aisle to J or climb to H.",
	rings="J / Lower rings. The middle stair climbs to E. The side openings lead to G and I.",
	lid="K / Beside the sealed stone. Go around the foot to J and up the middle stair to E."
}
local labels={line="B - The edging",horn="C - Field appointment",lamp="D - Hereditary grant",portraits="F - Portraits",gilt="G - Gilt bands",section="H - Joint drawing",plain="I - Plaster",rings="J - Palm",lid="K - Corners"}
local detail={
	line={"edging","Two stripes run down the steps. Beside them a short, shallow track stops at a pair of round pits. Both pits have a lip of chipped stone toward the court."},
	horn={"commission","A hooked horn. 'Lead our garrison in the field until the army comes home.' Someone has added a camp boundary to the map. Every tent is beyond the walls."},
	lamp={"grant","A lamp with a long wick. 'In peacetime let the house that keeps the fires command them, parent and child.' The end of the siege is marked one day before the disputed muster."},
	portraits={"portraitView","Three reliefs show someone carrying a chair. The cloak has the same short hem in each picture. Later saves the full borders with your copies."},
	gilt={"bandView","The narrow gold bands run round the ends of the stone boxes. A patch of dull, level stone interrupts the decoration on each front."},
	section={"jointView","Bex's section shows a line ending at a joint. A second, much finer line continues across the gap. Both are on your copy."},
	plain={"plasterView","A coat of plaster spans a gouge beside a plain band. In the close view you can make out the backs of several letters."},
	rings={"formulaView","On the lip of the inner ring a palm rises above a narrow strip of writing. The scale on the photograph is almost as long as your arm."},
	lid={"sealView","The lid sits square beneath the crown. Bex's camera covers two corners of the joint. The rear edge disappears into shadow."}
}
local claims={
	horn="Horn / I led the garrison out. Show me the gate we came back through.",
	lamp="Lamp / I buried my mother in wartime. Yesterday the siege ended. Today I take her place."
}
local function ready(f)
	return f.caller and f.line and f.horn and f.lamp
end

function C.hello(k,f)
	if k=="later" then
		if T.active(f) then return "There are two crews on the stairs. The last time I checked, each was still insisting the other go first." end
		if f.interval and f.relieved then return "The first leaf has an arrival mark. The second has two signatures. I keep them in separate sleeves." end
		if f.interval then return "I have kept both orders. Only one of them has an arrival mark." end
		if f.inheritance and f.palm then return "I have added a line to the admission list. No additional staff required." end
		if f.inheritance then return "One roll, three appointments and a receipt on the back. Otta says I should have started with the receipt." end
		if f.bothStudies then return "The Lamp and the Horn have each asked for a copy. Who shall I put down as the officer in charge?" end
		if f.custody then return "One chair came in. One army went out. I have checked the figures twice." end
		return "L8-R, freight coordinator. People call me Later. It is also the usual answer to my enquiries about transport."
	end
	if f.interval and f.relieved then return "I can run the other sitting for you. I'll leave your copy with Later." end
	if f.interval then return "I knew how to make the two officers wait for me. I should have made them wait for her." end
	if f.palm then return "One empty hand, from the lowest fire. It's quite a good line. I wish I'd called it." end
	if f.inheritance then return "Back to Adra's first sitting. Give me the original call. Every line of it." end
	if f.bothStudies then return "Your turn to carry the chair. Mind your fingers when you open it." end
	if f.custody then return "I announced two great officers. Did I ever once introduce the man who walked out with the muster?" end
	if f.line then return "I used to call auctions. Two gentlemen kept bidding on the same chair once. Listen to the two we have here." end
	return "Tallis Ruun, at your service. Give me your quietest voice. The people who built this place provided the rest."
end

local function nextStep(f)
	if T.active(f) and D.guidance(f)==T then return T.title.." / "..T.next(f) end
	if f.custody then return D.status(f) end
	if not f.caller then return "Two officers claimed the Six Fires garrison before a dead king. Bex needs someone to call the sitting. The Ministry offers 150 credits." end
	if not f.line then return f.edging and "Fit the calling strip to your copy of B." or "From A descend one flight. Examine the speaking line at B, beside the long stripes." end
	if not f.horn or not f.lamp then
		if not f.horn and not f.lamp then return "Face down the steps at B. Take either side opening. Hear the Horn at C and the Lamp at D. Saved copies work here too." end
		if not f.horn then return f.commission and "Ask the Horn about the muster on your saved copy." or "Hear the Horn at C, through the left opening at B." end
		return f.grant and "Ask the Lamp about tomorrow on your saved copy." or "Hear the Lamp at D, through the right opening at B."
	end
	return "From B descend straight ahead to E. Use the herald's stand on the right rim of the circular court."
end

local function spoken(f,house)
	local line=claims[house]
	if f.style=="silent" then return "[Prompt sheet] "..line end
	if f.style=="grand" then return "Tallis / Make way for the high and ancient house of the "..title[house].."!\n"..line end
	return "Tallis reads for the "..line
end

local function resume(f)
	if f.second then return "decide" end
	if f.first then return "rival" end
	if f.preference then return "strike" end
	return "sitting"
end

local function result(first)
	return "First, the "..title[first]..". Second, the "..title[opposite[first]]..". The two officers face the royal chair. Neither turns round. The chair bearer takes the rolled muster from the sentry and walks out with it under his arm."
end

function C.page(k,id,f)
	local rows={}
	local function add(label,target,flag,value)
		rows[#rows+1]={label,target,flag,value}
	end
	local function home() add("Back to the expedition channel.","site") end
	local text
	local view=detail[k]
	local copy=L.copies[k]
	local function privateQuestion()
		if f.sawPetitioner then add("Tallis, in private - could anyone come here empty-handed?","emptyHand") end
	end
	if id=="site" then
		text="The Court of the Dead\n"..nextStep(f)
		-- Keep freight on the station and crew menus. The full field notes have 16 rows.
		if desk[k] or k=="line" or T.active(f) then
			add(f.delivered and "After You - dispatches and practice." or "After You - Later's freight problem.","trays")
		end
		if not f.caller then add("All Rise - hear Bex's proposal.","brief") end
		if k=="court" and ready(f) and not f.custody then add("Take the herald's place.",resume(f)) end
		if view then
			if not f[view[1]] then add("Examine this station and keep a close view.","view",view[1])
			else add("Look at this detail again.","view") end
		end
		if f.caller and not f.custody then
			if f.edging and not f.line then add("Fit the calling strip.","fit") end
			if f.line and f.commission and not f.horn then add("Hear the Horn's appointment.","readHorn") end
			if f.line and f.grant and not f.lamp then add("Hear the Lamp's grant.","readLamp") end
		end
		if k=="tallis" then privateQuestion() end
		L.offer(k,f,add)
		D.options(f,add)
		if f.second then add("Read the two orders of precedence.","record") end
		add("My field copies and next step.","notes")
		add("Where am I? How do I reach the court?","route")
		add("Call the expedition personnel.","team")
		add("Whose court was this?","history")
		if f.caller then add("Choose how to call the houses.","style") end
		if f.marked=="1" then add("Dismiss the entrance marker.","dismissed","unmark")
		elseif not f.custody or D.guidance(f) then add("Mark the tomb entrance.","route","mark") end
	elseif id=="brief" then
		text="Bex Delata / Tell me who ought to have the army. I tried both houses. Same fellow walked off with it.\n\nTallis will lend you his calling copy. Try the order for yourself at the court. It's 150 credits for an independent reading."
		if not f.caller then add("I'll call the two houses.","style","caller") end
		add("Let me see the two titles first.","titles")
		home()
	elseif id=="titles" then
		text="The Horn claims command for as long as the garrison is in the field. The Lamp claims the six signal posts by inheritance in peacetime. Both officers came to the tomb. Each expected the other to withdraw."
		add("Hear the offer.","brief") home()
	elseif id=="style" and f.caller then
		text="Tallis / You can have the full procession, a plain call or just the prompts. I'll take the other parts. Change the reading whenever you like.\n\nCurrent reading - "..(f.style or "plain").."."
		add("Give them the grand style.","site","style","grand")
		add("Just the names, please.","site","style","plain")
		add("Let me work from a silent prompt sheet.","site","style","silent")
		home()
	elseif id=="route" then
		local here=desk[k] and "A / Entrance. Tallis and Later are beside the two cases. The exit is behind the desks." or location[k]
		if not here then return end
		text=here.."\n\nEnter near -1433, -1191. From A descend to B. Facing inward, C is left and D right. Return through B. One more flight straight ahead leads to E. The stand is on the right edge.\n\n"..nextStep(f)
		add("Show me the lower loop.","loop") home()
	elseif id=="loop" then
		text="Facing inward at E, take the left arch to F and the side stair to G. Cross the bottom through J to I. Climb through H back to E. K is just past J on the left of the lid. The middle stair links J and E. No passage connects the altars to the galleries."
		add("Find my position.","route") home()
	elseif id=="dismissed" then
		text="Later / Entrance marker withdrawn. Ask for it again at any of our stations." home()
	elseif id=="team" then
		text="Ministry survey circuit / Archaeological Outpost and Tomb of Marka Ragnos. The rooms below the foyer are unstaffed. Tallis reads the old parts from modern translations."
		add("Bex Delata - structural survey.","bexCall")
		add("Tallis Ruun - civilian herald.","tallisCall")
		add("L8-R - freight coordinator.","laterCall")
		add("Otta Kelm - retired signal supervisor.","ottaCall")
		home()
	elseif id=="bexCall" then
		text=f.custody and "Bex / The officers are carved twice life size. I had to get out a lens to see the fellow who went away with the garrison." or "Bex / I'm at the outpost. Tallis has put a chair on his plan. The only marks I've found for the feet are under a stone chest. Ask him who brought the chair."
		if f.interval and f.relieved then add("Who got the army?","aidBex") end
		D.options(f,add)
		add("Another channel.","team") home()
	elseif id=="tallisCall" or id=="laterCall" then
		text=C.hello(id=="tallisCall" and "tallis" or "later",f)
		if id=="tallisCall" then
			privateQuestion()
			add("How important is an empty tray?","trayTallis")
		else add("After You - Later's freight problem.","trays") end
		if f.interval and f.relieved then
			if id=="tallisCall" then add("Try the other ending.","aidOther")
			else add("Read my transcript.","aidTranscript") end
		end
		add("Another channel.","team") home()
	elseif id=="emptyHand" and f.sawPetitioner then
		text="Tallis, in private / Anybody without a claim to command. If a household of a thousand came to petition, you'd see a thousand hands held just that way.\n\nI've never seen anyone between those guardians."
		add("It made me think of Kova.","rememberHand")
		home()
	elseif id=="rememberHand" and f.sawPetitioner then
		text="Tallis / I can show you how she would have asked. That's all I know."
		home()
	elseif id=="ottaCall" then
		text="Otta Kelm / I used to run a signal watch. When the light at the far end goes out, it takes the news all night to reach you. That's why we put a fire there."
		if f.interval and f.relieved then add("Compare my relief sheet with the winter issue.","aidOtta") end
		add("How does a change of command reach the posts?","signal")
		add("Another channel.","team") home()
	elseif id=="signal" then
		text="Otta / You ask for orders from the officer who holds the muster. If the seal on the answer's wrong you send it back. A splendid title won't get a single sentry off a cold hill."
		home()
	elseif id=="history" then
		text="Bex / Marka Ragnos was long dead when these officers came here. They could both kneel to him without kneeling to each other. 'King' is how Tallis reads the address in this chamber. We're looking at one garrison. What lies under that lid is another question."
		home()
	elseif id=="notes" then
		text=nextStep(f).."\n\nLater / Your close views are private. The voice parts are Tallis's readings."
		for _,site in ipairs({"line","horn","lamp","portraits","gilt","section","plain","rings","lid"}) do
			if f[detail[site][1]] then add(labels[site],"note_"..site) end
		end
		D.options(f,add)
		if f.second then add("Compare both calls.","record") end
		home()
	elseif id=="appealCopy" and copy and f[copy[1]] then
		text=copy[3]
		if f.inheritance then add("Open Leave to Speak.","leave") end
		home()
	elseif id=="view" and view and f[view[1]] then
		text=view[2]
		if copy and f[copy[1]] then text=text.."\n\n"..copy[3] end
		L.offer(k,f,add)
		D.localOption(k,f,add)
		if k=="line" then
			if f.landing then add("After You - review the passing place.","trays")
			else add("After You - measure both side openings.","trayWidth") end
		end
		if f.caller and k=="line" and not f.line then add("Lay out the strip.","fit") end
		if f.line and k=="horn" and not f.horn then add("Hear the field appointment.","readHorn") end
		if f.line and k=="lamp" and not f.lamp then add("Hear the grant.","readLamp") end
		home()
	elseif id:sub(1,5)=="note_" then
		local copy=detail[id:sub(6)]
		if not copy or not f[copy[1]] then return end
		text=copy[2]
		local extra=L.copies[id:sub(6)]
		if extra and f[extra[1]] then text=text.."\n\n"..extra[3] end
		D.localOption(id:sub(6),f,add)
		add("Other copies.","notes") home()
	elseif id=="fit" and f.caller and f.edging and not f.line then
		text="The strip ends in two round staff marks, each with a chip on the forward edge. The long stripes carry on down the steps. The two pits beside them are chipped on the side nearest the court. Which way was the caller facing?"
		add("Point the staff ends toward the entrance.","backwards")
		add("Lay the ends along the long stripes.","track")
		add("Face both ends toward the court.","aligned","line")
		add("Ask Tallis for a hint.","fitHint") home()
	elseif id=="backwards" or id=="track" or id=="fitHint" then
		text=id=="backwards" and "The circles fit, but the little lips of broken stone face one another. Turn the strip round." or
			id=="track" and "The stripes run on past the next stair. Your strip stops short. Try the two pits alongside." or
			"Tallis / Fit the circles to the pits, then match the chips. Both tips of the strip should point down the stairs to the court."
		add("Try the strip again.","fit") home()
	elseif id=="aligned" and f.line then
		text="Both chips match. One shallow hollow near the caller. A second, deeper one beyond it. Tallis reads the edge of the strip. 'The first staff names the command.'\n\n"..nextStep(f)
		home()
	elseif id=="readHorn" and f.line and f.commission and not f.horn then
		text=detail.horn[2].."\n\n"..spoken(f,"horn")
		add("Who leads today's muster?","hornReply","horn") home()
	elseif id=="readLamp" and f.line and f.grant and not f.lamp then
		text=detail.lamp[2].."\n\n"..spoken(f,"lamp")
		add("Who keeps tomorrow's watch?","lampReply","lamp") home()
	elseif id=="hornReply" and f.horn then
		text="Horn / I took them out under arms. Until I bring them back through the gates, I lead them. Peace hasn't moved a single tent.\n\n"..nextStep(f)
		home()
	elseif id=="lampReply" and f.lamp then
		text="Lamp / My house. The first night in peace is the most dangerous. The men who kept watch all through the siege will want to sleep.\n\n"..nextStep(f)
		home()
	elseif id=="sitting" and k=="court" and ready(f) and not f.preference then
		text="All rise. Both officers enter. A third man unfolds a chair beneath the crown. The chair stays empty.\n\nTallis / Give your favourite the first call. Which title carries more weight?"
		if f.delivered then text=text.."\n\nTallis, privately / Now if we could get one of these gentlemen into a side room." end
		add("The army is still in the field. Horn first.","strike","preference","horn")
		add("The siege is over. Lamp first.","strike","preference","lamp")
		add("Read the two titles again.","compare") home()
	elseif id=="compare" then
		text=claims.horn.."\n\n"..claims.lamp
		add("Choose the first house.","sitting") home()
	elseif id=="strike" and k=="court" and f.preference and not f.first then
		text="Calling copy / The "..title[f.preference].." waits. One shallow depression next to you and one deeper pit beyond it. The strip reads from your feet toward the court. Start at your end."
		add("Strike the near hollow.","rival","first")
		add("Strike the far hollow.","tooSoon") home()
	elseif id=="tooSoon" then
		text="Two officers advance at once. The sentry holds out the roll, looks from one to the other and puts it away. Start with the shallow mark next to you."
		add("Set the staff again.","strike") home()
	elseif id=="rival" and k=="court" and f.first and not f.second then
		text=spoken(f,f.preference).."\n\nThe sentry brings out the muster of the Six Fires. The chair bearer extends a hand. The rival waits for the far stroke."
		add("Strike the far hollow. Call the "..title[opposite[f.preference]]..".","decide","second")
		add("Name my favourite again.","repeatCall")
		add("Close with one claim.","adjourn") home()
	elseif id=="repeatCall" or id=="adjourn" then
		text=id=="adjourn" and "Both claims were lodged before the doors opened. You can adjourn. The old muster stays on duty." or
			"Your favourite bows twice. The rival's staff is still on your strip. Tallis points to the far hollow."
		add("Return to the second call.","rival") home()
	elseif id=="decide" and k=="court" and ready(f) and f.second and not f.custody then
		text=spoken(f,opposite[f.preference]).."\n\n"..result(f.preference).."\n\nBex / Who can order a patrol out tonight?"
		add("The Horn, on the field appointment.","hornOrder")
		add("The Lamp, by inheritance.","lampOrder")
		add("The chair bearer. The Marshal has the muster.","filed","custody")
		add("Try the opposite order before answering.","reverse")
		add("Ask Otta about orders.","signal") home()
	elseif id=="hornOrder" or id=="lampOrder" then
		text=id=="hornOrder" and "The Horn sends a rider to the ridge. He returns with the order unsigned. The sentry asks whose hand is on the muster." or
			"The Lamp produces the family grant. The sentry salutes and hands it back. He still needs the mark of the officer holding the roll."
		add("Ask the sentry again.","decide") home()
	elseif id=="filed" and f.custody then
		text="Tallis / Who appointed him? You did. Very nicely, too. You carried to the back row.\n\nBex / Neither claimant got the muster. The Marshal can give the orders. I've entered your reading with the Ministry."
		text=text.."\n\nTwo more questions. Who carried the chair? And should I let the crew lift the lid? Take either first."
		D.options(f,add)
		add("Try the other order.","reverse") home()
	elseif id=="record" and f.second then
		text="First sitting / "..result(f.preference)
		add("Reverse the order in rehearsal.","reverse")
		if k=="court" and not f.custody then add("Give Bex my answer.","decide") end
		home()
	elseif id=="reverse" and f.second then
		text="Rehearsal / "..result(opposite[f.preference]).."\n\nThe officers exchange places. The bearer goes out by the same door."
		if k=="court" and not f.custody then add("Back to the original call.","decide") end
		add("Compare with the first sitting.","record") home()
	else text=D.page(id,f,add,k) end
	return text,rows
end

-- The caller re-creates the offered rows from fresh evidence before recording.
function C.valid(k,id,f,flag,value)
	if flag=="mark" then return (not f.custody or D.guidance(f)) and f.marked~="1" end
	if flag=="unmark" then return f.marked=="1" end
	if flag=="style" then return f.caller and (value=="grand" or value=="plain" or value=="silent") end
	if f[flag] then return false end
	if L.copies[k] and L.copies[k][1]==flag then
		return id=="site" or id=="view" or (id=="leave" and f.inheritance and not f.interval)
	end
	if detail[k] and detail[k][1]==flag then return id=="site" or (k=="line" and id=="trays") end
	if flag=="caller" then return id=="brief" end
	if not f.caller then return false end
	if flag=="line" then return id=="fit" and f.edging end
	if flag=="horn" then return id=="readHorn" and f.line and f.commission end
	if flag=="lamp" then return id=="readLamp" and f.line and f.grant end
	if k~="court" or not ready(f) or f.custody then return false end
	if flag=="preference" then return id=="sitting" and title[value] end
	if not title[f.preference] then return false end
	if flag=="first" then return id=="strike" end
	if flag=="second" then return id=="rival" and f.first end
	return flag=="custody" and id=="decide" and f.first and f.second
end

return C
