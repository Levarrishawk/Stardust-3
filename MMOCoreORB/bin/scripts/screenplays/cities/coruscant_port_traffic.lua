CoruscantPortTraffic = ScreenPlay:new {screenplayName = "CoruscantPortTraffic", numberOfActs = 1}
registerScreenPlay("CoruscantPortTraffic", true)

local port = 37000196
local prefix = "CoruscantPortTraffic:"
local chair = SITTINGONCHAIR or 0x80000
local casePath = "object/static/item/item_briefcase.iff"
-- Interior coordinates use cell-local X / height / Y. Exterior posts use world coordinates.
local posts = {
	-- Western Trade Hall, customs and exchange counters, then the orbital display.
	declarations = {0,-171.13,40,3280.02,180,"inspector","Customs Officer"},
	manifest = {0,-171.1,40,3277.24,0,"skipper","Freighter Captain"},
	appraiser = {0,-166.87,40,3280.02,180,"rating","Customs Appraiser"},
	importer = {0,-166.86,40,3277.3,0,"arrival","Textile Importer"},
	customsQueue = {0,-171.84,40,3275.28,14,"courier","Bonded Messenger"},
	smallholder = {0,-166.45,40,3275.14,-12,"traveler","Independent Shipper"},
	cargoClerk = {0,-164.47,40,3273.53,159,"dockhand","Inspection Clerk"},
	scanDroid = {0,-163.88,40,3271.76,-18,"astromech","Customs Astromech"},
	brokerWest = {0,-206.09,40,3242.87,90,"agent","Freight Broker"},
	haulier = {0,-203.36,40,3242.82,-90,"traveler","Bulk Hauler"},
	factor = {0,-206.13,40,3247.13,90,"factor","Exchange Agent"},
	supplier = {0,-203.35,40,3247.17,-90,"relative","Produce Merchant"},
	linguist = {0,-202.09,40,3248.65,-138,"interpreter","Exchange Protocol Droid"},
	buyer = {0,-199.22,40,3242.65,155,"arrival","Bacta Buyer"},
	seller = {0,-198.42,40,3240.97,-25,"factor","Medical Supplier"},
	loadAgent = {0,-205.83,40,3237.76,176,"dockhand","Bonded Goods Clerk"},
	lanePilot = {0,-191.81,40,3260.8,72,"skipper","Short-Haul Pilot"},
	routePlanner = {0,-191.0,40,3258.97,32,"courier","Route Surveyor"},
	laneRep = {0,-184.17,40,3263.65,-113,"agent","Shipping Representative"},
	connect = {0,-183.8,40,3261.61,-80,"traveler","Connecting Passenger"},
	itinerary = {0,-189.64,40,3266.03,146,"relative","Charter Operator"},
	packetEngineer = {0,-186.62,40,3257.9,-18,"dockhand","Packet Boat Engineer"},

	attendant = {4, -5.2,.64,52.5,78, "agent", "Port Attendant"},
	visitor = {4, -3.7,.64,52.8,-101, "traveler", "First-Time Traveler"},
	arrival = {7, 47,-.52,34,23, "arrival", "Rodian Passenger"},
	relative = {7, 48,-.52,36.7,-157, "relative", "Waiting Relative"},
	porter = {7, 49.7,-.52,35.6,-90, "dockhand", "Baggage Porter"},
	gate = {12, -57,2.64,36.3,-45, "agent", "Departure Gate Agent"},
	courier = {12, -58.566,2.64,39.407,-135, "courier", "Bonded Courier", seat=true},
	rating = {12, -60.056,2.64,40.884,-135, "rating", "Off-Duty Naval Rating", seat=true},
	marshal = {0, -134,40,3153,144, "dockhand", "Ground Marshal"},
	astromech = {0, -138,40,3154,140, "astromech", "R2 Maintenance Astromech"},

	-- These posts already belong to the district screenplay, including its respawning Imperial guard.
	pilot = {10,-43.5,1.6,50.1,36,"patron","Freighter Pilot",existing=true},
	navigator = {10,-41,1.6,52.2,-129,"patron","Freighter Navigator",existing=true},
	guard = {14,-56.9,1,8.7,-6,"stormtrooper",nil,existing=true},
	fitter = {14,-56.9,1,10.9,179,"patron","Traveling Loader Mechanic",existing=true},

	-- Arrivals court. Keep the direct route from the street to the doors open.
	cabDriver = {0,-103.7,40,3243.48,-57,"dockhand","City Speeder Driver"},
	cabPassenger = {0,-117.7,40,3219.5,28,"arrival","Arriving Passenger"},
	baggageDroid = {0,-133.35,40,3243.23,13,"baggage_droid","Baggage Porter Droid"},
	claimant = {0,-133.02,40,3244.83,-168,"courier","Baggage Claim Passenger"},
	companion = {0,-131.56,40,3244.65,-129,"relative","Traveling Companion"},

	-- Baggage claim 01 and 02, facing the outside of each turn.
	claimDaro = {0,-155.84,40,3223.79,168,"relative","Daro Venn"},
	claimNima = {0,-154.38,40,3223.5,-133,"arrival","Nima Venn"},
	westSpacer = {0,-160.87,40,3223.45,153,"traveler","Returning Spacer"},
	westAviator = {0,-164.49,40,3219.53,117,"skipper","Shuttle Pilot"},

	eastMessenger = {0,-69.29,40,3204.86,-100,"courier","Parcel Courier"},
	eastCompanion = {0,-68.91,40,3203.45,-98,"astromech","Courier's Astromech"},
	eastMerchant = {0,-72.32,40,3209.23,-150,"factor","Traveling Merchant"},
	eastPassenger = {0,-77.49,40,3210.57,178,"agent","Arriving Passenger"},

	-- South shuttleport storefronts are all world-space, including the front room of the Pilots' House.
	cafPilot = {0,-11.85,40.095,3171.90,155,"traveler","Off-Duty Freighter Pilot"},
	cafMate = {0,-11.85,40.095,3169.90,25,"courier","Off-Duty Copilot"},
	cafKeeper = {0,-9.65,40.10,3170.82,-90,"dockhand","Caf Keeper"},
	partsClerk = {0,-13.76,40.22,3144.72,-90,"dockhand","Chandlery Mechanic"},
	partsBuyer = {0,-16.66,40,3144.68,90,"traveler","Visiting Spacer"},
	shopDroid = {0,-16.65,40,3146.36,133,"astromech","Spacer's Astromech"},
	dispatchOfficer = {0,-17.86,40,3112.58,-84,"dispatch_officer","Imperial Dispatch Officer"},
	shuttlePilot = {0,-29.65,40,3102.60,96,"dispatch_pilot","Imperial Courier Pilot"},
	berthTech = {0,-20.48,40,3090.0,-166,"astromech","Ground Service Astromech"},
	berthGuardOne = {0,-15.1,40,3101.68,2,"berth_trooper","Courier Berth Guard"},
	berthGuardTwo = {0,-15.0,40,3105.58,-5,"berth_trooper","Courier Berth Guard"},

	-- Eastern forecourt. The terminals and the four stair approaches stay open.
	bankClerk = {0,-72.2,40,3269.84,-97,"agent","Accounts Clerk"},
	bankPilot = {0,-74.02,40,3269.58,82,"skipper","Shuttle Pilot"},
	bankPetitioner = {0,-76.68,40,3256.28,95,"relative","Naboo Exporter"},
	bankInterpreter = {0,-74.94,40,3256.14,-84,"interpreter","Bank Protocol Droid"},
	bankAssociate = {0,-75.93,40,3254.96,12,"factor","Trade Representative"},
	bankGreeter = {0,-62.87,40,3266.85,-119,"courier","Customer Liaison"},
	bankClient = {0,-64.49,40,3265.95,61,"arrival","Account Holder"},
	bankInspector = {0,-51.55,40,3278.35,-77,"inspector","Revenue Officer"},
	bankCaptain = {0,-53.26,40,3278.74,103,"rating","Fleet Paymaster"},
	bankMessenger = {0,-28.36,40,3266.44,105,"courier","Bonded Courier"},
	bankBroker = {0,-26.55,40,3265.95,-75,"factor","Exchange Broker"},
	bankMerchant = {0,-40.87,40,3247.68,103,"agent","Market Vendor"},
	bankMechanic = {0,-39.22,40,3247.29,-77,"dockhand","Hangar Mechanic"},
	bankVisitor = {0,-83.7,40,3268.91,131,"traveler","Visiting Artisan"},
	bankRunner = {0,-88.5,40,3260.6,90,"traveler","Clearing House Runner"},
	bankUnit = {0,-57.4,40,3286.24,90,"astromech","Bank Records Droid"},

	-- Western cargo yard. The long containers run east-west, leaving a north-south lane at X -208.
	southLift = {0,-208,40,3076,0,"lifter","CLL-8 Load Lifter"},
	midLift = {0,-208,40,3129,180,"lifter","CLL-8 Load Lifter"},
	northLift = {0,-208,40,3152,0,"lifter","CLL-8 Load Lifter"},
	serviceLift = {0,-228,40,3067,90,"lifter","CLL-8 Load Lifter"},
	mechanic = {0,-225.2,40,3067,-90,"dockhand","Load Lifter Mechanic"},
	tally = {0,-216.3,40,3068,102,"agent","Freight Tally Clerk"},
	carrier = {0,-214.5,40,3067.6,-78,"traveler","Carrier Representative"},
	southSpotter = {0,-211.5,40,3096,112,"dockhand","Dock Spotter"},
	rigger = {0,-235.2,40,3112,95,"dockhand","Cargo Rigger"},
	seals = {0,-211.3,40,3144,155,"dockhand","Container Seal Checker"},
	foreman = {0,-210.5,40,3181,90,"agent","Dock Foreman"},
	hand = {0,-208.7,40,3181,-90,"dockhand","Freight Handler"},
}

