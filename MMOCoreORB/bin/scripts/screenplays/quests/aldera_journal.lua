local Journal = require("managers.quest.journal")
local AlderaJournal = {}
local wild = require("screenplays.quests.aldera_wilds")

-- Stable, zero-based questtask row numbers in array order. Append new rows
-- without renumbering saved task bits. Each ending has its own journal note.
local tasks = {
	old = {"orchard", "station", "bell", "defend", "charter", "hearing", "lease_report", "done_lease",
		"bypass_report", "done_bypass", "gate_report", "done_gate"},
	star = {"sight", "tower", "grove", "beacon", "recorder", "findings", "done_star"},
	encore = {"interview", "patron", "cloak", "timing", "cut", "speech", "rehearse", "lights", "review",
		"done_encore", "debut", "artist_review", "done_artist"},
	waters = {"filter", "sketch", "ledger", "names", "mosaic", "dedication", "done_waters"},
	record = {"witness", "intake", "cooler", "audit", "edition", "done_exposed", "invoice", "redacted", "done_protected"},
	machine = {"wake", "bench", "repair", "playback", "patient", "consent", "lab_report", "done_lab", "shop_report", "done_shop"},
	seating = {"dairy", "sister", "brother", "mediator", "briefing", "cards", "family_report", "done_family", "trade_report", "done_trade"}
}

-- Rows normally follow their immediate predecessor. Walk back from the saved
-- state so recovery never credits an alternate ending or a discarded draft.
local previous = {
	bypass_report = "hearing", gate_report = "hearing", debut = "rehearse",
	invoice = "edition", shop_report = "consent", trade_report = "cards"
}
for k, rows in pairs(wild.tasks) do tasks[k] = rows end
for k, name in pairs(wild.forks) do previous[k] = name end
local index = {}
for _, rows in pairs(tasks) do
	for i, name in ipairs(rows) do
		index[name] = i - 1
		previous[name] = previous[name] or rows[i - 1]
	end
end

function AlderaJournal.sync(p, story, key, state, notify)
	if state == story then
		Journal.abort(p, key, notify)
		return
	end
	local rows = tasks[story]
	if not index[state] or rows[index[state] + 1] ~= state or Journal.done(p, key) then return end
	local active = Journal.active(p, key)
	if not active and not Journal.begin(p, key, notify and index[state] == 0) then return end

	local finished = state:match("^done_") ~= nil
	local path = {}
	local step = state
	while step do
		-- Do not credit the technician or the harness on profession shortcuts.
		if (step ~= "repair" and step ~= "harness") or state == step or Journal.taskActive(p, key, index[step]) or Journal.taskDone(p, key, index[step]) then
			path[step] = true
		end
		step = previous[step]
	end

	for i, name in ipairs(rows) do
		local n = i - 1
		if path[name] then
			if name == state and not finished then
				if not Journal.taskActive(p, key, n) then Journal.task(p, key, n, "active", notify) end
			elseif not Journal.taskDone(p, key, n) then
				Journal.task(p, key, n, "complete", false)
			end
		elseif active and (Journal.taskActive(p, key, n) or Journal.taskDone(p, key, n)) then
			-- Escort restart or a performer switching to the lighting desk.
			Journal.task(p, key, n, "clear", false)
		end
	end
	if finished then
		Journal.complete(p, key, notify)
	else
		return path
	end
end

function AlderaJournal.count(p, key, state, current, maximum)
	-- Core3 sends the label and values at quest level, without a task ID.
	if Journal.active(p, key) then
		local file = (state == "poachers" or state == "detail") and "aldera_wilderness" or "aldera_city"
		Journal.count(p, key, index[state], current, maximum, "@quest/ground/" .. file .. ":" .. state .. "_count")
	end
end

function AlderaJournal.timer(p, key, state, seconds, label)
	local n = index[state]
	if Journal.taskActive(p, key, n) then
		Journal.timer(p, key, n, seconds, label or "@quest/ground/aldera_city:escort_time")
	end
end

return AlderaJournal
