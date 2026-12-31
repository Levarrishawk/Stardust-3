local Book = require("screenplays.quests.chandrila_trial_journal")
local name, prefix, site = "ChandrilaTrial", "ChandrilaTrial:", "ChandrilaMonastery:"
local field = "object/tangible/chandrila/trial_field.iff"
local opponents = {[10]="daro", [12]="jori", [16]="rellan"}
local title = "social_chandrila_eight"
local master = "combat_unarmed_master"
local letter = [[Master,

Seven Masters have answered the summons. I have left the eighth line for you.

The Trial of Eight is fought behind the monastery gates on Chandrila. Three victories in single combat earn you the title. Only those initiated into our art may witness the Trial.

You will fight bare-handed and without armor. Leave even your knucklers in your pack. Talla strips all enhancements before every bout. A forbidden technique costs you the entire draw.

Last year a novice called the yield. By the time the gong sounded, Jori Den could no longer close his hand.

That novice will stand witness again. He has one condition. Before you sign the book, you will hear him out.

If you accept, climb the south stair and pass through the door beneath the gong. I will be waiting in the Masters' Hall.

Veya Raan
Teras Kasi Monastery, Chandrila
6860, 5734]]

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
		tell(p,"Lille braced a closed fist. Hold your ground. Ask her to show you again.")
		clear(p,"lesson")
		return
	end
	if elapsed>=3000 and num(p,"issue")~=tonumber(token) then
		put(p,"issue",token)
		tell(p,"Lille opens her palm. Step back east to the mark at 6849, 5714.")
	elseif elapsed>=3000 and near(p,6849,5714,1.25) then
		clear(p,"lesson")
		advance(p,6)
		tell(p,"Lille can see the hand now. Speak to Tovin Sar.")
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
			say("talla","Stop. Orren, strike the eighth name.")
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
		tell(p,"Talla is waiting for the ring to clear. Ask again.") clean(p) return
	end
	local result=native("begin")
	if result~=5 then
		tell(p,result==-4 and "Recover after the purge. Your place in the draw is safe." or "Check your hands, armor and readiness. The bout did not start.")
		clean(p) return
	end
	put(p,"inside",1)
	move(p,6864,5730,-90)
	move(resolve("foe"),6856,5730,90)
	save("since",now) save("live",1) save("beat",0)
	tell(p,"Hold your mark until the gong. Bare hands and no armor. Use /peace to yield. A forbidden technique voids the draw.")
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
		say("talla","Gong! Begin.")
		tell(p,"The gong sounds. Begin.")
		if round~=12 then engage(p,npc) end
		save("beat",1)
	elseif round==12 then
		if beat==1 and (health<0.98 or elapsed>6000) then
			tell(p,"Jori turns your lead shoulder and catches your weight.")
			engage(p,npc)
			native("sweep") save("beat",2)
		elseif beat==2 and health<0.70 then
			tell(p,"Jori braces a CLOSED FIST on the stone. Talla holds the gong. Fight on.")
			opponent:doAnimation("kneel")
			save("beat",3)
		elseif beat==3 and health<0.55 then native("counter") save("beat",4) end
	elseif beat==1 and SceneObject(npc):getDistanceTo3d(p)<4 then
		native("rush") save("beat",2) save("rush",elapsed)
	elseif beat==2 and elapsed-state("rush")>1800 then
		native("sweep") save("beat",3)
		if round==10 then
			tell(p,"Daro's foot slips on the return. His guard is open.")
			opponent:setPosture(CROUCHED)
		end
	elseif beat==3 and round==10 and elapsed-state("rush")>4700 then
		opponent:setPosture(UPRIGHT) save("beat",4)
	elseif round==16 and beat==3 and health<0.64 then
		say(get(p,"corner"),get(p,"corner")=="daro" and "He's showing you my first step. Watch for the second."
			or "He wants you to think he's tired. He breathes through his nose when he's tired.")
		tell(p,"Rellan feints Daro's rush. Wait for his second step.")
		save("feint",elapsed) save("bait",opponent:getHAM(0)) save("beat",4)
	elseif round==16 and beat==4 then
		if opponent:getHAM(0)<state("bait") then native("counter") save("beat",5)
		elseif elapsed-state("feint")>3500 then native("rush") save("beat",5) end
	end
