local Journal = require("screenplays.quests.chandrila_berth_journal")
local Board = require("screenplays.quests.chandrila_berth_board")
local Debate = require("screenplays.quests.chandrila_floor_ballots")
local name = "ChandrilaBerth"
ChandrilaBerth = ScreenPlay:new {numberOfActs = 1, screenplayName = name, contacts = Journal.contacts}
registerScreenPlay(name, false)

local function get(p, key)
	return readScreenPlayData(p, name, key) or ""
end

local function put(p, key, value)
	writeScreenPlayData(p, name, key, value)
end

local function prior(p, key)
	return readScreenPlayData(p, "ChandrilaFloor", key) or ""
end

local function tell(p, line)
	CreatureObject(p):sendSystemMessage(line)
end

local evidence = {
	ten_public = {"Four names on the reverse, four fares deducted. Jann left us the answer on his empty chair.",
		"We tried that with the first shuttle. Who chose which side of this sheet to copy?"},
	ten_deal = {"Jann: My original roll. These four paid yesterday. Nice to be here on wages when somebody asks.",
		"That's the day crew. Turn it round. Who goes home when they arrive?"},
	circuit_public = {"Four deductions on the return. The minutes get four totals. The index stays in Viro's office.",
		"Those passengers are still at Nayli. Which way are our workers going?"},
	circuit_deal = {"Nayli: Till six. Four punches. The halves match. / Viro: Very good. I'll put my pencil away.",
		"We promised to leave the index out. Listen to the person at the till."},
	reader_public = {"Meda: Wait. I've left out the other direction. Who bought these four places? / Leth: The night crew. She could have passed straight on.",
		"The ward reader has the floor. What hasn't she seen?"},
	reader_deal = {"Meda: 'When you moved my ship, did you move the people who had already paid to get home?' Four receipts attached.",
		"Your rider guarantees the losing side every word. Even the very small ones."}
}
local replies = {
	flowers = "You've seen what a season of spoiled flowers cost the garden.",
	slot = "Here's the port order you asked for. Freight at 08:20, passengers at 09:20.",
	knew = "I've marked Bessa's signature for you again. It's on the petition alone."
}

local function history(p)
	return prior(p, "rule") .. "_" .. prior(p, "terms")
end

local function plan(p)
	local code = get(p, "signed")
	if code == "" then code = get(p, "captain") .. ":" .. get(p, "pair") end
	return Board.manifest(code)
end

local function tried(p)
	return get(p, "both") == "1" and get(p, "traded") == "1"
end

local function advance(p, stage)
	local old = Journal.objective(p, get(p, "stage"), get)
	put(p, "stage", stage)
	Journal.sync(p, stage, get, true, stage ~= "carriers" and old and old.site)
end

function ChandrilaBerth:playerLoggedIn(p)
	if not p or not SceneObject(p):isPlayerCreature() or not CreatureObject(p):getPlayerObject() then return end
	if prior(p, "stage") == "done" and get(p, "stage") ~= "" then
		Journal.sync(p, get(p, "stage"), get, false)
	end
end

local function meeting(p, role, floorStage)
	if not Journal.contacts[role] and role ~= "jann" and role ~= "leth" and role ~= "viro" and role ~= "bessa" then return end
	if floorStage ~= "done" or not evidence[history(p)] then
		if Journal.contacts[role] then return "idle" end
		return
	end
	local stage = get(p, "stage")
	if stage == "" then
		if role == "jann" then return "start" end
		if Journal.contacts[role] then return "ready" end
		return
	end
	if stage == "done" then return "done" end
	if stage == "carriers" then
		if role == "oran" and get(p, "bill") == "" then return "bill" end
		if role == "jann" and get(p, "log") == "" then return "log" end
	end
	local task = Journal.objective(p, stage, get)
	if not task then return end
	if role == task.site then
		if stage == "hearing" then return history(p) end
		return stage
	end
	return get(p, "signed") == "" and "help" or "sealed"
end

function ChandrilaBerth:greeting(p, role, floorStage)
	local page = meeting(p, role, floorStage)
	if page then return "berth_" .. page end
end

local function withdraw(p)
	for _, key in ipairs({"stage", "bill", "log", "evidence", "returnFare", "captain", "pair", "pending",
			"both", "traded", "notice", "filed", "candidate"}) do
		deleteScreenPlayData(p, name, key)
	end
	Journal.withdraw(p)
end

local function previous(p, role)
	return Debate.after(role, prior(p, "rule"), prior(p, "terms"))
end

local function order(m)
	return m.title .. ". " .. m.list .. " " .. m.returnTrip
end

