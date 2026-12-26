local story = ConvoTemplate:new {
	initialScreen = "away", templateType = "Lua", luaClassHandler = "ThirdBellHandler", screens = {}
}

local function page(id, text, options)
	story:addScreen(ConvoScreen:new {
		id = id, leftDialog = "", customDialogText = text,
		stopConversation = options and "false" or "true", options = options or {}
	})
end

page("away", "Too many eyes. Come closer when it's quiet.")
page("later", "Walk away slow.")
page("working", "Keep your voice down.", {
	{"Show me where I'm going again.", "directions"},
	{"Call it off.", "confirm"}, {"I'll see it through.", "later"}
})
page("directions", "I've put it on your map. Don't stand here looking at it.")
page("confirm", "I'll tell them to scatter and burn the roll. We'll have to start over with the lift.", {
	{"Abandon The Third Bell and discard my progress.", "withdraw"}, {"Keep the plan.", "later"}
})
page("withdraw", "Give us a day and we'll find another pin.")
page("full", "Make room for Nima's embroidery in your pack. We can settle this when you come back.")

-- A Broken Lift
page("offer", "That lift was working yesterday. Today it needs a pin. Tomorrow Yorssk will sell me the spare I turned on his lathe. Third time this month.", {
	{"What's riding on that lift?", "ramp"}, {"I'll find you a pin.", "accept"}, {"You're on your own.", "later"}
})
page("ramp", "Two military loaders. We stripped the guns, fitted bunks and built a ramp down into a refinery that's been dead ten years. The first shift went down. Nobody rode back up.", {
	{"Why fix it?", "reason"}, {"I'll get the pin.", "accept"}, {"I can't get involved.", "later"}
})
page("reason", "I can stop the cage level with the laundry chute if I have a pin that'll hold. Siv and Bran have one chance to get off before it drops underground.", {
	{"Count me in.", "accept"}, {"Too risky.", "later"}
})
page("accept", "Ask Kett in the salvage yard for a tow pin. Tell her Nub needs the kind with a hole for a split ring.")
page("pin", "A split ring? I pulled one out of a tug's winch this morning.", {
	{"Show me the maker's stamp.", "stamp"}, {"Nub needs it now.", "take_pin"}, {"Later.", "later"}
})
page("stamp", "Seven Suns Trading Consortium. Nice clean letters over an old military part number. Someone's paying good money to make troop carriers look like mill equipment.", {
	{"I'll take it.", "take_pin"}, {"Give me a minute.", "later"}
})
page("take_pin", "Take it. Tell Nub the ring's bent on purpose. It'll catch just short of the bottom.")
page("fit", "Hear that click? That's a way out. Now we need to know which side of the cage faces the chute.", {
	{"Who's been down there and come back?", "weaver"}, {"I should go.", "later"}
})
page("weaver", "Dena cut the gallery. Ree drove the first load. Nima stitched their turns into a hem so Yorssk couldn't beat the directions out of either one. Find her mending basket outside the west wall of the bazaar pen.")

-- The Night Shift
page("load", "Nima sent you? Good. Pell's packed bread for two. I've room under the crust for either the stamped passes or a dog whistle.", {
	{"What do they do?", "kit"}, {"Hide the passes.", "papers"}, {"Pack the whistle.", "whistle"}, {"Let me think.", "later"}
})
page("kit", "The passes make you a freight crew. The whistle sends the akk dog east and the poor fool holding its lead goes with it. Either way, take them west on foot.", {
	{"We'll bluff our way through.", "papers"}, {"Send the dog the wrong way.", "whistle"}, {"Later.", "later"}
})
page("papers", "Sign both passes 'M-77'. The gate boys know that stamp better than their mothers' faces. Slip the loaf into Nima's basket.")
page("whistle", "Two short blasts for the kennels. One long one means come here, so mind how you breathe. Leave the loaf in Nima's basket.")

-- Missing from the Manifest
page("broker", "Two names and an hour. That's all I want. Four thousand credits. You can even keep the pretty piece of sewing.", {
	{"Who pays that much for two workers?", "price"}, {"Let's hear the terms.", "terms"}, {"No deal. Give me the roll.", "retract"}
})
page("price", "The hotel sends me unpaid mill accounts. I send Seven Suns a shift. The gentleman behind the curtain gets his factory for the price of a bad loan. You'll forgive me if I don't say which gentleman.", {
	{"And if I give you their names?", "terms"}, {"I'll put them on the freight list instead.", "retract"}
})
page("terms", "Siv and Bran go straight down the shaft under guard. No third bell. No boat. Once I stamp this, you can't take it back.", {
	{"Sell them out for 4,000 credits.", "sold"}, {"Keep their names back. Return to the register.", "retract"}
})
page("sold", "Two more on the night shift. Take your money. And if you see a lamp blink three times across the river, pay it no mind.")
page("retract", "Keep the paper. If two names go missing, I'll start with the one holding the pen.")

-- Beyond the River
page("ashore", "Siv wants to talk. Bran wants to be a name nobody knows. I can do both. I can't promise the Guild won't trace a recording back to this landing.", {
	{"What did Siv see?", "account"}, {"Keep the refuge secret. Burn the roll.", "home"},
	{"Send Siv's statement to the Guild without the route.", "testify"}, {"Hold the boat.", "later"}
})
page("account", "She welded bunks into the loaders. A droid signed every order M-77. Beneath the river there's a second works, lights on all night. She saw the hotel seal on its payroll.", {
	{"No record. Take them home.", "home"}, {"Let Siv go on record. Leave Bran out.", "testify"}, {"Wait.", "later"}
})
page("home", "Watch the ash on the water. That's the last anyone will read of them. Nima left you the hem and the boatmen put together three thousand for the crossing.")
page("testify", "The Guild has Siv's voice. Bran's name and the landing stayed off the wire. The boatmen owe you three thousand. Take the hem too.")
page("lead", "I kept a pattern under the bench in case you lost the cloth.", {
	{"Show me what we have on the Hutt behind the curtain.", "record"}, {"Keep it safe.", "later"}
})
page("record", "Start at the seven-pointed sun.")
page("idle_purser", "People pay twice for salvage here. Once to lose it and once to get it back.")
page("idle_loader", "Eat half. Save the rest for the night shift. That's what Pell always says.")
page("idle_broker", "Every hour that lift stands still, somebody owes me another hour.")
page("idle_bell_pilot", "I make one crossing after third bell. If anybody asks, I make none.")
page("safe", "Two bowls less at Pell's table tonight. Two more at mine. Ask Tev Anlo beside the landing about the next crossing.")
page("empty", "We waited until the tide turned. Nobody came. Want to put it right? Talk to Tev Anlo beside the landing.")

if addBilbousaTeaTopic then addBilbousaTeaTopic(story) end
addConversationTemplate("bilbousa_third_bell", story)
