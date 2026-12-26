-- The practice rig and radios are public scenery. All recordings, choices and
-- reports are private to the character using them.
local Field = {}
local zone, prefix = "chandrila", "ChandrilaSecondLift:site:"
local function path(site)
	return "object/tangible/furniture/" .. site.model .. ".iff"
end

local function matches(item, site)
	return item and SceneObject(item):getZoneName() == zone and SceneObject(item):getParentID() == 0
		and SceneObject(item):getTemplateObjectPath() == path(site)
end

function Field.spawn(sites)
	if not isZoneEnabled(zone) then return end
	local missing = false
	for key, site in pairs(sites) do
		if site.model then
			local id = readData(prefix .. key)
			local item = id ~= 0 and getSceneObject(id)
			if not matches(item, site) then
				local h = getWorldFloor(site.x, site.y, zone)
				item = h and h > 0 and spawnSceneObject(zone, path(site), site.x, h, site.y, 0, math.rad(180))
				if matches(item, site) then
					SceneObject(item):setCustomObjectName(site.label)
					SceneObject(item):setObjectMenuComponent("ChandrilaLiftMenu")
					writeData(prefix .. key, SceneObject(item):getObjectID())
				else
					if item then SceneObject(item):destroyObjectFromWorld() end
					missing = true
				end
			end
		end
	end
	if missing then createEvent(60000, "ChandrilaSecondLift", "start", nil, "") end
end

function Field.identify(sites, item, p)
	if not p or not item or not SceneObject(p):isPlayerCreature() or not CreatureObject(p):getPlayerObject()
			or CreatureObject(p):isDead() or CreatureObject(p):isIncapacitated() or CreatureObject(p):isInCombat()
			or SceneObject(p):getZoneName() ~= zone or SceneObject(p):getParentID() ~= 0
			or SceneObject(p):getDistanceTo3d(item) > 6 then return end
	for key, site in pairs(sites) do
		if site.model and readData(prefix .. key) == SceneObject(item):getObjectID() and matches(item, site) then
			return key
		end
	end
end

local backgrounds = {
	artisan = {"crafting_artisan_novice", "crafting_droidengineer_novice"},
	scout = {"outdoors_scout_novice", "outdoors_ranger_novice"},
	medic = {"science_medic_novice", "science_doctor_novice"},
	pilot = {"pilot_neutral_novice", "pilot_imperial_navy_novice", "pilot_rebel_navy_novice"}
}

local function trained(p, role)
	if not role then return true end
	for _, skill in ipairs(backgrounds[role]) do
		if CreatureObject(p):hasSkill(skill) then return true end
	end
	return false
end

local function tell(p, text)
	CreatureObject(p):sendSystemMessage(text)
end

local word = "Kes: Keep the visitor on the line. Ask the guide herself. / Guide: The lamps are side by side. I can see Neri's lift now!"
local tag = "Kes: Tag 12 is a case back at Nayli. The worker signed out 41. / Guide: Two lamps together. / Kes: Position confirmed. North."
local cabin = "Miri: Hold. / Len: Holding. / Passenger: Could you turn me round? / Neri: How's that? / Passenger: I can see the ground. Ready."
local transcript = "[Cabin log] Attendant calls hold. Winch acknowledges. Pilot turns at passenger's request. Passenger confirms ready."

