CompnorArcologyInterior = ScreenPlay:new {screenplayName = "CompnorArcologyInterior", numberOfActs = 1}
registerScreenPlay("CompnorArcologyInterior", true)

local building = 1493902000
local prefix = "CompnorArcologyInterior:"
local chairState = SITTINGONCHAIR or 0x80000
local bureau, duty, guard = "compnor_bureau_staff", "compnor_duty_staff", "compnor_security_detail"
local tech, visitor, detainee = "compnor_technician", "compnor_visitor", "compnor_detainee"

-- Cell and chair numbers are offsets from the arcology's snapshot building ID.
-- Standing coordinates are cell-local X/Y. Seated posts read the chair transform at spawn.
local posts = {
	-- Main level
	westSentry = {cell=1, mobile=guard, name="Screening Sentry", x=-4.25, y=18.5, dir=12},
	eastSentry = {cell=1, mobile=guard, name="Screening Sentry", x=4.25, y=18.5, dir=-12},
	credentials = {cell=1, mobile=duty, name="Credentials Clerk", seat=100},
	aide = {cell=1, mobile=visitor, name="Visiting Ministry Aide", x=6.0, y=19.65, dir=-8},
	courier = {cell=2, mobile="compnor_dispatch_courier", name="Dispatch Courier", x=-12.5, y=12.4, dir=0},
	droid = {cell=2, mobile="compnor_concourse_droid", name="MSE Dispatch Droid", x=-21, y=11.1, dir=90},
	imagery = {cell=3, mobile=tech, name="Imagery Analyst", x=-21, y=20.45, dir=-30, idle="check_wrist_device"},
	archivist = {cell=4, mobile=duty, name="Duty Archivist", seat=105},
	records = {cell=4, mobile=duty, name="Manifest Clerk", seat=106},
	operations = {cell=5, mobile=duty, name="Operations Coordinator", seat=108},
	liaison = {cell=6, mobile=duty, name="COMPNOR Liaison Officer", seat=111},
	representative = {cell=6, mobile=visitor, name="Sector Representative", seat=112},
	briefing = {cell=7, mobile=bureau, name="Assembly Briefing Officer", x=-10.5, y=-8, dir=0},
	supervisor = {cell=7, mobile=bureau, name="Sector Supervisor", seat=115},
	observer = {cell=7, mobile=bureau, name="Duty Supervisor", seat=122},
	reviewer = {cell=7, mobile=duty, name="Operations Supervisor", seat=123},
	junior = {cell=8, mobile=duty, name="Junior Sector Analyst", x=6, y=-6.1, dir=0},
	tutor = {cell=8, mobile=bureau, name="Supervising Analyst", seat=124},
	briefingAide = {cell=8, mobile=duty, name="Briefing Aide", seat=129},
	stores = {cell=9, mobile=duty, name="Armory Quartermaster", seat=130},
	trooper = {cell=9, mobile=guard, name="Off-Duty Stormtrooper", x=16.8, y=-10.65, dir=-5},

	-- Command level
	adjutant = {cell=12, mobile=duty, name="Command Adjutant", x=6.4, y=-22.85, dir=-47, idle="check_wrist_device"},
	deputy = {cell=13, mobile="isb_kest", name="Deputy Director Aldren Kest", seat=131},
	traffic = {cell=14, mobile=duty, name="Traffic Watch Operator", seat=136},
	comms = {cell=14, mobile=tech, name="Communications Operator", seat=139},
	plot = {cell=14, mobile=tech, name="Plotting Operator", seat=142},
	relay = {cell=14, mobile=duty, name="Relay Operator", seat=134},
	signals = {cell=14, mobile=tech, name="Signals Specialist", x=3.9, y=-1.85, dir=-130, idle="manipulate_medium"},
	watch = {cell=14, mobile=bureau, name="ISB Watch Officer", x=-9.7, y=-4.25, dir=120},
	sectorDirector = {cell=15, mobile=bureau, name="Sector Director", x=17.65, y=-5.9, dir=-25, idle="rub_chin_thoughtful"},
	director = {cell=16, mobile="isb_presiding", name="ISB Director", seat=147},
	reporting = {cell=16, mobile=bureau, name="Reporting Officer", x=2.65, y=12.15, dir=-45},

	-- Custody level
	landing = {cell=17, mobile=guard, name="Custody Sentry", x=20.8, y=-22.2, dir=40},
	intake = {cell=18, mobile=duty, name="Custody Intake Clerk", seat=150},
	escort = {cell=18, mobile=guard, name="Custody Escort", x=-.65, y=-17.25, dir=-90},
	bunk = {cell=19, mobile=detainee, name="Detained Dockworker", x=-19.0, y=-7.5, dir=90, bunk=true},
	listener = {cell=21, mobile=detainee, name="Detained Cargo Clerk", x=-5.05, y=-11.65, dir=-150},
	interviewer = {cell=23, mobile=bureau, name="ISB Interviewer", seat=151},
	dispatcher = {cell=23, mobile=visitor, name="Freight Dispatcher", seat=152},
	recorder = {cell=23, mobile=duty, name="Recording Clerk", x=10.45, y=-6.5, dir=-112, idle="check_wrist_device"},
}


