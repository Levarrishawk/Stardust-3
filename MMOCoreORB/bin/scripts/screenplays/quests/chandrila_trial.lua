local Book = require("screenplays.quests.chandrila_trial_journal")
local name, prefix, site = "ChandrilaTrial", "ChandrilaTrial:", "ChandrilaMonastery:"
local field = "object/tangible/chandrila/trial_field.iff"
local opponents = {[10]="daro", [12]="jori", [16]="rellan"}
local title = "social_chandrila_eight"
local master = "combat_unarmed_master"
local letter = [[Master,

Seven Teras Kasi Masters have agreed to fight in the Trial of Eight on Chandrila. I'm offering you the last place. Win three single combats and you'll hold the title of Champion of the Eight.

Last year Jori Den surrendered in the final. One more blow landed before the gong, and it broke his hand. The novice who called the yield, Pog Kel, has agreed to stand witness again. I promised him that every fighter would hear his account before signing.

Come bare-handed and unarmored. Even knucklers are forbidden. We remove all enhancements before each bout. I'll have Talla explain the full rules before you commit.

Take the south stair at 6860, 5690, cross the courtyard and enter the door beneath the gong. I'll meet you in the Masters' Hall.

Veya Raan
Teras Kasi Monastery, Chandrila]]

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
local function advance(p,nextStep)
	if not eligible(p) or get(p,"foul")~="" or step(p)+1~=nextStep then return false end
	put(p,"step",nextStep)
	Book.sync(p,nextStep,true)
	return true
end
local function failed(p)
	local reason=get(p,"foul")
	if reason=="" then return false end
	for _,k in ipairs({"corner","lesson","issue","signed","queued","ready","session"}) do clear(p,k) end
	put(p,"step",1)
	Book.reset(p)
	Book.sync(p,1,true)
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
			and isZoneEnabled("chandrila") and actor("veya") and actor("orren") then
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

-- The caller must actually move. Both cues are printed even with animations off.
function Trial:lesson(p, token)
	if not eligible(p) or not here(p) or step(p)~=5 or num(p,"lesson")~=tonumber(token) then return end
	local elapsed=getTimestampMilli()-tonumber(token)
	if elapsed<3000 and not near(p,6846,5714,2) then
		tell(p,"You moved while Lille's fist was still closed. Ask her to repeat the exercise. Wait for the open palm.")
		clear(p,"lesson")
		return
	end
	if elapsed>=3000 and num(p,"issue")~=tonumber(token) then
		put(p,"issue",token)
		tell(p,"Lille opens her palm. Step back east to the mark at 6849, 5714.")
	elseif elapsed>=3000 and near(p,6849,5714,1.25) then
		clear(p,"lesson")
		advance(p,6)
		tell(p,"You stepped clear of Lille's hand. Speak to her instructor, Tovin Sar, beside the practice stones.")
		return
	end
	if elapsed<60000 then createEvent(350,name,"lesson",p,tostring(token)) end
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
		clear(p,"ready")
		if result==4 and get(p,"foul")=="" then put(p,"foul","a forbidden action") end
		if get(p,"foul")~="" then
			say("talla","Stop the fight! Orren, remove the challenger from the draw.")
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
	clear(p,"queued")
	clear(p,"lesson")
	if state("owner")==id(p) then clean(p) end
	clear(p,"session")
end

local function ready(p)
	return eligible(p) and here(p) and near(p,6872,5742,7) and not CreatureObject(p):isInCombat()
		and not CreatureObject(p):isRidingMount() and opponents[step(p)] and get(p,"foul")==""
