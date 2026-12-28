local Journal = require("managers.quest.journal")
local case = "BilbousaGuildContracts"
BilbousaGuildContracts = ScreenPlay:new {numberOfActs=1, screenplayName=case}
registerScreenPlay("BilbousaGuildContracts", true)

-- Ordered journal rows. Each step has an ID, heading, site, directions,
-- radial and reply. A second trace option alerts a tracker at the fight.
local stories = {
	ghost = {
		key = "quest/bilbousa_guild_ghost", title = "Guild Contract - The Ghost of Lok",
		pay = 6500, level = 58, tokens = 1,
		description = "Ril Kavos put three rounds through a Guild shuttle. Each came from a different ridge. Find the shooter before the next pilot lands.",
		summary = "The Ghost's nest held the flight plans of six more shuttles. All six pilots made it home.",
		steps = {
			{"trace", "Read the punctures", "freight", "Compare the cargo plate at the west freight scales. The slug that entered last is still hot.", "Trace the hot slug", "The metal carries black grit from a ridge south of Nym's stronghold.", "Trace the cold slug"},
			{"hunt", "Hunt the Ghost of Lok", "ghost", "Fly to Lok. Use the scorched range marker south of Nym's stronghold. Kavos changes firing positions. Keep moving.", "Expose the sniper", "A laser dot climbs your sleeve. Kavos says, 'Pick a hill.'"},
			{"proof", "Match the barrel", "ghost", "Use the range marker to compare the recovered barrel with the hot slug before returning to the Guild.", "Compare the rifling", "Six more flight plans scroll across the scope. Dispatch orders the pilots to change course."},
			{"collect", "Claim the contract", "broker", "Return to Sivra Pell in the lobby of the Bounty Hunter's Guild in Bilbousa on Nal Hutta (-925, 1571). File the proof and collect payment."}
		},
		endings = {}
	},
	widow = {
		key = "quest/bilbousa_guild_widow", title = "Guild Contract - The Spice Widow",
		pay = 5500, level = 55, tokens = 1,
		description = "Sella Vey collects death benefits on missing spice crews. Her mercenaries collect the crews. Start with the last shift she insured.",
		summary = "The surviving crewmen are waiting at the insurance office. The clerk has never had to cancel a death benefit in person.",
		steps = {
			{"trace", "Identify the false claim", "clinic", "Use the casualty reader on the north wall of the bazaar, southeast of the Guild. The missing cook still draws his weekly ration. Check the latest transaction.", "Trace the ration payment", "The cook paid for eleven portions at a camp northwest of town. The entire crew is there.", "Trace the burial fee"},
			{"hunt", "Hunt the Spice Widow", "widow", "Activate the camp payroll northwest of Bilbousa. Break through Vey's hired guns, then take down the Widow.", "Freeze the payroll", "A mercenary checks his balance. 'She said we'd already been paid.'"},
			{"proof", "Void the claims", "widow", "Use the payroll to void the eleven claims and recover Vey's account key.", "Release the crew roster", "Eleven voices answer the roll. One asks if today's a paid holiday."},
			{"collect", "Claim the contract", "broker", "Return to Sivra Pell in the lobby of the Bounty Hunter's Guild in Bilbousa on Nal Hutta (-925, 1571). File the proof and collect payment."}
		},
		endings = {}
	},
	collector = {
		key = "quest/bilbousa_guild_collector", title = "Guild Contract - The Collector",
		pay = 6100, level = 60, tokens = 1,
		description = "Gorrask sends us a tooth every time he bags a hunter. The last one had a hollow filling with a transmitter inside. Pick up the signal.",
		summary = "You returned the trophies to their owners' families. One hollow tooth will stay in the Guild to train new hunters.",
		steps = {
			{"trace", "Find the hollow tooth", "clinic", "Scan the evidence at the casualty reader. A transmitter clicks in pairs. The other noise is a heartbeat.", "Isolate the double click", "A distress code resolves east of Mos Eisley on Tatooine. It belongs to a hunter buried last year.", "Follow the steady pulse"},
			{"hunt", "Hunt the Collector", "collector", "Travel east of Mos Eisley on Tatooine. Wake the trophy transmitter and defeat Gorrask and his stolen tracker.", "Transmit the hunter's call", "Gorrask rattles a string of teeth. 'I kept a space.'"},
			{"proof", "Identify the trophies", "collector", "Use the trophy transmitter to pair the stolen pucks with the Guild's missing hunters.", "Index the pucks", "Twenty names return from the dead. One of the pucks is still recording."},
			{"collect", "Claim the contract", "broker", "Return to Sivra Pell in the lobby of the Bounty Hunter's Guild in Bilbousa on Nal Hutta (-925, 1571). File the proof and collect payment."}
		},
		endings = {}
	},
	surgeon = {
		key = "quest/bilbousa_guild_surgeon", title = "Guild Contract - The Surgeon",
		pay = 5200, level = 56, tokens = 1,
		description = "Dr. Hem changed the faces of six killers. Now his own face changes between sightings. His stolen implant has a pulse of its own.",
		summary = "The implant matched Hem through every disguise. The Guild reopened six cases on the strength of its memory.",
		steps = {
			{"trace", "Find a constant", "clinic", "At the casualty reader, trace the implant that sends one extra pulse every seventh beat. Ignore the face scans.", "Count the seventh beat", "All four patients share one implant. It is moving northeast with the doctor's van.", "Match the portrait"},
			{"hunt", "Hunt the Surgeon", "surgeon", "Use the mobile surgery scanner northeast of town. Follow Hem through his disguises and defeat him.", "Ping the implant", "A man in a clean coat asks which of his patients sent you."},
			{"proof", "Authenticate Hem", "surgeon", "Use the surgery scanner to recover the implant log. A face scan alone will never clear this file.", "Extract the implant log", "The implant names six clients. Hem billed them all for the same face."},
			{"collect", "Claim the contract", "broker", "Return to Sivra Pell in the lobby of the Bounty Hunter's Guild in Bilbousa on Nal Hutta (-925, 1571). File the proof and collect payment."}
		},
		endings = {}
	},
	apostle = {
		key = "quest/bilbousa_guild_apostle", title = "Guild Contract - The Iron Apostle",
		pay = 6800, level = 67, tokens = 1,
		description = "A siege droid calls itself the Iron Apostle. Its attendants rebuild it while it preaches. Silence the little ones first.",
		summary = "You silenced the Apostle's sermons. The attendants' last recorded command was a request for time off.",
		steps = {
			{"trace", "Decode the sermon", "relay", "Use the signal reader near the cantina. A low carrier commands the repair units between spoken verses.", "Read the low carrier", "Two service units answer from the eastern scrap yard. Each one can repair the Apostle.", "Follow the loudspeaker"},
			{"hunt", "Hunt the Iron Apostle", "apostle", "Activate the maintenance altar east of Bilbousa. Defeat the Apostle and both repair units. Each live unit restores the Apostle's health.", "Issue a recall order", "The Apostle answers in three voices. 'Your parts will be put to use.'"},
			{"proof", "Recover the command core", "apostle", "Use the altar to remove the command core before a spare chassis can answer the sermon.", "Disconnect the core", "The next sermon ends halfway through the first word."},
			{"collect", "Claim the contract", "broker", "Return to Sivra Pell in the lobby of the Bounty Hunter's Guild in Bilbousa on Nal Hutta (-925, 1571). File the proof and collect payment."}
		},
		endings = {}
	},
	king = {
		key = "quest/bilbousa_guild_king", title = "Guild Contract - The Swamp King",
		pay = 5900, level = 61, tokens = 1,
		description = "Captain Orek sells safe passage across the marsh. His men sink every boat that pays. Follow the tolls to his camp.",
		summary = "You broke Orek's toll line. The first boat to pass for free carried the families of his missing passengers.",
		steps = {
			{"trace", "Read the toll marks", "freight", "At the west freight scales, check the skiff register. Orek pays for ballast by weight. Empty boats come back heavy.", "Weigh the returning boats", "A heavy skiff drags a chain of stolen engines through the southeast shallows.", "Count outbound passengers"},
			{"hunt", "Hunt the Swamp King", "king", "Ring the toll bell in the southeast marsh camp. Defeat the boarding party and Orek's relief crew.", "Ring for passage", "The pirates call out the price. A second voice asks how deep you can swim."},
			{"proof", "Open the channel", "king", "Use the toll bell to lower the chain. Record the stolen engine numbers as evidence.", "Lower the chain", "The chain goes slack. A queue of skiffs edges into the clear water."},
			{"collect", "Claim the contract", "broker", "Return to Sivra Pell in the lobby of the Bounty Hunter's Guild in Bilbousa on Nal Hutta (-925, 1571). File the proof and collect payment."}
		},
		endings = {}
	},
	witness = {
		key = "quest/bilbousa_guild_witness", title = "Guild Contract - The Last Witness",
		pay = 6200, level = 59, tokens = 1,
		description = "Three hunters carry orders to silence Tavi, the clerk who copied Sorn's dispatch book. Bring Tavi out alive. I leave the destination to you.",
		summary = "Tavi survived the ambush. The choice of who holds the clerk's testimony is in your sealed receipt.",
		steps = {
			{"trace", "Pick out Tavi's signal", "relay", "Use the signal reader near the cantina. Tavi double taps after every word. The smooth transmission is a hunter's lure.", "Trace the double tap", "A frightened voice gives a location south of Bilbousa. Three other receivers click off in turn.", "Take the clean signal"},
			{"hunt", "Defend the witness", "witness", "Answer Tavi's emergency call south of the city. Defeat the competing hunters in both waves. Tavi will stay under cover.", "Call the bluff", "The lead hunter cuts in. 'This one comes with a bonus for silence.'"},
			{"proof", "Choose Tavi's destination", "witness", "Use the emergency channel. Give Tavi to Guild custody or send the witness to the surviving hunters. Both honor the live warrant.", "Authorize Guild protection", "Tavi takes the Guild shuttle. The clerk wants a receipt for every page."},
			{"collect", "Claim the contract", "broker", "Return to Sivra Pell in the lobby of the Bounty Hunter's Guild in Bilbousa on Nal Hutta (-925, 1571). File the proof and collect payment."}
		},
		endings = {
			{"guild", "A guarded deposition", "Tavi entered Guild custody. The original dispatch book is now sealed evidence."},
			{"hunters", "A copy for every hunter", "Tavi left with the surviving hunters. Each took a copy of the testimony."}
		}
	},
	butcher = {
		key = "quest/bilbousa_guild_butcher", title = "Guild Contract - The Butcher of Bilbousa",
		pay = 12000, level = 85, tokens = 2,
		description = "Group bounty. Krail Voss keeps a ward of captured hunters. Bring a crew. His wardens will close the exits and his surgical unit will keep him standing.",
		summary = "The ward is empty. The survivors left Krail's instruments at the Guild with a note asking for them to be melted down.",
		steps = {
			{"trace", "Locate the ward", "relay", "Check the signal reader near the cantina. The ward generator cuts out for a breath every minute. Follow the broken signal.", "Trace the power cuts", "The emergency supply points due north. A patient whispers, 'Don't come alone.'", "Trace the constant hum"},
			{"hunt", "Hunt the Butcher of Bilbousa", "butcher", "Group recommended. Fire the ward alarm north of Bilbousa. Defeat the wardens, then Krail and his crew. The surgical unit repairs Krail.", "Trip the ward alarm", "The doors bolt. Krail asks the wardens to count how many beds he'll need."},
			{"proof", "Unlock the ward", "butcher", "At the ward alarm, release the surviving hunters and seal Krail's operating log for dispatch.", "Override the locks", "One of the freed hunters straightens your collar. 'They'll want a picture of you after this.'"},
			{"collect", "Claim the contract", "broker", "Return to Sivra Pell in the lobby of the Bounty Hunter's Guild in Bilbousa on Nal Hutta (-925, 1571). File the proof and collect payment."}
		},
		endings = {}
	},
}

