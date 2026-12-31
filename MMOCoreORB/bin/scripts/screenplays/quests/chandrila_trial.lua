local Book = require("screenplays.quests.chandrila_trial_journal")
local name, prefix, site = "ChandrilaTrial", "ChandrilaTrial:", "ChandrilaMonastery:"
local field = "object/tangible/chandrila/trial_field.iff"
local opponents = {[10]="daro", [12]="jori", [16]="rellan"}
local title = "social_chandrila_eight"
local master = "combat_unarmed_master"
local bouts = {[10]="Quarterfinal against Daro Pell", [12]="Semifinal against Jori Den", [16]="Championship final against Rellan Vann"}
local nextStep = {[0]=1, [1]=10, [10]=12, [12]=16, [16]=21, [21]=22}
local letter = [[Master,

I have one place left in the Trial of Eight on Chandrila. Will you take it?

The quarterfinal, the semifinal and the championship are all fought one on one. Win all three to claim the title of Champion of the Eight and the champion's sash.

Come bare-handed and unarmored. Leave your knucklers and shield in your pack. All enhancements are stripped before each fight. Only Teras Kasi and Brawler unarmed techniques are permitted. A forbidden action forfeits the entire tournament.

Climb the south stair at 6860, 5690 and cross the court. I'll meet you inside the hall beneath the gong. You can enter whenever you're ready.

Veya Raan
Presiding Master, Teras Kasi Monastery]]

ChandrilaTrial = ScreenPlay:new {numberOfActs = 1, screenplayName = name}
registerScreenPlay(name, true)
local Trial = ChandrilaTrial
local function id(p) return SceneObject(p):getObjectID() end
local function get(p,k) return readScreenPlayData(p,name,k) or "" end
local function num(p,k) return tonumber(get(p,k)) or 0 end
local function put(p,k,v) writeScreenPlayData(p,name,k,tostring(v)) end
local function step(p) return num(p,"step") end
local function state(k) return readData(prefix .. k) end
local function save(k,v) writeData(prefix .. k,v) end
local function actor(k) return getSceneObject(readData(site .. k)) end
local function tell(p,s) CreatureObject(p):sendSystemMessage(s) end
local function say(k,s) local a=actor(k) if a then spatialChat(a,s) end end
local function ghost(p) return p and SceneObject(p):isPlayerCreature() and CreatureObject(p):getPlayerObject() end
local function online(p) local g=ghost(p) return g and PlayerObject(g):isOnline() end
local function eligible(p)
	return online(p) and CreatureObject(p):hasSkill(master) and CreatureObject(p):hasSkill("combat_unarmed_novice")
end
local function here(p)
	return online(p) and SceneObject(p):getZoneName()=="chandrila" and SceneObject(p):getParentID()==0
		and not CreatureObject(p):isDead() and not CreatureObject(p):isIncapacitated()
end
local function near(p,x,y,r)
	local s=SceneObject(p)
	return (s:getWorldPositionX()-x)^2+(s:getWorldPositionY()-y)^2 <= r*r
end
local function move(p,x,y,angle)
	SceneObject(p):teleport(x,563.2,y,0)
	SceneObject(p):updateDirection(math.rad(angle))
end
local function clear(p,k) deleteScreenPlayData(p,name,k) end
local function progress(p,n,notify)
	put(p,"step",n)
	put(p,"drawVersion",2)
	Book.sync(p,n,notify)
end
local function advance(p,n)
	if not eligible(p) or get(p,"foul")~="" or nextStep[step(p)]~=n then return false end
	progress(p,n,true)
	return true
end

local function cancelEntry(p)
	clear(p,"queued")
	clear(p,"transfer")
	clear(p,"host")
	clear(p,"session")
end

