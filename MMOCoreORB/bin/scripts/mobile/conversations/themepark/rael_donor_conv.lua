local t = ConvoTemplate:new {initialScreen="courtesy",templateType="Lua",luaClassHandler="RaelDonorHandler",screens={}}
local function line(id,text,options)
	t:addScreen(ConvoScreen:new {id=id,customDialogText=text,options=options or {},stopConversation=options and "false" or "true"})
end
local later = {"Excuse me a moment.","later"}
line("courtesy","Supper is by invitation. The cafe is on the other side of the lobby.")
line("later","Of course. We'll keep your place.")
line("guest","[Kel holds a spoon up to the light.] My father made these. I bought the whole service back at auction. First time I've eaten off it since I was nine.")
line("singer","Daro always insists on singing the second part. If I take a breath he thinks the song is over.")
line("host","The three guest chairs are on the door side of the table. Daro Venn is in the middle, opposite you.")
line("patron","[Venn turns his glass by the stem.] Tell me something about the piece that isn't in the catalogue.")
line("clerk","The foundation settles the accounts after the last course. I have two more to put through.")
local seat = {"I'll take the place Senator Mothma offered me.","place"}
line("intro_silver","[Tavi reads a card.] A buyer of fine silver, recommended by Luthen Rael. He says you weighed a songbird in your palm and made him a very honest offer. He underlined 'honest' twice. Your place is nearest the door.",{seat,later})
line("intro_collector","A connoisseur from Galactic Antiquities. Mr. Rael says you once priced a piece by the patch of silver somebody had rubbed away. Daro will like that. You have the middle chair.",{seat,later})
line("intro_musician","Mr. Rael has put you down as a musician. He says you were the only customer who asked him where the other half of the duet had got to. We've had to disappoint the accompanist. You're dining with us. Your place is at the far end, opposite Sila.",{seat,later})
line("place","[She sets out your card.] Sit on this side of the table and speak to Daro Venn across from you. Take another guest chair if yours is occupied.")
line("stand","Mr. Rael promised us a story with supper. Sit in one of the three chairs on the door side so I can hear it.")
local wind = {"Tap out the little bird's five notes on your glass.","five"}
line("toast_silver","Rael's silver buyer! I paid for two birds and got half my money back. What do you suppose was wrong with the second?",{wind,later})
line("toast_collector","A connoisseur. Good. The catalogue says 'one mechanical bird, maker unknown.' You've seen the mark. What would you put in its place?",{wind,later})
line("toast_musician","A musician at last. Sila says I'm always coming in at the wrong moment. Settle something for me. How did the pair sound together?",{wind,later})
line("five","[At the fifth note Venn takes a breath to whistle. Across the table Sila raises one finger.] Wait. This was the bit we argued about. When did the second bird come in?",{
	{"Before the sixth. The first turned to listen.","early"},
	{"It waited for the sixth and copied the tune.","echo"},later})
line("echo","[Sila repeats your five notes exactly. Venn frowns.] That's the one they showed me this morning. At our first supper I could never quite finish the phrase.",{
	{"Try the five notes again.","five"},later})
line("early","[Sila slips a note under the last tap. Venn turns to her, laughing.] Yes! Like that. I sent it back to the workshop for doing that. Why did the maker leave it in?",{
	{"Osa made it for Tess, who always came in early. She wanted an answer. An echo would wait.","invite"},
	{"I should tell it again from the beginning.","five"},later})
line("invite","[Venn writes your name below his on a stiff white card.] I owe Osa Kord half a fee. Come to Superintendent Vey's private showing. Tell him what you told me. Have Meret Dorn countersign this before you go.")
line("card","Meret Dorn has the settlement book, at the small table opposite Tavi. Give her my card.")
line("terms","[Meret slips Venn's card into the guest roll.] Two payments left. A school satchel and a set of copper pans, both going back to Company Rows. Brann Tal's tools are under dispute. Those stay here.",{
	{"Why are there addresses on the last page?","terms_end"},later})
line("terms_end","They go over with the payment. At closing I give the original guest roll to the last sponsor. That's you. If the senator recalls the payments first, I have to surrender it. [She sets down her pen.] I'll wait for your word.")
line("choice","If I settle now you'll have every name, including the collection agents. The Office gets both addresses. If you want this stopped, Senator Mothma is across the landing.",{
	{"Let me see what I'd be signing.","confirm"},
	{"Hold the payments. I'll speak with Mon Mothma.","hold"}})
line("hold","I'll leave the last line open. Across the landing, straight past the middle door.")
line("confirm","[Two names sit above the seal. Vela Oss. Jori Pell.] Once I send these receipts the Office has their addresses. Are you authorizing both payments?",{
	{"Yes. Finish the purchases and give me the original roll.","settle"},
	{"Keep the book open. I'll speak to the senator.","hold"}})
line("settle","[The seal turns green twice. Meret waits for the last page to feed through.] Both receipts acknowledged. A moment, please. I have to bind the original.")
line("original","[Meret slides the bound original across the desk.] The collectors sign on the back. Two names on the printed line. The third wrote in the margin.",{
	{"Turn it over and take the original guest roll.","full"}})
line("full","[Under the fold, in cramped script, someone has signed 'Iven Sar, relief collections.' You slip the roll inside your coat.] Take your invitation back to Tavi Noll at the door.")
line("stopped","The senator has recalled the payments. Hessa kept the place cards. Her table is outside the hotel, west of the steps.")
line("short_ready","[Tavi notices the little roll of place cards.] Hessa's hand. She even copied the soup stain. Venn left word that you were coming.",{{"Present Venn's invitation.","admit"},later})
line("full_ready","[Tavi sees the binding under your arm.] They let you carry the original? Then you'd better let me take your coat. Venn left word that you were coming.",{{"Present Venn's invitation.","admit"},later})
line("admit","[Tavi punches the corner of the card and hands it back.] You're on the list for the private showing. Superintendent Orlan Vey asked to have the seat beside him kept free.")
line("listed","Your place at the showing is confirmed. Keep the card with you.")
addConversationTemplate("crsc_rael_donor",t)
