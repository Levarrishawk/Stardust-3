-- The Other Six. Only the suggested order follows the return circuit.
local Six = {}
local Journal = require("managers.quest.journal")
Six.destinations = {
	kehl = {"Coronet Starport - Eli Kehl, entrance foyer", -129, -4723, 28, "corellia"},
	sey = {"Coronet Hotel - Anren Sey, cafe", -485, -4673, 28, "corellia"},
	nall = {"Tarnis - Rul Nall, east hall quarters", -1909, -3125, 12, "lok"},
	dena = {"Tarnis - Pava Dena, winding shop", -1909, -3125, 12, "lok"},
	isk = {"Dearic Civilian Guild Hall - Vika Isk", 599, -2940, 6, "talus"},
	voss = {"Dearic Civilian Guild Hall - Teral Voss", 599, -2940, 6, "talus"},
	trialFolio = {"Dearic Civilian Guild Hall - Placement Returns", 599, -2940, 6, "talus"},
}
Six.posts = {
	kehl = {1855672, 6, .639, 76, -90, "isb_kehl", planet="corellia"},
	sey = {1855549, 21, 1.283, 3, 0, "isb_sey", planet="corellia"},
	nall = {1494120014, 35, -12, 6, 0, "isb_nall", planet="lok"},
	dena = {1494120011, 52, -12, 82, 90, "isb_dena", planet="lok"},
	isk = {3175434, -5, 1.154, -4, 90, "isb_isk", planet="talus"},
	voss = {3175434, -4, 1.154, 0, 90, "isb_voss", planet="talus"},
	trialFolio = {3175434, 5, 1.154, 0, -90, "object/tangible/furniture/all/frn_all_data_terminal_free_s1.iff", 7,
		"Ossik Contracts - Placement Returns", "Compare Vale's trial folio",
		"RETURN TO SENDER     /     B-418\n\nCivil Supply     Test entry. No traveller. No address. No trade.\nAppointments     Report to K-28 for night duty. One retainer authorized.\n\nEnclosed in Vale's hand\n'Teral, I sent the first half to myself. The other came by the usual post. I should be grateful if you would keep both.'\n\nThe return bears a paid stamp. Ask Voss what Vale did the next morning.", planet="talus"},
}

local passengers = {
	{"kehl", "kehlGrid", "kehlHeard", "volunteered"},
	{"sey", "seyPension", "seyHeard", "unaware"},
	{"nall", "nallBunk", "nallHeard", "stayed"},
	{"dena", "denaSeal", "denaHeard", "refused"},
	{"isk", "iskCustody", "iskHeard", "bargained"},
}
local function statement(p, role)
	return readScreenPlayData(p, "ISBService", "passenger_" .. role)
end

local function nextPassenger(p)
	local zone, first = SceneObject(p):getZoneName()
	for _, s in ipairs(passengers) do
		local role = s[1]
		if statement(p, role) ~= s[4] then
			if Six.posts[role].planet == zone then return role end
			first = first or role
		end
	end
	return first or "voss"
end
Six.route = {nextPassenger, nextPassenger, nextPassenger, nextPassenger, nextPassenger,
	"voss", "trialFolio", "voss", "liaisonOffice"}

-- Task bits 0..4 identify people, independent of the order in which they spoke.
function Six.syncInterviews(p, quest)
	if Journal.done(p, quest) then return end
	if not Journal.active(p, quest) and not Journal.begin(p, quest, true) then return end
	for i, s in ipairs(passengers) do
		if not Journal.taskDone(p, quest, i - 1) then
			if statement(p, s[1]) == s[4] then
				Journal.task(p, quest, i - 1, "complete", false)
			elseif not Journal.taskActive(p, quest, i - 1) then
				Journal.task(p, quest, i - 1, "active", false)
			end
		end
	end
end

function Six.selectIndex(box)
	box.setPrompt("B-417    Three beds occupied. Passage closed. K-28 duty assigned.\nB-418    No traveller or trade. No passage booked. K-28 duty assigned.\n\nWhich finding survives comparison?")
	box.add("A seventh passenger boarded the Kestrel.", "seventh")
	box.add("Appointments recruited from a copy of the folios.", "copy")
	box.add("Vale hired all six for K-28 before departure.", "hired")
	box.add("B-418 paid for the longer cot.", "cot")
	box.setOkButtonText("Compare")
	box.setCancelButtonText("Leave")
end
Six.errors = {
	seventh = "The bridge registered six. Nobody travelled on the trial folio.",
	hired = "The appointment came back even when Vale supplied no trade or traveller.",
	cot = "The receipt for the cot closed B-417.",
}

Six.actions = {takeSix=true, inspectTrial=true, keepReturn=true, fileNames=true, fileFolios=true}
local byRole = {}
for _, s in ipairs(passengers) do
	byRole[s[1]] = s
	Six.actions[s[3]] = true
end

function Six.dialogue(p, role, action, n)
	if role == "yularen" then
		if n == 0 and action == "takeSix" then return action, 1 end
		if n >= 1 and n <= 5 then return "takeSix" end
		if n >= 6 and n <= 8 then return "askChief" end
		if n == 9 then
			if action == "fileNames" or action == "fileFolios" then
				writeScreenPlayData(p, "ISBService", "passengerReport", action == "fileNames" and "names" or "folios")
				return action, 10
			end
			return readScreenPlayData(p, "ISBService", "daskNamed") == "1" and "daskOnFile" or "daskInConfidence"
		end
		if n == 10 then
			return readScreenPlayData(p, "ISBService", "passengerReport") == "names" and "fileNames" or "fileFolios"
		end
	elseif role == "voss" then
		if n >= 1 and n <= 5 then return "vossWaiting" end
		if n == 6 then
			if action == "inspectTrial" then return action, 7 end
			return "vossHands"
		end
		if n == 7 then return "inspectTrial" end
		if n == 8 then
			if action == "keepReturn" then
				writeScreenPlayData(p, "ISBService", "passenger_voss", "organized")
				return action, 9
			end
			return "emptyPost"
		end
		if n >= 9 then return "keepReturn" end
	elseif byRole[role] and n >= 1 then
		local s = byRole[role]
		if statement(p, role) == s[4] then return s[3] end
		if n <= 5 then
			if action ~= s[3] then return s[2] end
			writeScreenPlayData(p, "ISBService", "passenger_" .. role, s[4])
			CreatureObject(p):sendSystemMessage(n == 5 and "Five statements filed. Question Teral Voss at the Civilian Guild Hall in Dearic."
				or "Statement filed. Interviews remaining before Voss: " .. (5 - n))
			return action, n + 1
		end
	end
	return "restricted"
end
return Six
