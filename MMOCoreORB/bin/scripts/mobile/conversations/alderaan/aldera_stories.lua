local story = ConvoTemplate:new {
	initialScreen = "away", templateType = "Lua", luaClassHandler = "AlderaStoryHandler", screens = {}
}

local function page(id, text, options)
	story:addScreen(ConvoScreen:new {
		id = id, leftDialog = "", customDialogText = text,
		stopConversation = options and "false" or "true", options = options or {}
	})
end

page("away", "We'll talk another time.")
page("later", "I'll be here.")
page("working", "How are you getting on?", {
	{"Mark the next stop again.", "directions"},
	{"I have to withdraw.", "confirm"},
	{"I'll get back to it.", "later"}
})
page("directions", "I've marked your next stop on the map.")
page("confirm", "You'll have to start from the beginning if you change your mind.", {
	{"Yes, withdraw me.", "withdraw"}, {"I'll keep going.", "later"}
})
page("withdraw", "Understood. You can always come back.")
page("full", "I'm holding something for you. Make a little room in your inventory and come back.")

-- The Old Ways
page("old", "The university wants to buy our maps. Funny thing is, the only one who knows the whole trail is standing in a pasture.", {
	{"[The Old Ways] Is this about the orchard gate?", "gate"}, {"Another time.", "later"}
})
page("gate", "I opened it. The river rose and Mallow led the calves straight through those trees. I owe the grower for six saplings. But if we close that gate for good, what happens next spring?", {
	{"How do we prove the herd has a right of way?", "bells"}, {"You'll have to settle this yourselves.", "later"}
})
page("bells", "Find the old waystations. The last one has a charter nailed under the cap. Take Mallow along on foot. Mind the vorn tigers up there. Bring a friend if you need one.", {
	{"I'll walk the trail with her.", "take_old"}, {"Let me get ready first.", "later"}
})
page("take_old", "Look for a fruit cart across the stream. Check the tracks under it and whistle. She'll come if she thinks you've got fruit.")
page("hearing", "Let me read that rubbing. 'Free passage in flood. Broken wood made good by the herd.' Both signatures are here. Neither family remembered the second sentence. What would you put before them?", {
	{"Pay for the trees and lease a seasonal lane.", "lease"},
	{"Fund a bypass along the old stations.", "bypass"},
	{"Restore the flood gate and make the herders repair it.", "gate_right"}
})
page("lease", "A lane after harvest, with the flood clause intact. The grower has already offered to take payment in wool. Tell Berren to find his shears.")
page("bypass", "I'll ask the survey office to put its map money toward a high path. Berren can work off the damage by planting the new trees.")
page("gate_right", "Two keys, one for each family. And a bill for six saplings. I'll witness the signatures. You can tell Berren.")
page("lease_report", "Six saplings and a lane for the price of a winter's shearing. Mallow's going to look awfully thin in spring.", {{"I'll pass the terms to the cooperative.", "old_reward"}})
page("bypass_report", "The grower handed me a spade. We planted the first two together. Once the high path's open, I'll show the university round myself.", {{"I'll mark the bypass on your map.", "old_reward"}})
page("gate_report", "The new gate opens both ways. Mallow's worked out one of the latches already.", {{"Better put the second one higher.", "old_reward"}})
page("old_reward", "Here. My mother's trail map. See that little curl by the river? That's where she stopped to draw her first calf.")
page("done_lease", "The grower knitted me a scarf. I suspect I'm wearing Mallow.")
page("done_bypass", "The students have named the high path after Mallow. She's eaten the dedication flowers.")
page("done_gate", "Two families turned up to mend the gate this week. Brought enough lunch for the entire valley.")

