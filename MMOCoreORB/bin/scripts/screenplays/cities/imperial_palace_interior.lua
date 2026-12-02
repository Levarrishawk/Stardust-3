ImperialPalaceInterior = ScreenPlay:new {
	screenplayName = "ImperialPalaceInterior",
	numberOfActs = 1,
}
registerScreenPlay("ImperialPalaceInterior", true)

local building = 37002511
local hall, archives, councilLift, councilChamber = 37002512, 37002513, 37002515, 37002516
local prefix = "ImperialPalaceInterior:"
-- Coordinates and short return routes are local to the named floor.
local posts = {
	-- Great Hall
	chamberlain = {room=hall, mobile="palace_chamberlain", title="Palace Chamberlain", x=-9, h=1.2, y=-183, heading=125},
	protocol = {room=hall, mobile="compnor_duty_staff", title="Protocol Clerk", x=-7.7, h=1.2, y=-185.4, heading=-20},
	envoy = {room=hall, mobile="compnor_visitor", title="Provincial Envoy", x=-10.8, h=1.2, y=-185, heading=155},
	envoyAide = {room=hall, mobile="compnor_visitor", title="Delegation Secretary", x=-6, h=1.2, y=-184.2, heading=-70},
	governorsAide = {room=hall, mobile="compnor_duty_staff", title="Governor's Aide", x=-52, h=0, y=-44, heading=145},
	petitioner = {room=hall, mobile="compnor_visitor", title="Senior Petitioner", x=-50.3, h=0, y=-45.2, heading=-42},
	junior = {room=hall, mobile="compnor_visitor", title="Junior Delegate", x=-50, h=0, y=-46.8, heading=-33},
	secondDelegate = {room=hall, mobile="compnor_visitor", title="District Delegate", x=-52.7, h=0, y=-47.5, heading=22},
	captain = {room=hall, mobile="compnor_duty_staff", title="Imperial Navy Captain", x=-9.7, h=12, y=78, heading=-90},
	lieutenant = {room=hall, mobile="compnor_duty_staff", title="Naval Lieutenant", x=-8.5, h=12, y=79.6, heading=-135},
	shipwright = {room=hall, mobile="compnor_technician", title="Shipyard Representative", x=-7.5, h=12, y=77.4, heading=-57},
	dispatch = {room=hall, mobile="compnor_duty_staff", title="Dispatch Officer", x=128, h=1.2, y=-9.7, heading=38},
	incoming = {room=hall, mobile="compnor_dispatch_courier", title="Records Courier", x=129.3, h=1.2, y=-8.1, heading=-141},
	runner = {room=hall, mobile="compnor_dispatch_courier", title="Palace Courier", x=126.3, h=1.2, y=-8.9, heading=116, away={113.5, -8.9}},
	custodian = {room=hall, mobile="compnor_technician", title="Palace Custodian", x=82.5, h=1.2, y=145, heading=-107},
	polisher = {room=hall, mobile="compnor_concourse_droid", title="Floor Polishing Droid", x=80.6, h=1.2, y=144, heading=0, away={80.6, 150.4}},

	-- South gate and arrivals
	receptionUsher = {room=hall, mobile="compnor_duty_staff", title="Reception Usher", x=7.6, h=1.2, y=-176.4, heading=162, mood="conversation"},
	visitorMother = {room=hall, mobile="compnor_visitor", title="Petitioner's Mother", x=6.2, h=1.2, y=-178.2, heading=81},
	visitorSon = {room=hall, mobile="imperial_senate_grounds_visitor", title="Petitioner's Son", x=8.4, h=1.2, y=-179.2, heading=-13},
	arrivalInterpreter = {room=hall, mobile="palace_archive_droid", title="Gate Interpreter", x=10.2, h=1.2, y=-177.8, heading=-93},
	passClerk = {room=hall, mobile="imperial_senate_grounds_staff", title="Entry Clerk", x=27, h=1.2, y=-163, heading=142},
	sponsor = {room=hall, mobile="compnor_visitor", title="Guild Sponsor", x=29.5, h=1.2, y=-164.2, heading=-94, mood="conversation"},
	sponsorAide = {room=hall, mobile="imperial_senate_grounds_visitor", title="Guild Apprentice", x=27.6, h=1.2, y=-165.7, heading=17},
	gateSteward = {room=hall, mobile="compnor_duty_staff", title="Baggage Steward", x=-34, h=0, y=-153, heading=117},
	valet = {room=hall, mobile="imperial_senate_grounds_visitor", title="Delegation Valet", x=-31.6, h=0, y=-154.2, heading=-63},

	-- South promenade and adjoining courts
	paradeTutor = {room=hall, mobile="compnor_duty_staff", title="Academy Instructor", x=7.5, h=12, y=-103.6, heading=-175},
	cadetOne = {room=hall, mobile="compnor_duty_staff", title="Naval Cadet", x=6.3, h=12, y=-106.2, heading=58},
	cadetTwo = {room=hall, mobile="compnor_duty_staff", title="Signals Cadet", x=8.2, h=12, y=-106.9, heading=-33},
	observer = {room=hall, mobile="palace_scholar", title="Court Correspondent", x=-8.8, h=12, y=-62.2, heading=95},
	illustrator = {room=hall, mobile="imperial_senate_grounds_staff", title="Press Illustrator", x=-6.7, h=12, y=-62.4, heading=-85, mood="conversation"},
	stonemason = {room=hall, mobile="compnor_technician", title="Palace Stonemason", x=-74, h=0, y=-99.1, heading=-103},
	worksForeman = {room=hall, mobile="compnor_duty_staff", title="Survey Foreman", x=-76.8, h=0, y=-98, heading=141},
	surveyor = {room=hall, mobile="palace_scholar", title="Stone Surveyor", x=-76.1, h=0, y=-101.3, heading=14},
	pilot = {room=hall, mobile="imperial_senate_grounds_visitor", title="Relief Pilot", x=53, h=1.2, y=-85, heading=170},
	tradeEnvoy = {room=hall, mobile="compnor_visitor", title="Shipping Guild Envoy", x=55.2, h=1.2, y=-86.5, heading=-79},
	flightClerk = {room=hall, mobile="compnor_duty_staff", title="Flight Clearance Clerk", x=51.4, h=1.2, y=-86.8, heading=69, mood="conversation"},
	southPorter = {room=hall, mobile="compnor_dispatch_courier", title="Palace Post Runner", x=91, h=1.2, y=-142, heading=0, away={91, -129}},

	-- Western court and the Four Sages
	medallist = {room=hall, mobile="compnor_visitor", title="Imperial Medallist", x=-110, h=0, y=-128, heading=-143},
	escort = {room=hall, mobile="compnor_duty_staff", title="Honours Escort", x=-112.4, h=0, y=-128.8, heading=96, mood="conversation"},
	medallistKin = {room=hall, mobile="imperial_senate_grounds_visitor", title="Medallist's Guest", x=-109.8, h=0, y=-130.1, heading=-39},
	artTutor = {room=hall, mobile="palace_scholar", title="Court Historian", x=-83, h=0, y=-33, heading=62},
	artStudent = {room=hall, mobile="imperial_senate_grounds_staff", title="Visiting Art Student", x=-82, h=0, y=-30.9, heading=178},
	attache = {room=hall, mobile="compnor_visitor", title="Cultural Attache", x=-80.8, h=0, y=-33.4, heading=-50},
	claimant = {room=hall, mobile="imperial_senate_grounds_visitor", title="Dockworkers' Representative", x=-42, h=0, y=13.6, heading=156},
	witness = {room=hall, mobile="imperial_senate_grounds_visitor", title="Dock Foreman", x=-39.8, h=0, y=12.1, heading=-88},
	advocate = {room=hall, mobile="imperial_senate_grounds_staff", title="Petitions Advocate", x=-42.3, h=0, y=10.8, heading=34, mood="conversation"},
	mintEngraver = {room=hall, mobile="palace_scholar", title="Mint Engraver", x=-74, h=0, y=92, heading=-61},
	dieCutter = {room=hall, mobile="compnor_technician", title="Apprentice Die Cutter", x=-76.2, h=0, y=93.2, heading=119},
	mintMessenger = {room=hall, mobile="compnor_dispatch_courier", title="Mint Messenger", x=-100, h=0, y=67, heading=-95, away={-112, 66}},
	northFamily = {room=hall, mobile="imperial_senate_grounds_visitor", title="Provincial Visitor", x=-85.1, h=0, y=161, heading=-71},
	northGuide = {room=hall, mobile="imperial_senate_grounds_staff", title="Court Guide", x=-87.4, h=0, y=161.8, heading=109, mood="conversation"},

	-- Central crossing and east court
	petitionMarshal = {room=hall, mobile="compnor_duty_staff", title="Petitions Marshal", x=-7.3, h=1.2, y=8, heading=-149},
	audienceBearer = {room=hall, mobile="imperial_senate_grounds_staff", title="Warrant Bearer", x=-9.7, h=1.2, y=6.5, heading=93},
	audienceWitness = {room=hall, mobile="imperial_senate_grounds_visitor", title="Warrant Witness", x=-7.7, h=1.2, y=4.8, heading=-18},
	treatyEnvoy = {room=hall, mobile="compnor_visitor", title="Treaty Envoy", x=48, h=1.2, y=-23, heading=130},
	treatyInterpreter = {room=hall, mobile="palace_archive_droid", title="Treaty Interpreter", x=51, h=1.2, y=-23.6, heading=-109},
	counsel = {room=hall, mobile="palace_scholar", title="Treaty Counsel", x=49.1, h=1.2, y=-25.9, heading=9, mood="conversation"},
	indexClerk = {room=hall, mobile="imperial_senate_grounds_staff", title="Index Clerk", x=97, h=1.2, y=13, heading=115},
	mapKeeper = {room=hall, mobile="palace_scholar", title="Keeper of Surveys", x=99.4, h=1.2, y=11.9, heading=-65},
	inspector = {room=hall, mobile="compnor_duty_staff", title="Palace Works Inspector", x=87, h=1.2, y=77, heading=76},
	glazier = {room=hall, mobile="compnor_technician", title="Master Glazier", x=89.2, h=1.2, y=79, heading=-169, mood="conversation"},
	apprentice = {room=hall, mobile="compnor_technician", title="Glazier's Apprentice", x=90.5, h=1.2, y=76.4, heading=-56},

	-- North promenade and receiving court
	aideDeCamp = {room=hall, mobile="compnor_duty_staff", title="Aide-de-Camp", x=7.3, h=12, y=57.8, heading=43},
	navalGuest = {room=hall, mobile="compnor_duty_staff", title="Fleet Attache", x=9.1, h=12, y=59.7, heading=-137, mood="conversation"},
	ribbonClerk = {room=hall, mobile="imperial_senate_grounds_staff", title="Investiture Secretary", x=-8.5, h=12, y=108.1, heading=30},
	ensign = {room=hall, mobile="compnor_duty_staff", title="Imperial Ensign", x=-6.6, h=12, y=109.3, heading=-78},
	ensignGuest = {room=hall, mobile="imperial_senate_grounds_visitor", title="Ensign's Guest", x=-7.9, h=12, y=111.2, heading=172},
	wardHost = {room=hall, mobile="compnor_duty_staff", title="Receiving Steward", x=24, h=1.2, y=153, heading=41},
	chaplain = {room=hall, mobile="palace_scholar", title="Memorial Delegate", x=26.4, h=1.2, y=153.6, heading=-69},
	nextOfKin = {room=hall, mobile="compnor_visitor", title="Delegate's Companion", x=24.6, h=1.2, y=155.8, heading=167},
	audienceUsher = {room=hall, mobile="imperial_senate_grounds_staff", title="Audience Usher", x=-8, h=1.2, y=179.5, heading=40},
	northEnvoy = {room=hall, mobile="compnor_visitor", title="Prefect's Emissary", x=-6.1, h=1.2, y=181.8, heading=-140, mood="conversation"},

	-- Lower archive reading bays
	registrar = {room=archives, mobile="compnor_duty_staff", title="Archive Access Registrar", x=161, h=1.2, y=17.4, heading=148},
	researcher = {room=archives, mobile="palace_scholar", title="Authorized Researcher", x=162, h=1.2, y=15.8, heading=-32},
	archivist = {room=archives, mobile="palace_scholar", title="Senior Archivist", x=141.8, h=1.2, y=51, heading=113},
	cataloguer = {room=archives, mobile="palace_scholar", title="Junior Cataloguer", x=144.1, h=1.2, y=50.2, heading=-70},
	archiveDroid = {room=archives, mobile="palace_archive_droid", title="Archive Protocol Droid", x=140, h=1.2, y=50.2, heading=68},
	examiner = {room=archives, mobile="compnor_bureau_staff", title="ISB Records Examiner", x=162.8, h=1.2, y=51.9, heading=-118},
	copyist = {room=archives, mobile="compnor_duty_staff", title="Palace Copyist", x=161, h=1.2, y=50.8, heading=56},
	conservator = {room=archives, mobile="compnor_technician", title="Crystal Conservator", x=141.3, h=1.2, y=107.2, heading=116},
	retriever = {room=archives, mobile="palace_retrieval_droid", title="Archive Retrieval Droid", x=148.4, h=1.2, y=109.1, heading=-90, away={143, 109.1}},
	inquisitor = {room=archives, mobile="palace_archive_inquisitor", title="Imperial Inquisitor", x=144.1, h=1.2, y=106.8, heading=-80},

	-- Chamber side of the High Council doorway
	sentry = {room=councilChamber, mobile="compnor_security_detail", title="Stormtrooper Guard", x=-64.6, h=306.0, y=55.6, heading=11},
}