end
-- Only one world tick consumes requests. A request is stored per character,
-- so two simultaneous conversations cannot overwrite each other's places.
local function callNext(visitors,now)
	local pick,oldest
	for _,p in ipairs(visitors) do
		if ghost(p) then
			local at=num(p,"queued")
			if at>0 then
				if not ready(p) or now-at>600000 then clear(p,"queued")
				elseif not oldest or at<oldest or (at==oldest and id(p)<id(pick)) then pick,oldest=p,at end
			end
		end
	end
	if not pick then return end
	clear(pick,"queued")
	local round=step(pick)
	local role=opponents[round]
	local resident=actor(role)
	if not resident then return end
	local npc=spawnMobile("chandrila","chandrila_trial_"..role,0,6856,563.2,5730,90,0)
	if not npc then tell(pick,"Your opponent is unavailable. Ask Talla again.") return end
	local result=trialOfEight("check",id(pick),id(npc))
	if result~=1 then
		remove(npc)
		tell(pick,result==-2 and "Remove all weapons, including knucklers, then ask Talla again."
			or result==-5 and "Remove every piece of armor and your personal shield before asking Talla again."
			or "Recover, stop performing and stand by Talla before you try again.")
		return
	end
	save("round",round) save("since",now) save("foe",id(npc)) save("owner",id(pick))
	writeData(site.."hidden:"..role,1)
	writeData(site.."bout",id(pick))
	remove(resident)
	tell(pick,"Talla calls your name. Speak to her within 45 seconds to confirm or step away. Your enhancements are still intact.")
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
		say("talla","Fight!")
		tell(p,"The gong sounds. Begin.")
		if round~=12 then engage(p,npc) end
		save("beat",1)
	elseif round==12 then
		if beat==1 and (health<0.98 or elapsed>6000) then
			tell(p,"Jori steps inside your guard and sweeps your leading leg.")
			engage(p,npc)
			native("sweep") save("beat",2)
		elseif beat==2 and health<0.70 then
			tell(p,"Jori braces himself on a CLOSED FIST. He hasn't yielded. Keep fighting!")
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
		say(get(p,"corner"),get(p,"corner")=="daro" and "I know that rush! Wait for his second step!"
			or "Don't reach for him! He's waiting to counter!")
		tell(p,"Rellan feints a rush. Hold your strike until he commits.")
		save("feint",elapsed) save("bait",opponent:getHAM(0)) save("beat",4)
	elseif round==16 and beat==4 then
		if opponent:getHAM(0)<state("bait") then native("counter") save("beat",5)
		elseif elapsed-state("feint")>3500 then native("rush") save("beat",5) end
	end
end

local function callYield(p,resuming)
	if not advance(p,18) then return end
	if resuming then
		say("pog","I saw Rellan lay his palm on the stone. He yielded.")
		say("talla","I accept your account, Pog. The challenger wins the Trial of Eight!")
		tell(p,"Pog confirms Rellan's yield. Talla sounds the gong. Speak to Rellan in the east gallery.")
		return
	end
	say("pog","Rellan yields! I saw his palm!")
	say("talla","The challenger wins the Trial of Eight!")
	tell(p,"Pog calls the yield. Talla sounds the gong at once. You've won the Trial of Eight. Speak to Rellan in the east gallery.")
end

local function referee(now)
	local b=getSceneObject(149610301)
	local who=state("owner")
	local wall=b and ensureField()
	if who==0 then
		if not b then return end
		local visitors=SceneObject(b):getPlayersInRange(55) or {}
		ejectVisitors(visitors,0)
		if wall and trialOfEight and actor("talla") and actor("veya") then callNext(visitors,now) end
		return
	end
	local p,npc=resolve("owner"),resolve("foe")
	local elapsed,round=now-state("since"),state("round")
	if not wall or not npc or not eligible(p) or not here(p) or get(p,"foul")~="" then clean(p) return end
	if now>=state("sweep") then
		save("sweep",now+1000)
		ejectVisitors(SceneObject(b):getPlayersInRange(18) or {},state("live")~=0 and who or 0)
	end
	if state("live")==0 then
		if not ready(p) or round~=step(p) or elapsed>=45000 or num(p,"ready")==-1 then clean(p)
		elseif num(p,"ready")==state("foe") then begin(p,b,now) end
		return
	end
	if not near(p,6860,5730,15) then clean(p) return end
	if not near(p,6860,5730,8.384) then move(p,6867,5730,-90) end
	if not near(npc,6860,5730,8.384) then move(npc,6853,5730,90) end
	if step(p)==17 then
		if not near(p,6864,5730,1.35) then save("leave",1) end
		if state("leave")==1 and near(p,6864,5730,1.35) then callYield(p) clean(p)
		elseif elapsed>=45000 then
			tell(p,"You've beaten Rellan. Speak to Talla at the gong steps to finish recording the yield.")
			clean(p) Book.sync(p,17,false)
		elseif elapsed>5000 and state("beat")~=9 then
			say("lille","Back to the east mark, Master! Pog needs to see Rellan's hand!")
			tell(p,"Move to the east mark at 6864, 5730. If you're already there, step off it and back on.") save("beat",9)
		end
		return
	end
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
	if result==2 and step(p)==round and native("freeze")==2 and advance(p,round+1) then
		if round==16 then
			save("leave",near(p,6864,5730,1.35) and 0 or 1)
			CreatureObject(npc):setPosture(CROUCHED)
			tell(p,"Rellan lays his palm flat. The fight is over, but you're blocking Pog's view. Step back to the east mark at 6864, 5730.")
			save("since",now)
			return
		end
		say("pog",round==10 and "Daro yields!" or "Jori yields!")
		tell(p,round==10 and "You beat Daro. Jori Den beat Enna Var and faces you in the semifinal. Meet Jori in the west gallery."
			or "You beat Jori. Rellan beat Pella Kes. Meet Jori in the west gallery to choose your second for the final.")
	elseif result==6 then
		tell(p,"The bout was interrupted. Speak to Talla to fight this round again.")
	elseif result==3 then
		tell(p,round==12 and "Jori steps back as soon as you yield. Recover, then ask Talla for a rematch. Your win over Daro stands."
			or "The gong sounds. Recover, then ask Talla to retry this round. You keep any earlier wins.")
	end
	clean(p)
	if result==2 and round==10 and actor("daro") then CreatureObject(actor("daro")):setPosture(POSTURESITTING) end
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

