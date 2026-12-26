-- From the Stardust-3 root with Lua 5.3. Drive real screens, session
-- option indices and journal operations, using independent award totals.
local f = dofile("MMOCoreORB/bin/scripts/screenplays/tests/chandrila_hearing_fixture.lua")
local Board = require("screenplays.quests.chandrila_berth_board")
local Ledger = require("screenplays.quests.chandrila_claims_ledger")
local Book = require("screenplays.quests.chandrila_desk_book")
local route = "quest/chandrila_desk_whistle"
local cases = require("screenplays.quests.chandrila_desk_cases")
local keys = {"whistle", "key", "encore", "whites", "ribbon", "ladder"}
for i, suffix in ipairs(keys) do keys[i] = "quest/chandrila_desk_" .. suffix end
local witnesses = {"jann","kesh","nim","oran","meda","viro"}
local voices = {"Meda Tir","Bessa Rul","Oran Liss"}
local fees = {150,150,250,150,250,250}
local losses = {{56,48,52,64,40,24},{0,20,68,0,16,44}}
local history = "reader_deal"
local function player(code, first, marks, clause)
	local p = f.new()
	local m = Board.manifest(code)
	local trial = assert(Ledger.open(history,code,first,first))
	p.floor = {stage="done",rule="reader",terms="deal"}
	p.berth = {stage="done",evidence=history,signed=code,settlement=m.key,notice=first,petitioner=first}
	p.claims = {stage="done",record=Ledger.pack(trial),signed=marks..":"..clause,checked=table.concat(trial.ids)}
	p.bank = 0
	p.wp["quest/chandrila_claims_full"] = true
	return p,trial
end
local function open(p, role)
	f.open(p,role or "della", (role=="oran" or role=="meda" or role=="nim") and "claims_done" or "berth_done")
end
local function choose(p, id, expect) return f.click(p,"desk_"..id,"desk_"..(expect or id)) end
local function desk(p)
	open(p)
	return choose(p,"start")
end
local function has(p, action)
	for _, opt in ipairs(p.last.options) do if opt[2]=="desk_"..action then return true end end
	return false
