-- Act III, assignment 14. Tarnis Signal Works, on the southern side of Lok's Imperial Outpost.
local E = {}
E.destinations = {}
local function station(key, label)
	E.destinations[key] = {"Tarnis - " .. label, -1909, -3125, 12, "lok"}
end
station("worksIntake", "Intake, foot of entrance ramp")
station("worksStores", "Dock - east door, left at T, first right")
station("worksShop", "East hall, winding shop")
station("worksBench", "North end of east hall, test floor")
station("worksPlant", "Generator room, via lower cross passage")
station("worksOffice", "West gallery, north office")
station("worksFloor", "West gallery, switching floor")
station("worksRoll", "West gallery, south records room")
station("worksCompare", "Records room, return comparator")
E.route = {"worksIntake", "worksStores", "worksShop", "worksBench", "worksPlant",
	"worksOffice", "worksFloor", "worksRoll", "worksCompare", "liaisonOffice"}
E.posts = {
	worksPlate = {1494120005, 7, -12, 35, -90, "object/tangible/furniture/imperial/data_terminal_s1.iff", 1,
		"Tarnis Signal Works - Receiving", "Read the plate beneath the paint",
		"The Imperial stencil comes away on your glove. Faded blue letters underneath read TARNIS SIGNAL WORKS, TRADE FEDERATION LEASE.\n\nCLOSURE INVENTORY     Plant condemned. Line current disconnected. All switch frames sold by weight.\n\nToday's tally     L-9, one insulated tool roll. The ink is still wet.\n\nDELIVERY     Industrial Stores - Loading Dock\nWith the ramp behind you, pass the lockers and turn right. Go between the crates and through the east door. Turn left at the T-junction. Take the first right, 12 m ahead. The dock terminal is straight ahead, just past the three generators on your left."},
	toolCage = {1494120012, 64, -12, 59, -90, "object/tangible/furniture/all/frn_all_data_terminal_free_s2.iff", 2,
		"Industrial Stores - Loading Dock", "Present the L-9 work order",
		"L-9     /     B-417     /     Tool issue\n\nDrawn against a household folio. No travel voucher. The destination field holds a bench number in place of a name.\n\nBench 6, winding shop. Rella Vossek signed out the roll and sent it back unopened. Her refusal is clipped to the receipt. 'No one works live on my floor.'"},
	winder = {1494120011, 61, -12, 82, -80, "isb_vossek"},
	worksBench = {1494120013, 27, -20, 136, 180, "object/tangible/furniture/imperial/data_terminal_s2.iff", 4,
		"Tarnis - Calibration Bench Six", "Run the last acceptance test",
		"A voice counts to five. On six, a little girl laughs. The sound repeats without the hiss of the original recording.\n\nVOICE REPEATER     Series K-28     Serial 061\nLocal test passed. Return received before the test lead was connected.\n\nPower account     Standby plant. Follow the lower cross passage off the east hall to the generator room."},
	worksMeter = {1494120019, -20, -20, 109, 180, "object/tangible/furniture/all/frn_all_data_terminal_free_s1.iff", 5,
		"Standby Plant - Load Recorder", "Recover the overnight load",
		"MAIN SUPPLY     Disconnected five years ago.\nSTANDBY     Running continuously since the following morning.\n\nSix brief peaks every watch. The last one coincides with the laugh on the test copy. The plant is carrying traffic.\n\nReadings countersigned by Arvo Sill, accounts office, north side of the western switching floor."},
	tarnisClerk = {1494120009, -63, -20, 82, 155, "isb_sill"},
	switchFloor = {1494120007, -63, -20, 46, 90, "object/tangible/furniture/all/frn_all_data_terminal_free_s2.iff", 7,
		"Tarnis - Switching Floor", "Recall the contractor's service docket",
		"AFTER HOURS     /     Account L-9\n\nPrivate line rental. No Imperial trunk allocation. Six maintenance retainers, each paid by a different employer. One test recording supplied to every station.\n\nA clerk has pencilled in the fault beside the last three visits. 'Child audible on return.' Pull the service roll in the records room to the south."},
	serviceRoll = {1494120008, -68, -20, 13, 90, "object/tangible/furniture/imperial/data_terminal_s1.iff", 8,
		"Service Records - Maintenance Roll", "Copy the three service entries",
		"K-28     /     Maintenance returns\n\nLok            Serial 061     Voice in     Local return 01\nTalus         Serial 114     Voice in     Local return 02\nCorellia     Serial 203     Voice in     Local return 03\n\nEach receiver was serviced in place on the same day. Each passed the same laugh to the next station. No Imperial exchange billed a connection. Check the return comparator across the room."},
	lineTest = {1494120008, -55, -20, 13, -90, "object/tangible/furniture/all/frn_all_data_terminal_free_s1.iff", 9,
		"Service Records - Return Comparator", "Reconstruct the test circuit",
		"TEST CIRCUIT CLOSED     /     Lok to Talus to Corellia to Lok\n\nThe three copies fit together. A single voice travelled between separately maintained repeaters and arrived back at Bench Six without touching the Imperial exchanges.\n\nSix specialist retainers remain open. The maintenance roll identifies the stations, not the people who travelled to them. Return to Colonel Yularen in Liaison."},
}
for _, post in pairs(E.posts) do post.planet = "lok" end

