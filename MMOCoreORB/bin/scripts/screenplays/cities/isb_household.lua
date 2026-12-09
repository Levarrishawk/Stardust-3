-- Act IV, assignment 18. Public spaces, individual invitations and findings.
local H = {}
H.destinations = {
	houseOffice = {"Senate Committee - Second east office, Lysa Fen", 1751, 4758, 0},
	houseLedger = {"Senate Committee - Second east office, Returns", 1751, 4758, 0},
	houseReception = {"Galaxies Opera House - Grand foyer", 2033, -4484, 594},
	houseSuite = {"Dewback Inn - Veylor residence, suite 207", -1939, -161},
	houseBank = {"Spaceport bank - South steps, Settlements", -52, 3250},
	houseClearing = {"Spaceport bank - South steps, clearing desk", -49, 3250},
}
local function warrants(p)
	return readScreenPlayData(p, "ISBService", "householdLead") == "warrants"
end
H.route = {
	function(p) return warrants(p) and "houseLedger" or "houseOffice" end,
	function(p) return warrants(p) and "houseOffice" or "houseLedger" end,
	"houseReception", "houseReception", "houseReception", "houseSuite", "houseSuite",
	"houseBank", "houseClearing", "liaisonOffice",
}
H.posts = {
	houseClerk = {1493701006, 42, .08, -6, -60, "isb_fen"},
	returnBook = {1493701006, 45, .08, 4, -105, "object/tangible/furniture/all/frn_all_data_terminal_free_s1.iff", 1,
		"Veylor Household - Returns", "Inspect the original warrants",
		"REGISTRY    /    Order for production served at first bell\n\n608    Outward receipts 7    Return warrants 0\nB-418    Returned unused. No claim paid.\n\nA thin blue corner is caught under the binding. The carrier's punch reads D-7. The entry beneath it has been scraped clean. A fresh signature certifies the page as a true copy.\n\nAsk Lysa Fen who prepared this copy."},
	receptionHost = {1493525001, 6.8, 0, -28.6, -90, "isb_avel"},
	silentGuest = {1493525001, -14, 3, -16, 90, "isb_ithra"},
	eagerGuest = {1493525001, -10.8, 3, -16.6, -90, "isb_carran"},
	houseSteward = {37002645, 15.8, 4.24, 8.2, -110, "isb_dorr"},
	privateBook = {37002645, 13.2, 4.24, 12, 180, "object/tangible/furniture/all/frn_all_data_terminal_free_s1.iff", 7,
		"Veylor Household - Private Book", "Copy the signed instruction",
		"608    /    Personal instruction, Arven Veylor\n\nRelease 1,200 credits for the establishment of displaced industrial households. Allow 80 for carriage. Obtain a receipt from each household. Return the unused balance.\n\nSigned before dispatch. No list of payees attached.\n\nPressed between the leaves is a child's drawing of a mill with six chimneys. On the back, in the same hand, 'Ask after the seventh family.'\n\nTake the original reference to Jan Sorel at the Spaceport bank."},
	settlementClerk = {0, -52, 40, 3250, 180, "isb_sorel"},
	settlementBook = {0, -49, 40, 3250, 180, "object/tangible/furniture/imperial/data_terminal_s2.iff", 9,
		"Spaceport Bank - Clearing Copies", "Reconcile draft 608",
		"CERTIFIED SETTLEMENT    /    Clearing 43\n\n608    Carriage 80. Six retainers 960. B-418 credited 160 to Vale's placement account. Balance nil.\n\nD-7    Presented as authority to collect the seventh retainer. No second payment. Payee schedule received one day after the household seal. Submitting office absent from the committee copy.\n\nThe bank retains the original schedule. Its origin requires separate authority.\n\nDeliver the copies to Colonel Yularen in Liaison."},
}

local discreetBook = {table.unpack(H.posts.returnBook, 1, 8)}
discreetBook[7] = 2
discreetBook[9] = "Lift the blotter at the clerk's desk"
discreetBook[10] =
	"MESSENGER BOOK    /    Carbon beneath the blotter\n\n608    Seven outward. No returns entered.\nB-418    D-7 collected by bearer. Send to Settlements with payee schedule.\n\nThe messenger signed for a strip of blue flimsi. The box for the passenger's signature is blank. A clean page has been laid over the carbon.\n\nJoin the household reception in the grand foyer of the Galaxies Opera House. Wear service dress."

