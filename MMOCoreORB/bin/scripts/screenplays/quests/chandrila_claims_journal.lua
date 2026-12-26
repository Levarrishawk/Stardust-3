local Journal = require("managers.quest.journal")
local floor = require("screenplays.quests.chandrila_floor_journal").contacts
local port = require("screenplays.quests.chandrila_berth_journal").contacts
local Claims = {}
local cala = {x = 600, y = -2937, label = "Cala Nor - Capitol lobby"}

-- Stable task order for the client. Slip zero is the common cover sheet.
-- Only the delayed bookings and signed outcomes are shown on each record.
local chapters = {
	{key = "quest/chandrila_claims_flowers", title = "Where Do I Send the Flowers?", tasks = {
		{"petition", "leth", "Hear the first question", "Meet Leth Aro in the Capitol lobby. Compare the first petitioner with the loss you named before signing."},
		{"access", "leth", "Get the original slip", "Use the temporary rule from the first hearing to get the original payment slip from Leth."}
	}},
	{key = "quest/chandrila_claims_advance", title = "Half in Advance", tasks = {
		{"light", "viro", "Hold it up to the light", "Use Viro Senn's desk lamp in the Capitol lobby. Which mark identifies the account that paid?"},
		{"advance", "cala", "Balance the advances", "Ask Cala Nor beside Bessa in the Capitol about the three half payments. Decide what remains to be paid and to whom."}
	}},
	{key = "quest/chandrila_claims_loss", title = "The Part That Didn't Happen", tasks = {
		{"files", "della", "Check three claims", "Meet Della Orro in the spaceport ticket room. Verify all three losses in any order and take the packet to Jann."},
		{"slip1", "della", "Harbor riggers", "At Della's desk, compare the dawn premium with the wages earned at ten."},
		{"slip2", "della", "Guild candidates", "Ask Della which deposits the candidates had to make for the next sitting."},
		{"slip3", "della", "Wedding quartet", "Ask Della for both music contracts. Which engagement did the quartet refund?"},
		{"slip4", "della", "Smallholders' whites", "At Della's desk, compare the auction guarantee and the hotel receipt."},
		{"slip5", "della", "Guild buttonholes", "Have Della call the apprentice about the canceled order and the paper flowers."},
		{"slip6", "della", "Wedding garlands", "With Della, distinguish the original garlands from the extra labor at supper."}
	}},
	{key = "quest/chandrila_claims_ship", title = "The Wrong Ship", tasks = {
		{"seller", "jann", "Read the booking stamp", "Ask Jann Tovel outside the spaceport who sold the booking you named before signing."},
		{"trace", "jann", "Test the late captain's bill", "Compare each booking with Jann's copy of the order. Check any bay exchange, or ask who held the late ship."},
		{"garden", "meda", "Find the public account", "Meet Meda Tir by the Guild Garden. Find out what Hanna would put off to pay the claims."}
	}},
	{key = "quest/chandrila_claims_seals", title = "Two Seals", tasks = {
		{"seals", "leth", "Divide responsibility", "In the Capitol lobby give Leth two half-value seals. Review the figures, hear the objection and settle the future clause before signing."},
		{"finding00", "leth", "A Public Expense", "Hanna pays for the timetable it changed."},
		{"finding11", "leth", "The Cost of Dawn", "The line with first call pays for the privilege."},
		{"finding22", "leth", "Good for the Fare", "Each seller answers for its original promises."},
		{"finding01", "leth", "The Use of the Berth", "Hanna shares the cost with the first carrier."},
		{"finding02", "leth", "The Printed Hour", "Hanna and the sellers share the cost of each missed booking."},
		{"finding12", "leth", "Between the Lines", "First call and the original bookings determine what each line owes."}
	}},
	{key = "quest/chandrila_claims_full", title = "In Full", tasks = {
		{"signed", "leth", "Hear the last reply", "Ask Leth in the Capitol for the opening petitioner's reply and close the third hearing."},
		{"theater", "nim", "Take the note to Nim", "Bring the city's thank-you note to Nim Corra at the Guild Theater. Ask her to finish the old joke."},
		{"lamp", "nim", "Collect the Clerk's Lamp", "Make room in your inventory and collect the stage lamp from Nim at the Guild Theater."},
		{"rate", "leth", "Rate set for the season", "A repeat of any of the three losses earns the agreed rate promptly, without reassessment."},
		{"review", "leth", "This morning only", "Future losses go to the ordinary claims desk for individual review. No further advance is guaranteed."}
	}}
}

local route, tasks = chapters[6].key, {}
for i, chapter in ipairs(chapters) do
	for j, row in ipairs(chapter.tasks) do
		tasks[row[1]] = {chapter = i, index = j - 1, site = row[2], hint = row[4]}
	end
end

local alias = {reply = "signed", proof = "access", slip = "files", total = "files", second = "seals", amounts = "seals",
	objection = "seals", clause = "seals", future = "seals", confirm = "seals", joke = "theater", done = "lamp"}
function Claims.objective(stage)
	return tasks[alias[stage] or stage]
end

function Claims.mark(p, task)
	local c = floor[task.site] or port[task.site] or cala
	Journal.waypoint(p, route, "chandrila", c.x, 0, c.y, c.label, task.hint)
end

function Claims.sync(p, stage, d, notify, was)
	local task = Claims.objective(stage)
	if not task then return end
	for i = 1, task.chapter do
		local chapter, finish = chapters[i], i < task.chapter or stage == "done"
		local key = chapter.key
		if not Journal.done(p, key) then
			Journal.begin(p, key, notify)
			for j, row in ipairs(chapter.tasks) do
				local id, n = row[1], j - 1
				local closed, active = finish or n < task.index, n == task.index
				local slip = id:match("^slip(%d)$")
				if slip then
					active = d.order.delayed[slip] ~= nil
					closed = active and (finish or d.checked:find(slip, 1, true) ~= nil)
				elseif id:match("^finding") then
					closed, active = finish and id == "finding" .. d.seals, false
				elseif id == "rate" or id == "review" then
					closed, active = id == d.clause, false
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
	if stage == "done" then Journal.clearWaypoint(p, route)
	elseif not was or was.site ~= task.site then Claims.mark(p, task) end
end

function Claims.withdraw(p)
	for _, chapter in ipairs(chapters) do Journal.abort(p, chapter.key, false) end
	Journal.clearWaypoint(p, route)
end

return Claims
