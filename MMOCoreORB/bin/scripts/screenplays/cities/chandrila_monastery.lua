-- The Trial of Eight borrows individual residents during bouts.
ChandrilaMonastery = ScreenPlay:new {
	numberOfActs = 1,
	screenplayName = "ChandrilaMonastery"
}
registerScreenPlay("ChandrilaMonastery", true)

local zone, prefix = "chandrila", "ChandrilaMonastery:"
local building, hall = 149610301, 149610302
local x, y, warningRadius, guardRadius = 6860, 5734, 120, 60
local novice, master = "combat_unarmed_novice", "combat_unarmed_master"

-- Template suffix, x, height, y, heading, cell. Only hall posts use local coordinates.
local groups = {
	{ -- South gate
		watch = true,
		posts = {
			{"brek", 6856.9, 563.2, 5697.2, 172, 0},
			{"rin", 6863.1, 563.2, 5697.2, -172, 0},
		},
		scenes = {
			{
				{2, "Daro turned back three times on the seventh step. What did you say to him?"},
				{1, "I offered to carry him."},
				{2, "He hates being picked up, Brek."},
				{1, "He made it up the stairs, didn't he?"},
			},
			{
				{1, "Two visitors from Hanna City asked where to buy tickets for the Trial."},
				{2, "What did you tell them?"},
				{1, "I told them only practitioners get past this gate. One asked where to find a trainer."},
			},
			{
				{1, "That apprentice just came up the stairs carrying two packs."},
				{2, "One's his teacher's."},
				{1, "Is she making him carry hers all the way back down, too?"},
				{2, "She carried him up here last winter, Brek. He can manage a pack."},
			},
		},
	},
	{ -- Ridge watch
		watch = true,
		posts = {
			{"kesh", 6821, 562, 5734, -90, 0},
			{"talren", 6899, 562, 5734, 90, 0},
			{"iri", 6860, 562, 5781, 0, 0},
		},
	},
	{ -- Hall watch
		watch = true,
		posts = {
			{"nema", -8.5, 1.92, 24, 121, hall},
		},
	},
	{ -- Practice stones
		posts = {
			{"tovin", 6844, 563.2, 5716, 135, 0},
			{"lille", 6846, 563.2, 5714, -45, 0},
		},
		scenes = {
			{
				{2, "I thought today you'd teach me how to hit someone."},
				{1, "Today I'm teaching you how to get up."},
				{2, "I know how to get up."},
				{1, "Then do it without using that hand."},
			},
			{
				{2, "You told me to watch your hands. I haven't looked away once."},
				{1, "Good. Now take a step back."},
				{2, "You're standing on my sash!"},
				{1, "And when did I put my foot there?"},
			},
			{
				{2, "When I make Master, I want Rellan first."},
				{1, "Have you asked him?"},
				{2, "He'd laugh."},
				{1, "He'd say yes. That's the part that worries me."},
			},
		},
	},
	{ -- Gong steps
		posts = {
			{"talla", 6872, 563.2, 5742, 135, 0},
			{"pog", 6874, 563.2, 5740, -45, 0},
		},
		scenes = {
			{
				{1, "Pog, how many fights does it take to win the Trial?"},
				{2, "Three. Unless you count the climb."},
				{1, "And who won that one?"},
				{2, "The mountain. Daro's still catching his breath."},
			},
			{
				{1, "What's the first thing you check when they step into the ring?"},
				{2, "Both hands. Last spring a fighter tried to hide knucklers under his wraps."},
				{1, "How did you catch him?"},
				{2, "He clapped for the champion. You could hear the metal from here."},
			},
			{
				{2, "Talla, can I sound the gong for the final?"},
				{1, "Show me how you'd strike it."},
				{2, "From the shoulder, like this?"},
				{1, "From the wrist, Pog. I'd like to hear the winner's name."},
			},
		},
	},
	{ -- West gallery
		posts = {
			{"jori", 6835, 563.2, 5736, 18, 0},
			{"tessu", 6836, 563.2, 5739, -162, 0},
		},
		scenes = {
			{
				{2, "Open your hand."},
				{1, "It is open."},
				{2, "Jori. The other one."},
			},
			{
				{2, "Did Rellan ever visit you in the infirmary?"},
				{1, "Every morning for eleven days."},
				{2, "Did you two talk about the final?"},
				{1, "Mostly we argued over how thin he could peel a piece of fruit."},
			},
			{
				{1, "They've put me in the same room as last year."},
				{2, "I asked them to."},
				{1, "Why?"},
				{2, "You can work the latch with your elbow."},
			},
		},
	},
	{ -- East gallery
		posts = {
			{"rellan", 6885, 563.2, 5736, -18, 0},
			{"kee", 6884, 563.2, 5739, 162, 0},
		},
		scenes = {
			{
				{2, "Jori's been working on his left hook. Have you seen it?"},
				{1, "Took one on the chin in practice."},
				{2, "How bad was it?"},
				{1, "I could taste my breakfast again."},
			},
			{
				{2, "How long did you wait outside Jori's room that first morning?"},
				{1, "Long enough for Tessu to bring me a chair."},
				{2, "Who finally let you in?"},
				{1, "Jori. He said he could see my boots under the door."},
			},
			{
				{2, "Rellan, how many times are we going to practice stopping that kick?"},
				{1, "Until I can pull it the moment you open your hand."},
				{2, "You've done it twenty times in a row."},
				{1, "Then you won't mind doing it once more."},
			},
		},
	},
	{ -- West overlook
		posts = {
			{"ama", 6835, 563.2, 5721, 135, 0},
			{"biri", 6837, 563.2, 5719, -45, 0},
		},
		scenes = {
			{
				{1, "Biri, how many bowls did you put out?"},
				{2, "Four. I thought the fighters who lose go home."},
				{1, "If you lost a fight, would you want to walk down this mountain hungry?"},
				{2, "I'll fetch four more."},
			},
			{
				{2, "I came up the whole way without spilling a drop."},
				{1, "Lovely. Where's the other bucket?"},
				{2, "At the spring."},
			},
			{
				{2, "Rellan wants a small knife and two of those yellow fruits."},
				{1, "For Jori?"},
				{2, "How did you know?"},
				{1, "I spent eleven mornings picking peels out of the infirmary sink."},
			},
		},
	},
	{ -- Masters' Hall
		posts = {
			{"veya", 4.5, 1.92, 36, 129, hall},
			{"orren", 7, 1.92, 34, -51, hall},
		},
		scenes = {
			{
				{1, "Orren, who's drawn the last place?"},
				{2, "Whoever takes it will have to fight Daro first."},
				{1, "Good. He likes to go first."},
				{2, "He likes to be done in time for breakfast."},
			},
			{
				{2, "Veya, they keep asking me who I think will win."},
				{1, "Who did you pick last year?"},
				{2, "Jori. I even left room for his name in the book."},
				{1, "Leave a little more room this time."},
			},
			{
				{2, "Should I put the rules up by the door?"},
				{1, "I'll tell each fighter myself."},
				{2, "Even the part about the armor?"},
				{1, "Especially that part. Remember the fellow in the steel boots?"},
				{2, "I remember carrying those boots down the mountain."},
			},
		},
	},
}

