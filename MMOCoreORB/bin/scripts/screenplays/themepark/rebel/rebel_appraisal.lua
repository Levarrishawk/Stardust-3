-- In Good Hands, 01-03. The gallery account and appraisal belong to one character.
RebelAppraisal = ScreenPlay:new { screenplayName = "RebelAppraisal" }
registerScreenPlay("RebelAppraisal", true)

local S = RebelAppraisal
local Journal = require("managers.quest.journal")
local file = "RebelAntiquities"
local room = 37002117
local invitation = Journal.key("crsc_rael_second_opinion")
local duet = Journal.key("crsc_rael_unfinished_duet")
local price = Journal.key("crsc_rael_appraisal")
local function get(p, k) return readScreenPlayData(p, file, k) end
local function number(p, k) return tonumber(get(p, k)) or 0 end
local function put(p, k, v) writeScreenPlayData(p, file, k, tostring(v)) end

local letter = [[My dear friend,

I've bought the most extraordinary little trinket. It's an Alderaanian songbird in chased silver, scarcely the size of a meiloorun pit, and quite priceless. I'm certain you'll want to see it.

Kleya says I've paid twice what it's worth. I've pointed out that this is a very difficult thing to do with a priceless object. She's gone to fetch the invoice.

Do come by the shop and give me an honest appraisal. I'd be particularly grateful if you could arrive at a figure just before she gets back.

I have some rather good caf. Come whenever you please.

Luthen
Galactic Antiquities and Objects of Interest
Collective Commerce District, Coruscant (-2014, -23)]]

local reminder = [[My dear friend,

I have held off selling the little bird in the hope of a second opinion. Kleya has since checked my arithmetic in the back of her exercise book. I regret to say she has shown her work.

Do come and redress the balance.

Luthen
Galactic Antiquities and Objects of Interest
Collective Commerce District, Coruscant (-2014, -23)]]

local function veteran(p)
	local ghost = p and CreatureObject(p):getPlayerObject()
	return ghost and PlayerObject(ghost):hasBadge(THEME_PARK_REBEL_BADGE)
end

local function member(p)
	return veteran(p) and CreatureObject(p):getFaction() == FACTIONREBEL
end

local function record(p, quest, step, total)
	-- Login replays completed chapters. Remove old markers even if the journal is already current.
	if step == total then Journal.clearWaypoint(p, quest) end
	if Journal.done(p, quest) then return end
	if not Journal.active(p, quest) and not Journal.begin(p, quest, true) then return end
	for i = 0, step - 1 do
		if not Journal.taskDone(p, quest, i) then Journal.task(p, quest, i, "complete", false) end
	end
	if step == total then
		Journal.complete(p, quest, true)
	elseif not Journal.taskActive(p, quest, step) then
		Journal.task(p, quest, step, "active", true)
	end
end

S.record = record

local function inspected(p)
	return number(p, "feet") + number(p, "hinge") + number(p, "socket") == 3
end

local function sync(p)
	local stage = number(p, "stage")
	record(p, invitation, math.min(stage, 1), 1)
	if stage >= 1 then record(p, duet, math.min(stage - 1, 2), 2) end
	if stage >= 3 then
		local step = stage == 3 and (inspected(p) and 1 or 0) or math.min(stage - 2, 3)
		record(p, price, step, 3)
	end
	if stage == 5 and number(p, "account") == 1 and RebelSale then RebelSale:sync(p, true) end
end

function S:badgeEarned(p, _, badge)
	if tonumber(badge) ~= THEME_PARK_REBEL_BADGE or not veteran(p) then return 0 end
	if number(p, "badgeAt") == 0 and number(p, "invited") == 0 then
		put(p, "badgeAt", getTimestampMilli())
	end
	return 1
end

function S:playerLoggedIn(p)
	if not p or not CreatureObject(p):getPlayerObject() then return end
	if not veteran(p) then
		dropObserver(BADGEAWARDED, self.screenplayName, "badgeEarned", p)
		createObserver(BADGEAWARDED, self.screenplayName, "badgeEarned", p)
		return
	end
	if not member(p) then return end
	for _, planet in ipairs(ThemeParkRebel.requiredPlanets) do
		if not isZoneEnabled(planet) then return end
	end
	local now, earned, sent = getTimestampMilli(), number(p, "badgeAt"), number(p, "invited")
	if sent == 0 then
		-- A historical badge has no timestamp. New awards wait for a qualifying login.
		if earned > 0 and now - earned < 3600000 then return end
		sendMail("Luthen Rael", "I shall need an impartial witness", letter, CreatureObject(p):getFirstName())
		put(p, "invited", now)
	elseif number(p, "stage") == 0 and number(p, "reminded") == 0 and now - sent >= 30 * 86400000 then
		sendMail("Luthen Rael", "A second opinion on the songbird", reminder, CreatureObject(p):getFirstName())
		put(p, "reminded", now)
	end
	sync(p)
	if RebelEpilogue then RebelEpilogue:login(p) end
	if number(p, "stage") == 0 then
		Journal.waypoint(p, invitation, "coruscant", -2014, 40, -23, "Galactic Antiquities and Objects of Interest", "")
	end
end

