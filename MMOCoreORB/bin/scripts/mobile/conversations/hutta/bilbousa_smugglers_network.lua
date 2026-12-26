local story = ConvoTemplate:new {
	initialScreen="away", templateType="Lua", luaClassHandler="BilbousaNetworkHandler", screens={}
}
local function page(id, text, options)
	story:addScreen(ConvoScreen:new {
		id=id, leftDialog="", customDialogText=text,
		stopConversation=options and "false" or "true", options=options or {}
	})
end

page("away", "Try again when the coast is clear.")
page("skill", "My buyers deal with Master Smugglers. Come back when you hold the title.")
page("customs", "Ask Vessa Renn about Nothing to Declare. Settle her customs business before you ask to see my books.")
page("later", "Keep your head down.")
page("offer", "One run at a time.", {
	{"Let me see the cargo book.", "cargo"},
	{"What needs a personal touch?", "field"},
	{"Read me my tally.", "ledger"},
	{"Just passing through.", "later"}
})
page("cargo", "Half the goods in this town arrive by accident. The other half arrive by you.", {
	{"Contraband to Lok", "brief_contraband"},
	{"Restricted freight", "brief_freight"},
	{"A specialty spice order", "brief_spice"},
	{"Stolen Imperial equipment", "brief_imperial"},
	{"Back to the books.", "offer"}
})
page("field", "Some of my customers prefer to pay for a pair of hands.", {
	{"Recover an impounded shipment", "brief_impound"},
	{"Slice a cartel safe", "brief_safe"},
	{"Extract an informant", "brief_informant"},
	{"Back to the books.", "offer"}
})
page("ledger", "Paid runs.", {{"Back to the books.", "offer"}})
page("closed", "That buyer is laying low.", {{"Another run, then.", "offer"}})
for _, job in ipairs({"contraband", "impound", "safe", "freight", "spice", "informant", "imperial"}) do
	page("brief_" .. job, "Terms of the run.", {
		{"I'll take it.", "take_" .. job}, {"What else is there?", "offer"}
	})
	page("take_" .. job, "Booked.")
	page("pay_" .. job, "Your buyer checked in.", {
		{"Pay me.", "cash_" .. job}, {"Hold it for me.", "later"}
	})
	page("cash_" .. job, "Paid in full.")
end
page("working", "The buyer is waiting.", {
	{"Mark my next stop again.", "remind"},
	{"I want out.", "cancel"},
	{"I'll get it done.", "later"}
})
page("remind", "Check your datapad. If the route is closed, come back when the port reopens.")
page("cancel", "Walk away and you lose this run and its fee. The inspector will remember your papers.", {
	{"Cancel this run.", "drop"}, {"Keep my place.", "later"}
})
page("drop", "The buyer can wait. Come back when you're ready.")
addConversationTemplate("bilbousa_smugglers_network", story)