-- Independent posts do not take part in the guard rotations or ambient scenes.
-- Keep a distinct post ID for each instructor sharing the profession template.
local independent = {
	{"daro", 6854, 563.2, 5698, 100, 0},
	{"trainer_west", 6834, 563.2, 5730, 84, 0, template = "trainer_unarmed"},
	{"trainer_east", 6884.5, 563.2, 5721, -58, 0, template = "trainer_unarmed"},
	{"trainer_hall", -7, 1.92, 35.5, 133, hall, template = "trainer_unarmed"},
}

local function templateName(post)
	return post.template or "chandrila_monastery_" .. post[1]
end

local function site()
	local b, room = getSceneObject(building), getSceneObject(hall)
	if b and SceneObject(b):isBuildingObject() and SceneObject(b):getZoneName() == zone
			and SceneObject(b):getTemplateObjectPath() == "object/building/chandrila/teras_kasi_monastery.iff"
			and room and SceneObject(room):isCellObject() and SceneObject(room):getParentID() == building then
		return b
	end
end

local function actor(post)
	local id = readData(prefix .. post[1])
	local p = id ~= 0 and getSceneObject(id)
	if p and SceneObject(p):isAiAgent() and SceneObject(p):getZoneName() == zone
			and AiAgent(p):getCreatureTemplateName() == templateName(post)
			and not CreatureObject(p):isDead() then
		return p
	end
