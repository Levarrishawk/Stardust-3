-- In Good Hands 20. Each interview is independent. Nothing is signed or filed here.
RebelCharacter = ScreenPlay:new {screenplayName="RebelCharacter"}
registerScreenPlay("RebelCharacter",true)
local S = RebelCharacter
local Journal = require("managers.quest.journal")
local quest = Journal.key("crsc_rael_character")
local file = "RebelAntiquities"
local function get(p,k) return readScreenPlayData(p,file,k) end
local function put(p,k,v) writeScreenPlayData(p,file,k,tostring(v)) end
local function ready(p) return RebelHull:finished(p) end
local function stage(p) return tonumber(get(p,"characterStage")) or 0 end
local function oid(o) return SceneObject(o):getObjectID() end
local function previous(p)
	local s = CreatureObject(p):getConversationSession()
	local last = s and LuaConversationSession(s):getLastConversationScreen()
	return last and LuaConversationScreen(last):getScreenID()
end

local zone,capitol,audience,office = "alderaan",610000018,610000025,610000026
local prefix,actors = "RebelCharacter:","crsc_rael_character_"
local order = {"intake","release","pay"}
-- Local coordinates in the capitol's meeting room with the relief attache.
local staff = {
	intake={-25.4,3.225,18.4,55,"Lysa Venn","afraid"},
	release={-16.7,3.225,21.0,-85,"Corren Daal","genuine"},
	pay={-23.5,3.225,26.9,150,"Seni Vaal","wages"}
}
local function heard(p,k) return get(p,"hearing_"..k)==staff[k][6] end
local function pending(p)
	for _,k in ipairs(order) do if not heard(p,k) then return k end end
end
local function here(o,c)
	return o and SceneObject(o):getZoneName()==zone and SceneObject(o):getParentID()==c
end
local function near(p,o,c)
	return here(p,c) and here(o,c) and SceneObject(p):isPlayerCreature() and SceneObject(o):isAiAgent()
		and not CreatureObject(o):isDead() and not CreatureObject(p):isDead() and not CreatureObject(p):isIncapacitated()
		and SceneObject(p):getDistanceTo(o)<=4 and ready(p)
end
local function post(k)
	local id = readData(prefix..k)
	local o = id~=0 and getSceneObject(id)
	if here(o,office) and SceneObject(o):isAiAgent() and AiAgent(o):getCreatureTemplateName()==actors..k
		and not CreatureObject(o):isDead() then return o end
end
function S:staff(_,run)
	if tonumber(run)~=readData(prefix.."run") or not isZoneEnabled(zone) then return end
	local c = getSceneObject(office)
	if here(c,capitol) and SceneObject(c):isCellObject() then
		for k,d in pairs(staff) do
			if not post(k) then
				local o = spawnMobile(zone,actors..k,0,d[1],d[2],d[3],d[4],office)
				if here(o,office) and SceneObject(o):isAiAgent() and AiAgent(o):getCreatureTemplateName()==actors..k then
					AiAgent(o):addObjectFlag(AI_STATIONARY)
					writeData(prefix..k,oid(o))
				else
					if o then SceneObject(o):destroyObjectFromWorld() end
					printLuaError("RebelCharacter: missing "..k)
				end
			end
		end
	end
	createEvent(60000,self.screenplayName,"staff",nil,run)
end
function S:start()
	if not isZoneEnabled(zone) then return end
	local run = readData(prefix.."run")+1
	writeData(prefix.."run",run)
	self:staff(nil,tostring(run))
end

-- After the introduction, tasks 1 through 3 may be completed in any order.
local marks = {[0]="Bail Organa - Hessa's statement",[4]="Bail Organa - the pay clerk's question",
	[5]="Bail Organa - blank deposition",[6]="done"}
function S:sync(p,refresh)
	if not ready(p) then return end
	local n = stage(p)
	local mark = marks[n]
	local x,h,z = 1114.7,29.3,-1610.8
	if n==1 then
		local k = pending(p)
		if not k then
			n=4
			put(p,"characterStage",n)
			mark=marks[n]
		else
			local d = staff[k]
			mark = "Relief office - "..d[5]
			x,h,z = 1150+d[1],28+d[2],-1608+d[3]
		end
	end
	if not mark then return end
	if n==1 then
		if not Journal.active(p,quest) and not Journal.begin(p,quest,true) then return end
		if not Journal.taskDone(p,quest,0) then Journal.task(p,quest,0,"complete",false) end
		for i,k in ipairs(order) do
			if heard(p,k) then
				if not Journal.taskDone(p,quest,i) then Journal.task(p,quest,i,"complete",false) end
			elseif not Journal.taskActive(p,quest,i) then Journal.task(p,quest,i,"active",true) end
		end
	else
		RebelAppraisal.record(p,quest,n,6)
	end
	if n==6 and RebelBought then RebelBought:sync(p,refresh) end
	if not refresh and mark==get(p,"characterMark") then return end
	if n==6 then Journal.clearWaypoint(p,quest)
	elseif not Journal.waypoint(p,quest,zone,x,h,z,mark,"") then return end
	put(p,"characterMark",mark)