end
local function reject(p,role,action)
	local bank, book, bag = p.bank, p.desk, #p.bag
	f.reject(p,role,"desk_"..action)
	assert(bank==p.bank and book==p.desk and bag==#p.bag)
end
local function reload(p)
	local b = assert(Book.read(p))
	local n, bank, saved = p.notices, p.bank, p.desk
	p.last,p.npc,p.wp[route] = nil,nil,nil
	for _, k in ipairs(keys) do p.book[k]=nil end
	ChandrilaDesk:playerLoggedIn(p)
	ChandrilaDesk:playerLoggedIn(p)
	assert(n==p.notices and saved==p.desk and bank==p.bank)
	assert((p.wp[route]~=nil)==(b.id>0))
	for id,k in ipairs(keys) do
		if b.id == id then
			assert(p.book[k].live[b.step] and not p.book[k].done)
			for n=0,b.step-1 do assert(p.book[k].past[n]) end
		elseif b.receipts[id] then
			assert(p.book[k].done)
			for n=0,4 do assert(p.book[k].past[n]) end
		else assert(not p.book[k]) end
	end
	assert(p.wp["quest/chandrila_claims_full"])
	f.preserved(p)
end

local function take(p,id,checks)
	desk(p)
	choose(p,"queue")
	choose(p,"brief"..id)
	if checks then reject(p,"della","take"..(id%6+1)) end
	choose(p,"take"..id,"taken")
	assert(p.book[keys[id]].live[1] and p.book[keys[id]].past[0])
	if checks then
		reload(p)
		desk(p)
		choose(p,"mark","taken")
		assert(p.wp[route][3]:lower():find(witnesses[id]))
	end
end
local function prove(p,id,checks)
	local role=witnesses[id]
	open(p,role)
	choose(p,"visit"..id)
	if checks then
		reject(p,"della","proof")
		choose(p,"lead","visit"..id)
	end
	local text=choose(p,"proof")
	assert(text:find("Take this copy"))
	assert(p.wp[route][3]:find("Della") and p.book[keys[id]].live[2])
	desk(p)
	choose(p,"resume","rule")
end
local function favor(p,id,fixed,payer,checks)
	if checks then
		choose(p,"terms")
		choose(p,"start")
		choose(p,"resume","rule")
		local objection = choose(p,"object")
		for i,who in ipairs(voices) do assert((objection:find(who,1,true)~=nil)==(payer[i]==true)) end
		choose(p,"resume","rule")
		choose(p,"trap","rule")
		choose(p,fixed and "review" or "rate","rule")
		assert(Book.read(p).step==2)
		reload(p)
		desk(p)
		choose(p,"resume","rule")
	end
	local result = choose(p,fixed and "rate" or "review","favor")
	assert(p.book[keys[id]].live[3])
	if checks then
		reload(p)
		desk(p)
		choose(p,"resume","favor")
		choose(p,"favor2","file")
		choose(p,"revise","favor")
		assert(p.book[keys[id]].live[3] and not p.book[keys[id]].live[4] and not p.book[keys[id]].past[3])
	end
	return result
end
local function file(p,id,choice,amount,due,checks)
	local was=p.bank
	local line=choose(p,"favor"..choice,"file")
	assert(line:find("Award "..amount.." credits"))
	if checks then
		reload(p)
		desk(p)
		assert(choose(p,"resume","file")==line)
		reject(p,witnesses[id],"file"..id)
	end
	local stale=p.last
	local reply=choose(p,"file"..id,"filed")
	p.last=stale
	reject(p,"della","file"..id)
	assert(p.bank==was+fees[id] and not p.wp[route])
	assert(p.book[keys[id]].done and not next(p.book[keys[id]].live))
	for n=0,4 do assert(p.book[keys[id]].past[n]) end
	local b=assert(Book.read(p))
	local r=b.receipts[id]
	assert(r.amount==amount and r.favor==choice)
	for i=1,3 do assert(r.due[i]==due[i]) end
	assert(b.id==0 and b.step==0)
	if checks then
		reload(p)
		desk(p)
		choose(p,"log")
		local receipt=choose(p,"read"..id)
		assert(receipt:find("Award "..amount.." credits") and p.bank==was+fees[id])
		if Book.closed(b,id) then
			desk(p)
			choose(p,"queue")
			assert(not has(p,"brief"..id))
		end
	end
	return reply
end

local function handBack(p,id,prior)
	desk(p)
	choose(p,"withdraw")
	choose(p,"start")
	choose(p,"withdraw")
	local paid=p.bank
	choose(p,"leave")
	assert(Book.read(p).id==0 and p.bank==paid and not p.wp[route])
	if prior then assert(p.book[keys[id]].done)
	else assert(not p.book[keys[id]]) end
	reload(p)
end
local function plant(p)
	local before=Book.read(p)
	desk(p)
	choose(p,"plant")
	p.bag.full=true
	choose(p,"collect","full")
	p.bag.full,p.bag.fail=false,true
	desk(p)
	choose(p,"plant")
	choose(p,"collect","full")
	assert(#p.bag==0 and Book.read(p).plant==0)
	p.bag.fail=false
	reload(p)
	desk(p)
	choose(p,"plant")
	local stale=p.last
	choose(p,"collect","collected")
	assert(#p.bag==1 and p.bag[1].label=="The Window Plant" and p.bag[1].path:find("frn_all_potted_plants_sml_s01.iff",1,true))
	p.last=stale
	reject(p,"della","collect")
	reload(p)
	desk(p)
	assert(not has(p,"plant") and Book.read(p).plant==1)
	assert(Book.read(p).step==before.step and Book.read(p).id==before.id)
end

local a=player("bessa:25","2","12","rate")
a.claims.stage="lamp"
f.open(a,"della","claims_sealed")
assert(not has(a,"start"))
reject(a,"della","start")
a.claims.stage="done"
local signed=a.claims.signed
a.claims.signed="20:rate"
open(a)
choose(a,"start","hold")
a.claims.signed=signed
desk(a)
for k,v in pairs({zone="naboo",cell=0,distance=7,dead=true,combat=true,incap=true,offline=true}) do
	a[k]=v
	reject(a,"della","queue")
	a[k]=nil
	a.cell=f.contacts.della.cell
end
local slot=f.contacts.della.id
f.contacts.della.id=-1
reject(a,"della","queue")
f.contacts.della.id=slot
assert(not has(a,"plant"))
take(a,2,true)
handBack(a,2,false)
local b=player("oran:00","3","00","review")
take(a,2,false)
take(b,3,false)
open(a,"nim")
assert(not has(a,"visit3"))
prove(a,2,true)
prove(b,3,true)
assert(favor(a,2,true,{[2]=true},true):find("Award 36 credits"))
assert(favor(b,3,false,{true},true):find("Award 52 credits"))
file(b,3,2,52,{52,0,0},true)
file(a,2,1,36,{0,36,0},true)
assert(#f.screens.desk_queue.options==1 and #f.screens.berth_done.options==3)
assert(a.bank==150 and b.bank==250 and a.desk~=b.desk)
local valid=a.desk
a.desk=valid.."!"
assert(not Book.read(a))
open(a)
choose(a,"start","hold")
a.desk=valid
a.claims.signed="00:review"
assert(not Book.read(a))
a.claims.signed=signed
assert(Book.read(a))
local saved,trial=player("bessa:25","2","12","rate")
trial.losses["2"]=42
saved.claims.record=Ledger.pack(trial)
take(saved,2,false)
prove(saved,2,false)
assert(favor(saved,2,true,{},false):find("Award 42 credits"))
file(saved,2,1,42,{0,42,0},true)

local runs,orders=0,0
for _, captain in ipairs({"bessa","oran"}) do
	for _, pair in ipairs({"00","14","15","16","24","25","26","34","35","36"}) do
		local code=captain..":"..pair
		local m=Board.manifest(code)
		for first in pairs(m.delayed) do
			for _, marks in ipairs({"00","01","02","11","12","22"}) do
				for _, clause in ipairs({"review","rate"}) do
					local p=player(code,first,marks,clause)
					local source=p.claims.record
					orders=orders+1
					local total=0
					desk(p)
					choose(p,"queue")
					assert(p.last.options[1][2]=="desk_brief"..first)
					for sheet=1,2 do
						for index=1,6 do
							local id=(index+orders-1)%6+1
							local fixed=clause=="rate" and m.delayed[tostring(id)]~=nil and (sheet==1 or id==3 or id==6)
							local amount=fixed and ({48,36,60,80,24,32})[id] or losses[sheet][id]
							local due,payer={0,0,0},{}
							for seal in marks:gmatch(".") do
								local party=seal=="0" and 1 or seal=="1" and (captain=="bessa" and 2 or 3) or (id<=3 and 2 or 3)
								due[party]=due[party]+amount/2
								payer[party]=true
							end
							local checks=orders%17==1
							if sheet==2 and index==1 and checks then
								take(p,id,true)
								prove(p,id,false)
								favor(p,id,fixed,payer,true)
								choose(p,"favor1","file")
								handBack(p,id,true)
								if orders==1 then
									take(p,id,false)
									plant(p)
									handBack(p,id,true)
								end
							end
							p.messages=""
							take(p,id,checks)
							if sheet==2 then
								assert(p.messages:find(cases[id].favors[1][3],1,true))
							end
							prove(p,id,checks)
							favor(p,id,fixed,payer,true)
							local answer=file(p,id,sheet,amount,due,checks)
							local doc=cases[id].files[sheet]
							assert(answer:find(fixed and doc.rate or doc.reply,1,true))
							runs,total=runs+1,total+amount
							local ledger=assert(Book.read(p))
							local count,earned=Book.totals(ledger)
							assert(count==(sheet-1)*6+index and earned==p.bank and ledger.total==total)
							assert(p.claims.record==source and p.claims.signed==marks..":"..clause and p.berth.signed==code)
						end
						assert(p.bank==sheet*1200 and Book.read(p).sheet==sheet+1)
						if orders==2 and sheet==2 then plant(p) end
					end
					reload(p)
					assert(Book.read(p).sheet==3 and p.bank==2400)
					if orders==1 then
						take(p,1,true)
						assert(Book.price(Book.read(p)).file==cases[1].files[1])
						handBack(p,1,true)
						assert(#p.bag==1)
					end
				end
			end
		end
	end
end
assert(orders==720 and runs==8640)
print("In the Order Received passed: 720 rulings, 8640 tickets, 2 sheets, verified payers, relogs, transfers, fees, stale clicks and one plant.")