end

local function callYield(p)
	if not advance(p,18) then return end
	say("pog","Yield! His hand is open!")
	say("talla","Gong! The Trial is over.")
	tell(p,"Pog sees the open palm and calls the yield. Talla sounds the gong at once.")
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
			tell(p,"The exchange is safe. Speak to Talla to finish the call when you are ready.")
			clean(p) Book.sync(p,17,false)
		elseif elapsed>5000 and state("beat")~=9 then
			say("lille","Back to your mark, Master. Let him see.")
			tell(p,"Step back east to 6864, 5730.") save("beat",9)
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
			tell(p,"Rellan's palm lies flat beneath your guard. From the steps, Pog can see only your back. Step back to your east mark.")
			save("since",now)
			return
		end
		say("pog","Open palm! Yield!")
		tell(p,round==10 and "The gong sounds. Daro takes a seat on the seventh step. Jori beat Enna Var. Find him in the west gallery."
			or "Gong! Jori opens his hand. Rellan has beaten Pella Kes. Speak to Jori about your corner.")
	elseif result==6 then
		tell(p,"The exchange was interrupted. Talla will call this bout again.")
	elseif result==3 then
		tell(p,round==12 and "Jori steps away before the gong. Recover and ask Talla for another bout."
			or "The gong sounds. Rest and return to Talla. Your earlier wins stand.")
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
	if not CreatureObject(p):hasSkill(title) then return "Orren still has your title to enter. Come back after he has checked the book." end
	local player=PlayerObject(ghost(p))
	-- The active badge map exports its keys as globals. Never grant the
	-- former Lothal award if this zone is running a stale server archive.
	if BDG_CHANDRILA_EIGHT~=156 then return "Orren hasn't received the seal yet. I've saved your place." end
	if not player:hasBadge(BDG_CHANDRILA_EIGHT) then player:awardBadge(BDG_CHANDRILA_EIGHT) end
	if not player:hasBadge(BDG_CHANDRILA_EIGHT) then return "Orren is checking the seal. Come back in a moment." end
	if advance(p,22) then
		sendMail("Pog Kel","The kitchen",[[Master,

I went to tell Ama who won. She said she knew.

I asked her whether she could see the circle from the kitchen.

She said, "No, Pog. I heard you."

Pog Kel]],CreatureObject(p):getFirstName())
		tell(p,"The Eighth Name complete. You earned the Champion of the Eight badge and title, and the Sash of the Eight.")
		return "Sit, Champion. There are eight bowls. Count them if you like."
	end
end

local pages={"summons","boy","late","practice","practice","teacher","rules","draw","gate","booking","hand","booking","second","kee","champ","booking","resume","palm","record","write","supper"}
local replies={
	accept={1,"Ask Pog Kel. The pen can wait."},
	listen={2,"Jori heard me. He took his good hand away from his face. He thought I'd made it safe."},
	stones={3,"The practice stones are southwest of here."}, terms={6,"Talla has the terms. Know them before you sign."},
	agree={7,"Orren is waiting in the hall."},sign={8,"Daro's at the gate. Bring him in with you."},
	meet={9,"I'll be there. Go to Talla."},handshake={11,"Talla will call us."},
	jori={13,"I'll keep my eyes on his hands. Kee Lor is in the east gallery."},
	daro={13,"Daro will be glad of it. Speak to Kee in the east gallery."},
	heard={14,"I heard Rellan ask whether Jori was all right. Afterward. I can't tell you anything about before. Ask him."},
	ask={14,"He's right beside me."},final={15,"I'll take the west mark."},asked={18,"Tell Orren that. He always asks for a time."},
	pen={19,"I'll need him to write that down. Take him the book."},
	witness={20,"Pog Kel. There. I didn't know where to put the date. Ama saved you a seat on the west overlook."}
}
local contacts={"talla","pog","lille","tovin","veya","orren","daro","jori","kee","rellan","ama"}
local function meeting(p,npc)
	if not npc or not eligible(p) or step(p)==0 or get(p,"foul")~="" or SceneObject(p):getZoneName()~="chandrila"
			or SceneObject(p):getParentID()~=SceneObject(npc):getParentID() or SceneObject(p):getDistanceTo3d(npc)>8 then return "away" end
	local role
	for _,r in ipairs(contacts) do if readData(site..r)==id(npc) then role=r break end end
	if not role then return "away" end
	local n=step(p)
	if n>=22 then return "done" end
	if state("owner")==id(p) and state("live")~=0 then return "away" end
	if role=="talla" and opponents[n] then
		if state("owner")==id(p) and state("round")==n then return "warning" end
		if num(p,"queued")>0 then return "waiting" end
	end
	if n==5 and role=="lille" or n==17 and role=="talla" or Book.steps[n][2]==role then return pages[n] end
	if role=="orren" and n>=9 then return "results" end
	if role=="veya" then return "letter" end
	return "idle"
