-- Act IV, assignment 21. The warrant belongs to one character. The building,
-- its regular staff and the Opera House performance remain public.
local L = {}
local building, hall = 1493902000, 1493525002
local guestKey = "IsbMissingHour:boxYularen"
L.destinations = {
	leaveRegistry = {"COMPNOR - Checkpoint, cylinder return", -125, 5472},
	leaveRoster = {"COMPNOR - Outside Sector Briefing", -125, 5472},
	leaveEscort = {"COMPNOR - Checkpoint, Naval provost", -125, 5472},
	leaveFoyer = {"Galaxies Opera House - Soren Avel", 2033, -4484, 594},
	leaveTicket = {"Galaxies Opera House - Programme desk", 2033, -4484, 594},
	leaveBox = {"Galaxies Opera House - Chancellor's box", 2033, -4484, 594},
}
L.route = {"leaveRegistry","leaveRoster","leaveEscort","leaveFoyer","leaveTicket","leaveBox"}
L.posts = {
	cylinderReturn = {1493902001, -7.57, .06, 25.6, 90, "object/tangible/furniture/all/frn_all_data_terminal_free_s1.iff", 1,
		"Checkpoint - Cylinder Return", "Check field credentials"},
	reliefBoard = {1493902002, 9, .06, 8.43, 0, "object/tangible/furniture/all/frn_all_data_terminal_free_s1.iff", 2,
		"Sector Briefing - Duty Returns", "Read the relief sheet"},
	leaveProvost = {1493902001, 5, .06, 25, -90, "isb_provost"},
	houseProgramme = {1493525001, -9, 0, -28, 90, "object/tangible/furniture/all/frn_all_data_terminal_free_s1.iff", 5,
		"Galaxies Opera House - Programme Desk", "Collect the reserved programme",
		"SQUID LAKE    /    House copy\n\nFolded inside the programme is the other half of your custody receipt. The two edges fit.\n\nReceiving officer    W. Yularen, for Naval Intelligence\nPlace of attendance    Chancellor's box, left entrance as you face it from the lake\n\nFollow the upper gallery around the water to the far side. The Colonel is waiting by the left end of the parapet."},
	boxYularen = {1493525002, -3.75, 3, 31, 120, "isb_yularen", onCall=true},
}
local function field(p, key) return readScreenPlayData(p, "ISBService", key) end
function L.suspended(p) return field(p, "clearance") == "suspended" end

L.receipts = {
	cylinderReturn="Detention warrant served. Field clearance suspended. Collect your relief sheet on the main concourse.",
	reliefBoard="Receipt retained. Ensign Vell is waiting at the checkpoint.",
	houseProgramme="Programme collected. Find Colonel Yularen across the lake at the Chancellor's box.",
}
function L.valid(p, n)
	if n == 0 or n == 1 then return not L.suspended(p) end
	if n < 2 or n > 7 or not L.suspended(p) then return false end
	if n < 4 then return field(p, "detention") == "served" end
	return field(p, "detention") == "naval" and (n < 6 or field(p, "receiptMatched") == "1")
end
function L.entry(p, role, n)
	local spec = L.posts[role]
	local page = {[7]=spec[7], [8]=spec[8], [9]=spec[9], [10]=spec[10]}
	if role == "cylinderReturn" then
		local charge = field(p, "kestChallenge") == "price" and "Unauthorized examination of Field Section personnel."
			or "Unauthorized inquiry into powers of succession."
		page[10] = "REGISTRY    /    Field Captain    /    Administrative leave\n\n" .. charge ..
			"\n\nOn service of this notice the holder's field commission is suspended. Detention ordered pending examination. Retain the cylinder as a receipt. No action against military grade or pay.\n\nDuty returns may be collected outside Sector Briefing. Report to the Naval provost before leaving."
		if n == 1 then page.button = "Accept service" end
	elseif role == "reliefBoard" then
		local file = field(p, "assessmentSource") == "named" and "Assessment withdrawn from the author's desk by Personnel. Receipt signed D. Meero."
			or "Assessment requested by Personnel. Source sealed. Request returned to sender."
		page[10] = "SECTOR BRIEFING    /    Change of duty\n\nCaptain L. Partagaz   Relieved of command. Personal effects collected.\nCorporal D. Meero   Posting withheld. Desk cleared. No forwarding address.\n\n" .. file ..
			"\n\nSomeone has crossed out the last line of the inventory. Under it you can still read 'Two cups, one chipped.'\n\nReport to Ensign Vell at the east side of the entrance checkpoint."
		if n == 2 then page.button = "Keep the receipt" end
	elseif role == "houseProgramme" and n == 5 then
		page.button = "Collect programme"
	end
	return page
end