-- Old saves used the same step numbers as the one-based objective list.
-- Step 4 was Lille's lesson. No one is entered or purged by conversion.
local function migrate(p)
	local old=step(p)
	if old==0 or num(p,"drawVersion")>=2 then return end
	local n=old<9 and 1 or old<11 and 10 or old<13 and 12 or old<17 and 16 or old<22 and 21 or 22
	cancelEntry(p)
	for _,k in ipairs({"lesson","issue","signed","corner","ready"}) do clear(p,k) end
	Book.reset(p)
	progress(p,n,false)
	if n==1 then
		tell(p,"Trial of Eight: Your invitation still stands. Go straight to Veya Raan in the Masters' Hall beneath the gong to enter.")
	elseif bouts[n] then
		tell(p,bouts[n]..". Your results are saved. Speak to Veya or Talla to resume.")
	elseif n==21 then
		tell(p,"You won the Trial of Eight. Speak to Veya or Talla to collect your prize.")
	end
end

local function failed(p)
	local reason=get(p,"foul")
	if reason=="" then return false end
	cancelEntry(p)
	Book.reset(p)
	progress(p,1,true)
	tell(p,"Trial of Eight failed. You used "..reason..". All tournament victories are void. Return to Veya Raan in the Masters' Hall to begin again.")
	clear(p,"foul")
	return true
end

-- Persistent wall-clock deadline, plus a generation number for same-session
-- delivery. Old Masters with no pending deadline are due immediately.
function Trial:invite(p, token)
	if not ghost(p) or num(p,"mailRun")~=tonumber(token) or step(p)>0 then return end
	if not online(p) then return end
	local remaining=num(p,"due")-getTimestampMilli()
	if remaining<=0 and eligible(p) and PlayerObject(ghost(p)):hasBadge(COMBAT_UNARMED_MASTER)
			and isZoneEnabled("chandrila") and actor("veya") then
		if advance(p,1) then sendMail("Veya Raan","The Trial of Eight",letter,CreatureObject(p):getFirstName()) end
		return
	end
	createEvent(remaining>0 and math.min(remaining,3600000) or 60000,name,"invite",p,tostring(token))
end
function Trial:badgeEarned(p,_,index)
	if tonumber(index)~=COMBAT_UNARMED_MASTER or not ghost(p) then return 0 end
	if step(p)==0 and num(p,"due")==0 then
		put(p,"due",getTimestampMilli()+3600000)
		self:invite(p,num(p,"mailRun"))
	end
	return 1
end
-- Login, transports and zone transfers can place a visitor inside without
-- an outdoor movement packet. Only Talla's active fighter belongs here.
local function clearVisitor(p, fighter)
	if not online(p) or id(p)==fighter or SceneObject(p):getZoneName()~="chandrila"
			or not near(p,6860,5730,8.384) then return true end
	local player=CreatureObject(p)
	if player:isRidingMount() then player:dismount() end
	if player:isRidingMount() then return false end
	move(p,6860,5719,0)
	tell(p,"The inner ring is reserved for the Trial. Please watch from behind the bronze line.")
	return true
end
local function outside(p)
	if SceneObject(p):getZoneName()=="chandrila" and near(p,6860,5730,32) then move(p,6870,5737,-90) end
	clear(p,"inside")
end
function Trial:playerLoggedIn(p)
	if not ghost(p) then return end
	if num(p,"inside")==1 and state("owner")~=id(p) then outside(p) end
	clearVisitor(p,state("live")~=0 and state("owner") or 0)
	if failed(p) then return end
	if step(p)>0 then
		if num(p,"drawVersion")<2 then migrate(p) return end
		cancelEntry(p)
		if eligible(p) then Book.sync(p,step(p),false) end
		return
	end
	local run=num(p,"mailRun")+1
	put(p,"mailRun",run)
	dropObserver(BADGEAWARDED,name,"badgeEarned",p)
	if PlayerObject(ghost(p)):hasBadge(COMBAT_UNARMED_MASTER) then
		if online(p) then self:invite(p,run) else createEvent(5000,name,"invite",p,tostring(run)) end
	else createObserver(BADGEAWARDED,name,"badgeEarned",p) end
end

local function remove(obj)
	if obj then SceneObject(obj):destroyObjectFromWorld() end
end
local function resolve(k)
	local n=state(k)
	if n~=0 then return getSceneObject(n) end