local function prompt(p, role, id, m)
	if id == "minutes" then return previous(p, "jann") end
	if id == "proof" then return evidence[get(p, "evidence")][1] end
	if id == "help" or id == "sealed" then
		local line = Journal.objective(p, get(p, "stage"), get).hint
		if role == "della" and m then return "The Venn wedding? " .. m.wedding .. " " .. line end
		if role == "viro" then return "Let that certificate lapse one day and the growers owe another season's fee. " .. line end
		if role == "bessa" then return "I kept my mother's flowers in the shade of the wing. I couldn't keep them there all summer. " .. line end
		return line
	end
	if not m then return end
	if id == "board" then
		local note = get(p, "both") ~= "1" and "Try the other captain first."
			or get(p, "traded") ~= "1" and "Try a bay exchange. You can undo it." or "Ready to read the late list."
		return m.list .. " " .. note
	elseif id == "cost" then
		return Board.costs(m) .. " Which loss shall I enter?"
	elseif id == "loss" then
		local load = m.delayed[get(p, "notice")]
		return load[1] .. ". " .. load[2] .. " " .. m.list
	elseif id == "case" then
		return "Viro has the certificate. Bessa has the winter log. " .. m.list .. " What gives " .. m.first .. " the first claim?"
	elseif id == "order" then
		return m.title .. ". " .. m.terms .. " Viro: The next holder takes the same conditions, including the four fares."
	elseif id == "confirm" or id == "copy" then
		return order(m) .. " " .. m.terms
	elseif id == "sign" then
		return "Signed for the season. " .. m.title .. ". " .. m.ruling .. " See Della in the ticket room."
	elseif id == "petition" then
		return "The first morning. " .. m.wedding .. " " .. m.returnTrip .. " I can put one of the late parties through to Leth."
	elseif id == "record" or id == "next" then
		local load = m.delayed[get(p, id == "record" and "candidate" or "petitioner")]
		return load[1] .. ". " .. load[3]
	elseif id == "done" then
		local lines = {
			jann = previous(p, "jann"), della = m.wedding, talla = "I've sent the port another bill for four seats.",
			kesh = "I was home in time to walk my little girl to school. She kept checking her watch.",
			leth = "Next sitting, compensation. The loss has landed somewhere. Whose account should it come out of?",
			viro = "Funny thing about a landing number. It's worth rather more without the small print.",
			oran = m.ruling, bessa = m.ruling
		}
		return lines[role] .. " " .. m.title .. "."
	end
end

local transfers = {salvage = "ticket", rent = "seat", investigate = "carriers", charter = "hearing",
	porter = "stubs", accept = "board", file = "case", redraw = "board", sign = "petition", send = "slip"}
local answers = {stamp = true, dates = true, wages = true, summer = true, late = true,
	premium = true, explain = true, for_oran = true, for_bessa = true}

