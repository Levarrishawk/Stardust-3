local story = ConvoTemplate:new {
	initialScreen="away", templateType="Lua", luaClassHandler="BilbousaMenagerieHandler", screens={}
}
local function page(id, text, options)
	story:addScreen(ConvoScreen:new {
		id=id, leftDialog="", customDialogText=text,
		stopConversation=options and "false" or "true", options=options or {}
	})
end
page("away","Come closer once it's safe.")
page("locked","I need someone with the right training.")
page("later","The offer stands.")
page("after","I've heard from the Red Gate.")
page("full","Make room for a keepsake first. I'll hold the paperwork and your pay.")
page("working","How far did you get?",{
	{"Mark my next stop again.","remind"},{"Give this job to somebody else.","cancel"},{"I'll see it through.","later"}
})
page("remind","Check your datapad.")
page("cancel","If you withdraw, you'll have to start this job from the beginning. Still want out?",{
	{"Yes. Take me off the job.","drop"},{"I'll keep my place.","later"}
})
page("drop","I'll put your tools away.")
page("offer_smith","Ever seen a full charge smoke?",{
	{"Let me inspect the stunner.","take_smith"},{"Seal it up for now.","later"}
})
page("take_smith","Use the evidence chest.")
page("offer_handler","Have you got a little patience?",{
	{"I'll find your missing anooba.","take_handler"},{"I can't take her yet.","later"}
})
page("take_handler","Check the register.")
page("buyer","The Freebooters wanted empty cases. A palace dealer wanted the insides. Why sell once when I can sell twice?",{
	{"Show me the salvage ticket for RG-19.","ticket"},{"I'll come back.","later"}
})
page("dealer","I delivered the crate. The contract said nothing about having to leave anything in it.",{
	{"Who took Nix? Hand me the keeper's whistle.","whistle"},{"Keep talking later.","later"}
})
page("both","Two receipts for the same number. Which one are you holding?",{
	{"The Guild's. Show me the RG-19 salvage ticket.","ticket"},{"The palace's. Where's Nix? Give me the whistle.","whistle"}
})
page("ticket","Take a clean blank from the parts locker by the garage wall, just southeast of here. Leave the charged stock alone. Those customers come back.")
page("whistle","The bookie paid me to divert her to the Red Gate. She got loose by the feed sacks. Two soft calls. If she flattens her ears, give her space.")
page("factor","I'm in salvage. I buy whatever people leave behind.")
page("trust","Nix flattens her ears. The whistle is still in your raised hand. She watches it, trembling.",{
	{"Put the whistle away and lower an open hand.","palm"},{"Reach for the collar.","flinch"},{"Give her time.","later"}
})
page("flinch","Nix backs away, ears pinned. Let her make the first move.")
page("palm","Nix sniffs your palm. One ear comes up. The other points south toward the flags.",{
	{"Turn south and wait for her to join you.","walk"},{"Give her a moment.","later"}
})
page("walk","Nix comes up beside your knee. Walk south to the transport gate or use the padded carrier at the blind.")
page("following","Nix rests her chin against your hand. The transport gate is south of here.")
page("other","The anooba keeps her eyes on another handler.")
page("issue","A stunner with a full charge, a dozen empty cages and a book of names. Anybody can copy the case. Who gets the release pattern?",{
	{"Register it with the Guild for every hunter to check.","guild"},
	{"Sell it to the Freebooters. Let them collect from the suppliers.","pirates"},
	{"Pass the pattern to the Third Bell for the next transport.","bell"}
})
page("guild","I'll put one by every issue desk. Next hunter to bring me a hot barrel gets a very long interview.")
page("pirates","The pirates sent a receipt. They charged the bookie for the return of his empty cases. Twice.")
page("bell","A boatman came for it at dawn. He had a child's drawing of a cage. He asked me where to put the door.")
page("home","Nix is asleep. Vurgo wants delivery, the marsh is still there, and I have the keys to an empty yard. What do I write in the book?",{
	{"Deliver her to Vurgo with public inspections and a ban on fighting.","palace"},
	{"Write 'lost in transit'. Let her go home to the marsh.","wild"},
	{"Make the quiet pen a sanctuary. Give the other rescues a home.","refuge"}
})
page("palace","I made him sign in front of the kitchen staff. Nobody in that room can keep a secret.")
page("wild","A little way into the reeds she stopped and looked back. Then somebody answered her call.")
page("refuge","I'll need a feed budget. Let's start by sending the bill to the ten names in that book.")
addConversationTemplate("bilbousa_menagerie",story)