end
-- The field is a zone fixture. Reuse its ID across rounds and screenplay
-- restarts. A missing fixture gets replaced independently of the draw.
local function ensureField()
	local wall=resolve("wall")
	if wall and SceneObject(wall):getZoneName()=="chandrila" and SceneObject(wall):getTemplateObjectPath()==field then
		if not near(wall,6860,5730,0.01) or math.abs(SceneObject(wall):getWorldPositionZ()-563.2)>0.01 then
			SceneObject(wall):teleport(6860,563.2,5730,0)
		end
		return wall
	end
	wall=spawnSceneObject("chandrila",field,6860,563.2,5730,0,0)
	save("wall",wall and id(wall) or 0)
	return wall
end
local function native(action) return trialOfEight(action,state("owner"),state("foe")) end
local function clean(p)
	local who,n,round=state("owner"),state("foe"),state("round")
	if who==0 then return end
	local role=opponents[round]
	local result=trialOfEight("end",who,n)
	save("live",0)
	local npc=resolve("foe")
	if npc then AiAgent(npc):leash(true) remove(npc) end
	if p and ghost(p) and who==id(p) then
		if num(p,"inside")==1 then outside(p) end
		cancelEntry(p)
		if result==4 and get(p,"foul")=="" then put(p,"foul","a forbidden action") end
		if get(p,"foul")~="" then
			say("talla","Disqualified! The challenger must start again from the quarterfinal.")
			failed(p)
		end
	end
	if role then deleteData(site.."hidden:"..role) end
	deleteData(site.."bout")
	for _,k in ipairs({"foe","round","since","beat","owner"}) do save(k,0) end
	ChandrilaMonastery:restaff()
end
function Trial:playerLoggedOut(p)
	if not ghost(p) then return end
	cancelEntry(p)
	if state("owner")==id(p) then clean(p) end
end

local function fit(p)
	local c=CreatureObject(p)
	return not c:isDead() and not c:isIncapacitated() and not c:isInCombat() and not c:isRidingMount()
end
local function ready(p)
	return num(p,"drawVersion")>=2 and eligible(p) and here(p) and near(p,6870,5737,7)
		and fit(p) and opponents[step(p)] and get(p,"foul")==""
end

-- A player can leave the zone or walk away while someone else holds the
-- ring. Cancel that entry even when the court tick cannot see the player.
local function queue(p,at)
	put(p,"queued",at)
	createEvent(1000,name,"watchQueue",p,tostring(at))
end
function Trial:watchQueue(p,token)
	if not ghost(p) or get(p,"queued")~=token then return end
	if not ready(p) or getTimestampMilli()-tonumber(token)>600000 then
		cancelEntry(p)
		if online(p) then tell(p,"Entry paused. Speak to Veya or Talla when you're ready to fight.") end
		return
	end
	createEvent(1000,name,"watchQueue",p,token)
end

-- The native bout check requires the fighter outdoors, within 32 m of the
-- opponent. Leave the hall after the conversation closes, before queuing.
function Trial:enterCourt(p,token)
	if not ghost(p) or get(p,"transfer")~=token then return end
	clear(p,"transfer")
	local host=actor(get(p,"host"))
	clear(p,"host")
	if not eligible(p) or not fit(p) or not opponents[step(p)] or get(p,"foul")~="" or not host
			or SceneObject(p):getZoneName()~="chandrila" or SceneObject(p):getParentID()~=SceneObject(host):getParentID()
			or SceneObject(p):getDistanceTo3d(host)>8 then
		if online(p) then tell(p,"Entry paused. Speak to Veya or Talla when you're ready to fight.") end
		return
	end
	move(p,6870,5737,-90)
	queue(p,getTimestampMilli()+1500)
	tell(p,bouts[step(p)]..". Stay here for automatic entry. Walk away to pause.")
end

local function ejectVisitors(visitors,fighter)
	local clear=true
	for _,v in ipairs(visitors) do
		if not clearVisitor(v,fighter) then clear=false end
	end
	return clear
end
local function begin(p,building,now)
	if not ready(p) or not ejectVisitors(SceneObject(building):getPlayersInRange(18) or {},0) then
		tell(p,"The bout couldn't start. Return to Talla to rejoin the queue.") clean(p) return
	end
	local result=native("begin")
	if result~=5 then
		tell(p,result==-4 and "Your enhancements are gone. Recover and speak to Talla again. Your place in the draw is safe." or "The bout couldn't start. Check your equipment and return to Talla.")
		clean(p) return
	end
	put(p,"inside",1)
	move(p,6864,5730,-90)
	move(resolve("foe"),6856,5730,90)
	save("since",now) save("live",1) save("beat",0)
	tell(p,"Wait for the gong. Fight bare-handed and unarmored. Use /peace to yield. A forbidden action forfeits the tournament.")
