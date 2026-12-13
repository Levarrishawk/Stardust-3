-- Act III, assignment 13. The Republic's passage accounts end at reunion.
local R = {}
R.destinations = {
	payOffice = {"Coronet Starport - Tovan Leth, entrance foyer", -129, -4723, 28, "corellia"},
	passages = {"Coronet Capitol - Passenger Relief, east lobby", -210, -4530, 28, "corellia"},
	hotelCafe = {"Coronet Hotel - Commander Correll, cafe", -485, -4673, 28, "corellia"},
	hotelPost = {"Coronet Hotel - Guest Correspondence, lobby", -485, -4673, 28, "corellia"},
}
R.route = {"payOffice", "payOffice", "passages", "passages", "hotelCafe", "hotelPost", "hotelCafe", "liaisonOffice"}
R.posts = {
	leth = {1855672, -7, .639, 76, 90, "isb_leth", planet="corellia"},
	payBook = {1855672, -8.4, .639, 72.4, 0, "object/tangible/furniture/all/frn_all_data_terminal_free_s2.iff", 2,
		"Retired Crews - Pay Book 42", "Trace the second signature",
		"CORONET     /     UNCLAIMED PAY     /     42\n\nReturn to T. Leth, care of E. Vale.\nDuplicate to D. Correll, care of the Coronet Hotel.\n\nFamily passages, folio B-417\nTwo berths. Deficit paid from officers' mess subscriptions. Received by N. Rys, Passenger Relief, Coronet Capitol.\n\nD. Correll has signed the duplicate. A note beside the dues reads, 'Strike Lieutenant Penn. We lost him at Christophsis.'", planet="corellia"},
	rys = {1855463, 8, .30, 3, -90, "isb_rys", planet="corellia"},
	sailingSheet = {1855463, 9, .30, 0, -90, "object/tangible/furniture/all/frn_all_data_terminal_free_s1.iff", 4,
		"Passenger Relief - Transport Schedule", "Copy the closed schedule",
		"PASSAGE OFFICE     /     B-417     /     D. CORRELL\n\nFirst sailing     Kestrel, one specialist.\nFollowing sailing     Two dependents.\n\nLocal time at destination\n17:20     Family reunited. Three places occupied.\n17:32     Longer cot received. Passage account CLOSED.\n\nFinal receipt sent to the Coronet Hotel, box 42. No onward passage authorized. Commander Correll takes his meals in the hotel cafe.", planet="corellia"},
	cafeCorrell = {1855549, 18, 1.283, 6, 225, "isb_correll", planet="corellia"},
	housePost = {1855548, 6, 1, 4, -90, "object/tangible/furniture/all/frn_all_data_terminal_free_s2.iff", 6,
		"Coronet Hotel - Guest Correspondence", "Compare the enclosures in box 42",
		"BOX 42     /     B-417     /     RETURNED ENCLOSURE\n\n17:46     Work order L-9. Specialist to report for industrial plant duty. Charge tools to the receiving works. No passenger fare.\n\nRouting stamp     LOK     /     INDUSTRIAL STORES\nIssuing office     [blank]\n\nThe carbon picked up the impression of a longer cot on the sheet above it. Someone used a closed family file to place an engineer. Bring the carbon to Correll in the cafe.", planet="corellia"},
}

function R.selectIndex(box)
	box.setPrompt("Box 42     /     B-417     /     Destination time\n\n17:20   Three places occupied\n17:32   Longer cot, final receipt\n17:46   L-9, tools to receiving works\n\nWhich entry requires authority beyond Correll's passage account?")
	box.add("17:20. The specialist and both dependents.", "family")
	box.add("17:32. The replacement cot.", "cot")
	box.add("17:46. The charge for tools.", "tools")
	box.add("None. All three carry B-417.", "common")
	box.setOkButtonText("Separate enclosure")
	box.setCancelButtonText("Leave")
end
R.errors = {
	family = "The first sailing carried one person. The following sailing carried two.",
	cot = "Rys held the account open until the last berth was in order.",
	common = "A household number follows the family. When did Correll's authority end?",
}

-- Only the greeting depends on the coat. Credentials come from ISBService.
local function inUniform(p)
	local coat = SceneObject(p):getSlottedObject("chest2")
	return coat and SceneObject(coat):getServerObjectCRC() == getHashCode("object/tangible/wearables/jacket/jacket_s03.iff")
		and SceneObject(coat):getCustomObjectName() == "ISB officer's tunic"
end
R.actions = {takeRepublic=true, openPayBook=true, releaseSchedule=true, lendKey=true,
	correllSigns=true, officerSigns=true, fileRepublic=true}
function R.dialogue(p, role, action, n, witness)
	if role == "yularen" then
		if n == 0 and action == "takeRepublic" then return action, 1 end
		if n == 1 then return "takeRepublic" end
		if n >= 2 and n <= 7 then return "followBook" end
		if n == 8 then
			if action == "fileRepublic" then return action, 9 end
			return witness == "correll" and "signedCarbon" or "ownStatement"
		end
		if n == 9 then return "fileRepublic" end
	elseif role == "leth" then
		if n == 1 then
			if action == "openPayBook" then return action, 2 end
			return "noForwarding"
		end
		if n > 1 then return "openPayBook" end
	elseif role == "rys" then
		if n == 3 then
			if action == "releaseSchedule" then return action, 4 end
			return "passageClerk"
		end
		if n > 3 then return "releaseSchedule" end
	elseif role == "cafeCorrell" then
		if n == 5 then
			if action == "lendKey" then return action, 6 end
			return inUniform(p) and "whiteCoat" or "spareChair"
		end
		if n == 6 then return "lendKey" end
		if n == 7 then
			if action == "correllSigns" then return action, 8, "correll" end
			if action == "officerSigns" then return action, 8, "officer" end
			return "thinCopy"
		end
		if n >= 8 then return witness == "correll" and "correllSigns" or "officerSigns" end
	end
	return "restricted"
end
return R
