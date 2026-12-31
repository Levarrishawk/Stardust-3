local story = ConvoTemplate:new {
	initialScreen = "away", templateType = "Lua", luaClassHandler = "ChandrilaTrialHandler", screens = {}
}
local function page(id, text, options)
	story:addScreen(ConvoScreen:new {
		id = id, leftDialog = "", customDialogText = text, options = options or {},
		stopConversation = options and "false" or "true"
	})
end
page("away","Let's start again. Come speak to me when you're ready.")
page("novice","Only Teras Kasi Masters can enter the Trial. If you're here to train, there are instructors in both galleries and in the Masters' Hall.")
page("pending","Veya Raan sends the summons by mail, Master. Once you have yours, take it to her in the Masters' Hall.")
page("later","Come back when you're ready.")
page("done","Congratulations, Champion.")
page("finish","One moment, Master.")
page("idle","Who are you looking for, Master?")

-- The summons and last year's final
page("summons","Welcome, Master. Seven fighters have signed. The last place is yours if you want it. Before I give you the pen, I want you to talk to Pog Kel. He witnessed last year's final.",{
	{"Why do I need to speak to Pog?","witness_role"},{"I'll hear what he has to say.","accept"},
	{"May I see the summons again?","letter"},{"I need time to decide.","later"}})
page("witness_role","Jori Den surrendered to Rellan Vann. Pog saw it and called for the fight to stop. Rellan landed another blow. People keep asking Pog if Rellan heard him. I want you to hear what Pog actually saw.",{
	{"Where can I find him?","accept"},{"I'll come back.","later"}})
page("letter","Here's the summons I sent you.",{{"I'll speak with Pog.","accept"},{"I'll come back.","later"}})
page("accept","Pog's outside with Talla Ven, on the steps by the gong. Give him a chance to tell you the whole story.")

page("boy","Master Veya sent you? I was the witness for last year's final. Jori went down on one knee and laid his right hand flat on the stone. That's how we surrender. I shouted 'Yield!' as loud as I could.",{
	{"What happened next?","listen"},{"Did Rellan hear you?","interrupt"}})
page("interrupt","I don't know. That's where everyone stops me. I can tell you who did hear me, if you'll let me finish.",{
	{"Was it Talla?","wait"},{"Go on, Pog.","listen"}})
page("wait","She says she heard me. I was watching Jori.",{{"What did you see?","listen"}})
page("listen","Jori looked right at me. He'd heard me. He was starting to get up when Rellan's heel came down on his hand. Then the gong sounded. Talla's right here. Ask her why she waited.")

page("late","I heard Pog call the yield. I could see Jori's shoulder, but his hand was hidden. I leaned out for a better look. By the time I struck the gong, his fingers were broken.",{
	{"What happens if you can't see the hand this time?","keeper"},{"How do I recognize a yield?","stones"}})
page("keeper","I strike as soon as Pog calls it. If you're the fighter standing over him, you'll see the surrender first. That's why every entrant has to practice it.",{
	{"Where do I practice?","stones"}})
page("stones","Go southwest to the practice stones. Lille Nemm will show you two ways a fighter can go down on one knee. Only one of them ends the fight.")

page("practice","Stand close to me. If I put my fist down, I'm bracing myself to get up. Stay where you are. When I lay my palm flat, I've yielded. Step back to the mark three paces east so the witness can see my hand.",{
	{"I'm ready. Show me.","demo"},{"Give me a moment.","later"}})
page("teacher","You stepped back as soon as Lille opened her hand. Good. Now suppose the gong never sounds. When do you stop striking?",{
	{"As soon as I see the open palm.","terms"},{"I'd wait for the gong.","correct"}})
page("correct","Then you'd have time to land another blow. That's how Jori lost the use of his hand. The gong lets the spectators know it's over. You can see the yield for yourself.",{
	{"Understood. I stop when I see the palm.","terms"}})
page("terms","Exactly. Leave the witness a clear view and let Talla handle the gong. Go back to her now. She'll go over the rules before you sign.")

-- Registration and the draw
page("rules","Bare hands only. Put away your weapons, including knucklers, and take off all armor and personal shields. Stick to Teras Kasi and the Brawler unarmed line. Both lunges and Center of Being are out.",{
	{"Which moves can I use?","moves"},{"What happens to my enhancements?","purge"}})
page("moves","Basic strikes, Unarmed Hit 1-3, Stun 1, Blind 1, Spin Attack 1-2, Knockdown 1-2, Dizzy 1, Combo 1-2, Body Hit 1 and Leg Hit 1. You can also use Meditate, Power Boost and Force of Will.",{
	{"And my enhancements?","purge"}})
page("purge","I strip every enhancement before each bout, even a rematch. That includes food, drink, doctor and entertainer buffs. Use a weapon, a forbidden ability or a buff item in the ring and you forfeit the entire Trial. You'll have to start over with Veya.",{
	{"What if I lose a fair fight?","rematch"},{"I accept. Where do I sign?","agree"},{"Run through the rules again.","rules"},{"I need to think about it.","later"}})
page("rematch","If you lose or yield with /peace, you can face the same opponent again. Your earlier wins stand. Come back to me when you've recovered.",{
	{"I accept. Where do I sign?","agree"},{"Let me hear the rules again.","rules"}})
page("agree","Orren Saat keeps the book in the Masters' Hall, beside Veya. Put your name on the eighth line.")
page("draw","You're the last to sign. Your first opponent is Daro Pell. Win that bout and you'll face the winner of Jori Den's fight with Enna Var.",{
	{"Who else is fighting?","bracket"},{"Sign the eighth line.","sign"}})
