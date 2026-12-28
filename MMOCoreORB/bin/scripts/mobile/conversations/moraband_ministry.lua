local t = ConvoTemplate:new { initialScreen="hello", templateType="Lua", luaClassHandler="MorabandMinistryHandler", screens={} }
local function line(id, text, options)
	t:addScreen(ConvoScreen:new {
		id=id, customDialogText=text, options=options or {}, stopConversation=options and "false" or "true"
	})
end
local later = {"Give me a moment.", "later"}
line("hello", "Archaeological Outpost", {})
line("later", "Take your time.")
line("gone", "We'll have to pick this up another time.")
line("appeal", "I'm Kess. I make casts for the Ministry. One off Sadow's wall and one from Hord's causeway. Same nine names. CT thinks I've charged twice for one job. He wants to destroy the duplicate.", {
	{"Which one?", "witness"}, later})
line("witness", "Exactly. Ask CT-212 which tomb he thinks I'm lying about. Tell him you'll witness the disposal. Then get him to turn the casts over.")
line("manifest", "Your attendance as a witness is recorded. Two identical sets of nine names. Select a cast for disposal.", {
	{"Turn both of them over.", "edges"}, {"The names do match.", "hint"}, later})
line("hint", "An excellent observation. Kess insists that I show you the part without the names.", {{"Compare the edges.", "edges"}})
line("edges", "[A star curls around the edge of one impression. Across the other runs a coarse joint between two paving stones.] What shall I enter in the record?", {
	{"Different edges. Preserve both for inspection.", "stay"}, {"The names are identical.", "hint"}, later})
line("stay", "Disposal suspended. I shall enjoy telling Stores they must find another shelf. Director Kor handles independent surveys. Look for her in the casting yard.")
line("brief", "The Imperial Ministry of Archaeology needs an independent reading. Two tickets from the same crew, or one sold to us twice? Inspect the field readers at Sadow and Hord in either order. Watch the descent. The vermin here have killed better armed people than us.", {
	{"I'll examine both sites.", "north"}, {"What does it pay?", "pay"}, later})
line("pay", "Five hundred credits for settling the dispute. Please don't try making up the difference by digging. Somebody had that idea several thousand years before you.", {
	{"I'll examine both sites.", "north"}, later})
line("north", "Use the Ministry readers on the approaches. At Sadow, check the depth of the hollow. At Hord, look below the break. Bring both readings back to CT-212. Ask CT for directions or a fresh marker at any time.")
line("compare", "The chart and the paving joint fit. But both impressions end in the name Vey. Explain.", {
	{"On shift 18 Vey matches Iri. On 23 it matches Daro.", "cleared"},
	{"One worker signed the same way twice.", "hands"}, later})
line("hands", "On the earlier ticket, the last stroke hooks back on itself. On the later one, it trails off the edge. Try comparing each signature with its neighbours.", {
	{"Read the two sheets again.", "compare"}, later})
line("cleared", "Two authentic finds. Kess Varo is cleared for duty. [The droid addresses her.] Your next shift begins at dawn. [Kess laughs.] That's the first good thing you've said to me all year. Go tell Eleth who wrote the names.")
line("second", "Kess wants to know what was wrong with Vey's hands. I'd like to know why the foreman fed eight and signed for nine. Compare the repairs at the Reliquary and Ragnos. Follow the ration marks from Pall to XoXaan. Then check Reltha's paving stone at Bane.", {
	{"I'll take both surveys.", "south"}, later})
line("south", "You can take the pairs in either order. The readers hold your notes. When you have both answers, look for an old stone laid upside down beneath the great helm. Do leave the dead in peace.")
line("filing", "Coruscant wants the procession report. We can attach a signed translation of all nine names. Then every copy goes under seal. Or Kess can take an unsigned hand copy to the cutters at Dreshdae. No locations. No means of proving where it came from.", {
	{"What would preserving the originals mean?", "official"},
	{"What could the cutters keep?", "copy"}, {"I need time.", "later"}})
