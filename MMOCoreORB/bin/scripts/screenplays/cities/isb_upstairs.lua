-- Act IV, assignment 20. The Arcology shift owns the officer in chair 131.
local U = {}
U.destinations = {
	liftBook = {"COMPNOR - Command Gallery, lift dispatch book", -125, 5472},
	liftClerk = {"COMPNOR - Command Gallery, Adjutant Sennor", -125, 5472},
	liftWatch = {"COMPNOR - Control Center, west wall", -125, 5472},
	drillRoom = {"COMPNOR - Assembly Briefing, west wall", -125, 5472},
	deputyOffice = {"COMPNOR - Deputy Director, west end of Command", -125, 5472},
}
U.route = {"liftBook", "liftClerk", "liftWatch", "hq", "drillRoom", "deputyOffice", "liaisonOffice"}
U.posts = {
	dispatchBook = {1493902012, -20, 8.06, -23.57, 0, "object/tangible/furniture/all/frn_all_data_terminal_free_s1.iff", 1,
		"Command Lift - Dispatch Book", "Trace the 08:10 dispatch",
		"COMMAND    /    Down tray   08:10\n\n608   Separate exhibits. Close on Veylor. Omit reference to Appointments.\n\n07:56   Collected at desk 13. Seal returned to drawer.\n08:10   Received below. Receipt sent to Registry.\n08:34   Liaison report entered.\n\nThe sender's column reads DUTY. A loose slip lists two officers on duty at 07:56. Ask Adjutant Sennor which one had the drawer."},
	serviceBoard = {1493902014, -10.5, 8.06, -7, 90, "object/tangible/furniture/all/frn_all_data_terminal_free_s1.iff", 3,
		"Traffic Watch - Service Circuit", "Read the drawer receipt",
		"COMMAND 13    /    Personal receipt   07:56\n\nKest, Aldren   Deputy Director   Seal issued in person\n608   Distribution exception   Original retained\n\nPrevious use of this seal   Exercise Grey Window\nK-28   Coronet / Dearic / Lok   Six stations answered\nImperial trunk disconnected for one hour by order of A. Kest\n\nThere is a mark beside the exercise number in Partagaz's hand. Take it to Sector Briefing on the main level."},
	drillBoard = {1493902007, -20, .06, -2, 90, "object/tangible/furniture/all/frn_all_data_terminal_free_s1.iff", 5,
		"Assembly Briefing - Grey Window", "Reconstruct the exercise",
		"GREY WINDOW    /    Exercise returns, years 1 through 5\n\nYear 1   Republic Intelligence transfer list. A. Kest signed for the personnel records.\nYears 2-4   District officers, civil administrators and engineers accepted substitute warrants.\nYear 5   Six K-28 stations answered. All three districts paid staff and honored transport orders. No reply from the capital was required.\n\nAuthority to reconvene   Office 13. Take the returns to Kest opposite Sennor in Command."},
	kest = {1493902013, actorKey="CompnorArcologyInterior:deputy", onCall=true},
}

function U.selectIndex(box)
	box.setPrompt("GREY WINDOW   /   Imperial trunk silent for one hour\n\n06:12   Coronet paid the district watch.\n06:24   Dearic released a relief train on Coronet's authority.\n06:47   Lok confirmed both orders over K-28.\n07:00   Capital circuit restored. No backlog.\n\nWhat did the exercise establish?")
	box.add("Every order waited an hour for approval from Coruscant.", "delay")
	box.add("Vale personally authorized the train from custody.", "vale")
	box.add("The six stations were only recording traffic for later review.", "monitor")
	box.add("The districts could recognize each other's authority without the capital.", "succession")
	box.setOkButtonText("Reconstruct")
	box.setCancelButtonText("Leave")
end
U.errors = {
	delay="The train left thirty-six minutes before the capital answered.",
	vale="The release came from a district office. Vale's name appears on none of the orders.",
	monitor="A recording cannot pay a watch or put a train in motion. Read the acknowledgements.",
}
U.actions = {takeUpstairs=true, followSeal=true, openExercise=true, pressPrice=true, pressSuccession=true, lodgeReturn=true}
function U.dialogue(role, action, n, source, challenge)
	local named = source == "named"
	if role == "yularen" then
		if n == 0 and action == "takeUpstairs" then return action, 1 end
		if n == 7 then
			if action == "lodgeReturn" then return action, 8 end
			return challenge == "price" and "priceReturn" or "successionReturn"
		end
		if n == 8 then return "lodgeReturn" end
		return "upstairsReminder"
	elseif role == "registryAide" then
		if n == 2 then
			if action == "followSeal" then return action, 3 end
			return named and "registeredCorporal" or "registeredCaptain"
		end
		if n >= 3 then return "followSeal" end
		return "findDownTray"
	elseif role == "partagaz" then
		if n == 4 then
			if action == "openExercise" then return action, 5 end
			return named and "partagazAuthored" or "partagazSealed"
		end
		if n >= 5 then return "openExercise" end
	elseif role == "kest" then
		if n == 6 then
			if action == "pressPrice" then return action, 7, "price" end
			if action == "pressSuccession" then return action, 7, "succession" end
			return named and "kestByName" or "kestByHand"
		end
		if n >= 7 then return challenge == "price" and "pressPrice" or "pressSuccession" end
	end
	return "restricted"
end
return U