local function cellID(post)
	return post[1] == 0 and 0 or port + post[1]
end

local function atPost(p, post)
	return p and SceneObject(p):isAiAgent() and SceneObject(p):getZoneName() == "coruscant"
		and SceneObject(p):getParentID() == cellID(post)
		and AiAgent(p):getCreatureTemplateName() == (post.existing and post[6] or "crsc_port_" .. post[6])
		and not CreatureObject(p):isDead()
end

local function actor(key)
	local id = readData(prefix .. key)
	if id ~= 0 then
		local p = getSceneObject(id)
		if atPost(p, posts[key]) then return p end
	end
end

local function assign(key, post)
	local parent = cellID(post)
	local cell
	if parent ~= 0 then
		cell = getSceneObject(parent)
		if not cell or not SceneObject(cell):isCellObject() or SceneObject(cell):getParentID() ~= port then return end
	end
	local p
	if post.existing then
		for i = 0, SceneObject(cell):getContainerObjectsSize()-1 do
			local candidate = SceneObject(cell):getContainerObject(i)
			if atPost(candidate,post) and math.abs(SceneObject(candidate):getPositionX()-post[2]) < .8
				and math.abs(SceneObject(candidate):getPositionY()-post[4]) < .8 then
				p = candidate
				break
			end
		end
	else
		p = spawnMobile("coruscant", "crsc_port_" .. post[6], 0, post[2], post[3], post[4], post[5], parent)
		if p then
			AiAgent(p):addObjectFlag(AI_STATIONARY)
			if post.seat then CreatureObject(p):setState(chair) end
		end
	end
	if not p then return end
	if post[7] then CreatureObject(p):setCustomObjectName(post[7]) end
	writeData(prefix .. key, SceneObject(p):getObjectID())