-- One conversation at a time per room. The runner leaves when the receipt is handed over.
local scenes = {
	{anchor="protocol", lines={
		{"protocol", "Once more, from the title. I'll give you your cue.", "nod_head_once"},
		{"envoy", "Your Excellency, on behalf of the governor and the people of Brentaal..."},
		{"chamberlain", "That was quite clear, Envoy. I'm afraid your audience has been put back until tomorrow.", "check_wrist_device"},
		{"envoyAide", "Shall I keep the flowers in water, then?"},
	}},
	{anchor="governorsAide", lines={
		{"governorsAide", "The delegation from Rendili."},
		{"junior", "That's us.", "nod_head_once"},
		{"petitioner", "Sit easy. That's the shipyards. We're the families.", "shake_head_no"},
		{"secondDelegate", "Same ships. Different list."},
	}},
	{anchor="captain", lines={
		{"captain", "Lieutenant. Down there, by the column. Is that the woman who signed the yard report?"},
		{"lieutenant", "Yes, Captain. She's been waiting since we arrived."},
		{"shipwright", "She laid the keel on every ship in that report."},
		{"captain", "Then bring her up. I'd like her to give the figures herself.", "nod_head_once"},
	}},
	{anchor="dispatch", depart="runner", lines={
		{"incoming", "Sealed folio from the west court. For the keeper of records."},
		{"dispatch", "Seal's intact. Here, impress your cylinder beside mine.", "check_wrist_device"},
		{"runner", "May I take the receipt back now?"},
		{"dispatch", "Yes. Take the short way. He's still waiting.", "nod_head_once"},
	}},
	{anchor="registrar", lines={
		{"researcher", "My reader's pass came this morning. Could I see the flood charts for the lower wards?"},
		{"registrar", "The pass is good. I signed it myself. They took the charts away yesterday."},
		{"researcher", "I live in one of those wards. Who has them now?"},
		{"registrar", "I was hoping the receipt would tell me.", "check_wrist_device"},
	}},
	{anchor="archivist", lines={
		{"cataloguer", "Master, where do the agricultural surveys belong?"},
		{"archivist", "Third bay. Lower shelf."},
		{"cataloguer", "I meant to say 'Archivist.'"},
		{"archivist", "I know what you meant. Third bay.", "nod_head_once"},
	}},
	{anchor="examiner", lines={
		{"copyist", "This copy says the transport was loaned. The other says it was seized."},
		{"examiner", "Which one bears the captain's seal?"},
		{"copyist", "The first. There's a thumbprint on the second."},
		{"examiner", "Copy them both. Leave room for the thumbprint."},
	}},
	{anchor="inquisitor", lines={
		{"inquisitor", "Can you recover the voice on that crystal?"},
		{"conservator", "The first few words. It's a teacher asking a child to start again.", "rub_chin_thoughtful"},
		{"inquisitor", "Did the teacher use the child's name?"},
		{"conservator", "That's where the fracture begins."},
		{"inquisitor", "Take your time. I can wait."},
	}},
	{anchor="receptionUsher", lines={
		{"visitorSon", "Do I bow to the man with the chain?"},
		{"receptionUsher", "He's the locksmith. Bow when I say your mother's name."},
		{"visitorMother", "And let go of my sleeve before you do."},
	}},
	{anchor="paradeTutor", lines={
		{"cadetTwo", "I counted ninety steps from the doors."},
		{"paradeTutor", "Eighty-six. You're shortening your stride when you look up."},
		{"cadetOne", "How are we supposed to see the ceiling, sir?"},
		{"paradeTutor", "On your own time, Cadet."},
	}},
	{anchor="artTutor", lines={
		{"artStudent", "There's a second hem under the robe. See it, there in the stone?"},
		{"artTutor", "Good eye. Stand where the sculptor stood. It disappears."},
		{"attache", "Whoever chose the plinth knew exactly where we'd be standing."},
	}},
	{anchor="treatyEnvoy", lines={
		{"counsel", "Read the last line back to me. Just as the governor wrote it."},
		{"treatyInterpreter", "The harbours are placed in our keeping."},
		{"treatyEnvoy", "Yesterday it was 'in our care.' I'd like the governor to explain the difference."},
	}},
	{anchor="inspector", lines={
		{"glazier", "That high pane has slipped a finger's width since I set it."},
		{"apprentice", "You can see that from down here?"},
		{"glazier", "Look at the stripe of light on the column. It used to miss the brass."},
	}},
	{anchor="ribbonClerk", lines={
		{"ensignGuest", "Turn a little. Your father will want to know how it looked."},
		{"ensign", "They haven't pinned it on yet."},
		{"ribbonClerk", "Here. Let me straighten the collar while we wait."},
	}},
}

