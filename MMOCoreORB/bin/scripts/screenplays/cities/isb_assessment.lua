-- Act IV, assignment 19. One shared actor in Records, a private file per officer.
local A = {}
A.destinations = {
	nightDesk = {"COMPNOR - Records, Night Returns", -125, 5472},
	nightMeeting = {"COMPNOR - Records, north wall", -125, 5472},
	distribution = {"COMPNOR - Command Gallery, Directorate Distribution", -125, 5472},
	carbonDesk = {"COMPNOR - Analysis, carbon reader", -125, 5472},
}
A.route = {"nightDesk", "nightMeeting", "nightDesk", "distribution", "carbonDesk", "nightMeeting", "liaisonOffice"}
A.letter = [[Captain,

I have been taken off the Veylor file. A reply to a question you asked has come in with the empties.

Please come alone to Records in the COMPNOR Arcology after the evening change of watch. Use Night Returns on the west wall. If you arrive early, wait there for relief. I shall be at the back, by the north wall.

Please do not reply. Someone else opens this account in the morning.

D. Meero
Corporal, Investigations]]
A.posts = {
	nightReturns = {1493902004, -16, .06, 15, 90, "object/tangible/furniture/all/frn_all_data_terminal_free_s1.iff", 1,
		"Records - Night Returns", "Check the relief book", "Night watch. The Corporal is waiting by the north wall."},
	recordsMeero = {1493902004, -14, .06, 21, 180, "isb_meero", onCall=true},
	directorateCopy = {1493902012, -8.2, 8.06, -23.46, 0, "object/tangible/furniture/imperial/data_terminal_s2.iff", 4,
		"Command Gallery - Directorate Distribution", "Request the circulated copy"},
	assessmentDesk = {1493902003, -19.5, .06, 21, 180, "object/tangible/furniture/all/frn_all_data_terminal_free_s1.iff", 5,
		"Analysis - Carbon Reader", "Reconcile the two copies",
		"608    /    Both impressions carry the same control number.\n\nVeylor paid for resettlement. An Imperial administrator redirected the seventh payment to the Field Section of Appointments. The Senator received a false receipt. The Directorate circulated only the face, with a new caption.\n\nThe closing instruction predates your report. Take that discrepancy to Meero in Records. Use Night Returns to recall her if necessary."},
}
local function field(p, key) return readScreenPlayData(p, "ISBService", key) end

-- The player can elide the wait. Never change the planetary clock for other officers.
function A.entry(p, role, n)
	if role == "nightReturns" then
		if n == 1 then
			local now, cycle = getPlanetClock("coruscant")
			local hour = now and cycle and cycle > 0 and (now * 24 / cycle + 6) % 24
			local night = hour and (hour >= 18 or hour < 6)
			return {[7]=1, [8]="Records - Night Returns", [9]="Check the relief book",
				[10]=night and "Evening relief signed in. One tray of empties remains uncollected. Tap the service bell twice."
					or "Day staff are still at the counter. Wait here until the evening relief takes over, then tap the service bell twice. The wait will pass immediately.",
				button=night and "Signal Meero" or "Wait for relief"}
		elseif n >= 3 then
			return {[7]=3, [8]="Night Returns - Retained carbon", [9]="Turn the envelope inside out",
				[10]="R-6    /    To the household of Senator Veylor\n\nAll seven families arrived safely. The little one asks if the mill still has six chimneys.\n\nOn the reverse, in violet transfer ink:\n608   B-418   Placement account, E. Vale   +160   16:02\nStanding debit   -160   16:03   Appointments, Field Section\nAuthority   Imperial Administrator of Placements\nExpense   Collection detail. Two fitters refused transfer. Both brought in under guard.\n\nCompare the circulated copy upstairs in the Command Gallery."}
		end
	elseif role == "directorateCopy" then
		local report = field(p, "householdReport") == "protest" and "Objection received, two signatures" or "Financial abstract received"
		return {[7]=4, [8]=A.posts[role][8], [9]=A.posts[role][9],
			[10]="DIRECTORATE    /    Distribution 608   /   Face only\n\nCaption    Seven appointments authorized by Senator Veylor.\n\n08:10    Command lift, internal dispatch. Separate exhibits. Close on Veylor. Omit reference to Appointments.\n08:34    " .. report .. ".\n\nThe caption is in the margin where the staple used to be. Take both impressions to the carbon reader in Analysis downstairs."}
	end
	return A.posts[role]