end

local function placeCase()
	local cell = getSceneObject(port+12)
	if not cell or not SceneObject(cell):isCellObject() or SceneObject(cell):getParentID() ~= port then return end
	local id = readData(prefix.."case")
	local p = id ~= 0 and getSceneObject(id)
	if p and SceneObject(p):getParentID() == port+12 and SceneObject(p):getTemplateObjectPath() == casePath then return end
	p = spawnSceneObject("coruscant",casePath,-57.88,2.64,38.70,port+12,math.rad(-135))
	if p then writeData(prefix.."case",SceneObject(p):getObjectID()) end
end

local function gesture(key, animation)
	local p = actor(key)
	if p and not CreatureObject(p):isInCombat() then CreatureObject(p):doAnimation(animation) end
end

local function turn(key, degrees)
	local p = actor(key)
	if p then SceneObject(p):updateDirection(math.rad(degrees)) end
end

local function walkTo(key, x, y)
	local p = actor(key)
	if not p then return end
	local ai = AiAgent(p)
	ai:removeObjectFlag(AI_STATIONARY)
	ai:clearPatrolPoints()
	ai:clearCurrentPath()
	ai:setMovementState(AI_PATROLLING)
	ai:setNextPosition(x, posts[key][3], y, cellID(posts[key]))
	ai:executeBehavior()
