local story = ConvoTemplate:new {
	initialScreen="away", templateType="Lua", luaClassHandler="BilbousaGuildHandler", screens={}
}
local function page(id, text, options)
	story:addScreen(ConvoScreen:new {
		id=id, leftDialog="", customDialogText=text,
		stopConversation=options and "false" or "true", options=options or {}
	})
end

page("away", "Come back to the desk when the shooting stops.")
page("skill", "I issue these warrants to Master Bounty Hunters. The public terminals are still open.")
page("list", "See Zirta Besadii at the back of the Guild. Finish The Black List before you ask for an elite warrant.")
page("later", "Keep a copy of everything.")
page("offer", "One warrant at a time.", {
	{"Show me the pursuit files.", "pursuit"},
	{"Who brought reinforcements?", "siege"},
	{"Read me my record.", "ledger"},
	{"Redeem Guild tokens.", "store"},
	{"I'm just looking.", "later"}
})
page("pursuit", "A face, a signal, a scrap of metal. Sometimes that's all we get.", {
	{"The Ghost of Lok", "brief_ghost"},
	{"The Collector on Tatooine", "brief_collector"},
	{"The Surgeon", "brief_surgeon"},
	{"The Last Witness", "brief_witness"},
	{"Back to dispatch.", "offer"}
})
page("siege", "A crew can share the fight. Each hunter takes the same warrant, follows the lead and stands within 32 meters of the marker when you start.", {
	{"The Spice Widow", "brief_widow"},
	{"The Iron Apostle", "brief_apostle"},
	{"The Swamp King", "brief_king"},
	{"The Butcher of Bilbousa (group)", "brief_butcher"},
	{"Back to dispatch.", "offer"}
})
page("ledger", "Your record.", {{"Back to dispatch.", "offer"}})
page("store", "Guild issue.", {
	{"Spend 3 tokens on a weapon rack.", "rack"},
	{"Spend 6 tokens on a hunting trophy.", "trophy"},
	{"Back to dispatch.", "offer"}
})
page("rack", "Checking the armory.")
page("trophy", "Checking the trophy case.")
page("short", "You need a few more tokens for that one.")
page("full", "I couldn't issue the piece. Check your pack. Your tokens are still on the books.")
page("issued", "It's in your pack. Don't put it over the bed.")
page("closed", "No live warrant.", {{"Show me another.", "offer"}})
for _, job in ipairs({"ghost", "widow", "collector", "surgeon", "apostle", "king", "witness", "butcher"}) do
	page("brief_" .. job, "Warrant terms.", {{"Issue the warrant.", "take_" .. job}, {"Another file.", "offer"}})
	page("take_" .. job, "Signed.")
	page("pay_" .. job, "Let's see the evidence.", {{"File my claim.", "cash_" .. job}, {"Hold my pay.", "later"}})
	page("cash_" .. job, "Paid.")
end
page("working", "The clock is running.", {
	{"Mark my next stop.", "remind"}, {"I want out.", "cancel"}, {"I'll finish the job.", "later"}
})
page("remind", "Check your datapad. If a port is closed, the warrant can wait.")
page("cancel", "Return this warrant and you forfeit this run and its fee.", {
	{"Return it.", "drop"}, {"I'll keep it.", "later"}
})
page("drop", "Your name is off the assignment.")
addConversationTemplate("bilbousa_guild_contracts", story)