local terminal = "tangible/furniture/all/frn_all_data_terminal_free_s1"
local console = "tangible/furniture/all/frn_all_technical_console_s02"
local chest = "tangible/furniture/all/frn_all_toolchest_med_s01"
local sites = {
	broker = {x=-925, y=1571, cell=390000049, localX=8, h=2.3, localY=4, angle=-55},
	freight = {x=-944, y=1662, angle=0, model=terminal, label="West Freight Scales - Guild Evidence"},
	clinic = {x=-851, y=1509, angle=180, model=terminal, label="Casualty Reader - Guild Evidence"},
	relay = {x=-660, y=1601, angle=0, model=terminal, label="Guild Signal Reader"},
	ghost = {x=207, y=4530, zone="lok", angle=0, model=console, label="Scorched Range Marker"},
	widow = {x=-975, y=2130, angle=180, model=terminal, label="Camp Payroll"},
	collector = {x=4330, y=-4840, zone="tatooine", angle=330, model=chest, label="Trophy Transmitter"},
	surgeon = {x=-518, y=2110, angle=225, model="tangible/furniture/all/frn_all_technical_console_s01", label="Mobile Surgery Scanner"},
	apostle = {x=-210, y=1660, angle=270, model=terminal, label="Maintenance Altar"},
	king = {x=-362, y=1360, angle=315, model=terminal, label="Toll Bell - Marsh Camp"},
	witness = {x=-510, y=1140, angle=0, model=terminal, label="Emergency Channel - Dispatch"},
	butcher = {x=-770, y=2100, angle=180, model=terminal, label="North Ward Alarm"},
	camp = {x=-369, y=1366, angle=90, model="static/structure/military/bunker_crate_style_01"},
	ballast = {x=-369, y=1361, angle=90, model="static/structure/military/bunker_crate_style_01"}
}

