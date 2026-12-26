-- A signed order is one short code, e.g. bessa:25 exchanges group 2 for
-- rack 5. Both legs and the four reserved return seats follow from that code.
local Board = {}
local captains = {bessa = "Bessa Rul", oran = "Oran Liss"}
local loads = {
	{"Harbor riggers", "Miss the paid first unload. They can sign on again at ten.",
		"The foreman crosses four names off the premium sheet. 'Put us down as present at 09:20. Now, which office do I send the difference to?'",
		note = "The riggers lose their dawn pay.", call = "Call the harbor foreman."},
	{"Guild candidates", "Wait a month for the next practical. The fees carry over.",
		"'I've booked the next sitting. They say my fee's still good. Do I send the room bill to the guild or the port?'",
		note = "The candidates lose a month.", call = "Call a guild candidate."},
	{"Wedding quartet", "The family sings the processional. The quartet plays at supper.",
		"The leader folds the opening score. 'The family had to do our job. Who returns their deposit?'",
		note = "The quartet misses the ceremony.", call = "Call the quartet's leader."},
	{"Smallholders' whites", "Miss the nine o'clock auction. A hotel offers half price.",
		"The smallest grower circles the hotel price. 'That covers the stems. Who pays the hands that cut them?'",
		note = "The smallholders get half price.", call = "Call the smallest grower."},
	{"Guild buttonholes", "Paper flowers take their place. The apprentices lose their first commission.",
		"An apprentice holds up a box. 'See the port stamp? We made them in time. Will you put that in the book too?'",
		note = "The apprentices lose a commission.", call = "Call a buttonhole apprentice."},
	{"Wedding garlands", "The couple walk under a bare arch. The flowers go on the supper tables.",
		"The florist measures a table. 'I can make them fit. Will the port pay for the second fitting?'",
		note = "The florist has to refit the garlands.", call = "Call the wedding florist."}
}
local wedding = {
	[0] = "The Venns sing under a bare arch. They're saving the quartet and the flowers for supper.",
	[1] = "The quartet plays under a bare arch. The couple ask them to play again at supper when the flowers arrive.",
	[2] = "The Venns sing under the garlands. The bride's father takes the high part. Twice.",
	[3] = "Both bookings made it. The bride's father had the whole thing by heart in case the quartet was late."
}
local settlements = {
	run = {"The Published Run", "A pilot who keeps the daily service holds first call. Oran still owes the debt. / Oran: I should have bought a timetable."},
	rack = {"One Rack Aboard", "Daily service holds first call. The growers choose one rack for the early ship. / Bessa: I'll tell four regulars where their seats went."},
	paid = {"The Paid-Up Claim", "The certificate carries the whole dawn landing. A buyer inherits the same duty. / Viro: Have you had it valued?"},
	seats = {"Four Seats Forward", "The certificate carries priority. The pilots choose four passengers to go early, even after a sale. / Oran: Who tells the smallholders which rack stays behind?"}
}

function Board.manifest(code)
	local captain, pair = code:match("^(%a+):(%d%d)$")
	if not captains[captain] or (pair ~= "00" and not pair:match("^[123][456]$")) then return end
	local pilot, mixed = captain == "bessa", pair ~= "00"
	local key = pilot and (mixed and "rack" or "run") or (mixed and "seats" or "paid")
	local other = pilot and "oran" or "bessa"
	local m = {captain = captain, first = captains[captain], second = captains[other], pair = pair,
		early = {}, late = {}, delayed = {}, key = key, title = settlements[key][1], ruling = settlements[key][2]}
	local ceremony = 0
	for i, load in ipairs(loads) do
		local aboardPilot = i <= 3
		if pair:find(tostring(i), 1, true) then aboardPilot = not aboardPilot end
		if aboardPilot == pilot then
			table.insert(m.early, load[1])
			if i == 3 then ceremony = ceremony + 1 end
			if i == 6 then ceremony = ceremony + 2 end
		else
			table.insert(m.late, load[1])
			m.delayed[tostring(i)] = load
		end
	end
	m.wedding = wedding[ceremony]
	m.list = "08:20 " .. m.first .. " - " .. table.concat(m.early, ", ") ..
		". 09:20 " .. m.second .. " - " .. table.concat(m.late, ", ") .. "."
	m.returnTrip = "08:40 to Nayli. " .. m.first .. " takes all four night workers. Ordinary fare, already paid."
	m.terms = mixed and "Each captain chooses one load for the other's bay every morning."
		or "Both carriers keep their full loads."
	return m
end

function Board.costs(m)
	local lines = {}
	for i = 1, #loads do
		local load = m.delayed[tostring(i)]
		if load then table.insert(lines, load[1] .. " - " .. load[2]) end
	end
	return table.concat(lines, " ")
end

return Board
