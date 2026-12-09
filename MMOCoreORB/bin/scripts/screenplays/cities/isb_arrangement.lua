-- Act III, assignment 12. The interview agreement determines who can
-- supply the account. The seizure exhibits and the traffic are the same.
local A = {}
A.destinations = {
	seizures = {"COMPNOR - Seizure Inventory, Custody Intake", -125, 5472},
	sources = {"COMPNOR - Naval Source List, west Control Center", -125, 5472},
	replies = {"COMPNOR - Reply Log, east Control Center", -125, 5472},
}
local function interview(p)
	local terms = readScreenPlayData(p, "ISBService", "navalTerms")
	return terms == "observer" and "vaulOffice" or "navalDesk"
end
A.route = {"seizures", interview, "sources", "replies", "hq", "liaisonOffice", "liaisonOffice"}
A.posts = {
	seizureIndex = {1493902018, -7.65, -7.94, -18.12, 0, "object/tangible/furniture/imperial/data_terminal_s1.iff", 1,
		"Custody - Seizure Inventory", "Open the seizure inventory",
		"71-C     /     EXHIBITS IN BUREAU CUSTODY\n\nVALE     Annex Three, Talus\n17     Foundry vacancies. Two beds per shift.\n42     Old service pay book. Corellia.\n\nMARR     Dependent Benefits, Coruscant\n08     Forwarding book. Requests for shoe sizes.\n\nAll three bear return marks. No names appear on the covers. The service pay book lists a second address for returns."},
	sourceList = {1493902014, -5, 8.06, -14, 90, "object/tangible/furniture/all/frn_all_data_terminal_free_s2.iff", 3,
		"Naval Intelligence - Source List", "Identify the correspondents",
		"RESTRICTED     /     W. YULAREN\n\n17   Orin Salk, former Separatist industrialist. Foundry places offered through Vale.\n\n08   Eda Pryn, relief secretary. Her shoe collections pay the rent on a clandestine assembly room. Returns to Marr.\n\n42   Tovan Leth, former Republic paymaster. Keeps track of displaced crews on Corellia.\n\nCheck the Reply Log on the east side of this room."},
	replyLog = {1493902014, 5, 8.06, -14, -90, "object/tangible/furniture/all/frn_all_data_terminal_free_s1.iff", 4,
		"Communications - Reply Log", "Compare the three returns",
		"CONTACT REPORT     /     LAST COMPLETE RETURN\n\nSalk stopped offering beds when Vale was taken. Pryn kept sending sizes until Marr went into custody. Both have missed two expected returns.\n\nLeth still sends a pay list. The last one was acknowledged on Corellia after both arrests. A second signature appears below his.\n\nTake the comparison to Captain Partagaz in Sector Briefing."},
}
function A.selectIndex(box)
	box.setPrompt("Replies after Vale / after Marr\n\n17   Foundry      missed / missed\n08   Shoes         received / missed\n42   Pay book    received / received\n\nWho fell silent first, then second?")
	box.add("Pryn, then Salk", "reverse")
	box.add("Salk, then Pryn", "sequence")
	box.add("Salk, then Leth", "pay")
	box.add("All three stopped when Vale was taken", "all")
	box.setOkButtonText("Check returns")
	box.setCancelButtonText("Leave")
end
A.errors = {
	reverse = "The shoe sizes kept coming after Vale was taken. Check the order of the arrests.",
	pay = "The pay book has a fresh entry after both arrests. Who answered only once?",
	all = "Two correspondents replied after Vale went into custody. Check which one replied again.",
}

local accounts = {
	observer = {role="vaul", intro="vaulInRoom", finish="witnessNote"},
	transcript = {role="courierNeris", intro="underTwoSeals", finish="certifiedCopy"},
}
function A.contact(role, terms)
	return role == "yularen" or role == "partagaz" or (accounts[terms] and role == accounts[terms].role)
end
local judgments = {standByCase="proceed", seekDelay="defer"}
A.actions = {takeArrangement=true, witnessNote=true, certifiedCopy=true, fileBothCosts=true,
	explainSilence=true, standByCase=true, seekDelay=true}
function A.dialogue(role, action, n, terms, judgment)
	local account = accounts[terms]
	if not account then return "restricted" end
	if role == "yularen" then
		if n == 0 and action == "takeArrangement" then return action, 1 end
		if n == 1 then return "takeArrangement" end
		if n == 2 then return terms == "observer" and "findWitness" or "findTranscript" end
		if n == 3 or n == 4 then return "checkTraffic" end
		if n == 5 then return "askCaptain" end
		if n == 6 then
			if action == "explainSilence" then return action, 7 end
			return "countLosses"
		end
		if n == 7 then
			if judgments[action] then return action, 8, judgments[action] end
			return "explainSilence"
		end
		if n == 8 then return judgment == "defer" and "seekDelay" or "standByCase" end
	elseif role == account.role then
		if n == 2 then
			if action == account.finish then return action, 3 end
			return account.intro
		end
		if n > 2 then return account.finish end
	elseif role == "partagaz" then
		if n == 5 then
			if action == "fileBothCosts" then return action, 6 end
			return "captainsAccount"
		end
		if n == 6 or n == 7 then return "fileBothCosts" end
		if n == 8 then return judgment == "defer" and "captainDelay" or "captainProceed" end
	end
	return "restricted"
end
return A