local rewards = {
	rack = {cost=3, path="object/tangible/furniture/gcw/gcw_weapon_rack_01.iff", name="Bilbousa Guild - Warrant Rack"},
	trophy = {cost=6, path="object/tangible/furniture/ep3_rewards/ep3_kash_reward_sordaan_hunting_trophy.iff", name="Bilbousa Guild - Hunter's Trophy"}
}

local function get(p, k) return readScreenPlayData(p, case, k) or "" end
local function put(p, k, v) writeScreenPlayData(p, case, k, tostring(v)) end
local function erase(p, k) deleteScreenPlayData(p, case, k) end
local function number(p, k) return tonumber(get(p, k)) or 0 end
local function oid(obj) return SceneObject(obj):getObjectID() end
local function tell(p, msg) CreatureObject(p):sendSystemMessage(msg) end
local function slot(name) return case .. ":site:" .. name end
local function zone(site) return site.zone or "hutta" end
local function placed(obj, at)
	return obj and SceneObject(obj):getZoneName() == zone(at) and SceneObject(obj):getParentID() == (at.cell or 0)
end
local function present(name)
	local id = readData(slot(name))
	return isZoneEnabled(zone(sites[name])) and id ~= 0 and placed(getSceneObject(id), sites[name])
end
local function spawn(name, at)
	if present(name) then return true end
	local z = zone(at)
	if at.cell then
		local room = getSceneObject(at.cell)
		if not room or not SceneObject(room):isCellObject() or SceneObject(room):getParentID() ~= 390000035
			or SceneObject(room):getZoneName() ~= z then return false end
	end
	local h = at.h or getWorldFloor(at.x, at.y, z)
	if not h then return false end
	local obj
	if name == "broker" then
		obj = spawnMobile(z, "bilbousa_guild_broker", 0, at.localX, h, at.localY, at.angle, at.cell)
	else
		obj = spawnSceneObject(z, "object/" .. at.model .. ".iff", at.x, h, at.y, 0, math.rad(at.angle))
	end
	if not placed(obj, at) then
		if obj then SceneObject(obj):destroyObjectFromWorld() end
		return false
	end
	if at.label then
		SceneObject(obj):setCustomObjectName(at.label)
		SceneObject(obj):setObjectMenuComponent("BilbousaGuildMenu")
	elseif name == "broker" then
		AiAgent(obj):addObjectFlag(AI_STATIC)
	end
	writeData(slot(name), oid(obj))
	return true
