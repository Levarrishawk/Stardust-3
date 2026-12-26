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
local case = "BilbousaMenagerie"
local world, data, cast, templates, props, conversations = {}, {}, {}, {}, {}, {}
local enabled, nextId, missing, retry = false, 100, true, false
local actor = {}
MOB_CARNIVORE,AGGRESSIVE,ATTACKABLE,ENEMY,PACK,CARNIVORE=1,2,4,8,16,32
AI_STATIONARY,AI_NOAIAGGRO,AI_ESCORT,AI_FOLLOW,AI_FOLLOWING=2,4,8,16,32
function actor:isRidingMount() return self.mounted end
function actor:getFirstName() return "Tester" .. self.id end
function actor:removeObjectFlag(f) assert(f==AI_STATIONARY) end
function actor:setFollowObject(p) self.follow=p end
function actor:setMovementState(v) assert(v==AI_FOLLOWING) end
function actor:setAITemplate() assert(self.follow) end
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
local clock, timers, fail = 1000000, {}, false
function getTimestamp() return clock end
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
	if method == "watch" then
		assert(ms == 2000 and name == case)
		timers[tonumber(args:match(":(%d+)$"))] = args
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
	if fail then return end
	local npc = make{zone=z, ham=5000, template=t, x=x, y=y, h=h, cell=cell}
	cast[t] = npc
	return npc