local function supper(p)
	if step(p)~=21 or not eligible(p) or get(p,"foul")~="" then return end
	if num(p,"sash")==0 then
		local bag=CreatureObject(p):getSlottedObject("inventory")
		if not bag or SceneObject(bag):isContainerFullRecursive() then return "Make room for your sash. Your seat is safe." end
		local item=giveItem(bag,"object/tangible/wearables/belt/belt_s12.iff",-1)
		if not item then return "I'll keep your sash here. Come back for it." end
		put(p,"sash",1)
		SceneObject(item):setCustomObjectName("Sash of the Eight")
		TangibleObject(item):setCustomizationVariable("/private/index_color_1",91)
		TangibleObject(item):setCustomizationVariable("/private/index_color_2",221)
	end
	if not CreatureObject(p):hasSkill(title) then awardSkill(p,title) end
	if not CreatureObject(p):hasSkill(title) then return "You've got the sash. Speak to me again in a moment while I check your title." end
	local player=PlayerObject(ghost(p))
	-- The active badge map exports its keys as globals. Never grant the
	-- former Lothal award if this zone is running a stale server archive.
	if BDG_CHANDRILA_EIGHT~=156 then return "Orren hasn't received the seal yet. I've saved your place." end
	if not player:hasBadge(BDG_CHANDRILA_EIGHT) then player:awardBadge(BDG_CHANDRILA_EIGHT) end
	if not player:hasBadge(BDG_CHANDRILA_EIGHT) then return "Orren is checking the seal. Come back in a moment." end
	if advance(p,22) then
		sendMail("Pog Kel","The kitchen",[[Master,

I ran to the kitchen to tell Ama you'd beaten Rellan. She said she already knew.

I asked if she could see the ring from the kitchen.

She said, "No, Pog. I heard you."

Pog Kel]],CreatureObject(p):getFirstName())
		tell(p,"The Eighth Name complete. You earned the Champion of the Eight badge and title, and the Sash of the Eight.")
		return "There's your bowl, Champion. Sit down before the soup gets cold."
	end
end

