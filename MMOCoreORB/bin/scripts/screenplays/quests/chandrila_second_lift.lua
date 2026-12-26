local Journal = require("managers.quest.journal")
local Field = require("screenplays.quests.chandrila_lift_field")
local name = "ChandrilaSecondLift"
local zone = "chandrila"
local reward = "The Second Lift - The Walking Club's Twelfth Cup"

ChandrilaSecondLift = ScreenPlay:new { numberOfActs = 1, screenplayName = name }
local Lift = ChandrilaSecondLift
registerScreenPlay(name, true)

-- House waypoints lead to the building. Only the five entries with a model spawn objects.
local sites = {
	ilo = {x = -5244, y = 317, label = "Ilo Tann - Nayli pavilion"},
	keeper = {x = -5305, y = 311, label = "Neri Venn - Nursery"},
	len = {x = -5203, y = 314, label = "Len Arvo - Walking club house"},
	miri = {x = -5203, y = 314, label = "Miri Renn - Walking club house"},
	visitor = {x = -5303, y = 309, label = "Walking club visitor - Nursery"},
	dena = {x = -5021, y = 4075, label = "Dena Oss - Northern post"},
	apprentice = {x = -5018, y = 4076, label = "Kes Daro - Northern post"},
	rig = {x = -5302, y = 305, label = "Nursery practice rig", model = "all/frn_all_data_terminal_free_s2"},
	south = {x = -5239, y = 323, label = "Nayli pavilion receiver", model = "all/frn_all_data_terminal_free_s2"},
	north = {x = -5016, y = 4072, label = "Northern field receiver", model = "all/frn_all_data_terminal_free_s2"},
	freight = {x = -5012, y = 4072, label = "Survey case - freight", model = "cheap/chest_s01"},
	kit = {x = -5012, y = 4075, label = "Survey case - field kit", model = "plain/plain_chest_s01"}
}

-- Stable journal row order. The first three tasks are concurrent.
local chapters = {
	{key = "quest/chandrila_lift_sheet", title = "Three Times on the Sheet", tasks = {
		{"keeper", "keeper", "Find a pilot", "Talk to Neri Venn at the nursery west of the Nayli pavilion. Recruit the three volunteers in any order."},
		{"len", "len", "Recruit a winch operator", "Ask Len Arvo about his deck work inside the walking club house east of the pavilion."},
		{"miri", "miri", "Find an attendant", "Meet Miri Renn inside the walking club house at the east end of Nayli."},
		{"terms", "ilo", "Agree on the watch", "Take the three names to Ilo Tann at the pavilion. Settle the outstanding question with Kes on the north circuit."}
	}},
	{key = "quest/chandrila_lift_vase", title = "A Very Nice Vase", tasks = {
		{"vase", "miri", "Borrow a vessel", "Find Miri at the walking club house. Ask what the crew can afford to spill."},
		{"fill", "rig", "Try the cradle", "Use the radial menu on the practice rig just south of the nursery keeper. Run a pickup with the vase."},
		{"trace", "rig", "Find the spill", "At the nursery rig, replay the pickup and compare Miri's call with Len's turn."},
		{"hold", "rig", "Give Miri a hold control", "Change the handoff at the rig. Run another test with Len repeating the cabin instruction."}
	}},
	{key = "quest/chandrila_lift_pavilion", title = "Which Pavilion?", tasks = {
		{"call", "visitor", "Take the practice call", "Ask the Bothan visitor by the nursery to read the call slip."},
		{"ring", "south", "Inspect the southern shelter", "Use the Nayli pavilion receiver northeast of Ilo to inspect the lamp pattern."},
		{"pair", "north", "Compare the northern shelter", "Travel about 3.78 km north to the ranger post. Inspect the lamps at the field receiver south of Kes."},
		{"ask", "apprentice", "Write a better question", "Speak to Kes Daro by Dena at the northern post. Find a question that works at either site."}
	}},
	{key = "quest/chandrila_lift_run", title = "One More Run", tasks = {
		{"lesson", "dena", "Get the exercise brief", "Ask Dena Oss at the northern post how to locate someone who cannot transmit."},
		{"field", "north", "Complete a trial", "Use the northern receiver to relay a witness report, or check both cases east of it and use the receiver ledger."},
		{"select", "apprentice", "Choose the extra run", "Choose a successful trial with Kes. You can still try the other exercise before committing."}
	}},
	{key = "quest/chandrila_lift_channel", title = "Leave the Channel Open", tasks = {
		{"exam", "north", "Monitor the exam", "Use the northern receiver. Dena will play the passenger while the crew operates the rig at Nayli."},
		{"release", "north", "Let the crew finish", "Give the crew a chance to complete a pickup themselves. Taking over resets this pickup only."},
		{"sign", "dena", "Sign the duty sheet", "Ask Dena to sign and fill in the last box with a contact who can answer on every shift."}
	}},
	{key = "quest/chandrila_second_lift", title = "Two Seats Together", tasks = {
		{"leave", "ilo", "Relieve Ilo", "Return to Ilo Tann outside the Nayli pavilion with the signed duty sheet."},
		{"relay", "south", "Work the ground radio", "Use the Nayli pavilion receiver to connect the first call. Distinguish the relay from the pickup."},
		{"live", "south", "Follow the relief watch", "Use the receiver to follow the crew's own solution. Listen to the cabin or read the transcript."},
		{"report", "south", "Close the call", "Record the returning passenger and who confirmed the return at the Nayli receiver."},
		{"home", "ilo", "Ask who won", "Speak to Ilo after the watch and collect the walking club's twelfth cup."}
	}}
}

