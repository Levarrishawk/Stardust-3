local function line(t,id,text,options)
	t:addScreen(ConvoScreen:new {id=id,customDialogText=text,options=options or {},stopConversation=options and "false" or "true"})
end
local function saw(t)
	local later = {"Another time.","hull_pause"}
	line(t,"hull_pause","Bring me the whole count.")
	line(t,"hull_print","[Saw turns the rubbing upside down.] They still use that broken stamp. Nine, four, four, one. Which name is she wearing now?",{
		{"The Orison. I need people who know her.","hull_bell"},later})
	line(t,"hull_bell","Second Bell. At the end of a shift you could hear the miners singing before she came through the dust. Two of my people worked her. One of them won't put a foot back on her deck.",{
		{"Where do I find them?","hull_mate"},later})
	line(t,"hull_mate","Daro's here in camp, just north of me. Ina's gone out to the First Bell. Same yard, same fittings. Go and see how many people you can get off her.")
	line(t,"hull_count","[Saw hangs up the receiver.] Ina says you stayed after the board went clear. How many came out?",{
		{"Sixteen. Eight from each deck. I'll need both crews.","hull_terms"},later})
	line(t,"hull_terms","The first report I got said eight. Signed by a purser who spent twelve years getting the other eight into the record.",{
		{"I won't leave until both decks are clear.","hull_relief"},later})
	line(t,"hull_relief","Then you've got your relief crew. You tell Rael he can have a ship full of witnesses. He'll have to take the quiet ones as well.")
end
createMissionGiverConvoTemplate("rael_saw_convotemplate","rael_saw_conv_handler",saw)
local t = ConvoTemplate:new {initialScreen="busy",templateType="Lua",luaClassHandler="RaelCrewHandler",screens={}}
local later = {"Give me a moment.","busy"}
line(t,"busy","Mind the loose plating.")
line(t,"deck","We went round with the shifts. I used to know which men were coming home by the sound of their boots. Ina knew them by the way they signed for their bedding.",{
	{"Saw said one of you won't go back.","refusal"},later})
line(t,"refusal","Ina. Said she'd go through it once with you on the sister ship. You'll find the First Bell northwest of camp. Use the boarding station by the wreck. She's waiting inside.")
line(t,"again","Northwest. Take the boarding station into the First Bell. It's still got power.")
line(t,"purser","I'm not going back on the Second Bell. Take my place for one crossing here. I'll walk it with you.",{
	{"What's my job?","exercise"},later})
line(t,"exercise","Get the shift ashore. Read the crew board on the left, then bring the lift through. You can believe every word on that board. I did.")
line(t,"walk","You have the watch. I'll keep the count.")
line(t,"quiet","The night shift slept through the crossing. When the call came, nobody answered. I signed the all-clear. [She taps the underside of a bunk.] We found them when the cutters came to strip this deck. [She shuts the register.] My brother had the bunk you're standing by.",{
	{"The Orison still has these berths.","promise"},later})
line(t,"promise","Then I'll come. And this time I want to hear the second bell myself. Tell Saw the count.")
addConversationTemplate("crsc_rael_hull",t)