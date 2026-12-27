local W=require("screenplays.moraband.pall_walks")
local R=require("screenplays.moraband.pall_handover")
local Q={key="things",title="The Things We Leave Behind"}

local tests={
	wShut={"shutTest","Shut the room channel. Load the tread.",
		"The tread drops. A smaller knock follows it. The room pickup is disconnected.",
		"ROOM OFF   /   tread down    +    small strike"},
	wClamp={"clampTest","Clamp the spring. Open the channel and load the tread.",
		"One drop. The little metal stop stays raised. The open room channel adds nothing.",
		"ROOM ON    /   spring held   /   tread down only"},
	wLoose={"looseTest","Release the spring by hand. Leave the stair alone.",
		"The small strike on its own. Fresh metal glints where the spring meets the stop. The board has not moved.",
		"NO LOAD    /   spring free   /   small strike only"}
}
local partners={
	player="Omor shifts the second headset within reach. You stay with him on the field link.",
	dessa="Dessa pulls a chair up beside Omor. The controls are yours on the field link."
}
local modes={full="Full account",trace="Written trace",quiet="Quiet technical watch"}

function Q.read(f)
	f.partner=f.display and partners[f.partner] and f.partner or false
	f.presentation=f.partner and modes[f.presentation] and f.presentation or false
	f.company=f.presentation and true or false
	for _,test in pairs(tests) do
		local flag=test[1]
		f[flag]=f.company and f[flag]=="1"
	end
	f.spring=f.shutTest and f.looseTest
	f.felt=f.spring and f.felt=="stop"
	f.checked=f.felt and f.checked=="single"
	-- The display walks are already complete. Only a new run on the padded
	-- instrument can count for the watch. Save the side and position together.
	local side,n=(f.checked and f.lastRun or ""):match("^(%a+)([0-3])$")
	f.side=f.checked and (side=="mill" or side=="kiln") and side or false
	f.moves=f.side and tonumber(n) or 0
	f.crossing=f.moves==3 and f.crossing==f.side
	R.read(f)
end

function Q.status(f)
	if f.handover then return "Report filed. Omor and Dessa have the next watch together." end
	if not f.company then return "Omor would like company for one last test of the little stair." end
	if not f.spring then return "Test the stair with the room shut and the spring on its own." end
	if not f.checked then return "Pad the stop and check the stroke again." end
	if not f.crossing then return "Take one last walk with the new pad. Either street will do." end
	if f.channel=="open" and not f.outcome then return "A question is waiting. Answer or close the line quietly." end
	if not f.outcome then return "The feet are on the bench. Finish the watch." end
	return "Close the watch sheet and hand over to the next pair."
end

local function start(f,add)
	if not f.partner then
		add("I'll stay with you on the channel.","wMode","partner","player")
		add("Ask Dessa to sit with you. I'll take the controls.","wMode","partner","dessa")
		return "Omor / I've asked to come off solitary watches. There's another chair here now. Somebody will be in it whether you stay or go.\n\nWhen I put a foot on that loose board I get a knock back. Would you stay for one last test? We can do the whole thing over the link."
	end
	if not f.presentation then add("Choose how to take the watch.","wMode")
	elseif f.crossing then R.resume(f,add)
	elseif f.checked then
		if f.side then add("Resume the last walk.",f.moves==3 and "wArrived" or "wStride")
		else add("Choose a street for the last test.","wChoose") end
	elseif f.felt then add("Repeat the stroke with the pad fitted.","wPadded")
	else
		if f.spring then add("Compare the two strikes.","wCompare") end
		add("Open the instrument bench.","wTests")
	end
	if f.handover then return Q.status(f) end
	return partners[f.partner].."\n\n"..(modes[f.presentation] or "Choose the watch format").."  /  "..Q.status(f)
end

local function testMenu(f,add,practice)
	for _,name in ipairs({"wShut","wClamp","wLoose"}) do
		local test=tests[name]
		if practice or f[test[1]] then add(test[2],name)
		else add(test[2],name,test[1],"1") end
	end
end

