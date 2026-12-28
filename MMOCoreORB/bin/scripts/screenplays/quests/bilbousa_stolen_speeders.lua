-- The cargo ticket, original chassis number and gate recording are independent
-- evidence. None of the three disputes requires another to be open or complete.
local Ring = {}
local stories = {
	crates = {
		name = "BilbousaCrates", key = "quest/bilbousa_nine_crates_make_twelve",
		title = "Nine Crates Make Twelve", giver = "buyer", accept = "recount",
		description = "Kett unloaded twelve crates. Ulbenn paid him for nine. Retrace the missing freight from the salvage yard to Bay Six and find out why the loaders kept the extra lids.",
		summary = "You recovered all three crates and settled the delivery. Keep ticket BX-12. The Bay Six Scrapper and C4-L at the starport each have another piece of the story. Compare all three with C4-L.",
		steps = {
			{"scale", "Paid by the Lid", -841, 1644, "Read the scale at the cargo canopy west of Ulbenn in the salvage yard. Compare the cargo weight with the nine lids his men counted."},
			{"ten", "A False Bottom", -825, 1664, "Each load weighed 40 kilos. Find the hidden tenth crate beside the salvage workshop and put a recovery seal on it."},
			{"eleven", "Out Through Customs", -807, 1680, "Follow ticket BX-12 to the eleventh crate on the west side of the starport plaza. Flag its contents for recovery."},
			{"twelve", "The Last Delivery", -899, 1436, "The last delivery went to Bay Six. Secure crate twelve on the north side of the garage. Match its seal to the others."},
			{"porter", "A Paid Witness", -874, 1436, "The last crate held the loaders' wages. Ask the Nikto Pirate by the Bay Six Scrapper who paid the loaders.", "raider", "carbon"},
			{"freight", "Three Short", -836, 1645, "Show Ulbenn the pirate's carbon copy at the salvage yard. Decide who gets paid and what goes on the books.", "buyer"}
		},
		endings = {
			{"freighters", "Paid in Full", "You put all twelve crates on the books and made Ulbenn pay Kett's crew. The port has a public copy of BX-12.", 1700, "Kett can testify to all twelve crates."},
			{"hands", "The Night Shift", "You turned over the cargo and kept the loaders' names off the bill. They gave you the original shift ticket.", 1900, "The unsigned shift ticket protects the loaders."},
			{"short", "Nine on Paper", "Ulbenn recovered the cargo and split the unpaid balance with you. You kept the carbon copy as insurance.", 2300, "Your carbon copy implicates Ulbenn as well."}
		}
	},
	assembly = {
		name = "BilbousaAssembly", key = "quest/bilbousa_some_assembly_required",
		title = "Some Assembly Required", giver = "scrapper", accept = "rebuild",
		description = "The Bay Six Scrapper has a customer who wants an X-34 assembled from three lots of scrap. Fit the parts and check the claim before anyone drives it away.",
		summary = "You rebuilt the X-34 and recovered the original chassis number, AR-73. Ulbenn's salvage ticket and C4-L's starport recording can identify the thief. Compare the three records with C4-L.",
		steps = {
			{"shell", "A Familiar Dent", -872, 1423, "Inspect the stripped X-34 southeast of the Bay Six Scrapper. Check the engine mounts and the underside of the plate."},
			{"coils", "A Matched Pair", -875, 1417, "Open the parts chest south of the X-34. Both lift coils must have the same rating. The surviving mount reads 40."},
			{"mount", "Mind the Arrow", -872, 1423, "Fit the matched coils to the X-34. Point both arrows toward the nose before bringing up the field."},
			{"ignition", "The First Start", -874, 1427, "Use the service console north of the X-34. Read the original number from the ignition memory before the new plate overwrites it."},
			{"owner", "Passenger Seat", -868, 1424, "The X-34 is registered to courier Miri Daal. Find her beside the X-34 east of the garage and check her claim to the speeder.", "speeder_owner", "keepsake"},
			{"title", "Two Owners, One Key", -876, 1434, "Miri identified the little brass bell under the seat. Take the original number AR-73 back to the Bay Six Scrapper and decide who gets the key.", "scrapper"}
		},
		endings = {
			{"restore", "Home Delivery", "You returned the X-34 to Miri and kept a rubbing of the original number. She offered to identify the thief.", 1800, "Miri will identify her stolen X-34."},
			{"decoy", "Follow That Speeder", "You fitted a tracker and sent the X-34 out as bait with Miri's consent. The signal stopped at the yard foreman's office.", 2100, "The tracker puts AR-73 at the foreman's office."},
			{"auction", "Sold as Seen", "You let the buyer take the X-34 under a false plate. Miri went home on foot. You kept the original ignition record.", 2500, "The ignition still identifies the speeder you sold."}
		}
	},
	droid = {
		name = "BilbousaHonestDroid", key = "quest/bilbousa_the_last_honest_droid",
		title = "The Last Honest Droid", giver = "customs_witness", accept = "appeal_wipe",
		description = "C4-L has reported the same speeder leaving customs three times. His supervisor has ordered a memory wipe. Save the recording and the droid who made it.",
		summary = "You stopped C4-L's memory wipe. Match his recording with Ulbenn's missing cargo and the Bay Six Scrapper's X-34, then speak to C4-L again at the starport.",
		steps = {
			{"wipe", "Routine Maintenance", -782, 1708, "Read the wipe order on the service stand across the starport plaza, west of C4-L. Look for a way to stay the order."},
			{"lens", "Through the Mirror", -741, 1705, "Recover the gate camera strip east of C4-L. The order says the outbound lane faces a polished wall. Read the reflection."},
			{"gate", "One Fare, Three Exits", -714, 1682, "At the gate register southeast of the camera, find the reflected ticket 21-XB. Reverse the characters to get the true freight number."},
			{"copy", "Save the Witness", -782, 1708, "Return to the service stand west of C4-L. Copy the witness memory to the protected testimony bank before canceling the wipe."},
			{"custody", "On the Record", -756, 1706, "C4-L recorded a masked man ordering the same X-34 out in three crates. Speak to him on the east side of the starport plaza and choose how to protect him.", "customs_witness"}
		},
		endings = {
			{"sworn", "A Material Witness", "You registered C4-L as a witness. The port must maintain him until the case closes. His recording is on the public docket.", 1600, "My sworn recording carries the port seal."},
			{"sanctuary", "Under New Management", "You put C4-L on the couriers' payroll as a gate observer. His private copy survived the change of ownership.", 1900, "The couriers have my uncut recording."},
			{"loop", "Passed Inspection", "You substituted a harmless loop for the official recording. The inspector certified the wipe and C4-L retained the original.", 2200, "My private memory survived the false wipe."}
		}
	}
}

