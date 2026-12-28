-- One optional real fight at F. All other routes, including the latch, stay private.
local R=require("screenplays.moraband.trade_posts")
local E={}
local prefix="MorabandTrade:escort:"
local function read(k) return readData(prefix..k) end
local function put(k,v) writeData(prefix..k,v) end
local function alive(p)
	if not p then return false end
	local obj=SceneObject(p)
	if not obj:isPlayerCreature() or obj:getZoneName()~="moraband" or obj:getParentID()~=0 then return false end
	local c=CreatureObject(p)
	local ghost=c:getPlayerObject()
	return ghost and PlayerObject(ghost):isOnline() and not c:isDead() and not c:isIncapacitated()
		and (obj:getPositionX()-456)^2+(obj:getPositionY()+4940)^2<=30^2
end

function E.available(p)
	if read("owner")~=0 or not alive(p) or CreatureObject(p):isInCombat() then return false end
	for _,q in ipairs(SceneObject(p):getPlayersInRange(32) or {}) do
		if SceneObject(q):getObjectID()~=SceneObject(p):getObjectID() then return false end
	end
	return true
end

local function guard(i)
	local id=read("guard"..i)
	local o=id~=0 and getSceneObject(id)
	if o and SceneObject(o):isAiAgent() and AiAgent(o):getCreatureTemplateName()=="mora_trade_guard"..i then return o end
end
local function release()
	put("closing",1)
	for i=1,2 do
		local o=guard(i)
		put("guard"..i,0)
		put("down"..i,0)
		if o and not CreatureObject(o):isDead() then AiAgent(o):doDespawn() end
	end
	put("owner",0)
end

function E.cancel(p)
	if read("owner")==SceneObject(p):getObjectID() then release() end
end

-- A delayed check carries only the encounter number. Never keep a Lua object pointer alive.
function E.check(s,_,token)
	if read("owner")==0 or tonumber(token)~=read("run") then return end
	local p=getSceneObject(read("owner"))
	local valid=alive(p) and read("closing")==0 and read("ticks")<90
	for i=1,2 do
		if read("down"..i)==0 then
			local o=guard(i)
			if not o or CreatureObject(o):isDead() or SceneObject(o):getZoneName()~="moraband"
				or (SceneObject(o):getPositionX()-456)^2+(SceneObject(o):getPositionY()+4940)^2>30^2 then valid=false end
		end
	end
	if not valid then release() return end
	put("ticks",read("ticks")+1)
	createEvent(2000,s.screenplayName,"checkEscort",nil,token)
end

function E.defeated(s,victim,attacker)
	if not victim or read("owner")==0 or read("closing")~=0 then return 1 end
	local id=SceneObject(victim):getObjectID()
	local i=id==read("guard1") and 1 or id==read("guard2") and 2
	if not i or read("down"..i)~=0 then return 1 end
	if not alive(attacker) or SceneObject(attacker):getObjectID()~=read("owner") then
		put("closing",1)
		return 1
	end
	put("down"..i,1)
	if read("down1")==1 and read("down2")==1 then
		put("closing",1)
		s:wonEscort(attacker)
	end
	return 1
end

function E.begin(s,p,o)
	if not R.field(R.identify(p,o)) or not E.available(p) then return false end
	local run=read("run")+1
	put("run",run)
	put("owner",SceneObject(p):getObjectID())
	put("ticks",0)
	put("closing",0)
	createEvent(2000,s.screenplayName,"checkEscort",nil,tostring(run))
	for i=1,2 do
		local x,y=444+i*4,-4931
		local h=getWorldFloor(x,y,"moraband")
		if not h or h==0 then release() return false end
		local npc=spawnEventMobile("moraband","mora_trade_guard"..i,i==1 and 19 or 24,x,h,y,150,0)
		if not npc then release() return false end
		put("guard"..i,SceneObject(npc):getObjectID())
		put("down"..i,0)
		AiAgent(npc):addObjectFlag(AI_STATIONARY)
		createObserver(OBJECTDESTRUCTION,s.screenplayName,"escortKilled",npc)
	end
	for i=1,2 do
		local npc=guard(i)
		if not npc then release() return false end
		AiAgent(npc):setDefender(p)
	end
	CreatureObject(p):sendSystemMessage("Stay within 30 m of the weigh post. Defeat both guards yourself, then return to trace the felt. Retreat to reset the pass.")
	return true
end
return E
