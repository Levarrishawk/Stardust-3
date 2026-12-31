local Journal = require("managers.quest.journal")
local points = {
	veya = {x = 6860, y = 5749},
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
		{"book", "veya", "Enter the Trial of Eight", "Speak to Presiding Master Veya Raan in the Masters' Hall under the gong. Accept to fight or return when ready."},
		{"quarterfinal", "talla", "Quarterfinal against Daro Pell", "Defeat Daro Pell. Stay ringside to fight. To resume a paused bout, speak to Veya in the hall or Talla at the gong."},
		{"semifinal", "talla", "Semifinal against Jori Den", "Defeat Jori Den. Stay ringside for the next bout. Speak to Veya or Talla to resume after a break."},
		{"final", "talla", "Final against Rellan Vann", "Defeat the reigning champion, Rellan Vann. Stay ringside or speak to Veya or Talla to resume."},
		{"prize", "talla", "Champion of the Eight", "Your prize is awarded automatically. If your inventory is full, make room for the sash and speak to Talla or Veya."}
	}},
	-- Retired chapter contracts. Preserve the registered task indices for old saves.
	-- Only the first chapter is granted. Migration removes the other five entries.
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

local Book = {}
local current = chapters[1]
-- The screenplay keeps its original bout numbers so existing wins survive.
local row = {[1]=1, [10]=2, [12]=3, [16]=4, [21]=5, [22]=6}

function Book.reset(p)
	for _, chapter in ipairs(chapters) do
		Journal.clearWaypoint(p, chapter.key)
		Journal.abort(p, chapter.key, false)
	end
end

function Book.sync(p, step, notify)
	local index, key = row[step], current.key
	if not index or Journal.done(p, key) then return end
	Journal.begin(p, key, notify)
	for n = 0, index - 2 do
		if not Journal.taskDone(p, key, n) then Journal.task(p, key, n, "complete", false) end
	end
	local task = current.tasks[index]
	if not task then
		Journal.clearWaypoint(p, key)
		Journal.complete(p, key, notify)
		return
	end
	if not Journal.taskActive(p, key, index - 1) then Journal.task(p, key, index - 1, "active", notify) end
	local pt = points[task[2]]
	Journal.waypoint(p, key, "chandrila", pt.x, 563.2, pt.y, task[3], task[4])
end

return Book