-- A Star Out of Place
page("star", "A first-year has found a star that slips behind the ridge. I told her it was impossible. Then she handed me the eyepiece.", {
	{"[A Star Out of Place] Can I take a look?", "take_star"}, {"Let the class have a turn.", "later"}
})
page("take_star", "Start at the sighting stand beside the orrery. Then take the Grand Tower lift and use the east window receiver. Compare the flashes with our night survey at Whisper Grove.")
page("recorder", "Where did you get this? That's a weather platform's flight recorder. Thirty-seven years on emergency power. One charge left. Which circuit do we wake?", {
	{"Fire up the beacon again.", "power"},
	{"Read the flight log with the transmitter disconnected.", "recover"}
})
page("power", "And light up the whole nesting ground? Let's leave that lead off. There's just enough power for the memory.", {
	{"Take a copy of the log.", "recover"}
})
page("recover", "Listen to the sound under the wind. Those are thranta calls. Thirty-seven springs, right down to the first hatchling. Take this copy to Vey.")
page("findings", "The calls fall silent every winter and return on the same date. My student found a migration record longer than my career. What shall we put in the public catalogue?", {
	{"Publish the calls. Keep the nest coordinates in the field archive.", "star_reward"}
})
page("star_reward", "I'll put both your names on the chart. Hers first, if you don't mind. I still owe her an apology.")
page("done_star", "Welcome back, Stargazer of Alderaan. Our first-year has just corrected my lecture notes. This time I checked before arguing.")

-- The Empty Encore
page("encore", "In thirty-two years of reviewing the arts, I've never seen an entire audience leave before the final bow. Twice. The understudy here blames the last shuttle west.", {
	{"[The Empty Encore] I'll find out when they leave and why.", "take_encore"}, {"I've got tickets for tomorrow.", "later"}
})
page("take_encore", "Start with the understudy. Find out what the audience actually sees. I always stay to the bitter end. It's a professional liability.")
page("idle_understudy", "Nilo liked the pause before my last line. I wonder if I can forget it twice.")
page("interview", "They all check their wrists when the captain starts naming the ports. The woman in the front row actually brought a chronometer. She's at the salon. My silver cloak's there too.", {
	{"I'll ask her how much time we need.", "ask_patron"}
})
page("ask_patron", "Ask the stylist for the cloak while you're there. It's the one with a little silver boat stitched inside.")
page("idle_subscriber", "Yes, these are my theater glasses. No, the front row is quite close enough.")
page("patron", "I run the bakery out west. Six minutes from the curtain to the shuttle, and nearly ten minutes to walk there. My whole row leaves early. We adore the play. We also open at dawn.", {
	{"We need to save four minutes. I'll get the cloak from your stylist.", "get_cloak"}
})
page("get_cloak", "And please keep the little boat. It's the only way my daughter knows the captain's come home.")
page("idle_stylist", "Mind the pins. Half the theater's wardrobe is in here.")
page("cloak", "Three silver cloaks. I've been told to release one of them. Which one?", {
	{"The one with a crown on the shoulder.", "wrong_cloak"}, {"The one with a boat inside the lining.", "collect"}
})
page("wrong_cloak", "That's the mayor's. The understudy wanted something with a boat in it.", {{"The one with the boat, then.", "collect"}})
page("collect", "Here you go. The pit musician keeps a time sheet for every scene. Try the left side of the stage.")
page("idle_musician", "If you need a seat, there's always room in the pit. Mind the foot pedals.")
page("timing", "The storm takes two minutes. The harbor bells take one. And the captain names every port from here to the Rim. Four minutes, exactly. I time it by how long my tea takes to steep.", {
	{"I'll take those timings to the director.", "consult"}
})
page("consult", "The director's across the aisle. Do say it was your idea.")
page("idle_director", "Cast and crew only, please. Unless you've come to return a silver cloak.")
page("cut", "Four minutes to save and the leading actor won't let me touch the script. What do we lose?", {
	{"Cut the storm and the bells.", "short"}, {"Replace the list of ports with a single gesture.", "persuade"}
})
page("short", "Three minutes. The bakers still miss the shuttle and now the ship sails in perfect weather.", {{"Cut the list of ports instead.", "persuade"}})
page("persuade", "Good. Now convince the leading actor. He's the one standing beside me pretending he can't hear us.")
page("idle_lead", "I've performed this role in every port I name. Would you like the list?")
page("speech", "Four minutes of my finest work. How will anyone know how far I've sailed?", {
	{"Turn the cloak inside out. Let them see what you carried home.", "return_cloak"}, {"Just talk faster.", "faster"}
})
page("faster", "Last night I swallowed two moons and half of Corellia. Try again.", {{"Show them the little boat in the cloak.", "return_cloak"}})
page("return_cloak", "The boat my daughter sewed in the lining. Yes. I can give them that. Take the cloak to the understudy in the foyer.")
page("rehearse", "You found it! The captain turns the cloak. I say 'You kept it.' Then there's that awful pause. What happens next?", {
	{"Hold the silence for one breath. I'll cue the harbor lights.", "backstage"}
})
page("rehearse_artist", "You found my cloak! Wait, you're a performer. Can you cover the pause? When I say 'You kept it,' give me a beat to turn the lining to the house.", {
	{"[Entertainer] I'll join you on stage.", "guest"}, {"I'll cue the harbor lights instead.", "backstage"}
})
page("guest", "Start your dance or music beside the microphone at the left edge of the stage. Use the microphone while you're performing. I'll take my cue from you.")
page("artist_review", "I watched you catch the understudy's eye. For one breath, the whole room was in on it. Even the bakers stayed. Guess how many people slipped out before the bow.", {
	{"Did anyone leave early?", "encore_reward"}
})
page("done_artist", "They've added your name to the program. Small print, I'm afraid. The leading actor insisted on keeping all six of his middle names.")
page("backstage", "One breath. I can do that. The lighting desk is on the left by the stage. Wait for the pause.")
page("review", "The captain showed the little boat. A child in the front row whispered the last line with the understudy. Do you know how many people left before the bow?", {
	{"How many?", "encore_reward"}
})
page("encore_reward", "One. Me. I went to time the walk to the shuttle. They made it with twelve seconds to spare. Here's your poster. Everyone signed it.")
page("done_encore", "Our Patron of the Arts returns! The bakers have reserved the entire front row. The cast gets breakfast now.")