end

-- One court, one queue. Only this world tick can take a fighter from the
-- waiting area. The timestamp is the earliest start the player agreed to.
local function callNext(visitors,building,now)
	local pick,oldest
	for _,p in ipairs(visitors) do
		if ghost(p) then
			local at=num(p,"queued")
			if at>0 then
				if not ready(p) or now-at>600000 then
					cancelEntry(p)
					if online(p) then tell(p,"Entry paused. Speak to Veya or Talla when you're ready to fight.") end
				elseif now>=at and (not oldest or at<oldest or (at==oldest and id(p)<id(pick))) then
					pick,oldest=p,at
				end
			end
		end
	end
	if not pick then return end
	local round=step(pick)
	local role=opponents[round]
	local resident=actor(role)
	if not resident then return end
	cancelEntry(pick)
	local npc=spawnMobile("chandrila","chandrila_trial_"..role,0,6856,563.2,5730,90,0)
	if not npc then tell(pick,"Your opponent is unavailable. Speak to Talla to try again.") return end
	local result=trialOfEight("check",id(pick),id(npc))
	if result~=1 then
		remove(npc)
		tell(pick,result==-2 and "Put away all weapons, including knucklers. Speak to Talla to retry."
			or result==-5 and "Remove your armor and personal shield. Speak to Talla to retry."
			or "Recover, stop performing and speak to Talla when you're ready to fight.")
		return
	end
	save("round",round) save("since",now) save("foe",id(npc)) save("owner",id(pick))
	writeData(site.."hidden:"..role,1)
	writeData(site.."bout",id(pick))
	remove(resident)
	begin(pick,building,now)
end

local function engage(p,npc)
	local ai=AiAgent(npc)
	ai:stopWaiting()
	ai:setDefender(p)
	ai:executeBehavior()
end
local function action(p,npc,round,elapsed)
	local beat=state("beat")
	local opponent=CreatureObject(npc)
	local health=opponent:getHAM(0)/math.max(1,opponent:getMaxHAM(0))
	if beat==0 then
		say("talla",bouts[round]..". Fight!")
		tell(p,bouts[round]..". The gong sounds. Fight!")
		if round~=12 then engage(p,npc) end
		save("beat",1)
	elseif round==12 then
		if beat==1 and (health<0.98 or elapsed>6000) then
			tell(p,"Jori steps inside your guard and sweeps your leading leg.")
			engage(p,npc)
			native("sweep") save("beat",2)
		elseif beat==2 and health<0.70 then
			tell(p,"Jori drops to one knee. Watch for his counter!")
			opponent:doAnimation("kneel")
			save("beat",3)
		elseif beat==3 and health<0.55 then native("counter") save("beat",4) end
	elseif beat==1 and SceneObject(npc):getDistanceTo3d(p)<4 then
		native("rush") save("beat",2) save("rush",elapsed)
	elseif beat==2 and elapsed-state("rush")>1800 then
		native("sweep") save("beat",3)
		if round==10 then
			tell(p,"Daro stumbles after his rush. His guard is open.")
			opponent:setPosture(CROUCHED)
		end
	elseif beat==3 and round==10 and elapsed-state("rush")>4700 then
		opponent:setPosture(UPRIGHT) save("beat",4)
	elseif round==16 and beat==3 and health<0.64 then
		tell(p,"Rellan feints a rush. Hold your strike until he commits.")
		save("feint",elapsed) save("bait",opponent:getHAM(0)) save("beat",4)
	elseif round==16 and beat==4 then
		if opponent:getHAM(0)<state("bait") then native("counter") save("beat",5)
		elseif elapsed-state("feint")>3500 then native("rush") save("beat",5) end
	end
end


