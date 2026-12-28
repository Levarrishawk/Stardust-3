-- The Second Sledge. A recorder can supply a missing trace, never a second eyewitness.
local W={}
W.keys={"watchJob","sample","neck","strap","mass","load","aim","lookout","approach","coupling","apart","tail","trace","vehicle","warrant","receipts","intercepted"}
local function site(v) if v=="C" or v=="D" then return v end end
function W.read(f,get)
	f.watchJob=f.located and get("watchJob")=="1"
	if not f.watchJob then return end
	f.watchPaid=get("paidSledge")=="10000"
	f.sample=get("sample")=="recorder"
	if not f.sample then return end
	f.neck=get("neck")=="ribs"
	f.strap=get("strap")=="cross"
	f.mass=get("mass")=="6"
	f.load=f.neck and f.strap and f.mass and get("load")=="2"
	if not f.load then return end
	f.aim=site(get("aim"))
	f.lookout=site(get("lookout"))
	if f.lookout~=get("approach") then f.lookout=nil end
	if not f.lookout then return end
	f.coupling=get("coupling")==f.lookout
	f.apart=f.coupling and get("apart")==f.lookout
	if not f.apart then return end
	local tail=get("tail")
	for _,v in ipairs({"driver","examiner"}) do
		if tail==f.lookout.."/"..v then f.tail=v end
	end
	if not f.tail then return end
	f.trace=get("trace")==(f.lookout=="C" and "jaw" or "scale")
	f.vehicle=f.trace and get("vehicle")=="second"
	f.warrant=f.vehicle and get("warrant")==(f.tail=="driver" and "nul" or "drail")
	f.receipts=f.warrant and get("receipts")=="61+63"
	f.intercepted=f.receipts and get("intercepted")==tail
end

local function outpost(k) return k=="ct" or k=="dera" end
local function relay(k) return outpost(k) or k=="A" end
local function viewer(k,f)
	return relay(k) or k==f.lookout
end

function W.destination(f)
	if not f.sample then return "A" end
	if not f.load then return "B" end
	if f.tail then return "dera" end
	return f.lookout or f.aim or "C"
end

-- The survey plates are paired by viewpoint. Keep the caption usable on its own.
local frames={
	C={
		"Approach / The bright sledge crosses the split post. Ralo's right hand is on the case. A dark runner slides up alongside. Its high side hides the far clamp.",
		"Coupling / Ralo pulls the keeper with his left hand. His right opens flat. The crossed strap is still on the case. A hard double knock comes from behind it.",
		"Separation / The bright sledge swings back with the strapped case. The dark runner turns under the lamp. Dust is about to close over the fork."
	},
	D={
		"Approach / A dark runner holds under the single lamp. The bright sledge backs up to it. The lamp standard hides the driver from the elbows down.",
		"Coupling / Two hooked teeth reach inside the frame. A ribbed neck comes up between them. The teeth draw it clear of the case and into the dark runner.",
		"Separation / The dark runner's shutter closes over the ribs. The bright sledge swings back. Dust is about to close over the fork."
	}
}
local tails={
	driver="Ordinary sledge / Ralo stops beside the spoil carriers. He rests one boot on the lowest step and looks under a bed. Nothing changes hands. He drives on.",
	examiner="Second sledge / At the receiving gate an examiner lifts a plate. You read KX-8 before she folds it against her coat. A voice on the open line asks who signed for the load."
}
local function caption(f)
	local i=f.apart and 3 or f.coupling and 2 or 1
	return frames[f.lookout][i],(i-1)*2+(f.lookout=="C" and 0 or 1)
end
local function result(f)
	return tails[f.tail],f.tail=="driver" and 6 or 7