end

local function fillPost(post, group)
	if actor(post) or readData(prefix .. "hidden:" .. post[1]) ~= 0 then return end
	local p = spawnMobile(zone, templateName(post), 0, post[2], post[3], post[4], post[5], post[6])
	if not p then return end
	AiAgent(p):addObjectFlag(group and group.watch and AI_STATIONARY or AI_STATIC)
	if group then CreatureObject(p):setMoodString("calm") end
	writeData(prefix .. post[1], SceneObject(p):getObjectID())
end

local function staff()
	for _, post in ipairs(independent) do fillPost(post) end
	for _, group in ipairs(groups) do
		for _, post in ipairs(group.posts) do fillPost(post, group) end
	end
end

function ChandrilaMonastery:restaff()
	if site() then staff() end
end

local function ensureArea()
	local key = prefix .. "area"
	local id = readData(key)
	local p = id ~= 0 and getSceneObject(id)
	if p and SceneObject(p):isActiveArea() and SceneObject(p):getZoneName() == zone then return end
	p = spawnActiveArea(zone, "object/active_area.iff", x, 562, y, warningRadius, 0)
	if p then
		writeData(key, SceneObject(p):getObjectID())
		createObserver(ENTEREDAREA, "ChandrilaMonastery", "onEnter", p)
	end
end

local function present(p)
	if not p or not SceneObject(p):isPlayerCreature() or SceneObject(p):getZoneName() ~= zone then return false end
	local player = CreatureObject(p)
	local ghost = player:getPlayerObject()
	return ghost and PlayerObject(ghost):isOnline() and not player:isDead()
		and not player:isIncapacitated() and not player:isInvisible()
end

local function warn(player)
	if not player:checkCooldownRecovery(prefix .. "warning") then return end
	player:addCooldown(prefix .. "warning", 15000)
	player:addCooldown(prefix .. "grace", 5000)
	player:sendSystemMessage("Only those initiated into the Teras Kasi arts are welcome at this monastery. Turn back now. The monks will attack if you come closer.")
end

function ChandrilaMonastery:onEnter(area, p)
	if area and SceneObject(area):getObjectID() == readData(prefix .. "area") and present(p)
			and not CreatureObject(p):hasSkill(novice) then
		-- Returning from the hall can also re-enter the outdoor active area.
		local visits = "," .. (readStringData(prefix .. "visits") or "") .. ","
		if not visits:find("," .. SceneObject(p):getObjectID() .. ":outsider,", 1, true) then
			warn(CreatureObject(p))
		end
	end
	return 0
end

local function distanceSquared(p, cx, cy)
	local dx, dy = SceneObject(p):getWorldPositionX() - cx, SceneObject(p):getWorldPositionY() - cy
	return dx * dx + dy * dy
end

-- The area gives immediate notice. Also sample visitors from the building to
-- cover logins, direct hall arrivals, mounted players and changes of skill.
-- Keep only the current visit list across Lua workers, never object pointers.
local function visitors(b)
	local previous, current, listeners, intruders = {}, {}, {}, {}
	local old = readStringData(prefix .. "visits") or ""
	for id, status in old:gmatch("(%d+):(%a+)") do previous[id] = status end
	local alert = false
	for _, p in ipairs(SceneObject(b):getPlayersInRange(warningRadius + 2) or {}) do
		if present(p) and distanceSquared(p, x, y) <= warningRadius ^ 2 then
			local player = CreatureObject(p)
			local id = tostring(SceneObject(p):getObjectID())
			local cell = player:isRidingMount() and 0 or SceneObject(p):getParentID()
			local status = previous[id]
			if player:hasSkill(novice) then
				if status ~= "greeted" then status = "initiate" end
				if player:isInCombat() then
					if distanceSquared(p, x, y - 4) <= 12 ^ 2 then alert = true end
				else
					table.insert(listeners, {p = p, cell = cell, id = id, status = status})
				end
			else
				if status ~= "outsider" then warn(player) end
				status = "outsider"
				if (cell == 0 or cell == hall) and distanceSquared(p, x, y) <= guardRadius ^ 2 then
					alert = true
					if player:checkCooldownRecovery(prefix .. "grace") then
						intruders[SceneObject(p):getObjectID()] = {p = p, cell = cell}
					end
				end
			end
			current[id] = status
		end
	end
	if not alert and readData(prefix .. "bout") == 0 then
		for _, guest in ipairs(listeners) do
			if guest.status ~= "greeted" and guest.cell == 0 and distanceSquared(guest.p, x, 5697.2) <= 9 ^ 2
					and (actor(groups[1].posts[1]) or actor(groups[1].posts[2])) then
				local player = CreatureObject(guest.p)
				player:sendSystemMessage(player:hasSkill(master) and "Master. Veya Raan is in the hall."
					or "Welcome, initiate. The west gallery is warm this time of day.")
				current[guest.id] = "greeted"
			end
		end
	end
	local ids = {}
	for id, status in pairs(current) do table.insert(ids, id .. ":" .. status) end
	table.sort(ids)
	local visits = table.concat(ids, ",")
	if visits ~= old then writeStringData(prefix .. "visits", visits) end
	return listeners, intruders, alert, #ids