-- The two returning contacts also take assignments of their own.
page("envoy_topics", "The trouble with retiring in Aldera is that everyone knows which bench is yours. What brings you here?", {
	{"[The Old Ways] I brought the flood charter.", "hearing"},
	{"[A Matter of Seating] About the palace reception...", "own_topic"}
})
page("mechanic_topics", "Put it on the bench. Unless it's another droid. I've got my hands full with this one.", {
	{"[A Star Out of Place] Can you read this flight recorder?", "recorder"},
	{"[The Machine That Said No] About the lab droid...", "own_topic"}
})
page("own_topic", "Go on.")

-- Still Waters
page("waters", "Hear that whistle? Every evening it comes back. Yesterday I found a blue tile under the filter, with half a fingerprint pressed into the glaze. The basin was poured in one piece. Where did it come from?", {
	{"[Still Waters] I'll look under the spillway.", "take_waters"}, {"Another time.", "later"}
})
page("take_waters", "My apprentice traced the whistle to the left channel. Open the service box on this side of the fountain. Mind the paintbrushes.")
page("idle_painter", "Tessa keeps fishing my brushes out of the filter. I keep telling her those are the ones I finished with.")
page("sketch", "I know that blue. Look at my sketch. Once, just as the pumps stopped, I saw an older garden reflected in the pool. A bell, a reed and a cup, from left to right.", {
	{"May I show your sketch to a historian?", "borrow_sketch"}
})
page("borrow_sketch", "Here. Remember, I painted the reflection. The lecturer at North University can tell you what those marks mean.")
page("idle_historian", "You can date a garden by its pipes. People replace the statues every generation.")
page("ledger", "You've found the first public cistern. Each trade laid a band of tiles around it. The reed was for the pipe fitters. I have the dedication here. 'For the hands that brought us water.' The rest is gone.", {
	{"Who made the cup and the bell?", "ask_archive"}
})
page("ask_archive", "Try my student archivist. Everyone else wanted the guest list from opening day. She asked for the payroll.")
page("idle_archivist", "Spilled tea on a register tells you exactly which page the last reader needed.")
page("names", "Iri Daal, potter. Paid for six hundred cups and one extra, for the foreman. Sol Arren, bellfounder. Paid for the flood bell. Both made tiles in lieu of signing their work.", {
	{"I'll put their names back on the dedication.", "take_names"}
})
page("take_names", "Put the reed between them. The painter drew the reflection as bell, reed, cup. Lay the tiles as you'd see them on the wall.")
page("dedication", "The whistle stopped when you fitted the last piece. One thing left. Who made the first cup and who cast the bell?", {
	{"Iri Daal made the cup. Sol Arren cast the bell.", "waters_reward"},
	{"Sol Daal and Iri Arren?", "check_names"}
})
page("check_names", "The payroll says Iri Daal was paid for six hundred and one cups. Someone must have been very thirsty.", {
	{"Iri Daal, potter. Sol Arren, bellfounder.", "waters_reward"}
})
page("waters_reward", "My grandfather used to lift me up to drink here. He'd tap that little cup first, as if he were knocking. Now I know whose door it was. The painter made you a copy.")
page("done_waters", "A girl came by this morning and read both names out loud. I let the filters wait.")

