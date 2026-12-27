-- The upper line and Brek share a radio. Nothing at a station changes for other visitors.
local Q=require("screenplays.moraband.hord_survey")
local Fifth=require("screenplays.moraband.hord_fifth")
local G=require("screenplays.moraband.hord_ground")
local Y=require("screenplays.moraband.hord_yield")
local C={}
local function upper(k) return k=="brek" or k=="upper" end
local function report(k) return upper(k) or k=="drums" end
local function locator(k) return k=="viewer" or k=="drums" end

local routes={
	taelan="Use the long way round the broken causeway. The Hord reader is at -1350, -573. The tomb entrance is near -1308, -582. Watch for wildlife.",
	hord="Go round the break to the armoured figure. Enter near -1308, -582. Brek is just inside, by the upper line. Watch for wildlife.",
	viewer="Facing into the tomb, turn left. Take the intact stair down to D, the belay case between the great drums. Straight on from D is E, the blind chapel.",
	wheel="Double back from the rubble. Turn along the landing, pass the broken stair and take the far stair down to the drums at D.",
	drums="Facing in from the stair, keep straight on past the drums for E, the camera controls by the ruined altar. The opening across the gallery leads to the arena.",
	chapel="The chapel is a dead end. Turn back to the great drums. The belay case at D is beside the intact stair."
}
local function route(k)
	local lower=Q.route(k)
	if lower then return lower end
	local back=" To leave, go up the intact stair, turn along the landing to the broken stair and head out through the four small wardens."
	if upper(k) then return "The way out is between the four small wardens. Walk in to B, the line viewer at the broken stair. "..routes.viewer end
	if k=="viewer" or k=="wheel" then return routes[k].." The exit is opposite the broken stair." end
	if k=="drums" or k=="chapel" then return routes[k]..back end
	return routes[k].." Inside, take the left stair at the overlook."
end

local function nextStep(k,f)
	if f.freed then
		local who=f.firstReply=="tirsa" and "Orris" or f.firstReply=="orris" and "Tirsa" or "both surveyors"
		return "Call "..who.." at D, the belay case, or at A, the upper safety line."
	end
	if f.belay then
		if k=="chapel" and not f.rested then return "Inspect the jib here. The counterweight is still hanging from the hinge." end
		return f.rested and "At E the weight is on the bench. Draw the hinge pin and fold the jib." or "Take the straight passage from D to the camera controls at E. Orris is still caught."
	end
	if k=="drums" then
		return f.lead and "Ask Tirsa for a pull here. Clamp the moving lead." or "Trace the loose end on this case."
	end
	if k=="chapel" then return "Turn back to the belay case between the drums at D. The loose end is there." end
	if f.lead then return "Take the intact left stair to D. Ask for a pull at the belay case and secure the moving lead." end
	return "Find the loose end with the viewer at B or at the belay case between the drums at D."
end

local function greeting(k,f)
	if f.taught then
		if k=="taelan" or upper(k) then return Fifth.reply(k,f) end
		return "The last frame shows two dusty boots over the line."
	end
	if f.scored then return "Orris: If I'm bringing up the rear, wait for me to call it." end
	if f.sheet then
		if f.fitted and f.explained then return "Tirsa: Two sets of pictures. One guard. Funny what you see when you put them together." end
		if k=="stone" then return "Three blade rubbings lie on the table between the plain lids." end
		if k=="guard" then return "The tall figure nearest the head of the stone stands with one wrist raised." end
		if k=="arena" then return "Two views on the set. A broken arm on the rim and the impression of a pair of crossed blades." end
		return "Tirsa's contact sheet is open beside Brek's notes."
	end
	if f.bothSafe then
		if k=="chapel" then return "A boot-shaped dent in the carriage. Someone has cleaned the grit out of the hinge." end
		return f.freed=="cut" and "Taelan: Two surveyors back. One lens housing in pieces. I'll take that exchange." or
			"Taelan: Two surveyors, one camera. Even the hinge pin came back."
	end
	if f.freed then return "Brek: I've got the line moving. Call them up here one at a time. I want to hear them both." end
	if k=="taelan" then
		return f.hammer and "Taelan: I've got the floor right. I've got the room right. What I haven't got is another hand." or
			"Taelan: I know exactly where my people are. What I need is a spare pair of hands."
	end
	if k=="wheel" then return "Rubble covers the end of a dead cable. The wheel in this case is bent almost double." end
	if k=="drums" then return f.belay and "The line is carrying the weight. The case is steady." or "Three leads cross the belay case. The great drums behind it are silent." end
	if k=="chapel" then return f.belay and "Tirsa: That's taken the weight off my shoulders. Get him out from under this thing." or
		"Tirsa: If you ask whether I got the picture I'll drop it on you.\n\nOrris: That's my boot under the carriage. Mind the cable." end
	if k=="viewer" then return "A dark line runs straight down the broken stair. Another bends left across the landing." end
	return "Brek Talo: Take the receiver. Both my hands are spoken for."
