local World = require("screenplays.quests.chandrila_rescue_scene")
local Actions = {}

local skills = {
	scout = {"Scout - read the trail", "outdoors_scout_novice", "outdoors_ranger_novice"},
	artisan = {"Artisan - check the sensor", "crafting_artisan_novice", "crafting_droidengineer_novice"},
	medic = {"Medic - take a passenger report", "science_medic_novice", "science_doctor_novice"},
	pilot = {"Pilot - compare approach views", "pilot_neutral_novice", "pilot_imperial_navy_novice", "pilot_rebel_navy_novice"}
}
local function specialist(p, skill)
	for i = 2, #skill do
		if CreatureObject(p):hasSkill(skill[i]) then return true end
	end
	return false
end

local function right(run)
	return run.variant[1] == 1 and "a" or "b"
end

function Actions.target(run)
	local slot = run.task[4]
	if slot == "right" then return right(run) end
	if slot == "either" then return run.index == 5 and "b" or "start" end
	return slot
end

local function tell(p, text)
	CreatureObject(p):sendSystemMessage(text)
end

-- Build the very same list at selection time. A different task, prop or player
-- cannot use a cached response. Action IDs also change between task rows.
function Actions.options(p, run, slot)
	local row, job = run.task, run.job
	local op = row[6]
	local base = 20 + run.step * 7
	local options = {}
	local function add(offset, label, action)
		table.insert(options, {base + offset, label, action})
	end
	local either = row[4] == "either"
	if op == "escort" and slot == "guest" and readData(run.prefix .. "following") == 0 then
		add(2, "Continue walking together", "rejoin")
	elseif either and (slot == "a" or slot == "b") then
		add(0, row[5], slot == "a" and 1 or 2)
	elseif not either and slot == Actions.target(run) then
		if op == "choose" then
			add(0, job.choices[1], 1)
			add(1, job.choices[2], 2)
		elseif op == "ride" then
			add(0, "Mark the pickup for Neri", "fly")
			add(1, "Arrange a walk with the ranger", "walk")
		else
			add(0, row[5], "use")
			if op == "escort" and not World.close(run, p) then
				add(1, "Request a ranger rendezvous here", "meet")
			end
		end
	end
	if op == "choose" and (slot == Actions.target(run) or (either and (slot == "a" or slot == "b"))) then
		add(2, "Read the evidence again", "review")
		add(3, run.method == "word" and "Ask for the witness's words" or "Read the work record", "hint")
		local skill = skills[job.skill]
		if specialist(p, skill) then add(4, skill[1], "skill") end
	end
	return options
end

-- Return true only for an observation or handoff that advances the saved row.
function Actions.act(p, run, action)
	local op, v = run.task[6], run.variant
	if action == "review" then
		tell(p, v[2])
	elseif action == "hint" then
		tell(p, run.method == "word" and v[3] or v[4])
	elseif action == "skill" then
		local skill = run.job.skill
		tell(p, (skill == "scout" or skill == "medic") and v[3] or v[4])
	elseif op == "choose" then
		if action ~= v[1] then
			tell(p, run.job.wrong .. " " .. v[2])
		else
			tell(p, run.index == 5 and "Len: Pickup marked. Keep the marker up until both growers are clear."
				or "The watch confirms your reading. Rendezvous marked.")
			return true
		end
	elseif op == "evidence" then
		tell(p, v[2])
		return true
	elseif action == "rejoin" then
		if World.follow(run, p) then tell(p, "Back together. " .. run.task[3]) end
	elseif op == "follow" then
		if not World.follow(run, p) then return false end
		tell(p, run.index == 1 and "The sketcher marks the fixed landmark and falls in beside you."
			or "The guide joins you. Neri is on her way to the other pair.")
		return true
	elseif op == "escort" then
		if action ~= "meet" and not World.close(run, p) then
			tell(p, "Wait for the walker, or use this post to request a ranger rendezvous.")
			return false
		end
		if action == "meet" then
			World.stop(run)
			tell(p, "Duty ranger: I have your walkers in sight. I'll bring them through.")
		end
		if run.task[1] == "detour" then
			tell(p, "Neri: One guide and a walker aboard. Meet us at the shelter.")
		else
			World.stop(run)
			tell(p, run.index == 1 and "Kes: The sketcher is back. She left a drawing of the rock halfway through a yawn."
				or "Both lists match. Two guides and two sisters are home. The sisters exchange a coat and a very long look.")
		end
		return true
	elseif op == "ride" then
		tell(p, action == "fly" and "Neri brings the rider back. The ghorla is already checking his pockets for a treat."
			or "The ranger walks him back. The rider and his mount cover the last stretch together.")
		return true
	else
		tell(p, op)
		return true
	end
	return false
end

return Actions