end
function BilbousaGuildContracts:start()
	if not isZoneEnabled("hutta") then return end
	local missing = false
	for name, at in pairs(sites) do
		if isZoneEnabled(zone(at)) and not spawn(name, at) then missing = true end
	end
	if missing then createEvent(60000, case, "start", nil, "") end
end

local function near(p, obj, name)
	if not p or not obj or not SceneObject(p):isPlayerCreature() or oid(obj) ~= readData(slot(name)) then return false end
	local actor, at = CreatureObject(p), sites[name]
	return actor:getPlayerObject() and not actor:isDead() and not actor:isIncapacitated() and not actor:isInCombat()
		and isZoneEnabled(zone(at)) and placed(p, at) and placed(obj, at) and SceneObject(p):getDistanceTo3d(obj) <= 6
end

-- All four completed verdicts persist across a respec. Check current
-- mastery separately, including on field actions and group participation.
local greetings = {
	guild = "Zirta sealed dispatch after you brought him Sorn's file. Now I sign every warrant by hand.",
	sealed = "Your copy still names the financier. Mine has a hole where the name should be. I can live with that.",
	blackmail = "The clerk who paid for your silence keeps asking how much you charge for a second year.",
	hunters = "Kessk and Venn sent me their copies. If anyone tries to put your name on a puck again, you'll know first."
}
local function access(p)
	if not CreatureObject(p):hasEffectiveSkill("combat_bountyhunter_master") then return "skill" end
	local ending = BilbousaBlackList and BilbousaBlackList:getCase(p)
	if not greetings[ending] then return "list" end
	return nil, ending
end
local function current(p)
	local job = get(p, "job")
	return stories[job], number(p, "step"), job
end

-- A new run replaces only its own completed mask. On withdrawal restore the
-- last paid receipt for that route, without altering its counter or timer.
local function sync(p, story, step, result, notify)
	local key = story.key
	local rows = #story.steps
	if not Journal.active(p, key) then
		if Journal.done(p, key) then
			if result then return end
			Journal.regrant(p, key, notify)
		else
			Journal.begin(p, key, notify)
		end
	end
	for n = 1, rows + #story.endings do
		local index = n - 1
		local complete = n <= rows and (result or n < step) or n > rows and story.endings[n - rows][1] == result
		if complete then
			if not Journal.taskDone(p, key, index) then Journal.task(p, key, index, "complete", false) end
		elseif not result and n == step then
			if not Journal.taskActive(p, key, index) then Journal.task(p, key, index, "active", notify) end
		elseif Journal.taskActive(p, key, index) or Journal.taskDone(p, key, index) then
			Journal.task(p, key, index, "clear", false)
		end
	end
	if result then Journal.complete(p, key, notify) end
