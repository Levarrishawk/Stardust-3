ChandrilaCivilianLife = ScreenPlay:new {
	numberOfActs = 1,
	screenplayName = "ChandrilaCivilianLife"
}
registerScreenPlay("ChandrilaCivilianLife", true)

-- Each exchange uses the two actors at one post. Lines are {speaker, text, optional gesture, optional pause in ms}.
local groups = {
	tickets = {
		building = 35791472, cell = 35791482, cast = {"chandrila_della", "patron"},
		scenes = {
			{{1, "We're early. You could show me the Silver Sea."},
			 {2, "You said that last time."},
			 {1, "We caught the shuttle."},
			 {2, "We caught a shuttle.", "shake_head_no"}},
			{{2, "How will I know which one is your aunt?"},
			 {1, "She'll ask you how you voted."},
			 {2, "That was half the people on the flight."}}
		}
	},
	pilots = {
		cast = {"imperial_pilot", "imperial_first_lieutenant"},
		scenes = {
			{{1, "Control kept me circling for nine minutes.", "check_wrist_device"},
			 {2, "You lost nine minutes?"},
			 {1, "The fellow in the water did."}},
			{{2, "You're requesting leave for a children's boat race?"},
			 {1, "My daughter's got a boat in it, sir."},
			 {2, "Mine too. You're on the late watch."}}
		}
	},
	basin = {
		cast = {"chandrila_spectator", "chandrila_grandfather"},
		scenes = {
			{{1, "I want the purple one.", "point_forward"},
			 {2, "You know it always comes in last."},
			 {1, "I know. I get to bring everybody home."}},
			{{1, "Grandad, can we go down to the big boats?"},
			 {2, "When your mother's finished her tea."},
			 {1, "You told the droid to keep filling it."}}
		}
	},
	tea = {
		cast = {"chandrila_sovel", "waiter_astromech_greeter"},
		scenes = {
			{{1, "One cup. Two saucers."},
			 {1, "They need something to sail while the glue sets."}},
			{{1, "I've found your teaspoon."},
			 {1, "It's the rudder on the little red one.", "point_forward"}}
		}
	},
	fishing = {
		cast = {"commoner", "commoner_child"},
		scenes = {
			{{2, "You've got a bite!"},
			 {1, "I've got your hat."},
			 {2, "Oh. Don't tell Mum I lost it twice."}},
			{{2, "How big was the one you caught yesterday?"},
			 {1, "Ask me again when I've got both hands free."}}
		}
	},
	garden = {
		cast = {"commoner", "chandrila_meda"},
		scenes = {
			{{1, "Those squalls dug up all my bulbs."},
			 {2, "You put them in upside down."},
			 {1, "How would you know?"},
			 {2, "I put them back."}},
			{{2, "I saved you a place on the garden committee."},
			 {1, "I only came to borrow a rake."},
			 {2, "So did I. Twelve years ago."}}
		}
	},
	audience = {
		cast = {"commoner", "commoner"},
		scenes = {
			{{1, "That's a beautiful impression of the lieutenant."},
			 {2, "He came down here yesterday and asked them to stop."},
			 {1, "Oh, they do that bit too."}},
			{{2, "Is this the same show we saw on the Steps?"},
			 {1, "Same jokes. Different senators."}}
		}
	},
	cantina = {
		building = 35791441, cell = 35791444, cast = {"commoner_tatooine", "commoner_tatooine"},
		scenes = {
			{{1, "I sold every place on my roof for the regatta."},
			 {2, "You can't see the turn from your roof."},
			 {1, "You can see the people who can."}},
			{{2, "Is that the last of the Chandrilan blue?"},
			 {1, "Depends. Are we still splitting the bill?"}}
		}
	},
	theater = {
		building = 35791769, cell = 35791775, cast = {"chandrila_nim", "chandrila_tem"},
		scenes = {
			{{1, "On the short course people can watch from the steps. Who's going to hire my boat?"},
			 {2, "Better. Now say it like it's your crew."}},
			{{1, "But I agree with her."},
			 {2, "Good. Take the other side.", "point_right"},
			 {1, "For how long?"},
			 {2, "Until she starts to worry."}}
		}
	},
	capitol = {
		building = 35791549, cell = 35791552, cast = {"chandrila_cala", "chandrila_bessa"},
		scenes = {
			{{1, "Nayli had the same chance to speak as the rest of us."},
			 {2, "At nine in the morning? Who do you think flies the first shuttle in?"}},
			{{2, "You already paid the deckhands?"},
			 {1, "Half in advance. Same as every year."},
			 {2, "And if the race is shortened?"},
			 {1, "I know what you're about to ask. They keep it."}}
		}
	},

	-- Gladean State Parks, from Nayli Outpost to the northern ranger post.
	rangers = {
		cast = {"chandrila_park_ranger", "chandrila_park_ranger"},
		scenes = {
			{{1, "That walking club spent an hour watching a rock yesterday."},
			 {2, "Did you tell them?"},
			 {1, "I was about to. Then the rock stood up."},
			 {2, "Cairnmog?"},
			 {1, "Biggest one I've seen."}},
			{{2, "Anyone still out on the north trail?"},
			 {1, "Just the survey team.", "check_wrist_device"},
			 {2, "Leave the kettle on, then."}}
		}
	},
	pavilion = {
		cast = {"chandrila_ilo", "noble"},
		scenes = {
			{{1, "My father still has the medal you gave him."},
			 {2, "We'd like to give him another."},
			 {1, "He'd like to see the start."}},
			{{2, "Is the long walk suitable for beginners?"},
			 {1, "It is if you turn around while you still like it."}}
		}
	},
	house = {
		building = 35792085, cell = 35792086, cast = {"chandrila_len", "chandrila_miri"},
		scenes = {
			{{1, "I got the spring back in."},
			 {2, "Try the other end.", nil, 6500},
			 {1, "I'll get the clamps."}},
			{{2, "How many walkers are coming?"},
			 {1, "Twelve. Why?"},
			 {2, "We've got eleven cups and a rather nice vase."}}
		}
	},
	nursery = {
		cast = {"chandrila_keeper", "chandrila_visitor"},
		posts = {{-5304.7, 310.5, 122, "conversation"}, {-5302.8, 309.3, -58, "calm"}},
		scenes = {
			{{2, "How big does a tintolive get?"},
			 {1, "See the one in the holo? The tree with twelve children holding hands around it?", "check_wrist_device"},
			 {2, "Yes."},
			 {1, "That's this one's grandmother."}},
			{{2, "Could you tell me where the gardens start?"},
			 {1, "Where did you land?"},
			 {2, "Nayli."},
			 {1, "You've been in them since you got off the shuttle."}}
		}
	},
	survey = {
		cast = {"chandrila_dena", "chandrila_apprentice"},
		posts = {{-5020.6, 4075.3, 77, "calm"}, {-5018.35, 4075.8, -103, "conversation"}},
		scenes = {
			{{2, "I've counted nine preepnobs in that tree.", "point_right"},
			 {1, "How many have you seen?"},
			 {2, "One."},
			 {1, "Put down one. He's very good."}},
			{{2, "Do you want me to carry the winch back?"},
			 {1, "Leave it rigged till we're both down. I had a very long evening to think about that."}}
		}
	}
}

