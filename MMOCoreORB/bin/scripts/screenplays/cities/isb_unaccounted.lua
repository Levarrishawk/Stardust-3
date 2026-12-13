-- The Unaccounted. This is a public site. Only the two defensive details
-- are shared. Orders, the arrest, the sealed roll and transfer are per officer.
local U = {}
U.destinations = {
	resettlement = {"Civil Supply - Talus Resettlement Annex", 776, -3102, 6, "talus"},
	transport = {"ISB - Transfer Officer Senn", 774, -3106, 6, "talus"},
}
U.route = {"resettlement", "resettlement", "resettlement", "resettlement",
	"resettlement", "resettlement", "transport", "hq"}

U.posts = {
	intake = {1494105004, -2, -12, 28, 90, "object/tangible/furniture/all/frn_all_data_terminal_free_s2.iff", 1,
		"Civil Supply - Intake", "Compare the survey plans",
		"ANNEX 3     /     CLOSED BY SURVEY\n\nThe survey stops at the first landing. Someone has added a pencil line through the wall and written 'night shift' beside it.\n\nToday   36 beds made up. 34 suppers. Two late arrivals to be fed on the lower floor.\n\nA live cable runs north from Intake into the power room. Restore the relay there to read the duty board."},
	annexRelay = {1494105005, 35, -12, 31, -90, "object/tangible/furniture/imperial/data_terminal_s1.iff", 2,
		"Annex 3 - Night Relay", "Restore the duty board",
		"JUDICIAL DEPARTMENT     /     WATCH ORDERS\n\nKeep the passage between Intake and the lower registry open for evacuation. No transfer of minors without the adult entered on the household folio. A receiving officer must sign for each family together.\n\nDuty officer   Sergeant Lerr, lower registry.\n\nGo south to Intake. Take the west ramp down to Sergeant Lerr in the lower registry."},
	lerr = {1494105007, 5, -16, 63, 190, "isb_lerr"},
	otta = {1494105008, 53, -16, 77, -80, "isb_otta"},
	vale = {1494105009, -40, -14, 78, 65, "isb_vale"},
	roll = {1494105007, -15, -16, 77, 90, "object/tangible/furniture/imperial/data_terminal_s2.iff", 6,
		"Civil Supply - Central Records", "Seal the central records",
		"SEALED EXHIBIT     /     71-C\n\n799 persons on the movement roll. 34 currently quartered here. Two more expected tonight. The remaining addresses are kept in sealed district packets.\n\nIntake cards, departure slips and original requisitions enclosed. The name of the referring office has been cut away from every card.\n\nAccept the seal and deliver the prisoner and records to Officer Senn outside the entrance."},
	senn = {0, 774, 6, -3106, 38, "isb_senn"},
	fitter = {1494105008, 47, -16, 75, 120, "isb_fitter"},
	mother = {1494105008, 60, -16, 65, 15, "isb_mother"},
	steward = {1494105008, 61, -16, 67, -145, "isb_steward"},
	porter = {1494105008, 71, -16, 74, -85, "isb_porter"},
}
for _, post in pairs(U.posts) do post.planet = "talus" end

-- The shared encounter is opened by the first investigator. A partial spawn
-- retries only the missing post. Stale destruction callbacks cannot free a new watch.
local squads = {
	relay = {cell=1494105005, height=-12, template="isb_annex_sentry", {29, 28, 42}, {29, 34, 138}},
	watch = {cell=1494105007, height=-16, template="isb_judicial_guard", {1, 68, 155}, {7, 69, -155}},
}
local function key(name) return "ISBService:annex:" .. name .. ":" end
local function cleared(name) return readData(key(name) .. "open") > os.time() end
function U.relayOpen() return cleared("relay") end

function U.guardDown(_, mob)
	if not mob then return 1 end
	local oid = SceneObject(mob):getObjectID()
	for name, squad in pairs(squads) do
		local prefix = key(name)
		for i in ipairs(squad) do
			if readData(prefix .. i) == oid then
				writeData(prefix .. i, 0)
				writeData(prefix .. "down" .. i, 1)
				for j in ipairs(squad) do
					if readData(prefix .. "down" .. j) ~= 1 then return 1 end
				end
				writeData(prefix .. "open", os.time() + 180)
				return 1
			end
		end
	end
	return 1
end

local function encounter(name, screenplay)
	if cleared(name) then return true end
	local squad, prefix = squads[name], key(name)
	if readData(prefix .. "open") > 0 then
		for i in ipairs(squad) do writeData(prefix .. "down" .. i, 0) end
		writeData(prefix .. "open", 0)
	end
	local failed = false
	for i, point in ipairs(squad) do
		local oid = readData(prefix .. i)
		local mob = oid ~= 0 and getSceneObject(oid)
		if readData(prefix .. "down" .. i) ~= 1 and (not mob or CreatureObject(mob):isDead()) then
			mob = spawnMobile("talus", squad.template, 0, point[1], squad.height, point[2], point[3], squad.cell)
			if mob and SceneObject(mob):getParentID() == squad.cell and SceneObject(mob):getZoneName() == "talus" then
				writeData(prefix .. i, SceneObject(mob):getObjectID())
				createObserver(OBJECTDESTRUCTION, screenplay, "annexGuardDown", mob)
			else
				if mob then SceneObject(mob):destroyObjectFromWorld() end
				failed = true
			end
		end
	end
	return false, failed
end

function U.startRelay(p, screenplay)
	local open, failed = encounter("relay", screenplay)
	if not open then
		CreatureObject(p):sendSystemMessage(failed and "Relay fault. Try the terminal again to restore the connection."
			or "The old sentries have powered up. Disable both, then reactivate the relay.")
	end
	return open
end

local residents = { fitter="bench", mother="secondPortion", steward="plate", porter="packed" }
U.actions = { acceptAnnex=true, guarantee=true, pressWatch=true,
	findVale=true, detainVale=true, transferVale=true, annexReport=true }

function U.dialogue(role, action, n, response, screenplay)
	if role == "partagaz" then
		if n == 0 then
			if action == "acceptAnnex" then return action, 1 end
			return "talusPending"
		elseif n == 8 then
			if action == "annexReport" then return action, 9 end
			return "accounting"
		elseif n == 9 then return "datesPending" end
		return "annexOrders"
	elseif role == "lerr" and n >= 3 then
		if n > 3 then return response == "assured" and "guarantee" or "watchYield" end
		if response == "contested" or action == "pressWatch" then
			local open, failed = encounter("watch", screenplay)
			if open then return "watchYield", 4, "contested" end
			return failed and "watchRetry" or "pressWatch", nil, "contested"
		end
		if action == "guarantee" then return action, 4, "assured" end
		return "watchOfficer"
	elseif role == "otta" and n >= 4 then
		if n > 4 then return "findVale" end
		if action == "findVale" then return action, 5 end
		return response == "assured" and "keptTogether" or "heardWatch"
	elseif role == "vale" and n >= 5 then
		if n >= 7 then return "inCustody" end
		if n == 6 then return "detainVale" end
		if action == "detainVale" then return action, 6 end
		return "administrator"
	elseif role == "senn" then
		if n > 7 then return "transferVale" end
		if n == 7 then
			if action == "transferVale" then return action, 8 end
			return response == "assured" and "transferPledge" or "transferOrder"
		end
		return "standby"
	elseif residents[role] and n >= 3 then return residents[role] end
	return "restricted"
end
return U