line("official", "The full record will be indexed under the workers' names. A scholar with clearance can prove your discovery. Kess will surrender her copy. Once the case is sealed I can't change it.", {
	{"Seal the complete plate under the nine names.", "seal"}, {"Reconsider.", "filing"}, later})
line("copy", "The Ministry will keep the chronology and the casts under site numbers. The names go home with Kess. Her neighbours can read them, but nobody can authenticate that sheet. This is our last chance to sign it.", {
	{"Give Kess the names. File only the repairs.", "release"}, {"Reconsider.", "filing"}, later})
line("seal", "Filed under Vey. [Eleth adds a second index slip.] I'm saving a place for whoever called the roll.", {
	{"What's the valley still worth?", "answer"}, later})
line("release", "[Kess folds the sheet into her glove.] My father still calls the shift at the quarry. I'll ask him to read the names tomorrow.", {
	{"What's the valley still worth?", "answer"}, later})
line("answer", "Yesterday I could name five lords from that ridge. Today I can name the people who put the gold back.")
line("abridged", "Processional repairs. The order to gild the road-facing stone postdates the theft of the bronze fittings. Work crew unidentified. [No translation is attached.]")
line("file", "The work was done after the tombs had been robbed. The procession saw new gold. Behind it a crew of eight kept writing a ninth name. Iri, Daro, Nem, Sava, Orun, Tir, Esh, Kela. And Vey.")
line("cadence", "[Eight little taps on the crate. The loader waits.]", {{"Here.", "ninth"}, later})
line("ninth", "[She closes her fist on the ninth beat and smiles.]")
line("valley", "Valley readers", {})
line("route", "Which location shall I mark?", {})
for _, key in ipairs({"kess","ct","eleth","bray","clerk","loader","orderly","omor","sadow","hord","reliquary","ragnos","pall","xoxaan","bane","academy","freight"}) do
	line("way_" .. key, "Location marked.")
end
line("directions", "The shuttle lands north of these scales. Cloning is west of the yard. The bunker lies beyond it. Field parties muster at the eastern wall. Watch the guards. A field contract confers no immunity.")
line("archive", "Filed observations", {})
for _, key in ipairs({"north_notes","road_notes","ration_notes","roll_notes"}) do
	line(key, "Personal notebook", {})
end
line("kess", "Iri wrote Vey here. Daro wrote Vey there. What was wrong with Vey's hands?")
line("bray", "A tomb can be ready long before the man is. Some of us doubt Naga Sadow ever came back to use it.", {
	{"What survived?", "bray_more"}, later})
line("bray_more", "A chart in the stone and a hollow behind it. I once thought I could walk inside. I'd have to be about as thick as my thumbnail.")
line("taelan", "They made Tulak Hord's armour big enough for you to see it from here. Try finding the face.", {
	{"How do I get across the break?", "taelan_more"}, later})
line("taelan_more", "You don't. My last assistant could fly. You're taking the long way. Use the reader on this side. I put a camera under the lip before we lost the rope.")
line("bex", "Two crowns over one doorway. Imagine being the next lord and having to walk between them.", {
	{"What would you look for?", "bex_more"}, later})
line("bex_more", "Holes. The one thing a thief can't carry off is the hole where he put his lever.")
line("omor", "The oldest copies call this place Korriban. The oldest copy I have is itself a copy. Keep that in mind.", {
	{"Why did you give up solitary watches?", "omor_more"}, later})
line("omor_more", "Listen to the gap before I say my name on the Pall recording. I thought somebody was waiting for me.")
line("reltha", "One master. One apprentice. Every student I bring here counts the doors and thinks they've proved something.", {
	{"What do you make of Bane's tomb?", "reltha_more"}, later})
line("reltha_more", "You can date the doorway. Now tell me when somebody last fixed the step.")
line("cargo", "Three cases cleared for departure. Now one of them sounds as though it's chewing. Find out what the loader left beside the power droid. Check the cases on the freight reader and report back.", {
	{"I'll check the freight.", "cargo_start"}, later})
