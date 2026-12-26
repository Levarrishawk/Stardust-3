local Journal = require("managers.quest.journal")
local Jobs = require("screenplays.quests.chandrila_rescue_calls")
local World = require("screenplays.quests.chandrila_rescue_scene")
local Actions = require("screenplays.quests.chandrila_rescue_actions")
local name, zone = "ChandrilaKettle", "chandrila"
local route = Jobs[1].key
local posts = {
	south = {x = -5239, y = 323, id = 1, label = "Nayli pavilion receiver"},
	north = {x = -5016, y = 4072, id = 2, label = "Northern field receiver"}
}

ChandrilaKettle = ScreenPlay:new {numberOfActs = 1, screenplayName = name}
local Duty = ChandrilaKettle
registerScreenPlay(name, false)

local function get(p, key)
	return readScreenPlayData(p, name, key) or ""
end

local function number(p, key)
	return tonumber(get(p, key)) or 0
end

local function put(p, key, value)
	writeScreenPlayData(p, name, key, tostring(value))
end

local function qualified(p)
	return p and SceneObject(p):isPlayerCreature() and CreatureObject(p):getPlayerObject()
		and readScreenPlayData(p, "ChandrilaSecondLift", "stage") == "done"
end

local function tell(p, message)
	CreatureObject(p):sendSystemMessage(message)
end

local function count(p, index)
	return number(p, "closed" .. index)
end

local function distinct(p)
	local n = 0
	for index in ipairs(Jobs) do
		if count(p, index) > 0 then n = n + 1 end
	end
	return n
end

local function log(p)
	local lines, people = {}, 0
	for i, job in ipairs(Jobs) do
		local n = count(p, i)
		table.insert(lines, job.title .. " (" .. n .. ")")
		people = people + n * job.people
	end
	tell(p, "Gladean relief watch - " .. people .. " people returned. " .. table.concat(lines, ", "))
	local last = Jobs[number(p, "last")]
	if last then tell(p, last.thanks) end
	if distinct(p) == #Jobs and get(p, "stove") ~= "1" then
		tell(p, "The walking club has something for you. Ask Miri Renn in the house east of Nayli pavilion.")
	end
end

-- Ilo and Miri use the existing validated conversation contacts, including
-- the walking club's cell check. The award never depends on the current call.
function Duty:talk(p, page, action, convo, screen)
	if not qualified(p) then return convo:getScreen("away") end
	if page == "lift_after" and action == "rescue_guide" then
		if number(p, "active") == 0 then
			local s = posts.south
			Journal.waypoint(p, route, zone, s.x, 0, s.y, s.label, "Leave the Kettle On - rescue dispatch")
		end
		return screen
	end
	if page ~= "lift_after_miri" or action ~= "rescue_stove" then return convo:getScreen("away") end
	if get(p, "stove") == "1" then return convo:getScreen("rescue_thanks") end
	if distinct(p) < #Jobs then
		log(p)
		return convo:getScreen("rescue_round")
	end
	local bag = SceneObject(p):getSlottedObject("inventory")
	if not bag or SceneObject(bag):isContainerFullRecursive() then return convo:getScreen("rescue_full") end
	local item = giveItem(bag, "object/tangible/furniture/decorative/portable_stove.iff", -1)
	if not item then return convo:getScreen("rescue_full") end
	put(p, "stove", 1)
	SceneObject(item):setCustomObjectName("Leave the Kettle On - Walking Club Field Stove")
	return screen
end

local function prefix(owner, serial)
	return name .. ":" .. owner .. ":" .. serial .. ":"
end

local function pay(index)
	return index <= 3 and 150 or 400
end

local function dispatch(p, index, serial, post, version, step)
	local job = Jobs[index]
	if not job or not posts[post] or not job.variants[version] or not job.tasks[step] then return end
	local owner = SceneObject(p):getObjectID()
	return {owner = owner, number = serial, prefix = prefix(owner, serial), index = index,
		post = posts[post], min = index <= 3 and 150 or 700, max = index <= 3 and 450 or 1300,
		job = job, step = step, task = job.tasks[step], variant = job.variants[version]}
end

local function active(p)
	local i = number(p, "active")
	if i == 0 then return end
	local run = dispatch(p, i, number(p, "serial"), get(p, "post"), number(p, "version"), number(p, "step"))
	if run then
		run.x, run.y = tonumber(get(p, "x")), tonumber(get(p, "y"))
		run.method = get(p, "method")
	end
	return run
