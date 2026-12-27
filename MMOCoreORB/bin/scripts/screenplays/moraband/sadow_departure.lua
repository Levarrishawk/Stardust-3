-- Personal performance at the dry walk. The model and the voices are all in the folio.
local Exhibit=require("screenplays.moraband.sadow_exhibit")
local L={}
local sequence="CWEX"
local cues={
	C={"Comet. Open the high lamp.","A point shines low in the water.","There. At the foot of the stone."},
	W={"Wing. Change to the middle lamp.","The first point goes dark. Another glides into its place.","It's moving. Hold it there."},
	E={"Eye. Change to the low lamp.","The point rises into the gap between the guides.","It's clear of the lid."},
	X={"Pull the common cord.","Only the two steady guides remain.","He's gone."}
}
local function nextStep(f)
	if f.secondRun then return "Choose the first showing with Vessa at A or Bray at the outpost (-1707, -668)." end
	if f.vanished then return "C. Reset from the fourth bay, keep the guides lit and watch the last cue from behind the screen." end
	if f.seated then return "C. Call the lights on the reflection tray. Ivo has the audience view." end
	return "Descend from B. Use the reflection tray at the far end of the centre walk between the pools (C)."
end
L.job={key="departure",title="The Last Departure",next=nextStep}
L.greeting=Exhibit.greeting

function L.offer(k,f,add)
	if not f.sent then return end
	if f.showing then
		add("The Last Departure - my travelling exhibit.","depArchive")
	elseif f.secondRun and Exhibit.office(k) then
		add("The Last Departure - choose the first showing.","depExhibit")
	elseif k=="pool" and not f.secondRun then
		add("The Last Departure - take the controls.","depStage")
	else
		add("The Last Departure - where to go.","depRoute")
	end
end

local function ready(f)
	return f.sightline=="centre" and f.leftGuide and f.rightGuide and f.pipCord=="common"
end

local function setup(id,f,add)
	local line="Pip has the model. Vessa slips behind the screen. Ivo is watching from her ship through the field lens.\nIvo: Give me the seat a visitor would have had."
	if not f.sightline then
		add("Place the lens on the centre walk.","depWalk",{sightline="centre"})
		add("Stand the lens on the outside edge.","depEdge")
		add("Look through the attendant's slot.","depSlot")
		if id=="depEdge" then line="Ivo: The right guide is sitting on the rim of the pool. I can't see into the gap."
		elseif id=="depSlot" then line="Ivo: I can see Vessa's sleeve, a bit of floor and three loose ends. Is this the cheap seat?" end
	else
		if not f.leftGuide then add("Align the left guide with its white point.","depLeft",{leftGuide="1"}) end
		if not f.rightGuide then add("Align the right guide with its white point.","depRight",{rightGuide="1"}) end
		if not f.pipCord then
			add("Give Pip the common cord.","depCord",{pipCord="common"})
			add("Give Pip the highest lamp pull.","depSingle")
		end
		if ready(f) then add("Hold the guides steady. Seat Ivo.","depReady",{seated="1"}) end
		add("Move the lens and set up again.","depStage",{sightline="",leftGuide="",rightGuide="",pipCord=""})
		line=id=="depSingle" and "Pip: That will open Comet. I need the one that clears the notch." or
			"Vessa: Use the two white points on the drawing. Give Pip the line that closes every shutter."
	end
	return line.."\n\nWalk: "..(f.sightline and "centre" or "choose a view")..". Guides: "..
		(f.leftGuide and "left set" or "left loose")..", "..(f.rightGuide and "right set" or "right loose")..
		". Pip: "..(f.pipCord and "common cord." or "waiting for the return.")
end

local function account(path)
	local lines={}
	for i=1,#path do lines[i]=cues[path:sub(i,i)][3] end
	return table.concat(lines," ")
end

local function consequence(path,c)
	if c=="X" and #path==0 then return "Only the guides shine. Ivo: Where did the rest of it go?" end
	if c=="X" then return "The point goes out. Ivo: Where did the rest of it go?" end
	if path:sub(-1)==c then return "Ivo: Still in the same place. Are you waiting for me to blink?" end
	if path:sub(-1)=="C" and c=="E" then return "Ivo: One light at the foot, another at the top. I saw two separate lights." end
	if c=="C" or path:sub(-1)=="E" then return "Ivo: It's coming back down to the stone. Are we watching him return?" end
	if c=="E" then return "Ivo: He's already up between the guides. Try it from the foot of the stone." end
	return "Ivo: The light starts halfway up. I missed it leaving the stone."
end

