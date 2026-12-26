-- The hearing settles fictional accounts only. Everything comes from one
-- signed flight order and three receipts, never a player's credit balance.
local Board = require("screenplays.quests.chandrila_berth_board")
local Ledger = {}
Ledger.claims = {
	["1"] = {
		speaker = "Harbor foreman", loss = 48, nextLoss = 56,
		ask = "Four men signed for six credits each. Who do I thank for the six, and who do I ask for the other six?",
		fact = "Four riggers missed the first unload. All four signed back on at ten.",
		proof = "Four dawn premiums at 12 credits each.", wrong = "The full wages on the ten o'clock sheet.",
		hint = "They earned the ten o'clock wages. Only the early premium went missing.",
		later = "The next unload carries a higher premium.", interruption = "those were our names on the dawn sheet.",
		rate = "Six credits short would matter. So would six days without a wage.",
		review = "I'll keep the time sheets. Who's going to cover me while I take them in?"
	},
	["2"] = {
		speaker = "Guild candidate", loss = 36, nextLoss = 48,
		ask = "The hotel wants the name of the person who paid half. If I say 'the city' they'll put me down for the municipal rate. It's higher.",
		fact = "The exam board carried over all four fees. Each candidate has put down 9 credits for another stay in Hanna.",
		proof = "Four nonrefundable room deposits.", wrong = "The four examination fees.",
		hint = "The guild has already credited those fees to the next sitting.",
		later = "The hotel raises its deposit to 12 per room.", interruption = "that was my room deposit.",
		rate = "I can book today. I'll have to borrow the difference.",
		review = "They'll pay for the room once I show them I've paid for the room."
	},
	["3"] = {
		speaker = "Quartet leader", loss = 60, nextLoss = 52,
		ask = "We sent a thank-you to the Capitol. It came back with a request for an audition.",
		fact = "The Venns sang the processional. The quartet returned its 60-credit deposit and played the supper for a separate fee.",
		proof = "The ceremony fee the quartet refunded.", wrong = "Both halves of the booking.",
		hint = "The supper engagement was performed and paid. Ask to see the refund.",
		later = "A shorter ceremony pays a smaller fee.", interruption = "the bride's father sang my part.",
		rate = "That would cover us, with something left for a rehearsal.",
		review = "We'll bring both contracts. Make sure they ask us to play while we wait."
	},
	["4"] = {
		speaker = "Small grower", loss = 80, nextLoss = 64,
		ask = "They bought us half a morning. I can send a crate of whites if you'll get me an address.",
		fact = "The auction guaranteed 160 credits. A hotel paid 80 for the same flowers after the auction closed.",
		proof = "The difference between the two prices.", wrong = "The full auction guarantee.",
		hint = "The hotel paid for the flowers. Keep the hotel receipt on this side of the ledger.",
		later = "The hotel offers 96 against the same minimum.", interruption = "we cut those at four this morning.",
		rate = "I can settle with the cutters on the day. Put my name to that.",
		review = "Flowers have a habit of spoiling before a clerk gets round to inspecting them."
	},
	["5"] = {
		speaker = "Buttonhole apprentice", loss = 24, nextLoss = 40,
		ask = "Where do I send the flowers? For whoever paid us. 'With the compliments of Hanna City.' That's an awful lot of buttonholes.",
		fact = "The apprentices lost a 24-credit commission. The guild folded paper flowers from sheets it already had.",
		proof = "The canceled commission.", wrong = "A new order of paper for the guild.",
		hint = "The guild has a cupboard full of paper. The apprentices have their first unpaid invoice.",
		later = "The next class orders more flowers.", interruption = "we finished those the night before.",
		rate = "So my first price is my price all season? I wish I'd known.",
		review = "I'll make out two copies this time. You can have the one without the ribbon."
	},
	["6"] = {
		speaker = "Wedding florist", loss = 32, nextLoss = 24,
		ask = "I have sixteen credits and a very nice note. Both say 'Hanna City.' Who do I make the receipt out to?",
		fact = "The garlands went on the supper tables. The family paid for the flowers. Two extra hands earned 16 each for a second fitting.",
		proof = "The two extra fitting shifts.", wrong = "All the flowers for the arch.",
		hint = "The flowers were used at supper. Who stayed to make them fit?",
		later = "The next refit takes fewer hours.", interruption = "those were two entirely different fittings.",
		rate = "I could keep somebody on call at that rate.",
		review = "Then I'll have the hands sign their time before they go home."
	}
}
Ledger.findings = {
	["00"] = "A Public Expense", ["11"] = "The Cost of Dawn", ["22"] = "Good for the Fare",
	["01"] = "The Use of the Berth", ["02"] = "The Printed Hour", ["12"] = "Between the Lines"
}
Ledger.parties = {"Hanna City", "Bessa's cooperative", "Oran's growers"}
Ledger.voices = {
	"Meda: That comes straight off the shelter at arrivals. Shall I tell the people in the rain they've done something generous?",
	"Bessa: That was for extra winter trips. I'll put the figures on the board. I'd like you beside me when I do.",
	"Oran: That buys cold storage. The next time flowers have to wait an hour, ask where I'll keep them."
}
local histories = {ten_public = true, ten_deal = true, circuit_public = true,
	circuit_deal = true, reader_public = true, reader_deal = true}

