local t = ConvoTemplate:new {initialScreen="busy",templateType="Lua",luaClassHandler="RaelReceiptHandler",screens={}}
local function line(id,text,options)
	t:addScreen(ConvoScreen:new {id=id,customDialogText=text,options=options or {},stopConversation=options and "false" or "true"})
end
local later={"Give me a moment.","busy"}
line("busy","Leave room for the stretcher, please.")
line("brief","Neral sent you? Good. A recovery team followed us down. They offered to buy both cases before we even put the ramp out. Now they're coming through the trees.",{
	{"Get your people under cover. I'll stay with the load.","guard"},later})
line("guard","[Vela signals the loader.] Bring them down together. Keep the people from the trees off us until both cases are clear.")
line("waiting","The pallet's jammed. I've still got a crew under that ship. Can you cover the ramp?",{
	{"I'm here. Start the winch.","guard"},later})
line("choose","That whine is the pallet giving out. The north case keeps knocking. I hear a man's voice in the south one. Get one clear while we catch the other.")
line("aid","The medic took her to the shelter by the ramp. Let her tell it.")
line("safe","[A woman sits up beside the medic. She presses a torn label into your hand.] Hessa Marrin. I'm a conservator, from Chandrila. You got me out just in time. I caught this on my sleeve. It's all that's left of the cylinder.",{
	{"Read the title with me.","title"},later})
line("title","'Brann Tal. Inventory of unclaimed effects. Take nine.' I heard him do all nine through that partition. A measuring rule. A child's green coat. Every time he reached the coat he stopped.",{
	{"What did he say next?","property"},later})
line("hurt","[The medic splints her arm.] Hessa Marrin. I restore silver on Chandrila. Could you hold that cylinder still? I've heard this nine times. Listen just before he reads the last line.",{
	{"Play Brann's recording.","play"},later})
line("play","[A scrape. Brann clears his throat.] 'One folding rule. One child's coat, green. Both released to family.' [A woman, close to the pickup.] 'Thank you, Brann. You can leave the coat there.'",{
	{"Where did the child go?","property"},later})
line("property","I don't know. They sent the coat. They kept the child. 'Released to family' is what they put on the receipt for the things. You can sign one and still have nobody to take home.",{
	{"Who was prompting Brann?","voice"},later})
line("voice","Tessa Kord. We worked across the same bench. She used to make me read the marks on the back of a piece before she'd tell me who made it. Bring me something of hers on Chandrila. I can show you who paid for it.")
addConversationTemplate("crsc_rael_receipt",t)