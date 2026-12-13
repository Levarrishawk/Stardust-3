local t = ConvoTemplate:new {initialScreen="private",templateType="Lua",luaClassHandler="RaelChairHandler",screens={}}
local function line(id,text,options)
	t:addScreen(ConvoScreen:new {id=id,customDialogText=text,options=options or {},stopConversation=options and "false" or "true"})
end
local later = {"Excuse me a moment.","pause"}
line("private","Hotel collections. Have your ticket ready, please.")
line("pause","I'll be here.")
line("close","[A mover is counting chairs on the landing.] Supper's finished. The superintendent wants his lot downstairs before his guests finish saying goodbye. Did you leave something in there?",{
	{"Show him the circle on the programme and the ticket.","order"},later})
line("order","Twelve. I had that one on the cart and the musician made me put it right back. Said somebody was coming for it. Take it yourself, then. It's just inside the middle room, on the aisle beside Vey.")
line("fetch","Go back into the concert room. Take twelve by the frame. Pull on the covering and you'll have the whole seam out.")
line("lift","Brass doors at the far end of this landing. Use the keypad on the brass frame. The porter downstairs will take the chair. Keep your ticket for the gate.")
local introductions = {
	named="[She draws the Imperial key out of the lock.] I gave him the wrong day. If he asks again, you delivered the packet on a Taungsday. We ought to agree on that much.",
	quiet="[She withdraws an Imperial key.] You turned two pages together. I had to play the last sixteen bars from memory. Thank you for looking down."
}
local questions = {
	rescue="I told them I'd bring you out. Are you a prisoner here?",
	employee="I said we ought to treat you as an Imperial employee. Who pays you, Tessa?",
	ask="I asked whether you got a say. So I'm asking you. Do you want me to take you out of here?"
}
for mode,intro in pairs(introductions) do
	for id,q in pairs(questions) do line(mode.."_"..id,intro,{{q,id},later}) end
end
local mother = {{"You got away. What happened after Coruscant?","sale"},later}
line("rescue","I sign for this key every morning. I can take my lunch anywhere on the street. At the end of the day they count the keys. They count us, too.",mother)
line("employee","The Office for the Return of Personal Effects. Same rate as a junior clerk. There's even a deduction for a pension. I'd love to know where they think I'll spend it.",mother)
line("ask","I want you to stay for ten minutes. That's the first thing anyone's let me ask for in a very long time.",mother)
line("sale","Your packet worked. I went back to see my mother once. I thought I'd got away with that, too. Months later I saw her work at a sale. I put my hand up. Two men sat down, one on either side of me.",{
	{"Vey's men?","terms"},later})
line("terms","One of them had a job for me. Take down what each prisoner brought in. Have them say it in their own voice. I asked what happened to the things when somebody died.",{
	{"What did he tell you?","dead"},later})
line("dead","Same auction. Same invitation to come and claim them. Imagine hearing your husband speak and spending everything you have to reach him. I said I'd do it if I could keep a second catalogue. I move the dead across myself, one name at a time.",{
	{"You took their voices.","voices"},later})
line("voices","Yes. Tell me what you think I should have done with them. [She lays three cylinders on the recording bench.]")
line("bench","Take the cylinders in order. The little lever plays one again if you need it to.")
line("handle","[Tessa catches the stylus before it can go round again.] He stopped there. Usually I have to ask them to stop.",{
	{"Did you find the cup?","green"},later})
line("green","Bin forty-one. I put the handle inside the cup and packed a strip of cloth round it so it wouldn't rattle.",{
	{"And his son?","boy"},later})
line("boy","[She puts the key flat on the bench.] I know where the cup is. I don't know where the boy is. Here. I want you to see the two entries they made for his father.")
line("catalogue","Stay a moment. Same man, same green cup. Two entries in the sale book.",{
	{"Show me the entries.","cat_open"},later})
line("cat_open","Put them side by side on my bench. Vey paid extra for the second picture. Tell me who he wanted identified.")
line("cat_hint","Use the bench. Cover up everything that was in the first picture. What's left?")
line("cat_visitor","The boy had been standing there an hour. Then a woman came in and he ran to her. That's when the clerk took the second picture.",{
	{"What did the clerk write down?","cat_next"},later})
line("cat_next","'Next household.' If you'll take in a child, you'll sign for his father's things. Give them your address. There's another family beside that one in the book.",{
	{"Where are they being taken?","cat_ship"},later})
line("cat_ship","Permanent labour allocation. The Orison makes one stop for the bidders to inspect the final lots. I've disputed the value of Brann's tools. His little file is worth a fortune to us now.",{
	{"Can you keep the sale open until we board?","cat_book"},later})
line("cat_book","You'll have to do that at the inspection. I can get these two families back together on the ship if I have their names. But Vey can take this book off me any time he likes.",{
	{"Give her both names. Let them find each other.","cat_names"},
	{"Leave only the lot numbers. We'll match their effects aboard.","cat_numbers"},later})
line("cat_names","[She copies both names in a fine, upright hand.] Now I can tell the boy who's coming. There's something else. That silver perch of yours.")
line("cat_numbers","Forty-one and fifty-eight, then. We'll need the effects booth to sort out who belongs with whom. Wait. Let me see that perch.")
line("cat_perch","[Tessa turns the empty perch over and rubs a thumb along the seam.] My mother made these. See where she finished the join? I used to sit on her knee and hold the ends together.",{
	{"Rael sent me out with it.","cat_stencil"},later})
line("cat_stencil","He told you to bring this, didn't he? Ask him when he bought it. [She hands it back.] Take that workshop rubbing to Saw Gerrera on Lok. Show him the split in the crescent. Ask him what the Orison used to be called.")
line("cat_after","[She slides the book under the bench.] I'll keep the tools here as long as I can.")
addConversationTemplate("crsc_rael_chair",t)