end

local function within(p, x, y, radius)
	local dx, dy = SceneObject(p):getPositionX()-x, SceneObject(p):getPositionY()-y
	return dx*dx+dy*dy <= radius*radius
end

local function nearbyListener(p)
	local cell = SceneObject(p):getParentID()
	for _, player in ipairs(SceneObject(p):getPlayersInRange(32) or {}) do
		if SceneObject(player):getParentID() == cell and SceneObject(p):getDistanceTo3d(player) <= 32 then return true end
	end
	return false
end

-- The transport is the starport's exterior child. Its PRONE -> UPRIGHT transition
-- starts landing. Ignore an already upright craft at startup until we witness a flight.
local commuter = "object/mobile/crsc_star_commuter_2000.iff"
local function transport(building)
	local id = readData(prefix.."ship")
	local p = id ~= 0 and getSceneObject(id)
	if p and SceneObject(p):isCreatureObject() and SceneObject(p):getZoneName()=="coruscant"
		and SceneObject(p):getTemplateObjectPath()==commuter then return p end
	local i = 0
	while true do
		p = SceneObject(building):getChildObject(i)
		if not p then break end
		if SceneObject(p):isCreatureObject() and SceneObject(p):getTemplateObjectPath()==commuter then
			writeData(prefix.."ship",SceneObject(p):getObjectID())
			writeData(prefix.."sawAway",0)
			writeData(prefix.."touchdown",0)
			return p
		end
		i = i+1
	end
end

-- The departure task schedules upright for landedTime + landingTime. Its
-- isLanded() threshold uses landedTime - secondsRemaining > landingTime.
-- At this starport landingTime is 14s. Include the whole-second timer rounding.
local boardingDelay = 2*14+2
local function observedPhase(building, now)
	local p = transport(building)
	local last = readData(prefix.."sample")
	writeData(prefix.."sample",now)
	if not p or (last~=0 and (now-last>8 or now<last)) then
		writeData(prefix.."touchdown",0)
		writeData(prefix.."sawAway",0)
	end
	if not p then return nil end
	local posture = CreatureObject(p):getPosture()
	if posture==PRONE then
		writeData(prefix.."sawAway",1)
		writeData(prefix.."touchdown",0)
		return "away"
	end
	if posture~=UPRIGHT then return nil end
	if readData(prefix.."sawAway")==1 then
		writeData(prefix.."sawAway",0)
		writeData(prefix.."touchdown",now)
	end
	local touchdown = readData(prefix.."touchdown")
	if touchdown==0 then return nil end
	return now-touchdown >= boardingDelay and "boarding" or "landing"
end

local function stillInPhase(wanted)
	local p = getSceneObject(readData(prefix.."ship"))
	local t = readData(prefix.."touchdown")
	if not p or t==0 or SceneObject(p):getTemplateObjectPath()~=commuter
		or CreatureObject(p):getPosture()~=UPRIGHT or os.time()-readData(prefix.."sample")>8 then return false end
	return (os.time()-t>=boardingDelay) == (wanted=="boarding")
end

