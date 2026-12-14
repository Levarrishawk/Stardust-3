local template = ConvoTemplate:new {
	initialScreen = "", templateType = "Lua", luaClassHandler = "bilbousa_circuit_convo_handler", screens = {}
}

local function line(id, text, options)
	template:addScreen(ConvoScreen:new {
		id = id, leftDialog = "", customDialogText = text,
		stopConversation = options and "false" or "true", options = options or {}
	})
end

local records = {
	{"What's my personal best? [Collect any held deed.]", "personal"},
	{"Show me today's five fastest laps.", "board"},
}

line("hello", "Welcome to the Bilbousa Circuit. Have your vehicle ready. The moment you give the word, I start the clock.", {
	{"Start the clock.", "ready"},
	{"Which way do I go?", "route"},
	{"What's the prize?", "prize"},
	{"Who runs this race?", "history"},
	records[1], records[2], {"Maybe later.", "leave"},
})
line("history", "Gardulla the Hutt commissioned this circuit thirty-five years ago. I keep the times. I'm quite happy to let someone else handle the wagers.", {
	{"Show me the route.", "route"}, records[2], {"Goodbye.", "leave"},
})
line("route", "Ride northeast, then turn northwest for the second marker. Swing southwest, then southeast. At the fourth marker, head east back to me. Stay on the same vehicle and finish within the hour.", {
	{"Start the clock.", "ready"}, {"Another time.", "leave"},
})
line("prize", "Beat today's fastest lap and you'll earn the champion's badge and a Desert Skiff deed. Once per rider. The board clears at 22:10 standard time.", {
	{"Start the clock.", "ready"}, records[2], {"Maybe later.", "leave"},
})
line("ready", "You're on the clock. Mount up and ride northeast to the first marker!")
line("waiting", "The clock is still running. Follow the marker on your datapad.", {
	{"Withdraw my entry.", "cancelled"}, {"I'll get going.", "leave"},
})
line("cancelled", "Entry withdrawn. Your previous times stand.")
line("personal", "Here is your personal record.")
line("board", "These are the times to beat.")
line("closed", "Timing is unavailable. Please check back at the starting line.")
line("leave", "Mind the traffic.")

addConversationTemplate("hutta_conversationtemplate", template)
