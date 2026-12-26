local Ledger = require("screenplays.quests.chandrila_claims_ledger")
local Journal = require("screenplays.quests.chandrila_claims_journal")
local Debate = require("screenplays.quests.chandrila_floor_ballots")
local Pages = {}
local access = {
	ten_public = "Leth opens Jann's pay envelope. There was a payment stub behind the copy.",
	ten_deal = "Jann passes up his duplicate. 'Fifty minutes left. Keep the envelope.'",
	circuit_public = "Viro holds the stub to the lens. The flight index stays in his office. No passenger names enter the minutes.",
	circuit_deal = "The cashier matches the tear and the till mark. No speaker index needed.",
	reader_public = "Meda pauses over the two inks. 'Before I go on, may I have the original?' She could have passed straight on.",
	reader_deal = "Meda reads the whole line. 'Whose account got smaller?' The port sends up the original."
}
Pages.hints = {
	ten_public = "Jann cannot leave the hiring line at ten. Look for the name on the agenda.",
	ten_deal = "The names are already in the minutes. What did Jann bring?",
	circuit_public = "The index stays. The other travelers needn't be named in a public hearing.",
	circuit_deal = "The city promised to leave that index out. The cashier has the counterfoil.",
	reader_public = "Only Meda can seek the original. Give her a reason to look again.",
	reader_deal = "The losing side won the right to every word. Invoke it while the card is still in her hand."
}

local function charges(d)
	local bill = Ledger.assess(d, d.seals)
	if bill then return Ledger.charges(bill) .. " " .. Ledger.payments(d) end
end

local function prior(p, role)
	return Debate.after(role, readScreenPlayData(p, "ChandrilaFloor", "rule"), readScreenPlayData(p, "ChandrilaFloor", "terms"))
end

-- All additions are made on a private clone. The immutable template owns
-- the fixed links and only the eligible claims and speakers are appended.
function Pages.options(view, id, d)
	if id == "files" or id == "trace" then
		for _, key in ipairs(d.ids) do
			local label = d.order.delayed[key][1]
			if id == "trace" then
				view:addOption("Transferred - " .. label, "claims_moved" .. key)
			elseif not d.checked:find(key, 1, true) then
				view:addOption(label, "claims_take" .. key)
			end
		end
	elseif id == "slip" then
		local c = Ledger.claims[d.current]
		local reverse = tonumber(d.current) % 2 == 1
		view:addOption(reverse and c.wrong or c.proof, reverse and "claims_wrong" or "claims_right")
		view:addOption(reverse and c.proof or c.wrong, reverse and "claims_right" or "claims_wrong")
	elseif id == "objection" then
		local bill = Ledger.assess(d, d.seals)
		for i, amount in ipairs(bill.due) do
			if amount == bill.largest then view:addOption("Hear from " .. Ledger.parties[i] .. ".", "claims_guest" .. i) end
		end
	end
end