-- One short exchange per location. Delays are reading time before the next speaker.
local scenes = {
	clearance = {
		{"manifest","I've been waiting six hours for clearance.","check_wrist_device",3760},
		{"declarations","Then you'll have had ample time to correct your manifest.",nil,4585},
		{"manifest","I did. Twice.",nil,3200},
		{"declarations","Good. I'll need both copies."},
	},
	rates = {
		{"buyer","That price was lower when we started talking.","point_right",3925},
		{"seller","You wanted time to think.",nil,3200},
		{"buyer","And now?",nil,3200},
		{"seller","Now I recommend thinking faster."},
	},
	connection = {
		{"lanePilot","See that gap in the traffic? We could still make the connection.","point_right",4970},
		{"routePlanner","That's the night side of the planet.",nil,3430},
		{"lanePilot","Ah. Tell them we'll be late."},
	},
	translation = {
		{"supplier","Ask her what she means by a reasonable delay.",nil,3925},
		{"linguist","She means the fruit will arrive as juice, sir.",nil,3980},
		{"factor","I said it might be a little ripe."},
	},
	bankFare = {
		{"bankPilot","My pay came through. Where did the rest go?","check_wrist_device",4315},
		{"bankClerk","Landing fees. Berth rental. One broken guide light.",nil,4755},
		{"bankPilot","That light was out when I got there."},
	},
	bankChange = {
		{"bankPetitioner","Tell him I want my credits back.",nil,3710},
		{"bankInterpreter","He understands Basic, sir.",nil,3380},
		{"bankAssociate","I understood the first time."},
	},
	bankWages = {
		{"bankMerchant","You paid off the ship already?",nil,3600},
		{"bankMechanic","Just the engines. The rest belongs to the bank.","point_right"},
	},
	bankPayroll = {
		{"bankCaptain","The whole crew got paid twice.","check_wrist_device",3600},
		{"bankInspector","And how many reported it?",nil,3325},
		{"bankCaptain","One. The droid."},
	},
	spares = {
		{"partsBuyer","You've brought me two of them.",nil,2900},
		{"partsClerk","Look at the threads. Which one came off your ship?","point_right",3900},
		{"partsBuyer","The one I dropped down the access shaft."},
	},
	caf = {
		{"cafMate","If dispatch calls, we're still waiting for our caf.",nil,3600},
		{"cafPilot","Mine's right here.",nil,2900},
		{"cafMate","Then drink slowly."},
	},
	chart = {
		{"pilot", "Five credits says the run to Corellia is shorter through Brentaal.", "point_right", 4100},
		{"navigator", "Trace it with your finger. That's the Hydian Way.", "point_left", 3900},
		{"pilot", "I know what lane I'm on.", nil, 2200},
		{"navigator", "Good. You owe me five credits."},
	},
	papers = {
		{"guard","Occupation?", nil, 2100}, {"fitter","I repair loaders.", nil, 3000},
		{"guard","It says agricultural equipment.", "check_wrist_device", 4800},
		{"fitter","On farms, yes.", nil, 2800}, {"guard","Move along."},
	},
	claimMixup = {
		{"claimDaro","There's ours. The blue case.","point_right",3100},
		{"claimNima","Ours is brown, love.",nil,2600},
		{"claimDaro","Then whose blue case did I carry all the way from Theed?"},
	},
	luggage = {
		{"relative","There you are! Where's the blue case?", "beckon", 3500},
		{"arrival","You said you had it.", nil, 2400},
		{"relative","I said I had the chit.", nil, 3100},
		{"porter","May I see it? That's a cloakroom token.", "check_wrist_device", 4500},
		{"arrival","Well. We know where my coat is."},
	},
	foyer = {
		{"visitor","There it is! Is that the way out to it?", "point_right", 3600},
		{"attendant","That's arrivals. Departures is through ticketing, the other way.", "point_left", 4900},
		{"visitor","I'll walk. Last time I ran for a gate, the whole queue ran with me."},
	},
	boarding = {
		{"courier","I've got the dispatch case. Can I go?", nil, 2800},
		{"rating","Listen for the latch. You can always hear it from this seat.", nil, 4200},
		{"gate","Boarding is open. Have your tickets ready, please.", "beckon"},
	},
	freight = {
		{"carrier","Twelve compressors. Do you want me to count them again?", nil, 3900},
		{"tally","Twelve went aboard. Thirteen came off.", "check_wrist_device", 3400},
		{"carrier","Then the spare finally caught up with us."},
	},
	shift = {
		{"foreman","Who's spotting for Eight?", nil, 2600},
		{"hand","I am. Her left fork drifts when she's empty.", nil, 3700},
		{"foreman","Show the relief crew before you clock out.", "point_right"},
	},
}

