-- Standalone Lua 5.3 from the Stardust-3 root.
local f = dofile("MMOCoreORB/bin/scripts/screenplays/tests/chandrila_story_fixture.lua")
local open, click, choose, reject = f.open, f.click, f.choose, f.reject
local obj, lift, menu = f.obj, ChandrilaSecondLift, ChandrilaLiftMenu
local world, count, retry, enabled, fail = {}, 0, false, false, true
local keys = {"sheet", "vase", "pavilion", "run", "channel"}
for i, id in ipairs(keys) do keys[i] = "quest/chandrila_lift_" .. id end
keys[6] = f.route
local sizes = {4, 4, 4, 3, 3, 5}
local prefix = "ChandrilaSecondLift:site:"

function LuaObjectMenuResponse(v) return v end
function isZoneEnabled(z) return enabled and z == "chandrila" end
function getWorldFloor(x, y, z) assert(z == "chandrila" and x < -5000 and y > 300) return 17 end
function writeData(k, v) f.slots[k] = v end
function getSceneObject(id) return world[id] end
function createEvent(ms, script, fn)
	assert(ms == 60000 and script == "ChandrilaSecondLift" and fn == "start")
	retry = true
end
function obj:getTemplateObjectPath() return self.path end
function obj:setObjectMenuComponent(c) assert(c == "ChandrilaLiftMenu") self.menu = c end
function obj:hasSkill(k) return self.skills and self.skills[k] end
function spawnSceneObject(zone, path, x, h, y, cell)
	assert(zone == "chandrila" and h == 17 and cell == 0)
	local file = assert(io.open("MMOCoreORB/bin/scripts/" .. path:gsub("%.iff$", ".lua")))
	file:close()
	if fail then fail = false return end
	count = count + 1
	local o = setmetatable({id = count, cell = 0, path = path, x = x, y = y}, {__index = obj})
	world[count] = o
	return o
end
local function site(key) return assert(world[f.slots[prefix .. key]], key) end
lift:start()
assert(count == 0)
enabled = true
lift:start()
assert(count == 4 and retry)
lift:start()
lift:start()
assert(count == 5)
local old = site("rig")
world[old.id] = nil
lift:start()
assert(count == 6 and site("rig") ~= old)

