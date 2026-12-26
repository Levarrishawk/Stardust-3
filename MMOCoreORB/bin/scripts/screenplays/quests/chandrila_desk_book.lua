-- A single bounded record keeps the work in progress, totals and the most
-- recent receipt per trade. Della never edits either signed hearing.
local Ledger = require("screenplays.quests.chandrila_claims_ledger")
local cases = require("screenplays.quests.chandrila_desk_cases")
local Book = {}
local name = "ChandrilaDesk"
local sheetFee = 0
for _, trade in ipairs(cases) do sheetFee = sheetFee + trade.fee end

function Book.eligible(p)
	return readScreenPlayData(p, "ChandrilaClaims", "stage") == "done"
end

function Book.closed(b, id)
	local receipt = b.receipts[id]
	return receipt and receipt.sheet == b.sheet
end

function Book.totals(b)
	local count, fees = (b.sheet - 1) * #cases, (b.sheet - 1) * sheetFee
	for id, trade in ipairs(cases) do
		if Book.closed(b, id) then count, fees = count + 1, fees + trade.fee end
	end
	return count, fees
end

function Book.number(b, id, sheet)
	local first = tonumber(b.trial.first)
	local offset = id == first and 0 or (id < first and id or id - 1)
	return 47 + ((sheet or b.sheet) - 1) * #cases + offset
end

function Book.visit(sheet)
	return (sheet - 1) % 2 + 1
end

function Book.price(b)
	local key = tostring(b.id)
	local file = cases[b.id].files[Book.visit(b.sheet)]
	local rate = b.trial.losses[key]
	local fixed = b.clause == "rate" and file.kind == "same" and rate ~= nil
	local amount = fixed and rate or file.loss
	-- Reuse the two signed seals on just this booking. Even two seals
	-- reaching one seller never pay out a second copy of the award.
	local bill = Ledger.assess({ids = {key}, priority = b.trial.priority, losses = {[key] = amount}}, b.seals)
	return {file = file, rate = rate, fixed = fixed, amount = amount, due = bill.due}
end

local function pack(b)
	local values = {b.source, b.seals .. ":" .. b.clause, b.sheet, b.total, b.plant, b.id, b.step, b.favor}
	for id = 1, #cases do
		local r = b.receipts[id]
		values[8 + id] = r and table.concat({r.sheet, r.amount, r.due[1], r.due[2], r.due[3], r.favor}, ":") or "-"
	end
	return table.concat(values, ";")
end

function Book.save(p, b)
	writeScreenPlayData(p, name, "book", pack(b))
end

local function receipt(line, sheet)
	local n, amount, city, pilot, grower, favor = line:match("^(%d+):(%d+):(%d+):(%d+):(%d+):([12])$")
	if not n or tonumber(n) < 1 or (tonumber(n) ~= sheet and tonumber(n) ~= sheet - 1) then return end
	if tonumber(amount) ~= tonumber(city) + tonumber(pilot) + tonumber(grower) then return end
	return {sheet = tonumber(n), amount = tonumber(amount), favor = tonumber(favor),
		due = {tonumber(city), tonumber(pilot), tonumber(grower)}}
end

function Book.read(p)
	if not Book.eligible(p) then return end
	local source = readScreenPlayData(p, "ChandrilaClaims", "record") or ""
	local signed = readScreenPlayData(p, "ChandrilaClaims", "signed") or ""
	local order = Ledger.unpack(source)
	local seals, clause = signed:match("^(%d%d):(%a+)$")
	if not order or not Ledger.findings[seals] or not Ledger.closing(clause) then return end
	local b = {trial = order, seals = seals, clause = clause, source = source, receipts = {},
		sheet = 1, total = 0, plant = 0, id = 0, step = 0, favor = 0}
	local raw = readScreenPlayData(p, name, "book") or ""
	if raw == "" then return b end
	local fields = {}
	for part in raw:gmatch("[^;]+") do table.insert(fields, part) end
	if #fields ~= 8 + #cases or fields[1] ~= source or fields[2] ~= signed then return end
	for i, key in ipairs({"sheet", "total", "plant", "id", "step", "favor"}) do
		local value = fields[i + 2]
		if not value:match("^%d+$") or #value > 15 then return end
		b[key] = tonumber(value)
	end
	if b.sheet < 1 or b.sheet > 1000000000 or b.plant > 1 or (b.sheet == 1 and b.plant == 1)
			or b.step > 4 or b.id > #cases or (b.id == 0) ~= (b.step == 0)
			or b.favor > 2 or (b.step == 4) ~= (b.favor > 0) then return end
	for id = 1, #cases do
		local entry = fields[8 + id]
		if entry ~= "-" or b.sheet > 1 then
			b.receipts[id] = receipt(entry, b.sheet)
			if not b.receipts[id] then return end
		end
	end
	if Book.closed(b, b.id) or Book.totals(b) == b.sheet * #cases or pack(b) ~= raw then return end
	return b
end

function Book.clear(b)
	b.id, b.step, b.favor = 0, 0, 0
end

function Book.file(p, b)
	if b.step ~= 4 or Book.closed(b, b.id) then return end
	local price, id = Book.price(b), b.id
	b.receipts[id] = {sheet = b.sheet, amount = price.amount, due = price.due, favor = b.favor}
	b.total = b.total + price.amount
	Book.clear(b)
	if Book.totals(b) == b.sheet * #cases then b.sheet = b.sheet + 1 end
	-- Retire this ticket before the bank notification or any new screen.
	Book.save(p, b)
	CreatureObject(p):addBankCredits(cases[id].fee, true)
	return price
end

return Book