local route = chapters[6].key
local tasks = {}
for i, chapter in ipairs(chapters) do
	for n, row in ipairs(chapter.tasks) do
		tasks[row[1]] = {chapter = i, index = n - 1, site = row[2], hint = row[4]}
	end
end

local function get(p, key)
	return readScreenPlayData(p, name, key) or ""
end

local function put(p, key, value)
	writeScreenPlayData(p, name, key, value)
end

local function history(p)
	local verdict = readScreenPlayData(p, "ChandrilaOutsideBoat", "stage")
	if verdict == "done_short" then return "short" end
	if verdict == "done_long" then return "long" end
end

local function nextRecruit(p)
	for _, key in ipairs({"keeper", "len", "miri"}) do
		if get(p, key) ~= "1" then return key end
	end
	return "terms"
end

-- Several interactions share a single journal objective.
local substeps = {
	agreed = "terms", weigh = "trace", listen = "trace", test = "hold",
	pickup = "relay", flight = "live", witness = "report", missed = "home", done = "home"
}
local function objective(p, stage)
	if stage == "recruit" then return tasks[nextRecruit(p)] end
	return tasks[substeps[stage] or stage]
end

local function sync(p, stage, notify)
	local current = objective(p, stage)
	if not current then return end
	for i = 1, current.chapter do
		local chapter = chapters[i]
		local key = chapter.key
		if not Journal.done(p, key) then
			local finish = i < current.chapter or stage == "done"
			Journal.begin(p, key, notify)
			for j, row in ipairs(chapter.tasks) do
				local n = j - 1
				local recruit = i == 1 and n < 3
				local complete = finish or (recruit and get(p, row[1]) == "1") or n < current.index
				if complete then
					if not Journal.taskDone(p, key, n) then Journal.task(p, key, n, "complete", false) end
				elseif (n == current.index or recruit) and not Journal.taskActive(p, key, n) then
					Journal.task(p, key, n, "active", notify)
				end
			end
			if finish then Journal.complete(p, key, notify) end
		end
	end
end

local function directions(p, stage)
	if stage == "done" then return Journal.clearWaypoint(p, route) end
	local task = objective(p, stage)
	if not task then return end
	local site = sites[task.site]
	Journal.waypoint(p, route, zone, site.x, 0, site.y, site.label, task.hint)
end

local function advance(p, stage)
	local previous = objective(p, get(p, "stage"))
	local task = objective(p, stage)
	put(p, "stage", stage)
	if task ~= previous or stage == "recruit" or stage == "terms" or stage == "done" then
		sync(p, stage, true)
		directions(p, stage)
		if stage == "done" then
			CreatureObject(p):sendSystemMessage("The Second Lift complete. Received " .. reward .. ".")
		else
			CreatureObject(p):sendSystemMessage(task.hint)
		end
	end
end

function Lift:playerLoggedIn(p)
	if not p or not CreatureObject(p):getPlayerObject() then return end
	local stage = get(p, "stage")
	if stage == "" or not history(p) then return end
	sync(p, stage, false)
	directions(p, stage)
end

local idle = {keeper = true, len = true, miri = true, apprentice = true}
local watch = {relay = true, pickup = true, live = true, flight = true, report = true, witness = true}

