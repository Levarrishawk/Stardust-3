local Ledger = require("screenplays.quests.chandrila_claims_ledger")
local Pages = require("screenplays.quests.chandrila_claims_dialogue")
local Journal = require("screenplays.quests.chandrila_claims_journal")
local Debate = require("screenplays.quests.chandrila_floor_ballots")
local name = "ChandrilaClaims"
ChandrilaClaims = ScreenPlay:new {numberOfActs = 1, screenplayName = name}
registerScreenPlay(name, false)

local function get(p, key)
	return readScreenPlayData(p, name, key) or ""
end

local function put(p, key, value)
	writeScreenPlayData(p, name, key, value)
end

local function prior(p, key)
	return readScreenPlayData(p, "ChandrilaBerth", key) or ""
end

local function tell(p, line)
	CreatureObject(p):sendSystemMessage(line)
end

-- Leth can reconstruct a faded copy from the retained captain, pair and
-- explicitly selected candidate. Never invent a witness or edit the two
-- original hearings. A conflict between two valid claimants stays on hold.
local function originals(p)
	local history = readScreenPlayData(p, "ChandrilaFloor", "rule") .. "_" .. readScreenPlayData(p, "ChandrilaFloor", "terms")
	local signed, notice, first = prior(p, "signed"), prior(p, "notice"), prior(p, "petitioner")
	local d = Ledger.open(history, signed, notice, first)
	if d and d.order.key == prior(p, "settlement") and history == prior(p, "evidence") then return d, true end
	if not d then
		local code = prior(p, "captain") .. ":" .. prior(p, "pair")
		if signed ~= "" and signed ~= code then return end
		local candidate = prior(p, "candidate")
		if first ~= "" and first ~= candidate then return end
		d = Ledger.open(history, code, notice, candidate)
	end
	if not d or (prior(p, "settlement") ~= "" and d.order.key ~= prior(p, "settlement")) then return end
	return d, false
end

local function current(p)
	local stage = get(p, "stage")
	if stage == "" then return originals(p) end
	local d = Ledger.unpack(get(p, "record"))
	if not d or not Journal.objective(stage) then return end
	d.stage, d.current, d.checked = stage, get(p, "current"), get(p, "checked")
	d.draft = get(p, "draft")
	local signed = get(p, "signed")
	if signed ~= "" then
		d.seals, d.clause = signed:match("^(%d%d):(%a+)$")
		if not Ledger.findings[d.seals] or not Ledger.closing(d.clause) then return end
		d.final = true
	else
		d.seals, d.clause = d.draft, get(p, "clause")
	end
	if (Journal.objective(stage).chapter == 6) ~= (d.final == true) then return end
	if stage == "slip" and not d.losses[d.current] then return end
	if stage == "second" and not d.draft:match("^[012]$") then return end
	if Journal.objective(stage).chapter == 5 and stage ~= "seals" and stage ~= "second" and not Ledger.findings[d.seals] then return end
	if (stage == "future" or stage == "confirm") and not Ledger.closing(d.clause) then return end
	return d, true
end

local function advance(p, stage)
	local old = Journal.objective(get(p, "stage"))
	put(p, "stage", stage)
	local d = current(p)
	Journal.sync(p, stage, d, true, old)
	return d
end

function ChandrilaClaims:playerLoggedIn(p)
	if not p or not SceneObject(p):isPlayerCreature() or not CreatureObject(p):getPlayerObject() or get(p, "stage") == "" then return end
	local d = current(p)
	if d then Journal.sync(p, d.stage, d, false) end
end

local participants = {leth = true, viro = true, jann = true, meda = true, nim = true, della = true, oran = true, bessa = true}
function ChandrilaClaims:greeting(p, role)
	if not participants[role] or prior(p, "stage") ~= "done" then return end
	local stage = get(p, "stage")
	if stage == "" then
		if role ~= "leth" then return end
		local _, ready = originals(p)
		return ready and "claims_start" or "claims_recover"
	end
	if stage == "done" and (role == "viro" or role == "della" or role == "jann") then return end
	local d = current(p)
	if not d then return "claims_missing" end
	if stage == "done" then return "claims_done" end
	if role == Journal.objective(stage).site then
		return "claims_" .. (stage == "access" and d.history or stage)
	end
	return d.final and "claims_sealed" or "claims_help"
end

