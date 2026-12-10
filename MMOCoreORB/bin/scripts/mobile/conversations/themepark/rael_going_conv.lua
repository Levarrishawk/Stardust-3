local t = ConvoTemplate:new {initialScreen="public",templateType="Lua",luaClassHandler="RaelGoingHandler",screens={}}
local function line(id,text,options)
	t:addScreen(ConvoScreen:new {id=id,customDialogText=text,options=options or {},stopConversation=options and "false" or "true"})
end
local later = {"I need a moment.","later"}
line("public","Inspection by appointment. Mind the passage to the gates, please.")
line("later","I'll keep the page open.")
line("keys","I need the keys Kleya signed out to you. Bring them in your pack. If they're lost, ask her at Galactic Antiquities.")
line("mate","We're one voice short. Bring Osa's answering bird in your pack. Ask Rael at the gallery if you've mislaid it.")
line("relief","[Cavo steps down from the rostrum.] Seventeen. You've got both keys, then. Where's the gentleman who paid for the first sale?",{
	{"Waiting outside. Show me the book.","book"},later})
line("book","[He opens the cover just far enough for you to see his thumb holding the leaves apart.] Remember what happens when this shuts?",{
	{"They open the loading doors.","rule"},later})
line("rule","That's right. A valuation can be settled in credits. A dispute over identity has to be settled in person, aboard the carrier. Get it on the record before the book shuts.",{
	{"Take the rostrum for one sale.","take"},later})
line("take","Stand behind the catalogue, facing the bidders. Short key in the slot. And speak up. Even the people at the back have paid to be here.")
line("calling","Use the catalogue from behind the rostrum. Call the property exactly as it came in. They like to leave off the bits that make it somebody's.")
line("again","I'll call for a fresh demonstration as often as you like. Watch both heads when the little one interrupts. You can read the clerk's notes afterwards.")
line("hold","The purser has acknowledged the hold. Even the bottom deck. [He looks down at the open book.] That's the first time anyone's made me glad to see that page.")
line("watch","[Vey smooths the corner of his catalogue.] Take your time. We are, after all, disposing of somebody's entire estate.")
line("waiting","[Vey puts his bidding card face down.] A personal inspection. How very thorough of you.")
-- 26. Keep the auction hall occupied while each caller settles their own account.
local pause = {"Give me a moment.","bid_pause"}
line("bid_pause","[The purser waits with one hand on the stamp.]")
local offer = {{"What are you bidding for, Superintendent?","bid_terms"},pause}
line("bid_lie","At supper you said you only knew Osa Kord from a catalogue. [Vey draws a neat circle around her name.] You've gone to a great deal of trouble over a stranger.",offer)
line("bid_decline","At supper you told me the story was Osa Kord's to tell. I took that to heart. I should like her to have the means to tell it.",offer)
line("bid_artist","An artist. That's what you called Osa Kord at supper. I've had the word put on her file. [Vey shows you the correction, in his own hand.]",offer)
line("bid_terms","Every article taken from the Kord household. The silver, the papers, the little box of teeth mothers keep. Delivered to Osa at our expense. I can have a porter at her door this evening.",{
	{"And what do you want from me?","bid_name"},pause})
line("bid_name","A name on a receipt. Some obliging person who can speak for the family. Once that person has inspected the consignment aboard, we can close this tiresome business.",{
	{"Who else gets a copy of that receipt?","bid_decide"},pause})
line("bid_decide","[He separates three thin leaves. One for the family. One for the Office. The third has no heading.] Shall I ask these good people to give us a little privacy?",{
	{"Keep the room open. I have an answer for the bidders.","bid_public"},
	{"Let me see the line for the family's representative.","bid_paper"},pause})
line("bid_public","[The porter stops stacking chairs. Vey turns the microphone towards you.] The company can hear you very well.",{
	{"[Decline publicly] I speak for the sale. The Kord family owes this room no signature.","bid_refused"},
	{"Let me read the receipt first.","bid_paper"},pause})
line("bid_paper","[The line reads 'Representative of the Kord household'. The delivery order takes effect on signature. In small print, collection is subject to inspection aboard the Orison. Vey lends you his pen.]",{
	{"[Accept and sign] Send everything back to Osa. I'll inspect it myself.","bid_signed"},
	{"Leave it blank. Turn the microphone on.","bid_public"},pause})
