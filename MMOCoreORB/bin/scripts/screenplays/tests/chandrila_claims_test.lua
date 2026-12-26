-- From Stardust-3 under Lua 5.3. Drive both conversation templates and
-- compare the signed accounts to independent per-booking expectations.
local f = dofile("MMOCoreORB/bin/scripts/screenplays/tests/chandrila_hearing_fixture.lua")
local Board = require("screenplays.quests.chandrila_berth_board")
local Ledger = require("screenplays.quests.chandrila_claims_ledger")
local keys = {"flowers","advance","loss","ship","seals","full"}
for i, suffix in ipairs(keys) do keys[i] = "quest/chandrila_claims_" .. suffix end
local route, berth = keys[6], "quest/chandrila_berth_door"
local stages = {"ten_public","ten_deal","circuit_public","circuit_deal","reader_public","reader_deal"}
local costs, future = {48,36,60,80,24,32}, {56,48,52,64,40,24}
local marks, codes = {["0"]="city",["1"]="priority",["2"]="booking"}, {"00","11","22","01","02","12"}
local function open(p, role, id) return f.open(p, role, "claims_" .. id) end
local function choose(p, id, expected) return f.click(p, "claims_" .. id, "claims_" .. (expected or id)) end
local function reject(p, role, id) f.reject(p, role, "claims_" .. id) end
local function player(history, code, named, first)
	local p = f.new()
	local order = Board.manifest(code)
	local rule, terms = history:match("^(%a+)_(%a+)$")
	p.floor = {stage="done", rule=rule, terms=terms}
	p.berth = {stage="done", evidence=history, signed=code, settlement=order.key, captain=order.captain, pair=order.pair,
		notice=named, petitioner=first, candidate=first, returnFare="posted"}
	ChandrilaFloor:playerLoggedIn(p)
	ChandrilaBerth:playerLoggedIn(p)
	p.prior, p.order = p.book[f.route], p.book[berth]
	assert(p.prior.done and p.order.done and not next(p.bag) and #p.bag == 0)
	return p
end

local function reload(p)
	local n = p.notices
	p.last, p.npc, p.wp[route] = nil, nil, nil
	for _, key in ipairs(keys) do p.book[key] = nil end
	ChandrilaClaims:playerLoggedIn(p)
	ChandrilaClaims:playerLoggedIn(p)
	assert(n == p.notices and (p.claims.stage == "done" or p.wp[route]))
	assert(p.prior == p.book[f.route] and p.order == p.book[berth])
	assert(p.floor.stage == "done" and p.berth.stage == "done")
	f.preserved(p)
end

local function cala(p, checks)
	local boat = f.boat
	boat.open(p,"cala","claims_business")
	if checks then
		p.stage = "offer"
		boat.click(p,"claims_race","offer")
		boat.click(p,"terms")
		assert(p.stage == "terms" and p.claims.stage == "advance")
		boat.open(p,"cala","claims_business")
	end
	boat.click(p,"claims_advance")
	if checks then
		boat.click(p,"claims_gift","claims_advance")
		boat.click(p,"claims_again","claims_advance")
		assert(p.claims.stage == "advance")
	end
	boat.click(p,"claims_restore")
	if checks then
		boat.open(p,"cala","terms")
		assert(p.stage == "terms")
	end
	assert(p.wp[route][3]:find("Della"))
end

local function verify(p, checks, reverse)
	local order = Board.manifest(p.berth.signed)
	local history, first = p.berth.evidence, p.berth.petitioner
	open(p,"leth","start")
	local line = choose(p,"petition")
	assert(line:find(Ledger.claims[first].ask,1,true))
	assert((line:find("me twice",1,true) ~= nil) == (first == p.berth.notice))
	choose(p,reverse and "both" or "explain",history)
	if checks then choose(p,"miss",history) end
	choose(p,"prove","proof")
	if checks then reload(p) open(p,"leth","proof") end
	choose(p,"carry")
	open(p,"viro","light")
	if checks then choose(p,"seal_wrong","light") end
	choose(p,"boat")
	assert(p.wp[route][3]:find("Cala"))
	cala(p,checks)
	open(p,"della","files")
	assert(#p.last.options == 4 and #f.screens.claims_files.options == 1)
	local d = assert(Ledger.unpack(p.claims.record))
	assert(d.first == first and d.notice == p.berth.notice and d.history == history and d.code == p.berth.signed)
	for i=1,6 do
		local late = order.delayed[tostring(i)] ~= nil
		assert((p.book[keys[3]].live[i] or false) == late)
		if not late and checks then reject(p,"della","take" .. i) end
	end
	for j=1,3 do
		local id = d.ids[reverse and 4-j or j]
		choose(p,"take" .. id,"slip")
		if checks then
			choose(p,"wrong","slip")
			choose(p,"files")
			choose(p,"take" .. id,"slip")
			reload(p)
			open(p,"della","slip")
		end
		choose(p,"right",j==3 and "total" or "files")
		assert(p.book[keys[3]].past[tonumber(id)])
		if checks and j<3 then reject(p,"della","take" .. id) end
	end
	if checks then
		choose(p,"wedding","total")
		choose(p,"guild","total")
	end
	choose(p,"packet")
	open(p,"jann","seller")
	if checks then choose(p,p.berth.notice <= "3" and "grower" or "pilot","seller") end
	choose(p,p.berth.notice <= "3" and "pilot" or "grower","trace")
	local exchanged
	for _, id in ipairs(d.ids) do if order.pair:find(id,1,true) then exchanged = id end end
	if checks then choose(p,exchanged and "whole" or "moved" .. d.ids[1],"trace") end
	choose(p,exchanged and "moved" .. exchanged or "whole","garden_note")
	assert(p.wp[route][3]:find("Meda"))
	open(p,"meda","garden")
	if checks then choose(p,"ask","garden") end
	choose(p,"estimate")
	open(p,"leth","seals")
	return d
end

local function draft(p,d,a,b,clause,checks)
	local pair = a <= b and a .. b or b .. a
	if checks then
		choose(p,"funds","seals")
		choose(p,"booking","second")
		choose(p,"funds","second")
		choose(p,"seals")
	end
	choose(p,marks[a],"second")
	local line = choose(p,marks[b],"amounts")
	local bill = Ledger.assess(d,pair)
	assert(p.claims.draft == pair and line:find(bill.title,1,true))
	local wanted, total = {0,0,0}, 0
	for _, id in ipairs(d.ids) do
		local loss = costs[tonumber(id)]
		total = total + loss
		local expected = {0,0,0}
		for _, seal in ipairs({a,b}) do
			local payer = seal=="0" and 1 or seal=="1" and (d.code:sub(1,1)=="b" and 2 or 3) or (id<="3" and 2 or 3)
			wanted[payer] = wanted[payer] + loss/2
			expected[payer] = expected[payer] + loss/2
		end
		for i=1,3 do assert(bill.rows[id][i] == expected[i]) end
	end
	assert(d.total == total and d.half*2 == total)
	for i=1,3 do assert(bill.due[i] == wanted[i]) end
	choose(p,"split","objection")
	local top = math.max(wanted[1],wanted[2],wanted[3])
	local best
	for i=1,3 do
		local found = false
		for _, opt in ipairs(p.last.options) do if opt[2]=="claims_guest"..i then found=true end end
		assert(found == (wanted[i] == top))
		if found then best=i end
	end
	local test = choose(p,"guest"..best,"clause")
	assert(test:find(tostring(future[tonumber(d.first)]),1,true))
	if checks then
		choose(p,"amounts")
		choose(p,"split","objection")
		choose(p,"guest"..best,"clause")
		choose(p,clause=="rate" and "review" or "rate","future")
		choose(p,"clause")
	end
	local projection = choose(p,clause,"future")
	local figure = clause == "rate" and costs[tonumber(d.first)] or future[tonumber(d.first)]
	assert(projection:find("get " .. figure .. " credits",1,true))
	local copy = choose(p,"confirm")
	assert(copy:find(Ledger.charges(bill),1,true) and copy:find(Ledger.payments(d),1,true))
	assert(copy:find(Ledger.closing(clause),1,true))
	return pair, copy
end

local function finish(p,d,pair,clause,copy,checks)
	if checks then
		reload(p)
		assert(open(p,"leth","confirm") == copy)
		reject(p,"viro","sign")
	end
	choose(p,"sign","signed")
	assert(p.claims.signed == pair .. ":" .. clause)
	if checks then
		reject(p,"leth","sign")
		reload(p)
		open(p,"bessa","sealed")
		reject(p,"bessa","leave")
		assert(choose(p,"bill") == copy)
		open(p,"leth","signed")
		reject(p,"leth","seals")
	end
	assert(choose(p,"reply"):find(Ledger.claims[d.first][clause],1,true))
	choose(p,"note")
	assert(p.wp[route][3]:find("Nim"))
	open(p,"nim","theater")
	if checks then choose(p,"old_joke","theater") end
	assert(choose(p,"joke"):find(Ledger.claims[d.first].interruption,1,true))
	choose(p,"lamp")
	if checks then
		p.bag.full = true
		choose(p,"award","full")
		p.bag.full,p.bag.fail = false,true
		open(p,"nim","lamp")
		choose(p,"award","full")
		assert(#p.bag == 0 and p.claims.stage == "lamp")
		p.bag.fail = false
		reload(p)
		open(p,"nim","lamp")
	end
	local stale = p.last
	choose(p,"award")
	p.last = stale
	reject(p,"nim","award")
	if checks then reload(p) end
	assert(p.claims.stage=="done" and #p.bag==1 and not p.wp[route])
	assert(p.bag[1].label=="The Clerk's Lamp" and p.bag[1].path:find("frn_all_lamp_desk_s01_lit.iff",1,true))
	for _, key in ipairs(keys) do assert(p.book[key].done and not next(p.book[key].live)) end
	for i=1,6 do
		assert((p.book[keys[3]].past[i] or false) == (d.losses[tostring(i)] ~= nil))
		assert((p.book[keys[5]].past[i] or false) == (codes[i] == pair))
	end
	assert((p.book[route].past[3] or false) == (clause=="rate"))
	assert((p.book[route].past[4] or false) == (clause=="review"))
	open(p,"leth","done")
	assert(choose(p,"bill")==copy)
	if checks then
		for _, role in ipairs({"bessa","oran","nim","meda"}) do open(p,role,"done") end
		f.open(p,"della","berth_done")
		assert(f.click(p,"desk_start"):find("Sheet 1"))
		f.click(p,"desk_queue")
		assert(p.last.options[1][2]=="desk_brief"..d.first)
		f.open(p,"jann","berth_done")
		assert(f.click(p,"berth_copy"):find(d.order.list,1,true))
	end
	assert(p.berth.signed==d.code and p.berth.notice==d.notice and p.berth.petitioner==d.first and p.berth.evidence==d.history)
	f.preserved(p)
end

local a = f.new()
ChandrilaClaims:playerLoggedIn(a)
f.open(a,"leth","idle_leth")
reject(a,"leth","petition")
a = player("ten_public","bessa:25","4","2")
a.berth.stage = "chair"
f.open(a,"leth","berth_sealed")
reject(a,"leth","petition")
a.berth.stage = "done"
a.berth.petitioner = nil
open(a,"leth","recover")
assert(choose(a,"compare"):find("Guild candidate"))
choose(a,"adopt","petition")
assert(not a.berth.petitioner)
open(a,"viro","help")
choose(a,"withdraw")
choose(a,"leave")
a.berth.candidate = nil
open(a,"leth","recover")
choose(a,"compare","missing")
assert(not next(a.claims))
a.berth.petitioner, a.berth.candidate = "2","2"
open(a,"leth","start")
for key,value in pairs({zone="naboo",cell=0,distance=7,dead=true,combat=true,incap=true,offline=true}) do
	a[key]=value
	reject(a,"leth","petition")
	a[key]=nil
	a.cell=f.contacts.leth.cell
end
local originalID = f.contacts.leth.id
f.contacts.leth.id = -1
reject(a,"leth","petition")
f.contacts.leth.id = originalID
local da = verify(a,true,true)
draft(a,da,"0","1","rate",true)
choose(a,"seals")
draft(a,da,"2","1","review",false)
open(a,"viro","help")
reject(a,"viro","leave")
choose(a,"mark")
open(a,"viro","help")
choose(a,"withdraw")
choose(a,"later")
open(a,"bessa","help")
choose(a,"withdraw")
choose(a,"leave")
assert(not next(a.claims) and not a.wp[route])
for _, key in ipairs(keys) do assert(not a.book[key]) end
f.preserved(a)

local b = player("reader_deal","oran:00","3","1")
da = verify(a,true,false)
local db = verify(b,true,true)
local pa, ca = draft(a,da,"1","2","rate",true)
local pb, cb = draft(b,db,"0","0","review",true)
assert(ca:find("Bessa 92, Oran 56") and cb:find("Hanna 144"))
assert(#f.screens.claims_files.options==1 and #f.screens.claims_objection.options==1)
finish(b,db,pb,"review",cb,true)
finish(a,da,pa,"rate",ca,true)
assert(a.claims.signed~=b.claims.signed and a.claims.record~=b.claims.record)

local cases, runs = 0, 0
for _, captain in ipairs({"bessa","oran"}) do
	for _, pair in ipairs({"00","14","15","16","24","25","26","34","35","36"}) do
		local code = captain .. ":" .. pair
		local m = Board.manifest(code)
		for _, history in ipairs(stages) do
			for named in pairs(m.delayed) do
				for first in pairs(m.delayed) do
					cases = cases+1
					for _, seals in ipairs(codes) do
						for _, clause in ipairs({"review","rate"}) do
							local p = player(history,code,named,first)
							local checks = runs%137==0
							local d = verify(p,checks,runs%2==0)
							local a1,b1 = seals:sub(1,1),seals:sub(2)
							if runs%2==0 then a1,b1 = b1,a1 end
							local finding, copy = draft(p,d,a1,b1,clause,checks)
							finish(p,d,finding,clause,copy,checks)
							runs=runs+1
						end
					end
				end
			end
		end
	end
end
assert(cases==1080 and runs==12960)
print("With the City's Compliments passed: 1080 handoffs, 12960 complete paths, six findings, two clauses, race coexistence, recovery, withdrawal and one lamp")