-- Off the Record
page("record", "The upper valley lost another shipment. Everyone blames the wait at inspection. The supplier says every cold unit passed a bench test that morning. I'd like to put those two stories on the same clock.", {
	{"[Off the Record] I'll check the times.", "take_record"}, {"I have to go.", "later"}
})
page("take_record", "Start with the driver beside me. He'll show you his dispatch slip. Be careful with the number in the corner.")
page("idle_driver", "If the packs ever arrive cold, I'm buying everyone here breakfast.")
page("witness", "We left at six. Forty minutes on the pad. The packs were warm by the time we reached the hospital. Here, take the slip. Only one driver has that route number. Please keep it out of the paper.", {
	{"I'll check the receiving ledger first.", "get_times"}
})
page("get_times", "Try the clinic registrar at the main hospital. Ask about unit C-17. They set it aside for scrap.")
page("idle_registrar", "We record the arrival time before we break the seal. Even on the morning dairy run.")
page("intake", "C-17 arrived here at seven sharp. We sealed it in the reject bay at seven oh five. Still there, by the desk. Northbank Cooling filed a certificate for a test at their workshop at eight.", {
	{"May I inspect the discarded cooler?", "inspect_case"}
})
page("inspect_case", "Go ahead. Check the unit number under the lid and when the temperature strip went gray. The clock runs on its own cell.")
page("idle_coldstore", "A new seal will tell you who closed a box. It won't tell you how warm it got.")
page("audit", "C-17 tripped at five forty. The truck left at six, and the hospital kept the unit from seven onward. Northbank signed off a workshop test at eight. What can you prove?", {
	{"The driver damaged it in transit.", "blame_driver"},
	{"The unit failed before departure. The workshop test couldn't have happened.", "proof"}
})
page("blame_driver", "The strip was gray twenty minutes before the driver took possession. And where was C-17 at eight?", {
	{"Under seal at the hospital. Northbank certified a test it never ran.", "proof"}
})
page("proof", "That's two records against one signature. Lena will want the original. The council also keeps a public copy of every service claim.")
page("edition", "The dispatch slip ties C-17 to the spoiled medicine. Print the whole slip and every reader can check it, including the supervisor who assigns that route. We could also prove the link through the council.", {
	{"Get the public records. Leave the driver out.", "verify"},
	{"Run the original slip with the route number visible.", "unredacted"}
})
page("unredacted", "He asked us to keep that number out. If we run it, he'll almost certainly lose the route. Are you sure?", {
	{"Print the complete record today.", "exposed_reward"},
	{"Wait. I'll get the council's copy.", "verify"}
})
page("verify", "Find the Council Recorder in the South Association Hall. Ask for the public invoice. Match the serial and the impossible test time.")
page("idle_recorder", "If it's in the minutes, it's public. If it isn't, someone spoke too quickly.")
page("invoice", "Northbank submitted three claims for the morning run. Which line do you need certified?", {
	{"C-71, tested at eight.", "wrong_invoice"},
	{"C-17, tested at eight.", "certify"},
	{"C-17, collected at six.", "wrong_invoice"}
})
page("wrong_invoice", "The unit under seal was C-17. You want the later entry for its workshop test.", {
	{"Certify C-17 at eight.", "certify"}
})
page("certify", "Here. Upper Valley medicines, C-17, workshop test at eight. It's signed by the supplier. No driver's name or route number anywhere.")
page("redacted", "I can print the invoice beside the hospital seal. Two public records, one cooler in two places at once. The dispatch slip can go back to its owner.", {
	{"Run the story.", "protected_reward"}
})
page("protected_reward", "The council froze Northbank's contract. Our driver just left on the morning run. First copy off the press, with your byline as Special Correspondent.")
page("exposed_reward", "Northbank's director resigned before lunch. The driver's route went to someone else this morning. Your byline says Special Correspondent. His number's right there on the fold.")
page("done_protected", "A parcel arrived from the valley. Butter, still cold. No return address.")
page("done_exposed", "The former driver reads every edition now. He circles every name we print.")