line("cargo_start", "First talk to the Twi'lek loading the cases. The freight reader is beside Kess.")
line("loaded", "The unused filters were beside the power droid all night. It ticks when it's warm. Had to borrow the old lining for that case. Don't tell Stores.")
line("cargo_end", "[The orderly lifts the lining.] Pelko bugs. A whole clutch in the old felt. [The loader grins as the clerk breaks the seals on the other two cases.]")
line("sky", "A collector wants to buy a route off Sadow's star chart. My guide stars are upside down. Try another point of view at the Sadow field reader.", {
	{"I'll try the sight lines.", "sky_start"}, later})
line("sky_start", "Take the drawing. No need to wait for night. I've plotted both stars against the stone.")
line("sky_end", "The buyer will be disappointed. I think he'd already hired a ship.")
line("roost", "The stone hands at XoXaan are closing. At least that's what the last party told me before they asked for new filters. Check their profiles against the temple reader.", {
	{"I'll find a better stopping place.", "roost_start"}, later})
line("roost_start", "Use the recording. Don't stand under those hands yourself.")
line("roost_end", "The bare spur it is. I'll send the surveyor round the long way. You may have saved me a week's supply of clean filters.")
line("lesson", "There's a teaching room on the old plan of the Academy. It marks the master's place on the platform. I don't think it's right. Try my reconstruction at the reader on the southern forecourt.", {
	{"Let me see that plan.", "lesson_start"}, later})
line("lesson_start", "You'll want company on that walk. Stay outside. The reader can show you every seat.")
line("lesson_end", "[Omor scratches out a label.] Examination chamber. Examiner unknown. I wonder how long the one on the platform had been standing there.")
line("dreshdae_family", "My father's Tovan Varo. You'll find him at the cutting yard near the north gate of Dreshdae. Ask for water before you ask him about work. It's an overland journey, five and a half klicks southeast. No passenger service back.", {{"Mark the village gate.", "dreshdae_way"}, later})
line("dreshdae_way", "The water bowl at Dreshdae's north gate is at 1106, -5289. Follow the terrain southeast. Ask any resident to mark the overland return to the outpost.")
line("last_class", "Here's the class register. We can look at the records together.")
line("cave_search", "Here. This is where the search party set up.")
line("watch_survey", "Let's look at the survey together.")
line("house_silence", "I'll put Den on the line.")
line("repo_visit", "The Repository is in the bunker on the west side of the outpost.")
line("repo_comment", "I have the signed finding here.")
line("ward_bird", "Here. Dr. Seln is on the temple circuit.")
line("reliq_claim", "I'll put the Reliquary desk on the line.")
line("hord_rescue", "Take the receiver. Brek has the upper line.")
line("sadow_body", "I'll let Ivo explain why she hasn't taken off yet.")
line("ragnos_rise", "Take the calling copy. Tallis will read the other parts.")
line("bane_doors", "Six impressions, one packing list. Let's lay them out.")
line("bane_map", "Reltha Aiden has the new survey of Darth Bane's tomb.")
line("waste_search", "Listen for the cough. Same place every time.")
line("trade_papers", "It's right there. Go on, kick it.")
line("trade_desk", "The Freight Loader is at -1722, -656. Ask about the blue case. Jessa Rinn in Dreshdae at 1095, -5290 has the other copy.")
line("waste_map", "The Orderly at -1686, -696 needs a Ranger. You can also start at the west relay at -1800, -672. Watch for wildlife beyond the gate.")
line("pall_strangers", "The magnifier is on the left. Mind the hinge.")
line("catalogue_entries", "The printer squeezed two offices into one line. Here is the uncut strip.")
line("field_awards", "Your field pay, honours and personal display pieces are on this register. I can hold your parcels here.")
line("watch_bex", "Bex Delata is on the eastern side of the compound at -1679, -686. Ask her about the photographs.")
line("transport_line","Please use the private receiver.")
addConversationTemplate("mora_ministry", t)
