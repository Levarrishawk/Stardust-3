-- Internal Affairs 10. Marr's desk remains available to officers on earlier cases.
local C = {}
C.destinations = {
	benefitDesk = {"COMPNOR - Dependent Benefits, Records", -125, 5472},
	returnsOffice = {"COMPNOR - District Returns, Operations", -125, 5472},
	custodyDesk = {"COMPNOR - Custody Intake, lower level", -125, 5472},
}
C.route = {"benefitDesk", "benefitDesk", "returnsOffice", "benefitDesk", "benefitDesk", "custodyDesk", "vaulOffice"}
C.posts = {
	benefits = {1493902004, -9.15, .06, 15.25, -90, "object/tangible/furniture/all/frn_all_data_terminal_free_s1.iff", 2,
		"Records - Dependent Benefits", "Read the grey cards",
		"DEPENDENT BENEFITS     /     H-17\nHold payment. Review at next district visit.\nR-6     Return a copy to the paying office.\n\nA-082     Day 04, 16:10     Hold until 09\nD-603     Day 14, 15:20     Change 28 to 19\n\nBoth cards bear the grey mark. Both copies signed out by H. Marr.\n\nOperations keeps the delivery times under District Returns."},
	returns = {1493902005, 16.05, .06, 16, -90, "object/tangible/furniture/imperial/data_terminal_s1.iff", 3,
		"Operations - District Returns", "Trace both return copies",
		"R-6     /     EXTRA COPIES     /     H. MARR\nPaying office   Port Pensions\nAdditional recipient   E. Vale, Civil Supply\n\nDay 04, 17:12     A-082     Review 09\nDay 14, 16:05     D-603     Review 19 replaces 28\n\nBoth acknowledged by Vale. The extra copies carry a handwritten request.\n\n'Please confirm that the children can be reached at this address.'"},
	marrIntake = {1493902018, -4.75, -7.94, -18.82, 0, "object/tangible/furniture/all/frn_all_data_terminal_free_s2.iff", 6,
		"Custody Intake - Transfer Register", "Countersign the custody receipt",
		"CUSTODY     /     INTAKE\nHelda Marr, Archivist, Dependent Benefits\nReceived from Records by duty escort. No resistance. Access suspended.\n\nPersonal effects     One coat, one tram pass\nEvidence     Office seal, two return copies, forwarding book\n\nPrisoner requests that someone be sent to relieve her at the counter."},
}

function C.selectIndex(box)
	box.setPrompt("Vale booked A-082 on day 04 at 18:40. He changed D-603 on day 15.\nMarr signed out the cards on 04 at 16:10 and 14 at 15:20.\n\nWhich deliveries could have warned him both times?")
	box.add("Loyalty lists     05 at 09:22  /  14 at 17:10", "lists")
	box.add("Public notices     08 at 10:00  /  18 at 09:00", "public")
	box.add("Extra R-6 copies     04 at 17:12  /  14 at 16:05", "copies")
	box.add("Port receipts     04 at 18:52  /  15 at 22:10", "port")
	box.setOkButtonText("Trace deliveries")
	box.setCancelButtonText("Leave")
end
C.errors = {
	lists = "The first list went out the morning after Vale booked the berths.",
	public = "Both households had already left when those notices went out.",
	port = "The first receipt follows the booking by twelve minutes.",
}

local choices = {finishPayment="paid", sealDrawer="held"}
C.actions = {takeCivil=true, openGreyCards=true, nameRecipient=true, finishPayment=true, sealDrawer=true, fileWarning=true}

function C.dialogue(role, action, n, payment)
	local paid = payment == "paid"
	if role == "vaul" then
		if n == 0 and action == "takeCivil" then return action, 1 end
		if n >= 1 and n <= 5 then return "civilPending" end
		if n == 6 then return "needReceipt" end
		if n == 7 then
			if action == "fileWarning" then return action, 8 end
			return paid and "lastWarrant" or "heldWarrant"
		end
		if n == 8 then return "fileWarning" end
	elseif role == "marr" then
		if n == 1 then
			if action == "openGreyCards" then return action, 2 end
			return "stickyDrawer"
		end
		if n == 2 then return "openGreyCards" end
		if n == 3 then return "postRoom" end
		if n == 4 then
			if action == "nameRecipient" then return action, 5 end
			return "copyInHand"
		end
		if n == 5 then
			if choices[action] then return action, 6, choices[action] end
			return "nameRecipient"
		end
		if n == 6 then return paid and "finishPayment" or "sealDrawer" end
		if n >= 7 then return "marrInCustody" end
	end
	return "restricted"
end
return C
