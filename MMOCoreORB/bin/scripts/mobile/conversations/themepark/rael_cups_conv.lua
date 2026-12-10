-- Two More Cups. Keep both identities out of the public overhead names.
local t = ConvoTemplate:new {initialScreen="closed", templateType="Lua", luaClassHandler="RaelCupsHandler", screens={}}
local function line(id,text,options)
	t:addScreen(ConvoScreen:new {id=id, customDialogText=text, options=options or {}, stopConversation=options and "false" or "true"})
end

line("closed", "Give me a moment, would you?")
line("bar", "You can put your name on the slate. If it's still there come payday, so am I.")
line("mill", "I'm off the line. Whatever's making that noise can make it until morning.")
line("fitter", "Mind the coil under the table. They dock me if there's a kink in it.")
line("night", "Someone's coming for that seat.")
line("relief", "Watch your sleeve. I filled that one right to the lip.")

line("chit", "What'll it be?", {
	{"A man at the taps had one of your chits. A patched thumb on his glove.", "orders"},
	{"Just getting out of the rain.", "bar"}
})
line("orders", "I could fill this place twice with patched gloves. Three chits came back from the taps. The mill hand at the bar, the fitter at the far table, the regular by the door. Ask what they're having. One keeps making me heat a cup for an empty chair.")
line("hint", "Three orders. The mill hand at the bar, the conduit fitter, the night regular by the door. Find the one who's still waiting for company.")
line("compare", "You've heard all three. Go and ask the one you think is waiting who's due to take over.")
line("mill_ask", "[He nudges an empty glass along the bar.] Don't let her clear that.", {
	{"Saving it for somebody?", "mill_order"}
})
line("fitter_ask", "[The fitter is counting out coins in two neat piles.]", {
	{"Two drinks?", "fitter_order"}
})
line("night_ask", "[He signals the barkeep again without looking away from the door.]", {
	{"What are you getting?", "night_order"}
})
line("mill_order", "That? It goes under the drip at the end of the bar. Listen. When it fills up, for a few minutes you can't hear a thing.")
line("fitter_order", "One caf. One payment on yesterday's caf. If I mix the piles she puts it all on yesterday.")
line("night_order", "Two. Mine black. Keep the other one hot until they get here. [The barkeep pours it back into the pot for the third time.]")
local accuse = {{"Who's taking over for you at the water line?", "challenge"}, {"Sorry. Wrong table.", "closed"}}
line("mill_pick", "Still waiting for that glass under the drip to fill.", accuse)
line("fitter_pick", "I could buy a whole pot for what I owe her.", accuse)
line("night_pick", "I said that chair was taken. Would you see if she's kept the other cup hot?", accuse)
line("wrong", "The water line? I put in a full shift today. Try somebody who's been sitting here all afternoon.")
line("challenge", "[A thumb stitched with pale thread folds the chit in half.] Keep your voice down. I count the queue. My relief takes the names. That's her serving caf. Sit down and she'll bring the other cup.")
line("seat", "Take the chair opposite me. If it's taken, use the stool nearest this table. Talk to the caf server.")
line("stand", "[You recognize the sale clerk from Level 1312.] Please sit down. Take the chair opposite the night regular or the stool at the end of the bar nearest him. You draw attention standing there.")
line("wait", "[The sale clerk comes over with a hot cup. Her eyes move from you to the man with the patched glove.]", {
	{"Let her set it down. Slide the folded chit back.", "serve"}
})
line("serve", "[She sets down the second cup.] I know that number. Seventeen. You were the one who took the water can back.", {
	{"You took three pictures and missed the buyer every time.", "name"}
})
line("name", "Nima Venn. I used to help at the school here. My brother's in detention. Every shift I work takes a little off what they charge us for keeping him there.", {
	{"What were you told to write down?", "list"}
})
local choice = {
	{"Stay if you want. Put me down as a porter returning a can on paid time.", "cover"},
	{"Give me the chit. I'll say you never came. Go home, Nima.", "home"},
	{"Let me think.", "later"}
}
line("list", "Who goes over when somebody loses. Who lends them the fare. Who carries something home. There's a space for the name of the person who helps. [She turns the chit over.] What do I write here?", choice)
line("later", "I'll keep the pot warm.")
line("cover", "A porter. Paid by the trip. [She writes it down.] I can do another shift. Come back for the school register. I know which drawer they keep it in, and half those names were in my class.")
line("home", "[Nima takes off her apron and folds it twice before she can let it go.] If anybody asks, you waited until your caf went cold. Thank you.")
line("register", "I remember. The school register. When it's out of that drawer, you'll be the first to know.")
addConversationTemplate("crsc_rael_cups",t)
