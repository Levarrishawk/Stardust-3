-- Act III, assignment 16. The account identifies a sponsor. The spending
-- instruction and the question of intent belong to the Senate inquiry.
local State = {}
State.destinations = {
	payAudit = {"COMPNOR - Analysis, Mira Tevan", -125, 5472},
	stampDesk = {"COMPNOR - Analysis, Paid Instruments", -125, 5472},
	committeeLobby = {"Senate Committee Building - South lobby", 1751, 4758, 0},
	committeeBook = {"Senate Committee - East office, Grants Day Book", 1751, 4758, 0},
	committeeBursar = {"Senate Committee - East office, Ossa Vane", 1751, 4758, 0},
	committeeStub = {"Senate Committee - East office, Counterfoils", 1751, 4758, 0},
	stateRegistry = {"COMPNOR - Command gallery, Directorate Registry", -125, 5472},
}
State.route = {"payAudit", "stampDesk", "committeeLobby", "committeeBook",
	"committeeBursar", "committeeStub", "liaisonOffice", "stateRegistry"}
State.posts = {
	payAuditor = {1493902003, -18, .06, 16, -90, "isb_tevan"},
	stampDesk = {1493902003, -26, .06, 15.5, 90, "object/tangible/furniture/imperial/data_terminal_s2.iff", 2,
		"Accounts - Paid Instruments", "Lift the impression from B-418",
		"PLACEMENT B-418     /     Retainer 160 credits\n\nThe ink has run. The pressure mark on the back is still legible.\n\nCLEARING 43     Draft 608     Line 7 of 7\nBatch settled     1,120 credits\nReturned to     Senate Committee, Industrial Resettlement\n\nA clerk has written 'Use the visitors' book next time' across the wrapper. Take the return number to Pellin Dray in the south lobby of the Senate Committee Building."},
	visitorClerk = {1493701001, 3, .08, -37, -90, "isb_dray"},
	grantBook = {1493701004, 16, .08, -36, 90, "object/tangible/furniture/all/frn_all_data_terminal_free_s1.iff", 4,
		"Industrial Resettlement - Grants Day Book", "Read the entry for draft 608",
		"COMMITTEE DAY BOOK     /     Clearing 43\n\n607     1,120     Returned uncashed\n608     1,200     Industrial resettlement     PAID\n609        160     Travel reimbursement\n\n608     Civil Supply     Household establishment, Mid Rim subscription\n\nThe total on the draft exceeds the settled batch by 80 credits. The corner where the subscriber's name should be has been torn away along a neat row of perforations. Ask Bursar Vane about the difference."},
	grantBursar = {1493701004, 24, .08, -38, -40, "isb_vane"},
	grantStub = {1493701004, 23, .08, -32, -110, "object/tangible/furniture/imperial/data_terminal_s2.iff", 6,
		"Industrial Resettlement - Counterfoils", "Reconcile the paid batch",
		"COUNTERFOIL     /     Clearing 43     Draft 608\n\nSubscriber     Senator Arven Veylor, constituency account\nPurpose     Establishment of displaced industrial households\nGross     1,200     Carriage     80     Balance     1,120\n\nCommittee seal intact. Seven acquittances attached by the paying office. The seventh carries the impression from B-418. There is no individual appointment on the signed portion.\n\nTake the certified copy to Colonel Yularen in COMPNOR Liaison."},
	registryAide = {1493902012, -13, 8.06, -22.9, 0, "isb_sennor"},
}

function State.selectIndex(box)
	box.setPrompt("B-418     Clearing 43, draft 608, line 7 of 7. Each retainer pays 160 credits.\n\n607 returned, 1,120.   608 paid, 1,200.   609 travel, 160.\nCarriage on 608 was 80. Which entry accounts for the entire paid batch?")
	box.add("607. Its face value matches the batch.", "void")
	box.add("609. The amount matches B-418.", "single")
	box.add("608 less carriage. Seven retainers total 1,120.", "net")
	box.add("608 less carriage and the fictitious line. Six retainers.", "six")
	box.setOkButtonText("Pull counterfoil")
	box.setCancelButtonText("Leave")
end
State.errors = {
	void = "607 was returned uncashed. Follow the paid stamp.",
	single = "That covers one fare. The clearing office settled seven lines together.",
	six = "A fictitious employee still drew a real wage. Include the seventh line.",
}

State.actions = {takeState=true, liftStamp=true, seeDayBook=true, pullStub=true,
	limitFinding=true, seekInterview=true, signRegistry=true}

function State.dialogue(role, action, n, report, finding)
	if role == "yularen" then
		if n == 0 and action == "takeState" and (report == "names" or report == "folios") then
			return action, 1
		end
		if n >= 1 and n <= 6 then return "takeState" end
		if n == 7 then
			if action == "limitFinding" then return action, 8, "funding" end
			if action == "seekInterview" then return action, 8, "interview" end
			return "senateReturn"
		end
		if n == 8 then return finding == "interview" and "seekInterview" or "limitFinding" end
		if n == 9 then return "galleryOrder" end
	elseif role == "payAuditor" then
		if n == 1 then
			if action == "liftStamp" then return action, 2 end
			return report == "names" and "sixEnquiries" or "sealedSchedule"
		end
		if n > 1 then return "liftStamp" end
	elseif role == "visitorClerk" then
		if n == 3 then
			if action == "seeDayBook" then return action, 4 end
			return "committeeVisitors"
		end
		if n > 3 then return "seeDayBook" end
	elseif role == "grantBursar" then
		if n == 5 then
			if action == "pullStub" then return action, 6 end
			return "tornCorner"
		end
		if n > 5 then return "pullStub" end
	elseif role == "registryAide" then
		if n == 8 then
			if action == "signRegistry" then return action, 9 end
			return finding == "interview" and "heldRequest" or "limitedEntry"
		end
		if n == 9 then return "signRegistry" end
	end
	return "restricted"
end
return State