-- Stable action numbers let the selection handler reject an old radial after
-- another action, a profession change or a switch to a different station.
-- Each row is ID, menu text, private feedback, next stage, optional profession.
local drills = {
	fill = {"rig",
		{20, "Fill the vase and run a pickup", "The cradle lands on the chalk cross. Half the water is gone. Replay the three moments at the rig.", "trace"}},
	trace = {"rig",
		{21, "Replay 1 - take the weight", "The winch takes the weight. The water sits exactly on the line. Play the cabin call.", "weigh"},
		{22, "Artisan - overlay motor and cabin traces", "Even motor current. Len turns in the middle of Miri's 'Hold.' The spill starts on that word.", "hold", "artisan"}},
	weigh = {"rig",
		{23, "Replay 2 - open the cabin circuit", "Miri: Hold, I need to... / A motor starts over the rest of her sentence. Play the turn.", "listen"}},
	listen = {"rig",
		{24, "Replay 3 - watch the turn", "The vase tips. Len started the turn before Miri finished giving the instruction.", "hold"}},
	hold = {"rig",
		{25, "Reduce motor speed", "A much slower spill. It still starts on the word 'Hold.'"},
		{26, "Move the landing mark", "The base hits the new cross. Water on the floor, right on the word 'Hold.'"},
		{27, "Give Miri the hold control", "Len: How long was I meant to hold it? / Miri: Long enough for me to tell you why. Run another pickup.", "test"}},
	test = {"rig",
		{28, "Have Len repeat the order, then wait", "Miri: Hold. / Len: Holding. / Miri: Ready now. / The water stays at the mark.", "call"}},
	ring = {"south",
		{30, "Inspect the pavilion lamps", "You can see two lamps looking east. Walk around the shelter and there are four, spread in a wide ring.", "pair"},
		{31, "Scout - sketch the four bearings", "Four lamps, roughly ten meters out on four bearings. A walker facing one way might report only two.", "pair", "scout"}},
	pair = {"north",
		{32, "Inspect the northern lamps", "Same shelter. Two lamps here, side by side at the center, only two meters apart.", "ask"},
		{33, "Scout - compare the field sketch", "One close pair here. Four points on a wide ring at Nayli. The spacing distinguishes the two.", "ask", "scout"}},
	exam = {"north",
		{50, "Start Dena's assessment", "Next weekend. Neri: On the mark. / Miri: Hold. / Len: Holding. / The readout stops. Monitor the cabin.", "release"},
		{51, "Pilot - use Neri's cockpit feed", "The cradle is hidden below the bow. You can see a perfect approach and nothing of Dena's face. Miri calls hold. Len waits.", "release", "pilot"}},
	release = {"north",
		{52, "Take the controls yourself", "Dena: A fine demonstration. Now I need to see them do it. / Pickup reset. Miri: Hold. / Len: Holding. / The readout stops again."},
		{53, "Listen to the cabin", cabin, "sign"},
		{54, "Ask Miri for a report", "Miri: Dena wanted to face the ground. Len waited, Neri turned her and asked if she was ready. She's down.", "sign"},
		{55, "Medic - ask Dena what she needs", "Dena: I'd like to see the ground. / Miri relays the request. Neri turns the cradle and waits for Dena's word.", "sign", "medic"}},
	relay = {"south",
		{60, "Open the duty circuit", "Regatta morning. Visitor: I'm by the pavilion. There are four lamps. She says there are two. / Len: Which one of you needs us? / Visitor: Neither. It's her survey partner. Hang on, I'll put her back on.", "pickup"}},
	pickup = {"south",
		{61, "Pickup - visitor's fix at Nayli", "Len reads it back. / Visitor: You'll be lifting a very surprised Bothan. I'm only passing it on."},
		{62, "Relay - visitor. Pickup - guide's report", "Guide: My partner's stranded on a stalled survey platform by the shelter. / Duty ranger: Relief watch, launch. / Follow the crew's response.", "live"}},
	live = {"south",
		{63, "Follow the relief watch", nil, "flight"}},
	flight = {"south",
		{64, "Listen to the cabin", cabin .. " / Kes: I've got the surveyor back on the ground.", "report"},
		{65, "Read the cabin transcript", transcript .. " Ground observer Kes confirms the surveyor's return.", "report"}},
	report = {"south",
		{66, "Record the returned survey case", "Case accounted for. One passenger outstanding. / Kes: Check my last message."},
		{67, "Record the returned surveyor", "Passenger accounted for. Who confirmed the return?", "witness"}},
	witness = {"south",
		{68, "Confirm with the visitor's call", "The visitor relayed the request. Who saw the passenger come down?"},
		{69, "Confirm with Kes on the ground", "Case closed. Both crew and surveyor are home. Ilo is back from Hanna.", "home"}}
}

