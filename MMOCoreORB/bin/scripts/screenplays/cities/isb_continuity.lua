-- A Matter of Continuity. Only the shared case handler changes the character's file.
local C = {}
C.destinations = {
	coronet = {"Coronet Capitol - Clearing Office", -210, -4530, 28, "corellia"},
	dearic = {"Dearic Civilian Guild Hall - Ossik Contracts", 599, -2940, 6, "talus"},
	theed = {"Theed Palace - Civil Archives", -5496, 4478, 14, "naboo"},
	bureauRecords = {"COMPNOR Arcology - ISB Records", -125, 5472, 40, "coruscant"},
}
C.route = {"coronet", "coronet", "dearic", "dearic", "theed", "theed", "bureauRecords", "hq", "bureauRecords", "hq"}

-- Cell, X, height, Y, facing, template. Offworld coordinates are cell-local.
C.posts = {
	pell = {1855463, -6, .30, 2, 25, "isb_pell", planet="corellia"},
	settlement = {1855463, -9, .30, 0, 90, "object/tangible/furniture/all/frn_all_data_terminal_free_s1.iff", 2,
		"Coronet Clearing - Settlement 71-C", "Copy settlement advice",
		"REPUBLIC DEPARTMENT OF CIVIL SUPPLY\nStanding warrant 71-C     /     Imperial Treasury reimbursement posted\n\nKESTREL   Six fares charged to Ossik Contracts, Dearic.\n\nFirst fare   Teral Voss   /   payroll LV-06\nHousehold folio   B-417\nTwo further berths reserved under separate cover.\n\nThe clerk has initialled the amount. The countersignature is blank.", planet="corellia"},
	ossik = {3175434, 4, 1.154, -4, -30, "isb_ossik", planet="talus"},
	books = {3175434, 6, 1.154, -6, -90, "object/tangible/furniture/all/frn_all_data_terminal_free_s2.iff", 4,
		"Ossik Contracts - Dearic Day Book", "Copy the duplicate sheet",
		"SHIFT PAYROLL     /     Current cycle\n\nMill fitter 83   /   payroll OC-83\nHousehold folio   B-417\nShifts worked   0     Wages drawn   0\n\nPaid in kind   One adult berth, two smaller. Lodging. Three ration issues. One cot returned as too short.\n\nThe same handwriting fills both the day and night sheets. No foreman has signed either.", planet="talus"},
	var = {1688859, 13, 12.004, 9, -25, "isb_var", planet="naboo"},
	charter = {1688859, 12, 12.004, 6, 55, "object/tangible/furniture/imperial/data_terminal_s1.iff", 6,
		"Theed Palace - Civil Supply Circular", "Copy the continuity circular",
		"OFFICE OF CIVIL SUPPLY     /     Wartime circular 71-C\n\nWhen essential services are threatened, remove the specialist first. Carry the household on a separate sailing. Enter the household folio on each account, including changes of employer.\n\nAttached return, received this cycle\nB-417   /   one power engineer, two dependents. Family reunited. Issue a longer cot.\n\nThe line for termination of authority remains empty.", planet="naboo"},
	talvik = {1493902004, -15, .06, 17, 120, "isb_talvik"},
	register = {1493902004, -15.6, .06, 19, 90, "object/tangible/furniture/imperial/data_terminal_s2.iff", 9,
		"ISB Records - Register of Continuity", "Reconstruct the register",
		"CURRENT RESETTLEMENT ROLL     /     Warrant 71-C\n\n312 essential specialists\n487 dependents\n799 persons in transit or in quarters\n\nB-417   Teral Voss and two dependents. Forwarding address withheld.\n\nThe most recent request for lodging came from the industrial resettlement facility on Talus. Imperial surveyors listed that site as abandoned five years ago.\n\nThe facility is still submitting returns."},
}

local interviews = {
	pell = {1, "clearanceDesk", "inspectSettlement"},
	ossik = {3, "emptyShift", "inspectBooks"},
	var = {5, "palaceArchive", "inspectCharter"},
}
local rulings = { rebukeMeero="reprimanded", signRequests="authorized", betweenUs="encouraged" }
local responses = { reprimanded="stoodDown", authorized="onFile", encouraged="offRecord" }
C.actions = { takeContinuity=true, hearComplaint=true, continuityReport=true }
for action in pairs(rulings) do C.actions[action] = true end
for _, row in pairs(interviews) do C.actions[row[3]] = true end

function C.dialogue(role, action, n, credited, named, authority)
	if role == "partagaz" then
		if n == 0 then
			if action == "takeContinuity" then return action, 1 end
			return "coronetPending"
		elseif n == 10 then
			if action == "continuityReport" then return action, 11 end
			return "scope"
		elseif n == 11 then return "talusPending" end
		return "tracePayments"
	elseif role == "talvik" and n >= 7 then
		if n == 7 then
			if action == "hearComplaint" then return action, 8 end
			return named and "listedSource" or "sealedSource"
		end
		if n == 8 then return "hearComplaint" end
		return authority == "authorized" and "receipt" or "noReceipt"
	elseif role == "meero" then
		if n == 8 then
			if rulings[action] then return action, 9, rulings[action] end
			return credited and "nameGiven" or "nameTaken"
		elseif n >= 9 then return responses[authority] or "crossIndex" end
		return "crossIndex"
	end
	local row = interviews[role]
	if row and n >= row[1] then
		if n > row[1] then return row[3] end
		if action == row[3] then return action, n + 1 end
		return row[2]
	end
	return "restricted"
end

function C.selectIndex(box)
	box.setPrompt("Coronet   Voss / LV-06 / B-417\nDearic   Mill fitter / OC-83 / B-417\nTheed   Power engineer / B-417\n\nWhich field will keep one family together without merging every passenger carried under 71-C?")
	box.add("The standing warrant", "warrant")
	box.add("The employer's payroll number", "payroll")
	box.add("The household folio", "folio")
	box.add("The specialist's occupation", "trade")
	box.setOkButtonText("Compare")
	box.setCancelButtonText("Leave")
end

C.errors = {
	warrant = "One account for every crossing. The warrant groups hundreds of unrelated passengers together.",
	payroll = "LV-06 and OC-83 were issued by different employers. Neither appears in the Theed return.",
	trade = "A fitter in Dearic was an engineer in Theed. There is no occupation recorded for either child.",
}
return C
