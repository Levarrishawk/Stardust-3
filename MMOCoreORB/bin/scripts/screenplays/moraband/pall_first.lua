-- The First of His Name. Use impressions, never the tomb or an actual weapon.
local N={key="first",title="The First of His Name"}
local slips="D   /   To Ajunta Pall, our lord, the six hearths gave their doors.\nF   /   To Ajunta Pall, first Dark Lord of the Sith, the six hearths gave their doors."
local entries={
	later="A later assertion of precedence.",
	tradition="An earlier tradition, possibly renewed here."
}
local finding="The name survives on the older band. Here the word 'first' runs across the repair of a stripped sword mount. The cut predates the robbers' lever."
local limit="This stone cannot date the founding of the Order or tell us when Pall first bore the title."
N.plates={
	I={"Lower the lens. Include the broken edge and the grain.","Centre Pall's name against the bier.",
		"Ilin / A perfect name. So perfect that the catalogue has put the piece on the lid already. Could I see the part without any letters on it?",
		"Beside the displaced lid lies a thin piece of facing. The grain runs the length of the line. One edge has a step cut into it, broken across the middle of a rivet hole. A wedge has torn through the last stroke of a word."}
}

-- S seats the sword, P strips and patches the mount, T cuts the title.
-- Keep wrong attempts as well. A player can undo one operation on returning.
local function valid(s)
	if type(s)~="string" or #s>3 or s:find("[^SPT]") then return false end
	for i=2,#s do
		if s:sub(1,i-1):find(s:sub(i,i)) then return false end
	end
	return true
end

function N.read(f)
	f.bothStudies=f.translation and f.reuse
	f.facing=f.bothStudies and f.photoI
	f.join=f.facing and f.join=="rack"
	f.masonry=f.join and f.masonry and valid(f.masonry) and f.masonry or ""
	f.layers=f.join and f.masonry=="SPT" and f.layers=="scar"
	f.title=f.layers and entries[f.title] and f.title or false
end

function N.status(f)
	if f.title then return "Catalogue filed. Omor has a measurement from the hidden edge." end
	if f.layers then return "Ilin is holding the catalogue open. Choose a reading of 'first'." end
	if f.join then return "Resume the work on Dessa's copy of the mount." end
	if f.facing then return "Compare the loose facing from I with the copies from D and F." end
	return "Ilin needs the broken facing at I. Use the survey or go past H to the displaced lid."
end

local function trial(id,add)
	if id=="nMatch" or id=="nBier" or id=="nBand" then
		add("Match the name to the bier beside the lid.","nBier")
		add("Fit it into the public dedication at D.","nBand")
		add("Try the empty sword rack at F.","nRack")
		add("Ask Dessa to feel the edge.","nEdgeHint")
		local lead=id=="nBier" and "The two halves of the name read beautifully. Omor runs a finger along the grain. It meets the grain of the bier at a right angle. The fragment rocks on the flat bed." or
			id=="nBand" and "The sentence fits. But the band at D has an unbroken edge. The step on the back of your piece leaves a finger's width of daylight." or
			"Dessa / You can put that name together in three places. Try putting the stone together."
		return lead.."\n\nI  /  A broken step and half a rivet hole.\nD  /  A continuous band. Read from the palm below the name towards the six hearths.\nF  /  Pat's cast includes a stepped recess beside a filled socket. Half a circle breaks its edge."
	elseif id=="nEdgeHint" then
		add("Set the step into the rack at F.","nRack")
		return "Dessa / That little step is a rebate. It was meant to sit in another piece. On Pat's casting, I can get my nail under just such a lip. Let's try the two half circles."
	elseif id=="nRack" or id=="nTurn" then
		add("Read from the hearths back to the palm.","nTurn")
		add("Start at the palm and read towards the hearths.","nJoined","join","rack")
		add("Have Ilin place the first sign.","nPalm")
		add("Try another surface.","nMatch")
		local result=id=="nTurn" and "The step is upside down. The halves of the hole face away from each other. Read the repeated gift as the visitor did at D." or
			"The step fits the recess in the empty rack. Part of the gift is missing. Which way should Dessa turn the facing to recover the line?"
		return result.."\n\nD  /  Palm below Pall's name, then the six hearths.\nF  /  One half of a rivet hole, then a gap, then the six hearths."
	elseif id=="nPalm" then
		add("Put the palm first and seat the piece.","nJoined","join","rack")
		return "Ilin / Remember the brother with the bowl? The palm belongs to the recipient. Put Pall's name at that end. Now both halves of the hole meet."
	end