-- The Machine That Said No
page("machine", "The university sent me a lab droid that refuses every order. I told it to run a self-test. It asked when I'd last had one.", {
	{"[The Machine That Said No] Let me talk to it.", "take_machine"}, {"Good luck with that.", "later"}
})
page("take_machine", "B4-N is beside me. The lab wants a memory wipe. I'd like to hear the objection first.")
page("idle_labdroid", "I have counted the rivets in this garage twice. Neither count was performed on request.")
page("wake", "Request denied. If you haven't made one yet, consider this a convenience. I issued three warnings at South University. The first two were ignored. The third is missing.", {
	{"May I recover the missing warning without erasing anything?", "permission"},
	{"Run a diagnostic. That's an order.", "refuse"}
})
page("refuse", "Thank you for providing another sample for my study of organic management.", {
	{"Would you like me to recover the lab recording?", "permission"}
})
page("permission", "Yes. My backup is in the test bench in the South University droid lab. Read it with the power relay open. The bench technician can help.")
page("idle_labtech", "One good thing about a scorched relay. You can always tell which way round it went.")
page("repair", "I can bridge the broken recording lead. First tell me which connection stays open while we read the memory.", {
	{"The power relay. The recorder has its own cell.", "isolate"},
	{"Close everything and run the test again.", "sparks"}
})
page("sparks", "See that black patch where the ceiling used to be white? Let's just read the memory.", {
	{"Leave the power relay open.", "isolate"}
})
page("isolate", "There. Try the bench again. The first two warnings survived in the event log. Play the fragment just before the current spike.")
page("idle_injured", "My instructor says I can finish my practical next week. I've asked for a different bench.")
page("patient", "That was my voice on the log. I heard B4-N say stop. The instructor thought the warning was a stuck speech loop and told me to close the relay anyway.", {
	{"What did the droid do when the relay closed?", "testimony"}
})
page("testimony", "Pulled my hand clear. Lost its own grip in the arc. Please tell it I heard all three warnings. I should've listened to the first one.")
page("consent", "The apprentice kept the hand? Good. I have revised my estimate of the odds of a satisfactory outcome. I will still decline unsafe orders. Is there a position here that permits that?", {
	{"Go back as the lab's safety monitor, with authority to stop a test.", "monitor"},
	{"Stay with Pell and teach mechanics to spot faults.", "apprentice"}
})
page("monitor", "I accept, provided the instructor takes the first practical. Tell Pell I will be requiring a rather large stop switch.")
page("apprentice", "I accept. Pell has already asked whether I can repair a kettle. I shall begin by asking why it has a hyperdrive fuse.")
page("lab_report", "The lab agreed. B4-N gets the cutoff switch and the instructor has to pass its test before anyone touches the bench.", {
	{"I'll leave the wiring diagram with you.", "lab_reward"}
})
page("shop_report", "We've agreed on terms. I get a second pair of hands. B4-N gets the last word on every repair, including my kettle.", {
	{"How's the kettle?", "shop_reward"}
})
page("lab_reward", "It sent back my tools in perfect order. There's a spare chest for you, with a whole drawer just for safety catches.")
page("shop_reward", "Confiscated pending review. Take this tool chest before it finds out what I've done with the caf maker.")
page("done_lab", "The instructor finally passed. B4-N gave him a little paper certificate.")
page("done_shop", "B4-N has introduced a second opinion on every job. Both opinions are usually its own.")