end
CreatureTemplates = {}
function CreatureTemplates:addCreatureTemplate(t, k) templates[k] = t end
dofile(root .. "mobile/townsperson/commoner.lua")
dofile(root .. "mobile/hutta/hutta_anooba.lua")
dofile(root .. "mobile/hutta/bilbousa_menagerie.lua")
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
dofile(root .. "mobile/conversations/hutta/bilbousa_menagerie.lua")
dofile(root .. "screenplays/conv_handler.lua")
dofile(root .. "screenplays/quests/bilbousa_black_list.lua")
dofile(root .. "screenplays/quests/bilbousa_third_bell_refuge.lua")
dofile(root .. "screenplays/quests/bilbousa_menagerie.lua")
local quest, menu = BilbousaMenagerie, BilbousaMenagerieMenu
quest:start()
assert(#props == 0)
enabled = true
make{id=390000035,building=true}
make{id=390000155,building=true}
local station=make{id=390000192,room=true,cell=390000035}
quest:start()
assert(retry and not cast.bilbousa_menagerie_armorer and not cast.bilbousa_menagerie_keeper)
make{id=390000052,room=true,cell=390000035}
station.cell, missing = 390000155,false
quest:start()
local function role(name)
	if type(name)=="table" then return name end
	return assert(cast["bilbousa_menagerie_" .. name],name)
end
local keeper=role("keeper")
quest:start()
assert(#props==13 and keeper==role("keeper") and keeper.flag==AI_STATIC)
local spec=templates.bilbousa_menagerie_nix
assert(spec.tamingChance==0 and spec.controlDeviceTemplate=="" and spec.pvpBitmask==NONE and spec.baseXp==0)
local convo = assert(conversations[templates[keeper.template].conversationTemplate])
local dialog = assert(_G[convo.luaClassHandler])
local function site(name)
	local obj=assert(world[readData(case .. ":site:" .. name)])
	assert(obj.menu=="BilbousaMenagerieMenu" and obj.name)
	return obj
end
local function animal(p)
	return world[readData(case .. ":nix:" .. p.id)]
end
local giver={smith="armorer",handler="keeper"}
local skills={smith="crafting_weaponsmith",handler="outdoors_creaturehandler"}
local key={smith="quest/bilbousa_the_smoking_gun",handler="quest/bilbousa_the_hutts_menagerie"}
local function player(past)
	local p=make{player=true,saved={},wp={other=true},log={},bank=0,history={},loot={},skills={}}
	for _,skill in pairs(skills) do p.skills[skill .. "_novice"]=true end
	if past then
		p.history.BilbousaBlackList={stage="done_" .. past}
		p.history.BilbousaThirdBellRefuge={done_crossing="neighbors"}
		p.history.BilbousaBanquet={droid_result="choice"}
	end
	quest:playerLoggedIn(p)
	return p
end
local function move(p, o)
	p.x, p.h, p.y, p.cell, p.zone = o.x, o.h, o.y, o.cell, o.zone
end

local function replay(p, name, action)
	local broker = role(name)
	return dialog:runScreenHandlers(convo, p, broker, 0, convo:getScreen(action)).id
end
local function say(p, name, ...)
	local broker = role(name)
	move(p, broker)
	p.last = nil
	for n, target in ipairs({...}) do
		local index = -1
		local link, expected = target, target
		if type(target) == "table" then link, expected = target[1], target[2] end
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

local function accept(p,job)
	say(p,giver[job],"offer_"..job,"take_"..job)
	assert(p.saved[job]=="1" and p.wp[key[job]] and p.log[key[job]].active==1)
end
local function drop(p,job)
	say(p,giver[job],"working","cancel","drop")
	assert(not p.saved[job] and not p.wp[key[job]] and not p.log[key[job]] and p.wp.other)
end
local function restore(p,job,n,x)
	p.log,p.wp={},{other=true}
	quest:playerLoggedIn(p)
	quest:playerLoggedIn(p)
	local j,w=p.log[key[job]],p.wp[key[job]]
	assert(j.active==1 << (n-1) and j.complete==j.active-1 and w and p.wp.other)
	if x then assert(w.x==x, w.x) end
	return w.text
end
local function settle(p,job,page,action,mask)
	local name=giver[job]
	local bank, count=p.bank,#p.loot
	p.full=true
	say(p,name,page,{action,"full"})
	p.full,p.fail=false,true
	say(p,name,page,{action,"full"})
	assert(p.bank==bank and #p.loot==count and not p.saved[job.."_result"] and p.wp[key[job]])
	p.fail=false
	say(p,name,page,action)
	assert(p.saved[job.."_result"]==action and not p.saved[job] and not p.wp[key[job]])
	assert(p.log[key[job]].done and p.log[key[job]].complete==mask)
	assert(replay(p,name,action)=="after")
	p.log={}
	quest:playerLoggedIn(p)
	quest:playerLoggedIn(p)
	local j=p.log[key[job]]
	assert(j.done and j.complete==mask and j.active==0 and not p.wp[key[job]] and p.wp.other)
	assert(p.bank==bank+5600 and #p.loot==count+1 and p.loot[count+1].name)
end
local function tick(obj)
	clock=clock+2
	local args=assert(timers[obj.id])
	timers[obj.id]=nil
	quest:watch(nil,args)
end
local function call(p)
	click(p,"blind",47)
	local nix=assert(animal(p))
	assert(nix.name:find(p:getFirstName()))
	click(p,"blind",47,false)
	return nix
end
local function trust(p,nix)
	say(p,nix,"trust","flinch")
	assert(replay(p,nix,"walk")=="away" and not nix.follow)
	say(p,nix,"trust","palm","walk")
	assert(nix.follow==p and p.saved.handler=="6")
	say(p,nix,"following")
	tick(nix)
end
local function lead(p,nix,carry)
	if carry then
		click(p,"blind",50)
		assert(p.saved.carrier=="packed" and not animal(p))
		restore(p,"handler",6,-1170)
		assert(p.wp[key.handler].y==1495)
		click(p,"blind",47,false)
	else
		for y=1575,1500,-5 do
			p.y,nix.y=y,y+3
			tick(nix)
			assert(animal(p)==nix)
		end
	end
	click(p,"gate",51)
	assert(p.saved.handler=="7" and not animal(p) and not p.saved.carrier and not world[nix.id] and not nix.follow)
	tick(nix)
end
local dies={plain={1,3,2},guild={1,2,3},sealed={2,3,1},blackmail={3,1,2},hunters={2,1,3}}
local function smith(p,ending,mask,past)
	restore(p,"smith",1,-925)
	click(p,"bench",20)
	click(p,"bench",22,past~=nil)
	if not past then click(p,"bench",21) end
	say(p,"factor","buyer","ticket")
	click(p,"scrap",24)
	click(p,"scrap",23)
	click(p,"bell",25)
	click(p,"bell",27,p.saved.handler_result~=nil)
	if not p.saved.handler_result then click(p,"bell",26) end
	assert(p.saved.die==(past or "plain"))
	local pattern=dies[p.saved.die]
	click(p,"jig",28)
	click(p,"jig",28+pattern[1])
	click(p,"jig",28+pattern[1],false)
	click(p,"jig",31+pattern[2]%3+1)
	assert(not p.saved.stamp)
	for n,i in ipairs(pattern) do
		assert(restore(p,"smith",5,-1175):find(n.." of 3"))
		click(p,"jig",28+(n-1)*3+i)
	end
	assert(not p.saved.stamp and not p.saved.die)
	click(p,"gate",39)
	click(p,"gate",38)
	click(p,"bell",40)
	click(p,"bell",41)
	restore(p,"smith",8,-925)
	if past then assert(say(p,"armorer","issue"):find("Stillwater")) end
	settle(p,"smith","issue",ending,mask)
end
local function handler(p,ending,mask,past,carry)
	restore(p,"handler",1,-767)
	click(p,"register",43)
	click(p,"register",44,past~=nil)
	if not past then click(p,"register",42) end
	say(p,"factor","dealer","whistle")
	click(p,"trail",45)
	click(p,"trail",46)
	click(p,"blind",48)
	local nix=call(p)
	trust(p,nix)
	lead(p,nix,carry)
	click(p,"bell",53)
	click(p,"bell",54,p.saved.smith_result~=nil)
	if not p.saved.smith_result then click(p,"bell",52) end
	restore(p,"handler",8,-767)
	if p.saved.smith_result=="bell" then assert(say(p,"keeper","home"):find("Marda")) end
	settle(p,"handler","home",ending,mask)
end

-- Cover all earlier Black List outcomes and an unrelated character, both
-- play orders, both transports and all nine paired endings.
local runs, replies=0,{}
for _,prior in ipairs({"plain","guild","sealed","blackmail","hunters"}) do
	local past
	if prior~="plain" then past=prior end
	for _,first in ipairs({"smith","handler"}) do
		for _,mode in ipairs({"walk","carry"}) do
			for i,a in ipairs({"guild","pirates","bell"}) do
				for j,b in ipairs({"palace","wild","refuge"}) do
					local p=player(past)
					accept(p,"smith")
					accept(p,"handler")
					local masks={511,767,1279}
					if first=="smith" then
						smith(p,a,masks[i],past)
						handler(p,b,masks[j],past,mode=="carry")
					else
						handler(p,b,masks[j],past,mode=="carry")
						smith(p,a,masks[i],past)
					end
					local reply=say(p,"factor","factor")
					assert(reply:find("livestock") and (not replies[reply] or replies[reply]==a..b))
					replies[reply]=a..b
					assert(p.bank==11200 and #p.loot==2 and p.wp.other)
					if past then assert(p.history.BilbousaBlackList.stage=="done_"..past) end
					runs=runs+1
				end
			end
		end
	end
end
local count=0
for _ in pairs(replies) do count=count+1 end
assert(count==9 and runs==180)

local p,q=player(),player()
for job,name in pairs(giver) do
	p.skills[skills[job].."_novice"]=nil
	say(p,name,"locked")
	assert(replay(p,name,"take_"..job)=="locked" and not p.saved[job])
	p.skills[skills[job].."_master"]=true
	accept(p,job)
	assert(replay(p,name,"guild")=="away")
end
p.combat=true
click(p,"bench",21,false)
p.combat=false
p.cell=390000192
menu:handleObjectMenuSelect(site("bench"),p,21)
assert(p.saved.smith=="1")
click(p,"bench",21)
click(p,"register",42)
say(p,"factor","both","whistle")
assert(p.saved.smith=="2" and p.saved.handler=="3")
say(p,"factor","buyer","ticket")
click(p,"trail",46)
p.mounted=true
click(p,"blind",47)
assert(not animal(p))
p.mounted,fail=false,true
click(p,"blind",47)
fail=false
assert(not animal(p) and p.saved.handler=="4")
accept(q,"handler")
click(q,"register",42)
say(q,"factor","dealer","whistle")
click(q,"trail",46)
local one,two=call(p),call(q)
assert(one~=two)
say(p,two,"other")
assert(replay(p,two,"walk")=="away" and not two.follow)
trust(q,two)
click(q,"gate",51)
assert(q.saved.handler=="6" and animal(q)==two)
tick(two)
assert(not animal(q) and restore(q,"handler",6):find("call Nix"))
local new=call(q)
assert(new.follow==q)
local stale=timers[one.id]
click(p,"blind",49)
local replacement=call(p)
quest:watch(nil,stale)
assert(animal(p)==replacement and animal(q)==new)
p.offline=true
tick(replacement)
p.offline=false
assert(not animal(p) and p.saved.handler=="5")
local nix=call(p)
trust(p,nix)
p.mounted=true
tick(nix)
p.mounted=false
assert(not animal(p))
nix=call(p)
clock=clock+300
tick(nix)
assert(not animal(p) and p.saved.handler=="6")
nix=call(p)
p.skills.outdoors_creaturehandler_master=nil
tick(nix)
quest:playerLoggedIn(p)
assert(not animal(p) and not p.wp[key.handler] and p.wp[key.smith])
p.skills.outdoors_creaturehandler_novice=true
say(p,"keeper","working","remind")
nix=call(p)
drop(p,"handler")
tick(nix)
assert(not animal(p) and p.wp[key.smith] and not p.saved.carrier)
-- Simulate a restart with no Nix and already earned trust.
world[new.id]=nil
data[case..":nix:"..q.id]=nil
restore(q,"handler",6,-1170)
assert(q.wp[key.handler].y==1580)
nix=call(q)
lead(q,nix,true)
click(p,"scrap",23)
click(p,"bell",26)
click(p,"jig",29)
assert(p.saved.stamp=="1")
drop(p,"smith")
assert(not p.saved.die and not p.saved.stamp)
-- Concurrent steps at the same two props must have independent radials.
local both=player()
both.saved={smith="6",handler="6",carrier="packed"}
quest:playerLoggedIn(both)
click(both,"gate",38)
assert(both.saved.handler=="6")
click(both,"gate",51)
click(both,"bell",52)
assert(both.saved.smith=="7" and both.saved.handler=="8")
click(both,"bell",41)
assert(both.saved.smith=="8" and both.saved.handler=="8")
print("PASS Red Gate - 180 journeys, 9 debriefs, 5 dies, both rescues, shared props, stale callbacks, concurrent handlers, skill changes, storage retries and single payouts.")
