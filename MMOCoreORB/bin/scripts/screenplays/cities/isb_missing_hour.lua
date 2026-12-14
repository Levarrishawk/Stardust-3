-- Imperial service file. Progress and issue receipts belong to the character, never the military rank.
IsbMissingHour = ScreenPlay:new { screenplayName = "IsbMissingHour" }
registerScreenPlay("IsbMissingHour", true)

local S = IsbMissingHour
local file = "ISBService"
local Journal = require("managers.quest.journal")
local hourQuest = Journal.key("crsc_isb_missing_hour")
local personnelQuest = Journal.key("crsc_isb_personnel")
local Personnel = require("cities.isb_personnel")
local continuityQuest = Journal.key("crsc_isb_continuity")
local Continuity = require("cities.isb_continuity")
local annexQuest = Journal.key("crsc_isb_unaccounted")
local Annex = require("cities.isb_unaccounted")
local datesQuest = Journal.key("crsc_isb_coincidence")
local Dates = require("cities.isb_coincidence")
local filesQuest = Journal.key("crsc_isb_files")
local Files = require("cities.isb_files")
local corporalQuest = Journal.key("crsc_isb_corporal")
local Corporal = require("cities.isb_corporal")
local livingQuest = Journal.key("crsc_isb_living")
local Living = require("cities.isb_living")
local civilQuest = Journal.key("crsc_isb_civil")
local Civil = require("cities.isb_civil")
local jurisdictionQuest = Journal.key("crsc_isb_jurisdiction")
local Jurisdiction = require("cities.isb_jurisdiction")
local arrangementQuest = Journal.key("crsc_isb_arrangement")
local Arrangement = require("cities.isb_arrangement")
local republicQuest = Journal.key("crsc_isb_republic")
local Republic = require("cities.isb_republic")
local equipmentQuest = Journal.key("crsc_isb_equipment")
local Equipment = require("cities.isb_equipment")
local sixQuest = Journal.key("crsc_isb_six")
local Six = require("cities.isb_six")
local stateQuest = Journal.key("crsc_isb_state")
local State = require("cities.isb_state")
local senatorQuest = Journal.key("crsc_isb_senator")
local Senator = require("cities.isb_senator")
local householdQuest = Journal.key("crsc_isb_household")
local Household = require("cities.isb_household")
local assessmentQuest = Journal.key("crsc_isb_assessment")
local Assessment = require("cities.isb_assessment")
local upstairsQuest = Journal.key("crsc_isb_upstairs")
local Upstairs = require("cities.isb_upstairs")
local leaveQuest = Journal.key("crsc_isb_leave")
local Leave = require("cities.isb_leave")
local Outcome = require("cities.isb_outcome")
local Caps = require("cities.isb_caps")
S.worksGuardDown = Equipment.guardDown
S.cuttersDown = Living.guardDown
S.annexGuardDown = Annex.guardDown
S.lotGuardDown = Personnel.guardDown
local function get(p, k) return readScreenPlayData(p, file, k) end
local function number(p, k) return tonumber(get(p, k)) or 0 end
local function put(p, k, value) writeScreenPlayData(p, file, k, tostring(value)) end
local function stage(p) return number(p, "hourStage") end
local function personnelStage(p) return number(p, "personnelStage") end
local function continuityStage(p) return number(p, "continuityStage") end
local function annexStage(p) return number(p, "annexStage") end
local function datesStage(p) return number(p, "datesStage") end
local function filesStage(p) return number(p, "filesStage") end
local function corporalStage(p) return number(p, "corporalStage") end
local function livingStage(p) return number(p, "livingStage") end
local function civilStage(p) return number(p, "civilStage") end
local function jurisdictionStage(p) return number(p, "jurisdictionStage") end
local function arrangementStage(p) return number(p, "arrangementStage") end
local function republicStage(p) return number(p, "republicStage") end
local function equipmentStage(p) return number(p, "equipmentStage") end
local function sixStage(p) return number(p, "sixStage") end
local function stateStage(p) return number(p, "stateStage") end
local function senatorStage(p) return number(p, "senatorStage") end
local function senateCleared(p)
	return stateStage(p) == 9 and get(p, "rank") == "captain"
		and number(p, "directorateFiled") == 1 and number(p, "galleryPass") == 1
end
local function householdStage(p) return number(p, "householdStage") end
local function householdCleared(p)
	local lead = get(p, "householdLead")
	return senateCleared(p) and senatorStage(p) == 8 and number(p, "actCompared") == 1
		and (lead == "warrants" or lead == "clerk")
end
local function assessmentStage(p) return number(p, "assessmentStage") end
local function assessmentCleared(p)
	local report = get(p, "householdReport")
	return householdCleared(p) and householdStage(p) == 11 and number(p, "settlementMatched") == 1
		and (report == "abstract" or report == "protest")
end
local function upstairsStage(p) return number(p, "upstairsStage") end
local function upstairsCleared(p)
	local source = get(p, "assessmentSource")
	return assessmentCleared(p) and assessmentStage(p) == 8 and number(p, "assessmentMatched") == 1
		and (source == "named" or source == "sealed")
end
local function leaveStage(p) return number(p, "leaveStage") end
local function leaveCleared(p)
	local challenge = get(p, "kestChallenge")
	return upstairsCleared(p) and upstairsStage(p) == 8 and number(p, "exerciseMatched") == 1
		and (challenge == "price" or challenge == "succession")
end
local function senior(p)
	local rank = get(p, "rank")
	return rank == "senior_lieutenant" or rank == "captain" or rank == "supervisor"
end
local function commissioned(p)
	return get(p, "rank") == "lieutenant" or senior(p)
end