-- A Matter of Seating
page("seating", "I spent forty years preventing wars. You'd be astonished how many began with a seating arrangement. The palace has asked me for one last favor.", {
	{"[A Matter of Seating] How many guests?", "take_seating"}, {"I'd better stay out of it.", "later"}
})
page("take_seating", "Four, along one side of the banquet table. Start with the visiting delegate beside me. Jori speaks for the dairy cooperative. Ask what he wants before anyone hands him a menu.")
page("idle_delegate", "I brought six cheeses to the reception. The palace calls it a delegation of seven.")
page("dairy", "Mara's orchard carts run half empty after harvest. Put me beside her and we could share the freight. Just don't put me next to Tal. He still wants to tax every wheel on my carts.", {
	{"Where can I find Mara?", "meet_mara"}
})
page("meet_mara", "The Valley Grower in the West Association Hall. Ask her about the first chair.")
page("idle_orchardist", "I can tell which tree a piece of fruit came from. Berren can tell which nerf ate it.")
page("sister", "My name's Mara. I'll need the first chair by the door. I have to leave early to open the orchard gates. Jori's freight offer is good, but I heard my brother is coming.", {
	{"Your brother is Tal?", "meet_tal"}
})
page("meet_tal", "Our two households haven't shared a meal in nine years. Ask the Hill District Delegate at the South Association Hall whether he still takes honey in his tea.")
page("idle_hill", "The hill road is open again. I've had three petitions asking me to close it.")
page("brother", "Mara remembered the honey? I'd like to sit beside her. There's a great deal I could say while passing a pot of tea. Just keep Jori out of the next chair.", {
	{"Who is the fourth guest?", "palace"}
})
page("palace", "Vela, the cultural attache. She can sit anywhere. Find her in the Royal Palace reception room. She'll know how to keep the peace.")
page("idle_attache", "I collect old place cards. You can trace the whole history of a treaty by who had to sit between whom.")
page("mediator", "I sat between Jori and Tal at the last reception. By dessert, each had offered to pay for a separate road. Put me between them again, please.", {
	{"I'll get the place cards.", "get_cards"}
})
page("get_cards", "The secretary across from me has them. Whoever sits beside Mara will have her undivided attention until she leaves.")
page("idle_secretary", "The guest list is complete. We're still waiting for two of the apologies.")
page("briefing", "Four chairs in a row. Mara needs the first, nearest the door. Tal and Jori must never be neighbors. Vela can sit anywhere. Who gets the one seat beside Mara is up to you.", {
	{"I'll lay out the cards in the banquet hall.", "take_cards"}
})
page("take_cards", "Use the place card stand in the state banquet hall. Choose one guest at a time, starting by the door. Review your arrangement before you send it to the steward.")
page("family_report", "Mara passed Tal the honey. He slid a little orchard key back across the cloth. Their children are picking fruit together tomorrow. Jori says the freight talks can wait.", {
	{"I think we can call that a success.", "family_reward"}
})
page("trade_report", "Jori drew up a freight agreement on a napkin. Both cooperatives signed before dessert. Tal sent Mara a jar of honey, though he couldn't quite bring himself to cross the table.", {
	{"Keep the napkin for the archives.", "trade_reward"}
})
page("family_reward", "Take a table from the palace workshop, Honorary Diplomat. I hope the people you seat at it never wait nine years to speak.")
page("trade_reward", "You have a gift for diplomacy. Take one of the palace tables. If you negotiate anything over supper, keep the napkins.")
page("done_family", "Two households have sent me one invitation. I think I'll go.")
page("done_trade", "First load arrived yesterday. Fruit and cheese in the same cart, with room left over for the driver.")

