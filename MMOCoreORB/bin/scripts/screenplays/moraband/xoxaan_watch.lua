-- The tray belongs to the visitor. Only the first settled watch is evidence.
local A={}
local function other(turn) return turn=="v" and "p" or "v" end
local names={p="You",v="Ves"}

-- Size, opener and the moves themselves fit in nine characters. Reconstruct
-- the count and both seats from that one saved line on every visit.
local function play(line)
	if not line or not line:match("^[67][pv][12]*$") then return end
	local n,turn=tonumber(line:sub(1,1)),line:sub(2,2)
	local last,previous
	for i=3,#line do
		local take=tonumber(line:sub(i,i))
		if take>n then return end
		n=n-take
		previous,last=last,names[turn].." took "..take.."."
		turn=other(turn)
	end
	local history=previous and (previous.."  "..last) or last or "No moves yet."
	return n,turn,history
end

function A.result(line)
	local n,turn=play(line)
	if n==0 then return turn=="v" and "visitor" or "ves" end
end

local function move(n)
	-- Leave one modulo three. From a losing position vary the opening.
	if n==1 then return 1 end
	if n%3==1 then return n==4 and 2 or 1 end
	return (n-1)%3
end

local function settled(f) return f.watchJob and f.watchDuty and f.washer end
local function startPage(id) return id=="wSeven" or id=="wSix" end
local function playing(id)
	return id=="wGame" or id=="wMe" or id=="wHim" or id=="wOne" or id=="wTwo" or id=="wVesMove" or id=="wHint"
end

function A.valid(k,f,flag,value,page)
	if k~="well" then return false end
	if flag=="watchJob" then return page=="wAsk" end
	if flag=="washer" then return page=="wRock" end
	if flag~="watchGame" then return false end
	if startPage(page) then
		local size=page=="wSix" and "6" or "7"
		return (size=="7" or settled(f)) and (value==size.."p" or value==size.."v")
	end
	local n,turn=play(f.watchGame)
	if not playing(page) or not n or n==0 then return false end
	if turn=="v" then return value==f.watchGame..move(n) end
	return value==f.watchGame.."1" or (n>=2 and value==f.watchGame.."2")
end

function A.site(k,f,add)
	if k=="well" then add("First Watch - open the sample tray.","wTray") end
end

local function choices(f,add)
	if not f.watchJob then add("What does Ves want checked?","wAsk") end
	if play(f.watchGame) then add("Look at the last position.","wGame") end
	add("Set out all seven counters.","wSeven")
	if settled(f) then add("Just the six originals this time.","wSix") end
	add(f.washer and "Read the stores number again." or "Rock the crooked counter.","wRock")
	if f.watchDuty then
		add("Take first watch yourself.","wLamp")
		add("Leave Ves on first watch.","wNight")
	end
end

function A.page(k,id,f,add)
	if id=="wNotes" then
		if k=="well" then add("Open the tray.","wTray") end
		local state=f.watchDuty=="visitor" and "I took first watch." or f.watchDuty and "Ves took first watch." or "No watch decided."
		return "First Watch  /  Use the survey case at the dry well in 05. "..(f.watchJob and "Ves asked for a game and a count." or "Ask Ves for the job when you like. Practice counts.").."\n"..state.." "..(f.washer and "One Ministry washer." or "One piece rocks.")
	end
	if k~="well" then return end
	if id=="wTray" or id=="wCase" then
		choices(f,add)
		if settled(f) then return "First Watch  /  Six polished stones and one stores washer. 'I can tell you how we play it on the winch crew,' says Ves. 'You'll have to ask the stones how they played it here.'" end
		return "A Ministry sample tray sits in the well case. Seven polished pieces slide down to one end. One rocks back and forth.\nVes comes over the wire. 'Found them in the sweepings. Looks like our old watch game. Fancy a hand?'"
	end
	if id=="wAsk" and not f.watchJob then
		add("I'll settle the watch and check your pieces.","wCase","watchJob")
		add("Just a look.","wTray")
		return "'Six of those sit flat. Tell me why the other one won't. And we still owe the crew a first watch. If we've played already, I'll stand by the result.'"
	end
	if id=="wRock" then
		if f.washer then add("Turn it over.","wUnder") else add("Turn it over.","wUnder","washer") end
		add("Put it back.","wTray")
		return "A thin shadow opens under the rim when you press it. The top feels smooth. There's a little burr underneath."
	end
	if id=="wUnder" and f.washer then
		add("Return to the tray.","wTray")
		if f.watchGame then add("Carry on playing.","wGame") end
		return "MINISTRY STORES  /  61-28. Fresh file marks on the rim.\n'I lost one down the well,' says Ves. 'Borrowed a washer off the spare pump. I was going to put it back before anybody tried to pump anything.'"
	end
	if startPage(id) then
		if id=="wSix" and not settled(f) then return end
		local size=id=="wSix" and "6" or "7"
		add("I'll open.","wMe","watchGame",size.."p")
		add("Let Ves open.","wHim","watchGame",size.."v")
		add("Leave the tray as it was.","wTray")
		return size.." pieces. Take one or two each turn. Whoever takes the last keeps first watch. Choosing an opener starts a fresh game.\n'Guests go first,' says Ves, rather quickly."
	end
	if playing(id) then
		local line=f.watchGame
		local n,turn,history=play(line)
		if not n then return end
		local text=n.." left.  "..history.."\n"
		if n==0 then
			local mine=A.result(line)=="visitor"
			text=text..(mine and "You have first watch. 'Very kind of you,' says Ves." or "Ves has first watch. 'I knew I should have made you start.'")
			add("Stand the watch.",mine and "wLamp" or "wNight")
			add("Offer to swap.",mine and "wNight" or "wLamp")
		elseif turn=="v" then
			text=text.."Ves to play."
			add("Let Ves take his turn.","wVesMove","watchGame",line..move(n))
		else
			text=text.."Your turn."
			add("Take one.","wOne","watchGame",line.."1")
			if n>=2 then add("Take two.","wTwo","watchGame",line.."2") end
		end
		if id=="wHint" then
			text=text.."\nLeave Ves four, then one. Answer one with two and two with one. From seven the opener can be made to take the last. That's why guests go first."
		else add("Ask for a hint.","wHint") end
		if not f.washer and line:sub(1,1)=="7" then
			text=text.."\nOne counter rocks."
			add("Look at the rocking piece.","wRock")
		end
		add("Pick a new opener.","wSeven")
		if settled(f) then add("Start again with six.","wSix") end
		add("Put away the tray.","site")
		return text
	end
	if f.watchDuty and (id=="wLamp" or id=="wNight") then
		add("Swap watches.",id=="wLamp" and "wNight" or "wLamp")
		add("Go back to the tray.","wTray")
		if id=="wLamp" then return "A bead of water forms under the lamp cover. A little grey animal climbs the cord, braces its back feet against the glass and drinks it. It settles in to wait for the next drop. So do you." end
		return "'My first night on the winch, old Ras let me start. Gave me a game every night for a month. Then he came down with a cough and I let him start. First full night's sleep I ever got on that rig.'"
	end
end

return A