-- Called only after the existing boat handler validates the bound civilian, cell and distance.
function Lift:greeting(p, role, ending)
	if not sites[role] then return end
	local stage = ending and get(p, "stage") or ""
	if stage == "done" then
		local method = get(p, "method")
		if role == "ilo" then return "lift_after" end
		if role == "miri" then return "lift_after_miri" end
		if role == "len" and ending == "short" then return "lift_after_len" end
		if role == "apprentice" and ending == "long" then return "lift_after_kes" end
		if role == "visitor" and method == "word" then return "lift_after_visitor" end
		if role == "dena" and method == "tag" then return "lift_after_dena" end
	elseif stage ~= "" then
		if stage == "recruit" and (role == "keeper" or role == "len" or role == "miri") then
			return get(p, role) == "1" and "lift_crew" or "lift_" .. role
		end
		if role == "ilo" then
			if stage == "terms" then return ending == "short" and "lift_pay" or "lift_log" end
			if stage == "agreed" then return "lift_roster" end
			if watch[stage] then return "lift_radio" end
			if stage == "leave" or stage == "home" or stage == "missed" then return "lift_" .. stage end
			return "lift_help"
		end
		if role == "apprentice" then
			if stage == "field" then return "lift_pending" end
			if stage == "select" then
				if get(p, "word") == "1" then return get(p, "tag") == "1" and "lift_either" or "lift_words" end
				return "lift_tags"
			end
		end
		local task = objective(p, stage)
		if task and task.site == role then return "lift_" .. stage end
	end
	if idle[role] then return "lift_idle_" .. role end
end

local moves = {
	lift_pay = {lift_roster = "agreed"},
	lift_log = {lift_roster = "agreed", lift_six = true},
	lift_roster = {lift_to_house = "vase"},
	lift_vase = {lift_borrow = "fill"},
	lift_call = {lift_lamps = "ring"},
	lift_ask = {lift_count = true, lift_fix = true, lift_fixed = "lesson"},
	lift_lesson = {lift_try = "field"},
	lift_sign = {lift_personal = true, lift_certify = "leave"},
	lift_leave = {lift_depart = "relay"},
	lift_home = {lift_missed = "missed"}
}

function Lift:handle(p, role, page, action, convo, screen)
	local ending = history(p)
	local stage = get(p, "stage")
	if action == page or action == "later" then return screen end
	if not ending then return convo:getScreen("away") end
	if ChandrilaKettle and action:match("^rescue_") then
		return ChandrilaKettle:talk(p, page, action, convo, screen)
	end
	if stage == "" and role == "ilo" and page == "after_ilo_" .. ending then
		if action == "lift_sheet" then return screen end
		if action == "lift_enlist" then
			advance(p, "recruit")
			return screen
		end
	elseif page == "lift_help" then
		if action == "lift_mark" then
			directions(p, stage)
			CreatureObject(p):sendSystemMessage(objective(p, stage).hint)
		elseif action == "lift_withdraw" then
			for _, key in ipairs({"stage", "keeper", "len", "miri", "word", "tag", "method", "freight", "kit", "relayText"}) do
				deleteScreenPlayData(p, name, key)
			end
			Journal.clearWaypoint(p, route)
			for _, chapter in ipairs(chapters) do Journal.abort(p, chapter.key, false) end
		elseif action ~= "lift_confirm" then
			return convo:getScreen("away")
		end
		return screen
	elseif stage == "recruit" and page == "lift_" .. role then
		if role == "miri" and action == "lift_clamps" then return screen end
		if action == "lift_sign_" .. role then
			put(p, role, "1")
			advance(p, nextRecruit(p) == "terms" and "terms" or "recruit")
			return screen
		end
	elseif stage == "select" and role == "apprentice" then
		local method = action:match("^lift_pick_(%a+)$")
		if (method == "word" or method == "tag") and get(p, method) == "1" then
			put(p, "method", method)
			advance(p, "exam")
			return screen
		end
	elseif page == "lift_missed" and action == "lift_finish" then
		local bag = SceneObject(p):getSlottedObject("inventory")
		if not bag or SceneObject(bag):isContainerFullRecursive() then return convo:getScreen("lift_full") end
		local item = giveItem(bag, "object/tangible/item/con_drinking_glass_01.iff", -1)
		if not item then return convo:getScreen("lift_full") end
		SceneObject(item):setCustomObjectName(reward)
		advance(p, "done")
		return screen
	end
	local target = moves[page] and moves[page][action]
	if not target then return convo:getScreen("away") end
	if target ~= true then advance(p, target) end
	return screen
end

function Lift:start()
	Field.spawn(sites)
end

ChandrilaLiftMenu = {}

function ChandrilaLiftMenu:fillObjectMenuResponse(item, menu, p)
	if not menu then return end
	local site = Field.identify(sites, item, p)
	if not site then return end
	if history(p) then Field.menu(p, menu, site, get) end
	if ChandrilaKettle then ChandrilaKettle:radio(p, site, menu) end
end

function ChandrilaLiftMenu:handleObjectMenuSelect(item, p, option)
	local site = Field.identify(sites, item, p)
	if not site then return 0 end
	if history(p) then Field.use(p, site, option, get, put, advance) end
	if ChandrilaKettle and option >= 80 then ChandrilaKettle:radio(p, site, nil, option) end
	return 0
end