-- Use Cala's own validated conversation. Choosing the race simply reopens
-- her ordinary screen, even if a race recommendation is already pending.
function ChandrilaClaims:atCala(p)
	return get(p, "stage") == "advance" and prior(p, "stage") == "done" and current(p) ~= nil
end

local function withdraw(p)
	for _, key in ipairs({"stage", "record", "checked", "current", "draft", "clause"}) do
		deleteScreenPlayData(p, name, key)
	end
	Journal.withdraw(p)
end

local function complete(d)
	for _, id in ipairs(d.ids) do
		if not d.checked:find(id, 1, true) then return false end
	end
	return true
end

local marks = {city = "0", priority = "1", booking = "2"}
local nextStep = {carry = "light", boat = "advance", restore = "files", packet = "seller", estimate = "seals", note = "theater"}
function ChandrilaClaims:handle(p, role, page, action, conv, selected, racePage)
	local function away() return conv:getScreen("away") end
	local function show(id) return conv:getScreen("claims_" .. id) end
	if not page:match("^claims_") or not action:match("^claims_") then return away() end
	page, action = page:sub(8), action:sub(8)
	local d, ready = current(p)
	local function display(id, text)
		local screen = show(id)
		local line = text or Pages.text(p, role, id, d)
		if not line then return screen end
		local copy = LuaConversationScreen(screen):cloneScreen()
		local view = LuaConversationScreen(copy)
		view:setCustomDialogText(line)
		Pages.options(view, id, d)
		if id == "done" and ChandrilaDesk then ChandrilaDesk:offer(p, role, view) end
		return copy
	end
	if page == "missing" then return show("missing") end
	if action == page then return display(page) end

	local session = CreatureObject(p):getConversationSession()
	local last = session and LuaConversationSession(session):getLastConversationScreen()
	if not last or not selected or selected < 0 then return away() end
	local previous = LuaConversationScreen(last)
	local previousID = previous:getScreenID()
	if page == "help" and previousID == "claims_withdraw" then page = "withdraw" end
	if page == "business" and previousID == "claims_advance" then page = "advance" end
	if page == "recover" and previousID == "claims_compare" then page = "compare" end
	if previousID ~= "claims_" .. page or selected >= previous:getOptionCount()
			or previous:getOptionLink(selected) ~= "claims_" .. action then return away() end

	if action == "later" or action == "withdraw" then return show(action) end
	if action == "compare" then return d and display("compare") or show("missing") end
	if not d then return away() end
	if action == "race" and role == "cala" and racePage then return conv:getScreen(racePage) end
	if action == "advance" then return display(action) end
	if action == "again" or action == "gift" then
		return display("advance", action == "again" and "They'd have half too much and I'd still be out of pocket. Try again."
			or "Do I get a vote on my donation? I need the sailing reserve back.")
	end
	if action == "mark" then
		Journal.mark(p, Journal.objective(d.stage))
		return show(action)
	elseif action == "leave" then
		if page ~= "withdraw" or d.final then return away() end
		withdraw(p)
		return show(action)
	elseif action == "old" or action == "next" or action == "bill" then
		return display(action)
	end

	local function move(target)
		d = advance(p, target)
		return display(target == "access" and d.history or target)
	end
	local function transfer(target, closing)
		d = advance(p, target)
		tell(p, Journal.objective(target).hint)
		return show(closing)
	end

	if action == "petition" or action == "adopt" then
		if d.stage or (not ready and page ~= "compare") then return away() end
		put(p, "record", Ledger.pack(d))
		return move("petition")
	elseif action == "both" or action == "explain" then
		if d.notice == d.first then
			tell(p, "Leth finds the other two slips under the blotter. Three names, three claims.")
		else
			tell(p, (action == "both" and "Leth reads the second statement. " or "Leth: Agreed. One claim apiece. ") .. d.order.delayed[d.notice][3])
		end
		return move("access")
	elseif action == "miss" then
		return display(page, Pages.hints[d.history])
	elseif action == "prove" then
		return move("proof")
	elseif action == "seal_wrong" then
		return display(page, "The greeting is genuine. The city's account was opened a day after someone paid. What else shines through?")
	elseif nextStep[action] then
		return transfer(nextStep[action], action)
	end

	local pick = action:match("^take([1-6])$")
	local moved = action:match("^moved([1-6])$")
	local guest = tonumber(action:match("^guest([123])$"))
	if pick then
		if not d.losses[pick] or d.checked:find(pick, 1, true) then return away() end
		put(p, "current", pick)
		return move("slip")
	elseif action == "files" then
		return move("files")
	elseif action == "wrong" then
		return display(page, Ledger.claims[d.current].hint)
	elseif action == "right" then
		local id = d.current
		if not d.losses[id] or d.checked:find(id, 1, true) then return away() end
		d.checked = d.checked .. id
		put(p, "checked", d.checked)
		tell(p, d.order.delayed[id][1] .. " - " .. d.losses[id] .. " credits agreed. " .. Ledger.claims[id].hint)
		return move(complete(d) and "total" or "files")
	elseif action == "wedding" then
		local line = d.order.wedding
		if d.losses["3"] and d.losses["6"] then
			line = line .. " I'll put down the stapler. The ceremony refund and the second fitting are separate bills."
		elseif not d.losses["3"] and not d.losses["6"] then
			line = "The Venns send a note apologizing for being so conspicuously on time."
		end
		return display(page, line)
	elseif action == "guild" then
		return display(page, "Different hands. A candidate paid for a bed. An apprentice lost an order. Only delayed bookings go on our sheet.")
	elseif action == "pilot" or action == "grower" then
		if (action == "pilot") ~= (Ledger.seller(d.notice) == 2) then
			return display(page, "The name on the hull can change. Look at the original stamp. Pilots sold places. Growers sold rack space.")
		end
		return move("trace")
	elseif moved or action == "whole" then
		if moved ~= d.moved then
			return display(page, d.moved and "Look for the one late load that usually flies with " .. d.order.first .. "."
				or "Both ships kept their usual loads. Look at the port order.")
		end
		if moved then
			tell(p, d.order.delayed[moved][1] .. " - sold by " .. Ledger.parties[d.priority] .. ", carried by " .. d.order.second .. ".")
		else
			tell(p, "Jann: The late pilot kept all three bookings. The port order held the ship until 09:20.")
		end
		return transfer("garden", "garden_note")
	elseif action == "ask" then
		return display(page, "I would. I watched a season's work go brown on the apron. Next time I'll ask what has to move first.")
	elseif action == "funds" then
		return display(page, "Hanna's covered queue. Bessa's extra winter runs. Oran's cold-room rental. Nobody can touch the four fares or the relief roster.")
	elseif action == "seals" then
		deleteScreenPlayData(p, name, "draft")
		deleteScreenPlayData(p, name, "clause")
		return move("seals")
	elseif marks[action] then
		if page == "seals" then
			put(p, "draft", marks[action])
			return move("second")
		end
		local pair = Ledger.pair(d.draft, marks[action])
		if not pair then return away() end
		put(p, "draft", pair)
		return move("amounts")
	elseif action == "split" then
		return move("objection")
	elseif guest then
		local bill = Ledger.assess(d, d.seals)
		if bill.due[guest] ~= bill.largest then return away() end
		tell(p, bill.largest .. " credits. " .. Ledger.voices[guest])
		return move("clause")
	elseif action == "amounts" or action == "clause" or action == "confirm" then
		return move(action)
	elseif action == "rate" or action == "review" then
		put(p, "clause", action)
		return move("future")
	elseif action == "sign" then
		if d.stage ~= "confirm" or d.final or not complete(d) or not Ledger.findings[d.seals]
				or not Ledger.closing(d.clause) then return away() end
		put(p, "signed", d.seals .. ":" .. d.clause)
		local bill = Ledger.assess(d, d.seals)
		for i, amount in ipairs(bill.due) do
			if amount > 0 then tell(p, amount .. " credits. " .. Ledger.voices[i]) end
		end
		return move("signed")
	elseif action == "reply" or action == "joke" or action == "lamp" then
		return move(action)
	elseif action == "old_joke" then
		return display(page, Debate.joke(readScreenPlayData(p, "ChandrilaFloor", "rule"), readScreenPlayData(p, "ChandrilaFloor", "terms")))
	elseif action == "award" then
		if d.stage ~= "lamp" or not d.final then return away() end
		local bag = SceneObject(p):getSlottedObject("inventory")
		if not bag or SceneObject(bag):isContainerFullRecursive() then return show("full") end
		local item = giveItem(bag, "object/tangible/furniture/all/frn_all_lamp_desk_s01_lit.iff", -1)
		if not item then return show("full") end
		advance(p, "done")
		SceneObject(item):setCustomObjectName("The Clerk's Lamp")
		tell(p, "With the City's Compliments complete. Received the Clerk's Lamp.")
		return show("award")
	end
	return away()
end
