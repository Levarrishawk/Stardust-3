-- Standalone Lua 5.3 from Stardust-3 root. Exercise actual roster registration,
-- conversation links, event callbacks and datapad helper with a local fake world.
local root = "MMOCoreORB/bin/scripts/"
package.path = root .. "?.lua;" .. package.path
local function inherit(self, fields) return setmetatable(fields, {__index = self}) end
local function identity(p) return p end
Object, Creature, ScreenPlay = {new = inherit}, {new = inherit}, {new = inherit}
CreatureObject, SceneObject, AiAgent, PlayerObject = identity, identity, identity, identity
LuaConversationTemplate, LuaConversationScreen, LuaConversationSession, LuaObjectMenuResponse = identity, identity, identity, identity
NAME_TAG, NONE, AIENABLED, INVULNERABLE, CONVERSABLE, INTERESTING, AI_STATIC, WAYPOINT_YELLOW = 1, 0, 2, 4, 8, 16, 32, 7
local case, key = "BilbousaCurtain", "quest/bilbousa_hutt_behind_the_curtain"
local world, data, cast, templates, props, conversations = {}, {}, {}, {}, {}, {}
local enabled, nextId, missing, retry = false, 100, true
local actor = {}
PACK = 32
local mails = 0
AGGRESSIVE, ENEMY, MOB_NPC, MOB_DROID = 8, 16, 32, 64
function actor:hasEffectiveSkill() error("No current mastery required") end
function sendMail(sender, subject, body, recipient)
	assert(sender == "Unknown" and subject and body:find("Skye") and recipient == "Tess")
	mails = mails + 1
end
function actor:isGrouped() return self.group ~= nil end
function actor:getGroupSize() return #self.group end
function actor:getGroupMember(i) return assert(self.group[i+1]) end
function actor:clearPatrolPoints() end
function actor:clearCurrentPath() end
AI_PATROLLING = 13
function actor:setMovementState(v) assert(v == AI_PATROLLING) end
function actor:setNextPosition(x, h, y, cell) self.dest = {x,h,y,cell} end
function actor:executeBehavior() assert(self.dest) end
function actor:getFirstName() return "Tess" end
local clock, timers, failMob = 100, {}
ATTACKABLE, OBJECTDESTRUCTION = 6, 7
function getTimestamp() return clock end
function deleteData(k) data[k] = nil end
function actor:getWorldPositionX() return self.x end
function actor:getWorldPositionY() return self.y end
function actor:isRidingMount() return self.mounted end
function actor:isOnline() return not self.offline end
function actor:setDefender(p) self.target = p end
function actor:destroyObjectFromWorld() world[self.id] = nil end
function createObserver(event,name,method,npc)
	assert(event == OBJECTDESTRUCTION and name == case and method == "targetDown")
	npc.observed = true
end

local function make(t)
	nextId = nextId + 1
	t.id = t.id or nextId
	world[t.id] = inherit(actor, t)
	return t
end
function getSceneObject(id) return world[id] end
function readData(k) return data[k] or 0 end
function writeData(k, v) data[k] = v end
function readScreenPlayData(p, name, field)
	if name == "BilbousaBlackList" then return p.list[field] or "" end
	if name == "BilbousaTinFinch" then return p.finch[field] or "" end
	if name == "BilbousaMatterOfInterest" then return p.interest[field] or "" end
	if name == "BilbousaThirdBell" then return p.bell[field] or "" end
	if name == "BilbousaNothingToDeclare" then return p.customs[field] or "" end
	assert(name == case)
	return p.saved[field] or ""
end
function writeScreenPlayData(p, name, field, v) assert(name == case and type(v) == "string") p.saved[field] = v end
function deleteScreenPlayData(p, name, field) assert(name == case) p.saved[field] = nil end
function getHashCode(s) assert(s == key) return s end
function registerScreenPlay(n, active) assert(_G[n] and active) end
function isZoneEnabled(z) return enabled and z == "hutta" end
function getWorldFloor(x, y, z) assert(isZoneEnabled(z) and x and y) return 80 end
function createEvent(ms, name, method, p, args)
	if name == "BilbousaStreetLife" then return end
	if method == "watchFreight" then
		assert(name == case and ms == 2000 and not p)
		timers[tonumber(args:match("^%d+"))] = args
		return
	end
	if method == "checkBattle" then
		assert(name == case and ms == 3000 and not p)
		timers[tonumber(args:match("%d+$"))] = args
		return
	end
	assert(ms == 60000 and name == case and method == "start" and not p and args == "")
	retry = true