end
local function report(f)
	local where=f.lookout=="C" and "I saw Ralo let go of the strapped case. The jaw print shows the pickup." or
		"I saw the jaw draw out the cylinder. The scale accounts for the case."
	local follow=f.tail=="driver" and "I followed Ralo to the spoil ramp. Nul certified KX-8." or
		"I followed the second sledge. I read KX-8 at the gate."
	return where.."\n"..follow.."\n\nThe second sledge took 63. The same jaw took 61. There is no pickup for 62."
end

function W.page(k,id,f)
	local rows={}
	local function add(label,target,changes) rows[#rows+1]={label,target,changes} end
	local function back(text)
		add("Back to the watch.","watch")
		return text,rows
	end
	local function controls()
		add("Route, recorder and waypoint.","sRoute")
		add("Pause here.","exit")
	end
	if not f.located or f.paused then return end
	if not f.watchJob then
		if id~="sOffer" or not outpost(k) then return end
		add("Accept the watch.","watch",{watchJob="1"})
		add("Leave the next shift to Dera.","exit")
		return "Dera / 'My request for the collection order came back unsigned. They'll let you stand beside the road. Let's see how much of an order you can read from there.'\n\nFollow a test cylinder from the shift board. Field or recorder, your choice. File the transfer for 10,000 credits.",rows
	end
	if f.intercepted then
		if id=="watch" or id=="sFiled" then
			add("Read my signed account.","sReview")
			add("Close the private line.","exit")
			return "Dera lays the three strips side by side.\n\n'Two teeth on 61. Two on 63. Between them the jaw shut on air. Our driver has a story to tell. So does the woman who loaded his sledge.'\n\n"..(f.watchPaid and "10,000 credits deposited." or "10,000 credits due. Make room in the bank and see Dera or CT-212."),rows
		end
		if id=="sReview" then return back(report(f)) end
		return
	end
	if id=="sRoute" then
		add("Field - mark the next post.","watch",{guide="field"})
		add("Desk - mark Dera Salk.","watch",{guide="desk"})
		add("Off - clear this marker.","watch",{guide="off"})
		return back("A / Shift board -1790, -772\nB / Load inspection -1800, -832\nC / Spoil ramp -1775, -881\nD / Lamp trestle -1750, -870\n\nA, Dera at -1733, -669 and CT-212 at -1715, -656 have the complete recorder. The watch waits for you.\nWaypoint / "..f.guide)
	end
	if not f.sample then
		if id=="watch" then
			if relay(k) or k=="marda" then add("Witness the test on the shift board.","sTest") end
			controls()
			return "Dera / 'We've borrowed a voice for this one. Nobody goes down the hole.'\n\nStart at A, the shift board (-1790, -772), or use Dera's or CT-212's recorder.",rows
		elseif id=="sTest" and (relay(k) or k=="marda") then
			add("A recording. Leave the respondent blank.","watch",{sample="recorder"})
			add("Enter Marda as the respondent.","sMarda")
			return "Marda plays the tally droid through a little speaker. 'Bring up the spare.' Then she lifts the needle. The voice stops mid-word.\n\n63 / Voice from a closed context. Same heading as 61. Who answered from below?",rows
		elseif id=="sMarda" then
			add("Listen again.","sTest")
			return "Marda / 'I wound it up. It didn't answer me. You put a name in that box and they'll come for somebody.'",rows
		end
	elseif not f.load then
		if not (relay(k) or k=="B") then
			controls()
			return "Check 63 at B, Load inspection (-1800, -832). A and the Outpost have the inspection recording.",rows
		elseif id=="watch" then
			add("Check the neck.","sNeck",{neck="ribs"})
			add("Check the outer case.","sStrap",{strap="cross"})
			add("Read the cradle scale.","sScale",{mass="6"})
			if f.neck and f.strap and f.mass then add("Set the viewer's load reference.","sTare") end
			controls()
			return "B / Loaded sledge before the fork. Check all three marks. A second load could have the same case.\n\nNeck / "..(f.neck and "three ribs" or "-").."\nCase / "..(f.strap and "crossed strap, 4 kg empty" or "-").."\nScale / "..(f.mass and "6 kg" or "-"),rows
		elseif id=="sNeck" then return back("Through the gap in the lid you can count three ribs just below the cap of cylinder 63. The lowest is bright with wear.")
		elseif id=="sStrap" then return back("A white strap crosses the lid twice. The cylinder slides out through an end hatch. Empty case weight / 4 kg.")
		elseif id=="sScale" then return back("Ralo lifts his hand. The cradle needle settles at 6 kg with the case and its contents aboard.")
		elseif id=="sTare" and f.neck and f.strap and f.mass then
			add("2 kg - the cylinder.","watch",{load="2"})
			add("4 kg - the case.","sWrongMass")
			add("6 kg - the whole load.","sWrongMass")
			return back("What change of weight would tell you the cylinder alone had left the cradle?\n\nLoaded 6 kg. Empty case 4 kg.")
		elseif id=="sWrongMass" then return back("The strap and case will stay on the scale. Subtract their weight from the full reading.") end
	elseif not f.lookout then
		if id=="watch" then
			for _,v in ipairs({"C","D"}) do
				local label=v=="C" and "C - watch the driver's hands." or "D - watch the receiving jaw."
				if relay(k) or k==v then add(label,"sAim"..v)
				else add("Mark "..label,"watch",{aim=v,guide="field"}) end
			end
			controls()
			return "Take one position. C / Spoil ramp -1775, -881. D / Lamp trestle -1750, -870.\n\nC sees the split post. D sees the single lamp. Setting the viewer commits that angle. Only one feed can be kept.",rows
		end
		local v=id=="sAimC" and "C" or id=="sAimD" and "D"
		if v and (relay(k) or k==v) then
			local function align(label,key)
				if key==v then add(label,"watch",{lookout=v,approach=v}) else add(label,"sBlur") end
			end
			align("Set on the single lamp.","D")
			align("Set on the split post.","C")
			return back(v=="C" and "C / Two prongs in the near sight. Match them to the split fork post. The first clear image locks this view." or "D / A single lit point in the near sight. Match it to the lamp over the receiving rail. The first clear image locks this view.")
		elseif id=="sBlur" then return back("Two outlines drift apart. The viewer hasn't locked. Match the near sight to the same shape across the road.") end
	elseif not f.tail then
		if not viewer(k,f) then
			controls()
			return "Your viewer is set at "..f.lookout..". Return there or use the saved feed at A, Dera's desk or CT-212. The opposite angle was never recorded.",rows
		end
		if id=="watch" then
			if not f.coupling then
				add("Advance to the coupling.","watch",{coupling=f.lookout})
			elseif not f.apart then
				add("Advance to separation.","watch",{apart=f.lookout})
			else
				add("Keep Ralo's ordinary sledge in sight.","sDriver")
				add("Keep the second sledge in sight.","sExaminer")
			end
			controls()
			local text,n=caption(f)
			return text,rows,n
		elseif f.apart and (id=="sDriver" or id=="sExaminer") then
			local driver=id=="sDriver"
			add(driver and "Confirm the ordinary sledge." or "Confirm the second sledge.","watch",
				{tail=f.lookout..(driver and "/driver" or "/examiner")})
			add("Stay on the fork. Reconsider.","watch")
			return "Only one track will survive the dust. "..(driver and "Follow the driver back towards the ramp and lose sight of the receiving gate?" or "Follow the dark runner to the gate and lose sight of the driver?"),rows
		end
	else
		if id=="watch" then
			local text,n=result(f)
			add("Review the coupling.","sReplay")
			if not f.trace then add("Request the opposite instrument trace.","sTrace")
			elseif not f.vehicle then add("Identify the carrier.","sWhich")
			elseif not f.warrant then add(f.tail=="driver" and "Request Nul's certified order number." or "Hear the examiner at the gate.","sOrder")
			elseif not f.receipts then add("Compare the three pickup strips.","sStrips")
			else add("Read my statement to Dera.","sSign") end
			controls()
			return text,rows,n
		elseif id=="sReplay" then
			add("Return to the selected track.","watch")
			return frames[f.lookout][2],rows,f.lookout=="C" and 2 or 3
		elseif id=="sTrace" and not f.trace then
			if f.lookout=="C" then
				add("Attach the jaw record as instrument evidence.","watch",{trace="jaw"})
				return back("D / Mechanical trace. Two teeth closed on three ribs. The receiving jaw took 2 kg.\n\nYou could see Ralo's hands. Only the instrument can tell you what went into the dark runner.")
			end
			add("Attach the cradle record as instrument evidence.","watch",{trace="scale"})
			return back("C / Fixed cradle. First 6 kg, then 4 kg. The crossed strap passed the return sensor.\n\nYou could see the jaw. The scale accounts for the case. It cannot tell you what the driver did with his hands.")
		elseif id=="sWhich" and f.trace then
			add("The ordinary sledge kept the cylinder.","sWrongCase")
			add("The second took it. The first kept the case.","watch",{vehicle="second"})
			return back(f.lookout=="C" and "You saw Ralo release the case with its strap intact. The receiving jaw registered three ribs and 2 kg. Which sledge left with 63?" or "You saw the dark runner take a ribbed cylinder. The ordinary sledge left with 4 kg under a crossed strap. Which sledge left with 63?")
		elseif id=="sWrongCase" then return back("Q6-M / 'The strap goes round the lid. The hatch is at the end. I can send you the weight of the empty case again if you like.'")
		elseif id=="sOrder" and f.vehicle then
			if f.tail=="driver" then
				add("Enter KX-8 on Nul's authority.","watch",{warrant="nul"})
				return back("Nul / 'I witnessed the copy here at Security. KX-8. Reports of voices from closed contexts, and anyone named as answering. No one named on 63.'\n\nYou followed Ralo. The order number comes from Nul.")
			end
			add("Enter the order I saw at the gate.","watch",{warrant="drail"})
			return back("Examiner Sivra Drail / 'KX-8. Yes, the Inquisitorius. A report of a voice in a closed context comes to me. So does the person who answered it. Your droid is quite safe.'\n\nShe signs for cylinder 63.")
		elseif id=="sStrips" and f.warrant then
			add("61 and 63 were collected.","sReceipt",{receipts="61+63"})
			add("All three were collected.","sWrongStrip")
			return back("Drail's receipt for 63 / Two hooked teeth.\nNul's copy for 61 / The same pair.\nIntervening strip, 62 / The tips meet. No gap.\n\nWhich reports passed into the receiving jaw?")
		elseif id=="sWrongStrip" then return back("Nul closes the empty gauge. The tips meet. He tries it over a cylinder. Two hooked teeth stand apart.")
		elseif id=="sReceipt" and f.receipts then return back("Receipt 63 is attached to the matching pickup for 61. The intervening strip is blank between the teeth. The second sledge never picked up 62.")
		elseif id=="sSign" and f.receipts then
			add("Certify my observations and file the watch.","sFiled",{intercepted=f.lookout.."/"..f.tail})
			return back(report(f).."\n\nSign this account for 10,000 credits?")
		end
	end
end

-- 256 by 128 survey stills, two columns in the shared 512-square texture.
function W.plate(box,n,resource)
	box.setProperty("","Size","680,520")
	box.setProperty("Prompt.lblPrompt","Margin","276,4,4,4")
	box.addChildWidget("Prompt.box","Image","plate")
	local x,y=n%2*256,math.floor(n/2)*128
	box.setProperty("Prompt.box.plate","Location","7,10")
	box.setProperty("Prompt.box.plate","Size","256,128")
	box.setProperty("Prompt.box.plate","SourceRect",table.concat({x,y,x+256,y+128},","))
	box.setProperty("Prompt.box.plate","SourceResource",resource or "ui_mora_fork")
end

return W