-- Each room alternates its own brief exchanges. Spoken lines go only to that room.
local conversations = {
	{a="credentials", b="aide", scenes={
		{"Cylinder, please.", "I put it in this pocket so I'd know where it was.", "Take your time. The other pocket, perhaps?"},
		{"Your pass is upside down.", "Oh. I thought the reader had gone dark.", "There you are. Keep it that way up for the return journey."},
	}},
	{a="records", b="archivist", scenes={
		{"Which copy goes upstairs?", "The one with the correction.", "They both have corrections.", "Give me those."},
		{"There's no departure time for Berth Twelve.", "Was there one on the carbon?", "There was. Someone rubbed straight through it."},
	}},
	{a="representative", b="liaison", scenes={
		{"The notice says the quay was empty. There were people there.", "Would you sign 'the quay was cleared'?", "I could sign that. I'd want the time put back in."},
	}},
	{a="briefing", b="supervisor", scenes={
		{"This is Berth Twelve at first light. The lighter is still alongside.", "Who took the image?", "A tug pilot. That's the reflection of his instrument panel.", "Then turn it round. We're looking at it backwards."},
		{"The second tug missed the morning count.", "Missed it, or wasn't counted?", "I'll have the original log here after lunch."},
	}},
	{a="junior", b="tutor", scenes={
		{"The sector figures show a considerable improvement in clearance times.", "How much?", "Eleven minutes per ship.", "Start with that. Again, from the top."},
		{"If everyone will look at the upper left of the display...", "We can see the display. What did you see?", "The same hull number, sir. On two different ships."},
	}},
	{a="stores", b="trooper", scenes={
		{"This lamp came back with a new lens.", "Cracked it on the loading ramp. I paid for the replacement.", "I only needed the number. There. You're square."},
	}},
	{a="traffic", b="watch", scenes={
		{"Berth Twelve is showing clear.", "How long?", "Since six.", "Then whose lights are those?"},
		{"Dispatch sent us the same six seconds again.", "How can you tell?", "Watch the man by the tug. He drops his cap in exactly the same place."},
	}},
	{a="reporting", b="director", scenes={
		{"The port office offers its apologies for the missing hour.", "Did they send the hour?", "No, Director.", "Leave the folder open."},
	}},
	{a="intake", b="escort", scenes={
		{"One watch, one key, two tram tokens. Is that everything?", "There was a third token. It rolled under the tray.", "Thank you. Three."},
	}},
	{a="interviewer", b="dispatcher", scenes={
		{"You've drawn the berth from memory. Where was your desk?", "By the window.", "Mark the window for me."},
		{"What woke you that morning?", "The tug stopped.", "You heard it stop?", "I heard the kettle. Usually you can't hear the kettle."},
	}},
}


local function roomHeight(cell)
	if cell >= 17 then return -7.94 end
	if cell >= 12 then return 8.06 end
	return 0.06
end

local function actor(key)
	local id = readData(prefix .. key)
	if id == 0 then return end
	local p = getSceneObject(id)
	if p and SceneObject(p):isAiAgent() and AiAgent(p):getCreatureTemplateName() == posts[key].mobile
		and not CreatureObject(p):isDead() then
		return p
	end
end

-- GroundZone expands nearby buildings into their occupants. Query from the HQ
-- itself so seats near its perimeter are included, then group visitors by cell.
local function visitorsByCell(hq)
	local visitors = {}
	for _, player in ipairs(SceneObject(hq):getPlayersInRange(64) or {}) do
		local cellID = SceneObject(player):getParentID()
		if cellID > building and cellID <= building + 24 then
			visitors[cellID] = visitors[cellID] or {}
			table.insert(visitors[cellID], player)
		end
	end
	return visitors
end

local function spawnPost(key, post, visitors)
	local cellID = building + post.cell
	local cell = getSceneObject(cellID)
	if not cell or not SceneObject(cell):isCellObject() or SceneObject(cell):getParentID() ~= building then return end
	local x, h, y, dir = post.x, roomHeight(post.cell), post.y, post.dir
	if post.seat then
		local pChair = getSceneObject(building + post.seat)
		if not pChair or SceneObject(pChair):getParentID() ~= cellID then return end
		local chair = SceneObject(pChair)
		for _, player in ipairs(visitors[cellID] or {}) do
			if chair:getDistanceTo3d(player) < .55 then return end
		end
		x, h, y = chair:getPositionX(), chair:getPositionZ(), chair:getPositionY()
		dir = math.deg(chair:getDirectionAngle())
	end
	local p = spawnMobile("coruscant", post.mobile, 0, x, h, y, dir, cellID)
	if not p then return end
	CreatureObject(p):setCustomObjectName(post.name)
	if key == "droid" or key == "courier" then
		AiAgent(p):setMovementState(AI_PATROLLING)
	else
		AiAgent(p):addObjectFlag(AI_STATIONARY)
	end
	if post.seat or post.bunk then CreatureObject(p):setState(chairState) end
	writeData(prefix .. key, SceneObject(p):getObjectID())
	return p
