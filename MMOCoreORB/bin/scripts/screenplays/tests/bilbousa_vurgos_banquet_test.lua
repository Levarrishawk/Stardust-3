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
local case = "BilbousaBanquet"
local world, data, cast, templates, props, conversations = {}, {}, {}, {}, {}, {}
local enabled, nextId, missing, retry = false, 100, true, false
local actor = {}
function actor:isDancing() return self.dance end
function actor:isPlayingMusic() return self.music end
function actor:hasEffectiveSkill(s) return self.skills[s] end
function actor:getSlottedObject(s) assert(s == "inventory") return self end
function actor:isContainerFullRecursive() return self.full end
function giveItem(bag, path, slot)
	assert(slot == -1 and not bag.full and path:match("^object/tangible/"))
	if bag.fail then return end
	local item = inherit(actor, {path=path})
	table.insert(bag.loot, item)
	return item
end
local clock, timers = 1000000123456, {}
function getTimestampMilli() return clock end
function deleteData(k) data[k] = nil end
function actor:isOnline() return not self.offline end
function actor:destroyObjectFromWorld() world[self.id] = nil end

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
	local record = name == case and p.saved or p.history[name]
	return record and record[field] or ""
end
function clearScreenPlayData(p, name) assert(name == case) p.saved = {} end
function writeScreenPlayData(p, name, field, v)
	assert(type(v) == "string")
	if name == case then p.saved[field] = v
	else assert(p.history[name])[field] = v end