-- Subsequent cases start at 1 and close one step beyond their last journal task.
local cases = {
	{stage=personnelStage, quest=personnelQuest, chapter=Personnel},
	{stage=continuityStage, quest=continuityQuest, chapter=Continuity},
	{stage=annexStage, quest=annexQuest, chapter=Annex},
	{stage=datesStage, quest=datesQuest, chapter=Dates},
	{stage=filesStage, quest=filesQuest, chapter=Files, senior=true},
	{stage=corporalStage, quest=corporalQuest, chapter=Corporal, senior=true},
	{stage=livingStage, quest=livingQuest, chapter=Living, senior=true},
	{stage=civilStage, quest=civilQuest, chapter=Civil, senior=true},
	{stage=jurisdictionStage, quest=jurisdictionQuest, chapter=Jurisdiction, senior=true},
	{stage=arrangementStage, quest=arrangementQuest, chapter=Arrangement, senior=true},
	{stage=republicStage, quest=republicQuest, chapter=Republic, senior=true},
	{stage=equipmentStage, quest=equipmentQuest, chapter=Equipment, senior=true},
	{stage=sixStage, quest=sixQuest, chapter=Six, senior=true},
	{stage=stateStage, quest=stateQuest, chapter=State, senior=true},
	{stage=senatorStage, quest=senatorQuest, chapter=Senator, senior=true},
	{stage=householdStage, quest=householdQuest, chapter=Household, senior=true},
	{stage=assessmentStage, quest=assessmentQuest, chapter=Assessment, senior=true},
	{stage=upstairsStage, quest=upstairsQuest, chapter=Upstairs, senior=true},
	{stage=leaveStage, quest=leaveQuest, chapter=Leave, senior=true},
}
local function player(p)
	if not p or not SceneObject(p):isPlayerCreature() then return end
	local g = CreatureObject(p):getPlayerObject()
	if g and PlayerObject(g):hasBadge(THEME_PARK_IMPERIAL_BADGE) then return PlayerObject(g) end
end

local destinations = {
	hq = {"ISB Headquarters - Sector Briefing", -125, 5472},
	customs = {"Customs - Inspector Vennor", -162, 3275},
	pilot = {"Jubilee Room - Tug Pilot Nera Dall", -231, 3218},
	berth = {"Berth Twelve - Service Register", -23, 3092},
}
for _, case in ipairs(cases) do
	for name, point in pairs(case.chapter.destinations) do destinations[name] = point end
end
local function route(p, ghost, destination)
	local id = number(p, "waypoint")
	if id > 0 and destination == get(p, "destination") and getSceneObject(id) then return end
	if id > 0 then ghost:removeWaypoint(id, true) end
	local d = destinations[destination]
	local nextId = d and ghost:addWaypoint(d[5] or "coruscant", d[1], "", d[2], d[4] or 40, d[3], WAYPOINT_PURPLE, true, true, 0, 1)
	put(p, "waypoint", nextId or 0)
	put(p, "destination", destination)
end

local function journal(p, quest, n, total)
	if Journal.done(p, quest) then return end
	if not Journal.active(p, quest) and not Journal.begin(p, quest, true) then return end
	for i = 0, n - 1 do
		if not Journal.taskDone(p, quest, i) then Journal.task(p, quest, i, "complete", false) end
	end
	if n == total then
		Journal.complete(p, quest, true)
	elseif not Journal.taskActive(p, quest, n) then
		Journal.task(p, quest, n, "active", true)
	end
end