end
-- Match the two uint16 task fields used by PlayerQuestData. Quest activation
-- starts task 0, reactivating a completed task clears its old completion.
local function bit(k, n)
	assert(k == key and n >= 0 and n < 16)
	return 1 << n
end
function actor:isJournalQuestActive(k) assert(k == key) return self.journal and not self.journal.done end
function actor:isJournalQuestComplete(k) assert(k == key) return self.journal and self.journal.done end
function actor:activateJournalQuest(k)
	assert(k == key and not self.journal)
	self.journal = {active=1, complete=0}
end
function actor:clearJournalQuest(k) assert(k == key) self.journal = nil end
function actor:completeJournalQuest(k)
	assert(k == key and self.journal.active == 0)
	self.journal.done = true
end
function actor:isJournalQuestTaskActive(k, n) return self.journal.active & bit(k,n) ~= 0 end
function actor:isJournalQuestTaskComplete(k, n) return self.journal.complete & bit(k,n) ~= 0 end
function actor:activateJournalQuestTask(k, n)
	local j, b = self.journal, bit(k,n)
	j.active, j.complete = j.active | b, j.complete & ~b
end
function actor:completeJournalQuestTask(k, n)
	local j, b = self.journal, bit(k,n)
	assert(j.active & b ~= 0)
	j.active, j.complete = j.active & ~b, j.complete | b
end
function actor:clearJournalQuestTask(k, n)
	local j, b = self.journal, bit(k,n)
	j.active, j.complete = j.active & ~b, j.complete & ~b
end