function S:start()
	if not isZoneEnabled("coruscant") then return end
	local cell = getSceneObject(room)
	if not cell or SceneObject(cell):getParentID() ~= 37002116 then return end
	local id = readData("RebelAppraisal:kleya")
	local existing = id ~= 0 and getSceneObject(id)
	if existing and SceneObject(existing):getParentID() == room and SceneObject(existing):isAiAgent()
		and AiAgent(existing):getCreatureTemplateName() == "crsc_rael_kleya" then return end
	local girl = spawnMobile("coruscant", "crsc_rael_kleya", 0, -1.48, 0.90, 4.13, -65, room)
	if girl then
		AiAgent(girl):addObjectFlag(AI_STATIONARY)
		writeData("RebelAppraisal:kleya", SceneObject(girl):getObjectID())
	else
		printLuaError("RebelAppraisal: could not place Kleya in the gallery.")
	end
end

local function eligible(p, npc)
	return npc and member(p) and number(p, "invited") > 0
		and SceneObject(p):getParentID() == room and SceneObject(npc):getParentID() == room
		and SceneObject(p):getZoneName() == "coruscant" and SceneObject(npc):getZoneName() == "coruscant"
		and SceneObject(p):getDistanceTo(npc) <= 7
		and not CreatureObject(p):isDead() and not CreatureObject(p):isIncapacitated()
end

local resumes = { [0]="rael_bird", "rael_wind", "rael_heard", "rael_examine", "rael_evidence", "rael_account" }
local labels = { [0]="About the little bird in your letter...", "May I wind the bird?", "What was that sixth note?",
	"Let me look at the silver again.", "About that inscription...", "May I see my gallery account?" }
local parts = { rael_feet="feet", rael_hinge="hinge", rael_socket="socket" }
local values = { rael_silver="silver", rael_collector="collector", rael_music="musician" }
local function advance(p, stage)
	put(p, "stage", stage)
	sync(p)
end

function S:gallery(template, p, npc, screen, id)
	local function show(key) return LuaConversationTemplate(template):getScreen(key) end
	if not eligible(p, npc) then
		if id:sub(1, 5) == "rael_" then return show("gallery_exhibits") end
		return screen
	end
	local stage = number(p, "stage")
	if id:sub(1, 8) == "gallery_" then
		if not labels[stage] then return screen end
		local result = LuaConversationScreen(screen):cloneScreen()
		LuaConversationScreen(result):addOption(labels[stage], resumes[stage])
		if stage == 5 and RebelFriends then RebelFriends:offer(p,result) end
		if stage == 5 and RebelNight then RebelNight:offer(p,result) end
		if stage == 5 and RebelEmpties then RebelEmpties:offer(p,result) end
		if stage == 5 and RebelReceipt then RebelReceipt:offer(p,result) end
		if stage == 5 and RebelCharacter then RebelCharacter:offer(p,result) end
		if stage == 5 and RebelBought then RebelBought:offer(p,result) end
		if stage == 5 and RebelHouse then RebelHouse:offer(p,result) end
		if stage == 5 and RebelCustomer then RebelCustomer:offer(p,result) end
		return result
	end
	if stage == 5 and RebelCustomer and id:sub(1,14) == "rael_customer_" then
		return RebelCustomer:gallery(template,p,npc,screen,id)
	end
	if stage == 5 and RebelFriends and RebelFriends:gallery(p,id) then return screen end
	if stage == 5 and RebelHouse and (id == "rael_house_toolcase" or id == "rael_house_mate") then
		return show(RebelHouse:recover(p,npc,id))
	end
	if stage == 5 and RebelBought and id == "rael_invoice_copy" then
		return show(RebelBought:replaceInvoice(p,npc))
	end
	if stage == 5 and RebelCharacter and id == "rael_deposition_copy" then
		return show(RebelCharacter:replaceForm(p,npc))
	end
	if stage == 5 and RebelNight and id:sub(1,11) == "rael_night_" and RebelNight:gallery(p,npc,id) then return screen end
	if stage == 5 and RebelEmpties and id:sub(1,13) == "rael_empties_" and RebelEmpties:gallery(p,npc,id) then return screen end
	if stage == 5 and RebelReceipt and id:sub(1,13) == "rael_receipt_" and RebelReceipt:gallery(p,npc,id) then return screen end
	if stage == 0 and id == "rael_bird" then
		advance(p, 1)
	elseif stage == 1 and id == "rael_wind" then
		advance(p, 2)
		CreatureObject(p):playMusicMessage("sound/crsc_rael_songbird.snd")
	elseif stage == 2 and id == "rael_heard" then
		advance(p, 3)
	elseif stage == 2 and id == "rael_replay" then
		CreatureObject(p):playMusicMessage("sound/crsc_rael_songbird.snd")
		return show("rael_wind")
	elseif stage == 3 and parts[id] then
		put(p, parts[id], 1)
		sync(p)
	elseif stage == 3 and id == "rael_examine" then
		local result = LuaConversationScreen(screen):cloneScreen()
		local view = LuaConversationScreen(result)
		view:removeAllOptions()
		for _, part in ipairs({"feet", "hinge", "socket"}) do
			view:addOption("Examine the " .. part .. (number(p, part) == 1 and " (checked)" or ""), "rael_" .. part)
		end
		if inspected(p) then view:addOption("I have a valuation.", "rael_value") end
		view:addOption("I'll come back to this.", "gallery_goodbye")
		return result
	elseif stage == 3 and id == "rael_value" and inspected(p) then
		return screen
	elseif stage == 3 and values[id] and inspected(p) then
		put(p, "appraisal", values[id])
		advance(p, 4)
	elseif stage == 4 and id == "rael_evidence" then
		return screen
	elseif stage == 4 and id == "rael_accept" and get(p, "appraisal") ~= "" then
		put(p, "account", 1)
		advance(p, 5)
	elseif stage == 5 and id == "rael_account" then
		return screen
	else
		return show("gallery_veteran")
	end
	return screen
end
