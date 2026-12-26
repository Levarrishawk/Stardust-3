local Journal = require("screenplays.quests.chandrila_floor_journal")
local Debate = require("screenplays.quests.chandrila_floor_ballots")
local name = "ChandrilaFloor"
local reward = "No Objection Recorded - The Chair Recognizes You"

ChandrilaFloor = ScreenPlay:new {numberOfActs = 1, screenplayName = name}
registerScreenPlay(name, false)

local function get(p, key)
	return readScreenPlayData(p, name, key) or ""
end

local function put(p, key, value)
	writeScreenPlayData(p, name, key, value)
end

local function tell(p, text)
	CreatureObject(p):sendSystemMessage(text)
end

local function progress(p)
	local stage = get(p, "stage")
	return stage == "" and "start" or stage
end

local function available(p)
	local c = CreatureObject(p)
	return not c:isDead() and not c:isIncapacitated() and not c:isInCombat()
end

-- Validate both parties on every option, including the final hand-in.
local function resident(p, npc)
	if not p or not npc or not SceneObject(p):isPlayerCreature() or not SceneObject(npc):isAiAgent()
			or not CreatureObject(p):getPlayerObject() or not available(p) or not available(npc) then return end
	local role = AiAgent(npc):getCreatureTemplateName():match("^chandrila_(.+)$")
	local c = Journal.contacts[role] or (ChandrilaBerth and ChandrilaBerth.contacts[role])
	if c and SceneObject(npc):getObjectID() == readData("ChandrilaCivilianLife:" .. c.slot)
			and SceneObject(npc):getZoneName() == "chandrila" and SceneObject(p):getZoneName() == "chandrila"
			and SceneObject(npc):getParentID() == c.cell and SceneObject(p):getParentID() == c.cell
			and SceneObject(p):getDistanceTo3d(npc) <= 6 then return role end
end

local voters = {bessa = true, meda = true, jann = true}
local function meeting(p, role, stage)
	if not role then return "away" end
	if stage == "done" and ChandrilaClaims then
		local claims = ChandrilaClaims:greeting(p, role)
		if claims then return claims end
	end
	local berth = ChandrilaBerth and ChandrilaBerth:greeting(p, role, stage)
	if berth then return berth end
	if stage == "start" then return role == "meda" and "start" or "idle_" .. role end
	local task = Journal.objective(p, stage, get)
	if not task then return "away" end
	if stage == "done" then return "done" end
	if stage == "canvass" and voters[role] and get(p, role) ~= "1" then return "can_" .. role end
	if role == "nim" and task.chapter == 5 and stage ~= "sign" then return "practice" end
	if role == task.site then return stage end
	return get(p, "rule") == "" and "help" or "sealed"
end

function ChandrilaFloor:playerLoggedIn(p)
	if not p or not SceneObject(p):isPlayerCreature() or not CreatureObject(p):getPlayerObject() then return end
	local stage = progress(p)
	if stage ~= "start" then Journal.sync(p, stage, get, false) end
end

local function advance(p, stage)
	local previous = progress(p)
	local old = Journal.objective(p, previous, get)
	put(p, "stage", stage)
	-- A change of dialogue at one desk need not replace a datapad marker.
	-- During the canvass a voter flag may already have moved the objective.
	local previousSite = previous ~= "canvass" and old and old.site
	Journal.sync(p, stage, get, true, previousSite)
end

local function memory(p, role)
	local race = readScreenPlayData(p, "ChandrilaOutsideBoat", "stage")
	if role == "jann" and race == "done_short" then
		tell(p, "Jann: Two of Cala's deckhands lost a week when the turn came inshore. Both names are on this sheet.")
	elseif role == "bessa" then
		if race == "done_long" then tell(p, "Bessa: Six minutes Ilo waited on that Imperial channel. I heard her counting the trees.") end
		if readScreenPlayData(p, "ChandrilaSecondLift", "stage") == "done" then
			tell(p, "Bessa: I flew Ilo and her father home together. He gave me a running account of the race.")
		end
		if (tonumber(readScreenPlayData(p, "ChandrilaKettle", "last")) or 0) > 0 then
			tell(p, "Bessa: The relief watch sends its thanks. They have a kettle on for you.")
		end
	end
end

local function seen(p)
	local n = 0
	for _, id in ipairs({"ten", "reader", "circuit"}) do
		if get(p, "seen_" .. id) == "1" then n = n + 1 end
	end
	return n
end

local followup = {
	flowers = "I couldn't send the growers home with a season of ruined flowers.",
	slot = "The port chose the slot. Read what I actually asked them for.",
	knew = "Bessa knew what I was asking for. She was there."
}

local function text(p, id, role)
	if id == "help" or id == "sealed" then
		local task = Journal.objective(p, progress(p), get)
		return (id == "sealed" and "The signed order stands. " or "Your copy of the minutes. ") .. task.hint
	elseif id == "rehearse" then
		local last = get(p, "last")
		return Debate.rehearse(last == "" and "Viro puts Circuit last." or "We just held " .. last .. " back. Try another.")
	elseif id == "tested" or id == "ready" then
		local _, tally = Debate.vote(get(p, "last"))
		if not tally then return end
		return tally .. (id == "tested" and " Keep their instructions. Put a different card last."
			or " Same votes on each pair. Any of the three can win. Read the back of Viro's draft.")
	elseif id == "offer" then
		return Debate.offer(get(p, "draft"))
	elseif id == "confirm" then
		return Debate.confirm(get(p, "draft"), get(p, "terms"))
	elseif id == "sign" then
		local _, line = Debate.result(get(p, "draft"), get(p, "terms"))
		return line
	elseif id == "morning" then
		return Debate.morning(get(p, "rule"), get(p, "terms"))
	elseif id == "home" then
		return (followup[get(p, "reply")] or "") .. " I have her on the line. Let me see the two copies."
	elseif id == "joke" then
		return Debate.joke(get(p, "rule"), get(p, "terms"))
	elseif id == "done" then
		return Debate.after(role, get(p, "rule"), get(p, "terms"))
	end