end

local function canEngage(p, target)
	return SceneObject(p):getParentID() == target.cell and AiAgent(p):validateTarget(target.p)
		and AiAgent(p):checkLineOfSight(target.p)
end

-- The native AI finds the route. A railing can leave the target in sight
-- but unreachable. If the monk stays put beyond striking range for eight
-- seconds, let a different post take the assignment.
local function approaching(p, target, key, now)
	if now < readData(key .. ":check") then return true end
	local mx = math.floor(SceneObject(p):getWorldPositionX())
	local my = math.floor(SceneObject(p):getWorldPositionY())
	if readData(key .. ":check") ~= 0 and SceneObject(p):getDistanceTo3d(target.p) > 5
			and mx == readData(key .. ":x") and my == readData(key .. ":y") then
		return false
	end
	writeData(key .. ":x", mx)
	writeData(key .. ":y", my)
	writeData(key .. ":check", now + 8)
	return true
end

local function standDown(p, key)
	-- Clear just this monk's queue and defenders. Never force peace on a player.
	local ai = AiAgent(p)
	ai:stopWaiting()
	ai:leash(true)
	ai:executeBehavior()
	deleteData(key)
	deleteData(key .. ":check")
	writeData(key .. ":return", 1)
end

local function watch(intruders, now)
	local free = {}
	for _, group in ipairs(groups) do
		if group.watch then
			for _, post in ipairs(group.posts) do
				local key = prefix .. post[1] .. ":target"
				local id = readData(key)
				local p = actor(post)
				if p then
					local ai = AiAgent(p)
					local defender = CreatureObject(p):getMainDefender()
					if id ~= 0 or defender then
						local target = intruders[id]
						if target and defender == target.p and ai:getFollowObject() == target.p
								and not CreatureObject(target.p):hasSkill(novice) and canEngage(p, target)
								and approaching(p, target, key, now) then
							intruders[id] = nil
						else
							standDown(p, key)
						end
					elseif ai:getMovementState() ~= AI_LEASHING and ai:isInRangeOfHome(2) then
						if readData(key .. ":return") ~= 0 then
							SceneObject(p):updateDirection(math.rad(post[5]))
							deleteData(key .. ":return")
						end
						if not CreatureObject(p):isIncapacitated() then
							table.insert(free, {p = p, key = key, cell = post[6]})
						end
					end
				elseif id ~= 0 then
					deleteData(key)
				end
			end
		end
	end

	for id, target in pairs(intruders) do
		local best, distance
		for i, monk in ipairs(free) do
			if monk.cell == target.cell then
				local d = SceneObject(monk.p):getDistanceTo3d(target.p)
				if (not distance or d < distance) and canEngage(monk.p, target) then
					best, distance = i, d
				end
			end
		end
		if best and present(target.p) and not CreatureObject(target.p):hasSkill(novice) then
			local monk = table.remove(free, best)
			local ai, player = AiAgent(monk.p), CreatureObject(target.p)
			ai:stopWaiting()
			ai:setDefender(target.p)
			ai:executeBehavior()
			writeData(monk.key, id)
			deleteData(monk.key .. ":check")
			approaching(monk.p, target, monk.key, now)
			if player:checkCooldownRecovery(prefix .. "challenge") then
				player:addCooldown(prefix .. "challenge", 20000)
				player:sendSystemMessage("You were warned. Leave the grounds.")
			end
		end
	end