end

-- The courier pauses outside Records. The droid makes its run while the courier waits.
local function concourseTraffic(visitors)
	local courier, droid = actor("courier"), actor("droid")
	local cell = building + posts.courier.cell
	if not courier or not droid or SceneObject(courier):getParentID() ~= cell
		or SceneObject(droid):getParentID() ~= cell or not visitors[cell] then return end
	if AiAgent(courier):getPatrolPointsSize() > 0 or AiAgent(droid):getPatrolPointsSize() > 0 then return end
	local courierTurn = readData(prefix .. "courierTurn") == 1
	local moving, west, east, y = droid, -21, -10.5, posts.droid.y
	if courierTurn then moving, west, east, y = courier, -17.5, -12.5, posts.courier.y end
	local x = SceneObject(moving):getPositionX() < (west + east) / 2 and east or west
	local ai = AiAgent(moving)
	ai:setMovementState(AI_PATROLLING)
	ai:setNextPosition(x, roomHeight(posts.courier.cell), y, cell)
	ai:executeBehavior()
	writeData(prefix .. "courierTurn", courierTurn and 0 or 1)
end

-- The Arcology is public. Leave Kest's desk empty after the raid unless
-- another investigator in the building still needs the interview.
local function postRaid(visitors)
	local finished = false
	for _, occupants in pairs(visitors) do
		for _, p in ipairs(occupants) do
			if readScreenPlayData(p, "ISBService", "centerRecords") == "1" then
				finished = true
			elseif readScreenPlayData(p, "ISBService", "assessmentStage") == "8" then
				return false
			end
		end
	end
	return finished
end

function CompnorArcologyInterior:speakLine(first, args)
	local run, pairID, sceneID, lineID, partnerID = args:match("^(%d+)/(%d+)/(%d+)/(%d+)/(%d+)$")
	if not first or tonumber(run) ~= readData(prefix .. "run") then return end
	local pair = conversations[tonumber(pairID)]
	if not pair then return end
	local cell = building + posts[pair.a].cell
	local second = actor(pair.b)
	local hq = getSceneObject(building)
	if SceneObject(first):getObjectID() ~= readData(prefix .. pair.a) or not second
		or SceneObject(second):getObjectID() ~= tonumber(partnerID)
		or SceneObject(first):getParentID() ~= cell or SceneObject(second):getParentID() ~= cell
		or not hq or not visitorsByCell(hq)[cell] then return end
	if pair.b == "director" and postRaid(visitorsByCell(hq)) then return end
	local scene, i = pair.scenes[tonumber(sceneID)], tonumber(lineID)
	if not scene or not scene[i] then return end
	local speaker = i % 2 == 1 and first or second
	spatialChatInCell(speaker, scene[i], "say")
	if scene[i+1] then
		local pause = math.min(8500, 1900 + 75 * #scene[i])
		createEvent(pause, self.screenplayName, "speakLine", first,
			table.concat({run, pairID, sceneID, i+1, partnerID}, "/"))
	end
end

function CompnorArcologyInterior:shiftTick(_, args)
	if tonumber(args) ~= readData(prefix .. "run") or not isZoneEnabled("coruscant") then return end
	local hq = getSceneObject(building)
	if hq and SceneObject(hq):isBuildingObject() and SceneObject(hq):getZoneName() == "coruscant" then
		local visitors = visitorsByCell(hq)
		local vacant = postRaid(visitors)
		for key, post in pairs(posts) do
			local p = actor(key)
			if key == "deputy" and vacant then
				if p then
					writeData(prefix .. key, 0)
					SceneObject(p):destroyObjectFromWorld()
					p = nil
				end
			elseif not p then
				p = spawnPost(key, post, visitors)
			end
			if p and post.idle and math.random(3) == 1 and visitors[building + post.cell] then
				CreatureObject(p):doAnimation(post.idle)
			end
		end
		concourseTraffic(visitors)
		local now = getTimestampMilli()
		for i, pair in ipairs(conversations) do
			local dueKey = prefix .. "next:" .. pair.a
			local due = readData(dueKey)
			if due == 0 then
				writeData(dueKey, now + i * 3000)
			elseif now >= due then
				local first, second = actor(pair.a), actor(pair.b)
				local cell = building + posts[pair.a].cell
				if first and second and SceneObject(first):getParentID() == cell and SceneObject(second):getParentID() == cell and visitors[cell] then
					local topicKey = prefix .. "topic:" .. pair.a
					local topic = readData(topicKey) % #pair.scenes + 1
					writeData(topicKey, topic)
					writeData(dueKey, now + math.random(200, 370) * 1000)
					self:speakLine(first, table.concat({args, i, topic, 1, SceneObject(second):getObjectID()}, "/"))
				end
			end
		end
	end
	createEvent(20000, self.screenplayName, "shiftTick", nil, args)
end

function CompnorArcologyInterior:start()
	if not isZoneEnabled("coruscant") then return end
	local run = readData(prefix .. "run") + 1
	writeData(prefix .. "run", run)
	self:shiftTick(nil, tostring(run))
end