local function speak(play, name, index, run)
	local scene = scenes[name]
	local line = scene[index]
	local p = actor(line[1])
	if not p or not nearbyListener(p) then return end
	for _, beat in ipairs(scene) do
		local other = actor(beat[1])
		if not other or CreatureObject(other):isInCombat() or SceneObject(p):getDistanceTo3d(other)>10 then return end
	end
	if name == "foyer" or name == "boarding" then
		if not stillInPhase(name=="boarding" and "boarding" or "landing") then return end
	end
	if line[3] then CreatureObject(p):doAnimation(line[3]) end
	if posts[line[1]][1] == 0 then spatialChat(p,line[2]) else spatialChatInCell(p,line[2],"say") end
	if scene[index+1] then
		createEvent(line[4],play.screenplayName,"nextLine",nil,run.."/"..name.."/"..(index+1))
	end
end

function CoruscantPortTraffic:nextLine(_, args)
	local run,name,index = args:match("^(%d+)/(%a+)/(%d+)$")
	if tonumber(run) == readData(prefix.."run") then speak(self,name,tonumber(index),run) end
end

local function moveCourier(seated)
	local p = actor("courier")
	if not p then return end
	local isSeated = CreatureObject(p):hasState(chair) == 1
	if seated == isSeated then return end
	if seated then
		SceneObject(p):teleport(-58.566,2.64,39.407,port+12)
		SceneObject(p):updateDirection(math.rad(-135))
		CreatureObject(p):setState(chair)
	else
		CreatureObject(p):clearState(chair)
		SceneObject(p):teleport(-59.22,2.64,38.78,port+12)
		SceneObject(p):updateDirection(math.rad(131))
	end
end

local function home(key)
	local post = posts[key]
	walkTo(key,post[2],post[4])
end

local function shuttleCue(play, phase, previous, run)
	local cycle = readData(prefix.."flight")
	if phase == "landing" then
		cycle = cycle+1
		writeData(prefix.."flight",cycle)
		turn("attendant",180)
		turn("visitor",180)
		gesture("marshal","slow_down")
		moveCourier(false)
		walkTo("visitor",-1,52.8)
		gesture("relative","beckon")
		walkTo("arrival",48.4,34.8)
		if cycle % 3 == 1 then speak(play,"foyer",1,run) end
	elseif phase == "boarding" then
		moveCourier(false)
		gesture("marshal","thumbs_up_double_fisted")
		walkTo("astromech",-144,3148)
		if previous == "landing" and cycle % 3 == 1 then speak(play,"boarding",1,run) end
	elseif phase == "away" then
		moveCourier(true)
		for _,key in ipairs({"visitor","arrival","astromech"}) do home(key) end
		turn("attendant",posts.attendant[5])
	end
end

-- Two-stop lifts use separate stretches of aisle. They wait at the load and unload marks.
local hauls = {
	southLift={-208,3094,13}, midLift={-208,3108,19}, northLift={-208,3171,27},
}

local function cargoTraffic(now)
	for key,route in pairs(hauls) do
		local p = actor(key)
		if p and now >= readData(prefix..key..":due") then
			local dest = readData(prefix..key..":out") == 1
			local post = posts[key]
			local x,y = dest and route[1] or post[2], dest and route[2] or post[4]
			local wait = readData(prefix..key..":due")
			if within(p,x,y,1.2) then
				writeData(prefix..key..":out",dest and 0 or 1)
				writeData(prefix..key..":due",now + (wait==0 and route[3] or math.random(13,26)))
			else
				walkTo(key,x,y)
				writeData(prefix..key..":due",now+18)
			end
		end
	end
