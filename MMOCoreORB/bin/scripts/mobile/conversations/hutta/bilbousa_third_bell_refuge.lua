local story = ConvoTemplate:new {
	initialScreen="away", templateType="Lua", luaClassHandler="BilbousaRefugeHandler", screens={}
}
local function page(id, text, options)
	story:addScreen(ConvoScreen:new {
		id=id, leftDialog="", customDialogText=text,
		stopConversation=options and "false" or "true", options=options or {}
	})
end
page("away", "Come closer once it's safe to talk.")
page("locked", "The boat is out. Ask Nub in the slave quarters about The Third Bell.")
page("stranger", "We're mending nets. You didn't see a boat come through here.")
page("later", "I'll keep a bowl warm.")
page("hint", "Ask at the landing.")
page("after", "Stillwater is holding.")
page("working", "How far along are you?", {
	{"Mark my next stop.", "remind"}, {"I need to stand down.", "cancel"}, {"I'll be back.", "later"}
})
page("remind", "Check your datapad. The winch at either landing will get you across.")
page("cancel", "You will have to start this job over. Earlier work stays on the books.", {
	{"Stand down.", "drop"}, {"Keep my place.", "later"}
})
page("drop", "Come back when you're ready.")

local function offer(job, text, yes)
	page("offer_" .. job, text, {{yes, "take_" .. job}, {"Another time.", "later"}})
	page("take_" .. job, "The first stop is in your datapad.")
end
offer("crossing", "Two more bowls tonight.", "I'll bring them both.")
offer("medicine", "The sick ones took turns with a cup. Now everyone who drank from it has a fever. The relief shipment's at the cloner. Bring a sealed case and clean the still before we put another cup under it.", "I'll bring the case back by skiff.")
offer("hands", "Last night I asked for a volunteer who could set a bone. Six hands went up. All six belonged to miners. Find us a real surgeon and someone to keep the lift running.", "I'll find them in Bilbousa.")
offer("chain", "Every time this collar clicks, a boat changes course. We took it off a boy three days ago. They're still following him.", "Let me hear it.")
offer("passage", "Everyone knows the river pilot now. I need a second way in. The yard hauls empty scrap bins back upriver twice a night. Reckon you could fit in one?", "How empty are we talking?")
offer("hold", "Vorn's recovery boats have turned north. I need someone at the alarm. You can fight him there or draw him past us in an empty skiff.", "I'll hold the bank.")

page("welcome", "Two more bowls.", {{"Two arrived. Keep their names off the books.", "bowls"}})
page("bowls", "Then eat with us. Vori could use a hand in the clinic west of here.")
page("treat", "The still runs clear. Enough medicine for everyone, with a little over. Where should I keep the spare kit?", {
	{"Save it for the night watch.", "clinic"}, {"Put it on Marda's boat.", "boat"}
})
page("clinic", "I'll put it under the cot. Tell Ola we need someone to take the next shift.")
page("boat", "I can have a passenger bandaged before we reach the reeds. Ola is putting a roster together.")
page("doctor", "You need a surgeon?", {{"Can you work one night a week?", "signed"}})
page("signed", "Every other night. My price is a quiet ride home. Find Mek Lann at the yard and tell him the lift needs oil.")
page("repair", "Neral wants a quiet lift? She delivered my daughters above that racket. I'll come if she does.", {
	{"She signed first. Welcome aboard.", "fixed"}
})
page("fixed", "I'll work the opposite shift. Take the roster back to Ola.")
page("roster", "Both signed. Who leads the first shift if the catchers come?", {
	{"Neral. Keep the casualty lane clear.", "medic"}, {"Mek. Rig a barrier at the lift.", "engineer"}
})
page("medic", "Neral will have a clear path to the boats. Check on Renno at the north watch.")
page("engineer", "Mek can pin a scout with that old lift. Renno's up at the north watch.")
page("orders", "What did you hear?", {{"Vorn's crews are coming at fourth bell.", "warned"}})
page("warned", "Then our only landing is a trap. Ida's waiting by the south winch.")
page("route", "What was it like in there?", {{"Smelled like rust. Nobody looked twice.", "running"}})
page("running", "Three short bells. My loader knows it now. Use the hoist or the winch whenever you like. Renno wants you back at the watch.")
page("bell", "Who gets to learn the fourth bell?", {
	{"Let trusted boat crews learn it. More people can escape.", "open"},
	{"Keep the call with Marda. One pilot can guard this place.", "quiet"}
})
page("open", "Then we'd better buy another pot. I can already hear them answering.")
page("quiet", "Marda knows the channel in the dark. One bell for her, three for the reeds.")
addConversationTemplate("bilbousa_third_bell_refuge", story)