end
ChandrilaTrialHandler = conv_handler:new {}
function ChandrilaTrialHandler:getInitialScreen(p,npc,t)
	return LuaConversationTemplate(t):getScreen(meeting(p,npc))
end

-- Compare the live checkpoint, opponent nonce and the previous screen. Old
-- confirmations must never authorize a new rematch or an earlier draw.
function ChandrilaTrialHandler:runScreenHandlers(t,p,npc,selected,screen)
	if not screen then return end
	local conv=LuaConversationTemplate(t)
	local function show(k) return conv:getScreen(k) end
	local function text(line)
		local copy=LuaConversationScreen(show("finish")):cloneScreen()
		LuaConversationScreen(copy):setCustomDialogText(line)
		return copy
	end
	local page=meeting(p,npc)
	local act=LuaConversationScreen(screen):getScreenID()
	if page=="away" or act=="later" then return show(act=="later" and "later" or "away") end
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
	if act=="letter" or act=="supper" or act=="results" then
		local copy=LuaConversationScreen(screen):cloneScreen()
		local line=letter
		if act=="supper" then
			line=get(p,"corner")=="jori" and "Jori's cut the yellow fruit in two. He gave Rellan the bigger half. Sit down before he gives him yours."
				or "Daro carried that eighth bowl up the stair in one trip. Didn't stop once. He saved you the seat beside him."
		elseif act=="results" then
			line=n<11 and "Jori beat Enna. Rellan beat Odo. Pella beat Hanor. Your line with Daro is still blank."
				or n<13 and "Daro's out. You meet Jori. Rellan meets Pella." or "You beat Jori. Rellan beat Pella. That leaves the two of you."
		end
		LuaConversationScreen(copy):setCustomDialogText(line)
		return copy
	end
	if act==page then return screen end
	if act=="queue" and page=="booking" and ready(p) then
		put(p,"queued",getTimestampMilli())
		return text("Stay by the steps. Speak to me again when I call your name.")
	elseif act=="cancel" and (page=="waiting" or page=="warning") then
		clear(p,"queued")
		if state("owner")==id(p) then put(p,"ready",-1) end
		return text("Step away. Keep your place in the draw.")
	elseif act=="begin" and page=="warning" and ready(p) then
		put(p,"ready",state("foe"))
		return text("To your marks.")
	elseif act=="demo" and page=="practice" then
		if not near(p,6846,5714,2) then return text("Come within two paces of me and ask again.") end
		if n==4 then advance(p,5) end
		local now=getTimestampMilli()
		put(p,"lesson",now)
		tell(p,"Lille braces a CLOSED FIST on the stone. Hold your ground.")
		createEvent(350,name,"lesson",p,tostring(now))
		return text("Watch my hand.")
	elseif act=="call" and page=="resume" then
		callYield(p)
		return text("There. Pog saw it. Rellan is waiting in the east gallery.")
	elseif act=="collect" and page=="supper" then
		return text(supper(p) or "Give me a moment.")
	end
	local nextLine=replies[act]
	if nextLine and n==nextLine[1] then
		if n==13 then put(p,"corner",act) end
		if n==8 then put(p,"signed",1) end
		if advance(p,n+1) then return text(nextLine[2]) end
	end
	return screen
end