end

-- One passenger crosses between the terminal and the pickup. Keep their movements
-- on the apron and leave enough time at each end for the driver to greet them.
local function arrivalsCourt(now)
	local dueKey = prefix.."cabPassenger:due"
	local stopKey = prefix.."cabPassenger:pickup"
	local passenger = actor("cabPassenger")
	if passenger and now >= readData(dueKey) then
		local pickup = readData(stopKey) == 1
		local post = posts.cabPassenger
		local x,y = post[2],post[4]
		if pickup then x,y = -105.20,3244.40 end
		if within(passenger,x,y,.9) then
			turn("cabPassenger",pickup and 122 or 28)
			if pickup then gesture("cabDriver","wave_on_directing") end
			writeData(stopKey,pickup and 0 or 1)
			writeData(dueKey,now + (pickup and 48 or 30))
		else
			walkTo("cabPassenger",x,y)
			writeData(dueKey,now+12)
		end
	end
	local claimKey = prefix.."baggageDroid:due"
	if now >= readData(claimKey) then
		local porter = actor("baggageDroid")
		if porter and actor("claimant") and nearbyListener(porter) then
			gesture("baggageDroid","manipulate_low")
			gesture("claimant","nod_head_once")
		end
		writeData(claimKey,now+math.random(30,52))
	end
end


-- Both characters keep the same sealed case between visits. On the return trip the
-- pilot sends the signed packet back to dispatch. Movement is independent of the public shuttle.
local dispatchCase = "object/tangible/loot/misc/crsc_dispatch_case.iff"
local function heldDispatch(p)
	local held = SceneObject(p):getSlottedObject("hold_r")
	if held and SceneObject(held):getTemplateObjectPath() == dispatchCase then return held end
end

local function courierBerth(now)
	local due = prefix.."eastDispatch:due"
	if now < readData(due) then return end
	local officer, pilot = actor("dispatchOfficer"), actor("shuttlePilot")
	if not officer or not pilot then return end
	local state = prefix.."eastDispatch:trip"
	local outbound = readData(state) == 1
	local post = posts.dispatchOfficer
	local x,y = post[2],post[4]
	if outbound then x,y = -28.15,3102.46 end
	if not within(officer,x,y,.75) then
		walkTo("dispatchOfficer",x,y)
		writeData(due,now+9)
		return
	end
	if outbound then
		turn("dispatchOfficer",-84)
		turn("shuttlePilot",96)
		local packet = heldDispatch(officer)
		local recipient = pilot
		if not packet then
			packet = heldDispatch(pilot)
			recipient = officer
		end
		if packet and SceneObject(recipient):transferObject(packet,4,1) then
			gesture("shuttlePilot","check_wrist_device")
			gesture("dispatchOfficer","nod_head_once")
		end
		writeData(state,0)
		writeData(due,now+18)
	else
		turn("dispatchOfficer",post[5])
		if not heldDispatch(officer) and not heldDispatch(pilot) and not SceneObject(officer):getSlottedObject("hold_r") then
			giveItem(officer,dispatchCase,4)
		end
		writeData(state,1)
		writeData(due,now+110)
	end
end