local contacts = {
	buyer = {"crates", 0, "salvage:1"}, raider = {"crates", 0, "garage:2"},
	scrapper = {"assembly", 0, "garage:1"}, speeder_owner = {"assembly", 0},
	customs_witness = {"droid", 0}
}

-- Repeated inspections use a different radial on the same object. Only
-- qualified characters see the optional shortcuts from a finished case.
local crate = "object/tangible/item/quest/force_sensitive/fs_reflex_supply_crate.iff"
local sites = {
	scale = {label = "Ulbenn's cargo scale", model = "technical_console_s02", cell = 0, x = -841, y = 1644, facing = 0},
	ten = {label = "Salvage freight - crate 10", path = crate, cell = 0, x = -825, y = 1664, facing = 135},
	eleven = {label = "Customs freight - crate 11", path = crate, cell = 0, x = -807, y = 1680, facing = 90},
	twelve = {label = "Bay Six freight - crate 12", path = crate, cell = 0, x = -899, y = 1436, facing = 0},
	shell = {label = "Bay Six - X-34 under repair", cell = 0, x = -872, y = 1423, facing = 90,
		path = "object/tangible/tcg/series7/garage_display_vehicles/landspeeder_x34.iff"},
	coils = {label = "Bay Six - salvaged lift coils", model = "toolchest_lg_s01", cell = 0, x = -875, y = 1417, facing = 90},
	ignition = {label = "Bay Six - ignition tester", model = "technical_console_s01", cell = 0, x = -874, y = 1427, facing = 90},
	speeder_owner = {npc = true, cell = 0, x = -868, y = 1424, facing = -110},
	customs_witness = {npc = true, cell = 0, x = -756, y = 1706, facing = -145},
	wipe = {label = "Customs - droid service stand", model = "technical_console_s02", cell = 0, x = -782, y = 1708, facing = 180},
	lens = {label = "Customs - gate camera reader", model = "data_terminal_free_s2", cell = 0, x = -741, y = 1705, facing = 180},
	gate = {label = "Customs - outbound register", model = "data_terminal_free_s1", cell = 0, x = -714, y = 1682, facing = 270}
}