local function options(p, key)
	local list = {}
	function list:addRadialMenuItem(id, kind, text)
		assert(not self[id] and kind == 3 and #text > 0)
		self[id] = text
	end
	menu:fillObjectMenuResponse(site(key), list, p)
	return list
end
local function use(p, key, id, stage)
	p.cell = 0
	assert(options(p, key)[id], key .. " missing option " .. id .. " during " .. tostring(p.lift.stage))
	assert(menu:handleObjectMenuSelect(site(key), p, id) == 0)
	assert(p.lift.stage == stage, tostring(p.lift.stage) .. " expected " .. stage)
end
local function relog(p)
	local notices, verdict, stage, items = p.notices, p.stage, p.lift.stage, #p.bag
	p.last, p.book, p.wp = nil, {[f.other] = true}, {[f.other] = true}
	for _ = 1, 2 do
		ChandrilaOutsideBoat:playerLoggedIn(p)
		lift:playerLoggedIn(p)
	end
	assert(p.stage == verdict and p.lift.stage == stage and #p.bag == items and p.notices == notices)
	assert(p.wp[f.other] and p.book[f.other] and not p.wp[f.marker] and p.book[f.marker].done)
	assert(p.book[f.marker].past[verdict == "done_short" and 2 or 3])
end
local function journal(p, chapter, index)
	for i, key in ipairs(keys) do
		local q = p.book[key]
		if i < chapter then
			assert(q.done and not next(q.live))
			for n = 0, sizes[i] - 1 do assert(q.past[n]) end
		elseif i == chapter then
			assert(q and not q.done and q.live[index])
			for n = 0, sizes[i] - 1 do
				assert((not not q.live[n]) == (n == index) and (not not q.past[n]) == (n < index))
			end
		else
			assert(not q)
		end
	end
	assert((not not p.wp[f.route]) == (chapter <= 6))
end
local function start(verdict)
	local p = f.player()
	p.stage = "done_" .. verdict
	relog(p)
	open(p, "ilo", "after_ilo_" .. verdict)
	choose(p, "next_year lift_sheet lift_enlist")
	local q = p.book[keys[1]]
	assert(q.live[0] and q.live[1] and q.live[2] and not q.live[3])
	return p
end

local outsider = f.player()
for _, role in ipairs({"keeper", "len", "miri", "apprentice"}) do open(outsider, role, "lift_idle_" .. role) end
reject(outsider, f.contacts.ilo, "lift_enlist")
assert(not outsider.lift.stage)
local a = start("short")
local b = start("long")
open(a, "keeper", "lift_keeper")
click(a, "lift_sign_keeper")
open(a, "keeper", "lift_crew")
assert(a.lift.keeper and not b.lift.keeper)
open(a, "ilo", "lift_help")
click(a, "lift_mark")
open(a, "ilo", "lift_help")
choose(a, "lift_confirm lift_withdraw")
assert(not next(a.lift) and not a.wp[f.route] and not a.book[keys[1]] and a.book[f.marker].done)
assert(a.wp[f.other] and a.stage == "done_short" and b.book[keys[1]].live[0])

local runs = 0
for _, verdict in ipairs({"short", "long"}) do
for _, choice in ipairs({"word", "tag"}) do
for _, order in ipairs({"keeper len miri", "keeper miri len", "len miri keeper", "len keeper miri", "miri keeper len", "miri len keeper"}) do
	local p = start(verdict)
	local specialist = runs % 2 == 1
	if specialist then
		p.skills = {crafting_artisan_novice = true, outdoors_scout_novice = true,
			science_medic_novice = true, pilot_neutral_novice = true}
	end
	for role in order:gmatch("%a+") do
		open(p, role, "lift_" .. role)
		if role == "miri" then click(p, "lift_clamps") end
		click(p, "lift_sign_" .. role)
		relog(p)
		assert(p.lift[role] == "1")
	end
	journal(p, 1, 3)
	open(p, "ilo", verdict == "short" and "lift_pay" or "lift_log")
	if verdict == "long" then click(p, "lift_six") end
	choose(p, "lift_roster lift_to_house")
	journal(p, 2, 0)
	open(p, "miri", "lift_vase")
	click(p, "lift_borrow")
	assert(not options(p, "rig")[20]) -- wrong cell
	p.cell = 0
	menu:handleObjectMenuSelect(old, p, 20)
	menu:handleObjectMenuSelect(site("north"), p, 20)
	p.distance = 8
	menu:handleObjectMenuSelect(site("rig"), p, 20)
	p.distance, p.combat = 2, true
	menu:handleObjectMenuSelect(site("rig"), p, 20)
	p.combat = false
	assert(p.lift.stage == "fill")
	use(p, "rig", 20, "trace")
	if specialist then
		assert(options(p, "rig")[22])
		p.skills.crafting_artisan_novice = nil
		menu:handleObjectMenuSelect(site("rig"), p, 22)
		assert(p.lift.stage == "trace")
		p.skills.crafting_droidengineer_novice = true
		use(p, "rig", 22, "hold")
	else
		assert(not options(p, "rig")[22])
		use(p, "rig", 21, "weigh")
		relog(p)
		use(p, "rig", 23, "listen")
		use(p, "rig", 24, "hold")
	end
	use(p, "rig", 25, "hold")
	use(p, "rig", 26, "hold")
	use(p, "rig", 27, "test")
	use(p, "rig", 28, "call")
	journal(p, 3, 0)
	open(p, "visitor", "lift_call")
	click(p, "lift_lamps")
	use(p, "south", specialist and 31 or 30, "pair")
	relog(p)
	journal(p, 3, 2)
	use(p, "north", specialist and 33 or 32, "ask")
	open(p, "apprentice", "lift_ask")
	click(p, specialist and "lift_fix" or "lift_count")
	click(p, "lift_fixed")
	open(p, "dena", "lift_lesson")
	click(p, "lift_try")
	journal(p, 4, 1)
	open(p, "apprentice", "lift_pending")
	reject(p, f.contacts.apprentice, "lift_pick_word")
	use(p, "north", 47, "field")
	if choice == "word" or specialist then
		use(p, "north", 42, "field")
		use(p, "north", 43, "field")
		use(p, "north", 44, "select")
	end
	if choice == "tag" or specialist then
		local current = p.lift.stage
		use(p, "kit", 41, current)
		assert(not options(p, "north")[46])
		relog(p)
		use(p, "freight", 40, current)
		use(p, "north", 45, current)
		use(p, "north", 46, "select")
	end
	journal(p, 4, 2)
	open(p, "apprentice", specialist and "lift_either" or "lift_" .. choice .. "s")
	click(p, "lift_pick_" .. choice)
	relog(p)
	assert(p.lift.method == choice)
	journal(p, 5, 0)
	use(p, "north", specialist and 51 or 50, "release")
	use(p, "north", 52, "release")
	relog(p)
	journal(p, 5, 1)
	use(p, "north", specialist and 55 or (choice == "word" and 53 or 54), "sign")
	open(p, "dena", "lift_sign")
	choose(p, "lift_personal lift_certify")
	journal(p, 6, 0)
	open(p, "ilo", "lift_leave")
	click(p, "lift_depart")
	open(p, "ilo", "lift_radio")
	use(p, "south", 60, "pickup")
	use(p, "south", 61, "pickup")
	use(p, "south", 62, "live")
	relog(p)
	use(p, "south", 63, "flight")
	assert(p.message:find(choice == "tag" and "Tag 12" or "visitor"))
	use(p, "south", specialist and 65 or 64, "report")
	use(p, "south", 66, "report")
	use(p, "south", 67, "witness")
	use(p, "south", 68, "witness")
	use(p, "south", 69, "home")
	journal(p, 6, 4)
	open(p, "ilo", "lift_home")
	reject(p, f.contacts.ilo, "lift_finish")
	click(p, "lift_missed")
	p.bag.full = true
	click(p, "lift_finish", "lift_full")
	p.bag.full, p.bag.fail = false, true
	relog(p)
	open(p, "ilo", "lift_missed")
	click(p, "lift_finish", "lift_full")
	assert(#p.bag == 0)
	p.bag.fail = false
	open(p, "ilo", "lift_missed")
	click(p, "lift_finish")
	reject(p, f.contacts.ilo, "lift_finish")
	relog(p)
	journal(p, 7)
	assert(p.stage == "done_" .. verdict and p.lift.stage == "done")
	open(p, "ilo", "lift_after")
	open(p, "miri", "lift_after_miri")
	if verdict == "short" then open(p, "len", "lift_after_len") else open(p, "apprentice", "lift_after_kes") end
	if choice == "word" then open(p, "visitor", "lift_after_visitor") else open(p, "dena", "lift_after_dena") end
	use(p, "north", choice == "word" and 71 or 73, "done")
	use(p, "north", choice == "word" and 70 or 72, "done")
	if choice == "word" then
		assert(not options(p, "kit")[41])
		use(p, "north", 42, "done")
		relog(p)
		use(p, "north", 44, "done")
	else
		assert(not options(p, "north")[42])
		use(p, "freight", 40, "done")
		use(p, "kit", 41, "done")
		use(p, "north", 46, "done")
	end
	assert(p.lift.replay == "0" and p.lift.method == choice)
	journal(p, 7)
	assert(#p.bag == 1 and p.bag[1].path == "object/tangible/item/con_drinking_glass_01.iff")
	assert(p.bag[1].label == "The Second Lift - The Walking Club's Twelfth Cup")
	assert(b.lift.stage == "recruit" and not b.lift.method and #b.bag == 0)
	runs = runs + 1
end
end
end
local n = 0
for id in pairs(f.screens) do
	if id:match("^lift_") then
		assert(f.seen[id], "Unvisited screen " .. id)
		n = n + 1
	end
end
print("The Second Lift passed: " .. runs .. " routes, " .. n .. " screens, equipment, relogs, withdrawal, skill checks and one cup")
