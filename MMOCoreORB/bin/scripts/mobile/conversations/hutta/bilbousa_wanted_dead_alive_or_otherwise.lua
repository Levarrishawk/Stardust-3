local story = ConvoTemplate:new {
	initialScreen="away", templateType="Lua", luaClassHandler="BilbousaWantedHandler", screens={}
}
local function page(id, text, options)
	story:addScreen(ConvoScreen:new {
		id=id, leftDialog="", customDialogText=text,
		stopConversation=options and "false" or "true", options=options or {}
	})
end

page("away", "Come closer when it's safe to talk.")
page("later", "Keep the file shut until then.")
page("offer", "Bren Hask has died three times. Every death was certified. Every bounty was paid. This morning he murdered a fourth witness. Venn's watching the cloner. I need someone to go inside.", {
	{"Wanted dead, alive or otherwise? I'll take the case.", "accept"},
	{"I have enough trouble with the living.", "later"}
})
page("accept", "Nera Vos, Guild claims. I'll keep the line open for Venn. Start at the death index in the insurance hall. Faces change here every day. The machines remember a number.")
page("working", "Here's where we left off.", {
	{"Mark my next lead.", "mark"}, {"Take me off this case.", "manage"}, {"I'll keep looking.", "later"}
})
page("manage", "Close the case and I'll have to start again from the first death notice. What do you want to do?", {
	{"Withdraw this case.", "withdraw"}, {"Keep it open. Mark my next lead.", "mark"}, {"I'll decide later.", "later"}
})
page("withdraw", "You're off this file. The old cases stay on the books.")
page("mark", "Check your datapad.")
page("after", "The file is closed.")
page("full", "I have your credits and a copy of the case recorder. Make room in your pack and come back. The offer stands.")

page("idle_kell", "I load freight. People keep asking me what I do for a living. These days I'm just glad they agree I'm living.")
page("kell", "Left leg, yes. A dock winch did that. A hunter paid me to sign a blank discharge slip. Now my name is on a killer's file, and Venn's number is on the receipt. She never came near me.", {
	{"I'll keep you off the public record. Give me the receipt.", "cover"},
	{"Give a signed statement under your real name.", "book"},
	{"I'll come back.", "later"}
})
page("cover", "You can cover the name with your thumb. Look at the time. Have the Guild comparator pull everything collected on Venn's number that minute.")
page("book", "Give me the pen. If I have to write my name one more time, at least I'll know what it's for. Compare the time on that slip against Venn's claims at the Guild.")

page("idle_impostor", "Deputy Rusk. All claims must pass through me. Especially the large ones.")
page("impostor", "Venn cuts in over the comlink. 'I'm still at the cloner. That man has a copy of my badge.' Rusk smiles. 'All three contracts were signed by a licensed hunter. Prove otherwise.'", {
	{"Those boots are the wrong size for Venn.", "boots"},
	{"Three bodies at 08:16, in three different ports. Who took the money?", "clock"},
	{"Hold that thought.", "later"}
})
page("boots", "Guild issue. One size cripples all. Your comparator printout has something better than my shoe size.")
page("clock", "Keep your voice down! I drew the fees. The broker kept nine parts in ten. His assassin is at the hotel attending her own funeral. First name in the register, before the invitations even went out.")

page("idle_widow", "A little quiet, please. Somebody went to considerable expense to put on this funeral.")
page("widow", "I'm Sira Noll. The Widow, if you've seen the warrants. That's my urn. Lovely, isn't it? There's a blaster in there and a contract on the next person who asks about the register. You look disappointed.", {
	{"Give me the surgeon and I'll put you under witness protection.", "promise"},
	{"You're under arrest. Hand the surgeon's records to the escort.", "detain"},
	{"Keep the lid closed.", "later"}
})
page("promise", "Then you'd better have somewhere to hide me. Take my scan key down to Dr. Ardo's vault. Hask changes his face, but he still has that crescent burn on his right palm.")
page("detain", "Venn can have my blaster. You take the scan key. Dr. Ardo kept three versions of Hask in the lower vault. Check the crescent burn on the right palm.")

page("idle_doctor", "If you've come for a new face, take a seat. If you've come for your old one, I hope you kept a picture.")
page("doctor", "The broker sold Hask a new face after every kill. He also sold new names to people fleeing the pens. Give the Guild all my files and you'll put a price on their heads again.", {
	{"Copy the payments. Redact the other patients' names.", "redact"},
	{"Seize the full register as evidence.", "seize"},
	{"I need a moment.", "later"}
})
page("redact", "I'll cut out the names. Keep the payment number. At the drop southwest of the city, release the next installment. Follow the courier west, eight to fifty-five meters back.")
page("seize", "It's all there. Claim number Q-17 is still drawing payments. Release one at the drop southwest of town. Follow the courier west, eight to fifty-five meters behind.")

page("idle_broker", "For the right price, you can spend the rest of your life as somebody else's fond memory.")
page("broker", "I sell fresh starts. Rusk gets paid, the Guild closes a file and Hask gets another name. He's here now, watching us. Give me one reason Venn should believe you can identify him.", {
	{"I've got three pictures of his face.", "face"},
	{"The same burn on three right palms. Venn, take them both alive.", "arrest"},
	{"Call Hask out. I'll take him down myself. [Combat]", "attack"},
	{"I'll be back.", "later"}
})
page("face", "Which face do you want me to surrender? I've got a drawer full of them. You'll need something that survived all three operations.")
page("arrest", "Venn's voice comes through clearly. 'Right hand where I can see it, Hask. That's the one. Nera, open two cells.' The broker drops the register in the mud.")
page("attack", "The broker whistles. A rifle answers from the west. Venn cuts in. 'I've got the broker. Hask is yours. Stay within eighty meters of the exchange.'")
page("retry", "The trail is cold. Get off your mount and try again at the exchange.")

local function hearing(name, safe)
	local choices = {
		{"Open the case to public hearings. (8,600 credits)", "open"},
		{"Seal the evidence and file the murders. (7,400 credits)", "seal"},
		{"Sell the register to the dispatch office. (10,600 credits)", "sell"}
	}
	if safe then table.insert(choices, {"Protect the witnesses and prosecute the broker. (9,400 credits)", "shelter"}) end
	table.insert(choices, {"Hold the file. I need time.", "manage"})
	page(name, "What do we do with the broker's register?", choices)
end
hearing("ruling", false)
hearing("protected", true)
page("open", "They've put three death certificates up on the hearing room wall. The clerk just asked which date to put on the summons.")
page("seal", "Four families get a name. Everyone who bought a new one gets to keep it. I can live with that. Ask me again tomorrow.")
page("sell", "Dispatch wants the original. I kept you a recorder. In this town, you should always have a copy of what somebody paid you to forget.")
page("shelter", "Kell brought his little ones to the safe house. Sira taught them how to spot a tail. Venn says they made her twice on the walk home.")
addConversationTemplate("bilbousa_wanted_dead_alive_or_otherwise", story)