end
function deleteScreenPlayData(p, name, field) assert(name == case) p.saved[field] = nil end
function getHashCode(s) assert(s:match("^quest/bilbousa_")) return s end
function registerScreenPlay(n, active) assert(_G[n] and active) end
function isZoneEnabled(z) return enabled and (z == "hutta" ) end
function getWorldFloor(x, y, z) assert(isZoneEnabled(z) and x and y) return 80 end
function createEvent(ms, name, method, p, args)
	assert(not p)
	if method == "checkShow" then
		assert(ms == 2000 and name == case)
		timers[tonumber(args:match("^(%d+):"))] = args
	else
		assert(ms == 60000 and method == "start" and args == "")
		retry = true
	end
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
function actor:setCustomObjectName(name) self.name = name end
function actor:setObjectMenuComponent(menu) self.menu = menu end
function actor:setMoodString(mood) self.mood = mood end
function actor:addObjectFlag(flag) self.flag = flag end
function actor:sendSystemMessage(message) assert(#message > 0) self.message = message end
function actor:removeWaypointBySpecialType(k) self.wp[k] = nil end
function actor:addWaypoint(z, label, desc, x, h, y, color, active, notify, k)
	assert(k:match('^quest/bilbousa_') and not self.wp[k] and isZoneEnabled(z) and h == 0 and color == 7 and active and notify)
	self.wp[k] = {zone = z, x = x, y = y, text = label .. desc}
	return 1
end
function actor:addBankCredits(value, notify)
	assert(notify and value > 0)
	self.bank = self.bank + value
end
function actor:addRadialMenuItem(id, kind, text) assert(not self[id] and kind == 3 and text ~= "", id) self[id] = text end
function actor:getConversationSession() return self end
function actor:getLastConversationScreen() return self.last end
function spawnSceneObject(z, path, x, h, y, cell, a)
	assert(isZoneEnabled(z) and (cell == 0 and h == 80 or world[cell] and type(h) == "number") and type(a) == "number")
	if missing and path:find("terminal") then return end
	local prop = make{zone = z, cell = cell, x = x, y = y, h = h, path = path}
	table.insert(props, prop)
	return prop
end
function spawnMobile(z, t, delay, x, h, y, a, cell)
	assert(isZoneEnabled(z) and delay == 0)
	assert(templates[t],t)
	local npc = make{zone=z, ham=5000, template=t, x=x, y=y, h=h, cell=cell}
	cast[t] = npc
	return npc
end
CreatureTemplates = {}
function CreatureTemplates:addCreatureTemplate(t, k) templates[k] = t end
dofile(root .. "mobile/townsperson/commoner.lua")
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
dofile(root .. "screenplays/conv_handler.lua")
dofile(root .. "screenplays/quests/bilbousa_city_stories.lua")
dofile(root .. "screenplays/quests/bilbousa_vurgos_banquet.lua")
local quest, menu = BilbousaBanquet, BilbousaStoriesMenu
quest:start()
assert(#props == 0)
enabled = true
quest:start()
assert(retry and #props == 0)
for building, rooms in pairs({
	[390000018]={390000021}, [390000066]={390000068,390000071},
	[390000074]={390000076,390000079,390000081,390000083,390000084}, [390000155]={390000167}
}) do
	make{id=building, building=true}
	for _, id in ipairs(rooms) do make{id=id, room=true, cell=building} end
end
local gallery = make{id=390000171,room=true,cell=390000018}
quest:start()
assert(#props==0 and not cast.bilbousa_banquet_host)
missing, gallery.cell = false,390000155
BilbousaCityStories:start()
assert(#props==36)
quest:start()
local function role(name) return assert(cast["bilbousa_" .. name],name) end
local host = role("banquet_host")
quest:start()
assert(#props == 39 and host == role("banquet_host") and host.flag == AI_STATIC)
local convo = assert(conversations[templates[host.template].conversationTemplate])
local dialog = assert(_G[convo.luaClassHandler])
local function site(name)
	local o = assert(world[readData("BilbousaCityStories:site:" .. name)])
	assert(o.menu == "BilbousaStoriesMenu" and o.name)
	return o
end
local jobs = {"entertainer","chef","droid"}
local giver = {entertainer="bar_cashier",chef="palace_chef",droid="customs_witness"}
local skills = {entertainer="social_entertainer",chef="crafting_chef",droid="crafting_droidengineer"}
local key = {}
for job,name in pairs(giver) do
	key[job] = "quest/bilbousa_banquet_" .. job
	assert(templates[role(name).template].conversationTemplate == "bilbousa_city_stories")
end
local function player(past)
	local p = make{player=true, saved={}, wp={other=true}, log={}, bank=0, history={}, loot={}, skills={}}
	for _, skill in pairs(skills) do p.skills[skill .. "_novice"]=true end
	if past then
		p.history.BilbousaDrinks = {stage="done_" .. ({"patrons","tips","split"})[past]}
		p.history.BilbousaHuttsAppetite = {stage="done_" .. ({"openpot","samplepot","privatepot"})[past]}
		p.history.BilbousaHonestDroid = {stage="done_" .. ({"sworn","sanctuary","loop"})[past]}
	end
	quest:playerLoggedIn(p)
	return p
end
local function move(p, o)
	p.x, p.h, p.y, p.cell, p.zone = o.x, o.h, o.y, o.cell, o.zone
end

local function replay(p, name, action)
	local broker = role(name)
	return dialog:runScreenHandlers(convo, p, broker, 0, convo:getScreen("bs_vq_" .. action)).id
end
local function say(p, name, ...)
	local broker = role(name)
	move(p, broker)
	p.last = nil
	for n, target in ipairs({...}) do
		local index = -1
		local link, expected = target, target
		if type(target) == "table" then link, expected = target[1], target[2] end
		link = "bs_vq_" .. link
		expected = expected:sub(1,3) == "bs_" and expected or "bs_vq_" .. expected
		if n > 1 then
			for i, opt in ipairs(p.last.options) do if opt[2] == link then index = i-1 end end
			assert(index >= 0, link)
		end
		local s = dialog:getNextConversationScreen(convo, p, index, broker)
		p.last = dialog:runScreenHandlers(convo, p, broker, index, s)
		assert(p.last.id == expected, "expected " .. expected .. " got " .. p.last.id)
	end
	return p.last.customDialogText
end
local function click(p, name, which, show)
	local list, obj = inherit(actor, {}), site(name)
	move(p, obj)
	menu:fillObjectMenuResponse(obj, list, p)
	assert((list[which] ~= nil) == (show ~= false), name .. " selection " .. which)
	assert(menu:handleObjectMenuSelect(obj, p, which) == 0)
end

local function ask(p, job, page, ...)
	return say(p, giver[job], "menu_" .. job, {"job",page}, ...)
end
local function accept(p, job)
	ask(p,job,"offer_" .. job,"take_" .. job)
	assert(p.saved[job]=="1" and p.wp[key[job]] and p.log[key[job]].active==1)
end
local function restore(p, job, n, x)
	p.log,p.wp = {},{other=true}
	quest:playerLoggedIn(p)
	quest:playerLoggedIn(p)
	local j,w = p.log[key[job]],p.wp[key[job]]
	assert(j.active == 1 << (n-1) and j.complete == j.active-1 and w and p.wp.other)
	if x then assert(w.x == x) end
	return w.text
end
local function settle(p, job, page, choice, mask, fee)
	local prev, count = p.bank, #p.loot
	p.full = true
	ask(p,job,page,{choice,"full"})
	p.full, p.fail = false,true
	ask(p,job,page,{choice,"full"})
	assert(p.bank==prev and #p.loot==count and not p.saved[job.."_result"] and p.wp[key[job]])
	p.fail = false
	ask(p,job,page,choice)
	assert(p.saved[job.."_result"]==choice and not p.saved[job] and not p.wp[key[job]])
	assert(p.log[key[job]].done and p.log[key[job]].complete==mask)
	assert(replay(p,giver[job],choice)=="bs_vq_after")
	p.log = {}
	quest:playerLoggedIn(p)
	quest:playerLoggedIn(p)
	local j = p.log[key[job]]
	assert(j.done and j.active==0 and j.complete==mask and p.wp.other and not p.wp[key[job]])
	assert(#p.loot==count+1 and p.loot[count+1].name and p.bank==prev+fee)
	ask(p,job,"after")
end
local function tick(p, n)
	for i=1,n do
		clock = clock+2000
		local args = assert(timers[p.id])
		timers[p.id] = nil
		quest:checkShow(nil,args)
	end
end
local function show(p, name, id)
	click(p,name,id)
	tick(p,1)
	p.dance, p.music = name=="audition", name=="cue"
	tick(p,4)
	assert(timers[p.id])
	tick(p,1)
	p.dance,p.music = false,false
	assert(not timers[p.id])
end
local function entertainer(p, final, mode)
	restore(p,"entertainer",1,-695)
	show(p,"audition",25)
	click(p,"audition",25,false)
	click(p,"till",31)
	click(p,"till",33,p.history.BilbousaDrinks ~= nil)
	if not p.history.BilbousaDrinks then click(p,"till",32) end
	ask(p,"entertainer","invite","pass")
	restore(p,"entertainer",4,-767)
	say(p,"banquet_host","audience","listen")
	show(p,"cue",26)
	click(p,"cue",27)
	local useChef = p.saved.chef_result and (not p.saved.droid_result or mode)
	click(p,"cue",useChef and 29 or p.saved.droid_result and 30 or 28)
	restore(p,"entertainer",7,-695)
	settle(p,"entertainer","bill",final,final=="expose" and 255 or 383,5200)
end
local function puzzle(p, job, n, name, field, base)
	click(p,name,base+1)
	click(p,name,base+1,false)
	click(p,name,base+6)
	assert(not p.saved[field])
	for i=1,3 do
		assert(restore(p,job,n,-767):find(i .. " of 3"))
		click(p,name,base+1+(i-1)*4)
	end
	assert(not p.saved[field] and tonumber(p.saved[job])==n+1)
end
local function chef(p, final, mode)
	restore(p,"chef",1,-1020)
	click(p,"bulbs",20)
	click(p,"bulbs",21)
	click(p,"eeltrap",23)
	click(p,"eeltrap",22)
	click(p,"till",35)
	click(p,"till",34)
	puzzle(p,"chef",4,"simmer","course",40)
	click(p,"tasting",24)
	click(p,"tasting",26,p.history.BilbousaHuttsAppetite ~= nil)
	if not p.history.BilbousaHuttsAppetite then click(p,"tasting",25) end
	click(p,"sideboard",36)
	local useAct = p.saved.entertainer_result and (not p.saved.droid_result or mode)
	click(p,"sideboard",useAct and 38 or p.saved.droid_result and 39 or 37)
	restore(p,"chef",7,-767)
	settle(p,"chef","warn",final,final=="crew" and 255 or 383,5400)
end
local function droid(p, final, mode)
	restore(p,"droid",1,-714)
	click(p,"gate",51)
	click(p,"gate",52,p.history.BilbousaHonestDroid ~= nil)
	if not p.history.BilbousaHonestDroid then click(p,"gate",50) end
	click(p,"coils",53)
	click(p,"coils",54)
	click(p,"wipe",55)
	local useAct = p.saved.entertainer_result and (not p.saved.chef_result or mode)
	click(p,"wipe",useAct and 57 or p.saved.chef_result and 58 or 56)
	say(p,"banquet_recorder","permission","consent")
	puzzle(p,"droid",5,"sideboard","fragment",60)
	say(p,"banquet_recorder","playback","hear")
	restore(p,"droid",7,-756)
	settle(p,"droid","custody",final,({restore=255,erase=383,choice=639})[final],5600)
	say(p,"banquet_recorder","recorder_idle")
end

-- Six orders, twelve ending combinations, with no history or each of the
-- three earlier cases' possible outcomes. No profession depends on another.
local runs, codas = 0, {}
for past=0,3 do
	for order=1,6 do
		for i=0,11 do
			local p = player(past>0 and past or nil)
			for _,job in ipairs(jobs) do accept(p,job) end
			local mode = past%2==1
			for n=0,2 do
				local job = jobs[(order+(order>3 and -n or n))%3+1]
				if job=="entertainer" then entertainer(p,i%2==0 and "expose" or "sell",mode)
				elseif job=="chef" then chef(p,i%4<2 and "crew" or "host",mode)
				else droid(p,({"restore","erase","choice"})[math.floor(i/4)+1],mode) end
			end
			local reply = say(p,"banquet_host","host_idle")
			assert(reply:find("resignation") and (not codas[reply] or codas[reply]==i))
			codas[reply]=i
			assert(p.bank==16200 and #p.loot==3 and p.wp.other)
			runs=runs+1
		end
	end
end
local count=0
for _ in pairs(codas) do count=count+1 end
assert(runs==288 and count==12)

-- Original menu branches stay intact. Test a simultaneous till, cooker and
-- outbound register. No stale or foreign action should change either case.
local p,q = player(),player()
for job,id in pairs({entertainer="drinks",chef="appetite",droid="droid"}) do
	local name = giver[job]
	p.skills[skills[job].."_novice"]=nil
	say(p,name,"bs_" .. id)
	assert(replay(p,name,"take_"..job)=="bs_vq_locked" and not p.saved[job])
	p.skills[skills[job].."_master"]=true
	say(p,name,"menu_"..job,{"old","bs_"..id})
	accept(p, job)
	assert(replay(p,name,"sell")=="bs_away" and p.bank==0)
end
p.history.BilbousaDrinks={stage="till"}
p.history.BilbousaHuttsAppetite={stage="simmer"}
p.history.BilbousaHonestDroid={stage="gate"}
p.saved.entertainer,p.saved.chef="2","4"
BilbousaCityStories:playerLoggedIn(p)
quest:playerLoggedIn(p)
say(p,"palace_chef","menu_chef",{"old","bs_working"})
for _,s in ipairs({{"till",22,32},{"simmer",93,41},{"gate",45,50}}) do
	click(p,s[1],s[2])
	click(p,s[1],s[3])
end
assert(p.saved.entertainer=="3" and p.saved.course=="1" and p.saved.droid=="2")
assert(p.history.BilbousaDrinks.stage=="till" and p.history.BilbousaHuttsAppetite.stage=="simmer" and p.history.BilbousaHonestDroid.stage=="gate")
click(p,"till",23)
assert(p.history.BilbousaDrinks.stage=="dealer" and p.saved.entertainer=="3")
p.skills.crafting_chef_master=nil
quest:playerLoggedIn(p)
ask(p,"chef","locked")
click(p,"simmer",45,false)
assert(not p.wp[key.chef] and p.wp[key.droid])
p.skills.crafting_chef_novice=true
ask(p,"chef","working","remind")
assert(p.wp[key.chef])
ask(p,"chef","working","cancel","drop")
assert(not p.saved.chef and not p.saved.course and not p.log[key.chef] and p.wp[key.droid])
p.saved.droid="5"
p.saved.chef="6"
quest:playerLoggedIn(p)
click(p,"sideboard",61)
click(p,"sideboard",37)
assert(p.saved.chef=="7" and p.saved.droid=="5" and p.saved.fragment=="1")
ask(p,"droid","working","cancel","drop")
assert(not p.saved.fragment and not p.saved.droid and p.wp[key.chef])
accept(q,"droid")
move(q,site("gate"))
q.x=q.x+7
menu:handleObjectMenuSelect(site("gate"),q,50)
q.combat=true
click(q,"gate",50,false)
q.combat=false
assert(q.saved.droid=="1")

-- Test two performers, stopping, timeout, withdrawal and stale timers.
p=player()
for _,a in ipairs({p,q}) do
	accept(a,"entertainer")
	a.music=true
	click(a,"audition",25)
end
local stale=timers[p.id]
tick(p,1)
p.music=false
tick(p,1)
assert(p.saved.entertainer=="1")
tick(q,4)
assert(q.saved.entertainer=="2")
click(p,"audition",25)
quest:checkShow(nil,stale)
tick(p,10)
assert(not timers[p.id] and p.saved.entertainer=="1")
click(p,"audition",25)
p.offline=true
tick(p,1)
p.offline=false
assert(not timers[p.id])
click(p,"audition",25)
p.cell=390000171
tick(p,1)
assert(not timers[p.id])
click(p,"audition",25)
ask(p,"entertainer","working","cancel","drop")
tick(p,1)
assert(not p.saved.entertainer and not p.log[key.entertainer])
print("PASS Banquet - 288 journeys, 12 host responses, live performance flags, skill checks, retries, original topics, shared props, journal restoration and single rewards.")
