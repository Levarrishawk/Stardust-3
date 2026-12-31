-- Run from Stardust-3 with Lua 5.3. Real screenplay, conversation screens and
-- task transitions. Replace only the engine bindings and the physical world.
local root="MMOCoreORB/bin/scripts/"
package.path=root.."?.lua;"..package.path
local data,world,letters,now,serial,users={},{},{},1000,900,{}
local game="ChandrilaMonastery:"
local function nop() end
local function same(x) return x end
local function new(_,t) return t end
ScreenPlay={new=new}
Object={}
function Object:new(t) return setmetatable(t,{__index=self}) end
dofile(root.."screenplays/conv_handler.lua")
SceneObject,CreatureObject,AiAgent,PlayerObject,TangibleObject=same,same,same,same,same
LuaConversationTemplate,LuaConversationScreen,LuaConversationSession=same,same,same
registerScreenPlay,dropObserver,createObserver,spatialChat=nop,nop,nop,nop
COMBAT_UNARMED_MASTER,UPRIGHT,CROUCHED,POSTURESITTING=53,0,1,8
isZoneEnabled=function() return true end
function getTimestampMilli() return now end
function readData(k) return data[k] or 0 end
function writeData(k,v) data[k]=v end
function deleteData(k) data[k]=nil end
function getSceneObject(k) return world[k] end
function readScreenPlayData(p,_,k) return p.values[k] or "" end
function writeScreenPlayData(p,_,k,v) p.values[k]=v end
function deleteScreenPlayData(p,_,k) p.values[k]=nil end
function sendMail(from,subject,body,to) table.insert(letters,{from,subject,to,body}) end
local events={}
function createEvent(delay,_,fn,p,token) events[fn]={delay,p,token} end
local function fire(fn,delta)
	local args=assert(events[fn],fn)
	now=now+(delta or args[1])
	ChandrilaTrial[fn](ChandrilaTrial,args[2],args[3])