local quietScenes = {"luggage","chart","papers","freight","shift"}
quietScenes[#quietScenes+1] = "spares"
quietScenes[#quietScenes+1] = "caf"
local plazaScenes = {clearance = true, rates = true, connection = true, translation = true}
for _, name in ipairs({"clearance", "rates", "connection", "translation"}) do quietScenes[#quietScenes+1] = name end
local bankScenes = {}
for _, name in ipairs({"bankFare", "bankChange", "bankWages", "bankPayroll"}) do
	bankScenes[name] = true
	quietScenes[#quietScenes+1] = name
end
quietScenes[#quietScenes+1] = "claimMixup"

-- A runner crosses the approach while the records droid visits the north arcade.
local bankWalks = {
	bankRunner={-63.45,3260.6,19}, bankUnit={-33.4,3286.24,27},
}
local function bankTraffic(now)
	for key,route in pairs(bankWalks) do
		local p = actor(key)
		local due = prefix..key..":due"
		if p and now >= readData(due) then
			local leg = prefix..key..":out"
			local outbound = readData(leg) == 1
			local post = posts[key]
			local x,y = outbound and route[1] or post[2], outbound and route[2] or post[4]
			if within(p,x,y,.85) then
				turn(key,outbound and -90 or 90)
				if key == "bankRunner" then gesture(key,"check_wrist_device") end
				writeData(leg,outbound and 0 or 1)
				writeData(due,now+route[3])
			else
				walkTo(key,x,y)
				writeData(due,now+18)
			end
		end
	end
end

local idleActions = {
	{"cargoClerk","check_wrist_device"}, {"appraiser","manipulate_medium"}, {"itinerary","point_right"},
	{"bankGreeter","point_right"}, {"bankMessenger","check_wrist_device"}, {"bankBroker","nod_head_once"},
	{"mechanic","manipulate_medium"}, {"southSpotter","beckon"}, {"rating","yawn"},
	{"westAviator","yawn"}, {"eastMessenger","check_wrist_device"},
	{"rigger","manipulate_medium"}, {"seals","check_wrist_device"},
}
function CoruscantPortTraffic:turnaround(_, args)
	if tonumber(args) ~= readData(prefix.."run") or not isZoneEnabled("coruscant") then return end
	local building = getSceneObject(port)
	if building and SceneObject(building):getTemplateObjectPath()=="object/building/coruscant/starport_coruscant.iff"
		and SceneObject(building):getZoneName()=="coruscant" then
		local now = os.time()
		if now >= readData(prefix.."nextRoster") then
			for key,post in pairs(posts) do
				if not actor(key) then assign(key,post) end
			end
			placeCase()
			for i,name in ipairs(quietScenes) do
				local dueKey = prefix.."due:"..name
				local due = readData(dueKey)
				if due == 0 then
					writeData(dueKey,now+13+i*17)
				elseif now >= due then
					local first = actor(scenes[name][1][1])
					if bankScenes[name] and now < readData(prefix.."bankNext") then first = nil end
					if first and nearbyListener(first) and (not plazaScenes[name] or now >= readData(prefix.."plazaNext")) then
						if plazaScenes[name] then writeData(prefix.."plazaNext",now+65) end
						speak(self,name,1,args)
						if bankScenes[name] then writeData(prefix.."bankNext",now+65) end
						writeData(dueKey,now+math.random(240,420))
					end
				end
			end
			local idle = readData(prefix.."idle") % #idleActions + 1
			gesture(idleActions[idle][1],idleActions[idle][2])
			writeData(prefix.."idle",idle)
			writeData(prefix.."nextRoster",now+25)
		end
		cargoTraffic(now)
		courierBerth(now)
		arrivalsCourt(now)
		bankTraffic(now)
		local phase = observedPhase(building,now)
		local previous = readStringData(prefix.."phase")
		if (phase or "") ~= previous then
			if phase then shuttleCue(self,phase,previous,args) end
			writeStringData(prefix.."phase",phase or "")
		end
		-- Complete the turn after the visitor's short walk, without teleporting through furniture.
		if phase == "landing" then
			local visitor = actor("visitor")
			if visitor and within(visitor,-1,52.8,.85) and readData(prefix.."redirect") ~= readData(prefix.."flight") then
				writeData(prefix.."redirect",readData(prefix.."flight"))
				turn("attendant",-90)
				gesture("attendant","point_right")
				turn("visitor",-90)
			end
		end
	end
	createEvent(3000,self.screenplayName,"turnaround",nil,args)
end

function CoruscantPortTraffic:start()
	if not isZoneEnabled("coruscant") then return end
	local run = readData(prefix.."run")+1
	writeData(prefix.."run",run)
	writeData(prefix.."nextRoster",0)
	self:turnaround(nil,tostring(run))
end
