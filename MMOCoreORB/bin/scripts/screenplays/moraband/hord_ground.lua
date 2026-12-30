-- The lookout follows Tirsa's survey lamp. All views are on the private set.
local G={}
local function desk(k) return k=="hord" or k=="brek" or k=="upper" end
local reader="Use the Hord reader outside at -1323, -583. Go round the break. Watch for wildlife."
local field="Look for a K'lor'slug on the south side near -1310, -610. Stay close. The ground outside is dangerous."
local report="Take the two views to the reader or to Brek's upper line at A."

function G.status(f)
	if not f.high then return reader end
	if f.covered then return report end
	if f.watchMethod=="field" then
		if f.watchKill then return "Mark the field return at the reader or A." end
		return field.." The reader also has stills."
	end
	return "Compare the stills at the reader, -1323, -583, or take the field watch there or at A."
end

function G.options(k,f,add)
	if not desk(k) then return end
	add(f.posted and "Dead Ground - see the new lookout's picture." or
		f.watchJob and "Dead Ground - check the watch." or "Dead Ground - ask about a second lookout.","ground")
end

function G.watching(f)
	return f.watchJob and f.high and f.watchMethod=="field" and not f.watchKill and not f.covered and not f.posted
end

local function near(o,radius)
	local s=SceneObject(o)
	return s:getParentID()==0 and s:getZoneName()=="moraband"
		and (s:getPositionX()+1310)^2+(s:getPositionY()+610)^2<=radius^2
end

-- Core3 also notifies distant group members. Require both ends here and reject lured neighbours.
function G.localDefeat(p,o)
	if not p or not o or not isZoneEnabled("moraband") or not SceneObject(p):isPlayerCreature()
		or not SceneObject(o):isAiAgent() or not near(o,21) or not near(p,32)
		or CreatureObject(p):isDead() or CreatureObject(p):isIncapacitated() or not CreatureObject(o):isDead()
		or SceneObject(p):getDistanceTo3d(o)>32 then return false end
	local ghost=CreatureObject(p):getPlayerObject()
	local mob=AiAgent(o)
	return ghost and PlayerObject(ghost):isOnline() and mob:getCreatureTemplateName()=="klor_slug"
		and not mob:isPet() and mob:isInRangeOfHome(35)
end

function G.apply(k,f,action,save)
	if not desk(k) or f.posted then return false end
	if not f.watchJob then
		if action~="take" then return false end
		save("watchJob","1")
	elseif not f.high then
		if k~="hord" or action~="lip" then return false end
		save("high","lip")
	elseif not f.covered then
		if action=="field" or (action=="camera" and k=="hord") then
			save("watchMethod",action)
		elseif action=="mark" and f.watchMethod=="field" and f.watchKill then
			save("covered","field")
		elseif k=="hord" and f.watchMethod=="camera" then
			if action=="second" and not f.still then save("still","2")
			elseif action=="third" and f.still=="2" then save("still","3")
			elseif action=="match" and f.still=="3" then save("covered","camera")
			else return false end
		else return false end
	elseif action=="post" then save("posted","offset")
	else return false end
	return true
end

local function watches(k,f,add)
	if k=="hord" then
		if f.watchMethod=="camera" then add("Return to the stills.","groundFilm")
		else add("Take the camera watch here.","groundFilm","ground","camera") end
	end
	if f.watchMethod~="field" then
		add(f.watchKill and "Use my field return." or "Take the field watch.","groundField","ground","field")
	else add("Check the field return.","groundField") end
end

local function first(id,add)
	if id=="groundHigh" or id=="groundSlow" or id=="groundEarly" or id=="groundLate" then
		add("Set the loss counter on the ramp.","groundEarly")
		add("Set it one pace before the lip.","groundLate")
		add("Set it just behind the raised lip.","groundSeen","ground","lip")
		if id~="groundSlow" then add("Wind back. One frame at a time.","groundRamp") end
		if id=="groundEarly" then return "The ramp is still lit. See the oval in the dust below the little lamp?" end
		if id=="groundLate" then return "There's a pin of white between two stones. You've still got the lamp. Try the next frame." end
		return "The lamp is low enough to skim the flags. On the ramp it's a white oval. A pace short of the lip it narrows to a pin. Behind the lip there's only stone. The great helmet never leaves the shot.\n\nWhere do you first lose the lamp?"
	elseif id=="groundRamp" then
		add("Advance to the last open flag.","groundFlag")
		return "First frame. The lamp comes off the ramp. A white oval and a short black shadow."
	elseif id=="groundFlag" then
		add("Advance past the lip.","groundSlow")
		return "Second frame. A pin of light between two stones. You can still point to it."
	end
