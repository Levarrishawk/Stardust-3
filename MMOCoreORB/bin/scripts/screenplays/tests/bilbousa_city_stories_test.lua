-- Standalone Lua 5.3 from Stardust-3 root. Exercise actual roster registration,
-- conversation links, shared topics and datapad helper with a local fake world.
local root = "MMOCoreORB/bin/scripts/"
package.path = root .. "?.lua;" .. package.path
local function inherit(self, fields) return setmetatable(fields, {__index = self}) end
local function identity(p) return p end
Object, Creature, ScreenPlay = {new = inherit}, {new = inherit}, {new = inherit}
CreatureObject, SceneObject, AiAgent, PlayerObject = identity, identity, identity, identity
LuaConversationTemplate, LuaConversationScreen, LuaConversationSession, LuaObjectMenuResponse = identity, identity, identity, identity
NAME_TAG, NONE, AIENABLED, INVULNERABLE, CONVERSABLE, INTERESTING, AI_STATIC, WAYPOINT_YELLOW = 1, 0, 2, 4, 8, 16, 32, 7
local case = "BilbousaCityStories"
local berth = "quest/bilbousa_shadow_on_the_next_berth"
local drinks = "quest/bilbousa_whos_buying"
local refund = "quest/bilbousa_absolutely_no_refunds"
local world, data, cast, templates, props, conversations = {}, {}, {}, {}, {}, {}
local enabled, nextId, missing, retry = false, 100, true
local actor = {}
local function make(t)
	nextId = nextId + 1
	t.id = t.id or nextId
	world[t.id] = inherit(actor, t)
	return t
end
function getSceneObject(id) return world[id] end
function deleteData(k) data[k] = nil end
function readData(k) return data[k] or 0 end
function writeData(k, v) data[k] = v end
function readScreenPlayData(p, name, field) return p.saved[name] and p.saved[name][field] or "" end
function writeScreenPlayData(p, name, field, v)
	p.saved[name] = p.saved[name] or {}
	p.saved[name][field] = v
end
function clearScreenPlayData(p, name) p.saved[name] = nil end
function getHashCode(s) return s end
function actor:hasEffectiveSkill(s) return self.master and s == "combat_bountyhunter_master" end
function registerScreenPlay(n, active) assert(_G[n] and active) end
function isZoneEnabled(z) return enabled and z == "hutta" end
function getWorldFloor(x, y, z) assert(isZoneEnabled(z) and x and y) return 80 end
function createEvent(ms, name, method, p, args)
	if name == "BilbousaStreetLife" then return end
	assert(ms == 60000 and name == case and method == "start" and not p and args == "")
	retry = true
end
-- Match the two uint16 task fields used by PlayerQuestData. Quest activation
-- starts task 0, reactivating a completed task clears its old completion.
local function bit(k, n)
	assert(k ~= nil and n >= 0 and n < 16)
	return 1 << n
end
function actor:isJournalQuestActive(k) assert(k ~= nil) return self.log[k] and not self.log[k].done end
function actor:isJournalQuestComplete(k) assert(k ~= nil) return self.log[k] and self.log[k].done end
function actor:activateJournalQuest(k)
	assert(k ~= nil and not self.log[k])
	self.log[k] = {active=1, complete=0}
end
function actor:clearJournalQuest(k) assert(k ~= nil) self.log[k] = nil end
function actor:completeJournalQuest(k)
	assert(k ~= nil and self.log[k].active == 0)
	self.log[k].done = true
end
function actor:isJournalQuestTaskActive(k, n) return self.log[k].active & bit(k,n) ~= 0 end
function actor:isJournalQuestTaskComplete(k, n) return self.log[k].complete & bit(k,n) ~= 0 end
function actor:activateJournalQuestTask(k, n)
	local j, b = self.log[k], bit(k,n)
	j.active, j.complete = j.active | b, j.complete & ~b
end
function actor:completeJournalQuestTask(k, n)
	local j, b = self.log[k], bit(k,n)
	assert(j.active & b ~= 0)
	j.active, j.complete = j.active & ~b, j.complete | b
end
function actor:clearJournalQuestTask(k, n)
	local j, b = self.log[k], bit(k,n)
	j.active, j.complete = j.active & ~b, j.complete & ~b
end