end

local actions={
	{"S","Seat the sword in the mount."},
	{"P","Strip the mount and fill the socket."},
	{"T","Cut the expanded title."}
}

local function impression(s)
	if s=="" then return "A blank cast. An empty socket. A loose peg." end
	local mark={}
	for i=1,#s do
		local before=s:sub(1,i-1)
		local step=s:sub(i,i)
		if step=="S" then
			table.insert(mark,before:find("P") and "Sword / The peg strikes solid stone. It cannot seat." or "Sword / The peg seats snugly and scores the socket.")
		elseif step=="P" then
			local result=before:find("S") and "The sword comes out. The fill seals its scratches." or "Plaster fills the empty socket."
			if before:find("T") then result=result.." The plaster swallows half of 'first'." end
			table.insert(mark,"Patch / "..result)
		else
			table.insert(mark,before:find("P") and "Title / The chisel cuts 'first' across the dry patch." or "Title / The chisel skips the open socket. A gap splits 'first'.")
		end
	end
	return table.concat(mark,"\n")
end

local function bench(s,add,practice)
	local function change(label,nextOrder)
		if practice then add(label,"nCopy"..nextOrder)
		else add(label,"nBench","masonry",nextOrder) end
	end
	if s=="SPT" then
		add("Inspect the last stroke of 'first'.",practice and "nDated" or "nScar")
	else
		for _,op in ipairs(actions) do
			if not s:find(op[1]) then change(op[2],s..op[1]) end
		end
		if not practice then add("Ask Dessa to guide one move.","nAssist") end
	end
	if #s>0 then change("Undo the last operation.",s:sub(1,-2)) end
	if #s>1 then change("Start with another blank.","") end
	local result=#s<3 and "What did the masons do next?" or s=="SPT" and "The marks agree. One more tool touched this face." or
		"Dessa / Hold it up against the cast. Can you see where they part company?"
	return (practice and "Spare copy" or "Dessa's bench").."  /  "..impression(s).."\n\nF  /  Peg scratches under the fill. A continuous word across it.\n\n"..result
end

local function assist(s,add)
	if s=="" then
		add("Press the peg into the empty socket.","nBench","masonry","S")
		return "Dessa / The scratches are inside the hole. Give the sword a seat while the hole is still open."
	elseif s=="S" then
		add("Lift out the sword and fill the socket.","nBench","masonry","SP")
		return "Dessa / The peg left those scratches. They survived because the next hand covered them. Give me the peg and take the plaster."
	elseif s=="SP" then
		add("Cut through the patch.","nBench","masonry","SPT")
		return "Dessa / Wait till the fill sets. Now you can carry the word all the way across it."
	elseif s~="SPT" then
		add("Lift away the last operation.","nBench","masonry",s:sub(1,-2))
		return "Dessa / The sword needs an open socket and the word needs a closed one. Let's go back one move.\n\n"..impression(s)
	end
end

local function catalogue(id,f,add)
	if id=="nFiled" and f.title then
		add("Follow the grain with Omor.","nOffcut")
		add("Try the work again on a spare copy.","nCopy")
		add("Read both dedications again.","first")
		return "Ministry catalogue  /  "..entries[f.title].."\n\n"..finding.."\n\n"..limit.."\n\nIlin slips the word 'earliest' out of the printer's tray. 'He was going to use the large type for that.'"
	elseif id=="nOffcut" and f.title then
		add("Read the filed entry.","nFiled")
		return "Omor / To Ajunta Pall, our lord... Wait. Keep going with the grain. Right round the back.\n\nOn the concealed edge, a split roof. Ruva's rate per face. Under it, in the same small hand, 'Left over. Two palms by three. One finger thick.'\n\nDessa sets a photograph of the recess beside the rule. 'That's exactly the size of your little house.'"
	elseif id=="nDated" then
		add(f.title and "Return to the filed entry." or "Draft the catalogue line.",f.title and "nFiled" or "nChoose")
		return "Dessa draws a stylus through the last stroke. It drops into the lever scar. The letters were there when someone prised the facing off.\n\n"..finding.."\n\n"..limit
	end
	if f.title then
		local copy=id:match("^nCopy([SPT]*)$")
		if copy and valid(copy) then return bench(copy,add,true) end
	elseif id=="nChoose" or id=="nNever" or id=="nEarliest" then
		add("This is the first time anyone used the title.","nEarliest")
		add(entries.later,"nLater")
		add(entries.tradition,"nTradition")
		add("Pall never bore the title.","nNever")
		add("Check the physical order.","nDated")
		local answer=id=="nNever" and "Ilin / A mason came late to work. Does that mean no one used those words while Pall lived? We have no witness to that." or
			id=="nEarliest" and "Ilin / First on this patch, perhaps. How many stones are missing? How many people could say it before anybody cut it here?" or
			"Ilin / The printer wants one line under the illustration. What can we stand behind?"
		return answer.."\n\n"..finding
	elseif id=="nLater" or id=="nTradition" then
		local which=id=="nLater" and "later" or "tradition"
		local note=which=="later" and "This dates the lettering relative to the loss of the display. It leaves the age of the claim open." or
			"An older usage remains possible. This inscription supplies no independent evidence of one."
		add("Send this line to print. Receive 10,000 credits.","nFiled","title",which)
		add("Try another reading.","nChoose")
		return "Proof  /  "..entries[which].."\n\n"..note.."\n\n"..limit.."\n\nIlin holds the line for your approval."
	end