local pages={"summons","boy","late","practice","practice","teacher","rules","draw","gate","booking","hand","booking","second","kee","champ","booking","resume","palm","record","write","supper"}
-- These links advance the journal. Questions and requests for directions never do.
local advances={
	accept=1, listen=2, stones=3, terms=6, agree=7, sign=8, meet=9, handshake=11,
	jori=13, daro=13, heard=14, ask=14, final=15, asked=18, pen=19, witness=20
}
local directions={
	"Veya Raan is inside the Masters' Hall. Look for the door under the big gong.",
	"Pog Kel is on the steps with Talla. Ask him what he saw in last year's final.",
	"Talla Ven keeps the gong. She's standing beside Pog. Ask her why it sounded late.",
	"Lille Nemm teaches the yield at the practice stones southwest of the ring.",
	"Stay beside Lille until she opens her hand, then step east to the mark. Ask her to repeat it if you missed it.",
	"Tovin Sar's beside Lille at the practice stones. He'll want to know what you learned.",
	"Talla Ven will explain the rules. Find her by the gong steps.",
	"Orren Saat has the book in the Masters' Hall. Speak to him to enter the Trial.",
	"Daro Pell is up at the south gate. Tell him you've drawn him for the first bout.",
	"Talla's taking names for the quarterfinal. Report to her at the gong steps when you're ready to face Daro.",
	"Jori Den is with Tessu in the west gallery. He's your next opponent.",
	"Go to Talla at the gong steps when you're ready for the semifinal against Jori.",
	"Ask Jori in the west gallery about a second for the final. You can choose him or Daro.",
	"Kee Lor stands in Rellan's corner. You'll find them both in the east gallery.",
	"Speak to Rellan Vann in the east gallery before the final.",
	"Talla will call you and Rellan into the ring. Speak to her at the gong steps.",
	"You've beaten Rellan. Talla can help you finish recording the yield without another fight.",
	"Rellan's back in the east gallery. He wants a word with you.",
	"Orren needs your account of the final. He's inside the Masters' Hall.",
	"Pog needs to sign the witness line. Take Orren's book to him at the gong steps.",
	"Ama Sol has your sash. She's serving supper on the west overlook."
}
local greetings={
	veya="I asked Pog what the next eight fighters ought to learn. He's drawn up a whole lesson. Tovin's going to have some competition.",
	pog="Orren gave me the pen, Champion. He says I'll need it again next year.",
	talla="Pog called the yield and I struck the gong. This time he didn't have to look round to see if I'd heard him.",
	lille="Next time I'm showing someone when to step back, I'm going to tell them about your final.",
	tovin="Lille's telling the new students she trained the Champion. I suppose she did.",
	orren="Your name's in the book, Champion. Pog came back twice to check the ink was dry.",
	daro="I ran up the south stairs this morning. Didn't even notice the seventh step.",
	jori="Tessu says I can take the wrap off for supper. Good. Have you ever tried to eat soup with your other hand?",
	kee="Rellan's already asked me to watch the next Trial from his corner. I told him I'd like a turn in the ring.",
	rellan="Next time we meet, Champion, I'd like to try taking the east mark.",
	ama="If you're here for seconds, fetch me your bowl."
}
local rounds={[10]="Your quarterfinal is against Daro Pell.",[12]="You face Jori Den in the semifinal.",[16]="It's you and Rellan Vann in the final."}
local function results(n)
	if n==9 then return "You've drawn Daro Pell. He's at the south gate. The winner faces Jori Den or Enna Var." end
	if n==10 then return "Jori beat Enna. Rellan beat Odo. Pella beat Hanor. I'm waiting on your result against Daro." end
	if n<13 then return "You beat Daro. You'll face Jori in one semifinal. Rellan and Pella have the other." end
	if n<17 then return "You beat Jori and Rellan beat Pella. You and Rellan will fight for the title." end
	if n==17 then return "You've won the final. See Talla at the gong steps so Pog can confirm the yield." end
	if n==18 then return "You beat Rellan. Go speak to him in the east gallery, then come back and we'll fill in the book." end
	if n==20 then return "I still need Pog's signature. Take him the book at the gong steps." end
	return "You beat Daro, Jori and Rellan. Pog signed as witness. That's everything I need, Champion. Go see Ama on the west overlook."
end
local contacts={"talla","pog","lille","tovin","veya","orren","daro","jori","kee","rellan","ama"}
local function meeting(p,npc)
	if not npc or not online(p) or get(p,"foul")~="" or SceneObject(p):getZoneName()~="chandrila"
			or SceneObject(p):getParentID()~=SceneObject(npc):getParentID() or SceneObject(p):getDistanceTo3d(npc)>8 then return "away" end
	local role
	for _,r in ipairs(contacts) do if readData(site..r)==id(npc) then role=r break end end
	if not role then return "away" end
	local n=step(p)
	if not eligible(p) then return "novice" end
	if n==0 then return "pending" end
	if n>=22 then return "done",role end
	if state("owner")==id(p) and state("live")~=0 then return "away" end
	if role=="talla" and opponents[n] then
		if state("owner")==id(p) and state("round")==n then return "warning" end
		if num(p,"queued")>0 then return "waiting" end
	end
	if n==5 and role=="lille" or n==17 and role=="talla" or Book.steps[n][2]==role then return pages[n] end
	if role=="orren" and n>=9 then return "results" end
	return "idle"
