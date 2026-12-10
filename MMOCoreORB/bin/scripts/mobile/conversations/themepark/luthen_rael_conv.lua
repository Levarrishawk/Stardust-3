local function addGalleryScreens(template)
	local function screen(id, text, options)
		template:addScreen(ConvoScreen:new {
			id = id, customDialogText = text,
			stopConversation = options and "false" or "true", options = options or {}
		})
	end

	local exhibits = {
		{"What did that navigation instrument measure?", "gallery_instrument"},
		{"How can you date the reliquary?", "gallery_reliquary"},
		{"Why is the funerary urn chipped?", "gallery_urn"},
		{"I'll take a look around. Thank you.", "gallery_goodbye"}
	}
	local browse = {"Show me something from the collection.", "gallery_exhibits"}
	local leave = {"I'll leave you to your work.", "gallery_goodbye"}

	screen("gallery_public", "Welcome to Galactic Antiquities and Objects of Interest. You can pick up the navigation instrument if you like. Everyone expects it to be heavier.", exhibits)
	screen("gallery_exhibits", "Of course. Which piece caught your eye?", exhibits)
	screen("gallery_instrument", "Sight along the rim. See the two little nicks? A pilot filed them there so she could find the same two stars in the dark. I've had three offers to polish them out.", {
		{"Would that lower its value?", "gallery_marks"}, browse, leave
	})
	screen("gallery_marks", "It would make it prettier. But those marks are the only record we have of where she flew. I rather like knowing that someone could still find the way home.", {browse, leave})
	screen("gallery_reliquary", "The hinge pin gave us a date. A Republic silversmith stamped it where no one would see it unless the lid came off. Fortunately for me, the lid came off on the way here.", {browse, leave})
	screen("gallery_urn", "The family kept a pinch of clay from the rim. A little of home to take with them. Look closely and you'll see the cloth marks in the clay. It was still soft when they wrapped it.", {browse, leave})
	screen("gallery_return", "You've a good eye for when the shop is quiet. Stay a while. There's a piece here I think you'd enjoy.", {browse, leave})
	screen("gallery_handoff", "Back so soon? I have the address we discussed, if you need it. Otherwise, the collection is yours to explore.", {
		{"Remind me where to meet your contact.", "gallery_directions"}, browse, leave
	})
	screen("gallery_directions", "Saw Gerrera, on Lok. I've marked the rendezvous for you. Give him my name once. Let him ask the next question.", {browse, leave})
	screen("gallery_veteran", "Come in. I saved a small thing for you to see. A packing slip, of all things. Recognize the handwriting at the bottom?", {
		{"Did the last shipment get through?", "gallery_receipt"},
		{"You kept the receipt?", "gallery_keepsake"}, browse, leave
	})
	screen("gallery_receipt", "Every crate. They even sent the empties back. Look at that signature. The first time that quartermaster wrote to me, his hand shook so badly I couldn't read his name.", {
		{"You kept the receipt?", "gallery_keepsake"}, browse, leave
	})
	screen("gallery_keepsake", "For years I've asked people to bring me things with a history. This one's mine. I thought you, of all people, ought to see it before it goes in the drawer.", {browse, leave})
	local returnToBird = {"Turn the bird over.", "rael_examine"}
	local defer = {"Keep it on approval. I'll come back.", "gallery_goodbye"}
	screen("rael_bird", "Ah, my impartial witness! Kleya has taken to putting the invoice beside my breakfast. There, on the stand by the mask. An Alderaanian songbird in chased silver. Would you do the honors?", {
		{"Wind the little key.", "rael_wind"}, defer
	})
	screen("rael_wind", "[The little bird sings five bright notes and waits. Luthen whistles a sixth. The bird turns toward him.] You see? Worth every credit.", {
		{"What was that last note?", "rael_heard"}, {"Wind it again.", "rael_replay"}, defer
	})
	screen("rael_replay", "The key turns.")
	screen("rael_heard", "[Kleya leans across the case.] 'Do it again. Only sing it wrong.' [This time the bird ignores him. She grins.] 'See? It knows.' [Luthen sets down a second, empty perch.] Now then. What would you pay?", {returnToBird, defer})
	screen("rael_examine", "Take your time. If you find a date, keep it to yourself until I've spoken to the dealer.", {defer})
	screen("rael_feet", "A line scratched under the left foot. 'For Tess, who always comes in early.' A repairer's hand. Whoever put that there knew the family.", {returnToBird, defer})
	screen("rael_hinge", "A fresh pin, and someone has filed away the maker's stamp. Look at the sliver of old silver under the hinge. The bird has been apart quite recently.", {returnToBird, defer})
	screen("rael_socket", "Two contacts inside the mounting socket. One receives, one sends. The other perch has the same pair of contacts, reversed.", {returnToBird, defer})
	screen("rael_value", "Well? I have a pencil and a very small space left on this invoice.", {
		{"Pay for the silver. Nothing more.", "rael_silver"},
		{"I'd pay to know whose mark they filed off.", "rael_collector"},
		{"You're missing half a duet. Where's the other bird?", "rael_music"}, defer
	})
	local compare = {"Who wrote the inscription?", "rael_evidence"}
	screen("rael_silver", "A silver buyer. I'll remember that when I introduce you. Kleya, would you take the accounts upstairs? I have a receipt for our friend to look at.", {compare, defer})
	screen("rael_collector", "A connoisseur! A missing name can be a terribly expensive thing. Kleya, take the accounts upstairs, please. I want to show our friend a signature.", {compare, defer})
	screen("rael_music", "A musician. You heard what was missing. Kleya, the accounts upstairs, please. I think our friend will recognize the handwriting on this receipt.", {compare, defer})
	screen("rael_evidence", "[In private, Luthen unfolds a signed extraction receipt. The looping T matches the repair under the bird's foot.] Tessa Kord. You got her away once. I need you to find out how this got back.", {
		{"I'll trace the sale. Open the account.", "rael_accept"}, defer
	})
	screen("rael_accept", "Then we have an understanding. [He writes your name in the gallery ledger.] Pevo Linn bought it for me. I've sent word to him. Try the ground-floor lounge at the Dewback Inn. If anyone asks, you came to value a piece of silver.")
	screen("rael_porter", "I have a position for you. Terrible hours, worse tips. Can you carry a case without looking inside it?", {
		{"That depends on what it weighs.", "rael_hire"}, {"I'll come back about the job.", "gallery_goodbye"}
	})
	screen("rael_hire", "Good answer. [He tears the price off a porter's chit.] Brann Tal has your name at the collection booth in the starport arrivals hall. Follow the east passage from the main foyer. And if you see a familiar face, let them recognize you first.")
	screen("rael_shift", "The collection booth is on the upper floor of the arrivals hall, through the east passage from the main starport foyer. Ask for Brann Tal.", {browse, leave})
	local insist = {"Go back for him.", "rael_night_schedule"}
	local ask = {"If he's been released, where did he go?", "rael_night_schedule"}
	screen("rael_night_called", "[Luthen takes the power cell out of a small receiver.] Cavo heard you, too. He's just asked me what I can get him for the parts. What did Brann say?", {
		{"They wanted a name for his belongings. He gave them his sister's.", "rael_night_sister"}, leave
	})
	screen("rael_night_silence", "I was listening. I heard the footbridge go back. Then I heard Cavo send the next porter through. What did the clerk say?", {
		{"Everyone had to name somebody to claim their belongings.", "rael_night_clerk"}, leave
	})
	screen("rael_night_sister", "His sister opens the booth in the morning. He asked her to bring a clean shirt. [He folds his hands over the receiver.]", {insist,ask,leave})
	screen("rael_night_clerk", "They used to ask for an address to send things to. Now they want to know who'll come in person. [He closes the shop ledger.]", {insist,ask,leave})
	screen("rael_night_schedule", "[Luthen slides a public transport schedule across the counter. Sixty departures.] Put your finger on the ship.", {
		{"Find the 18:11 departure.", "rael_night_time"},
		{"Check the connections at Orbital Berth 12.", "rael_night_berth"},
		{"Look for Brann Tal on the passenger lists.", "rael_night_name"}, leave
	})
	screen("rael_night_time", "[18:11. A mail tender, two surface connections and CT-71. The shuttle's entry ends twelve minutes later.] You know how he got to the berth. I want the ship he left it on.", {
		{"Check the connections at Berth 12.", "rael_night_berth"},
		{"Search all sixty lists for Brann Tal.", "rael_night_name"}, leave
	})
	screen("rael_night_berth", "[Berth 12. Six onward departures. Each lists its crew and passengers. None lists a transfer from CT-71.] Try his name.", {
		{"Search all sixty lists for Brann Tal.", "rael_night_name"}, leave
	})
	screen("rael_night_name", "[You search Tal, Brann. Then Brann, Tal. Sixty departures. No match. Luthen turns the sheet over so you can check the back. It's blank.]", {
		{"What do we tell his sister?", "rael_night_empty"},
		{"We know where he was. How do we find where he went?", "rael_night_empty"}, leave
	})
	screen("rael_night_empty", "Start by saying his name. Brann Tal. She'll want to know somebody else remembers it. [He draws an old packing slip out of the ledger.] Nobody will tell us where they took him. Let's see what came back.")
	screen("rael_empties_slip", "[Luthen smooths out the packing slip.] You remember that convoy you helped Neral move? Her quartermaster signed for twelve crates. I sent him a note asking for my empties back. How many do you suppose he returned?", {
		{"Twelve?", "rael_empties_crate"}, leave})
	screen("rael_empties_crate", "Precisely. Including one he told me they'd sawn up. It's in my workroom, beside the marble bench. Take the passage to the right of the counter. Lift the lining. Someone's given it a very expensive new floor. The Foundry Freight Yard keeps samples of those fittings.", {leave})
	screen("rael_receipt_workroom", "[Kleya is working out freight and repairs in a ledger. Luthen takes you into the workroom and shuts the door.] When we find Tessa, do we bring her out, or do we treat her as an Imperial employee?",{
		{"Bring her out. She's a prisoner.", "rael_receipt_rescue"},
		{"She works for them. Treat her as an employee.", "rael_receipt_employee"},
		{"Does she get a say?", "rael_receipt_ask"}, leave})
	local perch = {"What do you want me to take to Chandrila?", "rael_receipt_perch"}
	screen("rael_receipt_rescue", "I could get her a room by tomorrow morning. If she walks out of it the morning after, do I put a guard on the door? [He waits, then unlocks the case.]", {perch,leave})
	screen("rael_receipt_employee", "Very well. We ask her who pays her. And when she asks who pays you, do you intend to give her my name? [He unlocks the case.]", {perch,leave})
	screen("rael_receipt_ask", "[He stops with the key in the lock.] I had a whole answer ready for each of the other two. [He opens the case.] Ask her, then.", {perch,leave})
	screen("rael_receipt_perch", "[He wraps the empty silver perch in a square of old cloth.] Take it to Hessa Marrin. She'll meet you outside the Hanna City Hotel on Chandrila.", {
		{"When do you want it back?", "rael_receipt_gift"}, leave})
	screen("rael_receipt_gift", "[Luthen folds the cloth over the last bright edge and pushes the parcel across the bench.] I didn't ask you to bring it back.")
	screen("rael_deposition_copy", "Here you are. [He slips a fresh disk into the case.] I checked it myself. A very handsome collection of empty spaces.")
	screen("rael_deposition_full", "Make a little room for it first. The gallery keeps a record.")
	screen("rael_house_toolcase", "The porter left this with us. She made me sign for both halves of the shears.")
	screen("rael_house_mate", "[Rael takes a small parcel out of the drawer.] I recognized the sound through the wrapping.")
	screen("rael_house_full", "Make room for the parcel. I'll put it under the counter.")
	screen("rael_invoice_copy", "[Rael passes over the file copy without opening it.] The original travelled folded. You'll want both sides.")
	screen("rael_invoice_full", "Come back when you have a little room for the disk.")
	screen("rael_customer_slip", "Kleya found your rubbing between the folds. She's put the whole thing back with the returned convoy crate in my workroom, beside the marble bench. Have you brought something to go with it?")
	screen("rael_customer_bid", "[He reads his instructions to Cavo. His thumb stops at the line about the water queue.] He'd have put it under the counter for her. A few credits. By supper she'd have had it home.", {
		{"You paid him to keep her bidding. Why?","rael_customer_family"},leave})
	screen("rael_customer_family", "Vey wanted a family he'd lost. He'd seen people pretend to grieve. I needed him to see someone who'd come all that way certain she could buy a little piece of her daughter back. I chose Osa.", {leave})
	local question = {"You could have asked me.","rael_customer_kind"}
	screen("rael_customer_table", "A place for you. [He sets the paper down.] I knew she'd come if she saw the notice. I knew you'd follow her home. I didn't know she'd set a place for you.", {question,leave})
	screen("rael_customer_door", "And you stood there. [He sets the paper down.] I knew she'd come if she saw the notice. I chose her because I knew you'd follow her home. Even if all you got was a minute at the door.", {question,leave})
	screen("rael_customer_kind", "I needed you to ask her. I was afraid you'd be kind enough to warn her.", {
		{"Cavo's given me one sale. Where are the keys?","rael_customer_wait"},leave})
	screen("rael_customer_wait", "[He reaches for the hook beside the till. A loop of string hangs there.] Kleya had them this morning. I thought she'd put them back.")
	screen("rael_account", "Here we are. One Alderaanian songbird, on approval. Your account is open. Pevo Linn, Dewback Inn, ground-floor lounge. That's the buyer of record.", {browse, leave})
	screen("gallery_goodbye", "Take your time. The best pieces tend to reward a second look.")