-- Conversations after the story, specific to the player's outcome.
page("painted", "I painted the reflection again. Now you can tell which side is up by the names.")
page("grounded", "They took me off the valley run. I've got time to read the paper now. Funny how small that number looks in print.")
page("breakfast", "The clinic got a whole shipment through cold. I owe you breakfast. You like your eggs turned?")
page("examiner", "I'm here to collect my new switch. The instructor has requested a smaller one. Request denied.")
page("inspector", "Pell has placed a sign over the door. 'Second opinions free.' I have issued seventeen today.")
page("reunion", "My brother brought the children over. The smallest one called me Aunt Mara. I had to go out among the trees for a minute.")
page("honey", "Mara kept the pot. I'll have to take her another next week.")
page("freight", "The first cart arrived with a wheel of cheese for the palace. Tal asked whether it counted as a fifth wheel.")
page("shared_cart", "We used to send the carts back empty. Now my drivers come home with cheese and half the gossip in the valley.")

-- The Spirit of Appenza
page("spirit", "Have you seen a little girl with two blue ribbons? Lio heard me tell the story of the stranger who comes down Appenza to choose a companion. This morning she left a note. 'It's a long way down. I'll meet them halfway.'", {
	{"[The Spirit of Appenza] Where did she start?", "pilgrimage"}, {"I'll keep an eye out.", "later"}
})
page("pilgrimage", "By the basket on the southern path. She knows both trail riddles. Her father is flying search patterns, but he can't see a thing through this cloud. Take my rescue beacon.", {
	{"I'll follow her trail and call him.", "take_spirit"}, {"Let me get ready first.", "later"}
})
page("take_spirit", "Look for the basket beyond the southeast edge of town. If the chimes go quiet, make for the fire ring. One bad gust can take a pilgrim right off that ridge.")
page("idle_child", "I can see the whole city from here. I wonder if anyone down there can see me.")
page("found", "Over here! The stranger told me to stay by the light. I gave them one of my ribbons so we'd know each other next time. Is that my father's beacon?", {
	{"Switch it on. What did the stranger look like?", "beacon_reply"}
})
page("beacon_reply", "Dad says he's got my signal! He'll land on the north shelf. The stranger wore a pale coat with a blue ribbon. Only... it was tied on before I gave them mine.", {
	{"I'll tell Pava exactly what you saw.", "keep_story"},
	{"Let's look at those tracks while we wait.", "compare_tracks"}
})
page("keep_story", "There's Dad! Tell Pava the stranger chose me after all. I chose them back.")
page("compare_tracks", "Those long marks could be a rescue ski. But how did it get here before Dad? There he is! I'll ask him.")
page("wonder", "Her father just brought her home. Lio says a stranger kept her safe. Did she tell you about the ribbon?", {
	{"It was already tied. She wants to hear the story again.", "wonder_reward"}
})
page("reason", "Lio's home. Her father found ski tracks near the light. The rescue team says they haven't used that shelf in years.", {
	{"The wind could have covered the rest of the trail.", "reason_reward"}
})
page("wonder_reward", "When I was her age, the stranger wore red. So did I. Here, take the crystal from my first climb.")
page("reason_reward", "Perhaps. I climbed there as a girl and once found my own footprints ahead of me. Keep my first wind crystal. See what you make of that.")
page("done_wonder", "She leaves two ribbons in the basket now. One for herself, one for whoever comes down to meet her.")
page("done_reason", "Lio has started a register of everyone who climbs Appenza. She leaves the first line blank.")

