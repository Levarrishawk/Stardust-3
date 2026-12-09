-- Act II finale. One receipt covered a prisoner and residents in care.
-- Only the two named detainees are at issue. Both stay in Bureau custody.
local J = {}
J.destinations = {
	navalDesk = {"COMPNOR - Naval requisition, Custody Intake", -125, 5472},
	liaisonOffice = {"COMPNOR - Liaison, east end of main concourse", -125, 5472},
}
J.route = {"navalDesk", "navalDesk", "vaulOffice", "liaisonOffice", "liaisonOffice", "liaisonOffice", "liaisonOffice"}
J.posts = {
	requisition = {1493902018, 3.65, -7.94, -18.15, 0, "object/tangible/furniture/imperial/data_terminal_s2.iff", 1,
		"Custody Intake - Naval Requisition", "Reconcile the custody receipts",
		"NAVAL INTELLIGENCE     /     REQUEST FOR REMOVAL\n\nEdrin Vale     Annex Three, Talus     Lt. Senn\nHelda Marr     Records, Coruscant     Duty escort\n\nTwo prisoners. Thirty-four residents excluded. The original register remains sealed.\n\nRequisition signed by Naval Intelligence. Release by the Imperial Security Bureau is blank.\n\nAcknowledge delivery only. Lieutenant Neris has the other copy."},
	courierNeris = {1493902018, 6.15, -7.94, -17.45, -55, "isb_neris"},
	yularen = {1493902006, 25.1, .06, 20.35, -150, "isb_yularen"},
	jointMinute = {1493902006, 18.05, .06, 15.3, 90, "object/tangible/furniture/all/frn_all_data_terminal_free_s2.iff", 6,
		"Liaison - Joint Minute", "Countersign the joint minute",
		"VALE, E.     /     MARR, H.\n\nRemoval request withdrawn. The Bureau retains both prisoners and all original exhibits. Naval Intelligence may interview them here under the following condition.\n\n"},
}

function J.selectIndex(box)
	box.setPrompt("Naval Intelligence requests Vale and Marr.\n\nSenn signed for Vale, a sealed roll and 34 residents in Imperial care. The duty escort received Marr and her effects.\n\nWhich custody entries belong on the reply?")
	box.add("Vale and all 34 residents on Senn's receipt", "annex")
	box.add("Every person on both receipts", "everyone")
	box.add("Marr only, the sole arrest made here", "localOnly")
	box.add("Vale and Marr, one prisoner on each receipt", "pair")
	box.setOkButtonText("Prepare reply")
	box.setCancelButtonText("Leave")
end
J.errors = {
	annex = "The residents had no detention orders. Marr's receipt is still outstanding.",
	everyone = "Thirty-four names are on a care roll. Senn took one prisoner.",
	localOnly = "The Bureau kept custody of Vale when Senn brought him back from Talus.",
}

local clauses = {
	observer = "A Bureau officer will be present for every question and answer. The officer may suspend the interview.",
	transcript = "The Navy may question each prisoner in private. A complete transcript must be lodged under both seals before the interviewer leaves.",
}
function J.minute(terms)
	local clause = clauses[terms]
	if not clause then return end
	-- The terminals are shared. Never put one player's terms on another's copy.
	local page = {}
	for k, v in pairs(J.posts.jointMinute) do page[k] = v end
	page[10] = page[10] .. clause .. "\n\nW. Yularen, Colonel     /     Field countersignature"
	return page
end

local conditions = {requireObserver="observer", requireTranscript="transcript"}
J.actions = {takeJurisdiction=true, holdRelease=true, meetColonel=true, lastContact=true,
	requireObserver=true, requireTranscript=true, twoSources=true}

function J.dialogue(role, action, n, terms)
	local witness = terms == "observer"
	if role == "vaul" then
		if n == 0 and action == "takeJurisdiction" then return action, 1 end
		if n == 1 or n == 2 then return "awaitRequisition" end
		if n == 3 then
			if action == "meetColonel" then return action, 4 end
			return "bothCopies"
		end
		if n >= 4 and n <= 6 then return "meetColonel" end
		if n >= 7 then return witness and "vaulObserver" or "vaulTranscript" end
	elseif role == "courierNeris" then
		if n == 1 then return "reconcileFirst" end
		if n == 2 then
			if action == "holdRelease" then return action, 3 end
			return "navalCourier"
		end
		if n >= 7 then return "standDown" end
		if n > 2 then return "holdRelease" end
	elseif role == "yularen" then
		if n == 4 then
			if action == "lastContact" then return action, 5 end
			return "colonelWaiting"
		end
		if n == 5 then
			if conditions[action] then return action, 6, conditions[action] end
			return "lastContact"
		end
		if n == 6 then return witness and "requireObserver" or "requireTranscript" end
		if n == 7 then
			if action == "twoSources" then return action, 8 end
			return witness and "signedObserver" or "signedTranscript"
		end
		if n == 8 then return "twoSources" end
	end
	return "restricted"
end
return J
