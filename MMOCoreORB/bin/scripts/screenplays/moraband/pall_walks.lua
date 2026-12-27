-- Two walks on the folding copy. Completed walks can be tried again using
-- only page navigation. The first traversal keeps a separate position per side.
local W={}
local controls={
	{"Water","Follow the water upstream.","Follow the water downstream."},
	{"Third step","Step over the third step.","Put your weight on the third step."},
	{"Door","Lift the door and push.","Pull the door towards you."}
}
local positions={"start","water","tread","door"}
local steps={water=1,tread=2,door=3}
local walks={
	mill={
		name="Vadr / The mill house",right={1,2,1},
		{
			scene="Start beside the turning wheel. A path runs along each bank. Ilin reads Vadr's note. 'We were just above the wheel.'",
			look="Above the wheel a narrow wooden race feeds it from the high bank. Below it the water flattens and spreads between lines of washing.",
			hint="Dessa / Watch a chip float over the wheel. Go the other way, back towards the head of the race.",
			miss="A sheet, wrung out and hung to dry, slaps you in the face. The path ends at the washed linen.",
			result="You climb against the current. A little stair begins at the high end of the race."
		},
		{
			scene="The end of the third board stands proud. Vadr has marked it twice. 'Make this one sound. She'll have the water on.'",
			look="One end of the tread rests on a pin. The other has room to fall the width of a little finger. There is no handle outside the door.",
			hint="Dessa / His sister knows his foot. Put a little weight here so she can hear him coming.",
			miss="You reach a cold door. The bolt stays home. There is no way to draw it from this side.",
			result="The board knocks. Beyond the door his sister draws the bolt. A kettle settles on the stove."
		},
		{
			scene="The door is unbolted. Its free end still catches on the sill. The scrape rises towards that corner.",
			look="The hinge has sagged. A stop laps over the outside edge. You can slip your fingers under the low corner.",
			hint="Dessa / Lift the low corner clear of the sill. Push away from the stop.",
			miss="The door shudders against the outside stop. A little dust comes down on your sleeve.",
			result="The leaf clears the sill. A thread of steam escapes past your hand. His sister has put out two cups. The handle of one is turned towards the door."
		}
	},
	kiln={
		name="Ruva / Kiln Row",right={2,1,2},
		{
			scene="Start at the public spout. Small wet footprints lead into a stripe of clay. Ruva has scratched two round pits at the end of the line.",
			look="At C, the drain slopes away from the spout. The fine silt gets thicker towards the settling pits. A cistern stands behind the spout.",
			hint="Dessa / Drop a pinch of clay into the channel. Follow it as it washes towards the two pits.",
			miss="You come up against the blank wall of the cistern. There are no steps here.",
			result="The clay settles in two pits. Beyond the second, chalk footprints run up a flight of steps."
		},
		{
			scene="Chalk game / One, two, a long foot, four. Ilin reads the rule. 'Father's on nights. First one to wake him gets the heel of the loaf.'",
			look="There is a heel on the second tread and a toe on the fourth. A little figure sleeps inside, one arm over his eyes.",
			hint="Dessa / He's just come off the night firing. Put one foot on two and stretch the other to four.",
			miss="The third board claps. The sleeper rolls over. The children run back to the foot of the stair, accusing each other in whispers.",
			result="A long stride. The sleeper's arm stays over his eyes. The children wait for you at the door."
		},
		{
			scene="The pivot from B is under your hand. Its fan of wear sweeps into the street. A table stands just inside.",
			look="Dessa fits the last half of the fan to the threshold. The scuffed arc passes between your feet. The floor beside the table is clean.",
			hint="Dessa / Give the table room. Take a step back into the street and bring the door with you.",
			miss="The leaf catches the table. A bowl begins to turn on its rim. A small hand catches it.",
			result="You step aside. The door follows you into the street. Behind it a child slides along a bench to make room.\n\nPat / Oh. That's where everybody ate."
		}
	}
}

-- The last watch shares the controls and clues, with its own saved run.
function W.instruction(key,step)
	local walk=walks[key]
	return walk.name,walk[step],controls[step],walk.right[step]
end

function W.read(f)
	for key in pairs(walks) do
		local at=f.fit and steps[f[key]] or 0
		f[key.."At"]=at
		f[key]=at==3
	end
end

function W.offer(key,f,add)
	local at=f[key.."At"]
	local step=at==3 and 1 or at+1
	local verb=at==3 and "Replay" or at==0 and "Begin" or "Resume"
	add(verb.." "..walks[key].name.." - "..controls[step][1],key..step)
end

local function parse(id)
	local key,step,view=id:match("^(%a+)([1-4])(%a*)$")
	if not walks[key] then return end
	return key,tonumber(step),view
end

function W.page(id,f,add)
	if not f.fit then return end
	local key,step,view=parse(id)
	if not key then return end
	local walk=walks[key]
	local done=f[key]
	if not done and step~=f[key.."At"]+1 then return end
	if step==4 and done then
		local other=key=="mill" and "kiln" or "mill"
		if not f[other] then W.offer(other,f,add)
		elseif not f.display then add("Compare the walks with Ruva's bill.","hAccount")
		else add("See the finished display.","hFiled") end
		add("Go back to the two walks.","hWalks")
		return walk.name.."\n\n"..walk[3].result
	end
	local choice=controls[step]
	local part=walk[step]
	local here=key..step
	local function move(label,to)
		if done then add(label,key..to)
		else add(label,key..to,key,positions[to]) end
	end
	local caption=walk.name.."  /  "..choice[1]..(done and "  /  Practice" or "")
	if view=="Miss" then
		add("Try this move again.",here)
		add("Have Dessa guide this move.",here.."Help")
		return caption.."\n\n"..part.miss.."\n\nDessa sets the figure back at the same choice."
	elseif view=="Help" then
		move(choice[walk.right[step]+1],step+1)
		add("Let me try it myself.",here)
		return caption.."\n\n"..part.hint
	elseif view~="" and view~="Look" then return end
	for i=1,2 do
		if i==walk.right[step] then move(choice[i+1],step+1)
		else add(choice[i+1],here.."Miss") end
	end
	if view=="" then add("Inspect the "..({"approach","tread","hinge"})[step]..".",here.."Look")
	else add("Check the directions again.",here) end
	add("Have Dessa guide this move.",here.."Help")
	if step>1 then move("Step back one move.",step-1) end
	add("Switch walks at the bench.","hWalks")
	local lead=step>1 and walk[step-1].result or "Dessa's reconstruction. Ilin translated the notes. No family recording survives."
	return caption.."\n\n"..lead.."\n\n"..part.scene..(view=="Look" and "\n\n"..part.look or "")
end

function W.apply(id,f,action,value,save)
	local key,step,view=parse(id)
	if not key or not f.fit or f[key] or action~=key or step~=f[key.."At"]+1 then return false end
	if view~="" and view~="Look" and view~="Help" then return false end
	local forward=value==positions[step+1]
	local back=step>1 and view~="Help" and value==positions[step-1]
	if not forward and not back then return false end
	save(key,value)
	return true
end
return W
