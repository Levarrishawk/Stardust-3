-- Act I finale. Vaul receives the case upstairs only after the ISB promotion.
local C = {}
C.destinations = {
	docket = {"COMPNOR - Operations, main level", -125, 5472},
	dateDesk = {"COMPNOR - Analysis, main level", -125, 5472},
	vaulOffice = {"COMPNOR - Sector Director, Command level", -125, 5472},
}
C.route = {"hq", "docket", "dateDesk", "hq", "hq", "hq", "vaulOffice"}
C.posts = {
	docket = {1493902005, 15.8, .06, 20, -90, "object/tangible/furniture/all/frn_all_data_terminal_free_s1.iff", 2,
		"Operations - Loyalty Inquiry Docket", "Retrieve the original appointments",
		"PERSONNEL LOYALTY     /     Previous cycle\nHousehold     First appointment     Served\n\nA-082             day 09                         absent\nD-603             day 28                         absent\nK-190             day 24                         absent\n\nCorrection slip   D-603 moved to day 19 by internal order on day 14. Public notice printed on day 18.\n\nPencilled in the margin   Keep both dates. D.M."},
	dateDesk = {1493902003, -18.25, .06, 18, -90, "object/tangible/furniture/imperial/data_terminal_s2.iff", 3,
		"Analysis - Annex Three Comparison", "Compare the referral cards",
		"D-603     /     Both copies recovered\n\nDay 14   Hearing brought forward from 28 to 19. Internal circulation only.\nDay 15   Vale exchanges the family's tickets. Travel moved from 26 to 17.\nDay 17   Household boards.\nDay 18   First public notice printed.\nDay 19   No one answers the door.\n\nBoth dates moved nine days. The family was gone before the notice was printed."},
	vaul = {1493902015, 14, 8.06, -9, 155, "isb_vaul"},
}

function C.selectIndex(box)
	box.setPrompt("Travel / loyalty inquiry, same cycle\nA-082    06 / 09\nD-603    17 / 19    (original inquiry 28)\nK-190    20 / 24\n\nYou can recover one earlier copy. Which would test whether travel actually followed a change to the Bureau's timetable?")
	box.add("A-082's passenger count", "count")
	box.add("D-603's original travel order", "amendment")
	box.add("K-190's original job description", "occupation")
	box.add("D-603's public notice", "notice")
	box.setOkButtonText("Recover")
	box.setCancelButtonText("Leave")
end
C.errors = {
	count = "The head count agrees. Nothing here tells you whether the booking changed.",
	occupation = "The trade explains eligibility. It gives no date for the booking.",
	notice = "You already have the print date. Find out whether Vale changed the family's plans before he could have read it.",
}

C.actions = { takeDates=true, collectDocket=true, datesConfirmed=true, creditDates=true,
	claimDates=true, acceptPromotion=true, deliverCards=true }
local introductions = { reprimanded="datesReturned", authorized="datesSigned", encouraged="datesPrivate" }

function C.dialogue(role, action, n, permission, credited)
	if role == "partagaz" then
		if n == 0 then
			if action == "takeDates" then return action, 1 end
			return "datesPending"
		elseif n == 5 then
			if action == "creditDates" or action == "claimDates" then return action, 6 end
			return "datesBrief"
		elseif n == 6 then
			if action == "acceptPromotion" then return action, 7 end
			return credited and "creditDates" or "claimDates"
		elseif n == 7 then return "acceptPromotion"
		elseif n == 8 then return "fileTransferred" end
		return "datesWorking"
	elseif role == "meero" then
		if n == 0 then return "sortingCards" end
		if n == 1 then
			if action == "collectDocket" then return action, 2 end
			return introductions[permission] or "sortingOrders"
		elseif n == 2 then return "collectDocket"
		elseif n == 3 then return "testChange"
		elseif n == 4 then
			if action == "datesConfirmed" then return action, 5 end
			return "correctedTicket"
		elseif n == 5 then return "datesConfirmed" end
		return credited and "datesAcknowledged" or "datesCarbon"
	elseif role == "vaul" then
		if n == 7 then
			if action == "deliverCards" then return action, 8 end
			return credited and "vaulSigned" or "vaulUnsigned"
		elseif n == 8 then return "fiveFolders" end
	end
	return "restricted"
end
return C
