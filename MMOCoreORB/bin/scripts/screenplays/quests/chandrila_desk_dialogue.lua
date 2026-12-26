local Ledger = require("screenplays.quests.chandrila_claims_ledger")
local Book = require("screenplays.quests.chandrila_desk_book")
local cases = require("screenplays.quests.chandrila_desk_cases")
local chapters = require("screenplays.quests.chandrila_desk_journal").chapters
local Pages = {}
local spokespeople = {"Meda Tir", "Bessa Rul", "Oran Liss"}
local concerns = {
	"I'll have to account for every credit taken from the arrivals roof.",
	"The winter crews want to know how many extra runs we can still afford.",
	"I've got the cold room on a weekly hire. I need to know what I can renew."
}

local function charges(due)
	if due[1] + due[2] + due[3] == 0 then return "No new charge to the berth account." end
	return "Hanna " .. due[1] .. ", Bessa " .. due[2] .. ", Oran " .. due[3] .. "."
end

local function objection(b, file)
	local payer = {["0"] = 1, ["1"] = b.trial.priority, ["2"] = Ledger.seller(b.id)}
	local a, z = payer[b.seals:sub(1, 1)], payer[b.seals:sub(2)]
	if a == z then return spokespeople[a] .. ": " .. concerns[a] .. " " .. file.objection end
	return spokespeople[a] .. ": " .. file.objection .. " / " .. spokespeople[z] .. ": " .. concerns[z]
end

local function terms(b)
	local rates = {}
	for _, key in ipairs(b.trial.ids) do
		table.insert(rates, b.trial.order.delayed[key][1] .. " " .. b.trial.losses[key])
	end
	local source = {["0"] = "Hanna", ["1"] = "the priority holder", ["2"] = "the original seller"}
	local a, z = source[b.seals:sub(1, 1)], source[b.seals:sub(2)]
	local split = a == z and "Both halves charged to " .. a or "Half each to " .. a .. " and " .. z
	return Ledger.findings[b.seals] .. ". " .. split ..
		". " .. b.trial.order.first .. " has first call. Four return fares protected. " ..
		(b.clause == "rate" and "Rates: " .. table.concat(rates, ", ") .. ". Other expenses go to review."
			or "Review each loss on its receipts. No advance from Cala.")
end

function Pages.answer(id, price)
	local file = price.file
	local line = file.reply
	if price.fixed then
		-- The quoted differences are specific to the original trial amounts.
		line = price.rate == Ledger.claims[tostring(id)].loss and file.rate or "I'll take the amount on the signed sheet."
	end
	return file.voice .. ": " .. line
end

function Pages.receipt(b, id)
	local r = b.receipts[id]
	return "No. " .. Book.number(b, id, r.sheet) .. ". " .. chapters[id].title .. ". Award " .. r.amount .. " credits. " ..
		charges(r.due) .. " Clerk's fee " .. cases[id].fee .. ". " .. cases[id].favors[r.favor][2]
end

local function rule(b, add, hint)
	local price = Book.price(b)
	local file, rate = price.file, price.rate
	local basis = b.clause == "review" and "Review each expense." or not rate and "Outside the trial list. Review each expense."
		or "A repeat of the original loss pays " .. rate .. ". Review other expenses."
	local choices = {
		{"Pay the trial rate of " .. (rate or Ledger.claims[tostring(b.id)].loss) .. " credits.", "rate"},
		{file.reason .. (file.kind == "closed" and "." or " - allow " .. file.loss .. " credits."), "review"},
		{file.trap .. ".", "trap"}
	}
	for n = 0, 2 do
		local option = choices[(b.id + 2 * (Book.visit(b.sheet) - 1) + n) % 3 + 1]
		add(option[1], option[2])
	end
	add("Hear the objection.", "object")
	add("Read the signed terms.", "terms")
	add("Hand back this ticket.", "withdraw")
	return (hint or file.proof) .. " " .. basis
end

local function account(b)
	local price = Book.price(b)
	local kind = price.fixed and "Seasonal rate" or price.file.kind == "closed" and "No new payment" or "Individual review"
	return kind .. ". Verified expense " .. price.file.loss .. ". Award " .. price.amount .. " credits. " .. charges(price.due)
end

