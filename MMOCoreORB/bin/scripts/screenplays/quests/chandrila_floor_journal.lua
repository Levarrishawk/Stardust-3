local Journal = require("managers.quest.journal")
local Floor = {}
Floor.contacts = {
	meda = {x = 339, y = -2953, cell = 0, slot = "garden:2", label = "Meda Tir - Guild Garden"},
	bessa = {x = 600, y = -2937, cell = 35791552, slot = "capitol:2", label = "Bessa Rul - Capitol lobby"},
	jann = {x = 247, y = -2898, cell = 0, slot = "floor:1", label = "Jann Tovel - Starport approach"},
	nim = {x = 668, y = -3094, cell = 35791775, slot = "theater:1", label = "Nim Corra - Guild Theater"},
	leth = {x = 600, y = -2937, cell = 35791552, slot = "floor:2", label = "Leth Aro - Capitol lobby"},
	viro = {x = 600, y = -2937, cell = 35791552, slot = "floor:3", label = "Viro Senn - Capitol lobby"}
}

-- Stable row order for the journal builder. The three canvass rows run in
-- parallel. Only the signed outcome is completed among the final six rows.
local chapters = {
	{key = "quest/chandrila_floor_impression", title = "A Very Good Impression", tasks = {
		{"compare", "meda", "Check the comic's script", "At the Guild Garden, compare the street act with Meda Tir's minutes. Which conclusion did the chair jump to?"},
		{"pond", "meda", "Answer the chair", "Try Meda's test and take a copy of the disputed minutes."}
	}},
	{key = "quest/chandrila_floor_receipt", title = "Eight Fifty-Eight", tasks = {
		{"pilot", "bessa", "Hear the pilot", "Ask Bessa Rul in the Capitol lobby when she objected and what she hoped to change."},
		{"slip", "viro", "Trace the acknowledgment", "Ask Viro Senn in the same lobby for the Imperial port routing slip. Look at the receiving desk."},
		{"book", "leth", "Correct the floor book", "Compare the times and receiving desks with Leth Aro in the Capitol. Establish who heard the objection."}
	}},
	{key = "quest/chandrila_floor_canvass", title = "If You Can't Have That", tasks = {
		{"bessa", "bessa", "Try the call stud", "Keep a question open for Bessa at the Capitol. Confirm her second choice. Visit the delegates in any order."},
		{"jann", "jann", "Place the hiring tally", "Find Jann Tovel near the starport. Work out how his crew can sign on and still ask a question."},
		{"meda", "meda", "Separate the records", "At the Guild Garden, show Meda which record links a speaker to a flight after the manifest expires."}
	}},
	{key = "quest/chandrila_floor_courtesy", title = "As a Courtesy", tasks = {
		{"rehearse", "nim", "Cast the first ballots", "Meet Nim Corra at the Guild Theater. Hold one card for the second ballot and rehearse the votes."},
		{"repeatVote", "nim", "Change the order", "Try a different last card without changing any instructions. Ask Nim for the back of the port draft."}
	}},
	{key = "quest/chandrila_floor_order", title = "The Order of Business", tasks = {
		{"viro", "viro", "Ask who wrote the draft", "Confront Viro in the Capitol about giving Bessa the courtesy of going first."},
		{"order", "leth", "Arrange the ballots", "Ask Leth in the Capitol to read back your order. You may still rehearse with Nim."},
		{"offer", "leth", "Set the terms", "Choose a public forecast or a written concession. Review the order with Leth before signing."},
		{"sign", "leth", "Hear both divisions", "The order is signed. Read the votes and hear the losing delegate's reply from Leth."}
	}},
	{key = "quest/chandrila_floor_objections", title = "Any Objections?", tasks = {
		{"morning", "leth", "Open the hearing", "Ask Leth how Bessa put her question to the city under the new rule."},
		{"answer", "leth", "Check the landing order", "Compare the petition for freight with the assignment of the early berth. Choose a follow-up."},
		{"home", "meda", "Take the papers home", "Find Meda by the Guild Garden. Bring her both copies while Bessa is on the line."},
		{"joke", "meda", "Read the new closing line", "Ask Meda for Nim's last joke and the rehearsal microphone. Make room in your inventory."},
		{"end_ten_public", "meda", "Ten - published order", "Bessa spoke in person. Jann sent a blank pay slip to the person named on the order."},
		{"end_ten_deal", "meda", "Ten - paid relief", "The cooperative covered one berth. Jann got an hour in the gallery on wages."},
		{"end_circuit_public", "meda", "Circuit - published order", "Hanna saw all three forecasts. The port indexed Bessa's question against her flight."},
		{"end_circuit_deal", "meda", "Circuit - no index", "The port authenticated Bessa's call without keeping a separate speaker index."},
		{"end_reader_public", "meda", "Reader - published order", "Meda chose the next card. Bessa found your name on the published order."},
		{"end_reader_deal", "meda", "Reader - both sides", "The reader had to read Bessa's supplementary question word for word."}
	}}
}

local route = chapters[6].key
local tasks = {}
for i, chapter in ipairs(chapters) do
	for n, row in ipairs(chapter.tasks) do
		tasks[row[1]] = {chapter = i, index = n - 1, site = row[2], hint = row[4]}
	end
end

function Floor.objective(p, stage, get)
	if stage == "canvass" then
		for _, role in ipairs({"bessa", "jann", "meda"}) do
			if get(p, role) ~= "1" then return tasks[role] end
		end
	elseif stage == "done" then
		return tasks["end_" .. get(p, "rule") .. "_" .. get(p, "terms")]
	elseif stage == "rehearse" and get(p, "last") ~= "" then
		return tasks.repeatVote
	end
	local alias = {words = "compare", time = "compare", clause = "pilot", late = "book", erased = "book",
		attach = "book", tested = "repeatVote", ready = "repeatVote", confirm = "offer", family = "home"}
	return tasks[alias[stage] or stage]
end

function Floor.mark(p, task)
	local c = Floor.contacts[task.site]
	Journal.waypoint(p, route, "chandrila", c.x, 0, c.y, c.label, task.hint)
end

function Floor.sync(p, stage, get, notify, previousSite)
	local task = Floor.objective(p, stage, get)
	if not task then return end
	for i = 1, task.chapter do
		local chapter = chapters[i]
		local key = chapter.key
		if not Journal.done(p, key) then
			Journal.begin(p, key, notify)
			local finish = i < task.chapter or stage == "done"
			for j, row in ipairs(chapter.tasks) do
				local id, n = row[1], j - 1
				local closed = finish or n < task.index or (stage == "canvass" and get(p, id) == "1")
				if id:match("^end_") then closed = finish and n == task.index end
				if closed then
					if not Journal.taskDone(p, key, n) then Journal.task(p, key, n, "complete", false) end
				elseif not finish and (n == task.index or stage == "canvass") and not Journal.taskActive(p, key, n) then
					Journal.task(p, key, n, "active", notify)
				end
			end
			if finish then Journal.complete(p, key, notify) end
		end
	end
	if stage == "done" then
		Journal.clearWaypoint(p, route)
	elseif previousSite ~= task.site then
		Floor.mark(p, task)
	end
end

function Floor.withdraw(p)
	for _, chapter in ipairs(chapters) do Journal.abort(p, chapter.key, false) end
	Journal.clearWaypoint(p, route)
end

return Floor