-- Keep both names even when they are the same party. Preserve the amounts
-- with the three IDs so later edits cannot reprice an existing file.
function Ledger.open(history, code, notice, first, amounts)
	local order = Board.manifest(code)
	if not histories[history] or not order or not order.delayed[notice] or not order.delayed[first] then return end
	local d = {order = order, history = history, code = code, notice = notice, first = first,
		ids = {}, losses = {}, total = 0, priority = order.captain == "bessa" and 2 or 3}
	for i = 1, 6 do
		local id = tostring(i)
		if order.delayed[id] then
			local amount = Ledger.claims[id].loss
			if amounts then amount = amounts[id] end
			if not amount or amount <= 0 or amount % 2 ~= 0 then return end
			d.losses[id], d.total = amount, d.total + amount
			table.insert(d.ids, id)
			if order.pair:find(id, 1, true) then d.moved = id end
		end
	end
	d.half = math.floor(d.total / 2)
	return d
end

function Ledger.pack(d)
	local parts = {d.history, d.code, d.notice, d.first}
	for _, id in ipairs(d.ids) do table.insert(parts, id .. ":" .. d.losses[id]) end
	return table.concat(parts, "|")
end

function Ledger.unpack(record)
	local history, code, notice, first, entries = record:match("^([a-z_]+)|([a-z]+:%d%d)|(%d)|(%d)|(.+)$")
	if not history then return end
	local amounts = {}
	for id, value in entries:gmatch("([1-6]):(%d+)") do amounts[id] = tonumber(value) end
	local d = Ledger.open(history, code, notice, first, amounts)
	if d and Ledger.pack(d) == record then return d end
end

function Ledger.seller(id)
	return tonumber(id) <= 3 and 2 or 3
end

function Ledger.pair(a, b)
	if a and b and a:match("^[012]$") and b:match("^[012]$") then
		return a <= b and a .. b or b .. a
	end
end

function Ledger.assess(d, seals)
	local title = Ledger.findings[seals]
	if not title then return end
	local bill = {title = title, due = {0, 0, 0}, rows = {}, largest = 0}
	for _, id in ipairs(d.ids) do
		local accounts = {["0"] = 1, ["1"] = d.priority, ["2"] = Ledger.seller(id)}
		local half, row = math.floor(d.losses[id] / 2), {0, 0, 0}
		for mark in seals:gmatch(".") do
			local i = accounts[mark]
			row[i] = row[i] + half
			bill.due[i] = bill.due[i] + half
			bill.largest = math.max(bill.largest, bill.due[i])
		end
		bill.rows[id] = row
	end
	return bill
end

function Ledger.charges(bill)
	return bill.title .. ". Hanna " .. bill.due[1] .. ", Bessa " .. bill.due[2] .. ", Oran " .. bill.due[3] .. " credits."
end

function Ledger.payments(d)
	local out = {"Return " .. d.half .. " to Cala. Balances"}
	for _, id in ipairs(d.ids) do
		table.insert(out, d.order.delayed[id][1] .. " " .. math.floor(d.losses[id] / 2))
	end
	return table.concat(out, ". ") .. ". Total " .. d.total .. " credits."
end

function Ledger.closing(clause)
	if clause == "rate" then return "Set rates for these three losses all season. Prompt payment, no reassessment." end
	if clause == "review" then return "Settle today alone. Future receipts go to individual review. No advances promised." end
end

return Ledger