page("bracket","Rellan Vann, last year's champion, is fighting Odo Mir. Pella Kes fights Hanor Dree. One of those four will make the final.",{{"Sign the eighth line.","sign"}})
page("sign","There. All eight names. Your opponent's still at the south gate. Will you tell Daro he's up first?")
page("gate","You're my opponent? Good. I'm Daro. I've climbed these stairs three times today. Every time I reach the seventh step I remember how many people are going to see me get knocked flat.",{
	{"What got you up here this time?","seventh"},{"Ready to give them a show?","meet"}})
page("seventh","Brek said he'd carry me up if I turned around again. Have you seen the size of that monk?",{{"Come on, Daro. Let's fight.","meet"}})
page("meet","Give me a few seconds to get my breath. Tell Talla at the gong I'm ready. Once she lets us loose, I promise you'll have trouble keeping up.")

page("booking","Ready for your bout? Leave your weapons, armor and shield in your pack. Stay beside me until I call your name.",{
	{"Put me in the queue.","queue"},{"How do I get through the field?","field"},{"I'll come back.","later"}})
page("field","The field stays up. I'll bring you through to the east mark, facing west. Wait for the gong to start. Use /peace if you need to yield. I'll bring you back out when it's over.",{
	{"Put me in the queue.","queue"},{"I need a moment.","later"}})
page("waiting","You're still in the queue. Stay close. When I call you, speak to me again within 45 seconds.",{{"Take me out of the queue.","cancel"},{"I'll wait here.","later"}})
page("warning","You're up. Starting strips all enhancements, including food, drink, doctor and entertainer buffs. They won't come back. Fight bare-handed and unarmored. A forbidden action forfeits the entire Trial.",{
	{"Start the bout. Remove my enhancements.","begin"},{"Step out of the queue.","cancel"}})

-- The semifinal and the final
page("hand","Tessu wraps my right hand before every match. I can close it again, but I spent a year learning to lead with my left. It got me past Enna in the first round.",{
	{"Are you sure that hand will hold up?","wrap"},{"I'll see you in the ring, Jori.","handshake"}})
page("wrap","I can still put my weight on a closed fist. If you see me do that, keep your guard up. I like to catch people reaching for a man they think is beaten.",{
	{"Thanks for the warning. Let's fight.","handshake"}})
page("handshake","You've got the east mark. Tell Talla we're ready for the semifinal. And don't expect me to come running at you like Daro did.")
page("second","You got me fair and square. Rellan's through to the final. You'll want a second in your corner, someone who can spot what he's setting up. I know his tricks. Daro's offered, too.",{
	{"I want you in my corner, Jori.","jori"},{"I'll take Daro. Will you tell him?","daro"}})
page("jori","Gladly. I'll watch Rellan's feet. Go meet his second, Kee Lor, in the east gallery. Kee was in his corner last year, too.")
page("daro","I'll tell him. He'll be halfway to the ring before I finish the sentence. Go see Kee Lor in the east gallery. Kee's been in Rellan's corner for both Trials.")

page("kee","I was standing behind Rellan when Jori went down last year. If you're wondering whether Rellan heard Pog, I can tell you what I heard from our corner.",{
	{"What did you hear?","heard"},{"I'd rather hear it from Rellan.","ask"}})
page("heard","I heard Pog shout. Then I heard Jori cry out. The gong came last. I'd have sworn Rellan could hear everything I could, until I fought in that ring myself. Ask him. He's right here.")
page("ask","He's beside me. Ask him now, before Talla calls you both in.")
page("champ","I heard Pog. I was already bringing my heel down. For a year I've been trying to remember if I could have pulled that kick in time.",{
	{"Did you ever talk to Jori about it?","visit"},{"If you put your palm down today, I'll stop.","final"}})
page("visit","I went to the infirmary every morning. First day I had a whole speech ready. Jori handed me a piece of fruit and asked me to peel it. He couldn't hold a knife.",{
	{"If you put your palm down today, I'll stop.","final"}})
page("final","I'll do the same for you. Tell Talla we're ready for the final.")
page("resume","You beat Rellan. We still need Pog's account of the yield for the record. He's ready now. You won't have to fight again.",{
	{"Let's hear what Pog saw.","call"}})
page("palm","I put my hand down and you stepped away. I could still hear your feet on the stone when Pog called the yield.",{
	{"I saw your hand. That was enough.","asked"}})
page("asked","That's what Jori expected me to do. I'll talk to him tonight. Go see Orren in the Masters' Hall, Champion. He'll need to record the result.")

-- The witness signs the result
page("record","I've written you in as Champion. One question remains. What ended the final? Was it Rellan's hand on the stone, Pog's call, or the gong?",{
	{"Rellan's hand. Let Pog put it in his own words.","pen"}})
page("pen","Take the book and my pen to Pog at the gong steps. I've left a line under your name for the witness. It's his to sign.")
page("write","Orren wants me to write it? All right. 'Rellan Vann yielded when he laid his palm flat on the stone.' Should I put my name under that?",{
	{"Yes, Pog. You saw it. Sign the book.","witness"}})
page("witness","Pog Kel. There. My name's in the same book as the Masters. I'll take it back to Orren. Ama Sol's waiting for you with the champion's sash on the west overlook.")
page("supper","All eight fighters eat together. I've saved your seat, Champion.",{{"I'll take my sash and join them.","collect"},{"Save my seat.","later"}})
page("results","I've got the results here.",{{"Thank you, Orren.","later"}})

-- These actions receive their final text from the live screenplay.
for _,id in ipairs({"demo","queue","cancel","begin","call","collect"}) do
	page(id,"Give me a moment.")
end
addConversationTemplate("chandrila_trial",story)