local function instrument(id,f,add)
	local practice=f.handover
	if id=="wPractice" and practice then
		testMenu(f,add,true)
		add("Check the padded stop.","wSpare")
		add("Back to the report.","wFiled")
		return "Dessa's spare bench  /  The pickup switch here feeds a test load. The duty channel stays closed. Try the press, clamp or spring as often as you like."
	elseif id=="wSpare" and practice then
		add("Back to the spare bench.","wPractice")
		return "One clean drop. The spring comes to rest against the felt."
	elseif tests[id] and (practice or f[tests[id][1]]) then
		local t=tests[id]
		add(practice and "Try another test on the spare." or "Back to the three tests.",practice and "wPractice" or "wTests")
		if f.spring and not practice then add("Compare the two strikes.","wCompare") end
		return t[2].."\n\n"..t[3].."\n\n"..t[4]
	end
	if practice then return end
	if id=="wTests" and not f.felt then
		if f.spring then add("Compare the two strikes.","wCompare") end
		testMenu(f,add,false)
		local marks={}
		for _,name in ipairs({"wShut","wClamp","wLoose"}) do
			local t=tests[name]
			if f[t[1]] then table.insert(marks,t[4]) end
		end
		return "Modern test rig  /  Plunger, return spring and room pickup.\n\nPat / I've given you a switch for the room and a clamp for the spring. We can reset each test. Can you get the second mark without the first?\n\n"..(#marks>0 and table.concat(marks,"\n") or "Trace ready.")
	end
	if not f.spring or f.checked then return end
	if not f.felt then
		if id=="wCompare" or id=="wRoom" then
			add("Put the second knock down to the room.","wRoom")
			add("Follow the bright mark on the spring stop.","wStop")
			add("Run another test.","wTests")
			return (id=="wRoom" and "Pat / I've got the room plug here in my hand. We still get two marks. What can you move without touching the tread?" or
				"Omor lays the strips together. 'Here. The small mark is the same height on both.'").."\n\n"..tests.wShut[4].."\n"..tests.wLoose[4].."\n\nWhat makes the second strike?"
		elseif id=="wStop" then
			add("Fit a slip of felt to the metal stop.","wPadded","felt","stop")
			add("Check the traces again.","wTests")
			return "The return spring hits the stop on the way back. The bright scuff lies just clear of the end of the tread.\n\nDessa / I've a scrap left from lining the case. Shall we put it where the two pieces meet?"
		end
	elseif id=="wPadded" then
		add("Press and release the plunger.","wChecked","checked","single")
		return "The felt covers the scuff. The spring still travels its full length. Omor puts a blank strip under the pen."
	end
end

local function walk(id,f,add)
	if id=="wChecked" then
		add("Set out the last walk.","wChoose")
		return "One solid drop. The pen draws a single mark. The spring comes home against the pad.\n\nFor the first time in the case Omor laughs.\n\n'Well. There's one of us accounted for.'"
	elseif id=="wChoose" then
		add("Start at Vadr's wheel.","wStride","lastRun","mill0")
		add("Start at Ruva's spout.","wStride","lastRun","kiln0")
		return "Dessa / I'd like you to try it with the weight of a foot. Either side. We can put the display back the way you left it.\n\nChoose a fresh run. Only this test figure will move."
	end
	if not f.side then return end
	if f.moves==3 then
		if id=="wArrived" then
			add("Unhook the arm and put the instrument away.","wClear","crossing",f.side)
			return (f.side=="mill" and "The lifted door swings in. One clean knock on the strip and the kettle on the stove." or
				"The door swings out into Kiln Row. The children have made it. A clean strip, no strike on the third tread.").."\n\nOmor / Could you take the feet off for me? They're on little brass pins."
		end
		return
	end
	if id~="wStride" and id~="wLook" and id~="wHelp" and id~="wMiss" then return end
	local step=f.moves+1
	local name,part,options,right=W.instruction(f.side,step)
	local function advance()
		add(options[right+1],step==3 and "wArrived" or "wStride","lastRun",f.side..step)
	end
	if id=="wMiss" then
		add("Try that move again.","wStride")
		add("Take Dessa's hand for this move.","wHelp")
		return part.miss.."\n\nThe figure goes back to the same mark. The pad stays in place."
	elseif id=="wHelp" then
		advance()
		add("Let me try it.","wStride")
		return part.hint
	end
	for i=1,2 do
		if i==right then advance() else add(options[i+1],"wMiss") end
	end
	add("Inspect the model.","wLook")
	add("Ask Dessa to guide this move.","wHelp")
	add("Choose a fresh run.","wChoose")
	local lead=step==1 and "The pad is in place. Start at the water." or step==2 and "The little figure reaches the foot of the stair." or
		f.side=="mill" and "One solid knock. The bolt slides back. The spring makes no second strike." or
		"The third tread passes in silence. The sleeper lies still."
	return name.."  /  "..options[1].."\n\n"..lead.."\n\n"..part.scene..(id=="wLook" and "\n\n"..part.look or "")
end

local function page(id,f,add)
	if id=="things" then
		return Q.title.."   /   10,000 credits + 25,000 bonus\n\n"..start(f,add)
	elseif id=="wMode" and f.partner and not f.company then
		add("Full account.","wTests","presentation","full")
		add("Written trace.","wTests","presentation","trace")
		add("Quiet technical watch.","wTests","presentation","quiet")
		return partners[f.partner].."\n\nThe full account and the written trace can include an unsettling incident. You can switch to the quiet watch before it begins. Quiet keeps to the instrument test. Every version has the same fee."
	end
	if not f.company then return end
	if f.handover or not f.checked then
		local text=instrument(id,f,add)
		if text then return text end
	end
	if f.crossing then return R.page(id,f,add) end
	if f.checked then return walk(id,f,add) end
end

function Q.page(id,f,add)
	if not f.display or (id~="things" and not id:match("^w[A-Z]")) then return end
	local text=page(id,f,add)
	if text and f.company and not f.channel and f.presentation~="quiet" then
		add("Switch to the quiet technical watch.","things","presentation","quiet")
	end
	return text
end

function Q.apply(id,f,action,value,save)
	if not f.display or f.handover then return false end
	if action=="partner" and not f.partner and id=="things" and partners[value] then
		save(action,value)
	elseif action=="presentation" and f.partner and not f.channel and
		((id=="wMode" and not f.company and modes[value]) or (f.company and value=="quiet" and f.presentation~="quiet")) then
		save(action,value)
	elseif not f.company then return false
	elseif f.crossing then return R.apply(id,f,action,value,save)
	elseif id=="wTests" and not f.felt and not f[action] and value=="1" and
		(action=="shutTest" or action=="clampTest" or action=="looseTest") then
		save(action)
	elseif id=="wStop" and f.spring and not f.felt and action=="felt" and value=="stop" then
		save(action,value)
	elseif id=="wPadded" and f.felt and not f.checked and action=="checked" and value=="single" then
		save(action,value)
	elseif not f.checked then return false
	elseif id=="wChoose" and f.moves<3 and action=="lastRun" and (value=="mill0" or value=="kiln0") then
		save(action,value)
	elseif (id=="wStride" or id=="wLook" or id=="wHelp") and action=="lastRun" and f.side and f.moves<3 and value==f.side..(f.moves+1) then
		save(action,value)
	elseif id=="wArrived" and f.moves==3 and action=="crossing" and value==f.side then
		save(action,value)
	else return false end
	return true
end
return Q