end
local function directions(p, story, step)
	local desc = story.steps[step][4]
	if step == 2 and get(p, "alarm") == "yes" then desc = desc .. " Expect an extra tracker." end
	return desc
end
local function mark(p, story, step, notify)
	local row = story.steps[step]
	local at = sites[row[3]]
	if access(p) or not isZoneEnabled(zone(at)) then Journal.clearWaypoint(p, story.key) return end
	local desc = directions(p, story, step)
	Journal.waypoint(p, story.key, zone(at), at.x, 0, at.y, row[2], desc)
	if notify then tell(p, row[2] .. ". " .. desc) end
end
local function advance(p, step)
	local story = current(p)
	put(p, "step", step)
	sync(p, story, step, nil, true)
	mark(p, story, step, true)
end

function BilbousaGuildContracts:playerLoggedIn(p)
	if not p or not CreatureObject(p):getPlayerObject() then return end
	local story, step, job = current(p)
	for name, other in pairs(stories) do
		local receipt = get(p, "receipt_" .. name)
		if name ~= job and receipt ~= "" then sync(p, other, 0, receipt, false) end
	end
	if not story or not story.steps[step] then return end
	sync(p, story, step, nil, false)
	mark(p, story, step, false)
end

-- Battle tickets are transient. The saved hunt step remains retryable
-- after a restart. A spawn ID keeps old observers and timers isolated.
local waves = {
	ghost={{"ghost"}}, widow={{"gun","gun"},{"widow"}}, collector={{"collector","tracker"}},
	surgeon={{"surgeon"}}, apostle={{"apostle","repair","repair"}},
	king={{"pirate","pirate"},{"king","pirate"}}, witness={{"rival","rival"},{"lead"}},
	butcher={{"warden","warden","warden"},{"butcher","repair","warden"}}
}
local function ticket(owner) return case .. ":hunter:" .. owner end
local function battle(token) return case .. ":hunt:" .. token .. ":" end
local function tag(id) return case .. ":target:" .. id end
local function online(owner)
	local p = getSceneObject(owner)
	local ghost = p and SceneObject(p):isPlayerCreature() and CreatureObject(p):getPlayerObject()
	if ghost and PlayerObject(ghost):isOnline() then return p end
end
local function eligible(p, job, limit)
	if not p or get(p, "job") ~= job or number(p, "step") ~= 2 or access(p) then return false end
	local at, a, o = sites[job], CreatureObject(p), SceneObject(p)
	return placed(p, at) and not a:isDead() and not a:isRidingMount()
		and (o:getWorldPositionX() - at.x)^2 + (o:getWorldPositionY() - at.y)^2 <= limit^2
end
local function enemy(id)
	local o = id ~= 0 and getSceneObject(id)
	if o and SceneObject(o):isAiAgent() and AiAgent(o):getCreatureTemplateName():match("^bilbousa_guild_") then return o end
end
local function clearWave(k)
	for i = 1, readData(k .. "size") do
		local id = readData(k .. "mob" .. i)
		local npc = enemy(id)
		deleteData(tag(id))
		if npc and readData(k .. "down" .. id) == 0 and not CreatureObject(npc):isDead() then
			SceneObject(npc):destroyObjectFromWorld()
		end
		deleteData(k .. "down" .. id)
		deleteData(k .. "mob" .. i)
	end
	deleteData(k .. "size")
end
local function release(k)
	clearWave(k)
	for i = 1, readData(k .. "count") do
		local t = ticket(readData(k .. "player" .. i))
		if readData(t) == readData(k .. "token") then deleteData(t) end
		deleteData(k .. "player" .. i)
	end
	for _, field in ipairs({"token","count","expires","phase","pulse","lost"}) do deleteData(k .. field) end
end
function BilbousaGuildContracts:targetDown(victim, attacker)
	if not victim then return 1 end
	local id = oid(victim)
	local token = readData(tag(id))
	if token == 0 then return 1 end
	local k = battle(token)
	if readData(k .. "token") ~= token or readData(k .. "down" .. id) ~= 0 then return 1 end
	local killer = attacker
	if killer and SceneObject(killer):isCreatureObject() and not SceneObject(killer):isPlayerCreature() then
		killer = CreatureObject(killer):getOwner()
	end
	-- Helpers and their pets may finish a fight, but only registered
	-- hunters with the same active warrant can receive proof.
	if killer and SceneObject(killer):isPlayerCreature() then
		for i = 1, readData(k .. "count") do
			local owner = readData(k .. "player" .. i)
			local p = online(owner)
			if p and readData(ticket(owner)) == token and (owner == oid(killer) or CreatureObject(p):isGroupedWith(killer)) then
				writeData(k .. "down" .. id, 1)
				return 1
			end
		end
	end
	writeData(k .. "lost", 1)
	return 1
