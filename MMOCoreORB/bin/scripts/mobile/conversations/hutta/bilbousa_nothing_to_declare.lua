local function add(story, id, text, options)
	story:addScreen(ConvoScreen:new {
		id = "nd_" .. id, leftDialog = "", customDialogText = text,
		stopConversation = options and "false" or "true", options = options or {}
	})
end

local function shared(page)
	page("away", "Not here. Come closer when it's quiet.")
	page("locked", "I need a working Master Smuggler. Come back with the profession active.")
	page("later", "Keep your voice down.")
end

-- Kett has a tow pin to sell in The Third Bell. Keep both subjects
-- available, including while that handoff is pending.
function addBilbousaTeaTopic(story)
	for _, screen in ipairs(story.screens) do
		if screen.id == "pin" or screen.id == "idle_purser" then
			table.insert(screen.options, {"Nothing to Declare. Have you ordered tea?", "nd_open"})
			if screen.stopConversation == "true" then
				screen.stopConversation = "false"
				table.insert(screen.options, {"I'll come back.", "nd_later"})
			end
		end
	end
	local function page(...) add(story, ...) end
	shared(page)
	page("open", "Tea?")
	page("idle_purser", "If the seal's broken you can take it straight back.")
	page("kett", "One tin. Still warm. You'd better leave the red string on. My boys open anything that isn't tied shut.", {
		{"Do you need a receipt with the supplier's name?", "nd_red"}, {"Give me a minute.", "nd_later"}
	})
	page("red", "A name? Why would I want a name? Listen. The customs tap records every request for a pilot's thumbprint. Find your buyer on the manifest, then follow the return wire.")
end

local story = ConvoTemplate:new {
	initialScreen = "nd_away", templateType = "Lua", luaClassHandler = "NothingToDeclareHandler", screens = {}
}
local function page(...) add(story, ...) end
shared(page)

-- A Professional Courtesy
page("offer", "Any fool can get a shipment past customs. I need someone who can get one into customs.", {
	{"What's being seized?", "nd_missing"}, {"Give me the job.", "nd_accept"}, {"No thanks.", "nd_later"}
})
page("missing", "One ship in three, all independents. The cargo turns up at auction the next morning. The pilots don't turn up at all. Somebody is handing out names.", {
	{"Where do I start?", "nd_accept"}, {"I'm out.", "nd_later"}
})
page("accept", "Take this tin to the Backstreet Fence near the port. Pesk is checking every parcel on the way. If he asks, it's tea for a wake. There's always one in Bilbousa.")
page("inspect", "Open it. Zelbo gets a taste of everything that comes through this lane.", {
	{"It's for a wake. Will you explain the broken seal to the widow?", "nd_bluff"},
	{"Ask the backstreet boys who covered your last bet.", "nd_favor"},
	{"Take 250 cash credits and let me pass.", "nd_bribe"}, {"I left the receipt in the cantina.", "nd_later"}
})
page("bluff", "The widow? She still has my good coat. Get that thing out of here.")
page("favor", "Tell the fence we're even. And tell him I'm through betting on the red skiff.")
page("bribe", "Two hundred and fifty. Finest tea I never tasted.")
page("poor", "That's a light purse. Bring 250 credits in cash or give me a better story.")
page("fence", "You were being followed. Vessa said you'd notice. The last three didn't.", {
	{"She sent Pesk?", "nd_test"}, {"What's actually in the tin?", "nd_recipe"}, {"Later.", "nd_later"}
})
page("test", "She wanted to know how you'd handle a badge. I wanted to know whether you'd let him touch the lid. There's a pickup in it.", {
	{"So what's the next delivery?", "nd_recipe"}, {"Wait.", "nd_later"}
})
page("recipe", "Sweetblossom, three portions. Use my press, crimp them cold. Heat spoils the marks in the wax. Take the white tin to Sola, blue to Daro, red to Kett. Remember who asks about the pilot.")

-- The Finest Tea on Nal Hutta
page("sola", "Set the white tin on the rail. If I put it on the table they'll count it against my stake.", {
	{"Shall I write up a delivery slip?", "nd_white"}, {"I'll come back.", "nd_later"}
})
page("white", "Just the weight. No names. The house pays my losses straight into a freight account. There's a little sun on every slip, even at midnight.")
page("daro", "Blue wax. Good. Before we open it I'll need the pilot's name, thumbprint and next port of call.", {
	{"For a tin of tea?", "nd_blue"}, {"Let me check.", "nd_later"}
})
page("blue", "A routine exemption. Put a thumb here. My terminal will send a copy to the buyer. Did I say buyer? I meant the duty office.")

-- The object of the inspection is to lose the marked case.
page("seize", "Back again? That crate's singing on my scanner. I'll clear it as a personal favor. Or shall I send it to the bonded yard?", {
	{"Wave it through. I'll owe you.", "nd_wave"},
	{"Confiscate it as ordinary contraband.", "nd_public"},
	{"Nothing to declare. File it under exempt freight M-77.", "nd_bond"},
	{"Don't stamp anything yet.", "nd_later"}
})
page("wave", "Cleared. What's the matter? You look as if you wanted me to take it. Bring the case back if you're ready to file a seizure.")
page("public", "The public auction? You'll lose that expensive lining. I'll hold the paperwork while you check the receiver on the seal.")
page("bond", "Contraband seized. Private impound, Shed Seven. There goes your tea. Funny how the man who wrote the exemption always ends up with the goods.")