end

local function personal(screen, line)
	if not line then return screen end
	local copy = LuaConversationScreen(screen):cloneScreen()
	LuaConversationScreen(copy):setCustomDialogText(line)
	return copy
end

local function withdraw(p)
	for _, key in ipairs({"stage", "bessa", "jann", "meda", "last", "seen_ten", "seen_reader", "seen_circuit",
			"draft", "terms", "rule", "reply"}) do
		deleteScreenPlayData(p, name, key)
	end
	Journal.withdraw(p)
end

-- An option that changes contacts closes the current conversation. Save the
-- destination instead of the closing line so an interruption is harmless.
local handoff = {take = "pilot", trace = "slip", receipt = "book", draft = "canvass", copy = "viro",
	told = "order", flowers = "home", slot = "home", knew = "home"}

ChandrilaFloorHandler = conv_handler:new {}

function ChandrilaFloorHandler:getInitialScreen(p, npc, template)
	local role = resident(p, npc)
	local id = role and meeting(p, role, progress(p)) or "away"
	return LuaConversationTemplate(template):getScreen(id)
end

function ChandrilaFloorHandler:runScreenHandlers(template, p, npc, selected, screen)
	if not screen then return screen end
	local conv = LuaConversationTemplate(template)
	local function show(id) return conv:getScreen(id) end
	local role = resident(p, npc)
	if not role then return show("away") end
	local stage = progress(p)
	local page = meeting(p, role, stage)
	local action = LuaConversationScreen(screen):getScreenID()
	if ChandrilaDesk and action:match("^desk_") then
		return ChandrilaDesk:handle(p, role, page, action, conv, selected)
	end
	if ChandrilaClaims and (page:match("^claims_") or action:match("^claims_")) then
		return ChandrilaClaims:handle(p, role, page, action, conv, selected)
	end
	if ChandrilaBerth and (page:match("^berth_") or action:match("^berth_")) then
		return ChandrilaBerth:handle(p, role, page, action, conv, selected)
	end
	local function display(id) return personal(show(id), text(p, id, role)) end
	if page == "away" then return show("away") end
	if action == page then return display(page) end

	-- The trusted conversation template supplies the permitted links for the
	-- saved step. Only a pending withdrawal has a different, transient page.
	local session = CreatureObject(p):getConversationSession()
	local last = session and LuaConversationSession(session):getLastConversationScreen()
	if not last or not selected or selected < 0 then return show("away") end
	local previous = LuaConversationScreen(last):getScreenID()
	if page == "help" and previous == "withdraw" then page = previous end
	if previous ~= page or LuaConversationScreen(show(page)):getOptionLink(selected) ~= action then return show("away") end
	if action == "later" or action == "withdraw" or action:match("^retry_") then return screen end
	if action == "mark" then
		Journal.mark(p, Journal.objective(p, stage, get))
		return screen
	elseif action == "leave" then
		if page ~= "withdraw" or get(p, "rule") ~= "" then return show("away") end
		withdraw(p)
		return screen
	end

	if action:match("^back_") then
		put(p, role, "1")
		memory(p, role)
		local nextStage = Journal.objective(p, "canvass", get) and "canvass" or "rehearse"
		advance(p, nextStage)
		tell(p, Journal.objective(p, nextStage, get).hint)
		return screen
	end
	local trial = action:match("^try_(%a+)$") or action:match("^again_(%a+)$")
	if trial then
		local rule, tally = Debate.vote(trial)
		if not rule then return show("away") end
		if page == "practice" then return personal(screen, tally .. " Your draft is unchanged.") end
		put(p, "last", trial)
		put(p, "seen_" .. trial, "1")
		local result = seen(p) >= 2 and "ready" or "tested"
		advance(p, result)
		return display(result)
	end
	local part = action:match("^why_(%a+)$")
	if part then return personal(show(page), Debate.reason(part)) end
	local pick = action:match("^pick_(%a+)$")
	if pick then
		if not Debate.vote(pick) or seen(p) < 2 then return show("away") end
		put(p, "draft", pick)
		deleteScreenPlayData(p, name, "terms")
		advance(p, "offer")
		return display("offer")
	elseif action == "public" or action == "deal" then
		if not Debate.confirm(get(p, "draft"), action) then return show("away") end
		put(p, "terms", action)
		advance(p, "confirm")
		return display("confirm")
	elseif action == "sign" then
		local rule = Debate.result(get(p, "draft"), get(p, "terms"))
		if not rule or seen(p) < 2 or get(p, "rule") ~= "" then return show("away") end
		put(p, "rule", rule)
	elseif action == "award" then
		if stage ~= "joke" or get(p, "rule") == "" then return show("away") end
		local bag = SceneObject(p):getSlottedObject("inventory")
		if not bag or SceneObject(bag):isContainerFullRecursive() then return show("full") end
		local item = giveItem(bag, "object/tangible/furniture/decorative/microphone_s01.iff", -1)
		if not item then return show("full") end
		advance(p, "done")
		SceneObject(item):setCustomObjectName(reward)
		tell(p, "No Objection Recorded complete. Received " .. reward .. ".")
		return screen
	end
	if followup[action] then put(p, "reply", action) end
	local target = handoff[action] or action
	if target ~= "canvass" and not Journal.objective(p, target, get) then return show("away") end
	advance(p, target)
	if handoff[action] then
		tell(p, Journal.objective(p, target, get).hint)
		return screen
	end
	return display(target)
end
