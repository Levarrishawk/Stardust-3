-- The only working equipment is Orla's modern practice board.
local M={}
local readings={
	alone="I saw Bane stand alone when the Many fell.",
	last="I saw Bane stand the last when the Many fell.",
	after="I saw Bane stand alone after the fall."
}
local forks={carry="The fork is there, down to the tiny stop.",smooth="The stroke before the last word runs clean.",query="A doubtful stroke is bracketed in pencil."}
local edges={[""]="a",a="b",ab="c",abc="d",abcd="e",abcde=false}
local photos={
	{"d","Split corner in sleeve. Pinned writing on fresh rest."},
	{"a","Split corner under clamp. Fresh rest empty."},
	{"e","Pinhole under clamp. Fresh rest empty."},
	{"b","Split corner under clamp. Blank under pin."},
	{"c","Split corner under clamp. Writing under pin."}
}
local hints={
	a="Stores issued the sheet with a split corner. The visitor has yet to put anything on the fresh rest.",
	b="The next change is a hole. There is still no ink on the new sheet.",
	c="Where is the original when the fork and stop first appear on the new sheet?",
	d="The split corner is in a sleeve before the pin comes out.",
	e="A single pinhole tells you which sheet the next visitor will see."
}
local labels={
	pass="Pass it on / Orla Dask's exchange board. A modern trial by one copyist. Other explanations remain possible.",
	edit="Show the correction / Sula Brell: 'I kept the word witnesses. I meant copies. The label invited a different reading. I retract it.'"
}
local sealed={
	pass="Seal the editorial order, signatures and interviews. Orla can demonstrate publicly. Quoting the order later needs clearance.",
	edit="Publish Brell's order with the clerk's number masked. Seal Orla's signed test and five views for review. She can testify privately."
}
local function signature(f,choice)
	return table.concat({f.caption,f.reading,f.fork,choice},"/")
end
function M.read(f,v)
	f.reading=readings[v.reading] and v.reading
	f.instruction=f.variants and f.reading and v.instruction=="exchange"
	f.bothStudies=f.caption and f.instruction
	f.caster=f.bothStudies and v.caster=="archive"
	f.shelf=f.caster and v.shelf=="middle"
	f.dispatch=f.shelf and v.dispatch=="47"
	f.orla=f.dispatch and v.orla=="1"
	f.brell=f.dispatch and v.brell=="1"
	f.inventory=f.orla and f.brell and v.inventory=="returned"
	f.rests=f.inventory and v.rests=="pin"
	f.order=f.rests and edges[v.order]~=nil and v.order or ""
	f.exposures=f.order=="abcde"
	f.fork=f.exposures and forks[v.fork] and v.fork
	f.exchange=f.fork and v.exchange==f.fork
	f.count=f.exchange and v.count==f.fork
	f.pause=f.count and (v.pause=="quiet" or v.pause=="stayed") and v.pause
	f.note=f.pause=="stayed" and v.note=="private"
	f.proof=f.pause and labels[v.proof] and v.signed==signature(f,v.proof) and v.proof
end

local function label(f,choice)
	local caption=f.caption=="reader" and "A later reader speaks." or "The hall acquired a witness between repairs 31 and 46."
	return "Six later cuts preserve versions of one saying about Darth Bane. The number of eyewitnesses is unknown.\n"..caption.."\n\n"..labels[choice]
end
local function practice(add,review)
	for _,x in ipairs({{"carry","Copy the fork and stop."},{"smooth","Smooth out the hesitation."},{"query","Mark the reading doubtful."}}) do
		if review then add(x[2],"try_"..x[1])
		else add(x[2],"copy",{fork=x[1],exchange="",count="",pause="",note="",signed="",proof=""}) end
	end
