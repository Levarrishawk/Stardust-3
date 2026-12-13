-- In Good Hands, Act I. Each link with consequences is checked again by RaelSaleHandler.
local sale = ConvoTemplate:new {initialScreen="public", templateType="Lua", luaClassHandler="RaelSaleHandler", screens={}}
local function line(id, text, options)
	sale:addScreen(ConvoScreen:new {id=id, customDialogText=text, options=options or {}, stopConversation=options and "false" or "true"})
end

line("public", "Excuse me. There's someone ahead of you.")
line("porter", "Put the heavy things on the bottom. Here, let me take that end.")
line("dealer", "My son used to mend those. Never could get the little catches to hold.")
line("waiting", "Tavi keeps the records. She's right here. Play her those five notes.")
line("remember", "Tell Pevo I remember the woman who sang. And what he did to her.")
line("receipt", "Number seventeen. Take it to Cavo Brin in the back of the Level 1312 cantina.")
line("collect", "Collections to the side, please. See the clerk about your slip.")
line("queue", "I'm saving this place for somebody. The line starts round the corner.")
line("busy", "Just taking a count. Stand still a moment.")
line("away", "I have to get back before they turn the water off.")

local story = {{"I'm tracing the little silver songbird.", "origins"}}
line("silver", "Rael says you buy by weight. A sensible person. You can always weigh a thing twice.", story)
line("collector", "Rael tells me you like a piece with a good history. How many would you like?", story)
line("musician", "A musician! Rael's sent the right person. I've a hall full of instruments with one good string between them.", story)
line("origins", "The bird? A christening gift from Alderaan. Or a music tutor's sample from Hanna City. There was a widow selling the contents of a lake house on Naboo, too.", {
	{"Three stories. What did you actually hear?", "ask_tavi"}
})
line("ask_tavi", "I heard five notes and a rather long silence. Tavi was there. See if she remembers any more.")
line("assistant", "He makes me write down the lot numbers. If he bought it, I'd know the number.", {
	{"Play the five notes from the gallery.", "five"}
})
line("replay", "[Play the tune again.]")
line("five", "[Five bright notes. Tavi takes a breath in the gap.] There! A woman sang the next one. Lower City, Level 1312. She kept bidding with coins in her hand. Pevo looked at the auctioneer every time he raised.", {
	{"Play it again.", "replay"}, {"Did she win?", "remember"}
})
local offers = {
	{"Buy paddle 17 for 250 credits in cash.", "paid"},
	{"Let me earn it. Show me the pieces.", "pieces"}
}
line("offer", "All right. The auctioneer paid me to outbid her. Gave me a little nod every time. Want my paddle for the next sale? Two hundred and fifty. Or pick the two copies out of my case.", offers)
line("short", "That won't cover it. Try your eye instead. It costs you nothing.", offers)
line("pieces", "Three pieces sold as hand-cut originals. A seal with a casting seam through its crest. A cup with uneven tool marks under the lip. A brooch with the same scratch in every petal. Which two are copies?", {
	{"The seal and the cup.", "miss"}, {"The seal and the brooch.", "earned"}, {"The cup and the brooch.", "miss"}, {"What was the price again?", "offer"}
})
line("miss", "[Tavi leans over his shoulder.] A scratch in a mould turns up in every casting. Look at the petals again.", {
	{"Take another look.", "pieces"}, {"I'll pay instead.", "offer"}
})
local instructions = " Raise seventeen once to bid. Keep it down to pass. Brin takes the last raised number. He's selling household goods in the rear alcove of the Level 1312 cantina."
line("paid", "[Pevo counts the credits and hands you paddle 17.]" .. instructions)
line("earned", "Exactly. One real cup and two very expensive mistakes. Seventeen is yours." .. instructions)

