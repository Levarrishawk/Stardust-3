local function add(story, id, text, options)
	story:addScreen(ConvoScreen:new {
		id = "hc_" .. id, leftDialog = "", customDialogText = text,
		stopConversation = options and "false" or "true", options = options or {}
	})
end
local function shared(page)
	page("locked", "Five jobs. Come back when you've settled the Tin Finch, the Third Bell, Gorru's loans, Nothing to Declare and the Black List.")
	page("away", "Come closer. Wait until things quiet down.")
	page("idle", "Speak to Skye in the south booth. I have other business.")
	page("later", "Mind the door.")
	page("after", "You changed things here.", {{"Who made it through the night?", "hc_city"}, {"Take care.", "hc_later"}})
	page("city", "Checking the district reports.")
end

-- Append only to the relevant Tin Finch screens. Keep the original choices
-- and the Black List conversation available at the same booth.
function addBilbousaCurtainTopics(story)
	local subjects = {
		idle_gunner="What are you keeping count of?", trust="Five jobs. Who's keeping count?", exposed="Five jobs. Who's keeping count?",
		idle_scrapper="Who ordered the vocabulator?", idle_oddsman="Tell me about the red skiff.", flowers="Tell me about the red skiff."
	}
	for _, s in ipairs(story.screens) do
		if subjects[s.id] then
			table.insert(s.options, {subjects[s.id], "hc_open"})
			if s.stopConversation == "true" then
				s.stopConversation = "false"
				table.insert(s.options, {"Another time.", "hc_later"})
			end
		end
	end
	local function page(...) add(story, ...) end
	shared(page)
	page("open", "You got my message.")
	page("offer", "How many people have tried to kill you since you landed on Nal Hutta?", {
		{"I've lost count.", "hc_count"}, {"I'm busy.", "hc_later"}
	})
	page("count", "Funny. Somebody's been keeping a very accurate one. You saw the last name on Sorn's puck. I want to show you where the money came from.", {
		{"The Hutt Behind the Curtain. Open my five case files.", "hc_accept"}, {"Leave them sealed.", "hc_later"}
	})
	page("accept", "Slide over. I've got copies of everything. Talk to me again when you're ready to spread them out.")
	page("pieces", "You signed your own name to keep mine off that petition. I trust you. Put the five files here, starting with Taro's advance.", {
		{"Hold the black chit to the light.", "hc_chit"}
	})
	page("chit", "Seven points on the sun. The sixth is hollow. It's a punch mark for berth six, put there before anyone hired Taro.", {
		{"Lay the chit over Nima's embroidery.", "hc_map"}
	})
	page("map", "The hole lines up with a gate. One boat through the west intake every night. Nobody ever saw a boat come back loaded.", {
		{"Find the owner of that gate on Gorru's agreement.", "hc_agreement"}
	})
	page("agreement", "Seven Suns Trading Consortium. Gorru holds the mortgages, but one missed payment buys Seven Suns every mill in the district. What would make a mill miss payroll?", {
		{"A stolen tug. Now read the customs cylinder.", "hc_cylinder"}
	})
	page("cylinder", "Zelbo seizes the cargo. The same cargo sails straight through on an exemption signed M-77. And the people who object?", {
		{"Run Sorn's master puck against the shipping list.", "hc_puck"}
	})
	page("puck", "The smugglers die first. Then the hunters who traced the seizures. Seven Suns paid for every death. There's still a blank where the owner's name belongs.", {
		{"Get everyone still breathing on a secure channel.", "hc_connect"}
	})
	page("connect", "Give me a moment. Get back to me when the light goes green.")
	page("council", "The channel is open.", {{"What do we have on the last shipment?", "hc_crew"}})
	page("crew", "Someone sends a manifest.", {
		{"I'll tag it. Keep the channel open.", "hc_follow"}, {"Wait.", "hc_later"}
	})
	page("follow", "Follow the last loader from the northern lay-by. Let it get eight meters ahead. More than sixty and the tag goes cold.")
	page("scrapper", "M-77? A protocol unit. Fifteen years of voices in that head. The owner paid triple to make sure I never wiped it. He wanted it to remember who owed him what.", {
		{"Where did you send it?", "hc_address"}
	})
	page("address", "A private suite in the hotel. Check the delivery log outside. Whoever signed for it was taking bets with the same pen.")
	page("book", "I book races. If a certain guest prefers a certain color, that's his affair. Which ticket did you say you had?", {
		{"The winner's ticket.", "hc_wrong"}, {"Red. Dead last. Printed after the finish.", "hc_red"}
	})
	page("wrong", "Then collect at the public window. Check the finishing order before you try that again.")
	page("red", "Keep your voice down. Seven Suns buys the losing slips. I pay the bearer with the profits from a refinery that officially closed fifteen years ago.", {
		{"Give me the name on the suite.", "hc_reveal"}
	})
	page("reveal", "Morru the Hutt. Right beside me. He's been listening since you said 'red'.")
	page("working", "Here's the current lead.", {
		{"Mark it again.", "hc_mark"}, {"Close the case.", "hc_confirm"}, {"Thanks.", "hc_later"}
	})
	page("mark", "I've sent the coordinates.")
	page("confirm", "This burns our plans and resets this investigation. Your five earlier cases stay closed.", {
		{"Withdraw from the finale.", "hc_withdraw"}, {"Keep going.", "hc_later"}
	})
	page("withdraw", "I'll hang onto the originals. You know which booth.")
	page("siege", "We have time for two calls. Choose a relay.", {
		{"Mark the starport, cantina or Guild.", "hc_north"}, {"Mark the bank, bazaar or hotel.", "hc_south"},
		{"Repeat my waypoint.", "hc_mark"}, {"Withdraw.", "hc_confirm"}, {"Later.", "hc_later"}
	})
	page("north", "Cartel guns at berth six. An assassin in the cantina. Kessk and Venn have a recall from a dead man. Which call do you want?", {
		{"Starport", "hc_route_port"}, {"Cantina", "hc_route_booth"}, {"Guild", "hc_route_guild"}
	})
	page("south", "Gorru's losing the bank. Kavru is clearing the pens. The bookmaker's about to wipe M-77. Pick one.", {
		{"Bank", "hc_route_bank"}, {"Bazaar", "hc_route_pen"}, {"Hotel", "hc_route_hotel"}
	})
	for _, name in ipairs({"port","booth","guild","bank","pen","hotel"}) do
		page("route_" .. name, "The relay is marked. Your decision there counts. Come back for the next call.")
	end
	page("handled", "You already answered that one. Pick another call.")
	page("alliance", "The last reports are in.", {
		{"Who's helping at the mine?", "hc_team"}, {"Plan the assault.", "hc_orders"}, {"Withdraw.", "hc_confirm"}
	})
	page("team", "Waiting on the district teams.", {{"Plan the assault.", "hc_orders"}})
	page("orders", "Seli can kill the spare power feed. Taking the works intact means facing more security. Bring a group and gather in each room before touching the controls.", {
		{"Shut the refinery down.", "hc_break_up"}, {"Take the refinery intact.", "hc_take"}, {"Wait.", "hc_later"}
	})
	page("break_up", "Cut the presses. Copy the books first. Follow the airlock north and go west at the fork.")
	page("take", "Leave the presses running. If you kept a signed blank, ask M-77 about the original register. Start west of the airlock fork.")
