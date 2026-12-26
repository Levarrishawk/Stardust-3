-- A separate cast keeps the city's existing patrol, traffic and faction rosters intact.
AlderaCivilianLife = ScreenPlay:new {
	numberOfActs = 1,
	screenplayName = "AlderaCivilianLife"
}
registerScreenPlay("AlderaCivilianLife", true)

-- Actors are {role, display name, X, height, Y, facing, mood}. Indoors these
-- coordinates are local to the cell. Line numbers identify speakers within the group.
local seated = "npc_sitting_chair"
local groups = {
	-- Client-only gardens. Use the level paving, clear of the planted beds,
	-- steps and water. These are world coordinates, not snapshot children.
	springs = {
		cell = 0,
		cast = {
			{"keeper", "Tessa Vael (Fountain Keeper)", 1256.5, 28.407, -1273.6, -31, "conversation"},
			{"technician", "Waterworks Apprentice", 1255.5, 28.407, -1271.9, 149, "neutral"},
			{"envoy", "Orin Pel (Retired Diplomat)", 1245.4, 28.407, -1278.2, 154, "calm"},
			{"delegate", "Jori (Visiting Delegate)", 1246.2, 28.407, -1279.8, -26, "conversation"},
			{"painter", "Landscape Painter", 1246.7, 28.407, -1271.6, 134, "calm"}
		},
		scenes = {
			{{1, "Close your eyes. Which spillway needs cleaning?"},
			 {2, "The one on the left. It's whistling.", "point_left"},
			 {1, "Good. Tomorrow you can leave the scanner at home."}},
			{{4, "Do you miss the receptions, Orin?"},
			 {3, "I still come here every morning and shake hands with half the city.", "greet"},
			 {3, "Only now I can go home when I'm hungry."}},
			{{2, "There's another paintbrush in the filter.", "point_right"},
			 {1, "Set it by the easel. She'll be back for the evening light."}}
		}
	},
	grove = {
		cell = 0,
		cast = {
			{"regular", "Rell (Grove Regular)", 1193.7, 28.457, -1213.4, -12, "happy"},
			{"local", "Off-duty Conductor", 1193.4, 28.457, -1211.9, 169, "conversation"},
			{"student", "Botany Student", 1190.2, 28.457, -1220.3, -126, "calm"},
			{"grower", "Arboretum Gardener", 1189.1, 28.457, -1221.3, 48, "neutral"}
		},
		scenes = {
			{{1, "I saved you the shady end.", "beckon"},
			 {2, "The tram was late."},
			 {1, "You were driving it."}},
			{{3, "All these cuttings came from one tree?", "rub_chin_thoughtful"},
			 {4, "My mother's. She grew it in a cracked teapot on a windowsill."}}
		}
	},
	orrery = {
		cell = 0,
		cast = {
			{"astronomer", "Professor Nira Vey (Astronomer)", 1234.5, 28.334, -1415.9, 52, "conversation"},
			{"student", "First-year Astronomer", 1235, 28.334, -1414.05, 190, "neutral"},
			{"student", "Observatory Fellow", 1236.9, 28.334, -1413.2, -143, "calm"},
			{"artisan", "Instrument Maker", 1238.5, 28.334, -1413.7, -131, "neutral"},
			{"local", "Visiting Scholar", 1239.7, 28.334, -1415.2, -96, "entertained"}
		},
		scenes = {
			{{2, "Professor, the inner ring is going the wrong way."},
			 {1, "Walk around to the other side. Now which way is it going?", "point_right"}},
			{{1, "How long until the moon passes us again?"},
			 {3, "Eighty seconds.", "check_wrist_device"},
			 {1, "Excellent. This time, try it without the chronometer."}},
			{{5, "How did you get the ring so quiet?"},
			 {4, "I let the students who built it sit through a whole lecture beside it."}}
		}
	},
	flight = {
		cell = 0,
		cast = {{"handler", "Sela Tor (Retired Thranta Handler)", 1118, 28, -1160, 18, "neutral"}}
	},
	summit = {
		cell = 0,
		cast = {{"child", "Lio (Young Pilgrim)", 2328, false, -1320, -120, "neutral"}}
	},
	firstSnow = {
		cell = 0,
		cast = {
			{"holographer", "Den Varo (Street Holographer)", 1119, 27.6, -1346, 141, "neutral"},
			{"visitor", "Vina (Visitor from the Lake District)", 1120.4, 27.6, -1347.7, -40, "happy"},
			{"pilgrim", "Pava Renn (Elder Pilgrim)", 1115, 27.6, -1345, 105, "calm"}
		},
		scenes = {
			{{1, "Half a step to your left. Hold it there.", "point_left"},
			 {2, "Can you see the whole fountain?"},
			 {1, "I can see First Snow sitting right in the palm of your hand."}},
			{{2, "Could I have another copy for my father?", "check_wrist_device"},
			 {1, "Of course. He still makes those little silver globes, doesn't he?"}}
		}
	},
	garage = {
		cell = 0,
		cast = {
			{"mechanic", "Pell Runo (Windward Mechanic)", 867.8, 28, -1600.5, 83, "neutral"},
			{"local", "Speeder Owner", 869.4, 28, -1600.3, -97, "npc_worried"},
			{"labdroid", "B4-N (University Lab Droid)", 867.2, 28, -1602.4, 24, "neutral"}
		},
		scenes = {
			{{2, "It only rattles on the way to the palace."},
			 {1, "Is that when you put the good dishes in the back?", "rub_chin_thoughtful"}},
			{{1, "Your repulsorlift's fine. I found the noise.", "check_wrist_device"},
			 {2, "How much?"},
			 {1, "You're up three credits. They were in the vent."}}
		}
	},
	-- North campus studies the sky. The south campus builds the instruments.
	northFoyer = {
		building = 610000110, cell = 610000111,
		cast = {
			{"student", "Observatory Guide", 5.5, 2.5, 13.85, 90, "conversation"},
			{"student", "Exchange Student", 7.25, 2.5, 13.85, -90, "happy"}
		},
		scenes = {
			{{1, "You're looking for Professor Vey? She's taken the class outside again.", "point_left"},
			 {2, "The orrery?"},
			 {1, "Unless the pastry cart got there first."}},
			{{2, "Where do we meet for the night survey?"},
			 {1, "Whisper Grove. Bring gloves. Those metal cases get cold."}}
		}
	},
	northSeminar = {
		building = 610000110, cell = 610000114,
		cast = {
			{"historian", "Lecturer in Alderaanian History", -3.12, 1.133, -3.26, 180, "conversation"},
			{"student", "History Student", -3.923, 1.133, -5.967, 21, seated},
			{"archivist", "Student Archivist", -2.131, 1.133, -5.997, 0, seated},
			{"local", "Visiting Naturalist", 6.416, 1.133, 2.89, -117, seated},
			{"student", "Field Assistant", 4.68, 1.133, 1.08, 44, "calm"}
		},
		scenes = {
			{{1, "Who drew the earliest reliable maps of the passes?", "rub_chin_thoughtful"},
			 {3, "The survey office?"},
			 {1, "The nerf herders. The office copied them."}},
			{{5, "I counted twenty thrantas above the ridge."},
			 {4, "Did you count the one with the torn fin twice?"},
			 {5, "Nineteen.", "check_wrist_device"}}
		}
	},
	southFoyer = {
		building = 610000120, cell = 610000121,
		cast = {
			{"student", "Architecture Student", -7.3, 2.5, 14, 93, "neutral"},
			{"artisan", "Apprentice Drafter", -5.6, 2.5, 13.9, -87, "conversation"}
		},
		scenes = {
			{{2, "The brief says a bridge with a view of the palace."},
			 {1, "You've drawn a balcony."},
			 {2, "It's a very short bridge."}},
			{{1, "Did you measure the arches at the theater?", "check_wrist_device"},
			 {2, "I tried. They handed me a program and showed me to a seat."}}
		}
	},
	southStudio = {
		building = 610000120, cell = 610000124,
		cast = {
			{"artisan", "Model Builder", -1.406, 2.5, 8.998, 130, seated},
			{"student", "Engineering Student", 1.344, 2.5, 8.968, -119, seated}
		},
		scenes = {
			{{1, "Turn the plan around."}, {2, "Oh. That's the roof."}},
			{{2, "My model survived the wind test."}, {1, "Where's the east wing?"}}
		}
	},
	workshop = {
		building = 610000120, cell = 610000129,
		cast = {
			{"technician", "Droid Lab Instructor", -12.6, 1.133, -11.4, 79, "conversation"},
			{"student", "Droid Engineering Student", -10.45, 1.133, -11, -101, "npc_worried"},
			{"labtech", "Bench Technician", -8.6, 1.133, -9.35, 42, "neutral"}
		},
		scenes = {
			{{1, "Tell me what happened before the sparks.", "rub_chin_thoughtful"},
			 {2, "It asked me to stop."}},
			{{3, "Has anybody seen a spare motivator?", "manipulate_medium"},
			 {1, "Ask the fountain crew. They borrowed two for First Snow."}}
		}
	},
	-- Each association has a public foyer and a working meeting around the
	-- recessed table. The three halls share a layout, but hold different meetings.
	westFoyer = {
		building = 610000343, cell = 610000345,
		cast = {
			{"grower", "Orchard Grower", -5.65, 2.25, 9.45, 103, "happy"},
			{"clerk", "Alpine Lantern Buyer", -3.76, 2.25, 9.02, -77, "conversation"}
		},
		scenes = {
			{{2, "I need six crates for the hotel by supper.", "check_wrist_device"},
			 {1, "If you want ripe fruit, send your driver up the sunny side of the valley."}},
			{{1, "How did the guests like the preserves?"},
			 {2, "I need a price for the little jars. They keep disappearing."}}
		}
	},
	growers = {
		building = 610000343, cell = 610000353,
		cast = {
			{"rancher", "Berren Vos (Nerf Rancher)", -2.566, 1.154, -7.346, 35, seated},
			{"orchardist", "Mara (Valley Grower)", -2.929, 1.154, -2.96, 165, seated},
			{"elder", "Cooperative Chair", 0.106, 1.154, -7.335, 0, seated},
			{"clerk", "Market Treasurer", -0.175, 1.154, -2.933, 165, seated}
		},
		scenes = {
			{{2, "Berren, your herd got into my orchard again."},
			 {1, "They went round the fence."},
			 {2, "I know. I watched you open the gate."}},
			{{4, "The university wants to buy our old trail maps."},
			 {3, "Let them borrow the maps. Charge them for a guide."}}
		}
	},
	eastFoyer = {
		building = 610000289, cell = 610000291,
		cast = {
			{"reporter", "Lena Senn (Aldera Correspondent)", 3.9, 2.25, 9.6, 112, "neutral"},
			{"driver", "Relief Driver", 5.63, 2.25, 8.92, -68, "npc_worried"}
		},
		scenes = {
			{{1, "How long did the inspectors keep the medicine on the pad?", "check_wrist_device"},
			 {2, "Long enough for the cold packs to thaw."}},
			{{2, "If you print my name, I won't get through tomorrow."},
			 {1, "I'll print the arrival times. They tell the story.", "check_wrist_device"}}
		}
	},
	relief = {
		building = 610000289, cell = 610000299,
		cast = {
			{"nurse", "District Nurse", 2.888, 1.154, -3.205, -176, seated},
			{"clerk", "Relief Dispatcher", 2.847, 1.154, -7.251, 0, seated},
			{"local", "Clinic Volunteer", -0.175, 1.154, -2.933, 165, seated},
			{"coldstore", "Cold Storage Specialist", 0.106, 1.154, -7.335, 0, seated}
		},
		scenes = {
			{{1, "The upper valley clinic closes before the last shuttle."},
			 {2, "Put that parcel on the morning dairy run. They know the house."}},
			{{3, "The seals are intact. Can we still use the contents?"},
			 {4, "Check the strip under the lid. Set the gray ones aside."}}
		}
	},
	southHall = {
		building = 610000319, cell = 610000321,
		cast = {
			{"elder", "Petition Writer", -4.25, 2.25, 9.47, -111, "calm"},
			{"local", "Terrace Resident", -6.08, 2.25, 8.77, 69, "conversation"}
		},
		scenes = {
			{{2, "How does this sound? 'With the deepest respect, we humbly request...'"},
			 {1, "Start with the part about the roof leaking."}},
			{{1, "How many households signed?"},
			 {2, "All of them. Even the man upstairs, and it's his roof."}}
		}
	},
	council = {
		building = 610000319, cell = 610000329,
		cast = {
			{"guest", "Ward Speaker", -5.295, 1.154, -5.294, 86, seated},
			{"local", "West Ward Delegate", -2.929, 1.154, -2.96, 165, seated},
			{"recorder", "Council Recorder", -2.566, 1.154, -7.346, 35, seated},
			{"hill", "Tal (Hill District Delegate)", 0.106, 1.154, -7.335, 0, seated}
		},
		scenes = {
			{{1, "The motion is to keep the west shuttle running after the evening performance."},
			 {2, "Seconded. By everyone who walked home last night."}},
			{{3, "Do I enter the interruption in the minutes?"},
			 {4, "It was the only part we all agreed on."}}
		}
	},
	pavilionDesk = {
		building = 610000420, cell = 610000421,
		cast = {
			{"clerk", "Pavilion Receptionist", 1.26, 0.184, 11.55, 0, seated},
			{"local", "Returning Patient", 1.36, 0.184, 14.25, 182, "calm"}
		},
		scenes = {
			{{1, "The stitches come out today. Did you manage to rest that hand?"},
			 {2, "I learned to play sabacc with the other one."}},
			{{2, "I was told to come back if it started itching."},
			 {1, "That's the good news. It means the graft took."}}
		}
	},
	pavilionWard = {
		building = 610000420, cell = 610000422,
		cast = {
			{"nurse", "Charge Nurse", 1.19, 0.184, 0, 90, seated},
			{"nurse", "Ward Nurse", 3.67, 0.184, 0.28, -97, "neutral"},
			{"doctor", "Attending Physician", -10.95, 0.184, 4.5, -87, "calm"}
		},
		scenes = {
			{{2, "Bed six wants to know if the bandages come in blue."},
			 {1, "Check the bottom drawer. His sister brought some."}},
			{{1, "How's our little pilot doing?"},
			 {2, "Asleep at last. Nobody touch that call button."}}
		}
	},
	aftercare = {
		building = 610000420, cell = 610000423,
		cast = {
			{"doctor", "Aftercare Physician", 0, 0.184, -13.17, 0, seated},
			{"elder", "Recovering Patient", 1.72, 0.184, -12.82, -53, seated}
		},
		scenes = {
			{{2, "How far can I walk?"}, {1, "To the bank and back. The Grand Tower can wait."}},
			{{1, "Any trouble with the stairs?"},
			 {2, "Going up is fine. It's the neighbors stopping me to ask how I am."}}
		}
	},
	emergency = {
		building = 610000031, cell = 610000032,
		cast = {
			{"nurse", "Triage Nurse", 23.43, 0.26, -14.51, -90, seated},
			{"injured", "Injured Apprentice", 20.62, 0.26, -13.75, 105, "npc_worried"}
		},
		scenes = {
			{{1, "Which end of the soldering iron did you pick up?"},
			 {2, "Do I have to say it out loud?"}},
			{{2, "Will I be able to finish my lab practical?"},
			 {1, "I'll write your instructor a note. Give that hand a day."}}
		}
	},
	clinic = {
		building = 610000031, cell = 610000036,
		cast = {
			{"registrar", "Clinic Registrar", -23.43, 0.26, -14.51, 90, seated}
		}
	},
	family = {
		building = 610000031, cell = 610000039,
		cast = {
			{"local", "Waiting Relative", -2.7, 7.25, -11.93, 60, seated}
		}
	},
	bacta = {
		building = 610000031, cell = 610000041,
		cast = {
			{"technician", "Bacta Technician", 25.83, 7.25, 9.28, 97, "neutral"},
			{"doctor", "Therapy Specialist", 27.7, 7.25, 9.05, -83, "conversation"}
		},
		scenes = {
			{{1, "Second tank is back at temperature.", "check_wrist_device"},
			 {2, "Run one more cycle before we bring her up."}},
			{{2, "We got a fresh delivery after all?"},
			 {1, "By dairy truck. I'll never complain about those early runs again."}}
		}
	},
	-- Leave the royal court, audience chamber and relief quest actors alone.
	petitions = {
		building = 610000018, cell = 610000020,
		cast = {
			{"clerk", "Clerk of Petitions", -3.96, 0.3, 19.67, 12, "neutral"},
			{"local", "Terrace Spokesperson", -3.54, 0.3, 21.64, -168, "conversation"}
		},
		scenes = {
			{{1, "Number forty-two. The petition concerning the terrace roof.", "beckon"},
			 {2, "I brought a sample."},
			 {1, "Please tell me that's rainwater."}},
			{{2, "May I bring the rest of the signatories in with me?"},
			 {1, "How many are there?"}, {2, "You can see the end of the line from the balcony.", "point_right"}}
		}
	},
	reception = {
		building = 610000018, cell = 610000027,
		cast = {
			{"attache", "Vela (Cultural Attache)", 15.14, 3.225, 22.91, 90, seated},
			{"secretary", "Protocol Secretary", 18.86, 3.225, 22.91, -90, seated}
		},
		scenes = {
			{{1, "Has anyone seen Ambassador Pel?"},
			 {2, "Retired, sir. If you hurry you'll catch him at Crown Springs."}},
			{{2, "The guest list has changed again."},
			 {1, "Send the musicians in first. They always know where to sit."}}
		}
	},
	salon = {
		building = 610000153, cell = 610000154,
		cast = {
			{"stylist", "Salon Stylist", -6.55, 0.612, -3.27, 5, "happy"},
			{"subscriber", "Salon Client", -6.501, 0.612, -1.555, 180, seated},
			{"local", "Waiting Friend", -9.553, 0.612, -6.014, -6, seated}
		},
		scenes = {
			{{2, "I want something they'll notice from the back row."},
			 {1, "Are you on stage tonight?", "rub_chin_thoughtful"}, {2, "No. Front row."}},
			{{3, "You promised you wouldn't change it before the portrait."},
			 {2, "I promised that last year. He paints very slowly."}}
		}
	},
	wings = {
		building = 610000081, cell = 610000087,
		cast = {
			{"musician", "Pit Musician", -7.05, 0.7, 43.6, 136, "calm"},
			{"director", "Stage Director", 7.05, 0.7, 43.6, 171, "conversation"},
			{"lead", "Leading Actor", 7.3, 0.7, 42, -9, "entertained"}
		}
	},
	theater = {
		building = 610000081, cell = 610000082,
		cast = {
			{"critic", "Nilo Brek (Theater Critic)", -9.15, 0.6, -5.75, 95, "calm"},
			{"understudy", "Understudy", -7.36, 0.6, -5.89, -85, "conversation"}
		},
		scenes = {
			{{2, "Did you like anything about the performance?"},
			 {1, "The pause before the last line.", "rub_chin_thoughtful"},
			 {2, "I forgot it."}},
			{{1, "Why did everyone leave before the encore?"},
			 {2, "Last shuttle west. They've put it to the council again.", "check_wrist_device"}},
			{{2, "You said you had tickets."}, {1, "I do.", "check_wrist_device"}, {1, "For tomorrow."}}
		}
	}
}

