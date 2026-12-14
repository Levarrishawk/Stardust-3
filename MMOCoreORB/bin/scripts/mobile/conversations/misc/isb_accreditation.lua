local template = ConvoTemplate:new {
	initialScreen = "", templateType = "Lua", luaClassHandler = "IsbAccreditationHandler", screens = {}
}
local function line(id, text, replies)
	template:addScreen(ConvoScreen:new {
		id = id, leftDialog = "", customDialogText = text,
		stopConversation = replies and "false" or "true", options = replies or {}
	})
end

line("welcome", "Office of Accreditation. Your credentials, please.", {
	{"[Present Imperial credentials.]", "authority"},
	{"I'll come back.", "wait"},
})
line("authority", "I regret that the issuing authority is unknown to the Republic. Do you have a departmental reference?", {
	{"[Show the stores number on Meero's claim.]", "accredit"},
	{"Give me a moment.", "wait"},
})
line("accredit", "Civil Supply. One replacement. Welcome back. Your predecessor left for lunch a hundred and forty-three years ago. I have been keeping the desk. Index Nine has the evacuation register. Straight down the central aisle.")
line("filed", "Your detail is already accredited. You'll find the evacuation register with Index Nine, straight down the central aisle.")
line("wait", "Of course. I shall be here.")
line("restricted", "I'm afraid I cannot accredit you at this time.")

addConversationTemplate("isb_accreditation", template)