line("lot", "Lot forty. A case of household tools, as recovered. The little brass key goes with it. Ten on the left. Twelve?", {
	{"Raise 17 for twelve on Pevo's account.", "bid"}, {"Keep the paddle down and wait.", "wait"}
})
line("wait", "Ten on the left. I'll give you a moment to look inside.", {{"Raise 17 for twelve.", "bid"}})
line("bid", "Twelve with seventeen. Fourteen with the lady in the mended coat. Sixteen in the back. Do I have eighteen?", {
	{"Lower 17. Watch the clerk.", "sold"}, {"Raise 17 for eighteen.", "raise"}
})
line("raise", "Eighteen. Twenty in the back before you've even got your arm down. That's a very good price for a broken hinge.", {
	{"Lower 17 and watch the clerk.", "sold"}
})
line("sold", "Sold to the dealer in the back! [He walks off with the case. The clerk's lens swings past him. Three little clicks.] Please collect your belongings. Duplicate slips from the clerk.")
line("slips", "Seventeen? You lost. You don't need a collection slip.", {
	{"Your lens caught me. Show me the stills.", "stills"}
})
local frames = {
	{"First still. The case.", "frame_case"}, {"Second still. The woman.", "frame_woman"},
	{"Third still. The porter.", "frame_porter"}, {"Identify the subject.", "identify"}
}
line("stills", "Three stills. You can check them here. The screen clears when I close the file.", frames)
line("frame_case", "[The dealer is walking away with the case. His face is a smear at the edge of the image. Every notch in the lowered paddle behind him is sharp.]", frames)
line("frame_woman", "[A woman in a mended coat is staring at her empty hands. The focus square sits precisely over her eyes. The case is gone.]", frames)
line("frame_porter", "[The Twi'lek porter has stepped over to steady the woman. Two focus squares now. A corner of your paddle shows between them.]", frames)
line("identify", "Who was the clerk following?", {
	{"The winner walking out with the case.", "blur"}, {"The people who lost and whoever went to them.", "focus"}, {"Brin collecting payment.", "blur"}
})
line("need_frames", "[Check each of the three stills before drawing a conclusion.]", frames)
line("blur", "Look at where the lens settled after the case went by.", {{"Check the three stills again.", "stills"}})
line("focus", "[The clerk blanks the display. Behind you the woman hums the missing sixth note. The porter offers her a hand.] If you're going after her, she's gone to the public taps in Company Rows. Here. Take her water can.")

line("at_taps", "You were holding seventeen. That used to be the number that took my little bird away.", {
	{"Return her water can. Ask about the tune.", "osa_name"}
})
line("osa_name", "Osa Kord. Found it on my sill one morning, wrapped in a bit of cloth. Never saw who left it. The Imperial bailiffs took it with the rest when they cleared my flat. I kept its mate in my pocket.", {
	{"Ask about her daughter.", "confidence"}
})
line("confidence", "Tessa. People tell me all sorts of things about what happened to her. You look as though you know one of them.", {
	{"Tell her in private that Tessa survived the extraction.", "told"},
	{"Keep the confidence. Ask to hear the other bird.", "kept"},
	{"Give me a moment to think.", "pause"}
})
line("pause", "Of course. We've a long wait yet.")
local wind = {{"Wind the matching bird.", "answer"}}
line("told", "[Osa closes her hand over yours.] All these years I thought she never made it out. Thank you. Here, you'll need to hold the spring down.", wind)
line("kept", "[Osa studies your face, then brings out a second silver bird.] You keep things too, I suppose. Mind the spring.", wind)
line("mate", "Here. Just half a turn. You won't need the whole thing.", wind)
line("answer", "[The sixth note comes in before the key finishes turning. Osa laughs.] She did that as a child, too. [Across the queue a man starts entering names on a datapad. Osa slips the bird back into her pocket.]")
line("count", "[He taps the screen each time someone moves up. One glove has a thumb sewn in a different colour.]", {
	{"Look past his shoulder without stopping.", "observed"}
})
line("observed", "[He has written down the names in the queue, including Osa's. Beside each name there is room for one more. A Last Shift cantina chit sticks out of his glove.]")
-- In Good Hands 21. The same buyer and assistant, after the last sale.
local later = {"Give me a moment.","bought_pause"}
line("bought_pause","We can put that aside for a moment.")
local closing = {{"You're selling up?","bought_out"},later}
line("bought_paid","I remember you. Two hundred and fifty for a numbered piece of wood. I wish I'd had a few more customers like you. [Pevo peels his name off a travelling case.]",closing)
line("bought_earned","You spotted both my copies the first time we met. Have a look at these cases. Genuine hide, every one. [Pevo lifts a curling corner of the covering.]",closing)
line("bought_out","The inn wants its lounge back. My creditors are coming for the books. Tavi won't give them up while there's a single entry they can charge her for.",{
	{"I need the receipt for a silver perch.","bought_help"},later})
line("bought_help","Then she'd better let you help. She remembers every purchase I've ever made. [He lowers his voice.] I'm beginning to see the disadvantage.")
line("bought_pevo","Tavi's got the only book they haven't taken. Ask her about your perch.")
line("bought_wait","Pevo's selling up. Ask him what he wants done about the accounts.")
line("bought_accounts","[Tavi slips three loose vouchers under the cover.] The creditors are downstairs. If I can't match these to the right accounts they'll take the difference out of my pay.",{
	{"Show me how to do it.","bought_terms"},later})
local openBook = {{"Open the accounts.","bought_open"},later}
line("bought_terms","Three minutes while Pevo keeps them talking. Use the vouchers to settle the inn, the printer and the auction house. Every entry I stamp stays paid. Leave your own credits in your pocket.",openBook)
line("bought_resume","I've kept the paid entries. Pevo can give us another three minutes. [From the stairs comes a long account of the tanning of bantha hide.]",openBook)
line("bought_running","He's still talking. Hurry, we have only the time left on this pass.",openBook)
line("bought_open","[She turns the ledger so you can both read it.]")
line("bought_perch","[Tavi lifts the empty perch out of its cloth.] See those tiny figures inside the joint? One number for the pair. A different mark for each foot. Find yours in the daybook.",{
	{"Compare the serial with the entries.","bought_compare"},later})
