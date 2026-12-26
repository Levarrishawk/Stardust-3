-- Drive both hearings in the same loaded conversation and NPC roster.
local f = dofile("MMOCoreORB/bin/scripts/screenplays/tests/chandrila_hearing_fixture.lua")
local contacts, keys, route, screens, debate = f.contacts, f.keys, f.route, f.screens, f.debate
local new, open, click, steps, reject, preserved = f.new, f.open, f.click, f.steps, f.reject, f.preserved
local function relog(p)
	local notices = p.notices
	for _, key in ipairs(keys) do p.book[key] = nil end
	p.wp[route], p.npc, p.last = nil, nil, nil
	ChandrilaFloor:playerLoggedIn(p)
	ChandrilaFloor:playerLoggedIn(p)
	assert(notices == p.notices and (p.floor.stage == "done" or p.wp[route]))
	preserved(p)
end
local function enroll(p)
	open(p, "meda", "start")
	steps(p, "compare words compare time compare pond take")
	assert(p.book[keys[1]].done and p.wp[route][1] == 600)
	open(p, "bessa", "pilot")
	steps(p, "clause trace")
	open(p, "viro", "slip")
	click(p, "receipt")
	open(p, "leth", "book")
	steps(p, "late book erased book attach draft")
	for n = 0, 2 do assert(p.book[keys[3]].live[n]) end
end
local function canvass(p, order)
	for _, role in ipairs(order) do
		open(p, role, "can_" .. role)
		click(p, "retry_" .. role)
		click(p, "can_" .. role)
		assert(not p.floor[role])
		click(p, "back_" .. role)
		assert(p.floor[role] == "1")
		relog(p)
		for i, voter in ipairs({"bessa", "jann", "meda"}) do
			assert((p.book[keys[3]].past[i-1] or false) == (p.floor[voter] == "1"))
		end
	end
	assert(p.book[keys[3]].done and p.wp[route][1] == 668)
end

local expected = {
	circuit = "First: Reader 2 (Jann, Meda), Ten 1 (Bessa). Final: Circuit 2 (Bessa, Jann), Reader 1 (Meda).",
	ten = "First: Circuit 2 (Bessa, Jann), Reader 1 (Meda). Final: Ten 2 (Bessa, Meda), Circuit 1 (Jann).",
	reader = "First: Ten 2 (Bessa, Meda), Circuit 1 (Jann). Final: Reader 2 (Jann, Meda), Ten 1 (Bessa)."
}
for last, tally in pairs(expected) do
	local rule, line = debate.vote(last)
	assert(rule == last and line == tally)
end
assert(not debate.vote("bogus"))
local function rehearse(p, first, second)
	open(p, "nim", "rehearse")
	assert(click(p, "try_" .. first, "tested"):find(expected[first], 1, true))
	relog(p)
	open(p, "nim", "tested")
	reject(p, "nim", "copy")
	click(p, "rehearse")
	click(p, "try_" .. first, "tested")
	click(p, "rehearse")
	click(p, "try_" .. second, "ready")
	for _, role in ipairs({"bessa", "meda", "jann"}) do
		click(p, "why_" .. role, "ready")
		open(p, "nim", "ready")
	end
	click(p, "copy")
	open(p, "viro", "viro")
	click(p, "told")
	assert(p.book[keys[4]].done)
end
local function draft(p, rule, terms)
	open(p, "leth", "order")
	click(p, "pick_circuit", "offer")
	click(p, "public", "confirm")
	click(p, "order")
	assert(click(p, "pick_" .. rule, "offer"):find(expected[rule], 1, true))
	click(p, terms == "deal" and "public" or "deal", "confirm")
	click(p, "offer")
	click(p, terms, "confirm")
	relog(p)
	open(p, "nim", "practice")
	click(p, "again_reader")
	assert(p.floor.stage == "confirm" and p.floor.draft == rule and p.floor.terms == terms)
	open(p, "leth", "confirm")
	assert(p.last.customDialogText:find(expected[rule], 1, true))
end

local a, b = new(), new()
ChandrilaFloor:playerLoggedIn(a)
assert(not a.wp[route])
for role in pairs(contacts) do
	if role ~= "meda" then open(a, role, ChandrilaBerth.contacts[role] and "berth_idle" or "idle_" .. role) end
end
open(a, "meda", "start")
for k, v in pairs({distance = 7, combat = true, dead = true, incap = true, zone = "naboo", cell = 1, offline = true}) do
	a[k] = v
	reject(a, "meda", "compare")
	a[k] = nil
	a.cell = 0
