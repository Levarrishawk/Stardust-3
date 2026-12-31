local Journal = require("managers.quest.journal")
local points = {
	veya = {x = 6860, y = 5690},
	pog = {x = 6874, y = 5740},
	talla = {x = 6872, y = 5742},
	lille = {x = 6846, y = 5714},
	mark = {x = 6849, y = 5714},
	tovin = {x = 6844, y = 5716},
	orren = {x = 6860, y = 5749},
	daro = {x = 6854, y = 5698},
	jori = {x = 6835, y = 5736},
	kee = {x = 6884, y = 5739},
	rellan = {x = 6885, y = 5736},
	east = {x = 6864, y = 5730},
	ama = {x = 6835, y = 5721}
}
local chapters = {
	{key = "quest/chandrila_trial_name", title = "The Eighth Name", tasks = {
		{"book", "veya", "The blank line", "Climb the south stair at 6860, 5690. Meet Veya Raan beneath the gong in the Masters' Hall. Only current Teras Kasi Masters may sign."}
	}},
	{key = "quest/chandrila_trial_witness", title = "Let Him Finish", tasks = {
		{"listen", "pog", "Hear Pog out", "Find Pog Kel on the gong steps. Give him time to finish what happened last year."},
		{"keeper", "talla", "The late gong", "Ask Talla Ven what held her hand."},
		{"lesson", "lille", "Read the hand", "Ask Lille Nemm at the practice stones for a demonstration."},
		{"withdraw", "mark", "Return to your mark", "Hold for a closed fist. At an open palm, walk back to the marked spot. Ask Lille to repeat the lesson if interrupted."},
		{"teach", "tovin", "Who ends the fight?", "Report to Tovin Sar beside the practice stones."},
		{"rules", "talla", "The terms of the Trial", "Review the restrictions with Talla. No weapons, knucklers, armor or outside enhancements. A forbidden action voids the entire draw."},
		{"sign", "orren", "Sign the eighth line", "Give Orren Saat your name in the Masters' Hall."}
	}},
	{key = "quest/chandrila_trial_steps", title = "The Seventh Step", tasks = {
		{"gate", "daro", "The man at the gate", "Find Daro Pell at the top of the south stair."},
		{"first", "talla", "Quarterfinal", "Report to Talla unarmed and unarmored. Daro rushes. Yield with /peace to try this bout again."}
	}},
	{key = "quest/chandrila_trial_hand", title = "The Other Hand", tasks = {
		{"wrap", "jori", "The old injury", "Meet Jori Den in the west gallery and ask about the hand Tessu is wrapping."},
		{"semi", "talla", "Semifinal", "Return to Talla. A closed fist on the floor is no yield. Watch for Jori's counter."},
		{"corner", "jori", "A second", "Return to Jori in the west gallery. Choose Jori or Daro to stand in your corner."}
	}},
	{key = "quest/chandrila_trial_gong", title = "Before the Gong", tasks = {
		{"second", "kee", "What Kee heard", "Meet Kee Lor in the east gallery. Decide whose account you want to hear."},
		{"answer", "rellan", "Ask Rellan", "Speak to Rellan Vann beside Kee. You need not judge last year's bout."},
		{"last", "talla", "The final", "Report to Talla for the final against Rellan. Listen to your second."},
		{"yield", "east", "The silent gong", "Step back to your eastern starting mark to clear Pog's view. After an interruption, visit Talla to resume the call."},
		{"asked", "rellan", "Before he called", "Speak to Rellan in the east gallery after the gong."}
	}},
	{key = "quest/chandrila_trial_supper", title = "Eight for Supper", tasks = {
		{"record", "orren", "The time of the yield", "Return to Orren in the Masters' Hall. Ask him to open the book."},
		{"pen", "pog", "Pass the pen", "Bring the book to Pog on the gong steps. Let him sign the witness line himself."},
		{"seat", "ama", "An eighth bowl", "Meet Ama Sol on the west overlook. Leave a space in your inventory for your sash."}
	}}
}

local Book = {chapters = chapters, steps = {}}
for _, c in ipairs(chapters) do
	for _, row in ipairs(c.tasks) do table.insert(Book.steps, row) end
end

function Book.reset(p)
	for _, c in ipairs(chapters) do
		Journal.clearWaypoint(p, c.key)
		Journal.abort(p, c.key, false)
	end
end

function Book.sync(p, step, notify)
	local before = 0
	for _, c in ipairs(chapters) do
		local i = step - before
		if i <= 0 then break end
		before = before + #c.tasks
		if not Journal.done(p, c.key) then
			Journal.begin(p, c.key, notify)
			for n = 0, math.min(i - 2, #c.tasks - 1) do
				if not Journal.taskDone(p, c.key, n) then Journal.task(p, c.key, n, "complete", false) end
			end
			if i > #c.tasks then
				Journal.clearWaypoint(p, c.key)
				Journal.complete(p, c.key, notify)
			else
				if not Journal.taskActive(p, c.key, i - 1) then Journal.task(p, c.key, i - 1, "active", notify) end
				local row = c.tasks[i]
				local pt = points[row[2]]
				-- After a disconnect the frozen final is resolved with the keeper.
				if step == 17 and readData("ChandrilaMonastery:bout") ~= SceneObject(p):getObjectID() then pt = points.talla end
				Journal.waypoint(p, c.key, "chandrila", pt.x, 563.2, pt.y, row[3], row[4])
			end
		end
	end
end
return Book
