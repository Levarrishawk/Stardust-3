local story = ConvoTemplate:new {
	initialScreen="away", templateType="Lua", luaClassHandler="BilbousaTradeHandler", screens={}
}
local function page(id, text, options)
	story:addScreen(ConvoScreen:new {
		id=id, leftDialog="", customDialogText=text,
		stopConversation=options and "false" or "true", options=options or {}
	})
end
page("away", "Come closer once it's safe to talk.")
page("hidden", "We're waiting for the boat. Talk to Tev Anlo at the landing west of Bilbousa after The Third Bell.")
page("locked", "We need someone trained for this.")
page("later", "I'll be here when you're ready.")
page("after", "You're welcome by the fire.")
page("full", "I want you to have something. Make room in your pack and come back. The choice is still yours.")
page("working", "How's it coming?", {
	{"Mark the next stop again.", "remind"},
	{"Someone else will have to take this job.", "cancel"},
	{"I'll get back to it.", "later"}
})
page("remind", "There. Check your datapad.")
page("cancel", "You'll have to start this job from the beginning if you come back. Still want to leave it?", {
	{"Yes. Take my name off the shift.", "drop"}, {"I'll keep my place.", "later"}
})
page("drop", "I'll put the tools back.")
page("offer_medic", "Can you hear that?", {
	{"Let me check both pulses.", "take_medic"}, {"I'd better fetch Vori.", "later"}
})
page("take_medic", "Use the reader by the clinic.")
page("exam", "You've got M-77 on the screen. That's the mark they put on freight. Did they put it in me?", {
	{"May I run the scan again with your coat off?", "remove"},
	{"Let's wait until you're ready.", "later"}
})
page("remove", "One pulse. Oh, thank the river. Now look at my coat on the chair. It still thinks it's alive! Who signed for these things?")
page("care", "There's a queue halfway to the fire. If it works on me, they'll let you near them. Tell me what it does.", {
	{"It quiets the strip. May I patch your coat first?", "treat"},
	{"Keep the coats off until I come back.", "later"}
})
page("treat", "One beat. Mine. Hear that? The others want their patches too. When you're done, come back. We need to talk about the file.")
page("file", "Six clean readings. The file could prove the mill's charging relief money for dead workers. It could also tell a catcher which boat to follow.", {
	{"Send the Guild the strip and bill. Leave out the names.", "report"},
	{"Destroy the key. Nobody gets a patient list.", "erase"}
})
page("report", "I know just the clerk. She billed my brother for his own funeral. Let's see how she likes this bill.")
page("erase", "It's gone. If the Guild wants a witness they can come and ask me. I get to say yes this time.")
page("offer_ranger", "Something's wrong with the freight run.", {
	{"I'll take Brindle out and read the ground.", "take_ranger"},
	{"Keep a light on for them.", "later"}
})
page("take_ranger", "Start at the harness southwest of here.")
page("watch", "They're all back. Three drivers, four crates, one very smug dog. The catchers will be along to read the same tracks you did.", {
	{"Lay a false trail to the empty barge.", "barge"},
	{"Sweep every wheel mark into the tide.", "sweep"}
})
page("barge", "The tide turns in a minute. They'll spend the whole night chasing their own rope.")
page("sweep", "Bare mud all the way to the turn. Even Brindle couldn't follow that. Please don't tell him I said so.")
page("offer_tailor", "I've got a problem with a seam.", {
	{"I'll fit a coat and copy the braid.", "take_tailor"},
	{"Save me a spool.", "later"}
})
page("take_tailor", "The cutting frame is beside my tent.")
page("pattern", "Put your thumb here. Feel the channel bend? Anyone can read a map if they know where to look. What do we give the next crew?", {
	{"Stitch the real directions under the lining.", "lining"},
	{"Give the inspectors a false map. Teach the crew the cuff signal.", "decoy"}
})
page("lining", "Good. If they separate the crew at the gate, even the last one through can find the others.")
page("decoy", "I'll show them by hand, one at a time. The inspectors can spend a pleasant afternoon knee-deep in the wrong swamp.")
addConversationTemplate("bilbousa_stillwater_trades", story)
