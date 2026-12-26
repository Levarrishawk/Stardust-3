-- Run with Lua 5.3 from the Stardust-3 root.
local f = dofile("MMOCoreORB/bin/scripts/screenplays/tests/chandrila_story_fixture.lua")
local player, open, click, choose, reject = f.player, f.open, f.click, f.choose, f.reject
local contacts, keys, marker, other = f.contacts, f.keys, f.marker, f.other
local screens, seen = f.screens, f.seen
local function inherit(self, fields) return setmetatable(fields, {__index = self}) end

local function relog(p)
	local notices, stage, items = p.notices, p.stage, #p.bag
	p.last, p.book, p.wp = nil, {[other] = true}, {[other] = true}
	ChandrilaOutsideBoat:playerLoggedIn(p)
	ChandrilaOutsideBoat:playerLoggedIn(p)
	assert(p.notices == notices and p.stage == stage and #p.bag == items and p.wp[other] and p.book[other])
end
local function check(p, chapter, task, who)
	for i, key in ipairs(keys) do
		local q = p.book[key]
		if i < chapter then
			assert(q.done and not next(q.live) and q.past[0] and q.past[1])
			if i < 5 then assert(q.past[2]) end
		elseif i == chapter then
			assert(not q.done and q.live[task])
			for n = 0, 3 do
				assert((not not q.past[n]) == (n < task) and (not not q.live[n]) == (n == task))
			end
		else
			assert(not q)
		end
	end
	assert(p.wp[other] and p.book[other])
	if who then
		local w, c = p.wp[marker], contacts[who]
		assert(w[1] == c.x and w[2] == c.y)
	else
		assert(not p.wp[marker])
	end
end

local a = player()
relog(a)
for _, role in ipairs({"ilo", "cala", "tem", "dena", "visitor"}) do open(a, role, "idle_" .. role) end
open(a, "sovel", "start")
click(a, "later")
for _, bad in ipairs({"dead", "incap", "combat", "offline", "zone", "distance", "cell"}) do
	local old = a[bad]
	a[bad] = bad == "distance" and 7 or true
	reject(a, contacts.sovel, "judge")
	a[bad] = old
end
reject(a, contacts.ilo, "judge")
reject(a, inherit(f.obj, {role = "sovel", id = 999, cell = 0}), "judge")
reject(a, contacts.sovel, "souvenir")
open(a, "sovel", "start")
choose(a, "judge red early count rail tow invite sent")
check(a, 2, 0, "ilo")
open(a, "sovel", "working")
click(a, "directions")
check(a, 2, 0, "ilo")
open(a, "sovel", "working")
choose(a, "confirm withdraw")
assert(not a.stage and not a.wp[marker] and a.wp[other] and a.book[other])
for _, k in ipairs(keys) do assert(not a.book[k]) end

local runs = 0
for _, winner in ipairs({"gold", "red"}) do
for _, first in ipairs({"sea", "park"}) do
for _, view in ipairs({"short", "long"}) do
for _, vote in ipairs({"short", "long"}) do
	local p = player()
	open(p, "sovel", "start")
	choose(p, "judge " .. winner)
	check(p, 1, 0, "sovel")
	if first == "sea" then click(p, "early") end
	click(p, "count")
	check(p, 1, 1, "sovel")
	choose(p, "tow invite sent")
	open(p, "ilo", "arrive")
	choose(p, "missing look")
	check(p, 2, 1, "visitor")
	open(p, "visitor", "walker")
	choose(p, "cutting safe")
	check(p, 2, 2, "ilo")
	open(p, "ilo", "report")
	choose(p, "badges headcount north")
	check(p, 3, 0, "dena")
	open(p, "dena", "drill")
	click(p, first)
	relog(p)
	check(p, 3, 1, "dena")
	open(p, "dena", first)
	choose(p, "range chart winch chart night chart both harness rent city")
	check(p, 4, 0, "cala")
	open(p, "cala", "offer")
	choose(p, "terms view favor_" .. view)
	relog(p)
	check(p, 4, 1, "tem")
	local side = view == "short" and "long" or "short"
	open(p, "tem", "argue_" .. side)
	choose(p, side == "long" and "greedy argue_long cost_long free cost_long" or "timid argue_short cost_short owner cost_short")
	check(p, 4, 2, "tem")
	choose(p, "heard worry")
	check(p, 5, 0, "cala")
	open(p, "cala", "vote")
	reject(p, contacts.cala, "file_long")
	choose(p, "check_short vote check_long vote check_" .. vote)
	relog(p)
	open(p, "cala", "check_" .. vote)
	click(p, "file_" .. vote)
	reject(p, contacts.cala, "file_" .. vote)
	check(p, 5, 1, "sovel")
	open(p, "sovel", "result_" .. vote)
	click(p, "named")
	p.bag.full = true
	click(p, "souvenir", "full")
	p.bag.full, p.bag.fail = false, true
	relog(p)
	open(p, "sovel", "named")
	click(p, "souvenir", "full")
	check(p, 5, 1, "sovel")
	assert(#p.bag == 0)
	p.bag.fail = false
	open(p, "sovel", "named")
	click(p, "souvenir")
	reject(p, contacts.sovel, "souvenir")
	assert(#p.bag == 1 and p.bag[1].label == "The Outside Boat - Sovel's regatta picture")
	check(p, 6)
	relog(p)
	check(p, 6)
	assert(p.stage == "done_" .. vote)
	assert((not not p.book[marker].past[2]) == (vote == "short"))
	assert((not not p.book[marker].past[3]) == (vote == "long"))
	open(p, "sovel", "after_sovel")
	open(p, "cala", "after_cala_" .. vote)
	open(p, "ilo", "after_ilo_" .. vote)
	click(p, "next_year")
	open(a, "sovel", "start")
	assert(not a.stage and #a.bag == 0)
	runs = runs + 1
end
end
end
end
local n = 0
for id in pairs(screens) do
	if not id:match("^lift_") and not id:match("^rescue_") and not id:match("^claims_") then
		assert(seen[id], "Unvisited screen " .. id)
		n = n + 1
	end
end
print("The Outside Boat passed: " .. runs .. " routes, " .. n .. " screens, relog, withdrawal and one award per character")
