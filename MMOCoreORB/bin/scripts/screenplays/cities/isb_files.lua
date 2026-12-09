-- Internal Affairs, assignment 07. The same five people can be read and interviewed in any order.
local F = {}
F.destinations = {
	fileRound = {"COMPNOR - Records, Operations and Sector Briefing", -125, 5472},
	fileClock = {"COMPNOR - Analysis, main level", -125, 5472},
}
F.route = {"vaulOffice", "fileRound", "fileClock", "vaulOffice"}
F.posts = {
	folders = {1493902015, 19.8, 8.06, -9, -90, "object/tangible/furniture/imperial/data_terminal_s1.iff", 1,
		"Internal Affairs - Reading Station", "Review the five dossiers"},
	ordis = {1493902005, 9.2, .06, 18.2, 0, "isb_ordis"},
	marr = {1493902004, -10.5, .06, 21, -90, "isb_marr"},
	fileClock = {1493902003, -25.6, .06, 19.25, 90, "object/tangible/furniture/all/frn_all_data_terminal_free_s2.iff", 3,
		"Analysis - Circulation Audit", "Compare the signed times",
		"A-082     /     Coruscant standard time\n\nDay 04   18:40   Vale reserves three berths. His instruction reads 'Before the visit on the ninth.'\nDay 05   08:10   Partagaz proposes day 09.\nDay 05   09:15   Date approved.\nDay 05   09:22   First circulation to Records and Operations.\n\nVale already knew the day when he booked. Neither copy of the approved list can account for that."},
}

local subjects = {
	{role="talvik", name="Renn Talvik", room="Records", intro="arrears", finish="talvikStatement",
		text="Lieutenant, ISB Records\n\nTwo attachments against salary. A third demand from a private gaming room was returned unopened. The messenger charged him for the trip.\n\nA-082   His counter issued the first copy of the approved list. Establish when the counter could print it."},
	{role="ordis", name="Jalen Ordis", room="Operations", intro="oldColleague", finish="ordisStatement",
		text="Supervisor, Operations\n\nServed with Edrin Vale at Civil Supply. Each signed the other's requests for leave. Vale still sends him a card on the anniversary of their evacuation.\n\nA-082   Operations supplied the visiting officers. Find out what appeared on the duty board before approval."},
	{role="marr", name="Helda Marr", room="Records", intro="nextOfKin", finish="marrStatement",
		text="Archivist, Dependent Benefits\n\nThirty-seven years at the same desk under three departmental titles. Her sister's household was displaced when the south mill closed. Marr declared the relationship herself.\n\nNo distribution copy. Ask what arrives at her desk when a family moves."},
	{role="meero", name="Dedra Meero", room="Sector Briefing", intro="signedSlips", finish="meeroStatement",
		text="Corporal, Junior Investigator\n\nTwelve restricted requisitions indexed under your field commission. Meero signed for the deliveries in her own name.\n\nCompare the date of the first receipt with Vale's reservation. Do not show her these folders."},
	{role="partagaz", name="Lio Partagaz", room="Sector Briefing", intro="mySignature", finish="captainStatement",
		text="Captain, Investigations\n\nRequested several inquiries into LiMerge personnel. His signature appears twice on A-082, once in the margin and once below the proposed appointment.\n\nAsk him which signature fixed the date."},
}
local byRole = {}
F.actions = { openReview=true, closeReview=true }
for _, subject in ipairs(subjects) do
	byRole[subject.role] = subject
	F.actions[subject.finish] = true
end

local function marked(p, key, role)
	return readScreenPlayData(p, "ISBService", key .. role) == "1"
end

