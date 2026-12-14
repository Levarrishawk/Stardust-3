local template = ConvoTemplate:new {
	initialScreen = "", templateType = "Lua", luaClassHandler = "coruscant_racetrack_convo_handler", screens = {}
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

line("hello", "Welcome to the Lower City circuit. You have a vehicle, I trust? The last fellow ran the whole lap. I hadn't the heart to tell him.", {
	{"Put me on the starting list.", "ready"},
	{"Which way do I go?", "route"},
	{"What's the prize?", "prize"},
	records[1], records[2], {"Maybe later.", "leave"},
})
line("route", "Mount here. Join the lane between the red and green arches and ride east through green. Turn left at each marked corner. Come back past the crowd, through red and under green again. Stay on the same vehicle.", {
	{"I'll ride.", "ready"}, {"Another time.", "leave"},
})
line("prize", "Take first place on today's board and the circuit awards you a champion's badge and a Flare-S swoop deed. Once per rider, I'm afraid. The board clears at 22:10 standard time.", {
	{"Sign me up.", "ready"}, records[2], {"Maybe later.", "leave"},
})
line("ready", "You're entered. Mount a vehicle and take the green arch heading east within two minutes. Your clock starts as you cross the line.")
line("waiting", "You're still on the starting list. Look for the green arch just east of here.", {
	{"Withdraw my entry.", "cancelled"}, {"I'll get going.", "leave"},
})
line("cancelled", "Entry withdrawn. Your previous times stand.")
line("personal", "Here is your personal record.")
line("board", "These are the times to beat.")
line("closed", "Timing is unavailable. Please check back at the starting line.")
line("leave", "Mind the traffic.")

addConversationTemplate("coruscant_conversationtemplate", template)
