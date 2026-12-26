local Journal = require("managers.quest.journal")
local floor = require("screenplays.quests.chandrila_floor_journal").contacts
local port = require("screenplays.quests.chandrila_berth_journal").contacts

-- One repeatable entry per trade. The two visits share stable task bits.
local chapters = {
	{key = "quest/chandrila_desk_whistle", title = "The Second Whistle", tasks = {
		{"whistle_take", "della", "Take the ticket", "Accept the riggers dispute at Della Orro's window in the spaceport ticket room."},
		{"whistle_jann", "jann", "Compare the gang rolls", "Ask Jann Tovel outside the spaceport which roll shows what the dawn crew earned."},
		{"whistle_rule", "della", "Settle the dispute", "Return to Della in the ticket room. Check the objection and apply the terms of the third hearing."},
		{"whistle_favor", "della", "The last ten minutes", "Ask Della to arrange one extra favor for the people who use this window."},
		{"whistle_file", "della", "File the receipt", "Check the payer shares and file the answer with Della. The clerk's fee is 150 credits."}
	}},
	{key = "quest/chandrila_desk_key", title = "One Key Between Four", tasks = {
		{"key_take", "della", "Take the ticket", "Accept the candidates dispute at Della Orro's window in the spaceport ticket room."},
		{"key_kesh", "kesh", "Check the porter's envelope", "Ask Kesh Varo in spaceport arrivals what the hotel's overnight charges cover."},
		{"key_rule", "della", "Settle the dispute", "Return to Della in the ticket room. Check the objection and apply the terms of the third hearing."},
		{"key_favor", "della", "The last ten minutes", "Ask Della to arrange one extra favor for the people who use this window."},
		{"key_file", "della", "File the receipt", "Check the payer shares and file the answer with Della. The clerk's fee is 150 credits."}
	}},
	{key = "quest/chandrila_desk_encore", title = "The Applause on the Bill", tasks = {
		{"encore_take", "della", "Take the ticket", "Accept the quartet dispute at Della Orro's window in the spaceport ticket room."},
		{"encore_nim", "nim", "Check the recording", "Visit Nim Corra in the Guild Theater. Compare the music with the time and terms of the live engagement."},
		{"encore_rule", "della", "Settle the dispute", "Return to Della in the ticket room. Check the objection and apply the terms of the third hearing."},
		{"encore_favor", "della", "The last ten minutes", "Ask Della to arrange one extra favor for the people who use this window."},
		{"encore_file", "della", "File the receipt", "Check the payer shares and file the answer with Della. The clerk's fee is 250 credits."}
	}},
	{key = "quest/chandrila_desk_whites", title = "A Bid for the Whites", tasks = {
		{"whites_take", "della", "Take the ticket", "Accept the whites dispute at Della Orro's window in the spaceport ticket room."},
		{"whites_oran", "oran", "Identify the rack", "Meet Oran Liss at the spaceport bar. Trace the whites between the gate and the auction floor."},
		{"whites_rule", "della", "Settle the dispute", "Return to Della in the ticket room. Check the objection and apply the terms of the third hearing."},
		{"whites_favor", "della", "The last ten minutes", "Ask Della to arrange one extra favor for the people who use this window."},
		{"whites_file", "della", "File the receipt", "Check the payer shares and file the answer with Della. The clerk's fee is 150 credits."}
	}},
	{key = "quest/chandrila_desk_ribbon", title = "The Empty Buttonhole", tasks = {
		{"ribbon_take", "della", "Take the ticket", "Accept the buttonholes dispute at Della Orro's window in the spaceport ticket room."},
		{"ribbon_meda", "meda", "Trace the flowers", "Ask Meda Tir in the Guild Garden how the flowers arrived on the students' lapels."},
		{"ribbon_rule", "della", "Settle the dispute", "Return to Della in the ticket room. Check the objection and apply the terms of the third hearing."},
		{"ribbon_favor", "della", "The last ten minutes", "Ask Della to arrange one extra favor for the people who use this window."},
		{"ribbon_file", "della", "File the receipt", "Check the payer shares and file the answer with Della. The clerk's fee is 250 credits."}
	}},
	{key = "quest/chandrila_desk_ladder", title = "On the Same Ladder", tasks = {
		{"ladder_take", "della", "Take the ticket", "Accept the garlands dispute at Della Orro's window in the spaceport ticket room."},
		{"ladder_viro", "viro", "Read the work permit", "Ask Viro Senn in the Capitol lobby to check the fitting crew and the hours on the permit."},
		{"ladder_rule", "della", "Settle the dispute", "Return to Della in the ticket room. Check the objection and apply the terms of the third hearing."},
		{"ladder_favor", "della", "The last ten minutes", "Ask Della to arrange one extra favor for the people who use this window."},
		{"ladder_file", "della", "File the receipt", "Check the payer shares and file the answer with Della. The clerk's fee is 250 credits."}
	}}
}

local Desk = {chapters = chapters}
local route = chapters[1].key

function Desk.mark(p, id, step)
	local row = chapters[id].tasks[step + 1]
	local site = floor[row[2]] or port[row[2]]
	Journal.waypoint(p, route, "chandrila", site.x, 0, site.y, site.label, row[4])
end

-- Step 0 is satisfied by accepting. Step 5 represents a filed receipt.
local function sync(p, id, step, notify, fresh)
	local key = chapters[id].key
	if Journal.done(p, key) then
		if step == 5 then return end
		Journal.regrant(p, key, notify)
	elseif fresh and Journal.active(p, key) then
		Journal.regrant(p, key, notify)
	else
		Journal.begin(p, key, notify)
	end
	-- Changing the favor reopens row 3 and retires the pending signature.
	if step == 3 and Journal.taskActive(p, key, 4) then Journal.task(p, key, 4, "clear", false) end
	for n = 0, step - 1 do
		if not Journal.taskDone(p, key, n) then Journal.task(p, key, n, "complete", false) end
	end
	if step == 5 then
		Journal.complete(p, key, notify)
	elseif not Journal.taskActive(p, key, step) then
		Journal.task(p, key, step, "active", notify)
	end
end

function Desk.advance(p, id, step)
	sync(p, id, step, true, step == 1)
	if step == 1 or step == 2 then Desk.mark(p, id, step) end
	if step == 5 then Journal.clearWaypoint(p, route) end
end

function Desk.withdraw(p, id, previous)
	if previous then sync(p, id, 5, false)
	else Journal.abort(p, chapters[id].key, false) end
	Journal.clearWaypoint(p, route)
end

function Desk.restore(p, book)
	for id = 1, #chapters do
		if book.id == id then sync(p, id, book.step, false)
		elseif book.receipts[id] then sync(p, id, 5, false) end
	end
	if book.id > 0 then Desk.mark(p, book.id, book.step)
	else Journal.clearWaypoint(p, route) end
end

return Desk