-- Honor Among Scoundrels
page("partner", "That's my signature. Rell Vos. Long time since anyone used it. Did Vessa tell you we used to split a bunk and a cargo hold?", {
	{"You sold the flight plans.", "nd_confess"}, {"Don't go anywhere.", "nd_later"}
})
page("confess", "I sold times and berths to Daro. Vessa picked the crews. Ask who drew a line through every pilot who refused her cut. Keep my name off the wire and I'll give you the call that turns her runners around.", {
	{"Seal your name. Give me the call.", "nd_cover"},
	{"Your name stays on the record. I'll take my chances.", "nd_expose"}, {"I need time.", "nd_later"}
})
page("cover", "Two empty seats. Say it exactly like that. Vessa used to leave them for our dead.")
page("expose", "Then when those runners come, make sure you see both of them. One always hangs back.")
page("reckoning", "You had to open the second file, didn't you?", {
	{"Rell sold the list. You chose who went on it.", "nd_names"}, {"Give me time.", "nd_later"}
})
page("names", "I marked competitors for a customs delay. A day on the ground costs a pilot a contract. I never ordered a funeral. Doss kept the original ledger on Lok. Compare my marks with the dates they died.", {
	{"I'll go to Lok. Get the others on a secure line.", "nd_travel"}, {"Wait.", "nd_later"}
})
page("closed", "No flights to Lok right now. Stay here until the route reopens.")
page("travel", "Find Doss Karden south of Nym's stronghold. He's retired. His enemies aren't.")

-- The Kessel Connection
page("lok", "That's Vessa's seal. Two runners followed you here. I know that walk. They're coming for the original.", {
	{"I'll draw them out. Get the ledger.", "nd_engage"}, {"Hold it.", "nd_later"}
})
page("signal", "You brought a pair of runners with you. Know how to call them off?", {
	{"Two empty seats.", "nd_divert"}, {"I'll face them here.", "nd_engage"}, {"Wait.", "nd_later"}
})
page("divert", "They turned back. Rell always did know when to cut his losses. Take the ledger.")
page("engage", "On your left! Keep them here. I'll get the book.")
page("foot", "Get off that mount first. They'll follow you right through the gates.")
page("busy", "The runners broke away. Try me again when the dust settles.")
page("ambush", "Both of them. Don't leave one to come back for me.")
page("recover", "You see the little crosses? Vessa made them in blue. The red ones are death warrants. Different hands, same list.", {
	{"Give me the original ledger.", "nd_take"}, {"Keep it safe.", "nd_later"}
})
page("take", "There. Seven Suns paid customs for every cargo, then paid a hunter for every pilot. Take that to the meeting.")

-- The Art of the Deal
page("deal", "Daro's on the wire. The independent captains are listening. Doss's ledger proves who paid for the seizures. It also proves what I did. Who gets the routes?", {
	{"Vessa keeps the network, under the captains' terms.", "nd_terms_network"},
	{"Put the routes in my name.", "nd_terms_independent"},
	{"Let the Hutts buy the network.", "nd_terms_cartel"},
	{"Nobody signs yet.", "nd_later"}
})
page("terms_network", "I give every captain a vote and burn the blacklist. You keep the cylinder. The crews can raise 7,500 credits.", {
	{"Protect Vessa and the independents. Final.", "nd_network"}, {"Keep the line open.", "nd_later"}
})
page("terms_independent", "You keep the distribution routes, the access codes and every enemy I ever made. Nine thousand credits from the reserve. I walk away.", {
	{"Take control of distribution. Final.", "nd_independent"}, {"Not yet.", "nd_later"}
})
page("terms_cartel", "Daro bids twelve thousand credits for the captains' names and berths. He'll leave you the cylinder. He thinks it's blank. You know what happens to the pilots.", {
	{"Sell the network to the Hutts. Final.", "nd_cartel"}, {"No deal yet.", "nd_later"}
})
page("network", "First vote's in. They want to name the next ship after the ones we lost. It's going to need a long hull.")
page("independent", "Here are the codes. If someone offers you a silent partner, ask why he needs to whisper.")
page("cartel", "Daro's already calling roll. One of those captains taught me to fly.")
page("full", "Clear one slot for the authorization cylinder. Nobody gets paid until you can take it.")
page("working", "You still have a job to do.", {
	{"Mark my next stop.", "nd_mark"}, {"Call the whole thing off.", "nd_confirm"}, {"I'll finish it.", "nd_later"}
})
page("mark", "There. Check your datapad.")
page("confirm", "I'll burn your working papers. You'll start from the first tin again. Pesk keeps any cash you've paid him.", {
	{"Abandon Nothing to Declare.", "nd_withdraw"}, {"Leave it open.", "nd_later"}
})
page("withdraw", "We never met.")
page("lead", "I kept a rubbing of the cylinder in the heel of my boot. Looking for another run? Tessik Ro hires Master Smugglers by the seal press south of the starport, at -754, 1623. Tell him I sent you.", {
	{"Review the evidence for The Hutt Behind the Curtain.", "nd_record"}, {"Keep it hidden.", "nd_later"}
})
page("record", "An encrypted customs authorization cylinder.")
page("idle_pesk", "You can leave your bag closed if you leave your purse open.")
page("idle_fence", "They open spice tins at the port. Good thing I sell tea.")
page("idle_gambler", "I bet on the pilot. The house bets on the mechanic.")
page("idle_assessor", "I only record what comes through the port. What leaves is somebody else's problem.")
page("idle_doss", "Never tell a man what you're carrying until he's told you who sent him.")

addConversationTemplate("bilbousa_nothing_to_declare", story)