function ChandrilaBerth:handle(p, role, page, action, conv, selected)
	local function away() return conv:getScreen("away") end
	local function show(id) return conv:getScreen("berth_" .. id) end
	if not page:match("^berth_") or not action:match("^berth_") then return away() end
	page, action = page:sub(7), action:sub(7)
	local stage = get(p, "stage")
	local function display(id, line)
		local m = plan(p)
		local screen = show(id)
		line = line or prompt(p, role, id, m)
		if not line then return screen end
		local copy = LuaConversationScreen(screen):cloneScreen()
		local view = LuaConversationScreen(copy)
		view:setCustomDialogText(line)
		if id == "done" and ChandrilaDesk then ChandrilaDesk:offer(p, role, view) end
		if id == "cost" or id == "petition" then
			for n = 1, 6 do
				local load = m.delayed[tostring(n)]
				if load then
					if id == "cost" then view:addOption(load.note, "berth_note_" .. n)
					else view:addOption(load.call, "berth_call_" .. n) end
				end
			end
		end
		return copy
	end
	if action == page then return display(page) end

	-- Validate the actual personal screen, including the three generated late
	-- choices. Recheck the stored order independently below before acting.
	local session = CreatureObject(p):getConversationSession()
	local last = session and LuaConversationSession(session):getLastConversationScreen()
	if not last or not selected or selected < 0 then return away() end
	local priorScreen = LuaConversationScreen(last)
	local previousID = priorScreen:getScreenID()
	if page == "help" and previousID == "berth_withdraw" then page = "withdraw" end
	if previousID ~= "berth_" .. page or selected >= priorScreen:getOptionCount()
			or priorScreen:getOptionLink(selected) ~= "berth_" .. action then return away() end

	if action == "later" or action == "withdraw" then return show(action) end
	if action == "mark" then
		Journal.mark(p, Journal.objective(p, stage, get))
		return show(action)
	elseif action == "leave" then
		if page ~= "withdraw" or get(p, "signed") ~= "" then return away() end
		withdraw(p)
		return show(action)
	elseif action == "copy" or action == "minutes" or action == "next" then
		return display(action)
	elseif answers[action] then
		return show(action)
	end

	local function move(target)
		advance(p, target)
		return display(target)
	end
	local function transfer(target)
		advance(p, target)
		tell(p, Journal.objective(p, target, get).hint)
		return display(action)
	end

	if action == "honest" or action == "delegates" or action == "receipt" then
		if action == "honest" then tell(p, previous(p, "leth"))
		elseif action == "delegates" then tell(p, "Talla: And who chose which one of them went last?")
		else tell(p, "Talla: You sound like my accountant. Here.") end
		return move("vote")
	elseif action == "took_log" or action == "took_bill" then
		local claim = action:sub(6)
		if stage ~= "carriers" or get(p, claim) ~= "" then return away() end
		put(p, claim, "1")
		return transfer(get(p, "bill") == "1" and get(p, "log") == "1" and "fold" or "carriers")
	elseif action == "charter" then
		local memory = replies[prior(p, "reply")]
		if memory then tell(p, "Leth's note: " .. memory) end
	elseif action == "miss" then
		return display(page, evidence[page][2])
	elseif action == "prove" then
		if not evidence[page] or page ~= history(p) then return away() end
		put(p, "evidence", page)
		return move("proof")
	elseif action == "accept" then
		put(p, "returnFare", "posted")
		put(p, "captain", "bessa")
		put(p, "pair", "00")
	end

	local group = action:match("^group_([123])$")
	local rack = action:match("^rack_([456])$")
	local note = action:match("^note_([1-6])$")
	local call = action:match("^call_([1-6])$")
	local check = action:match("^check_(%a+)$")
	local m = plan(p)
	if group then
		put(p, "pending", group)
		return move("racks")
	elseif rack then
		local pending = get(p, "pending")
		if not pending:match("^[123]$") then return away() end
		put(p, "pair", pending .. rack)
		deleteScreenPlayData(p, name, "pending")
		put(p, "traded", "1")
		return move("board")
	elseif action == "switch" then
		put(p, "captain", m.captain == "bessa" and "oran" or "bessa")
		put(p, "both", "1")
		return move("board")
	elseif action == "clear" then
		put(p, "pair", "00")
		return move("board")
	elseif action == "board" then
		deleteScreenPlayData(p, name, "pending")
	elseif action == "cost" and not tried(p) then
		return display("board", Board.costs(m) .. " Try both captains and one exchange before filing. You can undo it.")
	elseif note then
		if not tried(p) or not m.delayed[note] then return away() end
		put(p, "notice", note)
		return move("loss")
	elseif action == "file" then
		if not tried(p) or not m.delayed[get(p, "notice")] then return away() end
		put(p, "filed", "1")
	elseif action == "continuity" or action == "succession" then
		if (action == "continuity") ~= (m.captain == "bessa") then
			return display("case", "That finding gives the other captain priority. Your 08:20 arrival is " .. m.first .. ". Change the finding or send the manifest back to Jann.")
		end
		return move("order")
	elseif action == "sign" then
		if stage ~= "confirm" or get(p, "signed") ~= "" or not m or not tried(p)
				or not m.delayed[get(p, "notice")] or get(p, "filed") ~= "1"
				or get(p, "evidence") ~= history(p) or get(p, "returnFare") ~= "posted" then return away() end
		put(p, "signed", m.captain .. ":" .. m.pair)
		put(p, "settlement", m.key)
	elseif call then
		if stage ~= "petition" or not m.delayed[call] then return away() end
		put(p, "candidate", call)
		return move("record")
	elseif action == "send" then
		local candidate = get(p, "candidate")
		if stage ~= "record" or not m.delayed[candidate] or get(p, "petitioner") ~= "" then return away() end
		put(p, "petitioner", candidate)
	elseif check then
		if check ~= m.captain then return display("slip", "That ship left at 09:40. Check the name beside the early landing.") end
		return move("galley")
	elseif action == "award" then
		if stage ~= "chair" or not m or get(p, "settlement") ~= m.key or not m.delayed[get(p, "petitioner")] then return away() end
		local bag = SceneObject(p):getSlottedObject("inventory")
		if not bag or SceneObject(bag):isContainerFullRecursive() then return show("full") end
		local item = giveItem(bag, "object/tangible/furniture/cheap/chair_s01.iff", -1)
		if not item then return show("full") end
		advance(p, "done")
		SceneObject(item):setCustomObjectName("Seat Five - The Good Morning")
		tell(p, "The Ship in the Waiting Room complete. Received Seat Five - The Good Morning.")
		return show("award")
	end
	if transfers[action] then return transfer(transfers[action]) end
	if not Journal.objective(p, action, get) then return away() end
	return move(action)
end
