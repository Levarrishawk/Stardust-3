local Journal = require("managers.quest.journal")
local zone = "chandrila"
local name = "ChandrilaOutsideBoat"
local reward = "The Outside Boat - Sovel's regatta picture"

ChandrilaOutsideBoat = ScreenPlay:new { numberOfActs = 1, screenplayName = name }
registerScreenPlay(name, false)

-- Outdoor waypoints for the two interior contacts point to their buildings.
local contacts = {
	keeper = {slot = "nursery:1", cell = 0},
	apprentice = {slot = "survey:2", cell = 0},
	len = {slot = "house:1", cell = 35792086},
	miri = {slot = "house:2", cell = 35792086},
	sovel = {slot = "tea:1", cell = 0, x = 143, y = -3053, label = "Sovel Kett - Silver Steps"},
	ilo = {slot = "pavilion:1", cell = 0, x = -5244, y = 317, label = "Ilo Tann - Nayli pavilion"},
	visitor = {slot = "nursery:2", cell = 0, x = -5303, y = 309, label = "Park visitor - Nayli nursery"},
	dena = {slot = "survey:1", cell = 0, x = -5021, y = 4075, label = "Dena Oss - Northern ranger post"},
	cala = {slot = "capitol:1", cell = 35791552, x = 600, y = -2937, label = "Cala Nor - Capitol lobby"},
	tem = {slot = "theater:2", cell = 35791775, x = 668, y = -3094, label = "Tem Koda - Guild Theater"}
}

-- The journal builder reads these same task rows and coordinates. Keep row indices stable.
local chapters = {
	{key = "quest/chandrila_five_boats", title = "Five Boats, Four Racers", tasks = {
		{"line", "sovel", "Judge the heat", "At the upper Silver Steps tea counter in Hanna City, tell Sovel Kett who won and when to ring the bell."},
		{"rope", "sovel", "Bring in the fourth boat", "Help Sovel rig the purple model's towline and hear about the real rescue crew."},
		{"letter", "sovel", "Collect the invitation", "Offer to take Sovel's regatta invitation to the volunteers at Nayli."}
	}},
	{key = "quest/chandrila_day_at_nayli", title = "A Day at Nayli", tasks = {
		{"club", "ilo", "Deliver the invitation", "Meet Ilo Tann outside the pavilion at Nayli Outpost in the Gladean State Parks."},
		{"twelve", "visitor", "Find the missing walker", "Ask the Bothan park visitor at the nursery west of the pavilion about his walk."},
		{"badges", "ilo", "Finish the count", "Return to Ilo at the Nayli pavilion and ask about the crew badges."}
	}},
	{key = "quest/chandrila_harness", title = "The View from a Harness", tasks = {
		{"post", "dena", "Station the lift crew", "Find Dena Oss at the ranger post nearly four kilometers north of Nayli. Place the crew on her practice chart."},
		{"calls", "dena", "Answer both calls", "Work with Dena to reach a drifting skiff and a stranded technician with the crews available."},
		{"survey", "dena", "Ask about last year", "Ask Dena what happened during the last race and take her chart back to Hanna City."}
	}},
	{key = "quest/chandrila_somebody_elses_voice", title = "In Somebody Else's Voice", tasks = {
		{"hearing", "cala", "Hear the offer", "Meet Cala Nor inside the Hanna City Capitol lobby. Ask for a ticket for Ilo's father and tell Cala which course you favor."},
		{"case", "tem", "Defend the other course", "Find Tem Koda inside the Guild Theater in Hanna City. Speak for the person who disagrees with you."},
		{"price", "tem", "Name the cost", "Tell Tem who bears the cost of the course you just defended. Ask when you can speak for yourself."}
	}},
	{key = "quest/chandrila_outside_boat", title = "The Outside Boat", tasks = {
		{"motion", "cala", "Make a recommendation", "Return to Cala in the Capitol lobby. Decide which course to put to a vote. You can change your mind until you confirm."},
		{"picture", "sovel", "Return to the Silver Steps", "Visit Sovel at the tea counter in Hanna City. Ask what the children named the outside boat and collect your picture."},
		{"done_short", "sovel", "The turn came inshore", "The rangers kept launch authority. Ask Cala and Ilo how race day went."},
		{"done_long", "sovel", "The long course ran", "Imperial Flight Control dispatched both crews. Ask Cala and Ilo how race day went."}
	}}
}

local tasks = {}
for chapter, quest in ipairs(chapters) do
	for i, row in ipairs(quest.tasks) do
		tasks[row[1]] = {chapter = chapter, index = i - 1, role = row[2], hint = row[4]}
	end