local prefix = "AlderaCivilianLife:"
local zone = "alderaan"
local radius = 16

local function roomReady(group)
	if group.cell == 0 then return true end
	local building = getSceneObject(group.building)
	local cell = getSceneObject(group.cell)
	return building and SceneObject(building):isBuildingObject() and SceneObject(building):getZoneName() == zone
		and cell and SceneObject(cell):isCellObject() and SceneObject(cell):getParentID() == group.building
end

local function atPost(p, group, role)
	return p and SceneObject(p):isAiAgent() and SceneObject(p):getZoneName() == zone
		and SceneObject(p):getParentID() == group.cell and not CreatureObject(p):isDead()
		and AiAgent(p):getCreatureTemplateName() == "aldera_civilian_" .. role
end

-- The roster belongs to the screenplay, never to a player or a Lua worker.
-- Zero respawn time keeps Core3 from also replacing an actor independently.
local function castFor(key, group, populate)
	local cast = {}
	if not roomReady(group) then return cast end
	for i, spec in ipairs(group.cast) do
		local slot = prefix .. key .. ":" .. i
		local id = readData(slot)
		local p = id ~= 0 and getSceneObject(id)
		if populate and (not p or SceneObject(p):getZoneName() == "" or (SceneObject(p):isAiAgent() and CreatureObject(p):isDead())) then
			local h = spec[4] or getWorldFloor(spec[3], spec[5], zone)
			p = h and spawnMobile(zone, "aldera_civilian_" .. spec[1], 0, spec[3], h, spec[5], spec[6], group.cell)
			if atPost(p, group, spec[1]) then
				CreatureObject(p):setCustomObjectName(spec[2])
				CreatureObject(p):setMoodString(spec[7])
				AiAgent(p):addObjectFlag(AI_STATIC)
				writeData(slot, SceneObject(p):getObjectID())
			elseif p then
				SceneObject(p):destroyObjectFromWorld()
				p = nil
			end
		end
		if atPost(p, group, spec[1]) and not CreatureObject(p):isInCombat() then
			cast[i] = p
		end
	end
	return cast
