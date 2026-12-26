local Journal = require("managers.quest.journal")
local Berth = {}
Berth.contacts = {
	della = {x = 164, y = -2937, cell = 35791482, slot = "tickets:1", label = "Della Orro - Spaceport ticket room"},
	talla = {x = 164, y = -2937, cell = 35791479, slot = "berth:1", label = "Talla Orro - Spaceport arrivals"},
	kesh = {x = 164, y = -2937, cell = 35791479, slot = "berth:2", label = "Kesh Varo - Spaceport arrivals"},
	oran = {x = 164, y = -2937, cell = 35791481, slot = "berth:3", label = "Oran Liss - Spaceport bar"}
}
local floor = require("screenplays.quests.chandrila_floor_journal").contacts
local chapters = {
	{key = "quest/chandrila_berth_service", title = "Still in Service", tasks = {
		{"papers", "jann", "Compare the claims", "Check two papers for Morning Service 6 with Jann Tovel on the spaceport approach."},
		{"ticket", "della", "Locate the Good Morning", "Ask Della Orro in the spaceport ticket room where the retired ship went."},
		{"seat", "talla", "Inspect the seats", "Find Talla Orro seated in arrivals at the spaceport. Check the number on the seat backs."}
	}},
	{key = "quest/chandrila_berth_aisle", title = "Window or Aisle?", tasks = {
		{"bill", "oran", "Check the bill of sale", "Meet Oran Liss at the spaceport bar. Find what the growers bought. Check the claims in either order."},
		{"log", "jann", "Call the pilot", "Reach Bessa Rul through Jann Tovel on the spaceport approach. Ask who kept the winter timetable."},
		{"fold", "talla", "Read the whole ticket", "Bring both claims to Talla Orro in spaceport arrivals. Fold the ticket along the perforation."}
	}},
	{key = "quest/chandrila_berth_paid", title = "Four Already Paid", tasks = {
		{"hearing", "leth", "Open the second hearing", "Ask Leth Aro in the Capitol lobby for the missing evidence under the rule you helped pass."},
		{"stubs", "kesh", "Match the torn corners", "Take yesterday's counterfoil to Kesh Varo, the night porter seated in spaceport arrivals."},
		{"fares", "kesh", "Honor the four fares", "Choose a return with Kesh. Check departure, fare and the deductions already taken."}
	}},
	{key = "quest/chandrila_berth_price", title = "The Price of Going First", tasks = {
		{"board", "jann", "Try both captains", "Use Jann's berth board outside the spaceport. Try each captain first and exchange a passenger group for a rack."},
		{"cost", "jann", "Read the late list", "Ask Jann about the delay, acknowledge one loss and take a proposed manifest to the Capitol. You can undo an exchange."}
	}},
	{key = "quest/chandrila_berth_claim", title = "First Claim", tasks = {
		{"case", "leth", "Settle the season", "With Leth Aro in the Capitol lobby, match priority to the manifest and review the order. Return to Jann for any revisions."},
		{"end_run", "leth", "The Published Run", "Continuous service gives Bessa all three bays at dawn."},
		{"end_rack", "leth", "One Rack Aboard", "Bessa keeps the dawn landing. The growers choose one rack for the early flight."},
		{"end_paid", "leth", "The Paid-Up Claim", "The growers hold the first landing under the certificate and bring in all three racks."},
		{"end_seats", "leth", "Four Seats Forward", "The certificate carries priority. The pilots choose four passengers to come in early."}
	}},
	{key = "quest/chandrila_berth_door", title = "The Other Door", tasks = {
		{"petition", "della", "Give somebody the floor", "Review the morning with Della Orro in the spaceport ticket room. Choose one late party to open the third hearing."},
		{"slip", "talla", "Check the departure slip", "Find Talla Orro in spaceport arrivals. Check the name on the 08:40 departure against the signed order."},
		{"galley", "talla", "Collect Seat Five", "Make room in your inventory and ask Talla in arrivals for the chair from the galley."},
		{"voice_1", "della", "First petition - harbor riggers", "The riggers will ask who owes them the missed dawn premium."},
		{"voice_2", "della", "First petition - guild candidates", "The candidates will ask who pays for another stay in Hanna."},
		{"voice_3", "della", "First petition - wedding quartet", "The quartet will ask who returns the family's deposit."},
		{"voice_4", "della", "First petition - smallholders", "The smallholders will ask who pays the hands that cut the whites."},
		{"voice_5", "della", "First petition - apprentices", "The apprentices will ask the guild to recognize the buttonholes were made on time."},
		{"voice_6", "della", "First petition - florist", "The florist will ask who pays for a second fitting of the garlands."}
	}}
}

local route, tasks = chapters[6].key, {}
for i, chapter in ipairs(chapters) do
	for j, row in ipairs(chapter.tasks) do
		tasks[row[1]] = {chapter = i, index = j - 1, site = row[2], hint = row[4]}
	end
end

local alias = {purser = "ticket", chair = "galley", vote = "seat", proof = "hearing", order = "case", confirm = "case", record = "petition", done = "galley"}
local planning = {board = true, people = true, racks = true, cost = true, loss = true}
function Berth.objective(p, stage, get)
	if stage == "carriers" then
		if get(p, "bill") == "" then return tasks.bill end
		if get(p, "log") == "" then return tasks.log end
	elseif planning[stage] then
		-- Revisions keep First Claim open. Move the marker without reopening a completed chapter.
		if get(p, "filed") == "1" then
			return {chapter = 5, index = 0, site = "jann", hint = "Revise the order with Jann outside the spaceport. Refile the late list."}
		end
		return get(p, "traded") == "1" and get(p, "both") == "1" and tasks.cost or tasks.board
	end
	return tasks[alias[stage] or stage]
end

function Berth.mark(p, task)
	local c = Berth.contacts[task.site] or floor[task.site]
	Journal.waypoint(p, route, "chandrila", c.x, 0, c.y, c.label, task.hint)
end

function Berth.sync(p, stage, get, notify, previousSite)
	local task = Berth.objective(p, stage, get)
	if not task then return end
	for i = 1, task.chapter do
		local chapter = chapters[i]
		local key = chapter.key
		if not Journal.done(p, key) then
			Journal.begin(p, key, notify)
			local finish = i < task.chapter or stage == "done"
			for j, row in ipairs(chapter.tasks) do
				local id, n = row[1], j - 1
				local closed, active = finish or n < task.index, n == task.index
				if id:match("^end_") then
					closed, active = finish and id == "end_" .. get(p, "settlement"), false
				elseif id:match("^voice_") then
					closed, active = id == "voice_" .. get(p, "petitioner"), false
				elseif stage == "carriers" and i == 2 and n < 2 then
					closed, active = get(p, id) == "1", true
				end
				if closed then
					if not Journal.taskDone(p, key, n) then Journal.task(p, key, n, "complete", false) end
				elseif active and not Journal.taskActive(p, key, n) then
					Journal.task(p, key, n, "active", notify)
				end
			end
			if finish then Journal.complete(p, key, notify) end
		end
	end
	if stage == "done" then
		Journal.clearWaypoint(p, route)
	elseif previousSite ~= task.site then
		Berth.mark(p, task)
	end
end

function Berth.withdraw(p)
	for _, chapter in ipairs(chapters) do Journal.abort(p, chapter.key, false) end
	Journal.clearWaypoint(p, route)
end

return Berth