-- Both exercises remain open until Kes receives the player's choice.
local function trials(p, site, get, replay)
	if replay == "word" and site ~= "north" then return end
	if site == "freight" then return {
		{40, "Check the freight manifest", "Tag 12 travels with the sample case. Its last reading is the Nayli loading bay.", nil, nil, "freight"}
	} end
	if site == "kit" then return {
		{41, "Read the field kit issue slip", "The surveyor signed out personal tag 41. Compare it with the freight case and the receiver ledger.", nil, nil, "kit"}
	} end
	if site ~= "north" then return end
	local options = {}
	if replay ~= "tag" and get(p, "relayText") ~= "1" then
		table.insert(options, {42, "Play the visitor's report", "Visitor: I think she's near the shuttle. She said 'two lamps together.' I didn't see them myself.", nil, nil, "relayText"})
	elseif replay ~= "tag" then
		table.insert(options, {43, "Relay the visitor's guess about the shuttle", "Kes: Did he see the shuttle or assume it? Ask for her words."})
		table.insert(options, {44, "Relay 'two lamps together' and ask the guide", "Guide: That's right. Both right beside me. / Kes: North. That's a good relay.", "select", nil, "word"})
	end
	if replay == "word" then return options end
	if get(p, "freight") == "1" and get(p, "kit") == "1" then
		table.insert(options, {45, "Ledger - track the moving case, tag 12", "The case is already at Nayli. Which tag did the surveyor sign out?"})
		table.insert(options, {46, "Ledger - compare tag 41 with the trail report", "Tag 41 is at the north shelter. The guide reports a close pair of lamps. / Kes: Good fix.", "select", nil, "tag"})
	else
		table.insert(options, {47, "Read the survey ledger", "Check the freight case and field kit just east of this receiver, then compare both tags here."})
	end
	return options
end

local function options(p, site, get)
	local stage = get(p, "stage")
	if stage == "field" or stage == "select" then return trials(p, site, get) end
	if stage == "done" then
		local method = get(p, "method")
		if get(p, "replay") == "1" then return trials(p, site, get, method) end
		if site ~= "north" then return end
		if method == "word" then
			return {{70, "Replay Pass the Word", "Practice circuit open. Play the visitor's report.", nil, nil, "replay"},
				{71, "Review the other method", tag}}
		end
		return {{72, "Replay Follow the Work Tag", "Practice circuit open. Check the cases east of the receiver.", nil, nil, "replay"},
			{73, "Review the other method", word}}
	end
	local drill = drills[stage]
	if not drill or drill[1] ~= site then return end
	local choices = {}
	for i = 2, #drill do
		local row = drill[i]
		if trained(p, row[5]) then table.insert(choices, row) end
	end
	return choices
end

function Field.menu(p, menu, site, get)
	for _, row in ipairs(options(p, site, get) or {}) do
		LuaObjectMenuResponse(menu):addRadialMenuItem(row[1], 3, row[2])
	end
end

function Field.use(p, site, option, get, put, advance)
	for _, row in ipairs(options(p, site, get) or {}) do
		if row[1] == option then
			if row[6] == "replay" then
				for _, k in ipairs({"relayText", "freight", "kit"}) do put(p, k, "0") end
			end
			if row[4] == "select" and get(p, "stage") == "done" then
				put(p, "replay", "0")
				tell(p, row[3] .. " Practice complete.")
				return
			end
			if row[6] then put(p, row[6], "1") end
			if option == 63 then
				tell(p, get(p, "method") == "word" and word or tag)
			else
				tell(p, row[3])
			end
			if row[4] then advance(p, row[4]) end
			return
		end
	end
end

return Field