local zone = "chandrila"
local prefix = "ChandrilaCivilianLife:"
local radius = 16

-- One event chain per listening area. Nearby pairs take turns even with a crowd present.
local areas = {
	port = {"tickets"}, steps = {"basin", "tea", "pilots"}, shore = {"fishing"},
	guilds = {"garden", "audience"}, bar = {"cantina"}, stage = {"theater"}, lobby = {"capitol"},
	nayli = {"rangers", "pavilion", "nursery"}, house = {"house"}, north = {"survey"}
}

-- City spawns retain their own respawn timers. Store IDs across Lua workers, never pointers.
function ChandrilaCivilianLife:bind(key, i, p)
	writeData(prefix .. key .. ":" .. i, p and SceneObject(p):getObjectID() or 0)
end

-- Only the two new pairs belong to this screenplay. Sample the floor outside the structures.
local function staff(key, group)
	if not group.posts then return end
	for i, post in ipairs(group.posts) do
		local id = readData(prefix .. key .. ":" .. i)
		local p = id ~= 0 and getSceneObject(id)
		if not p or SceneObject(p):getZoneName() == "" or
				(SceneObject(p):isAiAgent() and CreatureObject(p):isDead()) then
			local x, y = post[1], post[2]
			local h = getWorldFloor(x, y, zone)
			if h and h > 0 then
				p = spawnMobile(zone, group.cast[i], 0, x, h, y, post[3], 0)
				if p then
					AiAgent(p):addObjectFlag(AI_STATIC)
					CreatureObject(p):setMoodString(post[4])
					ChandrilaCivilianLife:bind(key, i, p)
				end
			end
		end
	end
