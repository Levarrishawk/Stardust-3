local story = ConvoTemplate:new {
	initialScreen = "away", templateType = "Lua", luaClassHandler = "ChandrilaTrialHandler", screens = {}
}
local function page(id, text, options)
	story:addScreen(ConvoScreen:new {
		id = id, leftDialog = "", customDialogText = text, options = options or {},
		stopConversation = options and "false" or "true"
	})
end
page("away","Only the Masters whose names are in the book may enter the Trial.")
page("later","I'll keep your place.")
page("done","Eight places at table, Master. That includes the ones who lost.")
page("finish","I'll see you after the gong.")
page("idle","Follow the mark in your journal. If Talla has called you, speak to her on the gong steps.")
page("summons","Last year we asked two men what happened. One was in the infirmary. The other had his back to it. Go and ask the boy who was looking straight at it.",{
	{"I'll find Pog.","accept"},{"Let me read your letter again.","letter"},{"Another time.","later"}})
page("letter","The letter.",{{"I'll find Pog.","accept"},{"I'll come back.","later"}})
page("boy","Jori put his hand flat on the stone. I called the yield.",{
	{"Go on. I'm listening.","listen"},{"Did Rellan hear you?","interrupt"}})
page("interrupt","I don't know. Everyone asks me that. Can I finish?",{
	{"What about Talla?","wait"},{"Of course. Go on.","listen"}})
page("wait","She had the hammer in her hand. I had my eyes on Jori. They're two different things.",{{"Tell me what you saw.","listen"}})
page("late","I looked down to check before I struck the gong. Long enough for one more blow. Ask Lille to show you the two hands.",{{"I'll go to the practice stones.","stones"}})
page("practice","Stand beside me. Hold your ground for a fist. When the palm opens, step east to your mark. I'll do it as often as you need.",{{"Show me.","demo"},{"Later.","later"}})
page("teacher","The hand ends the fight. The boy tells me. The gong tells the people at the back.",{{"I'll hear the terms from Talla.","terms"}})
page("rules","Bare hands. No weapons, even knucklers. No armor or personal shield. Only Teras Kasi and Brawler unarmed techniques. Both lunges and Center of Being are forbidden. Use a weapon, a forbidden ability or a buff item and Orren strikes out your whole line. Even in the final.",{
	{"Which techniques are permitted?","moves"},{"What happens when I step up?","purge"}})
page("moves","Ordinary bare strikes. Unarmed Hit 1-3, Stun 1, Blind 1, Spin Attack 1-2, Knockdown 1-2, Dizzy 1, Combo 1-2, Body Hit 1, Leg Hit 1. Meditate, Power Boost and Force of Will. Nothing else.",{{"What about enhancements?","purge"}})
page("purge","Every start removes all temporary enhancements, even your own. Food, drink, doctors and entertainers included. No refunds. The field stays up. I'll bring you in and send you out when the bout ends. Yield with /peace or lose fairly and you may face the same fighter again. Cheat and you start over with Veya.",{
	{"I accept all the rules. I'll sign with Orren.","agree"},{"Read them again.","rules"},{"Not yet.","later"}})
page("draw","Daro Pell against you. Jori Den against Enna Var. Rellan Vann against Odo Mir. Pella Kes against Hanor Dree. The eighth line is yours.",{{"Sign the book.","sign"}})
page("gate","Brek saw me turn back three times on that seventh step. Would you mind going in first? Once there's somebody in there I know exactly what to do.",{{"I'll meet you in the ring.","meet"}})
page("booking","Leave your armor, shield and weapons in your pack. I'll send you through the field to the east mark facing west. Wait here for your name, then speak to me again.",{{"Put my name in the queue.","queue"},{"Later.","later"}})
page("waiting","You're in the queue. Wait by the gong steps until I call you.",{{"Leave the queue.","cancel"},{"I'll wait.","later"}})
page("warning","Begin this bout? All active enhancements will be removed and will not return after the fight. This includes food, drink, entertainer and doctor buffs. No weapons or armor. A forbidden action costs you the entire Trial.",{{"Begin bout.","begin"},{"Step away.","cancel"}})
page("hand","Tessu, leave the thumb free. People keep offering me the better side. I spent a year learning to fight from the other one.",{{"I'll take the east mark. Face me there.","handshake"}})
page("second","You saw the difference. A fist can hold a man up. A palm asks him to stop. Do you want me in your corner?",{{"Yes. Stand with me, Jori.","jori"},{"I'll ask Daro.","daro"}})
page("kee","Rellan beat Odo, then Pella. I was close enough last year to tell you what he heard.",{{"Tell me.","heard"},{"I'll ask him myself.","ask"}})
page("champ","I've told it both ways in my head. In one I had time. In the other I didn't. He still had to ask me to cut up his breakfast.",{{"Tell Talla we're ready.","final"}})
page("resume","The bout is decided. Show Pog the hand again. Take a step back so he can see.",{{"Step back and let Pog call it.","call"}})
page("palm","You stopped before he called it.",{{"You asked me to.","asked"}})
page("record","Your name opposite Rellan's. What time shall I put for the end of the bout?",{{"Give Pog the pen.","pen"}})
page("write","When his hand opened. That's when it was over.",{{"Orren needs you to write that down.","witness"}})
page("supper","Supper.",{{"Take the eighth seat.","collect"},{"Save my place.","later"}})
page("results","The draw.",{{"Thank you.","later"}})
for _,id in ipairs({"accept","listen","stones","demo","terms","agree","sign","meet","queue","cancel","begin","handshake","jori","daro","heard","ask","final","call","asked","pen","witness","collect"}) do
	page(id,"Very well.")
end
addConversationTemplate("chandrila_trial",story)