local function actor(key)
	local id = readData(prefix .. key)
	if id == 0 then return end
	local p = getSceneObject(id)
	if p and SceneObject(p):isAiAgent() and AiAgent(p):getCreatureTemplateName() == posts[key].mobile
		and not CreatureObject(p):isDead() then return p end
end

local function atPostRoom(p, post)
	return p and SceneObject(p):getParentID() == post.room and SceneObject(p):getZoneName() == "coruscant"
end

local function populate()
	local rooms = {}
	for _, room in ipairs({hall, archives, councilChamber}) do
		local p = getSceneObject(room)
		rooms[room] = p and SceneObject(p):isCellObject() and SceneObject(p):getParentID() == building
	end
	local cast = {}
	for key, post in pairs(posts) do
		if rooms[post.room] then
			local p = actor(key)
			if not p then
				p = spawnMobile("coruscant", post.mobile, 0, post.x, post.h, post.y, post.heading, post.room)
				if p then
					CreatureObject(p):setCustomObjectName(post.title)
					if post.mood then CreatureObject(p):setMoodString(post.mood) end
					if not post.away then AiAgent(p):addObjectFlag(AI_STATIONARY) end
					writeData(prefix .. key, SceneObject(p):getObjectID())
				end
			elseif key == "sentry" and SceneObject(p):getParentID() == councilLift then
				-- A screenplay reload can retain the guard at its former lift post.
				SceneObject(p):teleport(post.x, post.h, post.y, post.room)
				AiAgent(p):setHomeLocation(post.x, post.h, post.y, getSceneObject(post.room))
				SceneObject(p):updateDirection(math.rad(post.heading))
			end
			if atPostRoom(p, post) then cast[key] = p end
		end
	end
	return cast
