-- Internal Affairs 08. Only the interview post is shared. Each officer has a separate record.
local C = {}
C.destinations = { custody = {"COMPNOR - Custody, east interrogation room", -125, 5472} }
C.route = {"custody", "custody", "custody", "custody", "custody", "vaulOffice", "vaulOffice"}
C.posts = {
	recorder = {1493902024, 19.85, -7.94, -10.4, -90, "object/tangible/furniture/imperial/data_terminal_s2.iff", 1,
		"Custody - Interview Recorder", "Open interview record",
		"INTERNAL AFFAIRS     /     INTERVIEW TWO\n\nSubject   Corporal Dedra Meero\nOfficer of record   Senior Lieutenant, field commission\n\nAllegation   Twelve restricted files opened under another officer's service number.\n\nThe original index is attached. Keep the recorder running during corrections."},
	custodyMeero = {1493902024, 16.5, -7.94, -6.04, 180, "isb_meero", onCall=true},
}
-- Return the audit as a separate document on the same machine after the receipts are produced.
C.audit = { [7]=4, [8]="Custody - Receipt Comparison", [9]="Compare the fourteen receipts",
	[10]="RECEIPTS 13 AND 14     /     Index corrected\n\nFerry berth refund     H-17 / R-6     day 02\nHousing appeal          H-17 / R-6     day 11\n\nThe same pair occurs on the twelve indexed files. All fourteen pairs precede the corresponding inquiry notices. The originating office is absent from this copy.\n\nAsk Meero why she kept the return envelopes." }

-- The headquarters proximity query includes interior players. Never move the main briefing NPC.
local function occupants()
	local hq = getSceneObject(1493902000)
	if not hq then return end
	return SceneObject(hq):getPlayersInRange(64)
end

local function seatedActor(id)
	if id == 0 then return end
	local o = getSceneObject(id)
	if o and SceneObject(o):getParentID() == C.posts.custodyMeero[1] and SceneObject(o):isAiAgent()
			and AiAgent(o):getCreatureTemplateName() == "isb_meero" then return o end
end

function C.call(p, key)
	local spec = C.posts.custodyMeero
	if seatedActor(readData(key)) then return true end
	local chair = getSceneObject(1493902153)
	if not chair or SceneObject(chair):getParentID() ~= spec[1] then return false end
	for _, visitor in ipairs(occupants() or {}) do
		if SceneObject(visitor):getParentID() == spec[1] and SceneObject(chair):getDistanceTo3d(visitor) < .55 then
			CreatureObject(p):sendSystemMessage("Please leave the chair opposite the door free for the Corporal.")
			return false
		end
	end
	local o = spawnMobile("coruscant", spec[6], 0, spec[2], spec[3], spec[4], spec[5], spec[1])
	if not o then return false end
	if SceneObject(o):getParentID() ~= spec[1] or SceneObject(o):getZoneName() ~= "coruscant" then
		SceneObject(o):destroyObjectFromWorld()
		return false
	end
	-- Another officer may have called her while this spawn was in progress.
	if seatedActor(readData(key)) then
		SceneObject(o):destroyObjectFromWorld()
		return true
	end
	AiAgent(o):addObjectFlag(AI_STATIONARY)
	CreatureObject(o):setState(SITTINGONCHAIR or 0x80000)
	writeData(key, SceneObject(o):getObjectID())
	return true
end

function C.release(key)
	local actor = readData(key)
	if actor == 0 then return end
	local o = seatedActor(actor)
	if not o then
		if readData(key) == actor then writeData(key, 0) end
		return
	end
	local visitors = occupants()
	if not visitors then return end
	for _, visitor in ipairs(visitors) do
		if SceneObject(visitor):getParentID() == C.posts.custodyMeero[1] then
			local n = tonumber(readScreenPlayData(visitor, "ISBService", "corporalStage")) or 0
			if n >= 2 and n <= 5 then return end
		end
	end
	if readData(key) ~= actor then return end
	writeData(key, 0)
	SceneObject(o):destroyObjectFromWorld()
end

function C.selectIndex(box)
	box.setPrompt("Compare the two misindexed entries with the twelve receipts. Which fields recur across all three groups?\n\n12 inquiries    H-17 / R-6    various offices\nFerry refund   H-17 / R-6    Transport\nRent appeal    H-17 / R-6    Housing")
	box.add("The department that filed each request", "department")
	box.add("The two classification stamps in the same order", "stamps")
	box.add("The name of the person who signed for delivery", "receipt")
	box.add("The household number", "household")
	box.setOkButtonText("Compare")
	box.setCancelButtonText("Leave")
end
C.errors = {
	department="The ferry office has no authority over rent appeals. Look at both stamps.",
	receipt="Meero signed for the bundle long after the entries were made. Look at the original markings.",
	household="Fourteen different households. What did the clerks put beside each number?",
}

local authority = {authorized="datedSignature", encouraged="privateInstruction", reprimanded="returnedBundle"}
local verdict = {clearCorporal="cleared", warnCorporal="reprimanded", referCorporal="discipline"}
local result = {cleared="clearCorporal", reprimanded="warnCorporal", discipline="referCorporal"}
C.actions = {takeInterview=true, showInstructions=true, examineReceipts=true, sealInterview=true, separateFindings=true}
for action in pairs(verdict) do C.actions[action] = true end

function C.dialogue(role, action, n, orders, tug, dates, finding)
	if role == "vaul" then
		if n == 0 then
			if action == "takeInterview" then return action, 1 end
			return "closeReview"
		elseif n <= 5 then return "interviewPending"
		elseif n == 6 then
			if action == "separateFindings" then return action, 7 end
			return "custodyReport"
		elseif n == 7 then
			if verdict[action] then return action, 8, verdict[action] end
			return "separateFindings"
		elseif n == 8 then return result[finding] or "interviewFiled" end
	elseif role == "custodyMeero" then
		if n == 2 then
			if action == "showInstructions" then return authority[orders] or "ownNotes", 3 end
			return "recorderOn"
		elseif n == 3 then
			if action == "examineReceipts" then return action, 4 end
			return authority[orders] or "ownNotes"
		elseif n == 4 then return "examineReceipts"
		elseif n == 5 then
			if action == "sealInterview" then return action, 6 end
			if dates then return tug and "twoCredits" or "lastCredit" end
			return tug and "firstCredit" or "noCredits"
		elseif n >= 6 then return "sealInterview" end
	end
	return "restricted"
end
return C