local function note(p, key, role)
	writeScreenPlayData(p, "ISBService", key .. role, "1")
	local remaining = {}
	for _, s in ipairs(subjects) do
		if not marked(p, key, s.role) then table.insert(remaining, s.name) end
	end
	if #remaining == 0 then return true end
	local label = key == "fileRead_" and "Unread files" or "Still to interview"
	CreatureObject(p):sendSystemMessage(label .. " (" .. #remaining .. ")  " .. table.concat(remaining, ", "))
	return false
end

function F.list(p, box)
	box.setPrompt("Private circulation. Read all five dossiers here. Interview the subjects on the main level. Return here at any time to check your notes.")
	box.setOkButtonText("Open file")
	box.setCancelButtonText("Leave")
	for _, s in ipairs(subjects) do
		local status = marked(p, "fileHeard_", s.role) and "Interviewed" or marked(p, "fileRead_", s.role) and "Read" or "New"
		box.add(s.name .. " - " .. s.room .. "   [" .. status .. "]", s.role)
	end
end

function F.folder(p, page, row, box)
	row = tonumber(row)
	if not row or row < 0 or row >= #subjects or row ~= math.floor(row) then return end
	local s = subjects[row + 1]
	if page:getStoredData(tostring(math.floor(row))) ~= s.role then return end
	local text = s.text
	if s.role == "meero" then
		local notes = {authorized="Your countersignature is on file.", reprimanded="Your reprimand is attached.", encouraged="No written authority is on file."}
		text = text .. "\n\n" .. (notes[readScreenPlayData(p, "ISBService", "meeroAuthority")] or "Authority under review.")
	end
	box.setTitle(s.name .. " - " .. s.room)
	box.setPrompt(text)
	box.setStoredData("subject", s.role)
	box.setOkButtonText(marked(p, "fileRead_", s.role) and "Index" or "Mark read")
	box.setCancelButtonText("Leave")
	return true
end

function F.acknowledge(p, page, n)
	local role = page:getStoredData("subject")
	if not byRole[role] then return end
	if n == 1 and not marked(p, "fileRead_", role) and note(p, "fileRead_", role) then
		CreatureObject(p):sendSystemMessage("All five folders reviewed. Interview the five subjects on the main level in any order.")
		return true, 2
	end
	return true
end

function F.selectIndex(box)
	box.setPrompt("A-082  /  Vale reserved berths on day 04. The visit was scheduled for day 09. Which two entries test whether the approved list gave Vale the date?")
	box.add("Ordis's service record and Vale's leave requests", "service")
	box.add("Talvik's debt and the cost of three berths", "debt")
	box.add("Vale's booking instruction and the first circulation stamp", "circulation")
	box.add("The departure time and the day of the visit", "departure")
	box.setOkButtonText("Compare")
	box.setCancelButtonText("Leave")
end
F.errors = {
	service="They knew each other. When could Ordis have supplied a date?",
	debt="A creditor gives Talvik a reason to sell information. When did he have it to sell?",
	departure="You know they left in time. You need the moment Vale first named the day of the visit.",
}

local receipts = {authorized="slipsSigned", reprimanded="slipsReturned", encouraged="slipsPrivate"}
function F.dialogue(p, role, action, n)
	if role == "vaul" then
		if n == 0 then
			if action == "openReview" then return action, 1 end
			return "fiveFolders"
		elseif n == 1 then return "openReview"
		elseif n == 2 then return "reviewInProgress"
		elseif n == 3 then return "checkCirculation"
		elseif n == 4 then
			if action == "closeReview" then return action, 5 end
			return "reportAccess"
		elseif n == 5 then return "closeReview" end
	end
	local s = byRole[role]
	if not s or n < 1 or n > 5 then return "restricted" end
	if n == 1 then return "finishReading" end
	if marked(p, "fileHeard_", role) then return s.finish end
	if n ~= 2 then return "restricted" end
	if action == s.finish then
		if note(p, "fileHeard_", role) then
			CreatureObject(p):sendSystemMessage("All five statements recorded. Compare the A-082 entries at the Circulation Audit in Analysis.")
			return action, 3
		end
		return action
	end
	if role == "meero" then return receipts[readScreenPlayData(p, "ISBService", "meeroAuthority")] or s.intro end
	return s.intro
end
return F
