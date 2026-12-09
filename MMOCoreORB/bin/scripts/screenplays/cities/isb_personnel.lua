-- Persons No Longer Employed. Loaded by the ISB screenplay so the Captain, Corporal,
-- player login and the evidence menu have a single owner across both cases.
local P = {}
P.route = {"dispatch", "freight", "tower", "cantina", "housing", "receiver", "hq", "hq"}
-- Exterior approach points. These buildings are rotated in the Coruscant snapshot.
P.destinations = {
	dispatch = {"Shift Dispatch - LiMerge release index", 3231, 3182, 0},
	freight = {"Freight Yard - Tebb Ralo", 3147, 3118, 0},
	tower = {"LiMerge Residential Tower - Mara Vennick", 3167, 2466, 0},
	cantina = {"The Last Shift - Vesk Dorrin", 3269, 2628, 0},
	housing = {"Old Company Housing - Condemned Gallery", 3443, 2421, 0},
	receiver = {"Receiver Offices - Rear Ledger Room", 3643, 3134, 0},
}
local ledger = 1493973303
P.posts = {
	ralo = {1493971227, 30, .035, 7.8, -31, "isb_ralo"},
	vennick = {1493980002, -11.6, .035, 11.6, 18, "isb_vennick"},
	dorrin = {1493977000, -6, .035, 7, 78, "isb_dorrin"},
	dask = {1493983004, 14, .035, -1, 56, "isb_dask"},
	release = {1493971225, -11, .035, -4.4, 0, "object/tangible/furniture/all/frn_all_data_terminal_free_s1.iff", 1,
		"LiMerge - Release Index", "Match the six bridge receipts",
		[[SHIFT DISPATCH   /   LIMERGE POWER

T. Voss       Systems          Deceased
E. Kehl       Grid control     Deceased
P. Dena       Containment      Deceased
R. Nall       Power routing    Deceased
V. Isk        Load balancing   In custody
A. Sey        Thermal plant    Pension, year 3

Six different separation dates. All six tool allowances were collected on the same morning.

Released to Tebb Ralo, Foundry Freight Yard.]]},
	agreement = {ledger, 34, .035, -24, 0, "object/tangible/furniture/all/frn_all_data_terminal_free_s1.iff", 6,
		"Receiver - Lot 17", "Recover the retained copy",
		[=[LOT 17   /   RECOVERED FROM ERASE QUEUE

... quarters at the receiving station. Passage for dependents will be arranged separately ...

... no address shall be supplied to Imperial census officers without written consent ...

AUTHORITY   Republic Department of Civil Supply
Warrant 71-C   /   Coronet clearing office
Bearer copy   /   T. VOSS

[Lower portion missing. The port validation reads ACCEPTED, dated the day the Kestrel sailed.]]=]},
}

-- The rear file is shared scenery. A single alarm protects it for everyone in
-- the room. Each investigator still needs Dask's lot number and their own copy.
local guards = {
	{"isb_jacks_collector", 32, -16, 165},
	{"crsc_yard_fault_repair", 35.5, -19, -155},
}
local lock = "ISBService:lot17:"
local function defeated(i) return readData(lock .. "down" .. i) == 1 end

function P.guardDown(_, mob)
	if not mob then return 1 end
	for i in ipairs(guards) do
		if readData(lock .. i) == SceneObject(mob):getObjectID() then
			writeData(lock .. "down" .. i, 1)
			if defeated(1) and defeated(2) then writeData(lock .. "until", os.time() + 180) end
			break
		end
	end
	return 1
end

function P.unlocked()
	return readData(lock .. "until") > os.time()
end

function P.openFile(p, screenplay)
	if P.unlocked() then return true end
	if readData(lock .. "until") > 0 then
		for i in ipairs(guards) do
			writeData(lock .. i, 0)
			writeData(lock .. "down" .. i, 0)
		end
		writeData(lock .. "until", 0)
	end
	local failed = false
	for i, spec in ipairs(guards) do
		local oid = readData(lock .. i)
		local mob = oid ~= 0 and getSceneObject(oid)
		if not defeated(i) and (not mob or CreatureObject(mob):isDead()) then
			mob = spawnMobile("coruscant", spec[1], 0, spec[2], .035, spec[3], spec[4], ledger)
			if mob and SceneObject(mob):getParentID() == ledger then
				writeData(lock .. i, SceneObject(mob):getObjectID())
				createObserver(OBJECTDESTRUCTION, screenplay, "lotGuardDown", mob)
				if i == 2 then CreatureObject(mob):setCustomObjectName("Copper Jacks Salvage Droid") end
			else
				if mob then SceneObject(mob):destroyObjectFromWorld() end
				failed = true
			end
		end
	end
	CreatureObject(p):sendSystemMessage(failed and "The receiver is offline. Try the register again shortly."
		or "Lot 17 is being erased! Defeat the Copper Jacks collector and salvage droid, then reopen the register.")
	return false
end

-- Only these linked screens write progress. The shared handler checks player,
-- invitation, live NPC identity, cell and range before asking this module.
local interviews = {
	ralo = {2, "freightDesk", "freightLead"},
	vennick = {3, "personnelDesk", "personnelLead"},
	dorrin = {4, "sale", "saleLead"},
	dask = {5, "deadMan", "daskLead"},
}
P.actions = { takeCase=true, compareFiles=true, nameWitness=true, sealWitness=true }
for _, row in pairs(interviews) do P.actions[row[3]] = true end

function P.dialogue(role, action, n, credited)
	if role == "partagaz" then
		if n == 0 then
			if action == "takeCase" then return action, 1 end
			return "closed"
		elseif n == 8 then
			if action == "nameWitness" or action == "sealWitness" then return action, 9 end
			return "warrant"
		elseif n == 9 then return "coronetPending" end
		return "pursue"
	elseif role == "meero" then
		if n == 7 then
			if action == "compareFiles" then return action, 8 end
			return credited and "lateShift" or "carbonCopy"
		elseif n == 8 then return "seeCaptain"
		elseif n == 9 then return "crossIndex" end
		return credited and "thanks" or "noted"
	end
	local row = interviews[role]
	if row and n >= row[1] then
		if n > row[1] then return row[3] end
		if action == row[3] then return action, n + 1 end
		return row[2]
	end
	return "restricted"
end
return P

