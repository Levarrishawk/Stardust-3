local Book = require("screenplays.quests.chandrila_desk_book")
local Journal = require("screenplays.quests.chandrila_desk_journal")
local Pages = require("screenplays.quests.chandrila_desk_dialogue")
local cases = require("screenplays.quests.chandrila_desk_cases")

ChandrilaDesk = ScreenPlay:new {numberOfActs = 1, screenplayName = "ChandrilaDesk"}
registerScreenPlay("ChandrilaDesk", false)

function ChandrilaDesk:playerLoggedIn(p)
	if not p or not SceneObject(p):isPlayerCreature() or not CreatureObject(p):getPlayerObject() then return end
	if (readScreenPlayData(p, "ChandrilaDesk", "book") or "") == "" then return end
	local b = Book.read(p)
	if b then Journal.restore(p, b) end
end

local function witness(b, role)
	return b and b.step == 1 and Journal.chapters[b.id].tasks[2][2] == role
end

-- Append to the existing cloned epilogue. Leth, Jann and the witnesses
-- keep their old options, including inspection of both signed orders.
function ChandrilaDesk:offer(p, role, view)
	if not Book.eligible(p) then return end
	if role == "della" then
		view:addOption("[In the Order Received] Who's waiting?", "desk_start")
		return
	end
	local b = Book.read(p)
	if witness(b, role) then
		view:addOption("[In the Order Received] " .. Journal.chapters[b.id].title, "desk_visit" .. b.id)
	end
end

local function previous(p, selected, action)
	local session = CreatureObject(p):getConversationSession()
	local last = session and LuaConversationSession(session):getLastConversationScreen()
	if not last or not selected or selected < 0 then return end
	local view = LuaConversationScreen(last)
	if selected >= view:getOptionCount() or view:getOptionLink(selected) ~= action then return end
	return view:getScreenID()
end

function ChandrilaDesk:handle(p, role, page, action, conv, selected)
	local function away() return conv:getScreen("away") end
	if (page ~= "claims_done" and page ~= "berth_done") or not Book.eligible(p) then return away() end
	local from = previous(p, selected, action)
	if not from then return away() end
	local b = Book.read(p)
	if not b then return conv:getScreen("desk_hold") end
	local function show(id, note) return Pages.show(p, conv, id, b, note) end
	local function close(id, line)
		local screen = conv:getScreen("desk_" .. id)
		if not line then return screen end
		local copy = LuaConversationScreen(screen):cloneScreen()
		LuaConversationScreen(copy):setCustomDialogText(line)
		return copy
	end
	local function advance(step)
		b.step = step
		Book.save(p, b)
		Journal.advance(p, b.id, step)
	end

	local id, step = b.id, b.step
	local visit = "visit" .. id
	action = action:sub(6)
	if from == page then
		if role == "della" and action == "start" then return show("start") end
		if action == visit and witness(b, role) then return show(visit) end
		return away()
	end
	if not from:match("^desk_") then return away() end
	from = from:sub(6)
	if action == "later" then return close("later") end

	if role ~= "della" then
		if not witness(b, role) or from ~= visit then return away() end
		local file = cases[id].files[Book.visit(b.sheet)]
		if action == "lead" then return show(visit, file.hint) end
		if action ~= "proof" then return away() end
		advance(2)
		return close("proof", file.proof .. " Take this copy back to Della in the ticket room.")
	end

	local n = tonumber(action:match("([1-6])$"))
	if action == "start" or action == "terms" or action == "log" then
		return show(action)
	elseif action == "queue" and step == 0 then
		return show(action)
	elseif action:match("^read%d$") and from == "log" and b.receipts[n] then
		return show(action)
	elseif action:match("^brief%d$") and from == "queue" and step == 0 and not Book.closed(b, n) then
		return show(action)
	elseif action:match("^take%d$") and from == "brief" .. n and step == 0 and not Book.closed(b, n) then
		b.id = n
		advance(1)
		return close("taken", Journal.chapters[n].tasks[2][4])
	elseif action == "resume" and step >= 2 then
		return show(({"visit", "rule", "favor", "file"})[step])
	elseif action == "mark" and step == 1 then
		Journal.mark(p, id, step)
		return close("taken", Journal.chapters[id].tasks[2][4])
	elseif action == "withdraw" and step > 0 then
		return show("withdraw")
	elseif action == "leave" and from == "withdraw" and step > 0 then
		Book.clear(b)
		Book.save(p, b)
		Journal.withdraw(p, id, b.receipts[id])
		return close("leave")
	end

	if step == 2 and from == "rule" then
		if action == "object" then return show("object") end
		local price = Book.price(b)
		if action == "trap" then return show("rule", price.file.proof) end
		if action ~= "rate" and action ~= "review" then return away() end
		if price.fixed ~= (action == "rate") then
			local why = price.fixed and "This booking matches the signed rate, even if today's loss differs."
				or price.file.kind == "closed" and price.file.proof
				or price.file.kind == "other" and "This is a different expense. Review what was actually paid."
				or b.clause == "review" and "No seasonal rates were signed. Use the verified loss."
				or "That trade was outside the three late bookings. Check today's receipts."
			return show("rule", why)
		end
		advance(3)
		return show("favor")
	elseif step == 3 and from == "favor" and action:match("^favor[12]$") then
		b.favor = n
		advance(4)
		return show("file")
	elseif step == 4 and from == "file" then
		if action == "revise" then
			b.favor = 0
			advance(3)
			return show("favor")
		end
		if action ~= "file" .. id then return away() end
		local price = Book.file(p, b)
		if not price then return away() end
		Journal.advance(p, id, 5)
		CreatureObject(p):sendSystemMessage(Pages.receipt(b, id))
		if b.sheet == 2 and Book.totals(b) == 6 then
			CreatureObject(p):sendSystemMessage("First sheet complete. Ask Della about the plant for Forty-Seven.")
		end
		return close("filed", Pages.answer(id, price))
	end

	if b.sheet > 1 and b.plant == 0 then
		if action == "plant" and from == "start" then return show("plant") end
		if action == "collect" and from == "plant" then
			local bag = SceneObject(p):getSlottedObject("inventory")
			if not bag or SceneObject(bag):isContainerFullRecursive() then return close("full") end
			local item = giveItem(bag, "object/tangible/furniture/all/frn_all_potted_plants_sml_s01.iff", -1)
			if not item then return close("full") end
			b.plant = 1
			Book.save(p, b)
			SceneObject(item):setCustomObjectName("The Window Plant")
			return close("collected")
		end
	end
	return away()
end