end

local story = ConvoTemplate:new {
	initialScreen = "hc_away", templateType = "Lua", luaClassHandler = "CurtainHandler", screens = {}
}
local function page(...) add(story, ...) end
shared(page)
page("dinner", "Sit down. We have been doing business for some time.", {
	{"You own Gorru's loans. What else?", "hc_deeds"}
})
page("deeds", "Your name is in my accounts.", {{"And the dead hunters?", "hc_killers"}})
page("killers", "Someone had to settle the accounts.", {{"What's this dinner going to cost me?", "hc_offer_job"}})
page("offer_job", "A permanent seat beside me. Thirty thousand on delivery. Six loose ends, two you can handle yourself. My clerk has already sent the orders. Do try the fish.", {
	{"I'll give you the witnesses.", "hc_accept_job"}, {"Find someone else. I'm warning them.", "hc_refuse"},
	{"Take his pass and quietly signal Skye.", "hc_feign"}, {"I need a moment.", "hc_later"}
})
page("accept_job", "Give my clerk the names through the district relays. Keep my pass for the executive lift. A word of advice. Never trust an executioner who expects to inherit.")
page("refuse", "How admirable. Kharvek will have a sentry waiting at the lift. Run along to your friends. See how many you can save.")
page("feign", "There. A pass to my executive lift. Why is the gunner smiling? No matter. The orders are out.")
page("closed", "M-77 at your service. Please present Kharvek's codes at the vault terminal beside me before placing your call.")
page("vault", "M-77 connects the transport. Morru sighs. 'You've destroyed my guards, stolen my records and interrupted a perfectly agreeable evening. How much will it cost me to make this your problem?'", {
	{"Here are my terms.", "hc_offers"}, {"Hold the line.", "hc_later"}
})
page("signed", "The new shareholder is recognized.", {
	{"According to your own accounts, I already own it.", "hc_terms_eighth"},
	{"Consider the other offers.", "hc_offers"}, {"Hold the line.", "hc_later"}
})
page("offers", "The transport is still on the pad. Give M-77 a name. Whose seal goes on the books?", {
	{"The workers. A Free City.", "hc_terms_free"}, {"The captains. Honor Among Thieves.", "hc_terms_thieves"},
	{"Zirta. The Guild Always Collects.", "hc_terms_guild"}, {"Yours. Long Live the Cartel.", "hc_terms_cartel"},
	{"Wait.", "hc_later"}
})
page("terms_free", "Publish the archive, cancel the debts and deed the refinery to the workers. The returned payroll reserve pays 20,000.", {
	{"Release the records. This is final.", "hc_free"}, {"Wait.", "hc_later"}
})
page("terms_thieves", "Give the captains the routes and split the treasury. The monopoly ends. Your share is 24,000.", {
	{"Send the codes to the independent ships.", "hc_thieves"}, {"Wait.", "hc_later"}
})
page("terms_guild", "Transmit the archive and lock Morru's transport to the pad. Zirta offers 35,000 for the passenger.", {
	{"Deliver Morru to the Guild.", "hc_guild"}, {"Wait.", "hc_later"}
})
page("terms_cartel", "Seal the records, give Morru the remaining names and take your place as his lieutenant. He offers 30,000.", {
	{"Accept his terms.", "hc_cartel"}, {"Wait.", "hc_later"}
})
page("terms_eighth", "Morru falls silent. M-77 confirms your controlling interest, the signet and 28,000 in dividends. The Hutt clears his throat. 'Would you be interested in hiring an experienced financial adviser?'", {
	{"Assume control of Seven Suns.", "hc_eighth"}, {"Wait.", "hc_later"}
})
page("free", "M-77 reads the first entry in the new ledger. 'Balance due. Zero.'")
page("thieves", "Berth six requests permission to depart. For the first time in fifteen years nobody asks for a cut.")
page("guild", "Zirta comes over the channel. 'Leave the engines running. The Guild will pay for the fuel.'")
page("cartel", "Morru laughs. 'The seat beside me is yours. The last holder sat with his back to the door.'")
page("eighth", "M-77 turns to you. 'Shall I have the former owner's things sent to the hotel?'")
page("full", "Make room in your inventory and speak to me again. Nothing has been transferred.")
if addBilbousaHouseTopics then addBilbousaHouseTopics(story, true) end
addConversationTemplate("bilbousa_hutt_behind_the_curtain", story)
