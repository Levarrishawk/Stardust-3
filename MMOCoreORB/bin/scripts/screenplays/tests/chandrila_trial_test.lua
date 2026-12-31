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
function O:getParentID() return 0 end
function O:getZoneName() return "chandrila" end
function O:getConversationSession() return self end
function O:getLastConversationScreen() return self.prev end
function O:getPlayersInRange() return users end
function O:teleport(x,z,y,cell) assert(cell==0) self.x,self.y,self.z=x,y,z end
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
local function player()
	local p=obj()
	p.player=true p.badge=true p.skills.combat_unarmed_master=true p.skills.combat_unarmed_novice=true
	table.insert(users,p)
	return p
end
local J={}
package.loaded["managers.quest.journal"]=J
function J.begin(p,k) p.history[k]=p.history[k] or {} end
function J.done(p,k) return p.history[k] and p.history[k].done end
function J.task(p,k,i,v) assert(i>=0 and i<16) p.history[k][i]=v end
function J.taskDone(p,k,i) return p.history[k][i]=="complete" end
function J.taskActive(p,k,i) return p.history[k][i]=="active" end
function J.complete(p,k) p.history[k].done=true end
function J.abort(p,k) p.history[k]=nil end
function J.waypoint(p,k) p.route=k end
function J.clearWaypoint(p,k) if p.route==k then p.route=nil end end
local result,purges=0,0
local function active(k) return world[readData("ChandrilaTrial:"..k)] end
function trialOfEight(action,pid,nid)
	local p=world[pid]
	if action=="check" then return p.check or 1 end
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
	p.x,p.y=npc.x,npc.y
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
assert(talk(p,"veya")=="pending")
p.skills.combat_unarmed_master=nil
assert(talk(p,"veya")=="novice")
p.skills.combat_unarmed_master=true
p.badge=true
assert(t:badgeEarned(p,nil,53)==1)
assert(events.invite[1]==3600000)
fire("invite",3599999)
assert(#letters==0)
p.skills.combat_unarmed_master=nil
fire("invite",1)
assert(#letters==0)
p.skills.combat_unarmed_master=true
fire("invite")
t:playerLoggedIn(p)
assert(#letters==1 and p.values.step=="1")
local other=player()
t:playerLoggedIn(other)
assert(#letters==2)
-- A declined summons and an unrelated visit must leave the same waypoint.
assert(talk(other,"veya","letter")=="letter" and line(other)==letters[2][4])
assert(talk(other,"veya","witness_role","later")=="later" and other.values.step=="1")
assert(talk(other,"veya","witness_role","accept")=="accept")
assert(talk(other,"veya")=="idle" and line(other):find("Pog Kel") and other.values.step=="2")
assert(talk(other,"pog","listen")=="listen" and line(other):find("Rellan") and line(other):find("Talla"))
talk(other,"talla","keeper","stones")
assert(other.values.step=="4")
-- Ask Orren about the draw before, during and after the final.
for _,case in ipairs({{9,"south gate"},{10,"waiting"},{12,"semifinal"},{16,"title"},{17,"yield"},{18,"beat Rellan"},{20,"signature"},{21,"Pog signed"}}) do
	other.values.step=tostring(case[1])
	assert(talk(other,"orren")=="results" and line(other):find(case[2],1,true))
	assert(tonumber(other.values.step)==case[1])
end
other.values.step="21" other.values.corner="jori"
assert(talk(other,"ama")=="supper" and line(other):find("Jori") and not other.items)
other.values.step="22"
local heard={}
for _,role in ipairs({"veya","pog","talla","lille","tovin","orren","daro","jori","kee","rellan","ama"}) do
	assert(talk(other,role)=="done" and not heard[line(other)])
	heard[line(other)]=true
end
other.values.step="1" other.values.corner=nil
local function register()
	talk(p,"veya","letter","accept")
	talk(p,"pog","interrupt","wait","listen")
	talk(p,"talla","stones")
	local a=world[data[game.."lille"]]
	a.x,a.y=6846,5714
	talk(p,"lille","demo")
	p.x=6849 fire("lesson",500)
	assert(p.values.step=="5")
	talk(p,"lille","demo")
	fire("lesson",3000) p.x=6849 fire("lesson",400)
	talk(p,"tovin","correct","terms")
	talk(p,"talla","purge","rematch","rules","moves","purge","agree")
	talk(p,"orren","bracket","sign")
	talk(p,"daro","seventh","meet")
	assert(p.values.step=="10" and p.values.signed)
end
local function queue()
	assert(talk(p,"talla")=="booking")
	local names={["10"]="Daro",["12"]="Jori",["16"]="Rellan"}
	assert(line(p):find(names[p.values.step]))
	talk(p,"talla","field","queue")
	assert(talk(p,"talla")=="waiting")
	fire("tick",1500)
end
local function start()
	queue()
	assert(active("owner")==p)
	other.x,other.y=6860,5730
	talk(p,"talla","begin")
	fire("tick",200)
	assert(result==5 and active("wall")==wall and p.x==6864 and p.angle==-math.pi/2 and other.y==5719)
	local foe=active("foe")
	assert(foe.x==6856 and foe.angle==math.pi/2)
	fire("tick",1100)
	assert(result==1 and active("wall")==wall and math.abs(wall.z-563.2)<0.001)
	other.x,other.y=6861,5730
	fire("tick",1000)
	assert(other.y==5719 and p.x==6864 and p.y==5730 and result==1)
end
local function closed()
	assert(not active("owner") and not active("foe") and active("wall")==wall and not data[game.."bout"] and result==0 and p.x==6870)
end
local function win() start() result=2 fire("tick") closed() end
local function semi() win() talk(p,"jori","wrap","handshake") end
local function final(second)
	semi() win()
	talk(p,"jori",second)
	talk(p,"kee",second=="jori" and "heard" or "ask")
	talk(p,"rellan","visit","final")
end
for _,round in ipairs({10,12,16}) do
	register()
	if round==10 then
		for _,code in ipairs({-1,-2,-5}) do p.check=code queue() assert(not active("owner") and purges==0) end
		p.check=nil queue() talk(p,"talla","cancel") fire("tick") assert(purges==0 and not active("owner"))
	elseif round==12 then semi()
	else final("jori") end
	start()
	result=3 fire("tick") closed() assert(tonumber(p.values.step)==round)
	start()
	p.values.foul=round==10 and "vibroknuckler" or round==12 and "unarmedlunge1" or "food"
	result=4
	if round==16 then t:playerLoggedOut(p) t:playerLoggedIn(p) else fire("tick") end
	closed()
	assert(p.values.step=="1" and not p.values.corner and not p.values.signed and not p.values.foul and #letters==2)
	for k,v in pairs(p.history) do assert(k=="quest/chandrila_trial_name" and not v.done) end
end
register() final("daro")
start() p.skills.combat_unarmed_master=nil fire("tick") closed()
assert(p.values.step=="16")
p.skills.combat_unarmed_master=true
start() result=2 p.x=6860 fire("tick")
assert(active("wall") and p.values.step=="17")
p.x=6864 fire("tick") closed()
assert(p.values.step=="18")
talk(p,"rellan","asked") talk(p,"orren","pen") talk(p,"pog","witness")
assert(talk(p,"ama")=="supper" and line(p):find("Daro"))
p.full=true talk(p,"ama","collect") assert(not p.items)
p.full=nil p.delay=true talk(p,"ama","collect") assert(p.items==1 and p.values.step=="21")
p.delay=nil talk(p,"ama","collect") t:playerLoggedIn(p)
assert(talk(p,"ama")=="done" and p.items==1 and p.values.step=="22" and p.winner and not p.route and #letters==3)
local total=0
for _,c in pairs(p.history) do assert(c.done) for i,v in pairs(c) do if i~="done" then assert(v=="complete") total=total+1 end end end
assert(total==21)
-- A recovered finalist gets the hand signal, never an extra victory.
other.values.step="16"
talk(other,"talla","queue") fire("tick")
talk(other,"talla","begin") fire("tick") fire("tick",1100)
result=2 other.x=6860 fire("tick")
assert(other.values.step=="17" and active("wall"))
t:playerLoggedOut(other)
assert(other.x==6870 and active("wall")==wall and result==0)
t:playerLoggedIn(other) talk(other,"talla","call")
assert(other.values.step=="18" and #letters==3)
-- A changed loadout on the confirmation screen must not cost a purge.
other.values.step="10"
local previous=purges
talk(other,"talla","queue") fire("tick")
other.check=-5 talk(other,"talla","begin") fire("tick")
assert(active("wall")==wall and not active("owner") and previous==purges)
other.check=nil
talk(other,"talla","queue") fire("tick")
fire("tick",46000)
assert(not active("owner") and previous==purges)
assert(fields==2 and active("wall")==wall)
print("Trial passed: mail, dialogue, practice, 21 tasks, all rounds, fair losses, full resets, logout, skill loss, field, title and sash. Starts",purges)
