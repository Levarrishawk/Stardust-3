-- Act IV, assignment 17. The visitors' roll grants no delegation privileges.
local Senator = {}
Senator.destinations = {
	visitorsRoll = {"Imperial Senate - South entrance, public gallery", 1701, 4231, .5},
	debateDesk = {"Imperial Senate - Public gallery, floor record", 1701, 4231, .5},
	veylorDesk = {"Imperial Senate - South concourse, Eda Renn", 1701, 4231, .5},
	minuteClerk = {"Senate Committee - West office, Tor Bel", 1751, 4758, 0},
	hearingDesk = {"Senate Committee - West office, Proceedings", 1751, 4758, 0},
	actDesk = {"Senate Committee - West office, Acts", 1751, 4758, 0},
}
Senator.route = {"visitorsRoll", "debateDesk", "veylorDesk", "minuteClerk", "hearingDesk", "actDesk", "liaisonOffice"}
Senator.posts = {
	galleryUsher = {1493100290, -3, 0, -98, 90, "isb_usher"},
	galleryRecord = {1493100290, 3, 0, -95, -90, "object/tangible/furniture/all/frn_all_data_terminal_free_s1.iff", 2,
		"Public Gallery - Industrial Resettlement", "Follow the floor or recover the sitting"},
	veylorAide = {1493100289, 4, 0, -118, -90, "isb_renn"},
	hearingAide = {1493701014, -24, .08, -38, 40, "isb_bel"},
	hearingRecord = {1493701014, -16, .08, -36, -90, "object/tangible/furniture/all/frn_all_data_terminal_free_s1.iff", 5,
		"Industrial Resettlement - Proceedings", "Read the evidence of the passage clerk",
		"HEARING 43    /    Evidence of L. Venn, passage clerk\n\nQ. A fitter declines at the port. Where do you enter it?\nA. On her return warrant. I tear the blue corner off for the carrier.\nQ. And her name on the outward list?\nA. Stays there. She did make the journey.\nQ. Who receives the other half?\nA. The household office. They reimburse us.\n\nExhibit 608    Seven outward receipts. Return warrants filed separately.\n\nCompare the clerk's evidence with Acts on the north wall."},
	actsRecord = {1493701014, -23, .08, -32, 110, "object/tangible/furniture/imperial/data_terminal_s2.iff", 6,
		"Senate Acts - Industrial Resettlement", "Compare proceedings with the Act",
		"IMPERIAL LABOR APPROPRIATIONS ACT    /    Certified division\n\nWages and passage for voluntary recruitment carried. Compulsory allocation referred back to committee. Kuat undertook to pay return passage for anyone declining the contract.\n\nAn outward receipt establishes carriage. A paid retainer establishes payment. Neither records acceptance of a particular assignment.\n\nDraft 608    No return warrants bound with the committee copy. Consult the household register.\n\nReport to Colonel Yularen in COMPNOR Liaison."},
}

-- Read the last spoken line, never the next scheduled cue. The certified
-- extracts are from the completed sitting, even when the floor is mid-debate.
local function floorLine(agenda)
	local session = ImperialSenateSession
	local key = "ImperialSenateSession:"
	if not session or session.agendas[readData(key .. "agenda")] ~= "labor_appropriations"
			or readData(key .. "step") <= 0 or readData(key .. "fast") ~= 0 then return end
	local seen = readData(key .. "seen")
	if not agenda.cues[seen] then return end
	for i = seen, 1, -1 do
		local cue = agenda.cues[i]
		for _, speaker in ipairs(agenda.roles) do
			if cue[1] == speaker then return string.upper(speaker) .. "    " .. cue[2] end
		end
	end
end

function Senator.record(box, previous)
	local debate = SenateAgendas.labor_appropriations
	local current = not previous and floorLine(debate)
	local heading = current and ("LIVE    " .. current .. "\n\n") or ""
	local parts = {heading .. "ARCHIVE    /    " .. debate.title}
	for _, cue in ipairs(debate.cues) do
		if (cue[1] == "ghorman" and cue[2]:find("recruitment notices", 1, true))
				or (cue[1] == "corellia" and cue[2]:find("return berth", 1, true))
				or (cue[1] == "kuat" and cue[2]:find("bear that expense", 1, true)) then
			table.insert(parts, string.upper(cue[1]) .. "    " .. cue[2])
		end
	end
	box.setPrompt(table.concat(parts, "\n\n"))
	box.setStoredData("sitting", current and "live" or "archive")
end

function Senator.selectIndex(box)
	box.setPrompt("IMPERIAL LABOR APPROPRIATIONS ACT\n\nVoluntary wages and passage    CARRIED\nCompulsory allocation    REFERRED TO COMMITTEE\nReturn passage    Undertaking by Kuat recorded\n\nA fitter has travelled and drawn a retainer. What can the yard require under this Act?")
	box.add("She must serve once the carrier has been paid.", "fare")
	box.add("She can decline and claim a berth home.", "return")
	box.add("She may leave if she repays the entire grant.", "debt")
	box.add("She must serve until the next committee hearing.", "delay")
	box.setOkButtonText("Enter opinion")
	box.setCancelButtonText("Leave")
end
Senator.errors = {
	fare = "The clerk retains every outward name, even those who came straight back.",
	debt = "Read Kuat's undertaking again. Who agreed to pay the return fare?",
	delay = "The compulsory schedule went back for hearings. It never took effect under this Act.",
}

Senator.actions = {takeSenator=true, enterGallery=true, findHearing=true, pullHearing=true,
	traceWarrants=true, traceClerk=true}

function Senator.dialogue(role, action, n, finding, sitting, lead)
	if n > 0 and role == "registryAide" then return "passIssued" end
	if n == 0 and (role == "registryAide" or role == "yularen" or role == "galleryUsher") then
		if action == "takeSenator" then
			if role == "galleryUsher" then return finding == "interview" and "passHeld" or "passFunding", 1 end
			return action, 1
		end
		if role == "galleryUsher" then return "onRoll" end
	elseif role == "galleryUsher" then
		if n == 1 then
			if action == "enterGallery" then return action, 2 end
			return finding == "interview" and "passHeld" or "passFunding"
		end
		if n > 1 then return "enterGallery" end
	elseif role == "veylorAide" then
		if n == 3 then
			if action == "findHearing" then return action, 4 end
			return sitting == "live" and "floorVoice" or "oldVoice"
		end
		if n > 3 then return "findHearing" end
	elseif role == "hearingAide" then
		if n == 4 then
			if action == "pullHearing" then return action, 5 end
			return "blueCorner"
		end
		if n > 4 then return "pullHearing" end
	elseif role == "yularen" then
		if n == 7 then
			if action == "traceWarrants" then return action, 8, "warrants" end
			if action == "traceClerk" then return action, 8, "clerk" end
			return "divisionReport"
		end
		if n == 8 then return lead == "clerk" and "traceClerk" or "traceWarrants" end
		if n > 0 then return "galleryReminder" end
	end
	return "restricted"
end
return Senator