local function checkJournal(p)
	local state = p.saved.stage
	if not state or state == "offer" then assert(not p.journal) return end
	local route = {"pieces","council","tag","convoy","intake","scrapper","delivery","book",
		"dinner","siege","alliance","docks","works","filter","tram","vault"}
	local j = assert(p.journal, state)
	if state:match("^done_") then
		assert(j.done and j.complete == 65535 and j.active == 0)
		return
	end
	for i, name in ipairs(route) do
		if name == state then
			local mask = 1 << (i-1)
			assert(not j.done and j.complete == mask-1 and j.active == mask, state)
			return
		end
	end
	error(state)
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
function actor:setCustomObjectName(name) self.name = name end
function actor:setObjectMenuComponent(menu) self.menu = menu end
function actor:setMoodString(mood) self.mood = mood end
function actor:addObjectFlag(flag) self.flag = flag end
function actor:getSlottedObject(slot) assert(slot == "inventory") return self end
function actor:isContainerFullRecursive() return self.full end
function actor:sendSystemMessage(message) assert(#message > 0) self.message = message end
function actor:removeWaypointBySpecialType(k) self.wp[k] = nil end
function actor:addWaypoint(z, label, desc, x, h, y, color, active, notify, k)
	assert(k == key and not self.wp[k] and isZoneEnabled(z) and h == 0 and color == 7 and active and notify)
	self.wp[k] = {zone = z, x = x, y = y, text = label .. desc}
	return 1
end
function actor:addBankCredits(value, notify) assert(notify and self.saved.stage:match("^done_")) self.bank = self.bank + value end
function actor:addRadialMenuItem(id, kind, text) assert(kind == 3 and text ~= "") self[id] = text end
function actor:getConversationSession() return self end
function actor:getLastConversationScreen() return self.last end
function giveItem(p, path, quality)
	assert((path == "object/tangible/loot/misc/ledger_s01.iff" or path == "object/tangible/wearables/ring/ring_s04.iff") and quality == -1 and not p.full)
	if p.fail then return end
	local item = make{path=path}
	table.insert(p.items, item)
	return item
end
function spawnSceneObject(z, path, x, h, y, cell, a)
	assert(isZoneEnabled(z) and (cell == 0 and h == 80 or world[cell] and h < 0) and type(a) == "number")
	if missing and path:find("terminal") then return end
	local prop = make{zone = z, cell = cell, x = x, y = y, h = h, path = path}
	table.insert(props, prop)
	return prop
end
function spawnMobile(z, t, delay, x, h, y, a, cell)
	assert(isZoneEnabled(z) and delay == 0)
	if t:match("^bilbousa_suns_") and t ~= "bilbousa_suns_receiver" and t ~= "bilbousa_suns_loader" and failMob then
		failMob = failMob - 1
		if failMob == 0 then return end
	end
	local npc = make{zone = z, template = t, x = x, y = y, h = h, cell = cell}
	local spec = assert(templates[t], t)
	if t:match("^bilbousa_suns_") and t ~= "bilbousa_suns_receiver" and t ~= "bilbousa_suns_loader" then
		assert(spec.pvpBitmask == ATTACKABLE and spec.baseXp == 0 and #spec.lootGroups == 0)
	elseif t:match("^bilbousa_") then
		cast[t:sub(10)] = npc
	end
	return npc
end
CreatureTemplates = {}
function CreatureTemplates:addCreatureTemplate(t, k) templates[k] = t end
dofile(root .. "mobile/townsperson/commoner.lua")
dofile(root .. "mobile/hutta/bilbousa_residents.lua")
function merge() return {} end
dofile(root .. "mobile/hutta/hutta_pirate_captain.lua")
dofile(root .. "mobile/hutta/bilbousa_seven_suns.lua")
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
dofile(root .. "mobile/conversations/hutta/bilbousa_black_list.lua")
dofile(root .. "mobile/conversations/hutta/bilbousa_matter_of_interest.lua")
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
local quest = BilbousaCurtain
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
assert(retry and not cast.suns_receiver)
local mine = 390000449
for _, i in ipairs({5,9,18,23,24}) do make{id=mine+i, room=true, cell=mine} end
missing = false
quest:start()
quest:start()
assert(#props == 17 and cast.suns_receiver.cell == mine+24 and cast.suns_receiver.flag == AI_STATIC)
local function site(name)
	local item = assert(world[readData(case .. ":site:" .. name)])
	assert(item.menu == "BilbousaCurtainMenu" and item.name)
	return item
end
local function player(state)
	return make{player=true, saved={stage=state}, wp={other=true}, bank=0, items={},
		finch={stage="done_workers",witness="sealed"}, bell={stage="done_home",supply="papers",method="fight"},
		interest={stage="done_burn",assignment="kept",slicer="seal",protection="decoy"},
		customs={stage="done_independent",inspection="bribe",rell="cover",runners="divert"},
		list={stage="done_hunters",warning="warn",pursuit="reverse",prisoners="free"}}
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
		local link = target:match("^hc_") and not p.last.id:match("^hc_") and target ~= "hc_later" and "hc_open" or target
		for i, option in ipairs(p.last.options) do if option[2] == link then index = i-1 end end
		local expected = target
		if (p.full or p.fail) and target == "hc_" .. p.wanted then expected = "hc_full" end
		show(assert(index, target), expected)
	end
	checkJournal(p)
	return p.last.customDialogText
end
local function use(p, name, id, expected)
	local o = site(name)
	move(p, o)
	local menu = inherit(actor, {})
	BilbousaCurtainMenu:fillObjectMenuResponse(o, menu, p)
	assert(menu[id], name .. " selection " .. id)
	assert(BilbousaCurtainMenu:handleObjectMenuSelect(o, p, id) == 0 and p.saved.stage == expected)
	checkJournal(p)
end
local function replay(p, role, action)
	local c = conversations[templates[cast[role].template].conversationTemplate]
	return CurtainHandler:runScreenHandlers(c, p, cast[role], 0, c:getScreen("hc_" .. action)).id
end
-- Any one unfinished case blocks the offer, even with a copy of its item.
for _, field in ipairs({"finch","bell","interest","customs","list"}) do
	local p = player()
	local last, count = p[field].stage, mails
	p[field].stage = "pending"
	quest:playerLoggedIn(p)
	assert(mails == count and not p.saved.invited)
	say(p, "gunner", "trust", "hc_locked")
	assert(replay(p, "gunner", "accept") == "hc_locked" and not p.saved.stage)
	p[field].stage = last
	quest:invite(p)
	quest:playerLoggedIn(p)
	assert(mails == count+1 and p.saved.invited == "yes")
	say(p, "gunner", "trust", "hc_offer", "hc_count", "hc_accept")
	assert(p.saved.stage == "pieces")
end

-- All combinations qualify without any physical evidence or current skills.
local n = 0
for _, tug in ipairs({"pirates","guild","workers","hutt","self"}) do
for _, bell in ipairs({"home","testify","sold"}) do
for _, debt in ipairs({"burn","transfer","blackmail","collect"}) do
for _, trade in ipairs({"network","independent","cartel"}) do
for _, list in ipairs({"guild","sealed","blackmail","hunters"}) do
	local p = player()
	p.finch.stage, p.bell.stage, p.interest.stage = "done_"..tug, "done_"..bell, "done_"..debt
	p.customs.stage, p.list.stage = "done_"..trade, "done_"..list
	say(p, "gunner", "trust", "hc_offer", "hc_count", "hc_accept")
	p.saved.stage, p.journal = "dinner", nil
	quest:playerLoggedIn(p)
	say(p, "morru", "hc_dinner", "hc_deeds", "hc_killers", "hc_offer_job", "hc_refuse")
	n = n+1
end end end end end
assert(n == 720)

local function tail(p)
	local loader = assert(world[readData(case .. ":tail:" .. p.id)])
	assert(loader.dest[1] == 1416)
	return loader
end
local function introduction(p, opener)
	local prior = p.finch.stage
	say(p, "gunner", opener, "hc_offer", "hc_count", "hc_accept")
	say(p, "gunner", opener, "hc_pieces", "hc_chit", "hc_map", "hc_agreement", "hc_cylinder", "hc_puck", "hc_connect")
	say(p, "gunner", opener, "hc_council", "hc_crew", "hc_follow")
	say(p, "gunner", opener, "hc_working", "hc_mark")
	assert(p.finch.stage == prior)
	use(p, "port", 20, "convoy")
	p.mounted = true
	use(p, "convoy", 21, "convoy")
	assert(readData(case .. ":tail:" .. p.id) == 0)
	p.mounted = false
	use(p, "convoy", 21, "convoy")
	local stale = timers[p.id]
	p.x = tail(p).x - 3
	quest:watchFreight(nil, stale)
	assert(p.saved.stage == "convoy")
	use(p, "convoy", 21, "convoy")
	quest:watchFreight(nil, stale)
	local loader = tail(p)
	for x=1392,1524,12 do
		assert(x <= loader.dest[1])
		loader.x, p.x = x, x-20
		quest:watchFreight(nil, timers[p.id])
	end
	assert(not world[loader.id] and p.saved.stage == "intake")
	use(p, "intake", 22, "intake")
	use(p, "intake", 23, "scrapper")
	say(p, "scrapper", "idle_scrapper", "hc_scrapper", "hc_address")
	use(p, "hotel", 24, "book")
	local book = prior == "done_hutt" and "flowers" or "idle_oddsman"
	say(p, "oddsman", book, "hc_book", "hc_wrong")
	say(p, "oddsman", book, "hc_book", "hc_red", "hc_reveal")
end
local function dinner(p, choice)
	say(p, "morru", "hc_dinner", "hc_deeds", "hc_killers", "hc_offer_job", "hc_" .. choice)
end
local function siege(p, opener, a, b, sell)
	for _, name in ipairs({a,b}) do
		local north = name == "port" or name == "guild" or name == "booth"
		say(p, "gunner", opener, "hc_siege", north and "hc_north" or "hc_south", "hc_route_" .. name)
		assert(p.wp[key].x == site(name).x and p.wp[key].y == site(name).y)
		move(p, site(name))
		if not sell then
			BilbousaCurtainMenu:handleObjectMenuSelect(site(name),p,26)
			assert(not p.saved[name])
		end
		use(p, name, sell and 26 or 25, name == a and "siege" or "alliance")
		BilbousaCurtainMenu:handleObjectMenuSelect(site(name),p,25)
		assert(p.saved[name] == (sell and "sold" or "saved"))
	end
	assert(p.saved.first == a and p.saved.second == b)
end
local function token(p) return readData(case .. ":ticket:" .. p.id) end
local function room(p, expected)
	local id = token(p)
	assert(id ~= 0)
	local prefix = case .. ":room:" .. id .. ":"
	local size = readData(prefix .. "size")
	if expected then assert(size == expected, p.saved.stage .. " defenders " .. size) end
	local team = {}
	for i=1,size do
		local npc = assert(world[readData(prefix .. "mob" .. i)])
		assert(npc.observed and npc.target and npc.cell == p.cell)
		team[i] = npc
	end
	return team
end
local function win(p, expected, nextStage)
	local before, event = p.saved.stage, assert(timers[token(p)])
	local team = room(p, expected)
	quest:checkBattle(nil, event)
	for i, npc in ipairs(team) do
		assert(quest:targetDown(npc, p) == 1)
		npc.dead = true
		world[npc.id] = nil
		if i == #team then p.down = true end
		quest:checkBattle(nil, event)
		assert(p.saved.stage == before)
	end
	p.down = false
	quest:checkBattle(nil, event)
	quest:checkBattle(nil, event)
	assert(p.saved.stage == nextStage and token(p) == 0)
	checkJournal(p)
end
local credits = {free=20000,thieves=24000,guild=35000,cartel=30000,eighth=28000}
for ending, amount in pairs(credits) do
	local p = player()
	local deal, hidden = ending == "cartel", ending == "eighth"
	if deal then
		p.finch = {stage="done_hutt", witness="named"}
		p.bell = {stage="done_sold",supply="whistle",method="betrayal"}
		p.interest = {stage="done_transfer",assignment="void",slicer="force",protection="fight"}
		p.customs = {stage="done_cartel",inspection="favor",rell="expose",runners="fight"}
		p.list = {stage="done_blackmail",warning="quiet",pursuit="bait",prisoners="cut"}
	end
	local opener = deal and "exposed" or "trust"
	introduction(p, opener)
	dinner(p, deal and "accept_job" or hidden and "feign" or "refuse")
	siege(p, opener, deal and "guild" or "port", deal and "pen" or "hotel", deal)
	say(p, "gunner", opener, "hc_alliance", "hc_team", "hc_orders", hidden and "hc_take" or "hc_break_up")
	failMob = 2
	use(p, "docks", 27, "docks")
	assert(token(p) == 0)
	failMob = nil
	use(p, "docks", 27, "docks")
	win(p, deal and 4 or 2, "works")
	use(p, "works", 27, "works")
	win(p, (deal or hidden) and 2 or 1, "filter")
	use(p, "filter", 27, "filter")
	win(p, deal and 5 or 3, "tram")
	use(p, "tram", 27, "tram")
	win(p, deal and 3 or hidden and 3 or 4, "vault")
	say(p, "suns_receiver", "hc_closed")
	assert(replay(p, "suns_receiver", ending) == "hc_away")
	move(p, site("vault"))
	if not hidden then
		BilbousaCurtainMenu:handleObjectMenuSelect(site("vault"),p,29)
		assert(not p.saved.archive)
	end
	use(p, "vault", hidden and 29 or 28, "vault")
	p.wanted = ending
	if not hidden then
		move(p,cast.suns_receiver)
		assert(replay(p, "suns_receiver", "eighth") == "hc_away")
	end
	local function handoff()
		if hidden then say(p, "suns_receiver", "hc_signed", "hc_terms_eighth", "hc_eighth")
		else say(p, "suns_receiver", "hc_vault", "hc_offers", "hc_terms_" .. ending, "hc_" .. ending) end
	end
	p.full = true
	handoff()
	p.full, p.fail = false, true
	handoff()
	assert(not quest:getCase(p) and p.bank == 0 and #p.items == 0)
	p.fail = false
	handoff()
	assert(p.bank == amount and #p.items == 1 and not p.wp[key] and p.wp.other)
	assert((p.items[1].path:find("ring_s04") ~= nil) == hidden)
	assert(replay(p, "suns_receiver", ending) == "hc_away" and p.bank == amount and #p.items == 1)
	p.items, p.journal = {}, nil
	quest:playerLoggedIn(p)
	quest:playerLoggedIn(p)
	checkJournal(p)
	local verdict, bargain, plan, archive, city = quest:getCase(p)
	assert(verdict == ending and plan == (hidden and "take" or "break"))
	assert(bargain == (hidden and "feign" or deal and "accept" or "refuse"))
	assert(archive == (hidden and "amended" or "shutdown"))
	assert(city.guild == (deal and "sold" or "allies") and city.port == (deal and "lost" or "saved"))
	say(p, "gunner", opener, "hc_after", "hc_city")
	say(p, "morru", "hc_after")
end

-- Groupmates join only from the correct room and step. Other teams
-- in the same space never get credit for this roster.
local a,b,c,d,e = player("docks"),player("docks"),player("docks"),player("works"),player("docks")
for _, p in ipairs({a,b,c,d,e}) do
	quest:playerLoggedIn(p)
	move(p,site("docks"))
end
local group = {a,b,c,d}
for _, p in ipairs(group) do p.group = group end
use(a, "docks", 27, "docks")
assert(token(a) == token(b) and token(b) == token(c) and token(d) == 0)
use(e, "docks", 27, "docks")
assert(token(a) ~= token(e))
c.cell = 0
win(a, 4, "works")
assert(b.saved.stage == "works" and c.saved.stage == "docks" and e.saved.stage == "docks")
assert(token(c) == 0 and token(b) == 0)
checkJournal(b)
local stale = timers[token(e)]
for _, why in ipairs({"offline","dead","missing","timeout"}) do
	local enemies = room(e,4)
	if why == "offline" then e.offline = true
	elseif why == "dead" then e.dead = true
	elseif why == "missing" then world[enemies[1].id] = nil
	else clock = clock + 901 end
	quest:checkBattle(nil,timers[token(e)])
	assert(token(e) == 0 and e.saved.stage == "docks" and not world[enemies[2].id])
	e.offline,e.dead = false,false
	use(e,"docks",27,"docks")
	quest:checkBattle(nil,stale)
	assert(token(e) ~= 0)
end
win(e,4,"works")
local p = player("convoy")
quest:playerLoggedIn(p)
use(p,"convoy",21,"convoy")
local loader = tail(p)
for i=1,10 do quest:watchFreight(nil,timers[p.id]) end
assert(not world[loader.id] and p.saved.stage == "intake")
p.saved.dinner, p.saved.port, p.saved.archive = "feign", "saved", "keys"
say(p, "gunner", "trust", "hc_working", "hc_confirm", "hc_withdraw")
assert(not p.journal and not p.saved.port and not p.saved.archive and not p.saved.dinner)
assert(p.finch.stage == "done_workers" and not p.wp[key] and p.wp.other)

-- Re-evaluate every secret prerequisite on both radial and final selection.
for _, field in ipairs({"blank","trade","witness","bell","warning","dinner","plan","hotel"}) do
	local r = player("vault")
	r.saved.dinner,r.saved.plan,r.saved.hotel = "feign","take","saved"
	if field == "blank" then r.interest.assignment="void"
	elseif field == "trade" then r.customs.stage="done_network"
	elseif field == "witness" then r.finch.witness="named"
	elseif field == "bell" then r.bell.stage="done_sold"
	elseif field == "warning" then r.list.warning="quiet"
	else r.saved[field]="lost" end
	move(r,site("vault"))
	BilbousaCurtainMenu:handleObjectMenuSelect(site("vault"),r,29)
	assert(not r.saved.archive)
	r.saved.archive = "amended"
	move(r,cast.suns_receiver)
	assert(replay(r,"suns_receiver","eighth") == "hc_away" and r.bank == 0)
end
print("PASS The Hutt Behind the Curtain - five gates, 720 prior outcomes, pursuit, emergencies, group isolation, all five endings and journal recovery")