line("bid_signed","[He tears off the order. A porter runs it out before the ink dries.] There. She'll get the box. You'll keep the visitor's pass. I wonder which of you she'll thank. [Cavo is waiting at the rostrum.]")
line("bid_refused","[There is a cough from the back. Then someone says 'Quite right' and an attendant writes down the seat number.] In that case the auctioneer must inspect the disputed lot. Here's your visitor's pass. Mr Brin will see you out.")
line("bid_full","[Vey keeps the pass under his thumb.] You'll need a free space in your pack. I'll hold the papers here until you have one.")
line("bid_receipt","[Vey has already put your copy away.] My clerk has your decision. Mr Brin can tell you where to take the pass.")
line("bid_missing","You'll need your visitor's pass in your pack. If you've lost it, Vey keeps the counterfoil at the sale in West Departures.")
line("bid_replace","[Vey opens a drawer of numbered stubs.] Lost it already? I can issue a duplicate on the same authority. There's no need to go through the sale again.",{
	{"Issue a replacement for my pass.","bid_copy"},pause})
line("bid_copy","[The clerk matches the number to your entry.] Same terms. Same visitor. Keep this one.")
line("bid_stored","The pass is still on issue. Bring it back in your pack. You won't get two entries on one counterfoil.")
line("bid_book","[Cavo is adding up a column of figures in pencil. At the top of the page, in a different hand, is the name of Rael's gallery.] There's a credit here. I thought you might know what it's for.",{
	{"The fare you asked Luthen about. How far will it take you?","bid_sailing"},pause})
line("bid_sailing","As far as the first place where nobody knows I can count. [He smiles.] There's a packet out tonight. If I'm on it, somebody else opens tomorrow's removals list.",{
	{"What happens if you stay?","bid_risk"},pause})
line("bid_risk","I get the names a day early. I can still get some of them out. And one morning they're going to put a name on that list just to see who comes to the door.",{
	{"Then let's settle this between us. Rael can read the account later.","bid_account"},pause})
line("bid_account","[He puts the pencil down between you.] I asked him how much the passage cost. He never did give me a straight answer. Are you going to?",{
	{"The gallery will pay. If you leave, we lose tomorrow's warning. Do you want the berth?","bid_fare"},
	{"I'd like you to stay on the circuit. They could catch you passing the names. Will you risk it?","bid_stay"},pause})
line("bid_fare","Yes. [He says it so quickly you almost miss it.] Buy the one way. And let me write the last line in that book myself.",{
	{"[Buy passage on the gallery account] The pencil's yours.","bid_ticket"},
	{"Before we settle it, let me ask you again.","bid_account"},pause})
line("bid_stay","One more circuit. I choose who carries the names. And if I want that ticket after the next sale, you don't send me back to ask him.",{
	{"[Agree to his terms] One circuit. You choose the courier. The fare stays yours.","bid_circuit"},
	{"I can still buy tonight's passage.","bid_fare"},pause})
line("bid_ticket","[Cavo writes 'Paid in full' across Rael's column. He folds the ticket into the old timetable.] I think I'll go down early. I've always wanted to see them load the bags from the other side.")
line("bid_circuit","[He rules a line under today's names and turns the page.] Come and see me after the next sale. Even if you've no work for me.")
line("bid_wire","[Cavo offers you the receiver.] You left this line quiet the night Brann sailed. Still works. Listen to the amendment before I hand the desk back.",{
	{"Hold the pass to the receiver.","bid_direct"},pause})
line("bid_direct","PURSER   Inspection party for the Orison, Orbital Berth Twelve. Last gate, West Departures. Both decks held. [A violet stripe appears across your pass. Take it to the passenger comlink at the last gate.]")
line("bid_detour","The night you called Brann, they pulled my line. Eri's got the amendment. Outside the starport, at the turn of baggage belt 01. Look for the porter with nothing to carry.")
line("bid_claim","[Eri watches a case come round again.] They keep sending me his coat. Every time it comes round I send it straight back. Have you got the visitor's pass?",{
	{"Show her the pass. Where have they put Brann?","bid_coat"},pause})
line("bid_coat","Same berth as the night he took my ticket. They've changed the gate on the public copies twice. [She slips a narrow strip out of the lining of her sleeve.]",{
	{"Let Eri amend the boarding card on the back of the pass.","bid_card"},pause})
line("bid_card","[She presses the strip flat with a thumbnail.] Orison. Orbital Berth Twelve. Last gate in West Departures. Scan it at the passenger comlink. And if you see him, tell him the sleeves fit me fine.")
line("bid_gate","Orison inspection party. Take the amended pass to the passenger comlink at the last boarding gate in West Departures.")
line("bid_clear","Your name's on the inspection list. Keep the pass for boarding.")
addConversationTemplate("crsc_rael_going",t)