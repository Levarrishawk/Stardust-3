local story = ConvoTemplate:new {
	initialScreen = "away", templateType = "Lua", luaClassHandler = "ChandrilaTrialHandler", screens = {}
}
local function page(id, text, options)
	story:addScreen(ConvoScreen:new {
		id = id, leftDialog = "", customDialogText = text, options = options or {},
		stopConversation = options and "false" or "true"
	})
end
page("welcome","Welcome, Master. You've drawn Daro Pell in the quarterfinal of the Trial of Eight. Three wins take the title. Bare hands only. No knucklers, armor or shields. We strip all enhancements before each bout. Use a weapon, a buff item or a move outside Teras Kasi or Brawler unarmed and you start over from the quarterfinal. Will you fight?",{
	{"I accept. Send me to the ring.","enter"},
	{"Which moves are allowed?","rules"},
	{"How do the rounds work?","rounds"},
	{"No. I'll come back another time.","decline"}})
page("rules","Basic strikes, Unarmed Hit 1-3, Stun 1, Blind 1, Spin Attack 1-2, Knockdown 1-2, Dizzy 1, Combo 1-2, Body Hit 1 and Leg Hit 1. Meditate, Power Boost and Force of Will are permitted. Both lunges and Center of Being are forbidden.",{
	{"I accept. Send me to the ring.","enter"},{"How do the rounds work?","rounds"},{"I'll come back later.","decline"}})
page("rounds","Quarterfinal, semifinal, then the championship. Stay ringside after a win to fight again automatically. Walk away between bouts to take a break. A fair loss or /peace lets you retry that round. Every start removes food, drink, doctor, entertainer and other enhancements.",{
	{"I accept. Send me to the ring.","enter"},{"Which moves are allowed?","rules"},{"I'll come back later.","decline"}})
page("decline","As you wish, Master. Come back when you're ready to fight.")
page("enter","Take your place by the ring. Wait for the gong before you strike.")
page("resume","Ready for your next bout?",{
	{"I'm ready. Send me in.","enter"},{"Remind me of the permitted moves.","rules"},{"I'll come back later.","decline"}})
page("queued","You're in the draw. Stay by the ring and you'll be called in automatically.",{
	{"I'll wait here.","wait"},{"Give me a break before I fight.","pause"}})
page("wait","Watch the ring. Your name will be called as soon as it's your turn.")
page("pause","I've taken you out of the queue. Come back when you're ready to resume.")
page("prize","You beat all three opponents. Your victory stands, Champion. Have you got room for the Sash of the Eight?",{
	{"I'll take my prize.","claim"},{"I'll collect it later.","later"}})
page("claim","Congratulations, Champion.")
page("later","I'll keep it safe for you.")
page("champion","Welcome back, Champion. Your name is in the book alongside the other winners of the Trial of Eight.")
page("novice","Only Teras Kasi Masters can enter the Trial of Eight. There are instructors in both galleries and in the Masters' Hall.")
page("keeper","I start and stop each fight. To enter, speak to Presiding Master Veya Raan in the hall beneath the gong.")
page("daro","Daro Pell. If we draw each other, keep your hands up. Most people give me one free shot when the gong sounds.")
page("jori","Watch a few bouts from here. You'll see who leaves their feet too close together. I can put those fighters on their backs with one sweep.")
page("rellan","I've held this title for a year. If you want it, win your first two fights. I'll be waiting.")
page("away","Come speak to me again when you're ready.")
page("reply","Good luck, Master.")
addConversationTemplate("chandrila_trial",story)