function actor:getObjectID() return self.id end
function actor:getZoneName() return self.zone or "hutta" end
function actor:getParentID() return self.cell or 0 end
function actor:isBuildingObject() return self.building end
function actor:isCellObject() return self.room end
function actor:isAiAgent() return self.template ~= nil end
function actor:isPlayerCreature() return self.player end
function actor:getCreatureTemplateName() return self.template end
function actor:isDead() return self.dead end
function actor:isIncapacitated() return self.down end
function actor:isInCombat() return self.combat end
function actor:getPlayerObject() if not self.offline then return self end end
function actor:getDistanceTo3d(o) return ((self.x-o.x)^2 + (self.y-o.y)^2 + (self.h-o.h)^2)^.5 end
actor.getDistanceTo = actor.getDistanceTo3d
function actor:setCustomObjectName(name) self.name = name end
function actor:setObjectMenuComponent(menu) self.menu = menu end
function actor:setMoodString(mood) self.mood = mood end
function actor:addObjectFlag(flag) self.flag = flag end
function actor:sendSystemMessage(message) assert(#message > 0) self.message = message end
function actor:removeWaypointBySpecialType(k) self.wp[k] = nil end
function actor:addWaypoint(z, label, desc, x, h, y, color, active, notify, k)
	assert(not self.wp[k] and isZoneEnabled(z) and h == 0 and color == 7 and active and notify)
	self.wp[k] = {zone = z, x = x, y = y, text = label .. desc}
	return 1
end
function actor:addBankCredits(value, notify) assert(notify and value > 0) self.bank = self.bank + value end
function actor:addRadialMenuItem(id, kind, text) assert(kind == 3 and text ~= "") self[id] = text end
function actor:getConversationSession() return self end
function actor:getLastConversationScreen() return self.last end
local floors = {
	[390000021]=-0.895, [390000068]=-0.05, [390000071]=-0.05, [390000076]=1, [390000079]=1.3,
	[390000081]=1.6, [390000083]=1.6, [390000084]=1.6, [390000167]=3
}
function spawnSceneObject(z, path, x, h, y, cell, a)
	local floor = floors[cell]
	if cell == 390000079 then
		-- The cafe counter is on the raised platform above Ossu's floor.
		assert(x == 15 and y == 14.4 and a == math.rad(270))
		floor = 1.6
	end
	assert(isZoneEnabled(z) and (cell == 0 and h == 80 or world[cell] and h == floor) and type(a) == "number")
	if missing and path:find("terminal") then return end
	local prop = make{zone = z, cell = cell, x = x, y = y, h = h, path = path}
	table.insert(props, prop)
	return prop
end
function spawnMobile(z, t, delay, x, h, y, a, cell)
	assert(isZoneEnabled(z) and delay == 0)
	local npc = make{zone = z, template = t, x = x, y = y, h = h, cell = cell}
	assert(templates[t], t)
	if t:match("^bilbousa_") then
		cast[t:sub(10)] = npc
	end
	return npc
end
CreatureTemplates = {}
function CreatureTemplates:addCreatureTemplate(t, k) templates[k] = t end
dofile(root .. "mobile/townsperson/commoner.lua")
dofile(root .. "mobile/hutta/bilbousa_residents.lua")
dofile(root .. "mobile/hutta/bilbousa_city_stories.lua")
dofile(root .. "mobile/conversation.lua")
function addConversationTemplate(n, template)
	conversations[n] = template
	local pages = {}
	for _, s in ipairs(template.screens) do
		assert(not pages[s.id] and #s.customDialogText > 0 and #s.options <= 5)
		assert((s.stopConversation == "true") == (#s.options == 0))
		pages[s.id] = s
	end
	for _, page in pairs(pages) do
		for _, option in ipairs(page.options) do assert(pages[option[2]], option[2]) end
	end
	template.pages = pages
end
function ConvoTemplate:getScreen(id) return assert(self.pages[id], id) end
function ConvoScreen:getScreenID() return self.id end
function ConvoScreen:getOptionLink(i) return assert(self.options[i+1])[2] end
function ConvoScreen:cloneScreen() return inherit(self, {}) end
function ConvoScreen:setCustomDialogText(text) self.customDialogText = text end
dofile(root .. "mobile/conversations/hutta/bilbousa_city_stories.lua")
dofile(root .. "mobile/conversations/hutta/bilbousa_black_list.lua")
dofile(root .. "mobile/conversations/hutta/bilbousa_matter_of_interest.lua")
dofile(root .. "mobile/conversations/hutta/bilbousa_house_always_wins.lua")
dofile(root .. "mobile/conversations/hutta/bilbousa_hutt_behind_the_curtain.lua")
dofile(root .. "mobile/conversations/hutta/bilbousa_tin_finch.lua")
dofile(root .. "screenplays/conv_handler.lua")
dofile(root .. "screenplays/cities/bilbousa_street_life.lua")
dofile(root .. "screenplays/quests/bilbousa_tin_finch.lua")
dofile(root .. "screenplays/quests/bilbousa_third_bell.lua")
dofile(root .. "screenplays/quests/bilbousa_matter_of_interest.lua")
dofile(root .. "screenplays/quests/bilbousa_nothing_to_declare.lua")
dofile(root .. "screenplays/quests/bilbousa_black_list.lua")
dofile(root .. "screenplays/quests/bilbousa_hutt_behind_the_curtain.lua")
dofile(root .. "screenplays/quests/bilbousa_house_always_wins.lua")
dofile(root .. "screenplays/quests/bilbousa_city_stories.lua")
local quest, menu = BilbousaCityStories, BilbousaStoriesMenu
quest:start()
assert(#props == 0)
enabled = true
for b, cell in pairs({[390000018]=390000021, [390000074]=390000080}) do
	make{id=b, building=true}
	make{id=cell, room=true, cell=b}
end
BilbousaStreetLife:start()
assert(cast.gunner and cast.scrapper and cast.oddsman and cast.morru)
quest:start()
assert(retry and cast.bar_cashier and cast.clone_customer)
local cashier = cast.bar_cashier
make{id=390000066, building=true}
make{id=390000068, room=true, cell=390000066}
make{id=390000071, room=true, cell=390000066}
assert(not cast.palace_chef and not cast.concierge)
for _, cell in ipairs({390000076, 390000079, 390000081, 390000083, 390000084}) do
	make{id=cell, room=true, cell=390000074}
end
make{id=390000155, building=true}
make{id=390000167, room=true, cell=390000155}
missing = false
quest:start()
quest:start()
assert(#props == 36 and cast.bar_cashier == cashier and cashier.flag == AI_STATIC)
for _, role in ipairs({"hauler", "bar_cashier", "clone_customer", "dealer", "hutt"}) do
	local spec = templates[cast[role].template]
	assert(spec.optionsBitmask & CONVERSABLE ~= 0 and spec.conversationTemplate == "bilbousa_city_stories")
end
local function site(name)
	local o = assert(world[readData(case .. ":site:" .. name)])
	assert(o.menu == "BilbousaStoriesMenu" and o.name)
	return o
end
local function player()
	return make{player=true, saved={}, log={}, wp={other=true}, bank=0}
end
local function move(p, o)
	p.x, p.h, p.y, p.cell, p.zone = o.x, o.h, o.y, o.cell, o.zone
end
local function say(p, role, opening, ...)
	local npc = assert(cast[role], role)
	local convo = assert(conversations[templates[npc.template].conversationTemplate])
	local dialog = assert(_G[convo.luaClassHandler])
	move(p, npc)
	p.last = nil
	local function show(i, expected)
		local s = dialog:getNextConversationScreen(convo, p, i, npc)
		p.last = dialog:runScreenHandlers(convo, p, npc, i, s)
		assert(p.last.id == expected, role .. " expected " .. expected .. " got " .. p.last.id)
	end
	show(-1, opening)
	for _, target in ipairs({...}) do
		local index
		local link = target
		if role == "gunner" and (p.last.id == "bs_booth" or not p.last.id:match("^bs_")) and target:match("^bs_") and target ~= "bs_coaster" and target ~= "bs_later" then
			link = "bs_job"
		end
		if (role == "buyer" or role == "scrapper") and target:match("^bs_") and not p.last.id:match("^bs_") then link = "bs_job" end
		if target == "offer" or target == "decision" or target == "idle_gunner" or target == "booth" then link = "bs_resume" end
		if target == "bl_locked" or target == "bl_cloner" then link = "bl_open" end
		for i, option in ipairs(p.last.options) do if option[2] == link then index = i-1 end end
		show(assert(index, target), target)
	end
	return p.last.customDialogText
end

local function use(p, name, id)
	local o = site(name)
	move(p, o)
	local response = inherit(actor, {})
	menu:fillObjectMenuResponse(o, response, p)
	assert(response[id], name .. " selection " .. id)
	assert(menu:handleObjectMenuSelect(o, p, id) == 0)
end

local function replay(p, role, action)
	local c = conversations[templates[cast[role].template].conversationTemplate]
	return _G[c.luaClassHandler]:runScreenHandlers(c, p, cast[role], 0, c:getScreen("bs_" .. action)).id
end

local function check(p, key, i)
	local log = assert(p.log[key])
	assert(p.wp.other)
	if i <= 5 then
		local mask = 1 << (i-1)
		assert(log.active == mask and log.complete == mask - 1 and not log.done and p.wp[key])
	else
		assert(log.active == 0 and log.complete == 31 + (1 << (i-1)) and log.done and not p.wp[key])
	end
end

local function begin(p)
	say(p, "hauler", "bs_berth", "bs_appeal")
	say(p, "bar_cashier", "bs_drinks", "bs_audit")
	say(p, "clone_customer", "bs_refund", "bs_claim")
	for _, k in ipairs({berth, drinks, refund}) do check(p, k, 1) end
end

-- Original interviews, including all five original release choices, still work.
local a, b = player(), player()
say(a, "clerk", "offer")
say(a, "gunner", "idle_gunner")
say(a, "slicer", "bl_locked")
begin(a)
say(a, "clerk", "bs_clerk", "offer", "later")
a.saved.BilbousaTinFinch = {stage="decision"}
say(a, "clerk", "bs_clerk", "decision")
assert(#a.last.options == 5)
a.saved.BilbousaTinFinch.stage = "booth"
say(a, "gunner", "bs_booth", "booth")
a.saved.BilbousaTinFinch = {stage="done_workers", witness="sealed"}
assert(say(a, "gunner", "bs_booth"):find("kept my name"))
a.saved.BilbousaTinFinch.witness = "named"
assert(say(a, "gunner", "bs_booth"):find("Guild book"))
use(a, "archive", 26)
say(a, "slicer", "bs_slicer", "bl_locked")
a.master, a.saved.BilbousaBlackList = true, {stage="cloner"}
say(a, "slicer", "bs_slicer", "bl_cloner", "bl_venn", "bl_compare")
assert(a.saved.BilbousaBlackList.stage == "registry")
check(a, refund, 2)
a.saved.BilbousaBlackList.stage = "done_guild"
assert(say(a, "slicer", "bs_slicer"):find("Sorn"))
say(a, "slicer", "bs_slicer", "bs_brace")
say(a, "slicer", "bl_idle")
check(a, refund, 3)
a.wp[drinks] = nil
say(a, "bar_cashier", "bs_working", "bs_directions")
check(a, drinks, 1)
say(a, "hauler", "bs_working", "bs_confirm", "bs_withdraw")
assert(not a.log[berth] and not a.wp[berth] and not a.saved.BilbousaBerth)
say(a, "hauler", "bs_berth", "bs_appeal")
check(a, drinks, 1)
check(a, refund, 3)
assert(not next(b.log) and not next(b.saved))
begin(b)
say(b, "clerk", "bs_clerk")
b.x = b.x + 8
assert(replay(b, "clerk", "invoice") == "away")
move(b, cast.clerk)
local id = readData("BilbousaStreetLife:tolls:3")
writeData("BilbousaStreetLife:tolls:3", cast.hutt.id)
assert(replay(b, "clerk", "invoice") == "away")
writeData("BilbousaStreetLife:tolls:3", id)
check(b, berth, 1)
say(b, "clerk", "bs_clerk", "bs_invoice")
check(b, berth, 2)
check(a, berth, 1)
move(b, site("four"))
b.combat = true
menu:handleObjectMenuSelect(site("four"), b, 20)
b.combat, b.cell = nil, 390000021
menu:handleObjectMenuSelect(site("four"), b, 20)
b.cell, b.zone = 0, "tatooine"
menu:handleObjectMenuSelect(site("four"), b, 20)
move(b, site("five"))
menu:handleObjectMenuSelect(site("five"), b, 21)
check(b, berth, 2)
use(b, "four", 20)
menu:handleObjectMenuSelect(site("four"), b, 20)
check(b, berth, 3)
move(b, cast.hauler)
assert(replay(b, "hauler", "lease") == "bs_away" and b.bank == 0)

local function finish(p, role, key, id, last, action, amount, position)
	local balance = p.bank
	check(p, key, 5)
	if role == "hauler" then
		move(p, cast.hutt)
		assert(replay(p, "hutt", "withdraw") == "bs_away")
		assert(replay(p, "hutt", action) == "bs_away")
	end
	say(p, role, "bs_" .. last, "bs_later")
	say(p, role, "bs_" .. last, "bs_" .. action)
	check(p, key, 5 + position)
	assert(quest:getCase(p, id) == action)
	assert(replay(p, role, action) == "bs_away")
	assert(replay(p, role, "withdraw") == "bs_away")
	assert(p.bank == balance + amount)
	say(p, role, "bs_after")
end

local fees, tabs, bills = {"fleet","skipper","lease"}, {"patrons","tips","split"}, {"erase","report","resell"}
for i = 1, 3 do
	for j = 1, 3 do
		for k = 1, 3 do
			local p = player()
			begin(p)
			say(p, "clerk", "bs_clerk", "bs_invoice")
			say(p, "gunner", "bs_booth", "bs_coaster")
			use(p, "archive", 26)
			say(p, "slicer", "bs_slicer", "bs_brace")
			use(p, "four", 20)
			use(p, "till", 22)
			check(p, drinks, 2)
			use(p, "till", 23)
			say(p, "dealer", "bs_dealer", "bs_stub")
			use(p, "five", 21)
			say(p, "hutt", "bs_hearing", "bs_weight")
			say(p, "hutt", "bs_hearing", "bs_duration")
			p.log = {}
			quest:playerLoggedIn(p)
			check(p, berth, 4)
			check(p, drinks, 4)
			check(p, refund, 3)
			use(p, "ward", 27)
			check(p, refund, 3)
			use(p, "ward", 28)
			move(p, site("archive"))
			menu:handleObjectMenuSelect(site("archive"), p, 26)
			check(p, refund, 4)
			use(p, "archive", 29)
			use(p, "box", 24)
			check(p, drinks, 4)
			use(p, "box", 25)
			say(p, "hutt", "bs_hearing", "bs_ruling")
			finish(p, "hauler", berth, "berth", "settle", fees[i], ({1400,1800,2300})[i], i)
			finish(p, "bar_cashier", drinks, "drinks", "tab", tabs[j], ({1400,1700,2200})[j], j)
			finish(p, "clone_customer", refund, "refund", "bill", bills[k], ({1500,2000,2500})[k], k)
			local earned = p.bank
			p.log = {}
			quest:playerLoggedIn(p)
			quest:playerLoggedIn(p)
			check(p, berth, 5+i)
			check(p, drinks, 5+j)
			check(p, refund, 5+k)
			assert(p.bank == earned and p.wp.other)
		end
	end
end
print("PASS Bilbousa city stories - 27 combinations, shared speakers, evidence, withdrawals, isolation, journal rebuilds and single payouts.")

-- Exercise the three jobs together, in every order and with all settlement
-- combinations. Keep the original speakers' other cases live during handoff.
local jobs = {
	crates = {key="quest/bilbousa_nine_crates_make_twelve", n=6, role="buyer", first="mi_buyer", last="freight",
		choices={"freighters", "hands", "short"}, pay={1700,1900,2300}},
	assembly = {key="quest/bilbousa_some_assembly_required", n=6, role="scrapper", first="idle_scrapper", last="title",
		choices={"restore", "decoy", "auction"}, pay={1800,2100,2500}},
	droid = {key="quest/bilbousa_the_last_honest_droid", n=5, role="customs_witness", last="custody",
		choices={"sworn", "sanctuary", "loop"}, pay={1600,1900,2200}}
}

local function state(p, id, step)
	local job = jobs[id]
	local log = assert(p.log[job.key], id)
	if step <= job.n then
		local mask = 1 << (step-1)
		assert(log.active == mask and log.complete == mask-1 and not log.done and p.wp[job.key], id)
	else
		assert(log.done and log.active == 0 and log.complete == (1 << job.n)-1 + (1 << (step-1)), id)
		assert(not p.wp[job.key])
	end
end

local function offer(p, id)
	if id == "crates" then say(p, "buyer", "mi_buyer", "bs_crates", "bs_recount")
	elseif id == "assembly" then say(p, "scrapper", "idle_scrapper", "bs_assembly", "bs_rebuild")
	else say(p, "customs_witness", "bs_droid", "bs_appeal_wipe") end
	state(p, id, 1)
end

local function shortcut(p, siteName, id, standard, prerequisite)
	local obj = site(siteName)
	move(p, obj)
	local options = inherit(actor, {})
	menu:fillObjectMenuResponse(obj, options, p)
	assert(options[standard])
	if quest:getCase(p, prerequisite) then
		use(p, siteName, id)
	else
		assert(not options[id])
		menu:handleObjectMenuSelect(obj, p, id)
		use(p, siteName, standard)
	end
end

local function solve(p, id, n)
	local job = jobs[id]
	local action = "bs_" .. job.choices[n]
	local before = p.bank
	if id == "crates" then
		use(p, "scale", 30)
		state(p, id, 1)
		shortcut(p, "scale", 50, 31, "droid")
		use(p, "ten", 32)
		use(p, "eleven", 33)
		shortcut(p, "twelve", 35, 34, "assembly")
		say(p, "raider", "bs_porter", "bs_carbon")
	elseif id == "assembly" then
		use(p, "shell", 36)
		use(p, "coils", 37)
		state(p, id, 2)
		shortcut(p, "coils", 39, 38, "crates")
		use(p, "shell", 40)
		menu:handleObjectMenuSelect(site("shell"), p, 36)
		state(p, id, 3)
		use(p, "shell", 41)
		use(p, "ignition", 42)
		say(p, "speeder_owner", "bs_owner", "bs_keepsake")
	else
		use(p, "wipe", 43)
		use(p, "lens", 44)
		use(p, "gate", 45)
		state(p, id, 3)
		shortcut(p, "gate", 47, 46, "crates")
		use(p, "wipe", 48)
		state(p, id, 4)
		use(p, "wipe", 49)
	end
	p.log[job.key] = nil
	quest:playerLoggedIn(p)
	state(p, id, job.n)
	if job.first then
		say(p, job.role, job.first, "bs_" .. job.last, action)
		say(p, job.role, job.first, "bs_after")
	else
		say(p, job.role, "bs_custody", action)
	end
	assert(replay(p, job.role, job.choices[n]) == "bs_away")
	assert(quest:getCase(p, id) == job.choices[n] and p.bank == before + job.pay[n])
	state(p, id, job.n+n)
end

local shared = player()
shared.saved.BilbousaMatterOfInterest = {stage="rival"}
shared.saved.BilbousaTinFinch = {stage="paint"}
say(shared, "buyer", "mi_rival", "bs_crates", "bs_recount")
say(shared, "scrapper", "paint", "bs_assembly", "bs_rebuild")
say(shared, "buyer", "mi_rival", "mi_later")
say(shared, "scrapper", "paint", "undercoat")
assert(shared.saved.BilbousaMatterOfInterest.stage == "rival" and shared.saved.BilbousaTinFinch.stage == "paint")
shared.saved.BilbousaMatterOfInterest.stage = "done_transfer"
say(shared, "buyer", "mi_buyer_after", "bs_working", "bs_directions")
say(shared, "scrapper", "paint", "bs_working", "bs_confirm", "bs_withdraw")
assert(not shared.log[jobs.assembly.key] and not shared.wp[jobs.assembly.key])
state(shared, "crates", 1)
local other = player()
offer(other, "crates")
use(other, "scale", 31)
move(other, site("ten"))
other.x = other.x + 12
menu:handleObjectMenuSelect(site("ten"), other, 32)
state(other, "crates", 2)
state(shared, "crates", 1)
assert(site("shell").path:find("landspeeder_x34") and cast.customs_witness.flag == AI_STATIC)
assert(templates.bilbousa_customs_witness.templates[1] == "object/mobile/3po_protocol_droid_silver.iff")

local runs = 0
for _, order in ipairs({
	{"crates","assembly","droid"}, {"crates","droid","assembly"},
	{"assembly","crates","droid"}, {"assembly","droid","crates"},
	{"droid","crates","assembly"}, {"droid","assembly","crates"}
}) do
	for i = 1, 3 do
		for j = 1, 3 do
			for k = 1, 3 do
				for _, ending in ipairs({"publish","racket"}) do
					local p, choices = player(), {crates=i, assembly=j, droid=k}
					if runs % 2 == 0 then
						for _, id in ipairs(order) do offer(p, id) end
					end
					for pos, id in ipairs(order) do
						if runs % 2 == 1 then offer(p, id) end
						solve(p, id, choices[id])
						if pos < 3 and quest:getCase(p, "droid") then
							say(p, "customs_witness", "bs_witness_file")
							assert(replay(p, "customs_witness", ending) == "bs_away")
						end
					end
					local before = p.bank
					assert(before == jobs.crates.pay[i] + jobs.assembly.pay[j] + jobs.droid.pay[k])
					local text = say(p, "customs_witness", "bs_match")
					assert(#text < 256 and text:find("Vulo Dray") and text:find(({"Kett", "unsigned", "carbon"})[i]))
					assert(text:find(({"Miri", "tracker", "ignition still"})[j]))
					assert(text:find(({"sworn", "uncut", "private memory"})[k]))
					say(p, "customs_witness", "bs_match", "bs_later")
					p.combat = true
					assert(replay(p, "customs_witness", ending) == "bs_away")
					p.combat = nil
					assert(p.bank == before)
					say(p, "customs_witness", "bs_match", "bs_" .. ending)
					assert(replay(p, "customs_witness", "publish") == "bs_away")
					assert(replay(p, "customs_witness", "racket") == "bs_away")
					p.log = {}
					quest:playerLoggedIn(p)
					quest:playerLoggedIn(p)
					say(p, "customs_witness", "bs_closed_file")
					assert(p.saved.BilbousaHonestDroid.disposition == ending)
					assert(p.bank == before + (ending == "publish" and 1200 or 1800) and p.wp.other)
					for key, job in pairs(jobs) do state(p, key, job.n + choices[key]) end
					runs = runs + 1
				end
			end
		end
	end
end
assert(runs == 324)
print("PASS stolen speeders - six orders, 27 combinations, both verdicts, optional clues, shared topics, recovery and one-time payment.")

-- The two cases at the cantina share both Skye and the till. Either can
-- advance or be withdrawn while the other retains its own journal and marker.
jobs.pocket = {key="quest/bilbousa_a_hole_in_his_pocket", n=6, role="pay_runner", last="purse",
	choices={"clear","amnesty","frame"}, pay={1700,1900,2300}}
jobs.smell = {key="quest/bilbousa_the_smell_of_money", n=5, role="changer", last="mint",
	choices={"recall","reserve","fence"}, pay={1600,2000,2400}}
jobs.gunners = {key="quest/bilbousa_the_gunners_tab", n=6, role="gunner", last="barbill",
	choices={"honest","captain","dock"}, pay={1800,2000,2400}}

local function startCash(p, id)
	if id == "pocket" then say(p, "pay_runner", "bs_pocket", "bs_trail")
	elseif id == "smell" then say(p, "changer", "bs_smell", "bs_sample")
	else say(p, "gunner", "idle_gunner", "bs_gunners", "bs_rounds") end
	state(p, id, 1)
end

local both = player()
say(both, "bar_cashier", "bs_drinks", "bs_audit")
say(both, "gunner", "bs_booth", "bs_gunners", "bs_rounds")
say(both, "gunner", "bs_booth", "bs_working", "bs_confirm", "bs_withdraw")
assert(not both.wp[jobs.gunners.key] and not both.log[jobs.gunners.key])
check(both, drinks, 1)
say(both, "gunner", "bs_booth", "bs_gunners", "bs_rounds")
say(both, "gunner", "bs_booth", "bs_coaster")
local till, list = site("till"), inherit(actor, {})
move(both, till)
menu:fillObjectMenuResponse(till, list, both)
assert(list[22] and list[23] and list[64] and not list[65])
both.cell = 0
menu:handleObjectMenuSelect(till, both, 64)
state(both, "gunners", 1)
use(both, "till", 64)
menu:handleObjectMenuSelect(till, both, 64)
state(both, "gunners", 2)
check(both, drinks, 2)
use(both, "till", 23)
check(both, drinks, 3)
say(both, "bar_cashier", "bs_working", "bs_confirm", "bs_withdraw")
state(both, "gunners", 2)
assert(not both.wp[drinks])
for _, info in ipairs({{"booth","booth"}, {"done_workers","trust","sealed"}, {"done_workers","exposed","named"}}) do
	both.saved.BilbousaTinFinch = {stage=info[1], witness=info[3]}
	say(both, "gunner", info[2], "bs_working", "bs_directions")
	assert(both.saved.BilbousaTinFinch.stage == info[1])
end
local patron = player()
patron.saved.BilbousaDrinks = {stage="done_patrons"}
assert(say(patron, "gunner", "idle_gunner", "bs_gunners"):find("sorted out"))
startCash(patron, "gunners")
use(patron, "till", 65)
state(patron, "gunners", 2)
local second = player()
startCash(second, "pocket")
startCash(patron, "pocket")
use(second, "bench", 51)
state(patron, "pocket", 1)
state(second, "pocket", 2)

local function solveCash(p, id, choice)
	local job = jobs[id]
	local initial = p.bank
	if id == "pocket" then
		use(p, "bench", 51)
		use(p, "fruit", 52)
		state(p, id, 2)
		shortcut(p, "fruit", 54, 53, "smell")
		use(p, "seam", 55)
		say(p, "thief", "bs_fingers", "bs_locker")
		use(p, "lining", 56)
	elseif id == "smell" then
		use(p, "assay", 57)
		state(p, id, 1)
		shortcut(p, "assay", 59, 58, "pocket")
		say(p, "lookout", "bs_nose", "bs_rind")
		use(p, "syrup", 60)
		state(p, id, 3)
		use(p, "syrup", 61)
		shortcut(p, "press", 63, 62, "gunners")
	else
		shortcut(p, "till", 65, 64, "drinks")
		use(p, "rack", 66)
		say(p, "cellarman", "bs_cellarman", "bs_caps")
		use(p, "empties", 67)
		state(p, id, 4)
		use(p, "empties", 68)
		move(p, till)
		menu:handleObjectMenuSelect(till, p, 64)
		state(p, id, 5)
		use(p, "till", 69)
	end
	p.log[job.key] = nil
	quest:playerLoggedIn(p)
	state(p, id, job.n)
	local opening, answer = "bs_" .. job.last, "bs_" .. job.choices[choice]
	if id == "gunners" then say(p, "gunner", "idle_gunner", opening, answer)
	else say(p, job.role, opening, answer) end
	assert(quest:getCase(p, id) == job.choices[choice])
	assert(replay(p, job.role, job.choices[choice]) == "bs_away")
	assert(p.bank == initial + job.pay[choice])
	state(p, id, job.n + choice)
end

local cashRuns = 0
for _, order in ipairs({
	{"pocket","smell","gunners"}, {"pocket","gunners","smell"},
	{"smell","pocket","gunners"}, {"smell","gunners","pocket"},
	{"gunners","smell","pocket"}, {"gunners","pocket","smell"}
}) do
	for i = 1, 3 do
		for j = 1, 3 do
			for k = 1, 3 do
				for _, ending in ipairs({"refunds","skim"}) do
					local p, choices = player(), {pocket=i, smell=j, gunners=k}
					if ending == "skim" then
						for _, id in ipairs(order) do startCash(p, id) end
					end
					for pos, id in ipairs(order) do
						if ending == "refunds" then startCash(p, id) end
						solveCash(p, id, choices[id])
						if pos < 3 and quest:getCase(p, "smell") then
							say(p, "changer", "bs_waiting")
							assert(replay(p, "changer", "adjuster") == "bs_away")
							assert(replay(p, "changer", ending) == "bs_away")
						end
					end
					local before = jobs.pocket.pay[i] + jobs.smell.pay[j] + jobs.gunners.pay[k]
					local reward = 1200
					for _, n in pairs(choices) do if n == 1 then reward = reward + 300 end end
					say(p, "changer", "bs_clocks", "bs_aroma")
					say(p, "changer", "bs_clocks", "bs_six")
					assert(replay(p, "changer", ending) == "bs_away")
					local proof = say(p, "changer", "bs_clocks", "bs_adjuster")
					assert(proof:find(tostring(reward)) and proof:find("Drex"))
					assert(proof:find(({"Drenn", "anonymous", "slip"})[i]))
					assert(proof:find(({"stallholders", "little stalls", "fence"})[j]))
					assert(proof:find(({"Skye", "Taro", "servers"})[k]))
					say(p, "changer", "bs_adjuster", "bs_later")
					quest:playerLoggedIn(p)
					p.x = p.x + 12
					assert(replay(p, "changer", ending) == "bs_away" and p.bank == before)
					say(p, "changer", "bs_adjuster", "bs_" .. ending)
					assert(replay(p, "changer", "refunds") == "bs_away")
					assert(replay(p, "changer", "skim") == "bs_away")
					p.log = {}
					quest:playerLoggedIn(p)
					quest:playerLoggedIn(p)
					say(p, "changer", "bs_balanced")
					assert(p.saved.BilbousaSmell.verdict == ending)
					assert(p.bank == before + (ending == "refunds" and reward or 1800) and p.wp.other)
					for key, n in pairs(choices) do state(p, key, jobs[key].n + n) end
					cashRuns = cashRuns + 1
				end
			end
		end
	end
end
assert(cashRuns == 324)
print("PASS easy credits - 324 routes, both tabs at once, serial clues, witness bonuses, false leads, recovery and one-time payments.")

-- Two hotel cases share the register but never share a key or a tray.
jobs.service = {key="quest/bilbousa_room_service", role="steward", accept="carry", n=6, last="gratuity",
	choices={"discreet","staffmeal","tipoff"}, pay={1700,1950,2300}}
jobs.quiet = {key="quest/bilbousa_do_not_disturb", role="concierge", accept="passkey", n=6, last="vacancy",
	choices={"preserve","bootleg","hush"}, pay={1800,2100,2450}}
jobs.appetite = {key="quest/bilbousa_a_hutts_appetite", role="palace_chef", accept="forage", n=6, last="seconds",
	choices={"openpot","samplepot","privatepot"}, pay={1850,2150,2500}}

local function takeOrder(p, id)
	local job = jobs[id]
	local offerText = say(p, job.role, "bs_" .. id)
	if id == "service" and quest:getCase(p, "appetite") then assert(offerText:find("Tesk")) end
	if id == "quiet" and quest:getCase(p, "service") then assert(offerText:find("chime")) end
	if id == "appetite" and quest:getCase(p, "quiet") then assert(offerText:find("earpiece")) end
	say(p, job.role, "bs_" .. id, "bs_" .. job.accept)
	state(p, id, 1)
	local wp = p.wp[job.key]
	assert(wp.zone == "hutta" and wp.x == (id == "appetite" and -1020 or -865))
end

for role, cell in pairs({steward=390000079, old_cook=390000084, concierge=390000076, palace_chef=390000167}) do
	local npc = cast[role]
	local spec = templates[npc.template]
	assert(npc.cell == cell and npc.h == floors[cell] and npc.flag == AI_STATIC)
	assert(spec.optionsBitmask & CONVERSABLE ~= 0 and spec.conversationTemplate == "bilbousa_city_stories")
	assert((spec.optionsBitmask & INTERESTING ~= 0) == (role ~= "old_cook"))
end

local guest, neighbor = player(), player()
say(guest, "old_cook", "bs_idle_old_cook")
takeOrder(guest, "service")
takeOrder(guest, "quiet")
takeOrder(neighbor, "quiet")
use(guest, "cloche", 71)
local register, options = site("tenancy"), inherit(actor, {})
move(guest, register)
menu:fillObjectMenuResponse(register, options, guest)
assert(options[73] and options[78])
guest.cell = 390000079
menu:handleObjectMenuSelect(register, guest, 73)
state(guest, "service", 2)
use(guest, "tenancy", 78)
use(guest, "tenancy", 73)
use(guest, "nightlock", 80)
state(guest, "service", 3)
state(guest, "quiet", 3)
move(neighbor, site("linen"))
menu:handleObjectMenuSelect(site("linen"), neighbor, 81)
state(neighbor, "quiet", 1)
say(guest, "concierge", "bs_working", "bs_confirm", "bs_withdraw")
move(guest, site("linen"))
menu:handleObjectMenuSelect(site("linen"), guest, 81)
assert(not guest.wp[jobs.quiet.key] and not guest.log[jobs.quiet.key])
state(guest, "service", 3)
takeOrder(guest, "quiet")
say(guest, "steward", "bs_working", "bs_confirm", "bs_withdraw")
state(guest, "quiet", 1)
assert(not guest.wp[jobs.service.key] and guest.bank == 0)
takeOrder(guest, "appetite")
use(guest, "bulbs", 88)
guest.log, guest.wp[jobs.appetite.key] = {}, nil
quest:playerLoggedIn(guest)
say(guest, "palace_chef", "bs_working", "bs_directions")
assert(guest.wp[jobs.appetite.key].x == -1092)
state(guest, "appetite", 2)
say(guest, "palace_chef", "bs_working", "bs_confirm", "bs_withdraw")
assert(not guest.log[jobs.appetite.key] and guest.bank == 0)

local function serve(p, id, choice)
	local job, before = jobs[id], p.bank
	if id == "service" then
		use(p, "cloche", 70)
		state(p, id, 1)
		shortcut(p, "cloche", 72, 71, "appetite")
		use(p, "tenancy", 73)
		use(p, "hatch", 74)
		state(p, id, 3)
		say(p, "old_cook", "bs_idle_old_cook")
		use(p, "hatch", 75)
		say(p, "old_cook", "bs_supper", "bs_wooden")
		shortcut(p, "cloche", 77, 76, "quiet")
	elseif id == "quiet" then
		use(p, "tenancy", 78)
		use(p, "nightlock", 79)
		state(p, id, 2)
		use(p, "nightlock", 80)
		use(p, "linen", 81)
		use(p, "wire", 82)
		state(p, id, 4)
		shortcut(p, "wire", 84, 83, "service")
		shortcut(p, "nightlock", 86, 85, "appetite")
	else
		use(p, "bulbs", 87)
		state(p, id, 1)
		use(p, "bulbs", 88)
		use(p, "eeltrap", 89)
		state(p, id, 2)
		use(p, "eeltrap", 90)
		shortcut(p, "mirecap", 92, 91, "service")
		assert(p.wp[job.key].x == -767 and p.wp[job.key].y == 1410)
		use(p, "simmer", 93)
		state(p, id, 4)
		use(p, "simmer", 94)
		shortcut(p, "tasting", 96, 95, "quiet")
	end
	p.log[job.key] = nil
	quest:playerLoggedIn(p)
	state(p, id, job.n)
	local action = job.choices[choice]
	say(p, job.role, "bs_" .. job.last, "bs_" .. action)
	assert(quest:getCase(p, id) == action)
	assert(replay(p, job.role, action) == "bs_away" and p.bank == before + job.pay[choice])
	state(p, id, job.n + choice)
end

local tastings = 0
for _, order in ipairs({
	{"service","quiet","appetite"}, {"service","appetite","quiet"},
	{"quiet","service","appetite"}, {"quiet","appetite","service"},
	{"appetite","service","quiet"}, {"appetite","quiet","service"}
}) do
	for i = 1, 3 do
		for j = 1, 3 do
			for k = 1, 3 do
				for _, ending in ipairs({"swaptrays","sellsecret"}) do
					local p, choices = player(), {service=i, quiet=j, appetite=k}
					if ending == "sellsecret" then
						for _, id in ipairs(order) do takeOrder(p, id) end
					end
					for pos, id in ipairs(order) do
						if ending == "swaptrays" then takeOrder(p, id) end
						serve(p, id, choices[id])
						if pos < 3 and quest:getCase(p, "quiet") then
							say(p, "concierge", "bs_stillopen")
							assert(replay(p, "concierge", "banquet") == "bs_away")
							assert(replay(p, "concierge", ending) == "bs_away")
						end
					end
					local total = jobs.service.pay[i] + jobs.quiet.pay[j] + jobs.appetite.pay[k]
					local share = 1400
					for _, n in pairs(choices) do if n == 1 then share = share + 300 end end
					say(p, "concierge", "bs_palate", "bs_pepper")
					say(p, "concierge", "bs_palate", "bs_steam")
					assert(replay(p, "concierge", ending) == "bs_away")
					local text = say(p, "concierge", "bs_palate", "bs_banquet")
					assert(#text < 256 and text:find(tostring(share)))
					assert(text:find(({"testify","ticket","palace"})[i]))
					assert(text:find(({"originals","bookies","live feed"})[j]))
					assert(text:find(({"cooks","sample","steward"})[k]))
					say(p, "concierge", "bs_banquet", "bs_later")
					quest:playerLoggedIn(p)
					p.x = p.x + 12
					assert(replay(p, "concierge", ending) == "bs_away" and p.bank == total)
					say(p, "concierge", "bs_banquet", "bs_" .. ending)
					assert(replay(p, "concierge", "swaptrays") == "bs_away")
					assert(replay(p, "concierge", "sellsecret") == "bs_away")
					p.log = {}
					quest:playerLoggedIn(p)
					quest:playerLoggedIn(p)
					local epilogue = say(p, "concierge", "bs_lastcourse")
					assert(epilogue:find(ending == "swaptrays" and "menu" or "wooden spoon"))
					assert(p.saved.BilbousaDoNotDisturb.tasting == ending)
					assert(p.bank == total + (ending == "swaptrays" and share or 2000) and p.wp.other)
					for id, n in pairs(choices) do state(p, id, jobs[id].n + n) end
					tastings = tastings + 1
				end
			end
		end
	end
end
assert(tastings == 324)
print("PASS hotel and palace - 324 routes, simultaneous deliveries, suite access, cooking, shared clues, wager, recovery and one-time payments.")
