-- Leave the Kettle On. The first three calls rotate locally, the next three in the field.
-- Variant rows: correct choice, evidence, witness, record, passenger name.
-- Sites: model, label, offsets from the search centre, optional second-choice offsets.
-- Tasks: stable journal name, heading, objective, site, action, feedback or operation.
-- "either" is a physical choice between sites a and b. "right" is the correct one.
return {
	{key = "quest/chandrila_rescue_rock", title = "The Rock Stood Up", people = 1, skill = "scout",
		brief = "Kes: A sketcher used a boulder as a landmark. The boulder just went down to drink.",
		thanks = "The sketcher has added fixed landmarks to the trail maps. The cairnmog is in the margin.",
		wrong = "Fresh cairnmog prints, no sketcher. Check the part of her drawing that stayed put.",
		variants = {
			{1, "Tracks cross both paths. Three squares of sunlight fall on the paper. The shade frame has three cutouts. The bell hangs in a round hoop.",
				"She remembers three little squares of sunlight.", "Shelter S3 has a three-panel shade frame.", "Vela"},
			{2, "The walking rock left a hollow. In one corner of the sketch a metal tongue hangs inside a hoop. The shade frame has no moving parts.",
				"She heard a ring when the grazer brushed past.", "Only the bell post has a swinging striker.", "Tiri"}
		},
		sites = {
			start = {"case", "Sketch roll", 0, -17},
			a = {"post", "Shade frame - trail reader", -16, -6}, b = {"post", "Bell post - trail reader", 16, -6},
			guest = {"sketcher", "sketcher", -16, -2, 16, -2}, finish = {"post", "Ranger rendezvous", 0, 18}
		},
		tasks = {
			{"sketch", "Read the field sketch", "Find the sketch roll in the search area. Read the description of the drawing.", "start", "Compare the sketch with the tracks", "evidence"},
			{"landmark", "Find the fixed landmark", "Inspect the shade frame west of the roll or the bell post east of it. Both paths have tracks.", "either", "Search beside this landmark", "choose"},
			{"artist", "Find the sketcher", "Ask the sketcher to mark a fixed landmark and walk with you.", "guest", "Mark the trail and walk together", "follow"},
			{"walk", "Reach the trail post", "Bring the sketcher to the ranger rendezvous or arrange a ranger pickup at the post.", "finish", "Check in the sketcher", "escort"},
			{"drawing", "File the sketcher's return", "Use the rendezvous radio to confirm the return and close the call.", "finish", "File the return by comlink", "report"}
		}},
	{key = "quest/chandrila_rescue_chair", title = "Room for One More", people = 1, skill = "medic",
		brief = "Miri: One berth left on the lift. A walker needs her mobility chair to get from the landing pad to the shuttle.",
		thanks = "The walker marked every accessible turning space on the walking club's route.",
		wrong = "The fit check fails before anyone boards. Ask the owner how the frame travels.",
		choices = {"Send Len's full-length carrier", "Send the club's folding berth"},
		variants = {
			{2, "The seat folds clear of the drive unit. The club berth takes both halves side by side. Len's long carrier needs a continuous frame.",
				"She travels with the chair in two pieces.", "The maker lists this as a folding travel chair.", "Nela"},
			{1, "The owner shows you the fixed back and continuous frame. Only a folded chair will fit the short club berth.",
				"She had the frame built in one piece.", "The serial plate identifies a rigid frame.", "Sori"}
		},
		sites = {guest = {"walker", "stranded walker", -13, -9}, locker = {"case", "Relief equipment locker", 14, 10}},
		tasks = {
			{"owner", "Meet the walker", "Ask how the walker travels and inspect the chair plate.", "guest", "Ask about the chair and read its plate", "evidence"},
			{"berth", "Request the right support", "Use the field locker to select a berth that fits the chair.", "locker", "Check the carrier", "choose"},
			{"boarding", "Check the accessible exit", "Return to the owner. Have her confirm that she and the chair can leave the lift together.", "guest", "Confirm the chair and accessible exit", "Miri: The chair and its owner are aboard. Same exit, same shuttle. She wants us to save her a place in the tea queue."},
			{"arrival", "Confirm both arrived", "Close the report by comlink beside the pickup.", "guest", "File the return by comlink", "report"}
		}},
	{key = "quest/chandrila_rescue_saddle", title = "An Empty Saddle", people = 1, skill = "scout",
		brief = "Neri: A ghorla came back alone. The handler has it safe. The guides swapped mounts at lunch.",
		thanks = "The rider now records the change of mount on both copies of the hire slip.",
		wrong = "The other guide signed here. Read the correction made after the lunch stop.",
		variants = {
			{2, "Booked for the orchard. After lunch the rider took the blue gate key. Blue opens the fence loop. White serves the orchard.",
				"The guide saw the rider turn by the boundary fence.", "The blue key was issued after the exchange.", "Kelan"},
			{1, "The booking says fence. The correction sends the rider through the white orchard gate. Blue serves the fence loop.",
				"The rider asked whether the fruit was ripe.", "The orchard reader logged the white key after lunch.", "Brin"}
		},
		sites = {
			start = {"case", "Tack stand - hire slips", 0, -17},
			a = {"post", "Orchard gate - white", -15, 6}, b = {"post", "Fence gate - blue", 15, 6},
			guest = {"rider", "separated rider", -14, 13, 14, 13}
		},
		tasks = {
			{"slip", "Check the change of mount", "Compare the booking with the correction at the tack stand.", "start", "Compare both hire slips", "evidence"},
			{"gate", "Read the gate ledger", "Check the orchard gate to the west or the fence gate to the east.", "either", "Read this gate's signature", "choose"},
			{"rider", "Arrange the rendezvous", "Talk to the rider beyond the gate. Arrange a lift or a ranger walk.", "guest", "Arrange the return", "ride"},
			{"reunion", "Report the reunion", "File the rider's safe return by comlink at the rendezvous.", "guest", "File the return by comlink", "report"}
		}},
	{key = "quest/chandrila_rescue_whistles", title = "Nine Good Whistles", people = 1, skill = "artisan",
		brief = "Kes: One surveyor. One preepnob. Nine very convincing requests for a lift. Both listening posts heard the whistle.",
		thanks = "The surveyor fitted text displays to both listeners. Kes still won't say how many birds he heard.",
		wrong = "A perfect whistle and an untouched case. Which instrument answered the new request?",
		choices = {"Send Neri to the west hide", "Send Neri to the east hide"},
		variants = {
			{1, "Request: two taps on the sample case. West: two contact pulses. East: yesterday's whistle through the microphone.",
				"The taps came just after the west light flashed.", "West recorded contact. East only recorded sound.", "Maro"},
			{2, "Request: hold the case switch. West: a long whistle. East: a closed switch for three seconds.",
				"The guide saw someone bend over the eastern case.", "The east switch closed after the request.", "Fenn"}
		},
		sites = {
			start = {"post", "West listener", -17, -10}, east = {"post", "East listener", 17, -10},
			guest = {"surveyor", "canopy surveyor", -14, 15, 14, 15}
		},
		tasks = {
			{"challenge", "Send a new challenge", "Use the west listener to request a fresh response on the sample case.", "start", "Send a challenge to both cases", "Both request lights flash. Cross to the east post to compare the written returns."},
			{"readings", "Compare the listeners", "Read the instrument and microphone transcripts at the east post.", "east", "Read both returns", "evidence"},
			{"hide", "Locate the occupied hide", "Direct the lift from the east listener. Look for a reply on the instrument.", "east", "Choose the hide", "choose"},
			{"canopy", "Reach the surveyor", "Find the surveyor at the indicated hide and confirm the pickup.", "guest", "Confirm identity and request pickup", "Kes: Surveyor safely aboard. And now the bird is asking us to come back."},
			{"whistle", "Close the survey call", "Use the comlink at the hide to report the safe return.", "guest", "File the return by comlink", "report"}
		}},
	{key = "quest/chandrila_rescue_glasshouse", title = "The Glasshouse Run", people = 2, skill = "pilot",
		brief = "Len: Two growers are stuck in a nursery car. Neri can see a glass roof and her own reflection.",
		thanks = "Both growers repainted the pickup marks so Neri can read them from above.",
		wrong = "Len rejects the obstruction. Marker recovered. Move it to the other platform.",
		variants = {
			{2, "The sun awning has folded over the seed platform. The pump end is clear. Both bridges respond.",
				"The gardeners saw the awning fall on the seed trays.", "Seed platform clearance blocked.", "Davi"},
			{1, "An irrigation boom hangs across the pump platform. The seed end is clear. Both bridges respond.",
				"The obstruction is directly above the pump.", "Pump platform occupied by a maintenance boom.", "Sela"}
		},
		sites = {
			a = {"post", "Seed platform", -16, 0}, b = {"post", "Pump platform", 16, 0},
			guest = {"grower", "first grower", -13, 5, 13, 5}, second = {"walker", "second grower", -16, 8, 16, 8}
		},
		tasks = {
			{"seeds", "Survey the seed end", "Read the seed end of the service walk, then inspect the pump end.", "a", "Survey the seed platform", "Seed end logged. Send the second reading from the pump platform."},
			{"pumps", "Compare both approaches", "Use the pump platform to compare sight lines from both ends.", "b", "Compare the approach readings", "evidence"},
			{"place", "Mark a clear pickup", "Set the portable marker on the west seed platform or east pump platform.", "either", "Place the pickup marker here", "choose"},
			{"first", "Check the first grower", "Meet the first grower at the marked end of the car.", "guest", "Check in the first grower", "One aboard. The grower points to a second figure behind the glass. Keep the marker in place."},
			{"second", "Get the second reply", "Confirm the second grower has crossed the bridge before releasing the marker.", "second", "Confirm the second grower", "Len: Both growers aboard. Someone put a packet of seeds in my pocket."},
			{"clear", "Release the marker", "Use the marked platform to release the marker and close the report.", "right", "Release marker and file the return", "report"}
		}},
	{key = "quest/chandrila_rescue_crossing", title = "Two Ways Home", people = 4, skill = "pilot",
		brief = "Ilo: Two sisters, two guides, opposite sides of a closed crossing. One pair can walk. The other needs Neri.",
		thanks = "The sisters have volunteered to walk the detours. One of them still has both maps.",
		wrong = "That footgate is blocked. Send the lift to the landing mat on the blocked side.",
		choices = {"Guide the high pair, fly the low pair", "Guide the low pair, fly the high pair"},
		variants = {
			{1, "The upper detour is open. Water covers the lower footpath. Both groups have landing mats.",
				"The high guide can see a clear trail to the shelter.", "Low footgate closed. Low mat available.", "Taro"},
			{2, "The low trail reopened. A fallen trunk blocks the upper detour beyond the mat.",
				"The lower guide is at the first marker.", "High footgate blocked. Low footgate reopened.", "Venn"}
		},
		sites = {
			start = {"post", "Closed crossing - junction", 0, -17}, guest = {"guide", "walking guide", -15, -11, 15, -11},
			mid = {"post", "Detour checkpoint", 0, 3}, finish = {"post", "Walking shelter", 0, 18}
		},
		tasks = {
			{"guides", "Contact the two guides", "Read both trail reports at the junction.", "start", "Compare both detour markers", "evidence"},
			{"split", "Split the work", "At the junction, dispatch Neri to the isolated pair and take the clear path yourself.", "start", "Assign the two routes", "choose"},
			{"path", "Join the walking pair", "Meet the guide on the open side of the crossing.", "guest", "Walk with the guide and visitor", "follow"},
			{"detour", "Follow the detour", "Check in with the guide at the first marker. Use the ranger rendezvous if separated.", "mid", "Check in the walking pair", "escort"},
			{"shelter", "Reunite the party", "Reach the shelter with the guide and compare the two party lists.", "finish", "Match both lists at the shelter", "escort"},
			{"coat", "Account for all four", "File the return at the shelter once both pairs have checked in.", "finish", "File both pairs by comlink", "report"}
		}}
}
