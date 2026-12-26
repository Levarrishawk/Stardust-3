local function add(story, name, text, options)
	story:addScreen(ConvoScreen:new {
		id="sp_" .. name, leftDialog="", customDialogText=text,
		stopConversation=options and "false" or "true", options=options or {}
	})
end

-- Registered before Tin Finch. Its clerk still handles freight disputes
-- and the missing tug while a player is negotiating this permit.
function addBilbousaSpiceDesk(story)
	local function page(...) add(story, ...) end
	page("away", "Step up to the desk when you're ready.")
	page("toll", "Three drivers, three claims and one seal. Zelbo calls that two claims too many. Put it on the public board for the families, or I can keep your name and route off it.", {
		{"File for the drivers in public.", "sp_public"},
		{"Give me a private salvage permit.", "sp_private"},
		{"I have other business at the desk.", "sp_other"}
	})
	page("bond", "A second signature! I can seal the route under bond and still file for the families. You get 300 extra credits for the paperwork. I get to tell Zelbo I followed his rules.", {
		{"File under bond. Protect the route and the families.", "sp_escrow"},
		{"File the names in public instead.", "sp_public"},
		{"Keep the entire claim private.", "sp_private"},
		{"I have other business at the desk.", "sp_other"}
	})
	page("public", "Names on the board. Tell the settlement in time and the families can pool their claims. The wreck's southwest of the old mine.")
	page("private", "Your route stays private. So do the names of the dead. Nobody can claim a share without a public record. Try the wreck southwest of the mine.")
	page("escrow", "Their claim goes up, your route stays sealed. Now warn the settlement before they draw another tank. Start at the wreck southwest of the mine.")
	page("other", "Which ship?")
end

local story = ConvoTemplate:new {initialScreen="sp_away", templateType="Lua", luaClassHandler="BilbousaSpiceHandler", screens={}}
local function page(...) add(story, ...) end
page("away", "Come back when it's safe to talk.")
page("later", "Keep the lid on it.")
page("offer", "They're opening spice tins at the port. Luckily for us, this one's tea. Take it to Tova Rel in the bazaar. Tell her it's for the night shift. If she reaches for the kettle, stop her.", {
	{"A nice cup of tea. How much trouble can that be?", "sp_accept"},
	{"Try another courier.", "sp_later"}
})
page("accept", "Three drivers took that road this morning. All I got back was a tin with somebody's teeth marks in the lid. Tova knows her brother's handiwork.")
page("idle_vendor", "I sell tea. You want a story, talk to the Spice Runner near the starport.")
page("tea", "The night shift? My brother always said he'd get word to me if the run went bad. See the blue grit under the lid? Blue Wake. His convoy was carrying it dry. Why is it in the tea?", {
	{"I can look for the convoy. What do I need?", "sp_ticket"},
	{"Put the kettle away. I'll come back.", "sp_later"}
})
page("ticket", "A replacement seal from the freight press and a permit from Zelbo's clerk. Put the drivers' names on record if you can. Those families can't afford another funeral.")
page("idle_witness", "I keep an empty canteen by the door. It reminds me what I owe the fool who forgot to fill it.")
page("witness", "Iri Vale, relief driver. I missed the convoy by a minute. Someone plumbed the spice washer into the drinking line. I sent a warning out in a tea tin. Two gangs are guarding what's left.", {
	{"How do I get past them and the spiders?", "sp_engine"},
	{"Keep your head down.", "sp_later"}
})
page("engine", "The spiders follow engines. Use the crash recording or flush the sump. Both captains were promised every last tin. Put them on the same channel and listen to the fun.")
page("working", "There's still work to do.", {
	{"Mark the next stop again.", "sp_mark"}, {"I want to back out.", "sp_manage"}, {"I'll get moving.", "sp_later"}
})
page("manage", "If you pull out, the permit and the claim go with you. You'll have to start over with the tin.", {
	{"Withdraw this job.", "sp_withdraw"}, {"Keep the job and mark the next stop.", "sp_mark"}, {"I'll keep going.", "sp_later"}
})
page("mark", "There. I've marked it for you.")
page("withdraw", "I'll let Tova know. Try me again if you change your mind.")
local function settlement(name, joint)
	local offers = {
		{"Give the cargo to the Freebooters. (7,200 credits)", "sp_fleet"},
		{"Sell Zelbo the shipment and contract. (9,200 credits)", "sp_cartel"},
		{"Destroy the stock and publish the evidence. (5,800 credits)", "sp_burn"}
	}
	if joint then table.insert(offers, {"Back the families' joint claim. (8,400 credits)", "sp_compact"}) end
	table.insert(offers, {"Hold the shipment. I need to think.", "sp_manage"})
	page(name, "Who gets the shipment?", offers)
end
settlement("cut", false)
settlement("deed", true)
page("fleet", "The Freebooters are hauling water for free. They made me write that down. Apparently it could be the first time.")
page("cartel", "Zelbo sent us a crate of bottled water as a thank you. There's an invoice under the lid.")
page("burn", "I watched Tova read the contract out loud in the market. Three names, then the name of the Hutt who paid for it. You could hear a spoon drop.")
page("compact", "Tova's got the keys to the water carts. She put her brother's name on the first one. Tomorrow the families set the price.")
page("after", "Ask about the salvage crew.", {{"How do I get back in?", "sp_salvage"}, {"Another time.", "sp_later"}})
page("salvage", "Mine at 1519, 4285. Go west to receiving, south to processing, then southeast and south to the junction. West for the sump. Each veteran signs there. Clear both rooms for 2,400 credits each, once an hour.")
addConversationTemplate("bilbousa_the_price_of_spice", story)