end

local function sync(p, run, fresh)
	local key = run.job.key
	if Journal.done(p, key) or (fresh and Journal.active(p, key)) then
		Journal.regrant(p, key, fresh)
	elseif not Journal.active(p, key) then
		Journal.begin(p, key, fresh)
	end
	for n = 0, run.step - 2 do
		if not Journal.taskDone(p, key, n) then Journal.task(p, key, n, "complete", false) end
	end
	if not Journal.taskActive(p, key, run.step - 1) then
		Journal.task(p, key, run.step - 1, "active", false)
	end
end

local function mark(p, run)
	local task = run.task
	local item = World.find(run, Actions.target(run))
	if not item then return end
	local label = run.job.title .. " - " .. task[2]
	Journal.waypoint(p, route, zone, SceneObject(item):getWorldPositionX(), 0,
		SceneObject(item):getWorldPositionY(), label, task[3])
end

local function restore(p, run, quiet)
	if World.restore(run) then
		put(p, "x", run.x)
		put(p, "y", run.y)
		mark(p, run)
		if not quiet then tell(p, run.task[3]) end
		return true
	end
	Journal.clearWaypoint(p, route)
	tell(p, "Your dispatch is saved. Use Restore marker at either receiver to request a clear rendezvous.")
	return false
end

-- Reopening a receiver, transferring and changing stations do not roll new evidence.
local function offer(p, first)
	local n = count(p, first) + count(p, first + 1) + count(p, first + 2)
	return first + n % 3
end

local function accept(p, post, index)
	if number(p, "active") ~= 0 then return end
	local serial = number(p, "serial") + 1
	local version = 1 + count(p, index) % 2
	local run = dispatch(p, index, serial, post, version, 1)
	if not World.restore(run) then
		tell(p, "No clear approach available. The same call is waiting at either receiver.")
		return
	end
	put(p, "serial", serial)
	put(p, "post", post)
	put(p, "version", version)
	put(p, "step", 1)
	put(p, "x", run.x)
	put(p, "y", run.y)
	put(p, "method", readScreenPlayData(p, "ChandrilaSecondLift", "method") == "word" and "word" or "tag")
	put(p, "active", index)
	sync(p, run, true)
	mark(p, run)
	tell(p, "Dispatch " .. serial .. " - " .. run.job.title .. ". " .. run.task[3])
end

local function finish(p, run, complete)
	if number(p, "active") ~= run.index or number(p, "serial") ~= run.number then return end
	put(p, "active", 0)
	if complete then
		put(p, "closed" .. run.index, count(p, run.index) + 1)
		put(p, "last", run.index)
		CreatureObject(p):addBankCredits(pay(run.index), true)
		Journal.complete(p, run.job.key, true)
		tell(p, run.job.title .. " - " .. run.job.people .. " returned. " .. pay(run.index) .. " credits deposited.")
		tell(p, run.job.thanks)
		if distinct(p) == #Jobs and get(p, "stove") ~= "1" then
			tell(p, "All six calls complete. Visit Miri at the walking club house in Nayli for your field stove.")
		end
	else
		if count(p, run.index) > 0 then
			-- A transfer on a repeat leaves the previous completed entry in the journal.
			run.step = #run.job.tasks
			sync(p, run, false)
			Journal.complete(p, run.job.key, false)
		else
			Journal.abort(p, run.job.key, false)
		end
		tell(p, "The duty ranger has taken the call. No payment issued. This case stays in rotation.")
	end
	Journal.clearWaypoint(p, route)
	World.clear(run)
end