end

local function actor(key, group, i)
	local id = readData(prefix .. key .. ":" .. i)
	local p = id ~= 0 and getSceneObject(id)
	if p and SceneObject(p):isAiAgent() and SceneObject(p):getZoneName() == zone
			and SceneObject(p):getParentID() == (group.cell or 0)
			and AiAgent(p):getCreatureTemplateName() == group.cast[i]
			and not CreatureObject(p):isDead() and not CreatureObject(p):isIncapacitated()
			and not CreatureObject(p):isInCombat() then
		return p
	end
end

local function perform(key, group, line, step)
	local a, b = actor(key, group, 1), actor(key, group, 2)
	if not a or not b or SceneObject(a):getDistanceTo3d(b) > 7 then return false end
	local speaker = line[1] == 1 and a or b
	local origin = speaker
	if group.cell then
		-- GroundZone collects interior players through the parent building.
		local cell = getSceneObject(group.cell)
		origin = getSceneObject(group.building)
		if not cell or not SceneObject(cell):isCellObject() or SceneObject(cell):getParentID() ~= group.building
				or not origin or not SceneObject(origin):isBuildingObject() or SceneObject(origin):getZoneName() ~= zone then
			return false
		end
	end
	for _, player in ipairs(SceneObject(origin):getPlayersInRange(radius) or {}) do
		if SceneObject(player):getZoneName() == zone and SceneObject(player):getParentID() == (group.cell or 0)
				and not CreatureObject(player):isDead() and SceneObject(speaker):getDistanceTo3d(player) <= radius then
			if line[3] then CreatureObject(speaker):doAnimation(line[3]) end
			if group.cell then
				spatialChatInCell(speaker, line[2], "say")
			else
				spatialChat(speaker, line[2])
			end
			if key == "tea" and step == 1 then SceneObject(b):updateDirection(math.rad(155)) end
			return true
		end
	end
	return false
end

local function schedule(area, run, delay, index, choice, step)
	local args = table.concat({run, area, index or 0, choice or 0, step or 1}, ":")
	createEvent(delay, "ChandrilaCivilianLife", "visit", nil, args)
end

function ChandrilaCivilianLife:visit(_, args)
	local run, area, index, choice, step = args:match("^(%d+):(%a+):(%d+):(%d+):(%d+)$")
	local keys = areas[area]
	if not keys or tonumber(run) ~= readData(prefix .. "run") or not isZoneEnabled(zone) then return end
	index, choice, step = tonumber(index), tonumber(choice), tonumber(step)
	local now = os.time()
	if step == 1 then
		local first = math.random(#keys)
		for n = 0, #keys - 1 do
			local i = (first + n - 1) % #keys + 1
			local key = keys[i]
			local group = groups[key]
			if now >= readData(prefix .. key .. ":next") then
				staff(key, group)
				local last = readData(prefix .. key .. ":last")
				local count = #group.scenes
				local pick = math.random(count)
				if count > 1 and pick == last then pick = pick % count + 1 end
				if perform(key, group, group.scenes[pick][1], 1) then
					writeData(prefix .. key .. ":last", pick)
					writeData(prefix .. key .. ":next", now + math.random(140, 210))
					index, choice = i, pick
					break
				end
			end
		end
		if index == 0 then return schedule(area, run, math.random(7000, 11000)) end
	end

	local key = keys[index]
	local group = groups[key]
	local scene = group and group.scenes[choice]
	if not scene or not scene[step] then return schedule(area, run, 11000) end
	if step > 1 then
		-- Return the droid to the counter even if the listener has walked away.
		if key == "tea" then
			local droid = actor(key, group, 2)
			if droid then SceneObject(droid):updateDirection(math.rad(125)) end
		end
		if not perform(key, group, scene[step], step) then return schedule(area, run, 30000) end
	end
	if scene[step + 1] then
		schedule(area, run, scene[step][4] or math.random(3600, 4600), index, choice, step + 1)
	else
		schedule(area, run, #keys == 1 and 120000 or 30000)
	end
end

function ChandrilaCivilianLife:start()
	if not isZoneEnabled(zone) then return end
	local run = readData(prefix .. "run") + 1
	writeData(prefix .. "run", run)
	local droid = actor("tea", groups.tea, 2)
	if droid then SceneObject(droid):updateDirection(math.rad(125)) end
	for key, group in pairs(groups) do staff(key, group) end
	for area in pairs(areas) do schedule(area, run, math.random(3000, 9000)) end
end