end

function A.selectIndex(box)
	box.setPrompt("B-418 had no passenger. The household has a receipt for seven families. Vale's account shows +160 at 16:02 and -160 at 16:03. The circulated copy has no reverse.\n\nWhich finding will stand up to examination?")
	box.add("Veylor selected seven people for Appointments.", "caption")
	box.add("The administrator diverted the seventh payment to the Field Section.", "sweep")
	box.add("Vale retained the money in his placement account.", "deposit")
	box.add("Seven families collected resettlement grants.", "receipt")
	box.setOkButtonText("Compare")
	box.setCancelButtonText("Leave")
end
A.errors = {
	caption="The caption came later. There were no names on the signed draft.",
	deposit="The account held the money for one minute. Follow the debit.",
	receipt="Vale invented B-418. Who could have signed for that family?",
}

local function present(key)
	local id = readData(key)
	if id == 0 then return end
	local o = getSceneObject(id)
	if o and SceneObject(o):getParentID() == A.posts.recordsMeero[1] and SceneObject(o):isAiAgent()
			and AiAgent(o):getCreatureTemplateName() == "isb_meero" then return o end
end
function A.call(key)
	if present(key) then return true end
	local spec = A.posts.recordsMeero
	local o = spawnMobile("coruscant", spec[6], 0, spec[2], spec[3], spec[4], spec[5], spec[1])
	if not o then return false end
	if SceneObject(o):getParentID() ~= spec[1] or SceneObject(o):getZoneName() ~= "coruscant" then
		SceneObject(o):destroyObjectFromWorld()
		return false
	end
	if present(key) then
		SceneObject(o):destroyObjectFromWorld()
		return true
	end
	AiAgent(o):addObjectFlag(AI_STATIONARY)
	writeData(key, SceneObject(o):getObjectID())
	return true
end
function A.release(key)
	local actor = present(key)
	if not actor then return end
	local hq = getSceneObject(1493902000)
	local visitors = hq and SceneObject(hq):getPlayersInRange(64)
	if not visitors then return end
	for _, visitor in ipairs(visitors) do
		if SceneObject(visitor):getParentID() == A.posts.recordsMeero[1] then
			local n = tonumber(field(visitor, "assessmentStage")) or 0
			if n >= 2 and n <= 6 then return end
		end
	end
	if readData(key) ~= SceneObject(actor):getObjectID() then return end
	writeData(key, 0)
	SceneObject(actor):destroyObjectFromWorld()
end

A.actions = {openReturns=true, takeAssessment=true, nameAnalyst=true, sealAnalyst=true}
function A.dialogue(p, role, action, n)
	if role == "recordsMeero" then
		if n == 2 then
			if action == "openReturns" then return action, 3 end
			local ruling = field(p, "meeroRecommendation")
			if ruling == "discipline" then return "nightDiscipline" end
			return ruling == "cleared" and "nightCleared" or "nightReprimand"
		elseif n >= 3 and n <= 5 then return "openReturns"
		elseif n == 6 then
			if action == "takeAssessment" then return action, 7 end
			return field(p, "householdLead") == "warrants" and "ashBinding" or "ashCarbon"
		elseif n >= 7 then return "takeAssessment" end
	elseif role == "yularen" then
		if n == 7 then
			if action == "nameAnalyst" then return action, 8, "named" end
			if action == "sealAnalyst" then return action, 8, "sealed" end
			if field(p, "meeroCredit") == "1" or field(p, "meeroDatesCredit") == "1" then return "knownHand" end
			return "unknownHand"
		elseif n == 8 then return field(p, "assessmentSource") == "named" and "nameAnalyst" or "sealAnalyst" end
	end
	return "restricted"
end
return A