end

createMissionGiverConvoTemplate("luthen_rael_convotemplate", "luthen_rael_conv_handler", addGalleryScreens)

local apprentice = ConvoTemplate:new {
	initialScreen = "hello", templateType = "Lua", luaClassHandler = "RaelKleyaHandler", screens = {}
}
apprentice:addScreen(ConvoScreen:new {
	id = "hello", customDialogText = "If he tells you I forgot to count the freight, turn the invoice over. It's on the back.",
	stopConversation = "false", options = {
		{"Do you do the accounts?", "sums"}, {"What's that tune you're humming?", "tune"}
	}
})
apprentice:addScreen(ConvoScreen:new {
	id = "sums", customDialogText = "He does them. I do them again. Last week we agreed twice.",
	stopConversation = "true", options = {}
})
apprentice:addScreen(ConvoScreen:new {
	id = "tune", customDialogText = "The silver bird by the mask. I'm trying to write it down, but he keeps whistling over the end.",
	stopConversation = "true", options = {}
})
local function customer(id,text,options)
	apprentice:addScreen(ConvoScreen:new {id=id,customDialogText=text,stopConversation=options and "false" or "true",options=options or {}})
end
local later = {"I'll come back.","sale_later"}
customer("sale_book","[Kleya is rubbing a hole in a page of her exercise book.] He put his name on the line for the second key. I did the sums twice. Cavo only asked for one auctioneer.",{
	{"What did you put on the second line?","sale_outside"},later})
customer("sale_outside","Nothing. I rubbed it out. [She holds out two little electronic keys on a loop of string.] The long one's for the door. The short one starts the catalogue. He'll tell you the short one's a spare.",{
	{"Take both keys. What if he wants to come in?","sale_take"},later})
customer("sale_take","[She closes your fingers over the keys. Luthen has come up behind her.] You have to wait outside.\n\n[For once he doesn't have an answer. Kleya goes back to her sums.]")
customer("sale_later","I'll keep them in my pencil box.")
customer("sale_full","You'll drop them like that. Make a little room and ask me again.")
customer("sale_copy","[Kleya takes a fresh pair from the till.] I've changed the numbers in the book. Only these will work now.")
customer("work_ledger","[Kleya opens her exercise book under the counter.] Mind the wet ink.")
addConversationTemplate("crsc_rael_kleya", apprentice)