end

-- One exterior marker. Keep an explicit choice while its job is still open.
function C.trails(f)
	local list={}
	local function trail(key,name,hint,way)
		list[#list+1]={key=key,name=name,hint=hint,route=way or "Enter here. Take the left stair at B to the drums at D."}
	end
	if f.rescue and not f.bothSafe then trail("weight","Take the Weight",nextStep("upper",f)) end
	if f.sheet and not f.fitted then trail("stature","A Man of His Stature",Q.status(f)) end
	if f.sheet and not f.explained then trail("defeats","Three Defeats",Q.status(f)) end
	if f.bothStudies and not f.taught then
		if f.scored then trail("fifth","The Fifth Beat",Fifth.status(f))
		else trail("measure","The Measure of a Warrior",Q.status(f)) end
	end
	if f.watchJob and not f.posted then
		trail("ground","Dead Ground",G.status(f),"Upper line at A. The reader is outside at -1350, -573.")
	end
	if f.courtesyJob and not f.departed then
		trail("yield","I Yield",Y.status(f),"Brek at A. From the left stair turn across the drums to F.")
	end
	return list
end

function C.trail(f,preferred)
	local list=C.trails(f)
	for _,t in ipairs(list) do
		if t.key==(preferred or f.tracked) then return t end
	end
	if not preferred then return list[1] end
end

-- Every choice is rebuilt from the verified site and current save on selection.
function C.page(k,id,f)
	local rows={}
	local function add(label,dest,flag,value) rows[#rows+1]={label,dest,flag,value} end
	local function done(text) return text,rows end
	local function back(text)
		local paused=id:sub(1,5)=="yield" and f.passLine and not f.passClosed
		add(paused and "Pause and return to the field set." or "Back to the field set.","site")
		return done(text)
	end
	if id=="site" then
		if not f.rescue then add("Take the Weight - hear Taelan's call.","call") end
		if locator(k) and not f.lead then add(k=="viewer" and "Trace the lines in the viewer." or "Examine the loose end.","trace") end
		if k=="drums" and f.rescue and f.lead and not f.belay then add("Ask Tirsa for a short pull.","pull") end
		if k=="chapel" and f.belay and not f.freed then add("Inspect the folded jib.","rig") end
		if report(k) and f.freed and not f.bothSafe then add(f.firstReply and "Call for the second reply." or "Hand back the line and call the landing.","roll") end
		if k=="wheel" then add("How long did that first survey take?","wheel") end
		if upper(k) then add("Brek, why are you up here?","knee") end
		Q.options(k,f,add)
		G.options(k,f,add)
		Y.options(k,f,add)
		if f.bothSafe then
			add("Call Tirsa Vallis, survey photographer.","photo")
			add("Call Orris Doss, expedition rigger.","boot")
		else
			add("Who's on the line?","crew")
			if f.rescue then add("Hear the original call again.","call") end
		end
		local trails=C.trails(f)
		if #trails>1 then add("Choose which job to track.","trails") end
		if not f.bothSafe or #trails>0 then
			add("Mark the tomb entrance.","marked","mark")
			if f.marked=="1" then add("Clear the tomb marker.","unmarked","unmark") end
		end
		add("Which way from here?","route")
		local hint=Q.status(f) or (f.rescue and nextStep(k,f))
		for _,t in ipairs(trails) do
			if t.key==f.tracked and (t.key=="ground" or t.key=="yield") then hint=t.hint end
		end
		return done(greeting(k,f)..(hint and "\n\n"..hint or ""))
	elseif id=="trails" then
		for _,t in ipairs(C.trails(f)) do add("Track "..t.name..".","marked","mark",t.key) end
		return back("One tomb entrance marker. Choose a job for its directions.")
	elseif id=="route" then
		return back(route(k))
	elseif id=="crew" then
		return back("Brek Talo: I'm the fencing instructor. Today I'm a post. Tirsa Vallis takes the pictures and Orris Doss gets her camera into places a camera has no business being. Taelan Delar runs the survey from the outpost.")
	elseif id=="knee" and upper(k) then
		return back("Brek: Somebody has to keep this safety line snug. Besides, I've got one good knee and a staircase that eats good knees. I used to teach footwork. I still know when to stand still.")
	elseif id=="wheel" and k=="wheel" then
		return back("Brek: About twelve seconds. Longer coming back.\n\nThe cable doesn't move when Tirsa pulls. An arrow scratched on the case points back along the landing, past the break to the intact stair.")
	elseif id=="call" and not f.bothSafe then
		if not f.rescue then add("I'll take the free end.","accepted","rescue") end
		return back("Taelan: Our camera jib folded in the little chapel beyond the drums. The carriage has Orris by the boot. Tirsa is holding the boom off his leg. Pull either of them away and it comes down on him.\n\nFind the camera line and take the strain. Then get him clear. I'll pay 300 credits when I hear both of them from the landing.")
	elseif id=="accepted" and f.rescue then
		return back("Taelan: You're on the line. Brek will keep the upper end fast.\n\n"..nextStep(k,f).."\n\n"..route(k))
	elseif id=="marked" then
		local t=C.trail(f)
		return back("Tomb of Tulak Hord, near -1308, -582.\n\n"..(t and t.hint or route(k)))
	elseif id=="unmarked" then return back("Tomb marker cleared. The field set stays on the expedition channel.")
	elseif id=="trace" and locator(k) and not f.lead then
		if k=="drums" then
			add("Follow the loose end back to the chapel.","located","lead")
			return back("Fresh braid leads along the floor from the chapel. There's a loose loop beside the Ministry clamp.")
		end
		add("Follow the straight run over the break.","shadow")
		add("Follow the line that turns left.","located","lead")
		add("Follow the cable to the right.","rubble")
		return back("Tirsa moves the boom a finger's width. The line across the gap stays flat. Dust jumps from a braid turning left. The right cable disappears into rubble.")
	elseif id=="shadow" or id=="rubble" then
		add("Look again.","trace")
		return back(id=="shadow" and "Only a shadow moves when you tilt the viewer. There's a real gap in the stair. Stay on the landing." or
			"The cable ends under the collapse beside a crushed distance wheel. Nothing answers Tirsa's pull.")
	elseif id=="located" and f.lead then
		if k=="drums" and f.rescue then add("Ask Tirsa for a short pull.","pull") end
		return back("You trace the camera line to a loose loop between the drums at D. The intact left stair reaches it."..(not f.rescue and " You can answer Taelan's call on this set." or ""))
	elseif (id=="pull" or id=="power" or id=="safety") and k=="drums" and f.rescue and f.lead and not f.belay then
		add("Clamp the insulated cord.","power")
		add("Clamp the taut rope from the stair.","safety")
		add("Take up the loop that jumped.","secured","belay")
		local note=id=="power" and "That cord feeds the camera. There's a plug on the end." or id=="safety" and
			"Brek: That's my safety line. Keep it clear for the walk up." or "Tirsa: Once. That's all you're getting."
		return back(note.."\n\nA loop snaps up and falls slack. The cord hums. The rope from the stair stays taut.")
	elseif id=="secured" and f.belay then
		return back("The Ministry clamp bites. Something settles against the case. The drums never turn.\n\nTirsa: I can feel my fingers again. Straight on past the drums. Look for the camera controls by the ruined altar.")
	elseif id=="rig" and k=="chapel" and f.belay and not f.freed then
		if f.rested then
			add("Draw the pin and fold the jib clear.","released","freed","fold")
			return back("The counterweight rests on the low bench. The pin turns freely. Orris holds the carriage steady with both hands.")
		end
		add("Try the hinge pin.","bound")
		add("Lower the counterweight onto the bench.","rest","rested")
		add("Check where the sling would fall.","sling")
		return back("The line holds the boom clear of Orris's leg. His boot is still wedged under the carriage. The weight hanging behind the hinge pulls the two halves tight. A sling supports the lens.")
	elseif id=="bound" then
		add("Examine the jib again.","rig")
		return back("The pin binds. Orris: Feel it pulling sideways? Find somewhere to put that weight first.")
	elseif id=="rest" and f.rested then
		add("Inspect the unloaded hinge.","rig")
		return back("Tirsa eases the weight down onto the bench. The hinge gives a small click.")
	elseif id=="sling" and k=="chapel" and f.belay and not f.rested and not f.freed then
		add("Cut the sling. Let the lens go.","released","freed","cut")
		add("Save the lens. Look at the hinge again.","rig")
		return back("Cut here and the housing will smash on the stone. The carriage will lift clear of the boot.\n\nTirsa: The exposures are on my belt. Do it if you need to.")
	elseif id=="released" and f.freed then
		local how=f.freed=="cut" and "The housing breaks on the stone. The carriage rises." or "The pin slides out. The jib folds neatly over the bench. The lens is intact."
		return back(how.."\n\nOrris pulls his boot free. 'Other boot's fine. Thanks for asking.'\n\nGo back to the belay at D or the upper line at A. Hand the line back and get two replies from the landing.")
	elseif id=="roll" and report(k) and f.freed and not f.bothSafe then
		if f.firstReply then
			local first=f.firstReply=="tirsa"
			add(first and "Call Orris by name." or "Call Tirsa by name.","safe","bothSafe")
			return back((first and "Tirsa: On the landing. Orris is bringing up the rear." or "Orris: At the top. Tirsa's one step behind me.").."\n\nOne reply. Brek keeps the circuit open.")
		end
		add("Tirsa, are you clear?","roll","firstReply","tirsa")
		add("Orris, are you clear?","roll","firstReply","orris")
		return back("Brek takes the slack. You hear two pairs of boots on the steps. Taelan: I want to hear each of them say it.")
	elseif id=="safe" and f.bothSafe then
		if not f.sheet then add("Ask for the contact sheet.","offer") end
		local last=f.firstReply=="tirsa" and "Orris: Across. Both feet." or "Tirsa: Across. I've got the exposures."
		return back(last.."\n\nBrek eases his grip at last.\n\nTaelan: That's everybody. Three hundred credits in your account. Keep the channel open. Tirsa's got something on that last picture.")
	elseif f.taught and (id=="photo" or id=="boot") then
		return back(Fifth.reply(id,f))
	elseif id=="photo" and f.bothSafe then
		if not f.sheet then add("Ask for the contact sheet.","offer") end
		return back((f.freed=="cut" and "Tirsa: I can replace a housing. I can't replace Orris." or "Tirsa: A straight hinge pin. I was expecting a bag of glass.").."\n\nThe first exposure is nearly white. At the edge of the second, a huge stone hand closes over a pair of very small grips.")
	elseif id=="boot" and f.bothSafe then
		return back("Orris: You carry something heavy with a partner, the one in front always gets there first. You'd be surprised how many of them think that means you have too.")
	end
	if id:sub(1,6)=="ground" then return back(G.page(k,id,f,add)) end
	if id:sub(1,5)=="yield" then return back(Y.page(k,id,f,add)) end
	local text=Q.page(k,id,f,add)
	if text then return back(text) end
end
return C