end
ChandrilaTrialHandler = conv_handler:new {}
function ChandrilaTrialHandler:getInitialScreen(p,npc,t)
	local page=meeting(p,npc)
	return LuaConversationTemplate(t):getScreen(page)
end

-- Compare the live checkpoint, opponent nonce and the previous screen. Old
-- confirmations must never authorize a new rematch or an earlier draw.
function ChandrilaTrialHandler:runScreenHandlers(t,p,npc,selected,screen)
	if not screen then return end
	local conv=LuaConversationTemplate(t)
	local function show(k) return conv:getScreen(k) end
	local function text(line,base)
		local copy=LuaConversationScreen(show(base or "finish")):cloneScreen()
		LuaConversationScreen(copy):setCustomDialogText(line)
		return copy
	end
	local page,role=meeting(p,npc)
	local act=LuaConversationScreen(screen):getScreenID()
	if page=="away" or page=="novice" or page=="pending" then return show(page) end
	local n=step(p)
	if act==page then
		put(p,"session",id(npc).."/"..n.."/"..(page=="warning" and state("foe") or 0))
	else
		local s=CreatureObject(p):getConversationSession()
		local last=s and LuaConversationSession(s):getLastConversationScreen()
		local prev=last and LuaConversationScreen(last)
		if not prev or not selected or selected<0 or selected>=prev:getOptionCount() or prev:getOptionLink(selected)~=act
				or get(p,"session")~=id(npc).."/"..n.."/"..(page=="warning" and state("foe") or 0) then return show("away") end
	end
	if act=="idle" then return text(directions[n],"idle") end
	if act=="done" then return text(greetings[role],"done") end
	if act=="letter" then return text(letter,"letter") end
	if act=="results" then return text(results(n),"results") end
	if act=="supper" then
		local seat=get(p,"corner")=="jori"
			and "Jori just peeled a piece of fruit for Rellan. You should've seen Rellan's face."
			or "Daro carried the soup up the south stairs. Didn't stop once, and he saved you the seat beside him."
		return text(seat.." All eight of you eat together tonight. Here's your sash, Champion.","supper")
	end
	if act=="later" then
		if page=="results" then return text("I'll be here if you need to check the book again.") end
		if page=="waiting" then return text("Stay close. I'll call you as soon as the ring is free.") end
		if page=="supper" then return text("Take your time. I'll keep a bowl warm for you.") end
		return screen
	end
	if act=="booking" then
		return text(rounds[n].." Put away all weapons, knucklers, armor and shields. Stay beside me until I call your name.","booking")
	end
	if act=="warning" then
		return text(rounds[n].." Starting removes every enhancement, including food, drink, doctor and entertainer buffs. They won't come back. Fight bare-handed and unarmored. A forbidden action costs you the entire Trial. Ready?","warning")
	end
	if act==page then return screen end
	if act=="queue" and page=="booking" then
		if not ready(p) then return text("Dismount, leave combat and stand beside me before you join the queue.") end
		put(p,"queued",getTimestampMilli())
		return text("You're in the queue. Stay here and speak to me again when I call you.")
	elseif act=="cancel" and (page=="waiting" or page=="warning") then
		clear(p,"queued")
		if state("owner")==id(p) then put(p,"ready",-1) end
		return text("I've taken you out of the queue. Your place in the tournament is safe.")
	elseif act=="begin" and page=="warning" then
		if not ready(p) then return text("I can't send you in yet. Dismount, leave combat and stand beside me.") end
		put(p,"ready",state("foe"))
		return text("Wait for the gong before you strike.")
	elseif act=="demo" and page=="practice" then
		if not near(p,6846,5714,2) then return text("Come within two paces of me and ask again.") end
		if n==4 then advance(p,5) end
		local now=getTimestampMilli()
		put(p,"lesson",now)
		tell(p,"Lille braces a CLOSED FIST on the stone. Hold your ground.")
		createEvent(350,name,"lesson",p,tostring(now))
		return text("Watch my hand.")
	elseif act=="call" and page=="resume" then
		callYield(p,true)
		return text("That settles it. Rellan's waiting for you in the east gallery.")
	elseif act=="collect" and page=="supper" then
		return text(supper(p) or "Give me a moment.")
	end
	local checkpoint=advances[act]
	if checkpoint then
		if n~=checkpoint then return show("away") end
		if n==13 then put(p,"corner",act) end
		if n==8 then put(p,"signed",1) end
		if not advance(p,n+1) then return show("away") end
	end
	return screen
end
