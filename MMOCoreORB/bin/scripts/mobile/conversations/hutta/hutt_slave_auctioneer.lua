local auctioneer = ConvoTemplate:new {
	initialScreen = "ledger",
	templateType = "Lua",
	luaClassHandler = "conv_handler",
	screens = {}
}

auctioneer:addScreen(ConvoScreen:new {
	id = "ledger",
	customDialogText = "Careful where you put your elbow. That's the only copy of today's ledger.",
	stopConversation = "false",
	options = {
		{"Why is that name crossed out?", "debt"},
		{"Only one copy? That's a risk.", "records"},
		{"I'll leave you to it.", "leave"}
	}
})

auctioneer:addScreen(ConvoScreen:new {
	id = "debt",
	customDialogText = "Half the dockhands in Bilbousa came in with a credit chip apiece. Paid her debt in full before I could strike the gong. Took me an hour to count it all.",
	stopConversation = "true"
})

auctioneer:addScreen(ConvoScreen:new {
	id = "records",
	customDialogText = "Two copies are a risk. Sooner or later somebody puts them side by side.",
	stopConversation = "true"
})

auctioneer:addScreen(ConvoScreen:new {
	id = "leave",
	customDialogText = "And take your elbow with you.",
	stopConversation = "true"
})

addConversationTemplate("hutt_slave_auctioneer", auctioneer)