end

local offsets = {{12,6},{-9,-6},{5,-12},{-4,13}}
local function deploy(job, phase, hunters, alarm, token)
	local at, team = sites[job], waves[job][phase]
	local actors = {}
	for i = 1, #team + (alarm and 1 or 0) do
		local role = team[i] or "tracker"
		local x, y = at.x + offsets[i][1], at.y + offsets[i][2]
		if job == "ghost" and i == 1 then x = at.x + 28 end
		local h = getWorldFloor(x, y, zone(at))
		local mob = h and spawnMobile(zone(at), "bilbousa_guild_" .. role, 0, x, h, y, 230, 0)
		if not placed(mob, at) then
			if mob then SceneObject(mob):destroyObjectFromWorld() end
			if token then release(battle(token)) end
			for _, p in ipairs(hunters) do tell(p, "Signal lost. Retry at the field marker.") end
			return
		end
		token = token or oid(mob)
		local k = battle(token)
		actors[i] = mob
		writeData(k .. "mob" .. i, oid(mob))
		writeData(k .. "size", i)
	end
	local k = battle(token)
	if phase == 1 then
		writeData(k .. "token", token)
		writeData(k .. "expires", getTimestamp() + 600)
		writeData(k .. "count", #hunters)
		for i, p in ipairs(hunters) do
			writeData(k .. "player" .. i, oid(p))
			writeData(ticket(oid(p)), token)
		end
		createEvent(2000, case, "checkHunt", nil, job .. ":" .. token)
	end
	writeData(k .. "phase", phase)
	writeData(k .. "pulse", 0)
	for _, mob in ipairs(actors) do
		writeData(tag(oid(mob)), token)
		createObserver(OBJECTDESTRUCTION, case, "targetDown", mob)
	end
	for i, mob in ipairs(actors) do AiAgent(mob):setDefender(hunters[1 + (i-1) % #hunters]) end
	for _, p in ipairs(hunters) do
		tell(p, phase == 1 and stories[job].steps[2][6] .. " Stay within 75 m of the marker."
			or "Movement behind you. The second group has arrived.")
	end
end
local function engage(p, job)
	local a = CreatureObject(p)
	if a:isRidingMount() then tell(p, "Dismount before starting the hunt.") return end
	local hunters = {p}
	local alarm = get(p, "alarm") == "yes"
	if a:isGrouped() then
		for i = 0, a:getGroupSize() - 1 do
			local m = a:getGroupMember(i)
			if m and SceneObject(m):isPlayerCreature() and oid(m) ~= oid(p) and online(oid(m))
				and readData(ticket(oid(m))) == 0 and eligible(m, job, 32)
				and not CreatureObject(m):isIncapacitated() and not CreatureObject(m):isInCombat() then
				table.insert(hunters, m)
				if get(m, "alarm") == "yes" then alarm = true end
			end
		end
	end
	deploy(job, 1, hunters, alarm)
end

local nests = {{-26,12},{6,-26},{28,6}}
local faces = {"dressed_mercenary_elite_rod_m","dressed_marooned_pirate_captain_hum_m","dressed_doctor_trainer_moncal_male_01"}
local function tactics(job, k, hunters)
	local beat = readData(k .. "pulse") + 1
	writeData(k .. "pulse", beat)
	if beat % 4 ~= 0 then return end
	local lead = readData(k .. "mob1")
	if readData(k .. "down" .. lead) ~= 0 then return end
	local npc = enemy(lead)
	if not npc then return end
	local turn = ((beat / 4 - 1) % 3) + 1
	if job == "ghost" then
		local at = sites.ghost
		local x, y = at.x + nests[turn][1], at.y + nests[turn][2]
		local h = getWorldFloor(x, y, "lok")
		if h then
			SceneObject(npc):teleport(x, h, y, 0)
			AiAgent(npc):setDefender(hunters[1])
		end
	elseif job == "surgeon" then
		CreatureObject(npc):setAppearance("object/mobile/shared_" .. faces[turn] .. ".iff")
	elseif job == "apostle" or job == "butcher" then
		local team = waves[job][readData(k .. "phase")]
		local units = 0
		for i, role in ipairs(team) do
			if role == "repair" and readData(k .. "down" .. readData(k .. "mob" .. i)) == 0 then units = units + 1 end
		end
		local actor = CreatureObject(npc)
		local now, max = actor:getHAM(0), actor:getMaxHAM(0)
		if units > 0 and now > 0 and now < max then actor:setHAM(0, math.min(max, now + units * 1100)) end
	end
end

function BilbousaGuildContracts:checkHunt(_, args)
	local job, token = args:match("^(%a+):(%d+)$")
	if not waves[job] then return end
	token = tonumber(token)
	local k = battle(token)
	if readData(k .. "token") ~= token then return end
	local lost = getTimestamp() >= readData(k .. "expires") or readData(k .. "lost") == 1
	local won = true
	for i = 1, readData(k .. "size") do
		local id = readData(k .. "mob" .. i)
		if readData(k .. "down" .. id) == 0 then
			won = false
			local npc = enemy(id)
			if not placed(npc, sites[job]) or CreatureObject(npc):isDead() then lost = true end
		end
	end
	local hunters = {}
	for i = 1, readData(k .. "count") do
		local owner = readData(k .. "player" .. i)
		if readData(ticket(owner)) == token then
			local p = online(owner)
			if not lost and eligible(p, job, 75) and not CreatureObject(p):isIncapacitated() then
				table.insert(hunters, p)
			else
				deleteData(ticket(owner))
				if p then tell(p, "Guild trace broken. Return to the field marker to try again.") end
			end
		end
	end
	if #hunters == 0 then release(k) return end
	if won then
		local phase = readData(k .. "phase") + 1
		if not waves[job][phase] then
			release(k)
			for _, p in ipairs(hunters) do advance(p, 3) end
			return
		end
		clearWave(k)
		deploy(job, phase, hunters, false, token)
		if readData(k .. "token") ~= token then return end
	else
		tactics(job, k, hunters)
	end
	createEvent(2000, case, "checkHunt", nil, args)
end

BilbousaGuildMenu = {}
local function options(obj, p)
	if not p or not SceneObject(p):isPlayerCreature() or readData(ticket(oid(p))) ~= 0 then return end
	local story, step, job = current(p)
	local row = story and story.steps[step]
	if not row or not row[5] or not near(p, obj, row[3]) or access(p) then return end
	if step == 1 then
		local correct, noisy = {21, row[5]}, {22, row[7]}
		if story.level % 2 == 0 then return {noisy, correct} end
		return {correct, noisy}
	end
	if step == 2 then return {{23, row[5]}} end
	if job == "witness" then return {{24, row[5]}, {25, "Call Kessk and the surviving hunters"}} end
	return {{24, row[5]}}
end
function BilbousaGuildMenu:fillObjectMenuResponse(obj, menu, p)
	for _, opt in ipairs(options(obj, p) or {}) do LuaObjectMenuResponse(menu):addRadialMenuItem(opt[1], 3, opt[2]) end
end
function BilbousaGuildMenu:handleObjectMenuSelect(obj, p, selection)
	for _, opt in ipairs(options(obj, p) or {}) do
		if selection == opt[1] then
			local story, step, job = current(p)
			local row = story.steps[step]
			if step == 1 then
				if selection == 22 then
					put(p, "alarm", "yes")
					tell(p, "The false lead bounced your ID to a tracker. Dispatch salvaged the location.")
				end
				tell(p, row[6])
				advance(p, 2)
			elseif step == 2 then
				engage(p, job)
			else
				if selection == 25 then
					put(p, "result", "hunters")
					tell(p, "Kessk takes the clerk aboard. Venn is already making copies for the others.")
				else
					put(p, "result", job == "witness" and "guild" or "paid")
					tell(p, row[6])
				end
				advance(p, 4)
			end
			break
		end
	end
	return 0
end

local function delay(p, job)
	return number(p, "due_" .. job) - getTimestamp()
end
local function unavailable(p, job)
	local wait = delay(p, job)
	if wait > 0 then return "Dispatch needs " .. math.ceil(wait / 60) .. " min to clear the next warrant." end
	for _, row in ipairs(stories[job].steps) do
		if not present(row[3]) then
			local z = zone(sites[row[3]])
			if z == "lok" then return "Lok is off the wire. Try a local warrant." end
			if z == "tatooine" then return "No contact with Tatooine. Try a local warrant." end
			return "One of my readers is down. Try another warrant while we repair it."
		end
	end
end
local function accept(p, job)
	put(p, "job", job)
	advance(p, 1)
end
local function clearRun(p, story)
	for _, field in ipairs({"job", "step", "result", "alarm"}) do erase(p, field) end
	Journal.clearWaypoint(p, story.key)
end
local function withdraw(p, story, job)
	clearRun(p, story)
	Journal.abort(p, story.key, false)
	local prior = get(p, "receipt_" .. job)
	if prior ~= "" then sync(p, story, 0, prior, false) end
end
local function settle(p, story, job)
	local result = get(p, "result")
	clearRun(p, story)
	put(p, "receipt_" .. job, result)
	put(p, "due_" .. job, getTimestamp() + 1800)
	put(p, "runs_" .. job, number(p, "runs_" .. job) + 1)
	put(p, "tokens", number(p, "tokens") + story.tokens)
	sync(p, story, 0, result, true)
	CreatureObject(p):addBankCredits(story.pay, true)
	tell(p, story.title .. " complete. " .. story.pay .. " credits deposited. Guild token balance: " .. get(p, "tokens") .. ".")
end

local function redeem(p, reward)
	local balance = number(p, "tokens")
	if balance < reward.cost then return "short" end
	local bag = SceneObject(p):getSlottedObject("inventory")
	if not bag or SceneObject(bag):isContainerFullRecursive() then return "full" end
	local item = giveItem(bag, reward.path, -1)
	if not item then return "full" end
	put(p, "tokens", balance - reward.cost)
	SceneObject(item):setCustomObjectName(reward.name)
	tell(p, reward.name .. " issued. Guild token balance: " .. get(p, "tokens") .. ".")
	return "issued"
end

BilbousaGuildHandler = conv_handler:new {}
local function meeting(p, npc)
	if not near(p, npc, "broker") then return "away" end
	local lock, ending = access(p)
	if lock then return lock end
	local story, step, job = current(p)
	if not story then return "offer", ending end
	if step == #story.steps and get(p, "result") ~= "" then return "pay_" .. job end
	return "working"
end
local function personal(screen, text)
	local copy = LuaConversationScreen(screen):cloneScreen()
	LuaConversationScreen(copy):setCustomDialogText(text)
	return copy
end
local function ledger(p)
	local lines = {}
	for _, job in ipairs({"ghost", "widow", "collector", "surgeon", "apostle", "king", "witness", "butcher"}) do
		local wait = delay(p, job)
		local note = wait > 0 and " (" .. math.ceil(wait / 60) .. " min)" or ""
		table.insert(lines, job .. " " .. number(p, "runs_" .. job) .. note)
	end
	return "Paid warrants and time until renewal. " .. table.concat(lines, ", ") .. "."
end

function BilbousaGuildHandler:getInitialScreen(p, npc, template)
	local page = meeting(p, npc)
	return LuaConversationTemplate(template):getScreen(page)
end
function BilbousaGuildHandler:runScreenHandlers(template, p, npc, selected, screen)
	if not screen then return end
	local function show(name) return LuaConversationTemplate(template):getScreen(name) end
	local page, ending = meeting(p, npc)
	local action = LuaConversationScreen(screen):getScreenID()
	if page == "away" or page == "skill" or page == "list" then return show(page) end
	if action == "later" then return screen end
	if page == "offer" then
		if action == "offer" then return personal(screen, greetings[ending] .. " One warrant at a time.") end
		if action == "pursuit" or action == "siege" then return screen end
		if action == "ledger" then return personal(screen, ledger(p)) end
		if action == "store" then
			return personal(screen, "You've earned " .. number(p, "tokens") .. " unspent Guild tokens. Both pieces are for your home.")
		end
		if rewards[action] then return show(redeem(p, rewards[action])) end
		local job = action:match("^brief_(%a+)$") or action:match("^take_(%a+)$")
		local story = stories[job]
		if not story then return show("away") end
		local blocked = unavailable(p, job)
		if blocked then return personal(show("closed"), blocked) end
		if action == "brief_" .. job then
			return personal(screen, story.description .. " " .. story.pay .. " credits. Guild tokens: " .. story.tokens .. ".")
		end
		accept(p, job)
		return personal(screen, "It's yours. " .. story.steps[1][4])
	end
	local story, step, job = current(p)
	if page == "working" then
		if action == "working" then return personal(screen, story.title .. ". " .. directions(p, story, step)) end
		if action == "remind" then mark(p, story, step, true) return screen end
		if action == "cancel" then return screen end
		if action == "drop" and readData(ticket(oid(p))) == 0 then withdraw(p, story, job) return screen end
	elseif action == page then
		local report = story.summary
		for _, receipt in ipairs(story.endings) do
			if receipt[1] == get(p, "result") then report = receipt[3] end
		end
		return personal(screen, report .. " You earned " .. story.pay .. " credits.")
	elseif action == "cash_" .. job then
		settle(p, story, job)
		return personal(screen, "Paid. Dispatch needs half an hour to renew that warrant. I can show you the others now.")
	end
	return show("away")
end
