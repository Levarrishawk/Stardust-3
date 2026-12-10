local t = ConvoTemplate:new {initialScreen="public",templateType="Lua",luaClassHandler="RaelBidderHandler",screens={}}
local function line(id,text,options)
	t:addScreen(ConvoScreen:new {id=id,customDialogText=text,options=options or {},stopConversation=options and "false" or "true"})
end
line("public","Keep this passage clear, please. Public departures are through the bend.")
line("check","[The baggage clerk counts the two of you with a pencil.] Two for collection?",{
	{"Two travelling together. We've got everything we came with.","checked"}
})
line("checked","Public line, then. Follow the curve to the transfer desk. [A door slams behind you. A man's voice just carries through it.] Yes, I said twenty-six.")
line("transfer","The woman with you. She looks ill. Should I call somebody from Arrivals?",{
	{"She's just heard her connection called. Can we go straight through?","through"}
})
line("through","[The attendant lifts the strap.] Go on. Have the usher in the main foyer show you the way out.")
line("exit","[The usher waves a family through.] Do you need directions too?",{
	{"Show her where the street doors are. I'll wait here.","safe"}
})
line("safe","Straight ahead. [Eri squeezes your arm.] He'll need his coat when he gets out. Check the board across the foyer. Twenty-six. Don't forget.")
line("missing","Where's the other passenger? Wait for her here. If you've lost each other, go back to the last person who let you through.")
line("resume","You were the two travelling together. She was waiting for you here.",{
	{"Offer Eri your arm again.","again"}
})
line("again","[She hooks her arm through yours.] Let's keep moving.")
line("delay","She's still coming through. Give it a moment and ask again.")
line("board","Departures are posted on the other side of the foyer, by the west passage.")
addConversationTemplate("crsc_rael_bidder",t)