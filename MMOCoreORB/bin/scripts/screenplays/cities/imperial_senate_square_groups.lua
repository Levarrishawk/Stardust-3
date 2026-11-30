-- Each group shares an anchor on the plaza. Headings are clockwise from north.
-- Each member has a mobile template, display name, spoken line and gesture, in speaking order.
local staff = "imperial_senate_grounds_staff"
local visitor = "imperial_senate_grounds_visitor"

ImperialSenateGrounds.squareGroups = {
	-- Southern arrivals and the four walks around the colonnade
	{key = "marketFerry", x = 1302, north = 4001, heading = 24, members = {
		{visitor, "Market Porter", "That's the old market ferry coming in. I'd know that rattle anywhere.", "point_forward"},
		{visitor, "Produce Buyer", "You can hear one engine over all this traffic?", "look_left"},
		{visitor, "Ferry Mechanic", "He ought to. He sold me the engine.", "shrug_shoulders"},
	}},
	{key = "southDispatch", x = 1537, north = 4000, heading = 105, members = {
		{staff, "Dispatch Courier", "Which pouch goes to the gallery?", "look_left"},
		{staff, "Dispatch Sorter", "The blue one. Both red ones go back to the Ministry unopened.", "explain"},
	}},
	{key = "flightBoard", x = 1763, north = 4001, heading = 52, members = {
		{visitor, "Shuttle Passenger", "The board says we're early. My ticket says we're a day late.", "shrug_shoulders"},
		{staff, "Transit Attendant", "What time did you leave Brentaal?", "rub_chin_thoughtful"},
		{visitor, "Passenger's Companion", "Don't ask him. He sets his chrono by dinner.", "nod_head_once"},
	}},
	{key = "southPetition", x = 2044, north = 4001, heading = 158, members = {
		{visitor, "Mill Delegate", "Sixty workers signed. Do thumbprints count?", "explain"},
		{staff, "Petition Writer", "Every one. I'll witness the marks myself.", "nod_head_once"},
		{visitor, "Mill Apprentice", "Then leave a line for the night shift. They get in at noon.", "point_forward"},
	}},
	{key = "southwestSketch", x = 1294, north = 4099, heading = 74, members = {
		{visitor, "Architecture Student", "I was halfway through the dome before I realized I was drawing its reflection.", "explain"},
		{visitor, "Sketch Artist", "Keep it. You've caught the ferry passing upside down.", "point_forward"},
	}},
	{key = "westBasinLetters", x = 1452, north = 4142, heading = 190, members = {
		{visitor, "Postal Clerk", "The envelope says 'the senator by the water.'", "shrug_shoulders"},
		{staff, "Constituency Secretary", "Ask at our table. Half the letters from my district come addressed to the senator's mother.", "explain"},
		{visitor, "Letter Carrier", "Does she answer them?", "rub_chin_thoughtful"},
		{staff, "Committee Typist", "Faster than her son.", "nod_head_once"},
	}},
	{key = "colonnadeMusic", x = 1602, north = 4065, heading = 30, members = {
		{visitor, "Conservatory Tutor", "Sing the last note again. Listen after you stop.", "explain"},
		{visitor, "Choir Student", "I hear it coming back from the pillars.", "look_left"},
		{visitor, "Visiting Musician", "Now you know why they hold the memorial out here.", "nod_head_once"},
	}},
	{key = "southCanal", x = 1849, north = 4054, heading = 110, members = {
		{staff, "Navigation Clerk", "Who penciled a landing beacon onto my chart?", "point_forward"},
		{visitor, "Freight Pilot", "I did. Try finding the medical pad in a dust storm with the old chart.", "explain"},
		{staff, "Survey Liaison", "Give me the coordinates. I'll have the approach checked tonight.", "nod_head_once"},
	}},
	{key = "eastPostcards", x = 2135, north = 4152, heading = 210, members = {
		{visitor, "Postcard Seller", "Would you like the Senate in daylight or at dusk?", "explain"},
		{visitor, "Visiting Grandparent", "Dusk. My granddaughter thinks they switch the whole planet off at bedtime.", "nod_head_once"},
	}},
	-- Western flank, pool crossings and west terrace
	{key = "westFilings", x = 1490, north = 4234, heading = 43, members = {
		{visitor, "District Advocate", "They stamped my receipt across the bit that says what I handed in.", "point_forward"},
		{staff, "Records Examiner", "Hold it up to the light. There. 'Water allotment appeal.'", "explain"},
		{visitor, "Reservoir Keeper", "Let me copy that before it rains.", "nod_head_once"},
	}},
	{key = "southTerrace", x = 1548, north = 4285, heading = 135, height = 0.5, members = {
		{staff, "Diplomatic Interpreter", "In my language that title is for an elder who has actually raised children.", "explain"},
		{staff, "Protocol Aide", "And how did you translate it for the minister?", "rub_chin_thoughtful"},
		{staff, "Delegation Interpreter", "Very politely.", "nod_head_once"},
	}},
	{key = "westRail", x = 1267, north = 4277, heading = 6, members = {
		{visitor, "Shipyard Pensioner", "When my shift ended, you could tell the time by the shadow of that tower.", "point_forward"},
		{visitor, "Visiting Shipwright", "You still could, if they'd quit building taller ones.", "look_left"},
		{visitor, "Dock Apprentice", "Which one was the tall one then?", "rub_chin_thoughtful"},
	}},
	{key = "westPoolSteps", x = 1356, north = 4357, heading = 104, members = {
		{visitor, "School Chaperone", "Everyone remember where we're meeting afterward?", "explain"},
		{visitor, "Academy Student", "By the reflecting pool.", "nod_head_once"},
		{visitor, "Local Student", "There are sixteen. We might want to be more specific.", "look_left"},
	}},
	{key = "westTranscription", x = 1470, north = 4372, heading = 229, members = {
		{staff, "Stenographer", "Three hours of testimony and the one word I missed was the name.", "shrug_shoulders"},
		{visitor, "Hearing Witness", "It's Venn. Two n's. They spelled it wrong on my summons, too.", "explain"},
	}},
	{key = "westernVerge", x = 1267, north = 4487, heading = 155, members = {
		{visitor, "Holocam Operator", "Could you take one step left? I've got a traffic beacon coming out of your ear.", "point_forward"},
		{visitor, "Offworld Visitor", "How's that?", "shrug_shoulders"},
		{visitor, "Visitor's Partner", "Worse. Now it looks like he's directing traffic.", "look_left"},
	}},
	{key = "westRepair", x = 1379, north = 4512, heading = 34, members = {
		{staff, "Pump Mechanic", "Listen. That knock comes two beats after the intake opens.", "explain"},
		{visitor, "Pump Apprentice", "I heard it. Port impeller?", "rub_chin_thoughtful"},
		{staff, "Hydraulics Inspector", "Put that on the job sheet. First person today who's listened to the pump.", "nod_head_once"},
	}},
	{key = "westDelegation", x = 1493, north = 4609, heading = 257, members = {
		{visitor, "Agricultural Delegate", "They brought us here to talk about grain and served us imported bread.", "shrug_shoulders"},
		{staff, "Trade Attache", "Do you still have the wrapper? The shipping mark might make your point for you.", "explain"},
		{visitor, "Grain Cooperative Treasurer", "Right here. I was saving it for the invoice.", "nod_head_once"},
	}},
	-- Eastern flank, outer walk and east terrace
	{key = "eastHearing", x = 1917, north = 4245, heading = 293, members = {
		{visitor, "Shipfitter", "If they ask how long the repair took, what do I tell them?", "rub_chin_thoughtful"},
		{visitor, "Yard Forewoman", "Tell them nine days. We slept there for three of them.", "explain"},
		{staff, "Industrial Rapporteur", "I'll leave the morning free. I'd like them to hear those three days.", "nod_head_once"},
	}},
	{key = "eastTelecast", x = 2136, north = 4293, heading = 94, members = {
		{visitor, "Holonet Producer", "When the light comes on, look at me and say what you saw.", "explain"},
		{visitor, "Market Witness", "Which light? Half the square is blinking.", "look_left"},
		{visitor, "Field Recordist", "The little red one on my collar. You're doing fine.", "nod_head_once"},
	}},
	{key = "eastMedics", x = 2026, north = 4357, heading = 21, members = {
		{visitor, "Clinic Physician", "We got the new bacta tanks. Nobody sent the seals.", "shrug_shoulders"},
		{staff, "Medical Supply Clerk", "Size seven? I can put six on the evening shuttle.", "explain"},
		{visitor, "Clinic Quartermaster", "Eight, please. We have two tanks running on borrowed seals.", "nod_head_once"},
	}},
	{key = "eastTranslation", x = 1938, north = 4445, heading = 126, members = {
		{visitor, "Visiting Cartographer", "Your copy calls my village a landing site.", "point_forward"},
		{staff, "Gazetteer Editor", "That entry's older than the houses. What should I print?", "rub_chin_thoughtful"},
		{visitor, "Village Delegate", "Neral. My mother was the first person born there.", "nod_head_once"},
	}},
	{key = "eastPoolWatch", x = 2136, north = 4522, heading = 65, members = {
		{visitor, "Watercolorist", "The water went still just as I mixed the last colour.", "shrug_shoulders"},
		{visitor, "Grounds Volunteer", "Wait for that ore carrier. You'll get your ripples back.", "point_forward"},
	}},
	{key = "northeastTerrace", x = 1849, north = 4590, heading = 214, height = 0.5, members = {
		{staff, "Senate Usher", "I found a child's shoe under the front bench after the last sitting.", "look_left"},
		{visitor, "Gallery Ticket Holder", "A green one? My son swore he'd walked in with both.", "rub_chin_thoughtful"},
		{staff, "Gallery Attendant", "That's our shoe. I put it behind the ticket desk.", "nod_head_once"},
	}},
	{key = "eastAppeals", x = 1910, north = 4606, heading = 48, members = {
		{visitor, "Miner's Representative", "Keep the cracked filter on top. Let them pick it up.", "explain"},
		{staff, "Hearing Aide", "They usually want exhibits in a sealed case.", "shrug_shoulders"},
		{visitor, "Mine Ventilation Fitter", "Good. Seal it after they've felt what our people breathe through.", "nod_head_once"},
	}},
	{key = "eastCrossing", x = 2032, north = 4668, heading = 154, members = {
		{staff, "Messenger Captain", "Who took the express packet north?", "look_left"},
		{staff, "Relay Courier", "I did. The recipient asked me to wait while she wrote a reply.", "explain"},
		{visitor, "Courier Trainee", "She brought a pen to an express delivery? I like her already.", "nod_head_once"},
	}},
	-- North approaches, rear gardens and far corners
	{key = "westGardenSeeds", x = 1310, north = 4668, heading = 326, members = {
		{visitor, "Seed Keeper", "They're from the tree outside the old hall. Take three.", "explain"},
		{visitor, "Botanical Student", "Three? There's only room for one tree in our courtyard.", "rub_chin_thoughtful"},
		{visitor, "School Gardener", "Then two other courtyards are about to get lucky.", "nod_head_once"},
	}},
	{key = "northwestLookout", x = 1266, north = 4775, heading = 124, members = {
		{visitor, "Transit Historian", "See that lane? The old mail run used to pass level with the rail.", "point_forward"},
		{visitor, "Retired Mail Pilot", "Below the rail. If you'd ever flown it, you'd remember.", "nod_head_once"},
	}},
	{key = "rearSteps", x = 1612, north = 4667, heading = 87, members = {
		{staff, "Junior Archivist", "Here on the original plan, there's a door they never built.", "point_forward"},
		{visitor, "Stone Surveyor", "They built it. Run your finger across the join between those slabs.", "explain"},
		{staff, "Archive Illustrator", "Give me a minute with my sketchbook before we go.", "nod_head_once"},
	}},
	{key = "northBookWalk", x = 1551, north = 4747, heading = 174, members = {
		{visitor, "Bookseller", "Last copy of the speeches. The margin notes are free.", "explain"},
		{visitor, "Law Student", "This one just says 'ask him about the missing ships.'", "point_forward"},
		{visitor, "Secondhand Book Scout", "That's why I'd buy it.", "nod_head_once"},
	}},
	{key = "northPromenade", x = 1766, north = 4745, heading = 259, members = {
		{visitor, "Memorial Visitor", "My brother's name is on the roll, but he never saw Coruscant.", "explain"},
		{visitor, "Veterans' Liaison", "Would you like me to read it when they open the gallery?", "rub_chin_thoughtful"},
		{visitor, "Veteran's Companion", "Please. We'd like to hear somebody say it here.", "nod_head_once"},
	}},
	{key = "northPress", x = 1948, north = 4762, heading = 18, members = {
		{visitor, "Press Photographer", "I've got a fine holo of the minister's back.", "shrug_shoulders"},
		{visitor, "Senate Reporter", "Keep it. That's the fourth time he's walked away from the question.", "explain"},
		{staff, "Press Gallery Runner", "Deadline in ten. Shall I tell the desk what we've got?", "look_left"},
	}},
	{key = "northeastWalk", x = 2126, north = 4783, heading = 222, members = {
		{visitor, "Offworld Parent", "What did you like best about the Senate?", "rub_chin_thoughtful"},
		{visitor, "Young Gallery Visitor", "The pilot who waved at me on the way in.", "point_forward"},
		{visitor, "Tour Escort", "I'll see if we can go back by the same landing pad.", "nod_head_once"},
	}},
	{key = "northwestBreakfast", x = 1342, north = 4870, heading = 81, members = {
		{visitor, "Tea Merchant", "One cup left. Who takes it without sweetener?", "look_left"},
		{staff, "Morning Clerk", "Split it. We both missed breakfast.", "nod_head_once"},
	}},
	{key = "northArchive", x = 1589, north = 4870, heading = 143, members = {
		{staff, "Archive Conservator", "See the crescent in the seal? That's a fingernail mark.", "point_forward"},
		{visitor, "History Lecturer", "Someone held the wax before it cooled. After all these years, there's their hand.", "explain"},
	}},
	{key = "northQuays", x = 1848, north = 4870, heading = 296, members = {
		{visitor, "Port Assessor", "I'd take the long route if you've got anything breakable.", "explain"},
		{visitor, "Instrument Maker", "It's a cello. I bought a second seat for it.", "nod_head_once"},
		{visitor, "Recital Steward", "In that case it has a better ticket than I do.", "shrug_shoulders"},
	}},
	{key = "northeastSupper", x = 2089, north = 4870, heading = 30, members = {
		{staff, "Delegation Cook", "I've got supper for twelve and a message saying 'bring the committee.'", "shrug_shoulders"},
		{staff, "Dining Steward", "That's twelve if they agree, and twenty if they bring witnesses.", "explain"},
		{visitor, "Catering Porter", "I'll fetch the big pot.", "nod_head_once"},
	}},
}