end

-- Each saved step reopens on its own screen. A handoff ends the conversation.
-- Only links listed for that step and its current resident can change progress.
local steps = {
	start = {judge = "judge"},
	judge = {task = "line", red = "red", gold = "gold"},
	red = {task = "line", early = "early", count = "count"},
	gold = {task = "line", early = "early", count = "count"},
	early = {task = "line", count = "count"},
	count = {task = "rope", rail = "rail", tow = "tow"},
	rail = {task = "rope", tow = "tow"},
	tow = {task = "rope", invite = "invite"},
	invite = {task = "letter", sent = "arrive"},

	arrive = {task = "club", missing = "missing"},
	missing = {task = "club", look = "walker"},
	walker = {task = "twelve", cutting = "cutting"},
	cutting = {task = "twelve", safe = "report"},
	report = {task = "badges", badges = "badges"},
	badges = {task = "badges", headcount = "headcount"},
	headcount = {task = "badges", north = "drill"},

	drill = {task = "post", sea = "sea", park = "park"},
	sea = {task = "calls", range = "range", chart = "chart"},
	park = {task = "calls", range = "range", chart = "chart"},
	range = {task = "calls", chart = "chart"},
	chart = {task = "calls", winch = "winch", night = "night", both = "both"},
	winch = {task = "calls", chart = "chart"},
	night = {task = "calls", chart = "chart"},
	both = {task = "survey", harness = "harness"},
	harness = {task = "survey", rent = "rent"},
	rent = {task = "survey", city = "offer"},

	offer = {task = "hearing", terms = "terms"},
	terms = {task = "hearing", view = "view"},
	view = {task = "hearing", favor_short = "argue_long", favor_long = "argue_short"},
	argue_long = {task = "case", greedy = "greedy", cost_long = "cost_long"},
	greedy = {task = "case", argue_long = "argue_long"},
	argue_short = {task = "case", timid = "timid", cost_short = "cost_short"},
	timid = {task = "case", argue_short = "argue_short"},
	cost_long = {task = "price", free = "free", heard = "heard"},
	free = {task = "price", cost_long = "cost_long"},
	cost_short = {task = "price", owner = "owner", heard = "heard"},
	owner = {task = "price", cost_short = "cost_short"},
	heard = {task = "price", worry = "vote"},

	vote = {task = "motion", check_short = "check_short", check_long = "check_long"},
	check_short = {task = "motion", vote = "vote", file_short = "result_short"},
	check_long = {task = "motion", vote = "vote", file_long = "result_long"},
	result_short = {task = "picture", named = "named_short"},
	result_long = {task = "picture", named = "named_long"},
	named_short = {task = "picture", page = "named", souvenir = "done_short"},
	named_long = {task = "picture", page = "named", souvenir = "done_long"},
	done_short = {task = "done_short", ending = "short"},
	done_long = {task = "done_long", ending = "long"}
}

local function progress(p)
	local state = readScreenPlayData(p, name, "stage")
	if not state or state == "" then state = "start" end
	return state, steps[state]
end

-- Journal masks mirror the single saved step. The last two rows are mutually exclusive.
local function sync(p, step, notify)
	local task = tasks[step.task]
	for i = 1, task.chapter do
		local quest = chapters[i]
		local key = quest.key
		if not Journal.done(p, key) then
			Journal.begin(p, key, notify)
			local finish = i < task.chapter or step.ending
			for j, row in ipairs(quest.tasks) do
				local n = j - 1
				if finish or n < task.index then
					if (not row[1]:match("^done_") or row[1] == step.task) and not Journal.taskDone(p, key, n) then
						Journal.task(p, key, n, "complete", false)
					end
				elseif n == task.index and not Journal.taskActive(p, key, n) then
					Journal.task(p, key, n, "active", notify)
				end
			end
			if finish then Journal.complete(p, key, notify) end
		end
	end
end

-- Reuse one special type for the whole trip, including the return to Hanna.
local routeKey = chapters[5].key
local function directions(p, step)
	if step.ending then
		Journal.clearWaypoint(p, routeKey)
		return
	end
	local task = tasks[step.task]
	local contact = contacts[task.role]
	Journal.waypoint(p, routeKey, zone, contact.x, 0, contact.y, contact.label, "The Outside Boat - " .. contact.label)
end

function ChandrilaOutsideBoat:playerLoggedIn(p)
	if not p or not CreatureObject(p):getPlayerObject() then return end
	local _, step = progress(p)
	if not step or not step.task then return end
	sync(p, step, false)
	directions(p, step)
end