local function prize(p)
	if step(p)~=21 or not eligible(p) or get(p,"foul")~="" then return end
	if num(p,"sash")==0 then
		local bag=CreatureObject(p):getSlottedObject("inventory")
		if not bag or SceneObject(bag):isContainerFullRecursive() then return "You've won! Make room for your sash and speak to Talla or Veya." end
		local item=giveItem(bag,"object/tangible/wearables/belt/belt_s12.iff",-1)
		if not item then return "Speak to Talla or Veya to collect your sash." end
		put(p,"sash",1)
		SceneObject(item):setCustomObjectName("Sash of the Eight")
		TangibleObject(item):setCustomizationVariable("/private/index_color_1",91)
		TangibleObject(item):setCustomizationVariable("/private/index_color_2",221)
	end
	if not CreatureObject(p):hasSkill(title) then awardSkill(p,title) end
	if not CreatureObject(p):hasSkill(title) then return "Your sash is safe. Speak to Talla or Veya again to receive your title." end
	local player=PlayerObject(ghost(p))
	-- The active badge map exports its keys as globals. Never grant the
	-- former Lothal award if this zone is running a stale server archive.
	if BDG_CHANDRILA_EIGHT~=156 then return "Your victory is recorded. Speak to Talla or Veya again to receive your badge." end
	if not player:hasBadge(BDG_CHANDRILA_EIGHT) then player:awardBadge(BDG_CHANDRILA_EIGHT) end
	if not player:hasBadge(BDG_CHANDRILA_EIGHT) then return "Speak to Talla or Veya again to receive your badge." end
	if advance(p,22) then
		sendMail("Veya Raan","Champion of the Eight",[[Champion,

You beat Daro Pell, Jori Den and Rellan Vann in single combat. I have entered your name in the book as the winner of the Trial of Eight.

Wear your sash with pride.

Veya Raan
Presiding Master, Teras Kasi Monastery]],CreatureObject(p):getFirstName())
		return "The Eighth Name complete. You earned the Champion of the Eight badge and title, and the Sash of the Eight."
	end
end

local function referee(now)
	local b=getSceneObject(149610301)
	local who=state("owner")
	local wall=b and ensureField()
	if who==0 then
		if not b then return end
		local visitors=SceneObject(b):getPlayersInRange(55) or {}
		ejectVisitors(visitors,0)
		if wall and trialOfEight and actor("talla") and actor("veya") then callNext(visitors,b,now) end
		return
	end
	local p,npc=resolve("owner"),resolve("foe")
	local elapsed,round=now-state("since"),state("round")
	if not wall or not npc or not eligible(p) or not here(p) or get(p,"foul")~="" then clean(p) return end
	if now>=state("sweep") then
		save("sweep",now+1000)
		ejectVisitors(SceneObject(b):getPlayersInRange(18) or {},state("live")~=0 and who or 0)
	end
	if not near(p,6860,5730,15) then clean(p) return end
	if not near(p,6860,5730,8.384) then move(p,6867,5730,-90) end
	if not near(npc,6860,5730,8.384) then move(npc,6853,5730,90) end
	local result=native("poll")
	if result==1 and elapsed>240000 then result=native("yield") end
	if result==5 and state("live")==1 then
		-- Give both teleports a moment to settle before combat is enabled.
		if elapsed<1000 then return end
		result=native("gong")
		save("live",2)
	end
	if result==1 then
		action(p,npc,round,elapsed)
		return
	end
	if result==2 and step(p)==round and native("freeze")==2 and advance(p,nextStep[round]) then
		clean(p)
		local winner=CreatureObject(p):getFirstName()
		if round==16 then
			say("talla",winner.." defeats Rellan Vann and wins the Trial of Eight!")
			local message=prize(p)
			if message then tell(p,message) end
		else
			say("talla",winner..(round==10 and " defeats Daro Pell and advances to the semifinal!" or " defeats Jori Den and advances to the final!"))
			queue(p,now+12000)
			tell(p,bouts[step(p)].." in 12 seconds if the ring is free. Stay here to fight or walk away to pause.")
		end
		return
	elseif result==3 then
		tell(p,"The gong sounds. Recover, then ask Talla or Veya to retry this round. You keep any earlier wins.")
	elseif result~=4 then
		tell(p,"The bout was interrupted. Speak to Talla or Veya to fight this round again.")
	end
	clean(p)