local evidence = {
	scale = {"crates", {
		{30, "Count the nine lids", false, "Nine lids. The scale reads 480 kilos. Each loaded crate weighs 40. Count the weight again."},
		{31, "Divide 480 kilos into twelve loads of 40", true, "Twelve loads. Three extra cases went out under the same ticket. A trail of brass tacks runs northwest to a stack of discarded lids."},
		{50, "Match the extra loads to C4-L's recording", true, "C4-L counted three extra loads at the gate. The first return crate is under the spare lids to the northwest.", "droid"}
	}},
	ten = {"crates", {
		{32, "Seal crate 10 for recovery", true, "Two lift coils have been pulled from the padding. The foam still bears their numbers. You fix Ulbenn's recall seal over the latch. The torn freight ticket reads BX-12, west customs lane."}
	}},
	eleven = {"crates", {
		{33, "Tag the drive crate for the yard hauler", true, "The drive is gone. A cast of the engine number remains in the packing straw. Half a garage receipt is stuck to it. Bay Six took the last load."}
	}},
	twelve = {"crates", {
		{34, "Match the BX-12 seals and recall all three", true, "All three recall seals answer. Ulbenn's hauler collects the cargo. Three wage envelopes are tucked in the dashboard packing. The Nikto at Bay Six signed for them."},
		{35, "Trace the parts with the X-34 ignition record", true, "AR-73 matches every case. You recall all three loads. The Nikto at Bay Six signed for the loaders' pay.", "assembly"}
	}},
	shell = {"assembly", {
		{36, "Lift the loose plate and inspect the mounts", true, "Fresh rivets over an older number. A pair of deep scratches runs along the passenger door. Both empty lift mounts are rated 40. The packing slip says BX-12."}
	}},
	coils = {"assembly", {
		{37, "Take the 40 and the 60", false, "The higher-rated coil would roll the speeder onto its side. Both mounts take a 40."},
		{38, "Select two coils rated 40", true, "Both coils hum at the same pitch. A greasy note reads 'Arrows forward or you buy me a new wall.'"},
		{39, "Select the matched pair from the BX-12 inventory", true, "The yard ticket gives both part numbers and a diagram. Both arrows point toward the nose.", "crates"}
	}},
	mount = {"assembly", site = "shell", {
		{40, "Fit the coils with the arrows facing out", false, "The frame twists on its jack. You cut the power. Point both arrows forward."},
		{41, "Align both arrows forward and fit the drive", true, "The X-34 floats level. A little bell rings under the passenger seat. The new plate has no number on it yet."}
	}},
	ignition = {"assembly", {
		{42, "Start the engine on the original key circuit", true, "The engine turns over. AR-73. Registered to Miri Daal, courier. A fresh transfer order bears a thumbprint made with a rubber stamp."}
	}},
	wipe = {"droid", {
		{43, "Place a hold on the memory wipe", true, "The hold lasts until your review is over. C4-L reported three departures for a single vehicle. Check the camera's reflection in the polished wall."}
	}},
	lens = {"droid", {
		{44, "Replay the outbound lane in the polished wall", true, "A masked man strips an X-34 on the apron. Three cases pass the lens. The reflected ticket reads 21-XB. You hear a brass bell and the man saying 'Bill the lids.'"}
	}},
	gate = {"droid", {
		{45, "Search for 21-XB", false, "No match. The letters and numbers are reversed in the reflection."},
		{46, "Search for BX-12", true, "Three releases, one fare. A yard supervisor signed each release and then requested C4-L's wipe. The original footage belongs in the testimony bank."},
		{47, "Cross-check Ulbenn's original cargo ticket", true, "BX-12 links three releases to the supervisor who ordered the wipe. Preserve C4-L's recording in the testimony bank.", "crates"}
	}},
	copy = {"droid", site = "wipe", {
		{48, "Copy to the routine service cache", false, "The cache clears at shutdown. C4-L asks whether you would like to try that on your own head."},
		{49, "Seal the testimony bank and cancel the wipe", true, "The witness bank seals. The order is stayed. C4-L asks for your help making sure nobody can try again tomorrow."}
	}}
}