function L.selectIndex(box)
	box.setPrompt("Three slips inside the programme bear your cylinder number.\n\nISB Registry    Field commission suspended.\nISB Custody    Warrant served. Transfer acknowledged.\nNaval Intelligence    Prisoner received. Attendance at the performance ordered.\n\nThe attendant needs to know whose guest you are. Which entry puts you here?")
	box.add("The field commission in my cylinder.", "cylinder")
	box.add("The warrant gives me leave to travel alone.", "warrant")
	box.add("Naval Intelligence has accepted custody and ordered my attendance.", "navy")
	box.add("Veylor's household invitation is still in force.", "invitation")
	box.setOkButtonText("Match receipt")
	box.setCancelButtonText("Leave")
end
L.errors = {
	cylinder="The cylinder identifies the holder. Registry suspended its authority.",
	warrant="The warrant names the person to be held. Look for the receiving signature.",
	invitation="That reception ended. Check which office ordered you to attend tonight.",
}

-- Send individual door updates only at the two public cells. Never lock an
-- occupant behind a door. Server-side case access is checked independently.
function L.doors(p, allow)
	local cell = SceneObject(p):getParentID()
	if cell ~= building + 1 and cell ~= building + 2 then return end
	for i = 3, 11 do
		local door = getSceneObject(building + i)
		if door and SceneObject(door):isCellObject() and SceneObject(door):getParentID() == building then
			updateCellPermission(door, allow, p)
		end
	end
end

local function guest()
	local id = readData(guestKey)
	if id == 0 then return end
	local o = getSceneObject(id)
	if o and SceneObject(o):isAiAgent() and SceneObject(o):getParentID() == hall
			and AiAgent(o):getCreatureTemplateName() == "isb_yularen" then return o end
end
function L.call()
	if guest() then return true end
	local cell = getSceneObject(hall)
	if not cell or SceneObject(cell):getParentID() ~= 1493525000 then return false end
	local t = L.posts.boxYularen
	local o = spawnMobile("coruscant", t[6], 0, t[2], t[3], t[4], t[5], hall)
	if not o then return false end
	if SceneObject(o):getParentID() ~= hall or SceneObject(o):getZoneName() ~= "coruscant" then
		SceneObject(o):destroyObjectFromWorld()
		return false
	end
	if guest() then
		SceneObject(o):destroyObjectFromWorld()
		return true
	end
	AiAgent(o):addObjectFlag(AI_STATIONARY)
	writeData(guestKey, SceneObject(o):getObjectID())
	return true
end
function L.release()
	local o = guest()
	if not o then return end
	local house = getSceneObject(1493525000)
	local visitors = house and SceneObject(house):getPlayersInRange(64)
	if not visitors then return end
	for _, p in ipairs(visitors) do
		local cell = SceneObject(p):getParentID()
		if (cell == hall or cell == hall - 1) and field(p, "leaveStage") == "6" then return end
	end
	if readData(guestKey) ~= SceneObject(o):getObjectID() then return end
	writeData(guestKey, 0)
	SceneObject(o):destroyObjectFromWorld()
end

function L.refresh(p)
	if not p or not SceneObject(p):isPlayerCreature() or SceneObject(p):getZoneName() ~= "coruscant" then return end
	if not L.suspended(p) then return end
	local cell = SceneObject(p):getParentID()
	if cell == building + 1 or cell == building + 2 then
		L.doors(p, false)
	elseif cell >= building + 3 and cell <= building + 24 then
		local lobby = getSceneObject(building + 1)
		if lobby and SceneObject(lobby):getParentID() == building then
			CreatureObject(p):sendSystemMessage("Your field clearance is suspended. Report to the checkpoint.")
			SceneObject(p):teleport(0, .06, 20, building + 1)
		end
	elseif (cell == hall or cell == hall - 1) and field(p, "leaveStage") == "6" and not L.call() then
		CreatureObject(p):sendSystemMessage("The Colonel has not arrived. Reopen the programme desk in the foyer to call him.")
	end
end

L.actions = {takeLeave=true, signCustody=true, askProgramme=true, secureRoll=true, securePeople=true}
function L.dialogue(p, role, action, n)
	if role == "yularen" and n == 0 and action == "takeLeave" then return action, 1 end
	if role == "leaveProvost" then
		if n == 2 then return "collectRelief" end
		if n == 3 then
			if action == "signCustody" then return action, 4 end
			return field(p, "navalTerms") == "observer" and "witnessWarrant" or "sealedWarrant"
		end
		if n >= 4 then return "signCustody" end
	elseif role == "receptionHost" then
		if n == 4 then
			if action == "askProgramme" then return action, 5 end
			return field(p, "householdLead") == "warrants" and "guestWithoutRank" or "fenPlace"
		end
		if n == 5 or n == 6 then return "askProgramme" end
	elseif role == "boxYularen" then
		if n == 6 then
			if action == "secureRoll" then return action, 7, "register" end
			if action == "securePeople" then return action, 7, "witnesses" end
			return field(p, "kestChallenge") == "price" and "boxFitters" or "boxConvenor"
		end
		if n == 7 then return field(p, "leaveBrief") == "register" and "secureRoll" or "securePeople" end
	end
	return "restricted"
end
return L
