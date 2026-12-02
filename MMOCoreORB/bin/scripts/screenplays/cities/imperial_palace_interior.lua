ImperialPalaceInterior = ScreenPlay:new {
	screenplayName = "ImperialPalaceInterior",
	numberOfActs = 1,
}
registerScreenPlay("ImperialPalaceInterior", true)

local building = 37002511
local hall, archives, landing = 37002512, 37002513, 37002515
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

	-- Upper Council lift landing
	sentry = {room=landing, mobile="compnor_security_detail", title="Stormtrooper Guard", x=-63.18, h=306, y=54.18, heading=155},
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
	for _, room in ipairs({hall, archives, landing}) do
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
					if not post.away then AiAgent(p):addObjectFlag(AI_STATIONARY) end
					writeData(prefix .. key, SceneObject(p):getObjectID())
				end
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
	for _, key in ipairs({"runner", "polisher", "retriever"}) do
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