line("bought_compare","[She sets the book against the worn silver.]")
line("bought_copy_hint","Pevo was there the day Brin brought the bird in. Ask him who paid.")
line("bought_found","[Pevo reads the date twice.] Six weeks. That was the afternoon Brin took the original to Galactic Antiquities for a valuation. The Office had somebody making Vey a copy.",{
	{"Luthen bought the perch that day. What about the bird?","bought_fee"},later})
line("bought_fee","Cavo could have put the whole lot aside for Osa Kord. One small fee. He even wrote out the order. The gallery sent it back.",{
	{"Then what did the gallery pay for?","bought_notice"},later})
line("bought_notice","First position on the public notices. Extra copies by the taps in Company Rows. And an open account for number seventeen.",{
	{"How high were you told to go?","bought_limit"},later})
line("bought_limit","[He takes a handful of small change from his pocket.] She kept counting it out on the seat beside her. When she got to the end, I had to go one higher. That was my limit.",{
	{"I want that in writing.","bought_copy"},later})
line("bought_copy","Tavi kept the duplicate. Look at the bottom. You'll know the hand.")
line("bought_ready","[Tavi holds out a disk.] Pevo said to give you the top sheet. I put the part that was folded under it on there, too.",{
	{"Take the invoice and its attached instructions.","bought_take"},later})
line("bought_full","Keep a space free for the disk. I'll hold it here.")
line("bought_take","[She waits until Pevo is out of earshot.] I was the one who pinned the notice up. I put it down low so she could read it.")
line("bought_after","We've settled everything we can. The book is closed.")
-- In Good Hands 23. Cavo stays at the Property Sale while the player reviews the evidence.
do
	local later = {"Give me a moment.","terms_pause"}
	line("terms_pause","I'll wait.")
	line("terms_closed","[Cavo lowers his voice and turns a page in the ledger.] Seventeen. I wondered how long it would take you to come back. Did Pevo tell you what I charged Rael?",{
		{"I saw what he paid. What did you ask for?","terms_ticket"},later})
	line("terms_ticket","A price. I wanted to know what a single passage off Coruscant would cost. He had a little book with the sailings in it. Ran his finger down the page. Asked if I could start on Centaxday.",{
		{"Start doing what?","terms_job"},later})
	line("terms_job","Permanent auctioneer on the Imperial circuit. Every sale, every district. I'd see the names on the removals list a day before the vans went out. Imagine what you could do with a day.",{
		{"How did you get the Office to hire you?","terms_proof"},later})
	line("terms_proof","They'd lost track of whole families. I said I could bring them in. They gave me one sale to prove it. [He runs his thumb down the edge of the book.] The little bird was my interview.",{
		{"Show me what happened when Pevo bought it.","terms_listen"},later})
	line("terms_listen","Walk back into the cantina and turn left. Take the first opening on your left. Pevo's viewer is just inside. Three bidders left statements on the side tables. Hear them out, then run the sale back. I'll be here.")
	line("terms_notes","Out into the cantina, left, then the first alcove on your left. Bidders four and nine on the left wall, twenty-one on the right. Try Pevo's viewer when you've heard all three.")
	line("terms_position","Turn left as you leave here. Pevo's viewer is just inside the next alcove on your left. Look for Paddle 17. Run the reconstruction, then use the viewer again to identify the porter. Come back and tell me who you saw.")
	line("terms_cut","That call for Brann cost me my private line. I'm glad he heard a familiar voice before the carrier cut out. [He holds up a brass tag stamped 26.] You know whose this was?",{
		{"Eri's. You had her picture at the first sale.","terms_tag"},later})
	line("terms_wire","The line's still good. Sometimes I hold the receiver to my ear and think about the call we didn't make. [He holds up a brass tag.] Do you remember this?",{
		{"Twenty-six. Eri was in the first photograph too.","terms_tag"},later})
	line("terms_tag","She'd slipped away once already. When she went to sit with Osa, the clerk got her face. By the time you met her, they knew which coat to look for. Brann put it on. That one night he gave her bought her a second escape.",{
		{"And they're still holding him. Give me your place at the next sale.","terms_book"},later})
	line("terms_book","[He turns the ledger round.] Read the lines at the bottom. Those are tomorrow's prisoners. As long as the Office accepts my final accounts, I get another page. I can still get those names out.",{
		{"I'll take the rostrum for one sale. You keep the books.","terms_sale"},later})
	line("terms_sale","One sale. I'll put your name down as relief auctioneer. [He reaches inside the ledger for a slip of paper. It's an old list of sailings.]")
	line("terms_fare","[Cavo folds the timetable along a crease worn almost through.] Anything else, Seventeen?",{
		{"Do you still want that passage?","terms_morning"},later})
	line("terms_morning","Every morning.")
end
addConversationTemplate("crsc_rael_sale", sale)