-- Rehearsals encode at most four calls in the page ID. They never write evidence.
local function rehearse(path,add)
	local last=path:sub(-1)
	local text="Try the lamp order freely. The live take stays where you left it."
	if last~="X" and #path<4 then
		for c in sequence:gmatch(".") do add(cues[c][1],"depDry"..path..c) end
	end
	if #path>0 then
		add("Undo the last rehearsal cue.","depDry"..path:sub(1,-2))
		if #path>1 then add("Rehearse from the start.","depDry") end
		if path==sequence then text="Ivo: "..account(path)
		elseif path:sub(1,3)=="EWC" then text="Ivo: He came back. Between the guides, halfway down, then right back to the stone."
		elseif path==sequence:sub(1,#path) then text=cues[last][2].." Ivo: "..cues[last][3]
		elseif #path==1 or last=="X" or last==path:sub(-2,-2) or path:sub(-2)=="CE" or path:sub(-2)=="EW" or path:sub(-2)=="WC" then
			text=consequence(path:sub(1,-2),last)
		else text=cues[last][2] end
	end
	add("Leave rehearsal.","depStage")
	return "Dry rehearsal. "..#path.." of 4.\n\n"..text
end

local function firstComplete(f)
	return ready(f) and f.seated and f.firstCues==sequence and f.vanished and f.audienceView=="walk"
end
local function secondComplete(f)
	return firstComplete(f) and f.rewound and f.secondCues==sequence
end

local function performance(id,f,add)
	local again=f.vanished
	local key=again and "secondCues" or "firstCues"
	local path=f[key] or ""
	if #path>=4 or path~=sequence:sub(1,#path) then
		add("Reset this take.","depRetry",{[key]=""})
		return "Pip: This cue strip is out of order. Let me give you a clean one."
	end
	local nextCue=sequence:sub(#path+1,#path+1)
	local function call(label,dest)
		local change={[key]=path..nextCue}
		if not again and nextCue=="X" then change.vanished="1" change.audienceView="walk" end
		add(label,dest,change)
	end
	local wrong=id:match("^depMiss([CWEX])$")
	local line="Ivo: I've got two steady lights. I'm ready."
	if wrong then
		line="Preview. "..consequence(path,wrong).."\nPip restores the last good position."
		add("Try that cue again.","depStage")
	elseif id=="depHint" then
		line="Vessa: "..cues[nextCue][1].." "..cues[nextCue][2]
	elseif #path>0 then
		line=cues[path:sub(-1)][2].."\nIvo: "..account(path)
	elseif again then line="Fourth bay reset. The two fixed guides never went out. Bray is listening." end
	if again and #path==0 and firstComplete(f) then
		add("Have Pip repeat the saved four calls.","depRepeat",{secondCues=f.firstCues})
	end
	for c in sequence:gmatch(".") do
		if c==nextCue then call(cues[c][1],"depCue"..c)
		else add(cues[c][1],"depMiss"..c) end
	end
	if #path>0 then
		add("Undo the last good cue.","depUndo",{[key]=path:sub(1,-2)})
		if #path>1 then add("Start this take again.","depRetry",{[key]=""}) end
	end
	add("Try a dry rehearsal.","depDry")
	add("Show me one step.","depHint")
	call("Have Vessa call it.","depGuide")
	return (again and "Second" or "First").." take. "..#path.."/4. Centre walk, both guides, Pip on the common cord.\n\n"..
		line.."\n\nB. Comet, Wing, Eye. J. High, middle, low. C. Lower the lamp to lift the image. The fourth cord closes all."
end

local function stage(id,f,add)
	if not f.seated then return setup(id,f,add) end
	if f.vanished and not f.rewound then
		add("Reset from the fourth bay. Leave both guides on.","depReset",{rewound="1"})
		add("Ask Pip to darken the guides as well.","depBlack")
		return "Only the two guides remain.\nIvo: "..account(f.firstCues).."\n\n"..
			(id=="depBlack" and "Pip: Then Bray would see us setting the stage. Keep his two fixed points." or
			"Bray: Sorry. I was writing down the position of the first light. Did he go?\n\nCould you do it again?")
	elseif f.secondCues==sequence then
		add("Watch the last cue from Vessa's position.","depBehind",{operatorView="screen",secondRun="1"})
		return "The light leaves the lid a second time. The two guides stay put.\nIvo: "..account(f.secondCues)..
			"\n\nBray: Exactly the same.\nVessa: Pip kept my view too. Take the last few seconds from here."
	end
	return performance(id,f,add)
end

local function complete(f)
	return secondComplete(f) and f.operatorView=="screen" and f.secondRun
end

function L.savedTake(f)
	if complete(f) then return f.firstCues end
end

function L.page(k,id,f,add)
	if not f.sent then return end
	local dry=id:match("^depDry([CWEX]*)$")
	if dry and #dry<=4 and (f.showing or (k=="pool" and f.seated)) then
		return rehearse(dry,add)
	end
	if f.showing then return Exhibit.archive(id,f,add) end
	if id=="depRoute" or id=="depBehind" then
		add("Directions from here.","route")
		if f.secondRun then
			return "Behind the screen there's a pull across Vessa's boots. The notch lifts. Three shutters fall. On the other side somebody draws breath.\n\nVessa: I've heard him leave twice. I haven't seen a single star.\n\n"..nextStep(f)
		end
		return "Ivo: You got me out of flying that course. Now I'd like to see what the people down here saw.\n\n"..nextStep(f).." The Ministry offers 300 credits for a travelling exhibit."
	end
	if f.secondRun then
		if Exhibit.office(k) and complete(f) then return Exhibit.draft(id,f,add) end
	elseif k=="pool" then
		return stage(id,f,add)
	end
end

-- The offered row is rebuilt by the server. Recheck the saved takes before
-- switching perspective and before committing the permanent first showing.
function L.apply(p,k,id,f,changes,save)
	if not f.sent then return false end
	if f.showing then return Exhibit.answer(id,f,changes,save) end
	if f.secondRun then
		if not complete(f) or not Exhibit.office(k) then return false end
		return Exhibit.file(p,id,f,changes,save)
	end
	if k~="pool" then return false end
	if changes.seated and not ready(f) then return false end
	if changes.firstCues or changes.secondCues then
		if not f.seated or not ready(f) then return false end
		local second=changes.secondCues~=nil
		if second then
			if not firstComplete(f) or not f.rewound then return false end
		elseif f.vanished then return false end
		local path=changes.firstCues or changes.secondCues
		if #path>4 or path~=sequence:sub(1,#path) then return false end
	end
	if changes.vanished and (f.firstCues~="CWE" or changes.firstCues~=sequence) then return false end
	if changes.rewound and not firstComplete(f) then return false end
	if changes.secondRun and not secondComplete(f) then return false end
	for key,value in pairs(changes) do save(key,value) end
	return true
end
return L