end
contacts.meda.id = contacts.meda.id + 1
reject(a, "meda", "compare")
contacts.meda.id = contacts.meda.id - 1
reject(a, "meda", "award")
enroll(a)
canvass(a, {"jann", "meda", "bessa"})
rehearse(a, "reader", "ten")
draft(a, "reader", "deal")
reject(a, "viro", "sign")
open(a, "meda", "help")
reject(a, "meda", "leave")
click(a, "mark")
open(a, "meda", "help")
steps(a, "withdraw later")
assert(a.floor.stage == "confirm")
open(a, "jann", "help")
steps(a, "withdraw leave")
assert(not next(a.floor) and not a.wp[route])
for _, k in ipairs(keys) do assert(not a.book[k]) end
preserved(a)
enroll(a)
enroll(b)
canvass(a, {"meda", "bessa", "jann"})
canvass(b, {"jann", "bessa", "meda"})
rehearse(a, "reader", "circuit")
rehearse(b, "circuit", "ten")
draft(a, "ten", "deal")
draft(b, "reader", "public")
click(b, "sign")
click(a, "sign")
assert(b.floor.rule == "reader" and a.floor.rule == "ten" and a.last.customDialogText ~= b.last.customDialogText)
assert(screens.sign.customDialogText == "The chamber votes.")

local runs, jokes, mornings = 0, {}, {}
local function finish(p, rule, terms, reply)
	local signed = click(p, "sign")
	assert(signed:find(expected[rule], 1, true) and p.floor.rule == rule)
	relog(p)
	open(p, "meda", "sealed")
	reject(p, "meda", "leave")
	open(p, "leth", "sign")
	reject(p, "leth", "order")
	local morning = click(p, "morning")
	assert(morning:find("early landing") and p.book[keys[5]].done)
	relog(p)
	assert(open(p, "leth", "morning") == morning)
	steps(p, "answer " .. reply)
	assert(p.floor.reply == reply)
	open(p, "meda", "home")
	click(p, "family")
	local joke = click(p, "joke")
	local id = rule .. "_" .. terms
	assert(not jokes[joke] or jokes[joke] == id)
	assert(not mornings[morning] or mornings[morning] == id)
	jokes[joke], mornings[morning] = id, id
	p.bag.full = true
	click(p, "award", "full")
	p.bag.full, p.bag.fail = false, true
	relog(p)
	assert(open(p, "meda", "joke") == joke)
	click(p, "award", "full")
	p.bag.fail = false
	assert(p.floor.stage == "joke" and #p.bag == 0)
	open(p, "meda", "joke")
	click(p, "award")
	reject(p, "meda", "award")
	relog(p)
	assert(joke:find(open(p, "nim", "done"):match("'.+'"), 1, true))
	assert(open(p, "leth", "done") == morning)
	for role in pairs(contacts) do
		local id = role == "jann" and "berth_start" or ChandrilaBerth.contacts[role] and "berth_ready" or "done"
		assert(#open(p, role, id) > 0)
	end
	open(p, "jann", "berth_start")
	assert(click(p, "berth_minutes") == debate.after("jann", rule, terms))
	assert(p.floor.stage == "done" and #p.bag == 1 and p.bag[1].label:find("The Chair Recognizes You") and not p.wp[route])
	for i, key in ipairs(keys) do
		assert(p.book[key].done and not next(p.book[key].live))
		for n = 1, ({2, 3, 3, 2, 4, 4})[i] do assert(p.book[key].past[n-1]) end
	end
	local index = ({ten = 4, circuit = 6, reader = 8})[rule] + (terms == "deal" and 1 or 0)
	for n = 4, 9 do assert((p.book[route].past[n] or false) == (n == index)) end
	preserved(p)
	runs = runs + 1
end
local voters, choices = {"meda", "bessa", "jann"}, {"circuit", "reader", "ten"}
for i, one in ipairs(voters) do
	for j, two in ipairs(voters) do
		if i ~= j then
			for _, history in ipairs({false, "done_short", "done_long"}) do
				for _, rule in ipairs(choices) do
					for _, terms in ipairs({"public", "deal"}) do
						local p = new(history or nil)
						enroll(p)
						canvass(p, {one, two, voters[6-i-j]})
						if history then
							assert(p.messages:find("I flew Ilo") and p.messages:find("kettle"))
							assert(p.messages:find(history == "done_short" and "deckhands" or "Six minutes"))
						end
						rehearse(p, choices[i], choices[j])
						draft(p, rule, terms)
						finish(p, rule, terms, ({"flowers", "slot", "knew"})[i])
						assert(p.stage == (history or nil))
					end
				end
			end
		end
	end
end
assert(runs == 108)
print("No Objection Recorded passed: 108 routes, six canvass orders, three histories, six endings, isolation, withdrawal, relogs and one microphone")
