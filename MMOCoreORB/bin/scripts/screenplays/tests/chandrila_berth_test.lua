-- Lua 5.3 from the Stardust-3 root. Walk every permitted order through
-- the real conversation, including the two independent claims and the journal.
local f = dofile("MMOCoreORB/bin/scripts/screenplays/tests/chandrila_hearing_fixture.lua")
local Board = require("screenplays.quests.chandrila_berth_board")
local keys = {"service", "aisle", "paid", "price", "claim", "door"}
for i, suffix in ipairs(keys) do keys[i] = "quest/chandrila_berth_" .. suffix end
local route = keys[6]
local function open(p, role, id) return f.open(p, role, "berth_" .. id) end
local function click(p, id, result) return f.click(p, "berth_" .. id, "berth_" .. (result or id)) end
local function steps(p, path)
	for id in path:gmatch("%S+") do click(p, id) end
end
local function reject(p, role, id) f.reject(p, role, "berth_" .. id) end
local function graduate(rule, terms, reply)
	local p = f.new()
	p.floor = {stage = "done", rule = rule, terms = terms, reply = reply}
	ChandrilaFloor:playerLoggedIn(p)
	p.old = p.book[f.route]
	assert(p.old.done and not p.wp[f.route] and #p.bag == 0)
	return p
end
local function reload(p)
	local notices = p.notices
	for _, key in ipairs(keys) do p.book[key] = nil end
	p.wp[route], p.npc, p.last = nil, nil, nil
	for _ = 1, 2 do
		ChandrilaFloor:playerLoggedIn(p)
		ChandrilaBerth:playerLoggedIn(p)
	end
	assert(notices == p.notices and (p.berth.stage == "done" or p.wp[route]))
	assert(p.old == p.book[f.route] and not p.wp[f.route] and p.floor.stage == "done")
	f.preserved(p)
end
local function investigate(p, billFirst, vote)
	open(p, "jann", "start")
	steps(p, "papers stamp papers dates papers salvage")
	assert(p.wp[route][3]:find("Della"))
	open(p, "della", "ticket")
	steps(p, "purser rent")
	open(p, "talla", "seat")
	click(p, vote, "vote")
	click(p, "investigate")
	local key = keys[2]
	assert(p.book[keys[1]].done and p.book[key].live[0] and p.book[key].live[1])
	for _, role in ipairs(billFirst and {"oran", "jann"} or {"jann", "oran"}) do
		if role == "oran" then
			open(p, role, "bill")
			steps(p, "wages bill took_bill")
		else
			open(p, role, "log")
			steps(p, "summer log took_log")
		end
		local label = not p.berth.bill and "Oran" or not p.berth.log and "Jann" or "Talla"
		assert(p.wp[route][3]:find(label))
		reload(p)
		assert(p.wp[route][3]:find(label))
		assert((p.book[key].past[0] or false) == (p.berth.bill == "1"))
		assert((p.book[key].past[1] or false) == (p.berth.log == "1"))
	end
	open(p, "talla", "fold")
	click(p, "charter")
	assert(p.book[key].done and p.wp[route][1] == 600)
end

local proofs = {}
local function hearing(p)
	local history = p.floor.rule .. "_" .. p.floor.terms
	local first = open(p, "leth", history)
	assert(click(p, "miss", history) ~= first and not p.berth.evidence)
	local line = click(p, "prove", "proof")
	assert(not proofs[line] or proofs[line] == history)
	proofs[line] = history
	reload(p)
	assert(open(p, "leth", "proof") == line)
	click(p, "porter")
	open(p, "kesh", "stubs")
	steps(p, "fares late fares premium fares")
	assert(not p.berth.returnFare and p.berth.evidence == history)
	click(p, "accept")
	assert(p.berth.returnFare == "posted" and p.book[keys[3]].done and p.wp[route][1] == 247)
end

local function arrange(p, captain, pair)
	open(p, "jann", "board")
	click(p, "cost", "board")
	reject(p, "jann", "file")
	steps(p, "explain board people")
	click(p, "group_2", "racks")
	reload(p)
	open(p, "jann", "racks")
	click(p, "board")
	assert(not p.berth.pending and p.berth.pair == "00")
	click(p, "switch", "board")
	click(p, "cost", "board")
	if captain == "bessa" then click(p, "switch", "board") end
	click(p, "people")
	click(p, "group_3", "racks")
	click(p, "rack_4", "board")
	if pair == "00" then
		click(p, "clear", "board")
	else
		click(p, "people")
		click(p, "group_" .. pair:sub(1, 1), "racks")
		click(p, "rack_" .. pair:sub(2), "board")
	end
	assert(p.berth.captain == captain and p.berth.pair == pair)
	assert(p.book[keys[4]].live[1])
	local plan = Board.manifest(captain .. ":" .. pair)
	assert(p.last.customDialogText:find(plan.list, 1, true))
	return plan
end

local function propose(p, m, late)
	click(p, "cost")
	assert(#p.last.options == 4 and #f.screens.berth_cost.options == 1)
	for i, id in ipairs(late) do
		assert(p.last.options[i + 1][2] == "berth_note_" .. id)
		assert(p.last.options[i + 1][1] == m.delayed[id].note)
		assert(p.last.customDialogText:find(m.delayed[id][2], 1, true))
	end
	click(p, "note_" .. late[1], "loss")
	click(p, "file")
	assert(p.berth.notice == late[1] and p.wp[route][1] == 600)
	assert(open(p, "della", "help"):find(m.wedding, 1, true))
	open(p, "leth", "case")
	steps(p, "for_bessa case for_oran case")
	local pilot = m.captain == "bessa"
	click(p, pilot and "succession" or "continuity", "case")
	reject(p, "leth", "sign")
	click(p, pilot and "continuity" or "succession", "order")
	local order = click(p, "confirm")
	assert(order:find(m.list, 1, true) and order:find(m.returnTrip, 1, true) and order:find(m.terms, 1, true))
	reload(p)
	assert(open(p, "leth", "confirm") == order)
	return order
end

local function settle(p, m, late, which)
	local signed = click(p, "sign")
	assert(signed:find(m.title, 1, true) and p.berth.settlement == m.key)
	assert(p.berth.signed == m.captain .. ":" .. m.pair)
	reject(p, "leth", "sign")
	reload(p)
	open(p, "jann", "sealed")
	reject(p, "jann", "leave")
	reject(p, "jann", "switch")
	assert(click(p, "copy"):find(m.list, 1, true))
	open(p, "della", "petition")
	assert(#p.last.options == 4 and #f.screens.berth_petition.options == 1)
	for i, id in ipairs(late) do
		assert(p.last.options[i + 1][2] == "berth_call_" .. id)
		assert(p.last.options[i + 1][1] == m.delayed[id].call)
	end
	click(p, "call_" .. late[1], "record")
	click(p, "petition")
	local id = late[which]
	local ask = click(p, "call_" .. id, "record")
	assert(ask:find(m.delayed[id][3], 1, true))
	reload(p)
	assert(not p.berth.petitioner and open(p, "della", "record") == ask)
	click(p, "send")
	reject(p, "della", "send")
	assert(p.berth.petitioner == id and p.wp[route][3]:find("Talla"))
	local pilot = m.captain == "bessa"
	open(p, "talla", "slip")
	click(p, pilot and "check_oran" or "check_bessa", "slip")
	click(p, "check_" .. m.captain, "galley")
	click(p, "chair")
	local stale = p.last
	p.bag.full = true
	click(p, "award", "full")
	p.bag.full, p.bag.fail = false, true
	open(p, "talla", "chair")
	click(p, "award", "full")
	p.bag.fail = false
	assert(p.berth.stage == "chair" and #p.bag == 0)
	reload(p)
	open(p, "talla", "chair")
	click(p, "award")
	p.last = stale
	reject(p, "talla", "award")
	reload(p)
	assert(p.berth.stage == "done" and not p.wp[route] and #p.bag == 1)
	assert(p.bag[1].label == "Seat Five - The Good Morning" and p.bag[1].path:find("cheap/chair_s01.iff", 1, true))
	for i, key in ipairs(keys) do
		local row = p.book[key]
		assert(row.done and not next(row.live))
		for n = 1, ({3,3,3,2,1,3})[i] do assert(row.past[n-1]) end
	end
	local selected = ({run = 1, rack = 2, paid = 3, seats = 4})[m.key]
	for n = 1, 4 do assert((p.book[keys[5]].past[n] or false) == (n == selected)) end
	for n = 1, 6 do assert((p.book[route].past[n+2] or false) == (n == tonumber(id))) end
	for _, role in ipairs({"della", "jann", "talla", "kesh", "bessa", "oran", "leth", "viro"}) do
		if role == "leth" then
			assert(f.open(p, role, "claims_start"):find(m.title, 1, true))
			assert(f.click(p, "claims_old"):find(m.list, 1, true))
		else
			assert(open(p, role, "done"):find(m.title, 1, true))
		end
	end
	assert(click(p, "next") == ask)
end

local a = f.new()
f.open(a, "jann", "idle_jann")
reject(a, "jann", "papers")
open(a, "della", "idle")
a.floor = {stage = "joke", rule = "reader", terms = "public"}
f.open(a, "jann", "sealed")
open(a, "oran", "idle")
assert(not next(a.berth))
a = graduate("ten", "deal")
local b = graduate("reader", "public")
open(a, "jann", "start")
for k, value in pairs({cell = 1, distance = 7, dead = true, combat = true, incap = true, zone = "naboo", offline = true}) do
	a[k] = value
	reject(a, "jann", "papers")
	a[k], a.cell = nil, 0
end
investigate(a, false, "receipt")
hearing(a)
local ma = arrange(a, "bessa", "00")
propose(a, ma, {"4","5","6"})
click(a, "redraw")
reload(a)
assert(a.book[keys[4]].done and a.book[keys[5]].live[0] and a.wp[route][1] == 247)
open(a, "jann", "board")
click(a, "switch", "board")
propose(a, Board.manifest("oran:00"), {"1","2","3"})
open(a, "viro", "help")
reject(a, "viro", "leave")
steps(a, "withdraw later")
open(a, "della", "help")
click(a, "mark")
open(a, "bessa", "help")
steps(a, "withdraw leave")
assert(not next(a.berth) and not a.wp[route] and a.old == a.book[f.route])
for _, key in ipairs(keys) do assert(not a.book[key]) end
f.preserved(a)
investigate(a, true, "honest")
investigate(b, false, "delegates")
hearing(a)
hearing(b)
ma = arrange(a, "bessa", "16")
local mb = arrange(b, "oran", "24")
propose(a, ma, {"1","4","5"})
propose(b, mb, {"1","3","4"})
assert(a.last.customDialogText ~= b.last.customDialogText)
settle(b, mb, {"1","3","4"}, 2)
settle(a, ma, {"1","4","5"}, 3)
assert(a.berth.petitioner ~= b.berth.petitioner and a.berth.signed ~= b.berth.signed)

local runs, unique, weddings = 0, {}, {}
local function count(t) local n = 0 for _ in pairs(t) do n = n + 1 end return n end
for _, code in ipairs({"oran:01", "bessa:44", "oran:61", "bessa:54", "third:16", "oran:144"}) do
	assert(not Board.manifest(code))
end
for _, captain in ipairs({"bessa", "oran"}) do
	for _, pair in ipairs({"00","14","15","16","24","25","26","34","35","36"}) do
		local late = {}
		for i = 1, 6 do
			local exchanged = pair:find(tostring(i), 1, true) ~= nil
			local usual = captain == "bessa" and i <= 3 or captain == "oran" and i > 3
			if usual == exchanged then table.insert(late, tostring(i)) end
		end
		assert(#late == 3 and not unique[table.concat(late)])
		unique[table.concat(late)] = true
		for _, rule in ipairs({"ten", "circuit", "reader"}) do
			for _, terms in ipairs({"public", "deal"}) do
				for i = 1, 3 do
					local reply = ({"flowers", "slot", "knew"})[i]
					local p = graduate(rule, terms, reply)
					investigate(p, terms == "deal", ({"honest", "delegates", "receipt"})[i])
					assert(p.messages:find("Leth's note", 1, true))
					hearing(p)
					local m = arrange(p, captain, pair)
					assert(#m.early == 3 and #m.late == 3 and count(m.delayed) == 3)
					weddings[m.wedding] = true
					propose(p, m, late)
					settle(p, m, late, i)
					assert(p.floor.rule == rule and p.floor.terms == terms and p.floor.reply == reply)
					runs = runs + 1
				end
			end
		end
	end
end
assert(runs == 360 and count(unique) == 20 and count(proofs) == 6 and count(weddings) == 4)
print("The Ship in the Waiting Room passed: 360 routes, 6 histories, 20 manifests, 4 weddings, 4 settlements, 6 petitioners, revisions, withdrawal, recovery, isolation and one chair")