end

local function stills(id,f,add)
	if id=="groundFilm" or id=="groundAgain" then
		if not f.still or id=="groundAgain" then
			add("Advance to the offset exposure.",f.still and "groundSecond" or "groundFilm",not f.still and "ground" or nil,"second")
			return "First still. The high lens looks down the ramp. A white pin on the last open flag. Clean dust all the way to the lamp."
		end
	end
	if id=="groundSecond" or (id=="groundFilm" and f.still=="2") then
		add("Follow the track toward the gate.","groundFilm",f.still=="2" and "ground" or nil,"third")
		return "Second still. Same socket, a lens off to one side. The lamp is behind the lip. Two wet furrows begin beside its foot. There are no furrows on the ramp."
	elseif f.still=="3" then
		add("Match the first track to the open flag.","groundClean")
		add("Match it to the missing lamp behind the lip.","groundCovered","ground","match")
		add("Match it to the gate shadow.","groundOld")
		add("Replay the stills.","groundAgain")
		if id=="groundClean" then return "The lamp was visible there. That patch of dust is smooth." end
		if id=="groundOld" then return "The furrows reach the gate. Where do they start?" end
		return "Third still. At the gate the two lines have already filled with sand. Farther back the lamp shines on the wet tips of the first pair. Where did the track first show up?"
	end
end

function G.page(k,id,f,add)
	if not desk(k) then return end
	if f.posted then
		return "Brek sends a picture. Two boots on the ramp, two boots behind the lip, two boots at the gate.\n\nBrek: Mine. Walked the whole way myself. First time anybody's seen me do it."
	elseif not f.watchJob then
		add("I'll take the watch.","ground","ground","take")
		return "Brek: From that reader I can count the dents in a helmet thirty metres over my head. Yesterday a K'lor'slug got within spitting distance of my boots. I've got one more pair of eyes. Where do I put them?\n\n150 credits. Tirsa has pictures if you'd rather leave the wildlife alone. The reader is out in the open."
	elseif not f.high then
		if k=="hord" then
			if id~="ground" then return first(id,add) end
			add("Follow Tirsa's lamp.","groundHigh")
		end
		return "Brek: Keep the helmet in the picture. Tell me when you lose the light at my feet.\n\n"..reader
	elseif not f.covered then
		if k=="hord" and f.watchMethod=="camera" and id~="ground" then
			add("Switch to the field watch.","groundField","ground","field")
			return stills(id,f,add)
		end
		if (id=="groundField" or id=="groundFall") and f.watchMethod=="field" then
			if k=="hord" then add("Switch to the stills.","groundFilm","ground","camera") end
			if f.watchKill then
				add("Pin the last position of the creature.","groundFall")
				add("Pin the first track beside the lost lamp.","groundCovered","ground","mark")
				if id=="groundFall" then return "Brek: You've told me where it fell. I want to know where the next one will come into view." end
				return "Your party's kill was logged near "..f.watchKill..". Wind the low lens back. Two furrows break out of the dust where the lamp vanished. The high lens has a splendid view of a helmet. Where do you put the counter?"
			end
			return field.."\n\nYour own or your group's local kill counts on watch. No sign of one? Go back to the reader for the stills at any time."
		end
		watches(k,f,add)
		return "The lamp went out of sight behind the lip. Brek wants the first trace a second lookout could pick up.\n\n"..G.status(f)
	end
	if id=="groundCovered" then
		add("Lay out the three views.","ground")
		return (f.covered=="field" and "Field return pinned." or "The furrows and the lost lamp coincide.").." "..report
	end
	add("Try the sentry beside the gate.","groundGate")
	add("Put a second lens higher up.","groundPerch")
	add("Look along the lip from one side.","groundOffset")
	if id=="groundOffset" then
		add("Post the second lookout on the offset view.","groundPosted","ground","post")
		return "The lamp on the open flag shows in both lenses. One pace later the first lens loses it. The side lens keeps the light to the gate, with the twin furrows beside it."
	elseif id=="groundGate" then return "The gate sentry sees the lamp come out from behind the stone. By then you've already lost it. There's no shared frame to call the handoff."
	elseif id=="groundPerch" then return "One flag farther. Then both pictures lose the lamp while the furrows keep going." end
	return "Brek: Give me a place where we can both see it when I call the handoff. Then keep it in sight all the way to the gate."
end
return G