end

local function ready(post)
	local p = actor(post)
	if p and SceneObject(p):getParentID() == post[6] and not CreatureObject(p):isInCombat()
			and AiAgent(p):isInRangeOfHome(2) and AiAgent(p):getMovementState() ~= AI_LEASHING then
		return p
	end
end

local function audience(group, guests)
	local a, b = ready(group.posts[1]), ready(group.posts[2])
	if not a or not b then return end
	for _, guest in ipairs(guests) do
		if guest.cell == group.posts[1][6] and SceneObject(a):getDistanceTo3d(guest.p) <= 15
				and SceneObject(b):getDistanceTo3d(guest.p) <= 15 then
			return a, b
		end
	end
end

local function finish(key, index, now)
	for _, post in ipairs(groups[index].posts) do
		local p = ready(post)
		if p then SceneObject(p):updateDirection(math.rad(post[5])) end
	end
	deleteData(key .. "group")
	writeData(key .. "next", now + 120)
end

-- Each channel has one conversation at a time. Check both speakers and
-- listeners again before every line so a departed audience leaves no chatter.
local function converse(cell, guests, quiet, now)
	local key = prefix .. cell .. ":"
	local index = readData(key .. "group")
	if quiet or #guests == 0 then
		if index ~= 0 then finish(key, index, now) end
		return
	end
	if now < readData(key .. "next") then return end

	local a, b, choice, step
	if index == 0 then
		local first = math.random(#groups)
		for n = 0, #groups - 1 do
			local i = (first + n - 1) % #groups + 1
			local group = groups[i]
			if group.scenes and group.posts[1][6] == cell then
				a, b = audience(group, guests)
				if a then
					index, step = i, 1
					local last = prefix .. group.posts[1][1] .. ":last"
					choice = math.random(#group.scenes)
					if choice == readData(last) then choice = choice % #group.scenes + 1 end
					writeData(last, choice)
					writeData(key .. "group", i)
					writeData(key .. "choice", choice)
					SceneObject(a):faceObject(b, true)
					SceneObject(b):faceObject(a, true)
					break
				end
			end
		end
		if not a then return end
	else
		a, b = audience(groups[index], guests)
		if not a then return finish(key, index, now) end
		choice, step = readData(key .. "choice"), readData(key .. "step")
	end
	local line = groups[index].scenes[choice][step]
	if not line then return finish(key, index, now) end
	local speaker = line[1] == 1 and a or b
	if line[2] == "No." then
		CreatureObject(speaker):doAnimation("shake_head_no")
	elseif step == 2 and not line[2]:find("?", 1, true) then
		CreatureObject(speaker):doAnimation("nod_head_yes")
	end
	if cell == hall then
		spatialChatInCell(speaker, line[2], "say")
	else
		spatialChat(speaker, line[2])
	end
	writeData(key .. "step", step + 1)
	writeData(key .. "next", now + math.random(3, 4))
end

function ChandrilaMonastery:tick(_, run)
	if tonumber(run) ~= readData(prefix .. "run") or not isZoneEnabled(zone) then return end
	local b, now = site(), os.time()
	if not b then
		watch({}, now)
		createEvent(30000, self.screenplayName, "tick", nil, run)
		return
	end
	if now >= readData(prefix .. "check") then
		ensureArea()
		staff()
		writeData(prefix .. "check", now + 30)
	end
	local guests, intruders, alert, count = visitors(b)
	watch(intruders, now)
	-- The future tournament can silence the grounds through this flag.
	local quiet = alert or readData(prefix .. "bout") ~= 0
	converse(0, guests, quiet, now)
	converse(hall, guests, quiet, now)
	createEvent(count == 0 and 3000 or 1000, self.screenplayName, "tick", nil, run)
end

function ChandrilaMonastery:start()
	if not isZoneEnabled(zone) then return end
	local run = readData(prefix .. "run") + 1
	writeData(prefix .. "run", run)
	deleteData(prefix .. "check")
	self:tick(nil, tostring(run))
end
