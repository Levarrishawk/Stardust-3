-- The four guest cards belong to the character, not the shared banquet table.
-- Keep the initials in chair order so a relog or waypoint refresh preserves a draft.
local guests = {"Mara", "Tal", "Jori", "Vela"}
local notes = "From the door, Mara needs chair one. Tal and Jori cannot be neighbors. Vela will sit anywhere."
local function draft(p)
	local order = readScreenPlayData(p, "AlderaStories", "places") or ""
	if #order > 4 or order:find("[^MTJV]") or order:match("(.).*%1") then return "" end
	return order
end

function AlderaStories:placedCards(p)
	return #draft(p)
end

local function review(p, order)
	local row = {}
	for i = 1, 4 do
		local card = order:sub(i, i)
		row[i] = "(empty)"
		for _, guest in ipairs(guests) do
			if guest:sub(1, 1) == card then row[i] = guest end
		end
	end
	CreatureObject(p):sendSystemMessage("From the door - " .. table.concat(row, " / "))
end

function AlderaStories:cardMenu(p, menu)
	local order = draft(p)
	for index, guest in ipairs(guests) do
		if not order:find(guest:sub(1, 1), 1, true) then
			menu:addRadialMenuItem(19 + index, 3, "Chair " .. (#order + 1) .. " - " .. guest)
		end
	end
	menu:addRadialMenuItem(24, 3, "Review places and guest requests")
	if order ~= "" then menu:addRadialMenuItem(25, 3, "Pick up all four cards") end
	if #order == 4 then menu:addRadialMenuItem(26, 3, "Submit the plan to the steward") end
end

function AlderaStories:placeCard(p, option)
	local order = draft(p)
	local guest = guests[option - 19]
	local player = CreatureObject(p)
	if guest then
		local card = guest:sub(1, 1)
		if order:find(card, 1, true) then return end
		order = order .. card
		writeScreenPlayData(p, self.screenplayName, "places", order)
		self:cardCount(p, #order)
		review(p, order)
		if #order == 4 then player:sendSystemMessage("Submit the plan at the stand or pick up the cards to try another order.") end
	elseif option == 24 then
		review(p, order)
		player:sendSystemMessage(notes)
	elseif option == 25 then
		deleteScreenPlayData(p, self.screenplayName, "places")
		self:cardCount(p, 0)
		player:sendSystemMessage("You collect the cards. " .. notes)
	elseif option == 26 and #order == 4 then
		if order:sub(1, 1) ~= "M" then
			player:sendSystemMessage("Mara needs the chair by the door. Pick up the cards and try again.")
		elseif order:find("TJ") or order:find("JT") then
			player:sendSystemMessage("Tal and Jori are already arguing about the bread tax. Pick up the cards and put Vela between them.")
		else
			local family = order:sub(2, 2) == "T"
			player:sendSystemMessage(family and "Tal quietly sets a jar of honey by Mara's plate." or "Jori spreads a freight map between the plates.")
			self:advance(p, "seating", family and "family_report" or "trade_report")
		end
	end
end