-- Every option is appended to the character's private screen.
function Pages.show(p, conv, page, b, note)
	local copy = LuaConversationScreen(conv:getScreen("desk_" .. page)):cloneScreen()
	local view = LuaConversationScreen(copy)
	view:removeAllOptions()
	local function add(label, link) view:addOption(label, "desk_" .. link) end
	local function finish(line)
		add("I'll come back.", "later")
		view:setCustomDialogText(line)
		return copy
	end
	local count, fees = Book.totals(b)
	local visit = Book.visit(b.sheet)
	if page == "start" then
		local intro = "Sheet " .. b.sheet .. ". " .. count % 6 .. " of 6 filed. "
		if b.id == 0 then
			add("Show me the open tickets.", "queue")
			intro = intro .. (b.sheet == 1 and count == 0 and cases[tonumber(b.trial.first)].opening
				or "They can keep their place in line and still go to work. Take any open ticket.")
		else
			add(b.step == 1 and "Mark my witness." or "Resume my case.", b.step == 1 and "mark" or "resume")
			add("Hand back this ticket.", "withdraw")
			intro = intro .. chapters[b.id].title .. ". " .. chapters[b.id].tasks[b.step + 1][4]
		end
		if b.sheet > 1 and b.plant == 0 then add("Who left the plant for Forty-Seven?", "plant") end
		add("Read the desk log.", "log")
		add("Read the signed terms.", "terms")
		return finish(intro)
	elseif page == "terms" then
		add("Back to the window.", "start")
		return finish(terms(b))
	elseif page == "queue" or page == "log" then
		local function ticket(id)
			if page == "log" then
				if b.receipts[id] then add(chapters[id].title .. " - " .. b.receipts[id].amount .. " awarded.", "read" .. id) end
			elseif not Book.closed(b, id) then
				add(Book.number(b, id) .. ". " .. chapters[id].title .. " (" .. cases[id].fee .. " cr)", "brief" .. id)
			end
		end
		local first = tonumber(b.trial.first)
		ticket(first)
		for id = 1, #cases do if id ~= first then ticket(id) end end
		add("Back to the window.", "start")
		if page == "log" then
			return finish(count .. " tickets filed. Awards " .. b.total .. ". Fees deposited " .. fees .. ". Latest receipt for each trade:")
		end
		return finish("Sheet " .. b.sheet .. ". The first time on the slip is when they arrived. You can see them in any order.")
	end
	local id = tonumber(page:match("(%d)$")) or b.id
	local trade = cases[id]
	local file = trade and trade.files[visit]
	if page:match("^read") then
		add("Read another receipt.", "log")
		return finish(Pages.receipt(b, id))
	elseif page:match("^brief") then
		add("Take number " .. Book.number(b, id) .. ".", "take" .. id)
		add("Look at the other tickets.", "queue")
		local prior = b.receipts[id]
		if prior then CreatureObject(p):sendSystemMessage(trade.favors[prior.favor][3]) end
		return finish(file.voice .. ": " .. file.words .. " / Della: " .. file.dispute .. " " .. chapters[id].tasks[2][4])
	elseif page:match("^visit") then
		local proof, lead = {file.ask .. ".", "proof"}, {file.decoy .. ".", "lead"}
		if (id + visit) % 2 == 0 then proof, lead = lead, proof end
		add(proof[1], proof[2])
		add(lead[1], lead[2])
		return finish(note or file.dispute .. " What should we check?")
	elseif page == "withdraw" then
		add("Return this ticket without a fee.", "leave")
		add("Keep my place.", "start")
		return finish("Same number. Same evidence. I'll put it back in the tray until someone takes it.")
	elseif page == "rule" then
		return finish(rule(b, add, note))
	elseif page == "object" then
		add("Check the evidence again.", "resume")
		return finish(objection(b, file))
	elseif page == "favor" then
		for i, favor in ipairs(trade.favors) do add(favor[1] .. ".", "favor" .. i) end
		add("Hand back this ticket.", "withdraw")
		return finish(account(b) .. " I'll take the window back in ten minutes. Time for one favor.")
	elseif page == "file" then
		add("File this answer. Collect " .. trade.fee .. " credits.", "file" .. id)
		add("Change the favor.", "revise")
		add("Hand back this ticket.", "withdraw")
		return finish(account(b) .. " " .. trade.favors[b.favor][1] .. ". Ready to file?")
	elseif page == "plant" then
		add("Accept the Window Plant.", "collect")
		add("Back to the window.", "start")
		return finish("Hold for Forty-Seven. Of course they came back. Took the plant home. This one's yours. It took root while we were waiting.")
	end
	return conv:getScreen("away")
end

return Pages