end

-- Query at the building origin so the ground zone includes occupants of its far wings.
local function visitors()
	local palace = getSceneObject(building)
	if not palace then return {} end
	return SceneObject(palace):getPlayersInRange(32) or {}
end

local function nearby(p, room, audience)
	for _, player in ipairs(audience) do
		if SceneObject(player):getParentID() == room and SceneObject(p):isInRangeWithObject3d(player, 14) then return true end
	end
	return false
end

local function atHome(p, post)
	local dx, dy = SceneObject(p):getPositionX() - post.x, SceneObject(p):getPositionY() - post.y
	return dx * dx + dy * dy <= 2.25
end

local function sendAlong(p, post, outward)
	if not atPostRoom(p, post) or AiAgent(p):getPatrolPointsSize() ~= 0 then return end
	local x, y = post.x, post.y
	if outward then x, y = post.away[1], post.away[2] end
	local agent = AiAgent(p)
	agent:setMovementState(AI_PATROLLING)
	agent:setNextPosition(x, post.h, y, post.room)
	agent:executeBehavior()
end

function ImperialPalaceInterior:speakLine(anchor, args)
	local run, s, n = args:match("^(%d+)/(%d+)/(%d+)$")
	if not run or tonumber(run) ~= readData(prefix .. "run") then return end
	local scene = scenes[tonumber(s)]
	if not scene then return end
	local index = tonumber(n)
	local line = scene.lines[index]
	local post = posts[scene.anchor]
	if not line or not atPostRoom(anchor, post) or SceneObject(anchor):getObjectID() ~= readData(prefix .. scene.anchor)
		or CreatureObject(anchor):isDead() then return end
	local speaker = actor(line[1])
	if not atPostRoom(speaker, post) or not SceneObject(anchor):isInRangeWithObject3d(speaker, 7)
		or not nearby(speaker, post.room, visitors()) then return end
	if line[3] then CreatureObject(speaker):doAnimation(line[3]) end
	spatialChatInCell(speaker, line[2], "say")
	if index < #scene.lines then
		local delay = 1700 + 65 * #line[2]
		createEvent(delay, self.screenplayName, "speakLine", anchor, run .. "/" .. s .. "/" .. (index + 1))
	elseif scene.depart then
		sendAlong(actor(scene.depart), posts[scene.depart], true)
	end