end

function N.page(id,f,add,photos)
	if not f.bothStudies then return end
	if id=="first" then
		if f.title then add("Read my catalogue entry.","nFiled")
		elseif f.layers then add("Resume the catalogue proof.","nChoose")
		elseif f.join then add("Resume the reconstruction.","nBench")
		elseif f.facing then add("Find a home for the broken facing.","nMatch") end
		photos("I")
		add("Check the two ends of the crossing.","nCrossing")
		local intro=f.title and N.status(f) or "Ilin / The Ministry calls this the earliest surviving dedication to the first Dark Lord of the Sith. The printer is waiting. Will you check one word for me?"
		return N.title.."   /   10,000 credits\n\n"..intro.."\n\n"..slips.."\n\n"..(f.title and entries[f.title] or N.status(f))
	elseif id=="nCrossing" then
		add("Return to Ilin.","first")
		return "Walk across the span in the direction a visitor would have come.\n\n"..slips.."\n\nD  /  Your older band starts at the palm, under the recipient's name.\nF  /  Pat kept the filled socket with his casting. Parts of this line are lost. Ilin pencilled the repeated gift into the gaps."
	end
	if not f.facing then return end
	if not f.join then return trial(id,add) end
	if id=="nJoined" then
		add("Set out a blank copy with Dessa.","nBench")
		return "The rebate closes. A round rivet hole appears where two half circles met. The grain runs straight through the join.\n\n"..slips.."\n\nDessa / Look inside the hole. A peg scraped it before the patch went in. Now run your finger over the word 'first'."
	end
	if f.layers then return catalogue(id,f,add) end
	if id=="nBench" then return bench(f.masonry,add,false) end
	if id=="nAssist" then return assist(f.masonry,add) end
	if f.masonry~="SPT" then return end
	if id=="nScar" or id=="nBefore" then
		add("The lettering was cut into an old lever scar.","nBefore")
		add("A lever broke the finished letter.","nDated","layers","scar")
		add("Ask Dessa to run a stylus along the stroke.","nStylus")
		add("Check the cast again.","nBench")
		return id=="nBefore" and "Dessa / A later chisel would leave its stroke in the bottom of the gouge. Feel down there. The bottom is smooth." or
			"I  /  A V-shaped gouge interrupts the last stroke of 'first'. The stroke begins again on the other lip. No lettering reaches the bottom.\n\nWhich tool came last?"
	elseif id=="nStylus" then
		add("Record the lever mark last.","nDated","layers","scar")
		return "Dessa / My point follows the letter, drops into the gouge, then finds the same letter on the far side. Someone took a bite out of the finished word."
	end
end

function N.apply(id,f,action,value,save)
	if not f.facing or f.title then return false end
	if action=="join" and not f.join and value=="rack" and (id=="nRack" or id=="nTurn" or id=="nPalm") then
		save("join",value)
	elseif action=="masonry" and f.join and not f.layers and (id=="nBench" or id=="nAssist") then
		local s=f.masonry
		if not value or not valid(value) then return false end
		local append=#value==#s+1 and value:sub(1,-2)==s
		if not append and value~="" and value~=s:sub(1,-2) then return false end
		save("masonry",value)
	elseif action=="layers" and f.masonry=="SPT" and not f.layers and value=="scar" and
		(id=="nScar" or id=="nBefore" or id=="nStylus") then
		save("layers",value)
	elseif action=="title" and f.layers and
		((id=="nLater" and value=="later") or (id=="nTradition" and value=="tradition")) then
		save("title",value)
	else return false end
	return true
end
return N