local sealNames = {["0"] = "Hanna City", ["1"] = "First call", ["2"] = "Original sellers"}
function Pages.text(p, role, id, d)
	if id == "recover" then return "Something's out of place in the carbon copies. I won't call a different witness just because a name is faint. Shall we check the originals?" end
	if not d then return end
	local who, noted = Ledger.claims[d.first], Ledger.claims[d.notice]
	local m = d.order
	if id == "compare" then
		return "The earlier file disagrees. The surviving copies show " .. m.title .. ". " .. m.list ..
			" Named loss - " .. m.delayed[d.notice][1] .. ". First voice - " .. who.speaker .. ". We'll leave both earlier records intact."
	elseif id == "start" then
		return m.title .. ". Three bookings came in late. All three got half their loss with a note saying 'With the compliments of Hanna City.' Your first witness has a question about that."
	elseif id == "old" then
		return m.title .. ". " .. m.list .. " " .. m.returnTrip
	elseif id == "next" then
		return who.speaker .. ". " .. m.delayed[d.first][3]
	elseif id == "petition" then
		local second = d.first == d.notice and "That's me twice. Where are the other two?"
			or "Leth: You named a different loss before you signed. Shall I call the " .. noted.speaker:lower() .. " next?"
		return who.speaker .. ": " .. who.ask .. " / " .. second
	elseif id == "proof" then
		return access[d.history] .. " A greeting over a seal. There's a second mark, if you can get some light behind it."
	elseif id == "advance" then
		local race = readScreenPlayData(p, "ChandrilaOutsideBoat", "stage")
		local hello = (race == "done_short" or race == "done_long") and "You know my mark from the race. " or "That's my excursion line. "
		return hello .. "Half in advance. Same as every year. They weren't my crew, but they were standing at a pay window and I was on the wrong side of it. I paid " ..
			d.half .. " of " .. d.total .. " credits. How do we settle?"
	elseif id == "files" then
		return "Della: Three late bookings. " .. #d.checked .. " of 3 checked. The port wants the losses from the missed hour. Which slip shall I pull?"
	elseif id == "slip" then
		local c = Ledger.claims[d.current]
		return c.speaker .. ": " .. c.fact .. " What belongs on my claim?"
	elseif id == "total" then
		return "Della: That's the lot. " .. Ledger.payments(d)
	elseif id == "seller" then
		return "Jann: Viro's draft charges " .. m.second .. " for all three. Take the one you named. " .. m.delayed[d.notice][1] ..
			(d.notice <= "3" and " - four places on the passenger timetable." or " - one rack under a freight contract.") ..
			" Who sold that booking?"
	elseif id == "trace" then
		return m.list .. " " .. m.terms .. " Which late booking did the early line sell?"
	elseif id == "seals" or id == "second" then
		local first = id == "second" and "First half - " .. sealNames[d.draft] .. ". Same account again or split the cost?"
			or "Hanna moved the flights. " .. m.first .. " holds priority. The sellers took the bookings. Whose account gets the first seal?"
		return "Each seal assigns half of every loss, " .. d.half .. " credits. " .. first
	elseif id == "amounts" then
		return charges(d)
	elseif id == "objection" then
		local bill, lines = Ledger.assess(d, d.seals), {}
		for _, key in ipairs(d.ids) do
			local row = bill.rows[key]
			table.insert(lines, m.delayed[key][1] .. " " .. table.concat(row, "/"))
		end
		return "Hanna / Bessa / Oran. " .. table.concat(lines, ". ") .. ". Largest bill first. Who objects?"
	elseif id == "clause" then
		return "Viro: 'Received in full for the season.' / Leth: Try that on the next person. " .. who.later .. " Today's loss was " ..
			d.losses[d.first] .. ". Next time it could be " .. who.nextLoss .. " credits. Both wordings pay the same today."
	elseif id == "future" then
		local amount = d.clause == "rate" and d.losses[d.first] or who.nextLoss
		return Ledger.closing(d.clause) .. " The next " .. who.speaker:lower() .. " would get " .. amount ..
			" credits. Only these three kinds of loss qualify for a rate. A receipt acknowledges payment alone."
	elseif id == "confirm" or id == "bill" then
		return charges(d) .. " " .. Ledger.closing(d.clause)
	elseif id == "signed" then
		return "Signed. " .. charges(d) .. " The same responsibility rule stands for future claims. The first witness has the last reply."
	elseif id == "reply" then
		return who.speaker .. ": " .. who[d.clause] .. " / Leth: The temporary rule has run its course. This hearing is closed."
	elseif id == "joke" then
		return "A voice from the seats: 'Before you go on, " .. who.interruption .. "' / Nim closes her script." ..
			(d.first == "5" and " The apprentice pins a buttonhole on Cala's coat." or "")
	elseif id == "help" or id == "sealed" then
		return Journal.objective(d.stage).hint
	elseif id == "done" then
		local bill = Ledger.assess(d, d.seals)
		if role == "leth" then return "All paid. " .. Ledger.charges(bill) .. " I left a space on the next agenda for a question I haven't thought of." end
		if role == "nim" then return "I let them interrupt every night now. I've never had to write the same ending twice." end
		local index = ({meda = 1, bessa = 2, oran = 3})[role]
		if index then
			local reactions = {
				{"The shelter estimate stands. Viro looks disappointed.", "I told the people in the queue why the roof will have to wait."},
				{"The extra winter runs are still on my board.", "I crossed out an extra winter trip. I left the relief roster alone."},
				{"The cold room is ours for the season.", "Less time in the cold room. We'll have to cut later in the morning."}
			}
			local amount = bill.due[index]
			return Ledger.parties[index] .. " paid " .. amount .. " credits. " .. reactions[index][amount == 0 and 1 or 2]
		end
		if role == "jann" then return prior(p, role) end
	end
end

return Pages