local function available(p)
	local actor = CreatureObject(p)
	return not actor:isDead() and not actor:isIncapacitated() and not actor:isInCombat()
end

local function resident(p, npc)
	if not p or not npc or not SceneObject(p):isPlayerCreature() or not SceneObject(npc):isAiAgent()
			or not CreatureObject(p):getPlayerObject() or not available(p) or not available(npc) then return end
	local role = AiAgent(npc):getCreatureTemplateName():match("^chandrila_(.+)$")
	local contact = contacts[role]
	if contact and SceneObject(p):getZoneName() == zone and SceneObject(npc):getZoneName() == zone
			and SceneObject(p):getParentID() == contact.cell and SceneObject(npc):getParentID() == contact.cell
			and SceneObject(p):getDistanceTo3d(npc) <= 6
			and SceneObject(npc):getObjectID() == readData("ChandrilaCivilianLife:" .. contact.slot) then
		return role
	end
end

local function greeting(p, role, state, step)
	if not role or not step then return "away" end
	local page = ChandrilaSecondLift and ChandrilaSecondLift:greeting(p, role, step.ending)
	if page then return page end
	if step.ending then
		if role == "sovel" then return "after_sovel" end
		if role == "ilo" or role == "cala" then return "after_" .. role .. "_" .. step.ending end
	elseif role == (step.task and tasks[step.task].role or "sovel") then
		return step.page or state
	elseif role == "sovel" then
		return "working"
	end
	return "idle_" .. role
end

ChandrilaBoatHandler = conv_handler:new {}

function ChandrilaBoatHandler:getInitialScreen(p, npc, template)
	local role = resident(p, npc)
	local page = role and greeting(p, role, progress(p)) or "away"
	if role == "cala" and ChandrilaClaims and ChandrilaClaims:atCala(p) then page = "claims_business" end
	return LuaConversationTemplate(template):getScreen(page)
end

function ChandrilaBoatHandler:runScreenHandlers(template, p, npc, selected, screen)
	if not screen then return screen end
	local convo = LuaConversationTemplate(template)
	local role = resident(p, npc)
	if not role then return convo:getScreen("away") end
	local state, step = progress(p)
	local page = greeting(p, role, state, step)
	local action = LuaConversationScreen(screen):getScreenID()
	if page == "away" then return convo:getScreen(page) end
	if action:match("^claims_") then
		if role ~= "cala" or not ChandrilaClaims or not ChandrilaClaims:atCala(p) then return convo:getScreen("away") end
		return ChandrilaClaims:handle(p, role, "claims_business", action, convo, selected, page)
	end
	if ChandrilaSecondLift and (page:match("^lift_") or action:match("^lift_")) then
		return ChandrilaSecondLift:handle(p, role, page, action, convo, screen)
	end
	if page == "working" then
		if action == "working" then
			local copy = LuaConversationScreen(screen):cloneScreen()
			LuaConversationScreen(copy):setCustomDialogText(tasks[step.task].hint)
			return copy
		elseif action == "directions" then
			directions(p, step)
		elseif action == "withdraw" then
			deleteScreenPlayData(p, name, "stage")
			Journal.clearWaypoint(p, routeKey)
			for _, quest in ipairs(chapters) do Journal.abort(p, quest.key, false) end
		elseif action ~= "confirm" and action ~= "later" then
			return convo:getScreen("away")
		end
		return screen
	end
	if action == page or action == "later" then return screen end
	if step.ending and role == "ilo" and action == "next_year" then return screen end
	local target = step[action]
	if page ~= (step.page or state) or action == "task" or not steps[target] then return convo:getScreen("away") end
	local nextStep = steps[target]
	if nextStep.ending then
		local bag = SceneObject(p):getSlottedObject("inventory")
		if not bag or SceneObject(bag):isContainerFullRecursive() then return convo:getScreen("full") end
		local item = giveItem(bag, "object/tangible/trophy/picture_handheld_s01.iff", -1)
		if not item then return convo:getScreen("full") end
		SceneObject(item):setCustomObjectName(reward)
	end
	writeScreenPlayData(p, name, "stage", target)
	if nextStep.task ~= step.task then
		sync(p, nextStep, true)
		if nextStep.ending or not step.task or tasks[step.task].role ~= tasks[nextStep.task].role then
			directions(p, nextStep)
		end
		if nextStep.ending then
			CreatureObject(p):sendSystemMessage("The Outside Boat complete. Received " .. reward .. ".")
		else
			CreatureObject(p):sendSystemMessage(tasks[nextStep.task].hint)
		end
	end
	return screen
end