end
local function advance(p,n)
	put(p,"characterStage",n)
	S:sync(p,false)
end
function S:finished(p)
	return ready(p) and stage(p)==6 and get(p,"depositionIssued")=="1"
end

RaelReliefHandler = conv_handler:new {}
local function clerk(p,o)
	if not near(p,o,office) or stage(p)~=1 then return "private" end
	for _,k in ipairs(order) do
		local actor = post(k)
		if actor and oid(actor)==oid(o) then return heard(p,k) and k.."_end" or k end
	end
	return "private"
end
function RaelReliefHandler:getInitialScreen(p,o,t)
	return LuaConversationTemplate(t):getScreen(clerk(p,o))
end
local prompts = {intake="intake_copy",release="release_gate",pay="pay_ledger"}
function RaelReliefHandler:runScreenHandlers(t,p,o,selected,screen)
	if not screen then return screen end
	local id,k,from = LuaConversationScreen(screen):getScreenID(),clerk(p,o),previous(p)
	if id==k or id=="private" then return screen end
	if prompts[k] then
		if from==k and id==prompts[k] then return screen end
		if from==prompts[k] and id==k.."_end" then
			put(p,"hearing_"..k,staff[k][6])
			S:sync(p,false)
			if stage(p)==4 then CreatureObject(p):sendSystemMessage("All three accounts collected. Take Seni Vaal's question back to Senator Organa.") end
			return screen
		end
	end
	return LuaConversationTemplate(t):getScreen("private")
end

-- A case disk is only a copy. The gallery may replace a destroyed disk, never a live serial.
local path = "object/tangible/mission/crsc_rael_deposition.iff"
local function existing(p)
	local id = tonumber(get(p,"depositionSerial"))
	local o = id and getSceneObject(id)
	return o and SceneObject(o):getTemplateObjectPath()==path
end
local function issue(p)
	if existing(p) then return true end
	local bag = CreatureObject(p):getSlottedObject("inventory")
	if not bag or SceneObject(bag):isContainerFullRecursive() then return false end
	local disk = giveItem(bag,path,-1)
	if not disk then return false end
	put(p,"depositionSerial",oid(disk))
	SceneObject(disk):setCustomObjectName("Aldera Relief Office - Deposition (Witness Line Blank)")
	return true
end
local function missing(p)
	return S:finished(p) and get(p,"deposition")=="blank" and not existing(p)
end
function S:offer(p,result)
	if missing(p) then LuaConversationScreen(result):addOption("I lost the blank deposition. Is there a file copy?","rael_deposition_copy") end
end
function S:replaceForm(p,npc)
	local from = previous(p)
	if (from~="gallery_veteran" and from~="gallery_receipt" and from~="gallery_keepsake")
		or not npc or not SceneObject(npc):isAiAgent() or AiAgent(npc):getCreatureTemplateName()~="luthen_rael"
		or CreatureObject(npc):isDead() or not missing(p) then return "gallery_veteran" end
	return issue(p) and "rael_deposition_copy" or "rael_deposition_full"
end

-- Defer to Bail's native mission giver whenever he has the active Theme Park assignment.
rael_bail_conv_handler = theme_park_rebel_mission_giver_conv_handler:new {}
local handler = rael_bail_conv_handler
local hearings = {[0]="hearing_hessa",[1]="hearing_wait",[4]="hearing_return",[5]="hearing_form"}
local function hearing(p,o)
	if near(p,o,audience) and AiAgent(o):getCreatureTemplateName()=="bail_organa"
		and ThemeParkRebel:getActiveNpcNumber(p)~=2 then return hearings[stage(p)] end
end
function handler:getInitialScreen(p,o,t)
	local id = hearing(p,o)
	if id then return LuaConversationTemplate(t):getScreen(id) end
	return conv_handler.getInitialScreen(self,p,o,t)
end
local intro = {hearing_hessa="hearing_court",hearing_court="hearing_staff",hearing_staff="hearing_begin"}
local report = {hearing_return="hearing_pay",hearing_pay="hearing_kord",hearing_kord="hearing_consent",hearing_consent="hearing_seal"}
function handler:runScreenHandlers(t,p,o,selected,screen)
	if not screen then return screen end
	local id = LuaConversationScreen(screen):getScreenID()
	if id:sub(1,8)~="hearing_" then return mission_giver_conv_handler.runScreenHandlers(self,t,p,o,selected,screen) end
	local first,from = hearing(p,o),previous(p)
	if first==id or id=="hearing_pause" then return screen end
	if first=="hearing_hessa" and intro[from]==id then
		if id=="hearing_begin" then advance(p,1) end
		return screen
	elseif first=="hearing_return" and not pending(p) and report[from]==id then
		if id=="hearing_seal" then
			put(p,"deposition","blank")
			advance(p,5)
		end
		return screen
	elseif first=="hearing_form" and (from==first or from=="hearing_seal") and id=="hearing_take" then
		if not issue(p) then return LuaConversationTemplate(t):getScreen("hearing_full") end
		put(p,"depositionIssued",1)
		advance(p,6)
		return screen
	end
	return LuaConversationTemplate(t):getScreen("hearing_pause")
end