function Ring.install(allStories, allContacts, allSites, allEvidence)
	for id, story in pairs(stories) do allStories[id] = story end
	for role, contact in pairs(contacts) do allContacts[role] = contact end
	for name, site in pairs(sites) do allSites[name] = site end
	for name, action in pairs(evidence) do allEvidence[name] = action end
end

local function outcome(p, id)
	local key = BilbousaCityStories:getCase(p, id)
	for _, result in ipairs(stories[id].endings) do
		if result[1] == key then return result end
	end
end

-- Keep the joint disposition separate from the three paid cases. The original
-- ticket, ignition rubbing and witness copy survive even the dishonest endings.
local verdicts = {
	publish = {1200, "The drivers have the evidence. Vulo Dray tried to leave in a hired speeder. The driver recognized him."},
	racket = {1800, "Vulo Dray bought your silence. His first payment arrived in three envelopes. I counted them twice."}
}

local function verdict(p)
	return verdicts[readScreenPlayData(p, stories.droid.name, "disposition")]
end

local function report(p)
	local freight, frame, witness = outcome(p, "crates"), outcome(p, "assembly"), outcome(p, "droid")
	if freight and frame and witness then
		return "BX-12, AR-73 and the badge in my recording agree. Vulo Dray stole the X-34. "
			.. freight[5] .. " " .. frame[5] .. " " .. witness[5] .. " Who gets the file?"
	end
end

function Ring.handoff(p, story)
	if story ~= stories.crates and story ~= stories.assembly and story ~= stories.droid then return end
	local hint
	if report(p) then
		hint = "All three records match. Speak to C4-L again at the starport (-756, 1706) to identify the organizer."
	elseif not outcome(p, "droid") then
		hint = "A customs droid saw the shipment. Find C4-L at the starport (-756, 1706)."
	elseif not outcome(p, "crates") then
		hint = "Ask Ulbenn at the salvage yard (-836, 1645) for the missing freight ticket."
	else
		hint = "Ask the Bay Six Scrapper (-876, 1434) about the X-34."
	end
	CreatureObject(p):sendSystemMessage(hint)
end

function Ring.followup(p)
	if verdict(p) then return "closed_file" end
	if report(p) then return "match" end
	return "witness_file"
end

function Ring.dialogue(p, page)
	if page == "crates" and outcome(p, "assembly") then
		return "That X-34 you rebuilt at Bay Six? My people carried every piece of it. Kett wants paying for twelve cases. My foreman counted nine. Find the other three before I have to pay for the speeder as well."
	elseif page == "assembly" and outcome(p, "crates") then
		return "You sent three empty cases back to Ulbenn. Good. Maybe he'll come by and collect what was in them. His loaders brought me an X-34 in pieces. Help me put it together?"
	elseif page == "droid" and (outcome(p, "crates") or outcome(p, "assembly")) then
		return "C4-L, customs observations. You are looking for a dismantled X-34. I saw it leave in three cases. My supervisor would like me to forget that. He has booked an appointment."
	end
	if page == "match" then return report(p) end
	if page == "closed_file" then return verdict(p)[2] end
	if page == "witness_file" then
		local hint = not outcome(p, "crates") and "I still need Ulbenn's original shift ticket from the salvage yard." or "I still need the ignition number from the Bay Six Scrapper."
		return outcome(p, "droid")[3] .. " " .. hint
	end
end

function Ring.resolve(p, action)
	local result = verdicts[action]
	if not result or verdict(p) or not report(p) then return false end
	writeScreenPlayData(p, stories.droid.name, "disposition", action)
	CreatureObject(p):addBankCredits(result[1], true)
	CreatureObject(p):sendSystemMessage("BX-12 case closed. " .. result[1] .. " additional credits deposited.")
	return true
end

return Ring