-- A separate specification keeps one officer's order of enquiry out of another's file.
function H.returns(p)
	if warrants(p) then return H.posts.returnBook end
	return discreetBook
end

-- Use the original issue list and the actual equipped slots. The cap comes off indoors.
local function dressed(p, issue)
	local species = CreatureObject(p):getSpecies()
	if species == SPECIES_WOOKIEE or species == SPECIES_ITHORIAN then
		local bag = CreatureObject(p):getSlottedObject("inventory")
		local cylinder = bag and getContainerObjectByTemplate(bag, issue[5][1], true)
		return cylinder and SceneObject(cylinder):getCustomObjectName() == issue[5][2]
	end
	local function wearing(slot, index)
		local item = SceneObject(p):getSlottedObject(slot)
		return item and SceneObject(item):getTemplateObjectPath() == issue[index][1]
			and SceneObject(item):getCustomObjectName() == issue[index][2]
	end
	return wearing("chest2", 1) and wearing("pants1", 2)
		and (species == SPECIES_TRANDOSHAN or wearing("shoes", 4))
end

function H.selectIndex(box)
	box.setPrompt("608    Authority 1,200. Carriage 80. Six retainers of 160 each. One credit of 160 to Vale's placement account against B-418.\n\nD-7    Blue corner attached to the seventh credit. No passenger signature. Which entry balances the ledger?")
	box.add("Seven retainers plus a separate return fare.", "extra")
	box.add("Six retainers and 160 returned to Veylor.", "refund")
	box.add("Six retainers and one payment to Vale against D-7.", "bearer")
	box.add("All seven retainers went directly to Vale.", "whole")
	box.setOkButtonText("Certify entry")
	box.setCancelButtonText("Leave")
end
H.errors = {
	extra = "Seven retainers and carriage exhaust the grant. There is no second debit for a fare.",
	refund = "The balance is nil. Read the account credited on line seven.",
	whole = "Only B-418 names Vale's account. The other six retainers cleared separately.",
}
H.actions = {takeHousehold=true, sealReturns=true, liftBlotter=true, admitCaptain=true,
	hearDane=true, hearCarran=true, releaseBook=true, callClearing=true, sendAbstract=true, appendProtest=true}

function H.dialogue(p, role, action, n, issue, report)
	local formal = warrants(p)
	if n == 0 and role ~= "yularen" then return "restricted" end
	if role == "yularen" then
		if n == 0 and action == "takeHousehold" then
			return formal and "orderServed" or "quietIntro", 1
		end
		if n == 10 then
			if action == "sendAbstract" then return action, 11, "abstract" end
			if action == "appendProtest" then return action, 11, "protest" end
			return formal and "missingEntry" or "unsignedCarbon"
		end
		if n == 11 then return report == "protest" and "appendProtest" or "sendAbstract" end
		return "houseReminder"
	elseif role == "houseClerk" then
		if formal and n == 1 then return "underSeal" end
		if formal and n == 2 then
			if action == "sealReturns" then return action, 3 end
			return "fenWaiting"
		end
		if not formal and n == 1 then
			if action == "liftBlotter" then return action, 2 end
			return "fenAlone"
		end
		return formal and "sealReturns" or "liftBlotter"
	elseif role == "receptionHost" or role == "silentGuest" or role == "eagerGuest" then
		if n >= 3 and n <= 5 and not dressed(p, issue) then return "dressRequired" end
		if role == "receptionHost" then
			if n == 3 then
				if action == "admitCaptain" then return action, 4 end
				return formal and "expectedCaptain" or "extraPlace"
			end
			if n > 3 then return "admitCaptain" end
		elseif role == "silentGuest" then
			if n == 4 then
				if action == "hearDane" then return action, 5 end
				return "unfinishedToast"
			end
			if n > 4 then return "hearDane" end
		elseif n == 5 then
			if action == "hearCarran" then return action, 6 end
			return "tooHelpful"
		elseif n > 5 then return "hearCarran" end
	elseif role == "houseSteward" then
		if n == 6 then
			if action == "releaseBook" then return action, 7 end
			return formal and "openDrawer" or "closedDrawer"
		end
		if n > 6 then return "releaseBook" end
	elseif role == "settlementClerk" then
		if n == 8 then
			if action == "callClearing" then return action, 9 end
			return "fareOrWage"
		end
		if n > 8 then return "callClearing" end
	end
	return "restricted"
end
return H