end
local screens={}
ConvoTemplate={new=function(_,t)
	function t:addScreen(s)
		assert(not screens[s.id] and #s.customDialogText>0)
		assert((#s.options==0)==(s.stopConversation=="true"))
		screens[s.id]=s
	end
	function t:getScreen(k) return assert(screens[k],k) end
	return t
end}
local template
function addConversationTemplate(_,t) template=t end
ConvoScreen={new=function(_,s)
	function s:getScreenID() return self.id end
	function s:getOptionCount() return #self.options end
	function s:getOptionLink(idx) return self.options[idx+1][2] end
	function s:cloneScreen() return setmetatable({},{__index=self}) end
	function s:setCustomDialogText(line) self.line=line end
	return s
end}
local O={}
O.__index=O
local function obj(n)
	serial=serial+1
	local o=setmetatable({id=n or serial,x=6872,y=5742,values={},skills={},history={},log={},hp=1000},O)
	world[o.id]=o
	return o
end
function O:isPlayerCreature() return self.player end
function O:getPlayerObject() return self end
function O:isOnline() return not self.off end
function O:hasSkill(k) return self.skills[k] end
BDG_CHANDRILA_EIGHT=156
function O:hasBadge(n) return self.badge and n==53 or self.winner and n==156 end
function O:awardBadge(n) assert(n==156 and not self.winner) self.winner=true end
function O:getObjectID() return self.id end
function O:getFirstName() return "Master"..self.id end
function O:getWorldPositionX() return self.x end
function O:getWorldPositionY() return self.y end
function O:getWorldPositionZ() return self.z end
function O:getTemplateObjectPath() return self.role end
function O:getDistanceTo3d(p) return math.sqrt((self.x-p.x)^2+(self.y-p.y)^2) end
function O:getParentID() return self.cell or 0 end
function O:getZoneName() return "chandrila" end
function O:getConversationSession() return self end
function O:getLastConversationScreen() return self.prev end
function O:getPlayersInRange() return users end
function O:teleport(x,z,y,cell) assert(cell==0) self.x,self.y,self.z,self.cell=x,y,z,cell end
function O:updateDirection(a) self.angle=a end
function O:getHAM() return self.hp end
function O:getMaxHAM() return 1000 end
function O:setDefender(p) self.defender=p end
O.executeBehavior=nop
function O:setPosture(v) self.posture=assert(v) end
function O:destroyObjectFromWorld() world[self.id]=nil end
function O:sendSystemMessage(msg) table.insert(self.log,msg) end
function O:getSlottedObject() return self end
function O:isContainerFullRecursive() return self.full end
function O:setCustomObjectName(n) self.name=n end
O.isDead,O.isIncapacitated,O.isInCombat,O.leash,O.stopWaiting,O.doAnimation,O.setCustomizationVariable=nop,nop,nop,nop,nop,nop,nop
function O:isRidingMount() return self.riding end
function O:dismount() self.riding=false end
function giveItem(p) p.items=(p.items or 0)+1 return obj() end
function awardSkill(p,k) if not p.delay then p.skills[k]=true end end
function spawnMobile(_,role,_,x,z,y) local o=obj() o:teleport(x,z,y,0) o.role=role return o end
local fields=0
function spawnSceneObject(zone,f,x,z,y,cell,angle)
	assert(zone=="chandrila" and f=="object/tangible/chandrila/trial_field.iff")
	assert(x==6860 and y==5730 and z==563.2 and cell==0 and angle==0)
	fields=fields+1
	return spawnMobile(nil,f,0,x,z,y)
end
local hall=obj(149610301)
ChandrilaMonastery={}
function ChandrilaMonastery:restaff()
	for role in ("talla pog jori rellan daro ama orren veya tovin lille kee"):gmatch("%w+") do
		if not world[data[game..role]] then data[game..role]=obj().id end
	end
end
ChandrilaMonastery:restaff()
local host=world[data[game.."veya"]]
host.cell,host.x,host.y=149610302,6864.5,5766
local function player()
	local p=obj()
	p.waypoints={}
	p.player=true p.badge=true p.skills.combat_unarmed_master=true p.skills.combat_unarmed_novice=true
	table.insert(users,p)
	return p
end
-- Use the real journal module, substituting the engine's quest and waypoint storage.
getHashCode=same
function O:isJournalQuestActive(k) return self.history[k] and not self.history[k].done end
function O:isJournalQuestComplete(k) return self.history[k] and self.history[k].done end
function O:activateJournalQuest(k) assert(not self.history[k]) self.history[k]={[0]="active"} end
function O:activateJournalQuestTask(k,i) self.history[k][i]="active" end
function O:completeJournalQuestTask(k,i)
	assert(self.history[k][i]=="active")
	self.history[k][i]="complete"
end
function O:isJournalQuestTaskComplete(k,i) return self.history[k][i]=="complete" end
function O:isJournalQuestTaskActive(k,i) return self.history[k][i]=="active" end
function O:completeJournalQuest(k) self.history[k].done=true end
function O:clearJournalQuest(k) self.history[k]=nil end
function O:removeWaypointBySpecialType(k) self.waypoints[k]=nil end
function O:addWaypoint(planet,title,_,x,z,y,_,active,_,k)
	assert(planet=="chandrila" and active and not self.waypoints[k])
	self.waypoints[k]={title=title,x=x,y=y}
	return k
end
local result,purges=0,0
local function active(k) return world[readData("ChandrilaTrial:"..k)] end
function trialOfEight(action,pid,nid)
	local p=world[pid]
	if action=="check" then
		assert(p:getParentID()==0 and p:getDistanceTo3d(world[nid])<32)
		return p.check or 1
	end
	if action=="begin" then
		assert(result==0 and active("owner")==p and active("foe").id==nid)
		if p.check then return p.check end
		purges=purges+1 result=5
	elseif action=="gong" then assert(result==5) result=1
	elseif action=="end" then local prev=result result=0 return prev
	elseif action=="yield" then result=3 end
	return result
end
dofile(root.."mobile/conversations/chandrila/trial.lua")
for _,s in pairs(screens) do for _,opt in ipairs(s.options) do assert(screens[opt[2]],opt[2]) end end
dofile(root.."screenplays/quests/chandrila_trial.lua")
local t=ChandrilaTrial
local h=ChandrilaTrialHandler
local function line(p) return p.prev.line or p.prev.customDialogText end
local function talk(p,role,...)
	local npc=assert(world[readData(game..role)],role)
	p.x,p.y,p.cell=npc.x,npc.y,npc.cell
	p.prev=nil
	local page=h:getNextConversationScreen(template,p,-1,npc)
	p.prev=h:runScreenHandlers(template,p,npc,-1,page)
	for _,act in ipairs({...}) do
		local idx
		for j,v in ipairs(p.prev.options) do if v[2]==act then idx=j-1 break end end
		assert(idx,role.." "..p.prev.id.." lacks "..act.." step "..tostring(p.values.step))
		local nextPage=h:getNextConversationScreen(template,p,idx,npc)
		assert(nextPage.id==act)
		p.prev=h:runScreenHandlers(template,p,npc,idx,nextPage)
		assert(line(p)~="Give me a moment." and p.prev.id~="away")
	end
	return p.prev.id
end
local p=player()
p.badge=false
-- A vacant court is sealed on startup, across reloads and after a lost field.
t:start()
local wall=assert(active("wall"))
assert(fields==1 and not active("owner"))
p.x,p.y,p.riding=6860,5730,true
fire("tick")
assert(not p.riding and p.y==5719 and active("wall")==wall)
t:start()
assert(fields==1 and active("wall")==wall)
wall:destroyObjectFromWorld()
fire("tick")
assert(fields==2 and active("wall")~=wall)
wall=assert(active("wall"))
p.x,p.y=6860,5730
t:playerLoggedIn(p)
assert(p.y==5719 and #letters==0)
p.x,p.y=6872,5742
local key,witness="quest/chandrila_trial_name","quest/chandrila_trial_witness"
local function objective(u,n)
	local q=assert(u.history[key])
	for i=0,4 do
		assert(q[i]==(i<n and "complete" or i==n and "active" or nil))
	end
	assert((n==5)==(q.done==true) and (n==5)==(u.waypoints[key]==nil))
end
local function enter(u,role)
	assert(talk(u,role,"enter")=="enter" and u.values.transfer)
	if role=="veya" then assert(u.cell==149610302) end
	fire("enterCourt")
	assert(u.cell==0 and u.x==6870 and u.y==5737 and u.values.queued)
end
local function start(u,delay)
	local before=purges
	fire("tick",delay or 1600)
	assert(result==5 and active("owner")==u and purges==before+1 and not u.values.queued)
	assert(active("wall")==wall and u.x==6864 and u.y==5730 and u.angle==-math.pi/2)
	local foe=active("foe")
	assert(foe.x==6856 and foe.y==5730 and foe.angle==math.pi/2)
	local role=({["10"]="daro",["12"]="jori",["16"]="rellan"})[u.values.step]
	assert(foe.role=="chandrila_trial_"..role and readData(game.."hidden:"..role)==1)
	fire("tick",1100)
	assert(result==1 and active("wall")==wall and math.abs(wall.z-563.2)<0.001)
end
local function closed(u)
	assert(not active("owner") and not active("foe") and active("wall")==wall and not data[game.."bout"] and result==0)
	assert(u.x==6870 and u.y==5737 and not u.values.inside)
end
local function finish(u,code)
	result=code fire("tick") closed(u)
end

-- Let Him Finish / Read the hand, with the old opening already complete.
local saved=player()
saved.values={step="4",lesson="321",issue="old",queued="1000",session="obsolete",mailRun="3"}
saved.x,saved.y=6846,5714
saved.history[key]={[0]="complete",done=true}
saved.history[witness]={[0]="complete",[1]="complete",[2]="active"}
saved.waypoints[witness]={title="Read the hand",x=6846,y=5714}
saved.history.unrelated={[1]="active"}
saved.waypoints.unrelated={x=123}
t:playerLoggedIn(saved)
assert(saved.x==6846 and saved.y==5714 and saved.values.step=="1" and saved.values.drawVersion=="2")
assert(not saved.values.queued and not saved.values.lesson and not saved.values.session)
assert(not saved.history[witness] and not saved.waypoints[witness])
assert(saved.history.unrelated[1]=="active" and saved.waypoints.unrelated.x==123)
assert(saved.waypoints[key].x==6860 and saved.waypoints[key].y==5749)
objective(saved,0)
assert(talk(saved,"talla")=="keeper" and talk(saved,"lille")=="away")
assert(talk(saved,"veya")=="welcome" and line(saved):find("Trial of Eight") and line(saved):find("Daro Pell"))
assert(talk(saved,"veya","rules","rounds","decline")=="decline")
local initial=saved.history[key]
t:playerLoggedIn(saved)
t:invite(saved,"3")
assert(saved.history[key]==initial and not saved.values.transfer and not saved.values.queued and #letters==0 and purges==0)
objective(saved,0)
-- Accept at Veya, then win three bouts without any more conversations.
enter(saved,"veya")
objective(saved,1)
assert(saved.values.step=="10" and purges==0)
p.x,p.y=6860,5730
start(saved)
assert(p.y==5719)
p.x,p.y=6861,5730
fire("tick",1000)
assert(p.y==5719 and saved.x==6864 and result==1)
for i,n in ipairs({"12","16"}) do
	finish(saved,2)
	assert(saved.values.step==n and saved.values.queued)
	objective(saved,i+1)
	fire("tick",11000)
	assert(not active("owner"))
	start(saved,1000)
end
finish(saved,2)
objective(saved,5)
assert(saved.values.step=="22" and saved.winner and saved.items==1 and saved.skills.social_chandrila_eight)
assert(#letters==1 and purges==3 and talk(saved,"veya")=="champion")
t:playerLoggedIn(saved)
assert(saved.items==1 and #letters==1 and not saved.values.queued)
print("Read the hand save passed: legacy journal and waypoint removed, decline, relog, one acceptance, three bouts, one prize.")

-- Other old saves resume at the earliest unearned bout or the prize.
for i=1,22 do
	local u=player()
	u.values.step=tostring(i)
	u.history[key]={[0]="complete",done=true}
	u.history[witness]={done=true}
	t:playerLoggedIn(u)
	local row=i<9 and 0 or i<11 and 1 or i<13 and 2 or i<17 and 3 or i<22 and 4 or 5
	objective(u,row)
	assert(not u.history[witness] and not u.values.queued and not u.items)
	assert(talk(u,"veya")==({"welcome","resume","resume","resume","prize","champion"})[row+1])
end
assert(#letters==1 and purges==3)
local partial=player()
partial.values={step="21",sash="1"}
partial.items=1
t:playerLoggedIn(partial)
talk(partial,"veya","claim")
assert(partial.items==1 and partial.winner and #letters==2)
objective(partial,5)

-- Historical and new Masters, optional details and skill gates.
p.skills.combat_unarmed_master=nil
assert(talk(p,"veya")=="novice")
p.skills.combat_unarmed_master=true
p.badge=true
assert(t:badgeEarned(p,nil,53)==1)
assert(events.invite[1]==3600000)
fire("invite",3599999)
assert(#letters==2)
p.skills.combat_unarmed_master=nil
fire("invite",1)
assert(#letters==2)
p.skills.combat_unarmed_master=true
fire("invite")
t:playerLoggedIn(p)
assert(#letters==3 and p.values.step=="1" and letters[3][4]:find("Trial of Eight"))
local other=player()
t:playerLoggedIn(other)
assert(#letters==4)
for _,r in ipairs({"daro","jori","rellan"}) do assert(talk(other,r)==r and other.values.step=="1") end
talk(other,"veya","decline")
assert(not other.values.queued)
-- A queued player from the old confirmation flow must still opt in.
local legacy=player()
legacy.values={step="10",queued="1",ready="998"}
fire("tick")
assert(not active("owner") and not legacy.values.queued)
t:playerLoggedIn(legacy)
assert(not legacy.values.ready and talk(legacy,"veya")=="resume")
-- A delayed selection from a pre-logout screen cannot sign the player up.
assert(talk(other,"veya")=="welcome")
t:playerLoggedOut(other)
t:playerLoggedIn(other)
assert(h:runScreenHandlers(template,other,host,0,screens.enter).id=="away")
assert(other.values.step=="1" and not other.values.transfer and not other.values.queued)
-- Logging out or walking off during the transfer cancels the trip.
talk(other,"veya","enter")
t:playerLoggedOut(other)
fire("enterCourt")
assert(not other.values.queued and other.cell==149610302)
t:playerLoggedIn(other)
talk(other,"veya","enter")
other.x=6800
fire("enterCourt")
assert(not other.values.queued and other.x==6800)
enter(other,"talla")
other.x=6500
fire("watchQueue")
assert(not other.values.queued)
-- A Master who arrives before the letter may enter directly. The old
-- delivery event must never enrol the player a second time or send mail.
local early=player()
early.values={mailRun="4",due=tostring(now+3600000)}
enter(early,"veya")
objective(early,1)
t:invite(early,"4")
assert(#letters==4 and early.values.step=="10")
t:playerLoggedOut(early)
fire("watchQueue")
assert(not early.values.queued)
local before=purges
for _,code in ipairs({-1,-2,-5}) do
	p.check=code enter(p,"veya") fire("tick",1600)
	assert(not active("owner") and purges==before and p.values.step=="10")
end
p.check=nil
enter(p,"talla")
assert(talk(p,"talla","pause")=="pause")
fire("tick",2000)
assert(purges==before and not active("owner"))
-- Only one player may fight. Walking away after a win pauses at that round.
enter(p,"veya") start(p)
enter(other,"veya")
fire("tick",2000)
assert(active("owner")==p and other.values.queued)
finish(p,2)
p.x=6887
start(other)
assert(not p.values.queued and p.values.step=="12")
t:playerLoggedOut(other)
closed(other)
assert(other.values.step=="10")
-- A fair loss preserves wins. A foul, including a logout, wipes the draw.
for _,round in ipairs({12,10,16}) do
	while math.max(10,tonumber(p.values.step))<round do
		enter(p,"veya") start(p) finish(p,2)
		talk(p,"talla","pause")
	end
	assert(talk(p,"veya")==(round==10 and "welcome" or "resume"))
	enter(p,"veya") start(p) finish(p,3)
	assert(tonumber(p.values.step)==round and not p.values.queued)
	enter(p,"veya") start(p)
	p.values.foul=round==10 and "vibroknuckler" or round==12 and "unarmedlunge1" or "food"
	result=4
	if round==16 then t:playerLoggedOut(p) t:playerLoggedIn(p) else fire("tick") end
	closed(p)
	objective(p,0)
	assert(p.values.step=="1" and not p.values.queued and not p.values.foul and #letters==4)
	assert(talk(p,"talla")=="keeper")
end
-- Skill loss and an inventory-full victory never require replaying a win.
enter(p,"veya") start(p) finish(p,2)
start(p,12000) finish(p,2)
start(p,12000)
p.skills.combat_unarmed_master=nil fire("tick") closed(p)
assert(p.values.step=="16")
p.skills.combat_unarmed_master=true
enter(p,"talla") start(p)
p.full=true finish(p,2)
assert(not p.items and p.values.step=="21")
objective(p,4)
p.full=nil p.delay=true talk(p,"veya","claim")
assert(p.items==1 and p.values.step=="21")
p.delay=nil talk(p,"talla","claim") t:playerLoggedIn(p)
assert(talk(p,"veya")=="champion" and p.items==1 and p.values.step=="22" and p.winner and #letters==5)
objective(p,5)
assert(fields==2 and active("wall")==wall)
print("Trial passed: 22 legacy steps, mail, direct entry, queue, all rounds, losses, resets, logout, skill loss, field and rewards. Starts",purges)
