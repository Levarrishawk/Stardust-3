local function register(name, screens)
	local convo = ConvoTemplate:new {
		initialScreen = "hello", templateType = "Lua", luaClassHandler = "conv_handler", screens = {},
	}
	for _, line in ipairs(screens) do
		convo:addScreen(ConvoScreen:new {
			id = line[1], customDialogText = line[2], options = line[3] or {},
			stopConversation = line[3] and "false" or "true",
		})
	end
	addConversationTemplate(name, convo)
end

register("senateGroundsScreening", {
	{"hello", "Visiting the Senate? Either lane is open. If you're meeting a delegation, have the name of its office ready.", {
		{"What do I do with my bag?", "bag"}, {"Where do I go after the scan?", "doors"},
		{"Thank you, officer.", "bye"},
	}},
	{"bag", "Use the safe deposit terminal outside for weapons or contraband. If the detector finds anything, step back outside within twenty seconds. Deposit the items before you come through again. The marked passage on your left is for people coming out."},
	{"doors", "Straight up the steps to the public entrance. If you've come to deliver a petition, ask for the registry clerk here on the forecourt."},
	{"bye", "Safe passage."},
})

register("senateGroundsDelegate", {
	{"hello", "Can we talk here? Once we go up those steps my aide will hand me the division list, and that'll be the end of my morning.", {
		{"What brings you to the Senate today?", "hearing"}, {"Do senators use the checkpoint too?", "inspection"},
		{"I'll let you get to the chamber.", "bye"},
	}},
	{"hearing", "Docking fees. A delegate from a port world calls them revenue. A delegate from a farming moon calls them the price of supper. I'd like both of them to speak before we vote."},
	{"inspection", "Every sitting. My seal gets me a seat in the chamber. It doesn't get my case through that arch any faster."},
	{"bye", "Good day. If the gallery stays open, you might hear what becomes of that vote."},
})

register("senateGroundsRegistry", {
	{"hello", "Are you here to be heard, or to hear someone else? Those are two rather different queues.", {
		{"I came to listen.", "gallery"}, {"What does the registry do?", "registry"},
	}},
	{"gallery", "Take the main doors at the top of the steps. Keep your delegation papers handy if you're joining a party inside."},
	{"registry", "We put petitions on the record. It helps to name the world affected on the first page. You'd be surprised how many people write only 'home'."},
})
