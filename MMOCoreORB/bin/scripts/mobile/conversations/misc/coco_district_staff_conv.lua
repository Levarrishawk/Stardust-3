local function register(name, greeting, replies, handler, extra)
	local template = ConvoTemplate:new {
		initialScreen = "hello", screens = {}, templateType = "Lua", luaClassHandler = handler or "conv_handler",
	}
	local function screen(id, text, options)
		template:addScreen(ConvoScreen:new {
			id = id, customDialogText = text, options = options or {}, stopConversation = options and "false" or "true",
		})
	end
	local options = {}
	for _, reply in ipairs(replies) do
		table.insert(options, {reply[1], reply[2]})
		screen(reply[2], reply[3])
	end
	screen("hello", greeting, options)
	for id, text in pairs(extra or {}) do screen(id, text) end
	addConversationTemplate(name, template)
end

register("cocoMuseumTour", "Welcome. I'm Nemi. Would you like to walk the museum with me? We'll start with the oldest stones in the collection and finish with the newest Imperial commission.", {
	{"Yes, lead the tour.", "depart", "Stay with me through the gallery doors. Our first stop is the ruined sanctuary."},
	{"What is upstairs?", "upstairs", "Jedi History, Republic History and the Imperial collection. You can also visit them on your own by the grand stair."},
}, "CoCoMuseumTourHandler", {underway = "You're welcome to join us. Follow along to the next exhibit. I return to the visitor hall after the Imperial gallery."})

register("cocoMuseumEditions", "Looking for something you saw in the galleries?", {
	{"What are these little spires?", "casts", "Study casts of the Jedi Temple. The original model is upstairs. Count the corner towers when you get there."},
	{"Where does the tour start?", "tour", "Here in the visitor hall. Look for Nemi Varo, our guide, between the counter and Ancient History."},
})
register("cocoAncientHistory", "The sanctuary stones arrived without a plan. Reassembling them took longer than carving some of our casts.", {
	{"How did you find their places?", "stones", "See the worn strip between the uprights? Visitors wore a path into the stone. That gave us the line of the sanctuary entrance."},
})
register("cocoNaturalHistory", "The gaps in the krayt mount are deliberate. We left the missing bones out.", {
	{"What should I look at first?", "ribs", "Start with the skull here, then follow the ribs on the full mount in the fossil nave. You can see where the chest narrows towards the tail."},
})
register("cocoArtGallery", "Take another step to one side. Bespin glass is a different piece from every angle.", {
	{"What else should I look for?", "art", "There's a painted eye on one wall and a small botanical study nearby. The big city scene is easiest to read from across the room."},
})
register("cocoArchive", "We keep the Temple and Senate records on the same floor. Their catalogues have very different ideas about the same dates.", {
	{"Where should I start?", "temple", "Start with the five-spired Temple model. Then find the delegation pod next door and look at how much of the platform is given over to the speaker."},
})
register("cocoFleet", "The hull on the central mount is a recognition model. The tables show how its silhouette was laid out.", {
	{"Where is the best view?", "bow", "Look straight along the bow first, then walk around to the flank. The command tower appears to rise as you move."},
})
register("cocoBoxOffice", "Welcome to the CoCo District Theatre. Are you looking for a seat?", {
	{"Is there an admission charge?", "admission", "Admission is open. Go through the inner doors and an usher will help you find a free chair."},
	{"Where can our party sit together?", "party", "The centre aisle divides the house into two banks. Ask the house usher before your party splits up."},
})
register("cocoTheatreUsher", "Mind the doors behind you. Do you need a hand finding your place?", {
	{"Where can I sit?", "seat", "Either bank of chairs is open. Keep the centre aisle clear and take an empty seat from the end of the row."},
	{"Where can I wait for a friend?", "foyer", "Use the chairs along the front of the lobby. You can see the entrance from there."},
})
register("cocoRepulsor", "Give the bench a little room. One nick in a field coil can keep a speeder on blocks all week.", {
	{"Which speeder is on the stand?", "av", "An AV-21. Walk around the display and sight along the underside. The repulsor assembly sits low against the hull."},
})
register("cocoDispatch", "Dispatch window. Passenger enquiries are over at the municipal shuttleport.", {
	{"What passes through here?", "cargo", "Instrument cases, exchange consignments, crates for the museum. The fragile loads wait for a separate lift."},
})

register("cocoCharter", "I'm checking the accession seal against the register. You can see the impression from your side of the table.", {
	{"Why are there two leaves?", "seal", "One for the member world and one for the Senate. The seal was struck across both before the copies were separated."},
})
register("cocoInstrument", "Steady there. I've just zeroed this gauge.", {
	{"What does the shop make?", "instruments", "Precision instruments. A speeder pilot can forgive a scratch in the finish. A bad reading on a repulsor gauge is another matter."},
})
register("cocoCafe", "Waiting for someone? This corner gives you a good view of the street.", {
	{"Where is Dex's Diner?", "diner", "Look along the boulevard for the low diner with the neon sign in its street window. Dex works there himself."},
})