-- The two existing radios own actions 20-73 for training and replay. Dispatch
-- actions are independent and only the validated radio handler calls this entry.
function Duty:radio(p, site, menu, option)
	local station = posts[site]
	if not station or not qualified(p) then return end
	local run = active(p)
	local preview = name .. ":preview:" .. SceneObject(p):getObjectID()
	local function add(n, text)
		if menu then LuaObjectMenuResponse(menu):addRadialMenuItem(n, 3, text) end
	end
	add(80, "Read the relief duty log")
	if option == 80 then log(p) return end
	if run then
		add(81, "Repeat briefing - " .. run.job.title)
		add(82, "Resume call / restore marker")
		add(83, "Transfer to the duty ranger")
		if option == 81 then
			tell(p, run.job.brief)
			tell(p, run.task[3])
		elseif option == 82 then
			sync(p, run, false)
			restore(p, run, false)
		elseif option == 83 then
			writeData(run.prefix .. "confirm", station.id)
			tell(p, "Reopen this receiver to confirm transfer. No credit will be paid.")
		end
		if readData(run.prefix .. "confirm") == station.id then
			add(84, "Confirm transfer without pay")
			add(85, "Keep my call")
			if option == 84 then finish(p, run, false)
			elseif option == 85 then deleteData(run.prefix .. "confirm") end
		end
		return
	end
	for _, first in ipairs({1, 4}) do
		local index = offer(p, first)
		local job = Jobs[index]
		local label = first == 1 and "Local" or "Field"
		local choice = station.id * 10 + index
		add(90 + index, label .. " brief - " .. job.title .. " (" .. pay(index) .. " cr)")
		if option == 90 + index then
			writeData(preview, choice)
			tell(p, job.brief)
			tell(p, (first == 1 and "150-450 m, about 5-8 minutes." or "700-1300 m, about 10-15 minutes.")
				.. " Reopen this radio to accept. Close the report in the field.")
		end
		if readData(preview) == choice then
			add(100 + index, "Accept - " .. job.title)
			if option == 100 + index then
				deleteData(preview)
				accept(p, site, index)
				return
			end
		end
	end
end

ChandrilaRescueMenu = {}

local function interact(item, p, menu, option)
	if not qualified(p) then return end
	local run = active(p)
	if not run then return end
	local slot = World.identify(run, p, item)
	if not slot then return end
	for _, row in ipairs(Actions.options(p, run, slot)) do
		if menu then
			LuaObjectMenuResponse(menu):addRadialMenuItem(row[1], 3, row[2])
		elseif option == row[1] then
			writeData(run.prefix .. "last", getTimestamp())
			deleteData(run.prefix .. "confirm")
			if run.task[6] == "report" then
				finish(p, run, true)
			elseif Actions.act(p, run, row[3]) then
				run.step = run.step + 1
				run.task = run.job.tasks[run.step]
				put(p, "step", run.step)
				sync(p, run, false)
				restore(p, run, false)
			end
			return
		end
	end
end

function ChandrilaRescueMenu:fillObjectMenuResponse(item, menu, p)
	if menu then interact(item, p, menu) end
end

function ChandrilaRescueMenu:handleObjectMenuSelect(item, p, option)
	interact(item, p, nil, option)
	return 0
end

function Duty:playerLoggedIn(p)
	if not qualified(p) then return end
	local run = active(p)
	if not run then return end
	sync(p, run, false)
	restore(p, run, true)
end

function Duty:playerLoggedOut(p)
	if not p then return end
	deleteData(name .. ":preview:" .. SceneObject(p):getObjectID())
	local run = active(p)
	if run then World.clear(run) end
end

-- An abandoned scene can expire, never the player's saved assignment. Old
-- callbacks cannot remove a new dispatch or a reconstructed copy of this one.
function Duty:checkSite(_, args)
	local owner, serial, index, anchor = args:match("^(%d+):(%d+):(%d+):(%d+)$")
	local job = Jobs[tonumber(index)]
	if not job then return end
	local key = prefix(owner, serial)
	if readData(key .. "anchor") ~= tonumber(anchor) then return end
	local p = getSceneObject(tonumber(owner))
	if not p or not qualified(p) or number(p, "serial") ~= tonumber(serial) or number(p, "active") ~= tonumber(index)
			or getTimestamp() - readData(key .. "last") > 1800 then
		World.clear({job = job, prefix = key})
		if p and qualified(p) and number(p, "serial") == tonumber(serial) and number(p, "active") == tonumber(index) then
			Journal.clearWaypoint(p, route)
			tell(p, "Your rescue is still assigned. Restore it at either park receiver.")
		end
		return
	end
	local run = active(p)
	if not run then return end
	local id = readData(key .. "following")
	if id ~= 0 then
		local walker = World.find(run, "guest")
		if not walker or SceneObject(p):getZoneName() ~= zone or SceneObject(p):getParentID() ~= 0
				or SceneObject(p):getDistanceTo3d(walker) > 64 or not run.x or not run.y
				or (SceneObject(p):getWorldPositionX() - run.x)^2 + (SceneObject(p):getWorldPositionY() - run.y)^2 > 64^2 then
			World.stop(run)
		end
	end
	createEvent(60000, name, "checkSite", nil, args)
end
