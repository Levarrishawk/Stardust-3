-- No Objection Recorded. Both the rehearsal and Leth's signed roll call
-- use the same instructions. Holding a motion back changes no preference.
local Debate = {}
local labels = {ten = "Ten", circuit = "Circuit", reader = "Reader"}
local delegates = {
	{name = "Bessa", "ten", "circuit", "reader"},
	{name = "Jann", "circuit", "reader", "ten"},
	{name = "Meda", "reader", "ten", "circuit"}
}

local motions = {
	circuit = {
		first = {"ten", "reader"},
		offer = "Viro strikes the extra speaker index. The port still checks every caller.",
		loser = "Meda: Would you sign a speech with your flight number?",
		morning = "At nine the Nayli boarding room lights up. Bessa speaks live. Jann can answer from the docks.",
		public = "Meda holds up the indexed question. 'Your name's on the order. Would you like a permanent number next to it, too?'",
		deal = "Viro shows Meda the empty space beside the question. No flight number. 'How will we trace the next lost call?'",
		jokes = {public = "We've lost the caller. Never mind, we've kept her number.",
			deal = "The port regrets it can no longer find the gentleman who asked if he could be forgotten."}
	},
	ten = {
		first = {"reader", "circuit"},
		offer = "Bessa's cooperative pays a relief worker each hearing. One dock delegate can attend on wages.",
		loser = "Jann: You can hear the hiring whistle from the gallery. It's too late by then.",
		morning = "At ten Bessa takes the floor in her flying coat. A whistle sounds outside.",
		public = "Jann's seat is empty. Your name is on the published order. He sends a blank pay slip and asks if you'll sign that too.",
		deal = "A relief worker covers Jann's berth. 'I have an hour. You've used seven minutes telling me how pleased you are to see me.'",
		jokes = {public = "Keep the ten o'clock whistle. How else will we know when half the gallery has to leave?",
			deal = "The harbor delegate has the floor for another forty minutes. He's offered to sell us twelve."}
	},
	reader = {
		first = {"circuit", "ten"},
		offer = "Meda guarantees the losing side one unedited written follow-up per hearing. The reader still controls the floor.",
		loser = "Bessa: When she gets an answer, I hope she turns the card over.",
		morning = "At nine Meda opens the ward packet. She recognizes her daughter's handwriting and puts on her spectacles.",
		public = "Meda moves to the next card. Bessa circles your name on the published order. 'Which of us gave you leave to choose my mother's words for me?'",
		deal = "Meda has to turn the card over and read the back. 'Mother, did you ask them what they were moving to make room?'",
		jokes = {public = "The chair will now read the objections to the chair. The chair has taken the liberty of shortening them.",
			deal = "The chair has agreed to read both sides of every card. The price of very thin pens has tripled."}
	}
}

local function ballot(a, b)
	local ballots = {[a] = {}, [b] = {}}
	for _, voter in ipairs(delegates) do
		for _, choice in ipairs(voter) do
			if ballots[choice] then
				table.insert(ballots[choice], voter.name)
				break
			end
		end
	end
	local win, lose = a, b
	if #ballots[b] > #ballots[a] then win, lose = b, a end
	return win, labels[win] .. " 2 (" .. table.concat(ballots[win], ", ") .. "), " .. labels[lose] .. " 1 (" .. ballots[lose][1] .. ")."
end

function Debate.vote(last)
	local motion = motions[last]
	if not motion then return end
	local first, a = ballot(motion.first[1], motion.first[2])
	local rule, b = ballot(first, last)
	return rule, "First: " .. a .. " Final: " .. b
end

local function instructions(voter)
	return voter.name .. ": " .. labels[voter[1]] .. ", " .. labels[voter[2]] .. ", " .. labels[voter[3]] .. "."
end

function Debate.rehearse(seen)
	local lines = {}
	for i, voter in ipairs(delegates) do lines[i] = instructions(voter) end
	return "Nim: Two cards face a vote. The winner faces the last card. Each delegate picks the higher remaining choice. "
		.. table.concat(lines, " ") .. " " .. seen
end

function Debate.reason(role)
	local lines = {
		bessa = "If I lose ten, I can still ask a follow-up over the circuit. Give my card to Mother and she decides when I've had an answer.",
		jann = "If I lose the live line, I can send a card. At ten you'd have an empty chair.",
		meda = "I'd rather read for the ward. Failing that, I'll wait an hour to hear my daughter in person. The port can mind its own business."
	}
	for _, voter in ipairs(delegates) do
		if role == voter.name:lower() then return "Nim reads " .. instructions(voter) .. " " .. lines[role] end
	end
end

function Debate.offer(last)
	local rule, tally = Debate.vote(last)
	if not rule then return end
	return tally .. " " .. motions[rule].loser .. " / Leth: The price for keeping the other forecasts off the floor? " .. motions[rule].offer
end

function Debate.confirm(last, terms)
	local rule, tally = Debate.vote(last)
	if not rule then return end
	local text
	if terms == "public" then
		local forecasts = {}
		for _, id in ipairs({"circuit", "ten", "reader"}) do
			local pair = motions[id].first
			local first = ballot(pair[1], pair[2])
			local result = Debate.vote(id)
			table.insert(forecasts, labels[first] .. " loses to " .. labels[result])
		end
		text = "Publish: " .. table.concat(forecasts, ", ") .. ". Future agendas must name their author and show alternatives. The offer lapses."
	elseif terms == "deal" then
		text = "I countersign before you submit. " .. motions[rule].offer .. " The other forecasts stay private."
	end
	if text then return labels[last] .. " last. " .. tally .. " " .. text .. " Your name and both votes go on record." end
end

function Debate.result(last, terms)
	local rule, tally = Debate.vote(last)
	if rule and (terms == "deal" or terms == "public") then
		return rule, "Signed. " .. (terms == "deal" and "Rider countersigned." or "All forecasts read aloud.")
			.. " " .. tally .. " " .. labels[rule] .. " carries for three hearings. " .. motions[rule].loser
	end
end

function Debate.morning(rule, terms)
	local m = motions[rule]
	if m and m.jokes[terms] then
		return m.morning .. " 'Who asked the port to give our early landing to freight?' " .. m[terms]
	end
end

function Debate.joke(rule, terms)
	local m = motions[rule]
	if m and m.jokes[terms] then return "You stay out of it. Here, Nim's new closing line. '" .. m.jokes[terms] .. "'" end
end

function Debate.after(role, rule, terms)
	local m = motions[rule]
	if not m or not m.jokes[terms] then return end
	if role == "nim" then return "My new closing line. '" .. m.jokes[terms] .. "'" end
	if role == "meda" then return "Bessa came to supper. We let the stew decide when it was ready." end
	if role == "viro" then
		return terms == "public" and "They want my name on every draft now. Even the ones I send back."
			or "My next committee has asked for a running order. I'm thinking of offering to go first."
	end
	if role == "jann" and rule == "ten" then
		return terms == "deal" and "They've put 'speaking' on my time sheet. Never been paid for that before."
			or "Did you get my pay slip? I've got another hearing next week."
	end
	if role == "bessa" and rule == "reader" then
		return terms == "deal" and "I'm learning how much you can fit on the back of a card."
			or "Next time I'm standing for reader. Mother has offered to help."
	end
	return Debate.morning(rule, terms)
end

return Debate