-- The Photograph That Never Was
page("photo", "My customer wants a stranger taken out of her picture of Istabith Falls. Look at this old plate from my grandfather's shop. Same woman. Same cup. Forty-three years between exposures.", {
	{"[The Photograph That Never Was] Can we recreate the shots?", "take_photo"}, {"I'll come back.", "later"}
})
page("take_photo", "I've lined up three survey cameras along the shore. Match the old plates. The whole lake first, then the waterline through the middle, then the hand holding the cup.")
page("idle_regular", "I used to make silver rings. These days I leave the fine work to my daughter.")
page("regular", "Two moons? I made that ring for Nemi. Her husband cut little silver globes. They went to the falls every year with a flask of tea. She died the winter before the first camera went up.", {
	{"Is anyone in the family still here?", "glass"}
})
page("glass", "Vina, their daughter. She visits the holographer at First Snow whenever she comes into town.")
page("idle_visitor", "I'm waiting for a portrait. Father likes to keep them in the workshop.")
page("visitor", "That's Mother. I was too little to remember her voice. Every year Father takes two cups to the lake and every year I wash them when he comes back.", {
	{"Where did they sit?", "tea"}
})
page("tea", "A fire ring west of the water. He keeps a brass tea tin there. If he's left something of hers, please be gentle with it.")
page("restore", "I tried a fresh plate. She smiled at the camera. What did you do?", {
	{"Replaced a cell. Keep that portrait in the family.", "restore_reward"}
})
page("return_plate", "Vina has been waiting here all afternoon. Is that a memory plate?", {
	{"It's her mother's voice. Let's play it for her.", "plate_reward"}
})
page("leave", "The customer wants an empty shoreline. Do I tell her what we found?", {
	{"Give her a tighter crop. Leave the family their one day.", "leave_reward"}
})
page("restore_reward", "I'll have Vina take a third cup next year. Here's a framed study for you, just the falls.")
page("plate_reward", "Vina laughed in exactly the same place as her mother. Here, I framed the picture of the falls for you.")
page("leave_reward", "I'll mark the old plate 'private sitting'. Take this view of the falls. I shot it the next morning.")
page("done_restore", "The family has booked a sitting by the water. Three people, they said.")
page("done_plate", "Vina brought her father in to have a copy made. We spent the afternoon finding a machine old enough.")
page("done_leave", "I close the shop one day a year now. No explanation on the door.")
page("still_here", "Father brought an extra cup this year. I think he's been waiting a long time to ask me along.")
page("at_home", "Mother always blew on her tea twice before she drank. I do that too.")
page("anniversary", "I washed two cups this morning. Thank you for leaving them that day.")

-- The Wind Riders
page("wind", "Hear that low call? A great thranta is circling back for one of its own. I found a strand of cutting wire in the grass. My riding days are over, but I still know a poacher's knot.", {
	{"[The Wind Riders] How do I bring it back?", "field_kit"}, {"I can't go just now.", "later"}
})
page("field_kit", "Follow the north shore west. Pick soft silverleaf for the cut and willow for a splint. Make a guiding loop from the net, unless you know how to settle a wild animal by hand. Expect company.", {
	{"I'll get it back to the herd.", "take_wind"}, {"I'll gather a party first.", "later"}
})
page("take_wind", "You'll find their snapped line above the water. Keep close to the animal once you free it. If it bolts, look for it at the cache.")
page("flight", "There! The one with the nick on its wing. See how the others slow down until it takes the lead?", {
	{"It waited for their call before it took off.", "flight_reward"}
})
page("flight_reward", "That used to be my job, calling them in. Turns out they do it better. Take my old flight pack. The shoulder loops still have the original stitching.")
page("done_flight", "They came low over the port at dawn. For the first time in years I caught myself reaching for my goggles.")

addConversationTemplate("aldera_stories", story)