end

local function perform(group, cast, scene, beat)
	local line = scene[beat]
	local speaker = cast[line[1]]
	if not speaker then return false end
	for _, part in ipairs(scene) do
		local partner = cast[part[1]]
		if not partner or SceneObject(speaker):getDistanceTo3d(partner) > 7 then return false end
	end

	-- GroundZone finds interior players via the building origin. A small
	-- query around a distant wing alone can miss everyone in that wing.
	local origin = group.building and getSceneObject(group.building) or speaker
	for _, player in ipairs(SceneObject(origin):getPlayersInRange(radius) or {}) do
		if SceneObject(player):getZoneName() == zone and SceneObject(player):getParentID() == group.cell
			and not CreatureObject(player):isDead() and SceneObject(speaker):getDistanceTo3d(player) <= radius then
			if line[3] then CreatureObject(speaker):doAnimation(line[3]) end
			if group.cell == 0 then
				spatialChat(speaker, line[2])
			else
				spatialChatInCell(speaker, line[2], "say")
			end
			return true
		end
	end
	return false
end

-- One chain per gathering. No player observers, quest state or delayed
-- object pointers. A reload retires the previous generation of callbacks.
function AlderaCivilianLife:visit(_, args)
	local run, key, choice, beat = args:match("^(%d+):(%a+):(%d+):(%d+)$")
	local group = groups[key]
	if not group or tonumber(run) ~= readData(prefix .. "run") or not isZoneEnabled(zone) then return end
	choice, beat = tonumber(choice), tonumber(beat)
	local cast = castFor(key, group, beat == 1)
	local nextVisit = run .. ":" .. key .. ":"
	local delay = 60000
	if group.scenes then
		local lastKey = prefix .. key .. ":last"
		if beat == 1 then
			local last = readData(lastKey)
			local count = #group.scenes
			if last >= 1 and last <= count and count > 1 then
				choice = (last - 1 + math.random(1, count - 1)) % count + 1
			else
				choice = math.random(count)
			end
		end
		local scene = group.scenes[choice]
		if not scene or not scene[beat] then return end
		if perform(group, cast, scene, beat) then
			if beat == 1 then writeData(lastKey, choice) end
			if scene[beat + 1] then
				createEvent(math.random(3600, 4800), self.screenplayName, "visit", nil, nextVisit .. choice .. ":" .. (beat + 1))
				return
			end
			delay = math.random(120, 210) * 1000
		elseif beat == 1 then
			delay = math.random(7, 12) * 1000
		end
	end
	createEvent(delay, self.screenplayName, "visit", nil, nextVisit .. "0:1")
end

function AlderaCivilianLife:start()
	if not isZoneEnabled(zone) then return end
	local run = readData(prefix .. "run") + 1
	writeData(prefix .. "run", run)
	for key, group in pairs(groups) do
		castFor(key, group, true)
		createEvent(math.random(3000, 9500), self.screenplayName, "visit", nil, run .. ":" .. key .. ":0:1")
	end
end
