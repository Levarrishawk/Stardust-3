local t = ConvoTemplate:new {initialScreen="private",templateType="Lua",luaClassHandler="RaelTermsHandler",screens={}}
local function line(id,text,options)
	t:addScreen(ConvoScreen:new {id=id,customDialogText=text,options=options or {},stopConversation=options and "false" or "true"})
end
local later = {"Give me a moment.","pause"}
line("pause","I'll wait.")
line("private","Sale's over. Leave the paddles on the table, please.")
line("closed","[Cavo counts the empty places.] Seventeen. I wondered how long it would take you to come back. Did Pevo tell you what I charged Rael?",{
	{"I saw what he paid. What did you ask for?","ticket"},later})
line("ticket","A price. I wanted to know what a single passage off Coruscant would cost. He had a little book with the sailings in it. Ran his finger down the page. Asked if I could start on Centaxday.",{
	{"Start doing what?","job"},later})
line("job","Permanent auctioneer on the Imperial circuit. Every sale, every district. I'd see the names on the removals list a day before the vans went out. Imagine what you could do with a day.",{
	{"How did you get the Office to hire you?","proof"},later})
line("proof","They'd lost track of whole families. I said I could bring them in. They gave me one sale to prove it. [He runs his thumb down the edge of the book.] The little bird was my interview.",{
	{"Show me what happened when Pevo bought it.","listen"},later})
line("listen","Three bidders gave statements. I've set them out along the walls. Fit the picture together, then take Pevo's place by the viewer. I want you to see what he saw.")
line("notes","Four, nine and twenty-one. Two along one wall, one against the other. Listen to each of them. Then try the viewer by the entrance.")
line("position","Face me from a pace to the left of the viewer by the entrance. Run the reconstruction. When you see the two of them together, use the viewer again to identify the porter.")
line("cut","That call for Brann cost me my private line. I'm glad he heard a familiar voice before the carrier cut out. [He holds up a brass tag stamped 26.] You know whose this was?",{
	{"Eri's. You had her picture at the first sale.","tag"},later})
line("wire","The line's still good. Sometimes I hold the receiver to my ear and think about the call we didn't make. [He holds up a brass tag.] Do you remember this?",{
	{"Twenty-six. Eri was in the first photograph too.","tag"},later})
line("tag","She'd slipped away once already. When she went to sit with Osa, the clerk got her face. By the time you met her, they knew which coat to look for. Brann put it on. That one night he gave her bought her a second escape.",{
	{"And they're still holding him. Give me your place at the next sale.","book"},later})
line("book","[He turns the ledger round.] Read the lines at the bottom. Those are tomorrow's prisoners. As long as the Office accepts my final accounts, I get another page. I can still get those names out.",{
	{"I'll take the rostrum for one sale. You keep the books.","sale"},later})
line("sale","One sale. I'll put your name down as relief auctioneer. [He reaches inside the ledger for a slip of paper. It's an old list of sailings.]")
line("fare","[Cavo folds the timetable along a crease worn almost through.] Anything else, Seventeen?",{
	{"Do you still want that passage?","morning"},later})
line("morning","Every morning.")
line("after","One sale. I'll have the books ready. You'd best take that receipt back to the man who paid it.")
addConversationTemplate("crsc_rael_terms",t)