function E.selectIndex(box)
	box.setPrompt("K-28 / same watch / three separate serials\n\n061 sends to 114. 114 forwards to 203. 203 returns the same voice to 061. No Imperial line charge.\n\nWhat can you certify from the returns?")
	box.add("A single set was shipped between workshops.", "shipment")
	box.add("Three local tests used the same recording.", "localOnly")
	box.add("All six passengers are working on Lok.", "passengers")
	box.add("The three stations carried one private circuit.", "circuit")
	box.setOkButtonText("Certify finding")
	box.setCancelButtonText("Leave")
end
E.errors = {
	shipment = "Three different serials were serviced in place.",
	localOnly = "Each return was received by the next station.",
	passengers = "A retainer gives you a charge account. It places nobody at a bench.",
}

-- Officers share the two disturbances, never their case files. A stale death
-- cannot count against a replacement, and a missing actor can be called again.
local watches = {
	toolCage = {
		{"isb_works_sentry", 58, 58, 80},
		{"isb_works_guard", 69, 60, -105},
	},
	switchFloor = {
		{"isb_works_hire", -56, 49, -120},
		{"isb_works_loyalist", -68, 42, 46},
		{"isb_works_guard", -63, 53, 175},
	},
}
local function key(role) return "ISBService:works:" .. role .. ":" end
function E.open(role)
	return not watches[role] or readData(key(role) .. "open") > os.time()
end
function E.guardDown(_, mob)
	if not mob then return 1 end
	local id = SceneObject(mob):getObjectID()
	for role, crew in pairs(watches) do
		local prefix = key(role)
		for i in ipairs(crew) do
			if readData(prefix .. i) == id then
				writeData(prefix .. i, 0)
				writeData(prefix .. "down" .. i, 1)
				for j in ipairs(crew) do
					if readData(prefix .. "down" .. j) ~= 1 then return 1 end
				end
				writeData(prefix .. "open", os.time() + 180)
				return 1
			end
		end
	end
	return 1
end
function E.access(p, role, screenplay)
	if E.open(role) then return true end
	local prefix, crew, post = key(role), watches[role], E.posts[role]
	if readData(prefix .. "open") > 0 then
		for i in ipairs(crew) do writeData(prefix .. "down" .. i, 0) end
		writeData(prefix .. "open", 0)
	end
	local failed = false
	for i, point in ipairs(crew) do
		local oid = readData(prefix .. i)
		local mob = oid ~= 0 and getSceneObject(oid)
		if readData(prefix .. "down" .. i) ~= 1 and (not mob or CreatureObject(mob):isDead()) then
			mob = spawnMobile("lok", point[1], 0, point[2], post[3], point[3], point[4], post[1])
			if mob and SceneObject(mob):getParentID() == post[1] and SceneObject(mob):getZoneName() == "lok" then
				writeData(prefix .. i, SceneObject(mob):getObjectID())
				createObserver(OBJECTDESTRUCTION, screenplay, "worksGuardDown", mob)
			else
				if mob then SceneObject(mob):destroyObjectFromWorld() end
				failed = true
			end
		end
	end
	CreatureObject(p):sendSystemMessage(failed and "The call circuit failed. Use the terminal again to retry."
		or role == "toolCage" and "The stores alarm has sounded. Defeat the guard and the droid, then reopen the dock terminal."
		or "The contractor's detail is closing the floor. Defeat all three, then reopen the switchboard.")
	return false
end

E.actions = {takeEquipment=true, nameBench=true, recallDocket=true, fileEquipment=true}
function E.dialogue(role, action, n, witness)
	if role == "yularen" then
		if n == 0 and action == "takeEquipment" then return action, 1 end
		if n >= 1 and n < 10 then return "takeEquipment" end
		if n == 10 then
			if action == "fileEquipment" then return action, 11 end
			return witness == "correll" and "correllTime" or "missingBill"
		end
		if n == 11 then return "fileEquipment" end
	elseif role == "winder" then
		if n == 3 then
			if action == "nameBench" then return action, 4 end
			return "liveBench"
		end
		if n > 3 then return "nameBench" end
	elseif role == "tarnisClerk" then
		if n == 6 then
			if action == "recallDocket" then return action, 7 end
			return "nightCurrent"
		end
		if n > 6 then return "recallDocket" end
	end
	return "restricted"
end
return E