end
function M.page(id,f,add)
	if not f.inventory then return end
	if f.proof then
		if id=="exhibit" then
			add(f.proof=="pass" and "Sit in the next visitor's place." or "Borrow Orla's board in private.","replay")
			add("Ask Reltha how big a case she ordered.","caseSize")
			if f.note then add("Open my private recollection.","memory") end
			return label(f,f.proof).."\n\n"..sealed[f.proof]
		elseif id=="caseSize" then
			add("Visit the finished exhibition.","exhibit")
			return "How big a case did you order?\n\nReltha / Room for six. I left a space in front for the reader."
		elseif id=="replay" then
			practice(add,true)
			return "Private practice. Your signed proof stays on file.\n\n"..readings[f.reading]
		elseif id:sub(1,4)=="try_" and forks[id:sub(5)] then
			add("Try again.","replay")
			return "Another visitor sits down. Your sheet is the only one here.\n\n"..readings[f.reading].."\n"..forks[id:sub(5)]
		elseif id=="memory" and f.note then return "Personal, never filed. 'You have my words. What do you need me for?'" end
		return
	end
	if id=="witness" then
		if not f.rests then
			add("Put the split corner under the broad clamp. Pin the blank.","witness",{rests="pin"})
			add("Start with the pinhole on the received rest.","backward")
			return "The Only Witness / H, vigil chamber\n\nOne visitor. One sheet here on arrival and one on departure. The old sheet has a split corner. The fresh sheet bears a single hole. The photograph may be reversed. Seat the two rests by the marks they left."
		elseif not f.exposures then
			local nextId=edges[f.order]
			for _,photo in ipairs(photos) do
				if not f.order:find(photo[1],1,true) then
					if photo[1]==nextId then add(photo[2],"witness",{order=f.order..photo[1]})
					else add(photo[2],"wrongFrame") end
				end
			end
			add("Pecks, describe the next change.","wrongFrame")
			return "Five circles, five interrupted exposures. Place the next view beside the last. "..#f.order.." of 5 seated.\n\n"..({
				[""]="Before the test only the stores sheet is present.",
				a="The old sheet is clamped. The other rest is bare.",
				ab="A blank has been pinned beside the original.",
				abc="A fork and stop have just appeared on the new sheet. Both sheets are present.",
				abcd="Only the new sheet remains. It is still pinned."
			})[f.order]
		elseif not f.exchange then
			if f.fork then add("Return to my copy.","copy") end
			practice(add,false)
			return "Orla / I took the old one and slid mine under the clamp. Pecks counted one visitor. Now try it. What will you do with the little fork before the last word?\n\n"..readings[f.reading]
		elseif not f.count then
			add("Six. The six pilgrims.","six")
			add("One. The first writer.","one")
			add("None. It was a ritual.","none")
			add("We cannot tell.","witness",{count=f.fork})
			add("Try the exchange again.","revise")
			return "Sit down as the next pilgrim. Only your copy remains.\n\n"..readings[f.reading].."\n"..forks[f.fork].."\n\nHow many people saw the fall of the Many?"
		elseif not f.pause then
			add("Close the inspection. Work from the physical record.","proofs",{pause="quiet"})
			add("Stay at the bench for a moment.","voice")
			return "Reltha / An entire gallery could agree without anyone there seeing the event. That's enough for my correction. I'll leave you to put the sheet away."
		else add("Compare the two proofs.","proofs") return "Reltha has your physical finding. Only the public label is outstanding." end
	elseif id=="backward" then
		add("Turn the photograph.","witness")
		return "Pecks / You have started with the last sheet. The hole is fresh."
	elseif id=="wrongFrame" and f.rests and not f.exposures then
		add("Keep the good views and try again.","witness")
		return "Pecks / "..hints[edges[f.order]]
	elseif id=="copy" and f.fork and not f.exchange then
		add("Take the old sheet. Leave mine under the clamp.","witness",{exchange=f.fork})
		add("Try a different stroke.","witness")
		return "The split corner is still in the clamp. Your copy lies beside it.\n\n"..readings[f.reading].."\n"..forks[f.fork]
	elseif id=="revise" and f.exchange then
		practice(add,false)
		return "A fresh trial replaces your count and unsigned proof. Your five exposures stay in order."
	elseif id=="six" or id=="one" or id=="none" then
		add("Reconsider the count.","witness")
		return ({six="Six surviving cuts. You have just made a seventh.",one="We know one person took part in a modern trial. We know nothing about the first writer.",none="Can you rule out a witness who really was there?"})[id]
	elseif id=="voice" and f.count and not f.pause then
		add("Your name.","rustle")
		add("Lay the page down.","afterVoice")
		add("Leave without a word.","proofs",{pause="stayed"})
		return "The pool of light goes out. For a moment you can feel the weight of a sheet between your fingers.\n\n'You have my words.'\n\nA pause, long enough for you to turn the sheet over.\n\n'What do you need me for?'"
	elseif (id=="rustle" or id=="afterVoice") and f.count and not f.pause then
		add("Keep a note in my private case.","proofs",{pause="stayed",note="private"})
		add("Leave it here.","proofs",{pause="stayed"})
		return (id=="rustle" and "Only the sound of a sheet drawn out from under another." or "The page settles.").."\n\nPecks has five exposures and no sound. No personal recollection will enter the Ministry record."
	elseif id=="proofs" and f.pause then
		add("Pass it on - show Orla's experiment.","pass")
		add("Show the correction - publish Brell's order.","edit")
		add("Withdraw the draft and retry the exchange.","revise")
		return "Reltha / The work dates, the restored line and custody record will survive either way. What should someone on the other side of the glass see?"
	elseif labels[id] and f.pause then
		add("Sign this label and close the expedition.","caseSize",{proof=id,signed=signature(f,id)})
		add("Hold my signature. Compare both proofs.","proofs")
		return label(f,id).."\n\n"..sealed[id].."\n\nFinal on signature. 12,500 credits plus 25,000 bonus. CT-212 holds The Seventh Copy and Keeper of the Second Door."
	end
end
return M