end

function ImperialPalaceInterior:tick(_, run)
	if tonumber(run) ~= readData(prefix .. "run") or not isZoneEnabled("coruscant") then return end
	local cast, audience = populate(), visitors()
	local now = getTimestampMilli()
	for _, key in ipairs({"runner", "polisher", "retriever", "southPorter", "mintMessenger"}) do
		local p, post = cast[key], posts[key]
		if p then
			local home = atHome(p, post)
			if not home or (key ~= "runner" and nearby(p, post.room, audience)) then
				sendAlong(p, post, home)
			end
		end
	end
	if cast.custodian and nearby(cast.custodian, hall, audience) and math.random(3) == 1 then
		CreatureObject(cast.custodian):doAnimation("rub_chin_thoughtful")
	end
	for i, scene in ipairs(scenes) do
		local p, post = cast[scene.anchor], posts[scene.anchor]
		local roomQuiet = prefix .. "quiet:" .. post.room
		local nextScene = prefix .. "next:" .. scene.anchor
		if p and now >= readData(roomQuiet) and now >= readData(nextScene) and nearby(p, post.room, audience) then
			local ready = true
			for _, line in ipairs(scene.lines) do
				local partner = cast[line[1]]
				if not partner or not SceneObject(p):isInRangeWithObject3d(partner, 7) then
					ready = false
					break
				end
			end
			if ready then
				writeData(nextScene, now + math.random(260, 420) * 1000)
				writeData(roomQuiet, now + 45000)
				self:speakLine(p, run .. "/" .. i .. "/1")
			end
		end
	end
	createEvent(15000, self.screenplayName, "tick", nil, run)
end

function ImperialPalaceInterior:start()
	if not isZoneEnabled("coruscant") then return end
	local run = readData(prefix .. "run") + 1
	writeData(prefix .. "run", run)
	self:tick(nil, tostring(run))
end