local function sync(p, ghost)
	local n = stage(p)
	journal(p, hourQuest, n, 9)
	if n < 9 then
		route(p, ghost, n == 5 and "customs" or n == 6 and "pilot" or n == 7 and "berth" or "hq")
		return
	end
	local destination = ""
	for _, case in ipairs(cases) do
		local step, points = case.stage(p), case.chapter.route
		if step < 1 or step > #points + 1 then break end
		if case.chapter == Six and step <= 5 then
			Six.syncInterviews(p, case.quest)
		else
			journal(p, case.quest, step - 1, #points)
		end
		if step <= #points then
			destination = points[step]
			if type(destination) == "function" then destination = destination(p) end
			break
		end
	end
	route(p, ghost, destination)
end

-- Refresh personal permissions after parent transfer, outside the container callback.
function S:applyLeave(p)
	if p and SceneObject(p):isPlayerCreature() and CreatureObject(p):getPlayerObject() then Leave.refresh(p) end
	return 0
end
function S:leaveCell(p, cell)
	if not p or not SceneObject(p):isPlayerCreature() or not Leave.suspended(p) then return 1 end
	if cell then
		local id = SceneObject(cell):getObjectID()
		if (id > 1493902000 and id <= 1493902024) or id == 1493525001 or id == 1493525002 then
			createEvent(200, self.screenplayName, "applyLeave", p, "")
		end
	end
	return 0
end
local function watchLeave(p)
	if not hasObserver(PARENTCHANGED, S.screenplayName, "leaveCell", p) then
		createObserver(PARENTCHANGED, S.screenplayName, "leaveCell", p)
	end
	Leave.refresh(p)
end
local function advanceLeave(p, ghost, n)
	if n == 2 then
		put(p, "clearance", "suspended")
		put(p, "detention", "served")
	elseif n == 4 then
		put(p, "detention", "naval")
	elseif n == 7 then
		put(p, "navalAuthority", "continuity")
	end
	put(p, "leaveStage", n)
	if n == 2 then watchLeave(p) end
	sync(p, ghost)
	if n == 7 and IsbRepublicCenter then IsbRepublicCenter:invitation(p) end
end
local function advanceUpstairs(p, ghost, n)
	put(p, "upstairsStage", n)
	sync(p, ghost)
end
local function advanceAssessment(p, ghost, n)
	put(p, "assessmentStage", n)
	sync(p, ghost)
end
-- Serve the same invitation on hand-in and on the first login of an existing captain.
local function inviteAssessment(p, ghost)
	if assessmentStage(p) ~= 0 or not assessmentCleared(p) or stage(p) ~= 9 or number(p, "summoned") == 0 then return end
	for _, case in ipairs(cases) do
		if case.chapter == Assessment then break end
		if case.stage(p) ~= #case.chapter.route + 1 then return end
	end
	sendMail("Corporal D. Meero", "Supplementary observations", Assessment.letter, CreatureObject(p):getFirstName())
	advanceAssessment(p, ghost, 1)
	return true
end
local function advanceHousehold(p, ghost, n)
	put(p, "householdStage", n)
	if n == 11 and inviteAssessment(p, ghost) then return end
	sync(p, ghost)
end
local function advanceSenator(p, ghost, n)
	put(p, "senatorStage", n)
	sync(p, ghost)
end
local function advanceState(p, ghost, n)
	put(p, "stateStage", n)
	sync(p, ghost)
end

local function advanceSix(p, ghost, n)
	put(p, "sixStage", n)
	sync(p, ghost)
end

local function advanceEquipment(p, ghost, n)
	put(p, "equipmentStage", n)
	sync(p, ghost)
end

local function advanceRepublic(p, ghost, n)
	put(p, "republicStage", n)
	sync(p, ghost)
end

local function advanceArrangement(p, ghost, n)
	put(p, "arrangementStage", n)
	sync(p, ghost)
end

local function advanceJurisdiction(p, ghost, n)
	put(p, "jurisdictionStage", n)
	sync(p, ghost)
end

local function advanceCivil(p, ghost, n)
	put(p, "civilStage", n)
	sync(p, ghost)
end

local function advanceLiving(p, ghost, n)
	put(p, "livingStage", n)
	sync(p, ghost)
end

local function advanceCorporal(p, ghost, n)
	put(p, "corporalStage", n)
	sync(p, ghost)
end

local function advanceFiles(p, ghost, n)
	put(p, "filesStage", n)
	sync(p, ghost)
end

local function advanceDates(p, ghost, n)
	put(p, "datesStage", n)
	sync(p, ghost)
end

local function advanceAnnex(p, ghost, n)
	put(p, "annexStage", n)
	sync(p, ghost)
end

local function advanceContinuity(p, ghost, n)
	put(p, "continuityStage", n)
	sync(p, ghost)
end

local function advancePersonnel(p, ghost, n)
	put(p, "personnelStage", n)
	sync(p, ghost)
end

local function advance(p, ghost, n)
	put(p, "hourStage", n)
	sync(p, ghost)
end

local letter = [[Your name has appeared on three separate recommendations submitted to this office during the preceding month.

Ordinarily, I would consider such enthusiasm on the part of one's superiors sufficient reason to question their motives. Having reviewed your service record, however, I find myself inclined to agree with them.

I have an assignment requiring discretion, independent judgment and familiarity with Imperial procedure.

Report to the Sector Briefing Room on the main level of the COMPNOR Arcology, Federal District, Coruscant. Present yourself to me there.

You need make no arrangements with your present commanding officer. Those arrangements have already been made.

Captain Lio Partagaz
Investigations Branch
Imperial Security Bureau]]

-- The badge bitset has no historical dates. Only a first award starts a new waiting period.
function S:badgeEarned(p, _, badge)
	if tonumber(badge) ~= THEME_PARK_IMPERIAL_BADGE or not player(p) then return 0 end
	if number(p, "badgeAt") == 0 and number(p, "summoned") == 0 then
		put(p, "badgeAt", getTimestampMilli())
	end
	return 1
end

function S:playerLoggedIn(p)
	if not p or not CreatureObject(p):getPlayerObject() then return end
	Caps.onLogin(p)
	if IsbRepublicCenter and isZoneEnabled("coruscant") then IsbRepublicCenter:playerLoggedIn(p) end
	local ghost = player(p)
	if not ghost then
		dropObserver(BADGEAWARDED, self.screenplayName, "badgeEarned", p)
		createObserver(BADGEAWARDED, self.screenplayName, "badgeEarned", p)
		return
	end
	if not isZoneEnabled("coruscant") then return end
	if Leave.suspended(p) then watchLeave(p) end
	if Outcome.started(p) then return Outcome.login(p) end
	local now, earned, sent = getTimestampMilli(), number(p, "badgeAt"), number(p, "summoned")
	if sent == 0 then
		if earned > 0 and now - earned < 3600000 then return end
		sendMail("Captain Lio Partagaz", "Particular suitability for field assignment", letter, CreatureObject(p):getFirstName())
		put(p, "summoned", now)
	elseif number(p, "reported") == 0 and stage(p) == 0 and number(p, "reminded") == 0 and now - sent >= 30 * 86400000 then
		sendMail("Captain Lio Partagaz", "Second notice - Particular suitability for field assignment", letter, CreatureObject(p):getFirstName())
		put(p, "reminded", now)
	end
	if stage(p) < 9 or not Journal.done(p, hourQuest) then return sync(p, ghost) end
	if inviteAssessment(p, ghost) then return end
	for _, case in ipairs(cases) do
		if case.stage(p) > 0 and not Journal.done(p, case.quest) then return sync(p, ghost) end
	end
end

-- Match the Bureau outfit. No item, including the cylinder, is a credential on its own.
local issue = {
	{"object/tangible/wearables/jacket/jacket_s03.iff", "ISB officer's tunic", 24},
	{"object/tangible/wearables/pants/pants_s15.iff", "ISB officer's trousers", 41},
	{"object/tangible/wearables/hat/hat_imp_s01.iff", Caps.officer},
	{"object/tangible/wearables/boots/boots_s14.iff", "ISB officer's boots", 31},
	{"object/tangible/holiday/empire_day/component/rank_code_cylinder.iff", "ISB field identification cylinder"},
}
local function commission(p, ghost)
	local bag = CreatureObject(p):getSlottedObject("inventory")
	local issued = number(p, "issued")
	if not bag or SceneObject(bag):getContainerVolumeLimit() - SceneObject(bag):getCountableObjectsRecursive() < #issue - issued then
		return "full"
	end
	for i = issued + 1, #issue do
		local entry = issue[i]
		local item = giveItem(bag, entry[1], -1)
		if not item then return "retry" end
		put(p, "issued", i)
		SceneObject(item):setCustomObjectName(entry[2])
		if entry[2] == Caps.officer then Caps.issue(item)
		elseif entry[3] then TangibleObject(item):setCustomizationVariable("/private/index_color_1", entry[3]) end
	end
	put(p, "rank", "lieutenant")
	advance(p, ghost, 1)
	return "commission"
end

-- Cell-local X, height, Y, heading. World posts use the port's existing 40 m deck.
local posts = {
	partagaz = {1493902008, 4.7, .06, -4.0, 28, "isb_partagaz"},
	meero = {1493902008, 7.35, .06, -4.1, -30, "isb_meero"},
	inspector = {0, -161.9, 40, 3274.85, -116, "isb_customs"},
	pilot = {37000316, -4.35, .25, 2.65, 110, "isb_tug_pilot"},
	records = {1493902004, -9.18, .06, 18.99, -90, "object/tangible/furniture/imperial/data_terminal_s1.iff", 2,
		"Berth Twelve - Registry", "Compare departure manifests",
		"LIGHTER   KESTREL   /   12\n\n05:47   Made fast. Freight received, 46 sealed drums.\n06:00   Berth released. Departure time entered by correction.\n\nThe original sheet has been rubbed through at the departure field. The carbon underneath still reads 07:00. Both copies bear the same clerk's seal."},
	analysis = {1493902003, -25.78, .06, 17.30, 90, "object/tangible/furniture/all/frn_all_data_terminal_free_s1.iff", 3,
		"Imagery Analysis - Tug 19", "Examine the pilot's image",
		"TUG 19   /   CAPTURE 06:38\n\nThe dial in the foreground runs backwards. This is a reflection in the tug's windscreen.\n\nReversing the image resolves the hull lettering. KESTREL. Her port coupling is still attached to Berth Twelve. Someone is standing on the passenger steps."},
	watch = {1493902014, 5.48, 8.06, -5.0, -90, "object/tangible/furniture/imperial/data_terminal_s2.iff", 4,
		"Traffic Watch - Berth Twelve", "Review traffic recording",
		"PORT FEED   /   CAMERA 12\n\n06:00:02   A tug hand drops his cap. It rolls under a cart.\n06:00:08   The same man drops the same cap.\n06:00:14   Again.\n\nAt 07:00 the cart is gone. The port supplied six seconds of footage, repeated for an hour. Question the customs inspector on the west forecourt."},
	berth = {0, -23, 40, 3092, 22, "object/tangible/furniture/all/frn_all_data_terminal_free_s2.iff", 7,
		"Berth Twelve - Service Register", "Recover the boarding count",
		"KERBSIDE SERVICE   /   KESTREL\n\n06:31   Passenger bridge connected. Inbound count 0.\n06:42   Bridge withdrawn. Inbound count 6. Outbound count 0.\n07:00   Moorings released.\n\nSix individual transit receipts. All six carry the same employer code, LIMERGE POWER. The passenger manifest is blank."},
}
for _, case in ipairs(cases) do
	for name, post in pairs(case.chapter.posts) do posts[name] = post end
end
local prefix = "IsbMissingHour:"
for name, post in pairs(Outcome.posts) do posts[name] = post end
local function id(o) return SceneObject(o):getObjectID() end
-- Seated Arcology staff have their own spawn owner and respawn key.
local function postId(role)
	return readData(posts[role].actorKey or prefix .. role)
end
local function current(role)
	local value = postId(role)
	if value ~= 0 then return getSceneObject(value) end
end
local function nearby(p, o, role)
	local spec = posts[role]
	return p and o and spec and postId(role) == id(o)
		and SceneObject(p):getZoneName() == (spec.planet or "coruscant")
		and SceneObject(o):getZoneName() == (spec.planet or "coruscant")
		and SceneObject(o):getParentID() == spec[1] and SceneObject(p):getParentID() == spec[1]
		and not CreatureObject(p):isDead() and not CreatureObject(p):isIncapacitated()
		and SceneObject(p):getDistanceTo(o) <= 7
end

local interviewKey = prefix .. "custodyMeero"
local meetingKey = prefix .. "recordsMeero"
function S:staff(_, run)
	if readData(prefix .. "run") ~= tonumber(run) or not isZoneEnabled("coruscant") then return end
	Corporal.release(interviewKey)
	Assessment.release(meetingKey)
	Leave.release()
	Outcome.staff()
	Living.release()
	for role, spec in pairs(posts) do
		local planet = spec.planet or "coruscant"
		if not spec.onCall and isZoneEnabled(planet) and not current(role) and (spec[1] == 0 or getSceneObject(spec[1])) then
			local o
			if spec[7] then
				o = spawnSceneObject(planet, spec[6], spec[2], spec[3], spec[4], spec[1], math.rad(spec[5]))
				if o then
					SceneObject(o):setCustomObjectName(spec[8])
					SceneObject(o):setObjectMenuComponent("IsbEvidenceMenu")
				end
			else
				o = spawnMobile(planet, spec[6], 0, spec[2], spec[3], spec[4], spec[5], spec[1])
				if o then AiAgent(o):addObjectFlag(AI_STATIONARY) end
			end
			if o then
				if SceneObject(o):getParentID() == spec[1] and SceneObject(o):getZoneName() == planet then
					writeData(prefix .. role, id(o))
				else
					SceneObject(o):destroyObjectFromWorld()
				end
			end
		end
	end
	createEvent(60000, self.screenplayName, "staff", nil, run)
end

function S:start()
	if not isZoneEnabled("coruscant") then return end
	local run = readData(prefix .. "run") + 1
	writeData(prefix .. "run", run)
	self:staff(nil, tostring(run))
end

local function identify(o)
	if o then
		for role in pairs(posts) do
			if postId(role) == id(o) then return role end
		end
	end
end

local function evidence(o, p)
	if identify(o) == "inquiryDesk" or (p and SceneObject(p):isPlayerCreature() and Outcome.started(p)) then return end
	local role = identify(o)
	local spec = posts[role]
	if not spec or not spec[7] or not player(p) or not nearby(p, o, role) then return end
	if Leave.suspended(p) and not Leave.posts[role] then return end
	local n = stage(p)
	for _, case in ipairs(cases) do
		if case.chapter.posts[role] then
			if n ~= 9 or not commissioned(p) then return end
			if case.senior and not senior(p) then return end
			if case.chapter == Senator and not senateCleared(p) then return end
			if case.chapter == Household and not householdCleared(p) then return end
			if case.chapter == Assessment and not assessmentCleared(p) then return end
			if case.chapter == Upstairs and not upstairsCleared(p) then return end
			if case.chapter == Leave and not leaveCleared(p) then return end
			for _, prior in ipairs(cases) do
				if prior == case then break end
				if prior.stage(p) ~= #prior.chapter.route + 1 then return end
			end
			n = case.stage(p)
			break
		end
	end
	if Leave.posts[role] then
		if not Leave.valid(p, n) then return end
		spec = Leave.entry(p, role, n)
	end
	if Assessment.posts[role] then spec = Assessment.entry(p, role, n) end
	if role == "returnBook" then spec = Household.returns(p) end
	if role == "recorder" and n >= Corporal.audit[7] then return Corporal.audit, n, role end
	if role == "jointMinute" and n >= spec[7] then return Jurisdiction.minute(get(p, "navalTerms")), n, role end
	if n >= spec[7] then return spec, n, role end
end

-- Case comparisons use the same validated list callback. Keep the answer
-- bound to the live terminal so a previous case cannot unlock this one.
local comparisons = {
	houseProgramme = {flag="receiptMatched", answer="navy", chapter=Leave},
	drillBoard = {flag="exerciseMatched", answer="succession", chapter=Upstairs},
	assessmentDesk = {flag="assessmentMatched", answer="sweep", chapter=Assessment},
	settlementBook = {flag="settlementMatched", answer="bearer", chapter=Household},
	actsRecord = {flag="actCompared", answer="return", chapter=Senator},
	grantStub = {flag="draftMatched", answer="net", chapter=State},
	trialFolio = {flag="trialMatched", answer="copy", chapter=Six},
	lineTest = {flag="circuitMatched", answer="circuit", chapter=Equipment},
	housePost = {flag="enclosureMatched", answer="tools", chapter=Republic},
	replyLog = {flag="repliesMatched", answer="sequence", chapter=Arrangement},
	requisition = {flag="custodyMatched", answer="pair", chapter=Jurisdiction},
	returns = {flag="returnsMatched", answer="copies", chapter=Civil},
	markers = {flag="markerMatched", answer="delivery", chapter=Living},
	register = {flag="registerMatched", answer="folio", chapter=Continuity},
	dateDesk = {flag="datesMatched", answer="amendment", chapter=Dates},
	fileClock = {flag="circulationMatched", answer="circulation", chapter=Files},
	recorder = {flag="stampsMatched", answer="stamps", chapter=Corporal},
}

local function comparisonFor(role, spec)
	if role == "recorder" and spec ~= Corporal.audit then return end
	return comparisons[role]
end

local evidenceWindow = 15249
local function sendEvidence(box, p, o, role)
	box.setWindowType(evidenceWindow)
	box.setTargetNetworkId(id(o))
	box.setForceCloseDistance(7)
	box.setProperty("", "Size", (role == "galleryRecord" or Assessment.posts[role] or Upstairs.posts[role] or Leave.posts[role]) and "540,470" or "480,350")
	box.sendTo(p)
end

IsbEvidenceMenu = {}
function IsbEvidenceMenu:fillObjectMenuResponse(o, menu, p)
	local role = identify(o)
	if nearby(p, o, role) and player(p) and Outcome.canUse(p, role) then
		LuaObjectMenuResponse(menu):addRadialMenuItem(20, 3, role == "inquiryDesk" and "Review sector assignments" or "Examine sector return")
		return
	end
	local spec = evidence(o, p)
	if spec then LuaObjectMenuResponse(menu):addRadialMenuItem(20, 3, spec[9]) end
end

function S:dismissDossier() end
function S:inquiryReply(p, sui, event)
	if not p or not sui or event ~= 0 or not player(p) then return end
	local data = LuaSuiBoxPage(sui):getSuiPageData()
	if not data then return end
	local page = LuaSuiPageData(data)
	local o = getSceneObject(page:getTargetNetworkId())
	local role = identify(o)
	if nearby(p, o, role) then Outcome.reply(p, role, page:getStoredData("return")) end
end

function IsbEvidenceMenu:handleObjectMenuSelect(o, p, option)
	local key = identify(o)
	if option == 20 and nearby(p, o, key) and player(p) and Outcome.canUse(p, key) then
		Outcome.show(p, o, key)
		return 0
	end
	if option ~= 20 then return 0 end
	local spec, n, role = evidence(o, p)
	if not spec then return 0 end
	if role == "houseProgramme" and n == 6 and not Leave.call() then
		CreatureObject(p):sendSystemMessage("The Colonel has not arrived. Try the programme desk again.")
		return 0
	end
	if role == "nightReturns" and n >= 2 and n <= 6 and not Assessment.call(meetingKey) then
		CreatureObject(p):sendSystemMessage("No answer. Try Night Returns again.")
		return 0
	end
	if role == "recorder" and n >= 2 and n <= 5 and not Corporal.call(p, interviewKey) then
		CreatureObject(p):sendSystemMessage("Interview room unavailable. Reopen the recorder to call Meero again.")
		return 0
	end
	if Equipment.posts[role] and n == spec[7] and not Equipment.access(p, role, S.screenplayName) then return 0 end
	if role == "impounds" and n == spec[7] and not Living.recover(p, S.screenplayName) then return 0 end
	if role == "agreement" and n == spec[7] and not Personnel.openFile(p, S.screenplayName) then return 0 end
	if role == "annexRelay" and n == spec[7] and not Annex.startRelay(p, S.screenplayName) then return 0 end
	player(p):closeSuiWindowType(evidenceWindow)
	local box
	local comparison = comparisonFor(role, spec)
	if role == "folders" then
		box = SuiListBox.new(S.screenplayName, "openFolder")
		Files.list(p, box)
	elseif comparison and n == spec[7] and number(p, comparison.flag) ~= 1 then
		box = SuiListBox.new(S.screenplayName, "compileRegister")
		comparison.chapter.selectIndex(box)
	else
		box = SuiMessageBox.new(S.screenplayName, "record")
		if role == "galleryRecord" then
			Senator.record(box, n > spec[7])
		else
			box.setPrompt(spec[10])
		end
		if role == "recorder" or role == "nightReturns" then box.setStoredData("recordStep", tostring(n)) end
		box.setOkButtonText(spec.button or role == "recorder" and n == 1 and "Call Meero" or n == spec[7] and "Add to file" or "Close")
		box.setCancelButtonText("Leave")
	end
	box.setTitle(spec[8])
	sendEvidence(box, p, o, role)
	return 0
end

local function readingStation(p, sui, event)
	if not p or not sui or tonumber(event) ~= 0 then return end
	local raw = LuaSuiBoxPage(sui):getSuiPageData()
	if not raw then return end
	local page = LuaSuiPageData(raw)
	local o = getSceneObject(page:getTargetNetworkId())
	local _, n, role = evidence(o, p)
	if role == "folders" then return page, o, n end
end

function S:openFolder(p, sui, event, row)
	local page, o = readingStation(p, sui, event)
	if not page then return end
	local box = SuiMessageBox.new(self.screenplayName, "fileRead")
	if not Files.folder(p, page, row, box) then return end
	player(p):closeSuiWindowType(evidenceWindow)
	sendEvidence(box, p, o)
end

function S:fileRead(p, sui, event)
	local page, o, n = readingStation(p, sui, event)
	if not page then return end
	local valid, nextStep = Files.acknowledge(p, page, n)
	if nextStep then advanceFiles(p, player(p), nextStep) end
	if valid then IsbEvidenceMenu:handleObjectMenuSelect(o, p, 20) end
end

function S:compileRegister(p, sui, event, row)
	row = tonumber(row)
	if not p or not sui or tonumber(event) ~= 0 or not row or row < 0 or row > 3 or row ~= math.floor(row) then return end
	local raw = LuaSuiBoxPage(sui):getSuiPageData()
	if not raw then return end
	local page = LuaSuiPageData(raw)
	local o = getSceneObject(page:getTargetNetworkId())
	local spec, n, role = evidence(o, p)
	local comparison = comparisonFor(role, spec)
	if not comparison or n ~= spec[7] or number(p, comparison.flag) == 1 then return end
	local field = page:getStoredData(tostring(math.floor(row)))
	if field == comparison.answer then
		put(p, comparison.flag, 1)
		IsbEvidenceMenu:handleObjectMenuSelect(o, p, 20)
	elseif comparison.chapter.errors[field] then
		CreatureObject(p):sendSystemMessage(comparison.chapter.errors[field] .. " Reopen the terminal to try again.")
	end
end

function S:record(p, sui, event)
	if not p or not sui or event ~= 0 then return end
	local page = LuaSuiBoxPage(sui):getSuiPageData()
	if not page then return end
	local o = getSceneObject(LuaSuiPageData(page):getTargetNetworkId())
	local spec, n, role = evidence(o, p)
	if spec and role ~= "folders" and n == spec[7] then
		if role == "agreement" and not Personnel.unlocked() then
			CreatureObject(p):sendSystemMessage("Lot 17 has locked again. Reopen the register.")
			return
		end
		local comparison = comparisonFor(role, spec)
		if comparison and number(p, comparison.flag) ~= 1 then return end
		if role == "recorder" then
			if LuaSuiPageData(page):getStoredData("recordStep") ~= tostring(n) then return end
			if n == 1 and not Corporal.call(p, interviewKey) then
				CreatureObject(p):sendSystemMessage("Interview room unavailable. Reopen the recorder to call Meero again.")
				return
			end
			advanceCorporal(p, player(p), n + 1)
			CreatureObject(p):sendSystemMessage(n == 1 and "Recording started. Question Corporal Meero at the table." or "Comparison filed. Ask Meero about the envelopes.")
			return
		elseif Leave.posts[role] then
			if role == "houseProgramme" and not Leave.call() then
				CreatureObject(p):sendSystemMessage("The Colonel has not arrived. Try the programme desk again.")
				return
			end
			advanceLeave(p, player(p), n + 1)
			CreatureObject(p):sendSystemMessage(Leave.receipts[role])
			return
		elseif Upstairs.posts[role] then
			advanceUpstairs(p, player(p), n + 1)
		elseif Assessment.posts[role] then
			if role == "nightReturns" and LuaSuiPageData(page):getStoredData("recordStep") ~= tostring(n) then return end
			if n == 1 then
				if not Assessment.call(meetingKey) then
					CreatureObject(p):sendSystemMessage("No answer. Try Night Returns again.")
					return
				end
				advanceAssessment(p, player(p), 2)
				CreatureObject(p):sendSystemMessage("The last day clerk leaves. Meero sets down a tray by the north wall of Records.")
				return
			end
			advanceAssessment(p, player(p), n + 1)
		elseif Household.posts[role] then
			advanceHousehold(p, player(p), n + 1)
		elseif Senator.posts[role] then
			if role == "galleryRecord" then
				local sitting = LuaSuiPageData(page):getStoredData("sitting")
				if sitting ~= "live" and sitting ~= "archive" then return end
				put(p, "senateSitting", sitting)
			end
			advanceSenator(p, player(p), n + 1)
		elseif State.posts[role] then
			advanceState(p, player(p), n + 1)
		elseif Six.posts[role] then
			advanceSix(p, player(p), n + 1)
		elseif Equipment.posts[role] then
			if not Equipment.open(role) then
				CreatureObject(p):sendSystemMessage("The duty watch has changed. Reopen the terminal.")
				return
			end
			advanceEquipment(p, player(p), n + 1)
		elseif Republic.posts[role] then
			advanceRepublic(p, player(p), n + 1)
		elseif Arrangement.posts[role] then
			advanceArrangement(p, player(p), n + 1)
		elseif Jurisdiction.posts[role] then
			advanceJurisdiction(p, player(p), n + 1)
		elseif Civil.posts[role] then
			advanceCivil(p, player(p), n + 1)
		elseif Living.posts[role] then
			if role == "impounds" and not Living.open() then
				CreatureObject(p):sendSystemMessage("The dispatch reader has locked again. Present Blue 36 to reopen it.")
				return
			end
			advanceLiving(p, player(p), n + 1)
		elseif Files.posts[role] then
			advanceFiles(p, player(p), n + 1)
		elseif Dates.posts[role] then
			advanceDates(p, player(p), n + 1)
		elseif Annex.posts[role] then
			if role == "annexRelay" and not Annex.relayOpen() then
				CreatureObject(p):sendSystemMessage("The relay has reset. Restore the duty board again.")
				return
			end
			advanceAnnex(p, player(p), n + 1)
		elseif Continuity.posts[role] then
			advanceContinuity(p, player(p), n + 1)
		elseif Personnel.posts[role] then
			advancePersonnel(p, player(p), n + 1)
		else
			advance(p, player(p), n + 1)
		end
		CreatureObject(p):sendSystemMessage("Filed with the Bureau. " .. spec[8])
	end
end

local function dialogue(p, npc, action)
	local role = identify(npc)
	local ghost = player(p)
	if not ghost or not nearby(p, npc, role) or number(p, "summoned") == 0 then return "restricted" end
	local n = stage(p)
	if n == 9 and commissioned(p) then
		local actOne = personnelStage(p) == 9 and continuityStage(p) == 11 and annexStage(p) == 9
		local throughInterview = actOne and datesStage(p) == 8 and filesStage(p) == 5 and corporalStage(p) == 8
		local throughTalvik = throughInterview and livingStage(p) == 11
		local throughMarr = throughTalvik and civilStage(p) == 8
		local throughArrangement = throughMarr and jurisdictionStage(p) == 8 and arrangementStage(p) == 8
		local throughSix = throughArrangement and republicStage(p) == 9 and equipmentStage(p) == 11 and sixStage(p) == 10
		local step = leaveStage(p)
		if Outcome.started(p) then
			if not throughSix then return "restricted" end
			return Outcome.dialogue(p, role, action, Leave)
		end
		if Leave.suspended(p) or Leave.posts[role] or (role == "yularen" and action == "takeLeave") then
			if not throughSix or not leaveCleared(p) or not Leave.valid(p, step) then return "restricted" end
			local screen, nextStep, priority = Leave.dialogue(p, role, action, step)
			if priority then put(p, "leaveBrief", priority) end
			if nextStep then advanceLeave(p, ghost, nextStep) end
			return screen
		end
		if throughSix and (role == "kest" or (role == "yularen" and action == "takeUpstairs")
				or (upstairsStage(p) > 0 and (role == "yularen" or role == "registryAide" or role == "partagaz"))) then
			if not upstairsCleared(p) then return "restricted" end
			local step, challenge = upstairsStage(p), get(p, "kestChallenge")
			if step >= 6 and number(p, "exerciseMatched") ~= 1 then return "restricted" end
			if step >= 7 and challenge ~= "price" and challenge ~= "succession" then return "restricted" end
			local screen, nextStep, choice = Upstairs.dialogue(role, action, step, get(p, "assessmentSource"), challenge)
			if choice then put(p, "kestChallenge", choice) end
			if nextStep then advanceUpstairs(p, ghost, nextStep) end
			return screen
		end
		if throughSix and (role == "recordsMeero" or (role == "yularen" and assessmentStage(p) >= 7)) then
			if not assessmentCleared(p) then return "restricted" end
			if assessmentStage(p) >= 6 and number(p, "assessmentMatched") ~= 1 then return "restricted" end
			local screen, nextStep, source = Assessment.dialogue(p, role, action, assessmentStage(p))
			if source then put(p, "assessmentSource", source) end
			if nextStep then advanceAssessment(p, ghost, nextStep) end
			return screen
		end
		if throughSix and (Household.posts[role] or (role == "yularen"
				and (householdStage(p) > 0 or action == "takeHousehold"))) then
			if not householdCleared(p) then return "restricted" end
			local screen, nextStep, report = Household.dialogue(p, role, action, householdStage(p), issue, get(p, "householdReport"))
			if report then put(p, "householdReport", report) end
			if nextStep then advanceHousehold(p, ghost, nextStep) end
			return screen
		end
		if throughSix and (Senator.posts[role] or ((role == "yularen" or role == "registryAide")
				and (senatorStage(p) > 0 or action == "takeSenator"))) then
			if not senateCleared(p) then return "restricted" end
			local screen, nextStep, lead = Senator.dialogue(role, action, senatorStage(p),
				get(p, "stateFinding"), get(p, "senateSitting"), get(p, "householdLead"))
			if lead then put(p, "householdLead", lead) end
			if nextStep then advanceSenator(p, ghost, nextStep) end
			return screen
		end
		if throughSix and (State.posts[role] or (role == "yularen" and (stateStage(p) > 0 or action == "takeState"))) then
			local step = stateStage(p)
			if not senior(p) or (step >= 8 and get(p, "rank") ~= "captain") then return "restricted" end
			local screen, nextStep, finding = State.dialogue(role, action, step,
				get(p, "passengerReport"), get(p, "stateFinding"))
			if finding then
				put(p, "stateFinding", finding)
				put(p, "directorateFiled", 1)
				if get(p, "rank") ~= "captain" then
					put(p, "rank", "captain")
					CreatureObject(p):sendSystemMessage("ISB field commission advanced to Captain. Collect the Directorate receipt on the Command level.")
				end
			end
			if nextStep == 9 then put(p, "galleryPass", 1) end
			if nextStep then advanceState(p, ghost, nextStep) end
			return screen
		end
		if throughArrangement and republicStage(p) == 9 and equipmentStage(p) == 11 and
				(Six.posts[role] or (role == "yularen" and (sixStage(p) > 0 or action == "takeSix"))) then
			if not senior(p) then return "restricted" end
			local screen, nextStep = Six.dialogue(p, role, action, sixStage(p))
			if nextStep then advanceSix(p, ghost, nextStep) end
			return screen
		end
		if throughArrangement and republicStage(p) == 9 and
				(Equipment.posts[role] or (role == "yularen" and (equipmentStage(p) > 0 or action == "takeEquipment"))) then
			if not senior(p) then return "restricted" end
			local screen, nextStep = Equipment.dialogue(role, action, equipmentStage(p), get(p, "carbonWitness"))
			if nextStep then advanceEquipment(p, ghost, nextStep) end
			return screen
		end
		if throughArrangement and
				(Republic.posts[role] or (role == "yularen" and (republicStage(p) > 0 or action == "takeRepublic"))) then
			if not senior(p) then return "restricted" end
			local screen, nextStep, witness = Republic.dialogue(p, role, action, republicStage(p), get(p, "carbonWitness"))
			if witness then put(p, "carbonWitness", witness) end
			if nextStep then advanceRepublic(p, ghost, nextStep) end
			return screen
		end
		if throughMarr and jurisdictionStage(p) == 8 and
				((role == "yularen" and action == "takeArrangement") or
				(arrangementStage(p) > 0 and Arrangement.contact(role, get(p, "navalTerms")))) then
			if not senior(p) then return "restricted" end
			local screen, nextStep, judgment = Arrangement.dialogue(role, action, arrangementStage(p),
				get(p, "navalTerms"), get(p, "arrestAssessment"))
			if judgment then put(p, "arrestAssessment", judgment) end
			if nextStep then advanceArrangement(p, ghost, nextStep) end
			return screen
		end
		if throughMarr and
				(Jurisdiction.posts[role] or (role == "vaul" and (jurisdictionStage(p) > 0 or action == "takeJurisdiction"))) then
			if not senior(p) then return "restricted" end
			local screen, nextStep, terms = Jurisdiction.dialogue(role, action, jurisdictionStage(p), get(p, "navalTerms"))
			if terms then put(p, "navalTerms", terms) end
			if nextStep then advanceJurisdiction(p, ghost, nextStep) end
			return screen
		end
		if throughTalvik and
				((role == "vaul" and (civilStage(p) > 0 or action == "takeCivil")) or (role == "marr" and civilStage(p) > 0)) then
			if not senior(p) then return "restricted" end
			local screen, nextStep, choice = Civil.dialogue(role, action, civilStage(p), get(p, "marrPayment"))
			if choice then put(p, "marrPayment", choice) end
			if nextStep then advanceCivil(p, ghost, nextStep) end
			return screen
		end
		if throughInterview and
				(Living.posts[role] or (role == "vaul" and (livingStage(p) > 0 or action == "takeLiving"))
				or (role == "talvik" and livingStage(p) > 0)) then
			if not senior(p) then return "restricted" end
			local screen, nextStep, choice = Living.dialogue(role, action, livingStage(p), get(p, "talvikDisposition"))
			if choice then put(p, "talvikDisposition", choice) end
			if nextStep then advanceLiving(p, ghost, nextStep) end
			return screen
		end
		if actOne and datesStage(p) == 8 and filesStage(p) == 5 and (role == "vaul" or role == "custodyMeero") then
			if not senior(p) then return "restricted" end
			local screen, nextStep, recommendation = Corporal.dialogue(role, action, corporalStage(p),
				get(p, "meeroAuthority"), number(p, "meeroCredit") == 1, number(p, "meeroDatesCredit") == 1,
				get(p, "meeroRecommendation"))
			if recommendation then put(p, "meeroRecommendation", recommendation) end
			if nextStep then advanceCorporal(p, ghost, nextStep) end
			return screen
		end
		if actOne and datesStage(p) == 8 and (role == "vaul" or role == "talvik" or Files.posts[role]
				or (filesStage(p) > 0 and (role == "partagaz" or role == "meero"))) then
			if not senior(p) then return "restricted" end
			local screen, nextStep = Files.dialogue(p, role, action, filesStage(p))
			if nextStep then advanceFiles(p, ghost, nextStep) end
			return screen
		end
		if actOne and (role == "partagaz" or role == "meero" or role == "vaul") then
			local step = datesStage(p)
			if role == "vaul" and not senior(p) then return "restricted" end
			local screen, nextStep = Dates.dialogue(role, action, step,
				get(p, "meeroAuthority"), number(p, "meeroDatesCredit") == 1)
			if nextStep then
				if nextStep == 6 then
					put(p, "meeroDatesCredit", action == "creditDates" and 1 or 0)
				elseif nextStep == 7 then
					put(p, "rank", "senior_lieutenant")
					CreatureObject(p):sendSystemMessage("ISB field commission advanced to Senior Lieutenant. Report to Major Vaul on the Command level.")
				end
				advanceDates(p, ghost, nextStep)
				if nextStep == 8 then CreatureObject(p):sendSystemMessage("Everyone Has a File is available. Give Major Vaul your account.") end
			end
			return screen
		end
		if personnelStage(p) == 9 and continuityStage(p) == 11 and (role == "partagaz" or Annex.posts[role]) then
			local screen, nextStep, response = Annex.dialogue(role, action, annexStage(p),
				get(p, "judicialResponse"), S.screenplayName)
			if response then put(p, "judicialResponse", response) end
			if nextStep then advanceAnnex(p, ghost, nextStep) end
			if nextStep == 9 then
				CreatureObject(p):sendSystemMessage("An Unfortunate Coincidence is available. Ask Captain Partagaz about the referral cards.")
			end
			return screen
		end
		if personnelStage(p) == 9 and (role == "partagaz" or role == "meero" or Continuity.posts[role]) then
			local screen, step, authority = Continuity.dialogue(role, action, continuityStage(p),
				number(p, "meeroCredit") == 1, number(p, "daskNamed") == 1, get(p, "meeroAuthority"))
			if authority then put(p, "meeroAuthority", authority) end
			if step then advanceContinuity(p, ghost, step) end
			if step == 11 then
				CreatureObject(p):sendSystemMessage("The Unaccounted is available. Speak to Captain Partagaz about the Talus survey.")
			end
			return screen
		end
		local screen, nextStage = Personnel.dialogue(role, action, personnelStage(p), number(p, "meeroCredit") == 1)
		if nextStage then
			if nextStage == 9 then
				put(p, "daskNamed", action == "nameWitness" and 1 or 0)
				CreatureObject(p):sendSystemMessage("A Matter of Continuity is available. Speak to Captain Partagaz again about Coronet.")
			end
			advancePersonnel(p, ghost, nextStage)
		end
		return screen
	end
	if role == "partagaz" then
		if n == 0 then
			if action == "report" then put(p, "reported", 1) end
			if action == "commission" and number(p, "reported") == 1 then return commission(p, ghost) end
			if number(p, "reported") == 1 then return "report" end
			return "welcome"
		elseif n == 8 then
			if action == "credit" or action == "alone" then
				put(p, "meeroCredit", action == "credit" and 1 or 0)
				advance(p, ghost, 9)
				CreatureObject(p):sendSystemMessage("Persons No Longer Employed is available. Speak to Captain Partagaz again for the LiMerge registers.")
				return action
			end
			return "debrief"
		elseif n == 9 then return "closed" end
		return "working"
	elseif role == "meero" then
		if n == 1 then
			if action == "file" then
				advance(p, ghost, 2)
				return "file"
			end
			return "caf"
		end
		if n >= 9 then return number(p, "meeroCredit") == 1 and "thanks" or "noted" end
		if n >= 2 then return "desk" end
	elseif role == "inspector" and n >= 5 then
		if action == "clearance" and n == 5 then advance(p, ghost, 6) return "clearance" end
		return n == 5 and "customs" or "clearance"
	elseif role == "pilot" and n >= 6 then
		if action == "coupling" and n == 6 then advance(p, ghost, 7) return "coupling" end
		return n == 6 and "tug" or "coupling"
	end
	return "restricted"
end

IsbHourHandler = conv_handler:new {}
function IsbHourHandler:getInitialScreen(p, npc, template)
	return LuaConversationTemplate(template):getScreen(dialogue(p, npc))
end

local actions = { report=true, commission=true, file=true, clearance=true, coupling=true, credit=true, alone=true }
function IsbHourHandler:runScreenHandlers(template, p, npc, selected, screen)
	if not screen then return screen end
	local action = LuaConversationScreen(screen):getScreenID()
	if Outcome.actions[action] then
		if not player(p) or not Outcome.started(p) then return LuaConversationTemplate(template):getScreen("restricted") end
		return LuaConversationTemplate(template):getScreen(dialogue(p, npc, action))
	end
	if p and Leave.suspended(p) and not Leave.actions[action] then
		local role = identify(npc)
		if not (Leave.posts[role] or role == "receptionHost") or not nearby(p, npc, role) then
			return LuaConversationTemplate(template):getScreen("restricted")
		end
	end
	if not actions[action] then
		local linked = false
		for _, case in ipairs(cases) do
			if case.chapter.actions[action] then linked = true break end
		end
		if not linked then return screen end
	end
	local result = dialogue(p, npc, action)
	return LuaConversationTemplate(template):getScreen(result)
end