end
function Trial:tick(_,run)
	if tonumber(run)~=state("run") then return end
	-- Never overlap two ticks while the zone is busy. On a binding failure
	-- release the court rather than maroon the player in an active field.
	local ok,err=pcall(referee,getTimestampMilli())
	if not ok then
		print("ChandrilaTrial referee failure: "..tostring(err))
		pcall(clean,resolve("owner"))
	end
	createEvent(state("owner")==0 and 1500 or 200,name,"tick",nil,run)
end
function Trial:start()
	if not isZoneEnabled("chandrila") then return end
	if trialOfEight and state("owner")~=0 then clean(resolve("owner")) end
	save("run",state("run")+1)
	self:tick(nil,tostring(state("run")))
end

local contacts={"veya","talla","daro","jori","rellan"}
local function meeting(p,npc)
	if not npc or not online(p) or get(p,"foul")~="" or SceneObject(p):getZoneName()~="chandrila"
			or SceneObject(p):getParentID()~=SceneObject(npc):getParentID() or SceneObject(p):getDistanceTo3d(npc)>8
			or CreatureObject(p):isDead() or CreatureObject(p):isIncapacitated() then return "away" end
	local role
	for _,r in ipairs(contacts) do if readData(site..r)==id(npc) then role=r break end end
	if not role then return "away" end
	migrate(p)
	if not eligible(p) then return "novice" end
	if state("owner")==id(p) or get(p,"transfer")~="" then return "away" end
	local n=step(p)
	if n>=22 then return "champion" end
	if role~="veya" and role~="talla" then return role end
	if n==21 then return "prize" end
	if n<=1 then return role=="veya" and "welcome" or "keeper",role end
	if num(p,"queued")>0 then return "queued",role end
	if opponents[n] then return "resume",role end
	return "away"
end
ChandrilaTrialHandler = conv_handler:new {}
function ChandrilaTrialHandler:getInitialScreen(p,npc,t)
	local page=meeting(p,npc)
	return LuaConversationTemplate(t):getScreen(page)
end

-- A stale conversation cannot start a later round or confirm a new queue.
function ChandrilaTrialHandler:runScreenHandlers(t,p,npc,selected,screen)
	if not screen then return end
	local conv=LuaConversationTemplate(t)
	local function show(k) return conv:getScreen(k) end
	local function text(line,base)
		local copy=LuaConversationScreen(show(base or "reply")):cloneScreen()
		LuaConversationScreen(copy):setCustomDialogText(line)
		return copy
	end
	local page,role=meeting(p,npc)
	local act=LuaConversationScreen(screen):getScreenID()
	if page=="away" or page=="novice" then return show(page) end
	local n=step(p)
	local session=id(npc).."/"..n.."/"..page.."/"..get(p,"queued")
	if act==page then
		put(p,"session",session)
		if page=="resume" then
			return text(bouts[n]..". No weapons, knucklers, armor or shields. All enhancements will be removed. Use only bare hands, Teras Kasi and Brawler unarmed techniques. Break the rules and you start over. Ready?","resume")
		end
		return screen
	end
	local s=CreatureObject(p):getConversationSession()
	local last=s and LuaConversationSession(s):getLastConversationScreen()
	local prev=last and LuaConversationScreen(last)
	if not prev or not selected or selected<0 or selected>=prev:getOptionCount() or prev:getOptionLink(selected)~=act
			or get(p,"session")~=session then return show("away") end
	if act=="enter" and (page=="welcome" or page=="resume") then
		if not trialOfEight or not actor("talla") then return text("The court is unavailable. Come back later.") end
		if not fit(p) then return text("Dismount and leave combat before entering the ring.") end
		cancelEntry(p)
		if n<=1 then progress(p,10,true) end
		local token=tostring(getTimestampMilli())
		put(p,"transfer",token)
		put(p,"host",role)
		createEvent(400,name,"enterCourt",p,token)
	elseif act=="pause" and page=="queued" then
		cancelEntry(p)
	elseif act=="claim" and page=="prize" then
		return text(prize(p) or "Your victory is recorded. Please come back in a moment.")
	elseif act=="decline" then
		clear(p,"session")
	end
	return screen
end
