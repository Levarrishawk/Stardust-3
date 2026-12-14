local template = ConvoTemplate:new {
	initialScreen = "", templateType = "Lua", luaClassHandler = "IsbRostrumHandler", screens = {}
}
local function line(id, text, replies)
	template:addScreen(ConvoScreen:new {
		id = id, leftDialog = "", customDialogText = text,
		stopConversation = replies and "false" or "true", options = replies or {}
	})
end

line("opening", "Do you know what this room was built for, Captain?", {
	{"Continuity of government.", "charter"},
	{"Give me a moment.", "wait"},
})
line("charter", "They built this place in the High Republic. The Chancellor. The Senate. The courts. Eleven hundred people entrusted with the preservation of twenty-five thousand years of civilization. They were to come here if Coruscant fell.", {
	{"Coruscant never fell.", "reply"},
})
line("reply", "Didn't it?", {
	{"Deputy Director Kest, you are relieved of your duties.", "objection"},
	{"[Step back from the rostrum.]", "wait"},
})
line("objection", "Record my objection. Clear the chamber.")
line("wait", "The chair will wait.")
line("restricted", "The floor is closed.")

addConversationTemplate("isb_rostrum", template)
