local t = ConvoTemplate:new {initialScreen="private",templateType="Lua",luaClassHandler="RaelHouseHandler",screens={}}
local function line(id,text,options)
	t:addScreen(ConvoScreen:new {id=id,customDialogText=text,options=options or {},stopConversation=options and "false" or "true"})
end
local later = {"Give me a moment.","pause"}
line("pause","I'll wait.")
line("private","It's a private matter. Excuse me.")
line("full","You need a little more room. I'll keep it here for you.")
line("release","[The clerk compares your counterfoil with a signature.] Superintendent Vey sent this over from Hanna City. No charge. Can you identify the contents before I break the seal?",{
	{"A chasing hammer, three punches and shears. Blue thread on one handle.","contents"},later})
line("contents","[She counts the punches twice.] Everything present. Take it straight to the Kord residence, please. A porter will meet you in Founders Court. The Office needs the name of whoever takes it upstairs.",{
	{"Sign for the case. Leave the second line empty.","collect"},later})
line("collect","[The clerk draws a neat little arrow beside the blank.] Eri will see to that. Company Rows, at the far end of the passage between the school blocks.")
line("trace","They found a case with your number on it. The thread's still there.",{{"Collect the missing case.","reissue"},later})
line("reissue","Mind the clasp. It catches.")
line("signed","I have your signature already.")
line("watch","We're waiting for the person who carries the parcel upstairs.")
line("porter","[Eri keeps her eyes on the case.] Two of them. One for the name, one to swear he saw the signature. Give me the delivery slip. Keep the tools.",{
	{"The clerk counted five pieces. The slip says six.","dispute"},later})
line("dispute","[Eri raises her voice.] Are the shears one tool or two? I'd like that in writing. Both of you, please. [Under her breath.] There's a relief clerk by the school. Find out which flats he's after.")
line("argument","[Eri holds the shears open on the counterfoil.] 'At what point, precisely, do they become two?' The inspector asks his witness for a fresh sheet.")
line("stall","The one on his own, up the passage. He's got a book with a green spine.")
line("margin","[The clerk signs for a green book. You know the cramped hand in the margin of the guest roll. Iven Sar. Nima slips up beside you.] He used to collect our attendance figures. Give me a moment.",{
	{"Hold the guest roll open while Nima asks for the school register.","reclaim"},later})
line("recognise","[Nima catches your sleeve.] I know him. We used to hand him our attendance figures every sixth day. He's got the whole school register under his arm.",{
	{"Ask for the return of borrowed school property. Let Nima sign for it.","reclaim"},later})
line("reclaim","[Nima stamps the book overdue and tucks it under her coat.] He hates a late fee. Flats six, eight and eleven. I'll give you the call signs. Let them say where they want to go. Meet them at the call plates.")
line("signature","[A cramped signature on a receipt. Iven Sar, the third collector on your guest roll. Eri whispers on the porter channel.] Nima went home. I know their knocks. Send him over here.",{
	{"Mr. Sar? The inspector needs a third signature on a delivery.","divert"},later})
line("errand","[The clerk is copying addresses from a green book. Eri's voice comes over the porter channel.] Nima's home. Leave her there. Get him talking to these two and I'll help you find the families.",{
	{"Could you witness a dispute about the number of items in a case?","divert"},later})
line("divert","[Eri cuts in over the channel.] I can see all three pens moving. Call six, eight and eleven along the passage. I'll knock through the pipes. Ask each family where they'd like to go.")
line("guide","The three call plates are on the same wall. Stay with each tenant until someone takes them in. If you lose one, ring their flat again.")
line("missing","I don't see anyone with you. Wait for them to catch up, or meet them back at their own call plate.")
line("meet_vela","[The volunteer crouches.] There's room for you both. Is that your school satchel? I wondered where it had got to.",{
	{"Wait until Vela and her daughter are inside.","safe_vela"},later})
line("safe_vela","[Vela's little girl carries the satchel in front of her with both hands.] She wouldn't let them put her name on it again.")
line("meet_jori","[The porter raises a copper lid. A second lid answers from the bundle in Jori's arms.] My sister. She said she'd leave those behind.",{
	{"Help Jori carry the pans to her brother.","safe_jori"},later})
line("safe_jori","[He wraps each pan in fresh laundry.] There. You couldn't hear us coming now if you tried.")
line("meet_senn","Tirra, the door sticks. Lift it a little. [She tests the latch with her thumb.] I'll be with you when the last child comes in.",{
	{"Let Tirra take the first watch in the reading room.","safe_senn"},later})
line("safe_senn","She's already got them sitting in a circle. I think she's teaching them to count the pipes.")
line("receipt","[Eri hands you a sheet covered in calculations.] Six pieces on dispatch. Five on arrival. Two blades joined in transit. They've gone to ask whether that counts as manufacturing.",{
	{"Tear off the address strip and give Eri the rest.","clear"},later})
line("clear","Cable Court. Go in through the laundry and take the back door to the lodgings. Osa can hear that clasp from three rooms away.")
line("laundry","Through the laundry at Cable Court. The lodgings are in back.")
line("no_case","Bring Osa's case in your inventory. If it's gone, ask the Personal Effects clerk in East Arrivals or check with the gallery.")
line("no_invoice","You said there was a receipt. Bring Pevo's disk in your inventory. If you've lost it, ask at Rael's gallery.")
local deliver = {{"Give Osa the case. Let her open it.","tools"},later}
line("place","[Two bowls. Two cups. Osa lifts a cloth off the second place.] You told me my girl got out. I've been setting this for you ever since. Sit. The soup's better cold anyway.",deliver)
line("threshold","[Osa keeps one hand on the door frame.] You were at the taps. I asked you about my daughter and you asked me about a tune. You can tell me what you've brought from there.",deliver)
line("tools","[She holds the frayed blue handle against her cheek.] Tessa wound that on there. Said she'd know if I used her good shears on wire. [She looks up.] I want to ask you something. Stay a minute.")
line("knew","When I stood up to bid, did you know he'd paid them to keep going?",{
	{"I found out at the inn. Show her Pevo's invoice.","read"},later})
line("read","Six weeks. He owned the perch for six weeks. [She turns the disk over in her hand.] I walked past his shop every day. I could have paid him on the way home.",{
	{"Open the attachment. Show her the instructions about the notices.","fold"},later})
line("fold","[Osa reads the line about the taps twice.] He knew how tall I was. [She folds the cloth around the shears and gives you back the disk.] Wait here. I've got something for you.")
line("request","[A small silver head noses out of her pocket.] Tessa used to come in too soon. She'd hear the fifth note and she couldn't bear to wait. I made this one do the same. Will you take it to her?",{
	{"Take the answering bird for Tessa. What will you keep?","take"},later})
line("take","She can have the pair. I know the tune. [Five notes. The answer comes in early.]")
line("after","Just half a turn. She'll know which one it is.")
addConversationTemplate("crsc_rael_house",t)
