local story = ConvoTemplate:new {
	initialScreen = "away", templateType = "Lua", luaClassHandler = "ChandrilaBoatHandler", screens = {}
}

local function page(id, text, options)
	story:addScreen(ConvoScreen:new {
		id = id, leftDialog = "", customDialogText = text,
		stopConversation = options and "false" or "true", options = options or {}
	})
end

page("away", "Let's talk when things are quieter.")
page("later", "I'll be here.")
page("idle_ilo", "The short walk takes an hour. Allow another if my father's leading it. He knows every tree personally.")
page("idle_visitor", "Is there a rule about how many pictures you can take of the same tree?")
page("idle_dena", "If you're here about a room for the regatta, I'm booked. Even the spare cot.")
page("idle_cala", "You can get a fine view from the Steps. On my boat you get lunch, too.")
page("idle_tem", "Hear that fellow in the back row? That's my best pupil. He used to whisper.")
page("working", "Where did we get to?", {
	{"Mark my next stop again.", "directions"}, {"I'd like to withdraw.", "confirm"}, {"I'll carry on.", "later"}
})
page("directions", "There you go. Give them my best.")
page("confirm", "I'll strike your name. If you change your mind, we'll have to start again at the model race.", {
	{"Yes, start over.", "withdraw"}, {"Keep my name on the list.", "later"}
})
page("withdraw", "Done. There's always another heat.")
page("full", "I've put your picture aside. Make a little room in your pack and come back for it.")

-- Five Boats, Four Racers
page("start", "Can you settle something? They won't let me judge the model race. I built all five boats, so apparently I have five favorites.", {
	{"[The Outside Boat] I'll judge. Where's the line?", "judge"}, {"Maybe next heat.", "later"}
})
page("judge", "Right between the saucers. Red and gold touched together. Red's bow got there first, but gold had the first whole hull across. Your call, judge.", {
	{"Red wins by a nose.", "red"}, {"A whole hull. Give it to gold.", "gold"}
})
local finish = {
	{"Three places settled. Call the finish.", "early"},
	{"Wait. How many started?", "count"}
}
page("red", "Red it is! Hear that whistle? That's my apprentice. Blue's just come in third. Shall I ring the bell?", finish)
page("gold", "Gold it is! A good day for short boats. Blue's just come in third. Shall I ring the bell?", finish)
page("early", "There's the bell. Now listen to the children. 'One, two, three... One, two, three...' They're still counting.", {
	{"Which boat are we missing?", "count"}
})
page("count", "Four started. Green's lost power under the lip of the basin. The purple one out wide is the rescue boat. Hold this end of the thread for me.", {
	{"Tie it to the little rail.", "rail"}, {"Pass it through the towing eye.", "tow"}
})
page("rail", "See the glue lifting? Give it a tug and we'll have a very small railing to rescue as well.", {
	{"Try the towing eye instead.", "tow"}
})
page("tow", "Easy... there. Four! The real crew once hauled me round that last turn. I won the long course the year after. My apprentice is entered this year.", {
	{"Who's on the outside boat this time?", "invite"}
})
page("invite", "Usually the lift crew from Nayli. Their invitation's been sitting here a week. Could you take it to Ilo Tann for me?", {
	{"I'll take it. Where do I find her?", "sent"}, {"Let me finish my tea.", "later"}
})
page("sent", "Nayli Outpost, inside the Gladean State Parks. Look for the pavilion. Tell her I've put two new pins in the badges.")

-- A Day at Nayli
page("arrive", "Sovel's invitation? Hold that a moment. Twelve walkers signed out. I've got eleven back, and a cup of tea going cold.", {
	{"[A Day at Nayli] Who's missing?", "missing"}
})
page("missing", "A Bothan with a bit of green sticking out of his pack. He asked about the growing plots. Would you check the nursery just west of this pavilion?", {
	{"I'll go and see.", "look"}
})
page("look", "Thank you. I'll keep the others here till we hear from him.")
page("walker", "Oh, the tea! I only meant to be a minute. The keeper gave me a tintolive cutting for my balcony.", {
	{"Ilo's counting heads. Is something wrong?", "cutting"}
})
page("cutting", "I asked how much room the roots would need. She showed me a picture of its grandmother. I'd have to buy the flat below mine.", {
	{"I'll tell Ilo you're safe.", "safe"}
})
page("safe", "Tell her I've given it back. I'm just putting my name down to come and visit it.")
page("report", "There you are. Have you found our twelfth?", {
	{"He's at the nursery returning a tintolive. Now, about the invitation...", "badges"}
})
page("badges", "Twelve. Good. Here, take our crew badges back. Could you ask for a spectator's ticket for my father instead? He's worked thirty starts. He'd like to see one.", {
	{"You've always covered the race. What changed?", "headcount"}
})
page("headcount", "We counted the boats. We forgot to count up here. Dena Oss runs the lift drill at the ranger post north of Nayli. Take these pins up there. She'll show you.", {
	{"I'll ask her to run the drill.", "north"}
})
page("north", "The northern post is nearly four klicks up the park. Mind the points on those pins.")

-- The View from a Harness
page("drill", "Ilo sent you? Good. Pin a crew badge to this chart. Only one crew can fly a heavy lift close enough to get a line to somebody. Where do you want them for the race?", {
	{"[The View from a Harness] Cover the outer turn.", "sea"},
	{"Keep them here at Nayli.", "park"}
})
page("sea", "Two calls together. Your crew has the drifting racer in tow. A survey lift has failed in the canopy here. The technician's hanging by a strap. Who can reach her?", {
	{"Send a harbor launch to relieve the crew.", "range"},
	{"Change the course on the chart.", "chart"}
})
page("park", "Two calls together. Your crew has the survey technician out of her harness. A racer's adrift beyond the outer turn. Who can reach him?", {
	{"Send a harbor launch out to the turn.", "range"},
	{"Change the course on the chart.", "chart"}
})
page("range", "The launch runs out of range here, at the dotted line. You've still got somebody waiting.", {
	{"Let me move the buoy.", "chart"}
})
page("chart", "Here's the outer buoy. The dotted line is as far as the harbor boats can safely tow. Same calls, same crew. Try it again.", {
	{"Buy a second winch and keep the course.", "winch"},
	{"Move the turn inside the line. Keep the lift at Nayli.", "both"},
	{"Leave the turn out and fly back after the race.", "night"}
})
page("winch", "I've got two winches in the shed. If you can train the second crew by race day, my spare room's yours for free.", {
	{"Back to the chart.", "chart"}
})
page("night", "By then it's dark. Try getting a line through those branches when you can't see the ground.", {
	{"Back to the chart.", "chart"}
})
page("both", "The launch brings in the racer. The lift gets the technician down before tea. Last year it took till morning.", {
	{"Who was in that harness?", "harness"}
})
page("harness", "Me. A ranger sat at the foot of my tree all night. By dawn I knew the names of all six of his children.", {
	{"So you'd shorten the race?", "rent"}
})
page("rent", "I'd like to. I also let my spare room to people who come for the long race. That pays for my field kit. Cala Nor says she's found another crew.", {
	{"I'll take your chart and the badges to Cala.", "city"}
})
page("city", "She's speaking at the Capitol in Hanna City. Ask her who gets to send that second crew out.")

-- In Somebody Else's Voice
page("offer", "Cala Nor. A ticket for Ilo's father? He's got my seat. That's my excursion boat on your chart. See how far we go? I paid my deckhands an advance on a week's fares. Now everyone wants a shorter race.", {
	{"[In Somebody Else's Voice] Dena says you found a second crew.", "terms"}
})
page("terms", "Imperial Flight Control will cover the turn and leave a lift at Nayli. One condition. For the day, they dispatch both crews. Even the rangers have to wait for clearance.", {
	{"What if we bring the turn inshore?", "view"}
})
page("view", "Harbor boats cover the race. Rangers launch when they like. And every seat on the Silver Steps has the same view I charge for. What would you do?", {
	{"Bring it inshore. Let the rangers launch.", "favor_short"},
	{"Take the crew. Keep the long course.", "favor_long"}
})
page("favor_short", "Then tell Tem Koda how I'm to make payroll. He's taking speakers at the Guild Theater. Give him my regards.")
page("favor_long", "Then tell Tem Koda what Ilo's to do while she waits for clearance. He's taking speakers at the Guild Theater.")
page("argue_long", "You favor the short course? Stand here. You're Cala now. Make the best case you can for taking the Imperial crew.", {
	{"I want to sell tickets at any price.", "greedy"},
	{"Two crews cover both calls and my deckhands keep their week.", "cost_long"}
})
page("greedy", "Cala paid those advances before she sold a seat. Try again. Who was she thinking of?", {
	{"Let me speak for her again.", "argue_long"}
})
page("cost_long", "That's her voice. Who pays for the extra crew?", {
	{"Nobody. The Empire's providing it.", "free"},
	{"Ilo and whoever's waiting for her to get clearance.", "heard"}
})
page("free", "You heard the price at the Capitol. Think of the first minute after a distress call.", {
	{"Let me try that again.", "cost_long"}
})
page("argue_short", "You favor the long course? Stand here. You're Ilo. Convince me to move the outer turn inshore.", {
	{"I'm afraid to fly that far.", "timid"},
	{"Harbor boats can tow the racers. I can launch the instant Dena calls.", "cost_short"}
})
page("timid", "Ilo would have flown through the dark for Dena. She spent the night at sea instead. Try again.", {
	{"Let me speak for her again.", "argue_short"}
})
page("cost_short", "I can hear Ilo saying that. Who pays for the shorter course?", {
	{"Only Cala. She owns the boat.", "owner"},
	{"Her deckhands. An advance won't replace the week's fares and tips.", "heard"}
})
page("owner", "Ask the people who coil her lines what a week on the water is worth.", {
	{"I'll try again.", "cost_short"}
})
page("heard", "Good. When the person across the aisle starts nodding along, you've earned a hearing. You can still change your mind.", {
	{"How long do I have to keep speaking for her?", "worry"}
})
page("worry", "Until she starts to worry. Now go back to Cala in the Capitol lobby. Give the residents your own recommendation.")

-- The Outside Boat
page("vote", "The residents are about to vote. I've put Dena's chart up where everyone can see it. Which course shall I put forward in your name?", {
	{"[The Outside Boat] Bring the turn inshore.", "check_short"},
	{"[The Outside Boat] Accept the Imperial crew.", "check_long"}
})
page("check_short", "A short race. Free seats on the Steps, harbor boats on watch, rangers free to launch. I'll have to cut some shifts. Shall I read that into the record?", {
	{"Yes. Recommend the short course.", "file_short"}, {"Let me reconsider.", "vote"}
})
page("check_long", "The full course. Two crews, a week's work for my hands, and Flight Control deciding when either crew can leave. Shall I read that into the record?", {
	{"Yes. Recommend the long course.", "file_long"}, {"Let me reconsider.", "vote"}
})
page("file_short", "They've carried it. I'll moor the boats as grandstands. Take the chart to Sovel at the tea counter. His apprentice will need the new turn.")
page("file_long", "They've carried it. I'll put my hands on the full week's roster. Take the badges back to Sovel at the tea counter. Tell him we're going all the way out.")
local name = {{"What did the children name the purple boat?", "named"}}
page("result_short", "They brought the buoy in. My apprentice's whole family saw her round it from the Steps. Ilo launched on a call halfway through and still got back for the finish.", name)
page("result_long", "My apprentice made the outer turn! Cala's decks were packed. We had two crews on watch. Ilo says she spent six minutes in a running lift waiting for clearance.", name)
page("named", "Sovel. They named her after the first person that crew ever brought in. Here, we took a picture for you. You can just make out the towline.", {
	{"I'll take it. Who gets to steer her next?", "souvenir"}
})
page("souvenir", "Want to know which child picked the outside boat? All of them. We have a waiting list.")

page("after_sovel", "I had to build another purple one. Now they take turns towing each other.")
page("after_cala_short", "I sold seats on the moored boats. Still lost a week's work for two hands. The view was wonderful. My sister watched the whole thing from a bench.")
page("after_cala_long", "Every hand got a full week. The youngest sent his first day's tips home, then had to borrow his fare back from me.")
local nextYear = {{"What would it take to get you the day off next year?", "next_year"}}
page("after_ilo_short", "A fieldworker called on the third lap. We were in the air before he finished giving his position. Father saved me a seat for the finish.", nextYear)
page("after_ilo_long", "Six minutes waiting for clearance. I could hear him on the other channel. I told him every tree I could see until they let us go. We got him down.", nextYear)
page("next_year", "Somebody has to learn to fly the second lift.", {
	{"[The Second Lift] Let's see that duty sheet.", "lift_sheet"}, {"Another time.", "later"}
})

-- The Second Lift. These residents also appear in the model race story.
page("lift_sheet", "First pilot, Ilo Tann. Instructor, Ilo Tann. Emergency contact... Give it back. I thought I'd finally found enough people.", {
	{"Cross yourself off relief. I'll help you train a crew.", "lift_enlist"}, {"Keep the sheet for now.", "later"}
})
page("lift_enlist", "Try Neri at the nursery and Len and Miri in the walking club house east of here. Any order. Dena's apprentice is listening in from the northern post.")
page("lift_idle_keeper", "See that tintolive? We brought it here in a lift. I had to fly the last mile backwards.")
page("lift_idle_len", "If you're sitting on that end, bear a little to the left. I'm waiting for a spring.")
page("lift_idle_miri", "Tea? Bring a cup. We're one short.")
page("lift_idle_apprentice", "Listen for the little falling note. That's how you know it's the same bird.")
page("lift_crew", "I'm on your sheet already. Who else do you need?")
page("lift_keeper", "A relief pilot? I can put a full-grown tintolive down without breaking a shoot. Mind you, I've never had a load ask me to stop.", {
	{"Can the nursery spare its lift on watch days?", "lift_sign_keeper"}
})
page("lift_sign_keeper", "On the days we agree in advance. The Authority has a rescue cradle that fits, and Dena has the winch. Put down Neri Venn.")
page("lift_len", "Hand me that spring. Left hand's busy. What's this about a relief watch?", {
	{"You can fix a couch. Can you run a winch?", "lift_sign_len"}
})
page("lift_sign_len", "Len Arvo. I run the winch on Cala Nor's excursion boat. Put me down, provided we can settle the hours with Ilo.")
page("lift_miri", "You caught us just in time. The walking club's coming and this end of the couch keeps falling off.", {
	{"You've got the clamps. Are you our mechanic?", "lift_clamps"},
	{"What do you do when the club isn't here?", "lift_sign_miri"}
})
page("lift_clamps", "I was holding the cushions. Then Len asked me to hold the clamps. Dangerous way to pick a crew.", {
	{"What do you actually do?", "lift_sign_miri"}
})
page("lift_sign_miri", "Miri Renn, clinic medic. I'll ride in the cabin. Send me a pilot who can listen.")
page("lift_pay", "Len was one of the two hands Cala had to send home when we brought the turn inshore. He can't give us another week for free.", {
	{"Do the practice hours count as paid work?", "lift_roster"}
})
page("lift_log", "Here's the six minutes we spent waiting for clearance. That's Kes Daro on the north circuit asking who can send us out today.", {
	{"Play the recording.", "lift_six"}, {"Skip to the last transmission. Who can launch?", "lift_roster"}
})
page("lift_six", "[00:00] Lift ready. [02:10] I can hear you. That tall one's a tintolive. [05:58] Still here. [06:00] Cleared to launch.", {
	{"Flight Control had us for one day. Ask the duty ranger.", "lift_roster"}
})
page("lift_roster", "The ranger confirms it. The parks dispatch us and pay for the whole shift, practice included. Three aboard and Kes on the ground. I'll teach. Leave the last box blank.", {
	{"What's our first exercise?", "lift_to_house"}
})
page("lift_to_house", "Ask Miri at the walking club house for something we can afford to spill.")
page("lift_vase", "Twelve walkers. Eleven cups and a very nice vase. If you break a cup, two of us will have to drink out of the vase.", {
	{"Then we'll borrow the vase.", "lift_borrow"}
})
page("lift_borrow", "Take it to the practice rig beside the nursery. Fill to the line. I'll talk to you through the cabin circuit.")
page("lift_call", "I promised the keeper I'd come and visit my cutting. Now I've been given a practice call to read.", {
	{"Go ahead. Where are you?", "lift_lamps"}
})
page("lift_lamps", "'I'm by the pavilion. I can see two green lamps.' That's all it says. Check the receiver beside Ilo. I'll bet you can see two from here too.")
page("lift_ask", "Kes Daro. You saw both shelters. Our caller can see two lamps from either one. What should I put on the call sheet?", {
	{"How many can you see?", "lift_count"}, {"Side by side or spread around you?", "lift_fixed"},
	{"Can you send a position fix?", "lift_fix"}
})
page("lift_count", "Two. Same perfectly honest answer. What did you notice about the spacing?", {
	{"Ask whether the lamps are close together.", "lift_fixed"}
})
page("lift_fix", "Good if the caller has a receiver. Dena wants a question a walker can answer with a borrowed comlink too.", {
	{"Ask whether the lamps are close together.", "lift_fixed"}
})
page("lift_fixed", "A pair here. A wide ring down at Nayli. I'll put both on the sheet. Dena's got one more question.")
page("lift_lesson", "You've found the person with the transmitter. Did you ask who needed the lift? We've time for one more full run. Try either exercise or both, then tell Kes which to lead.", {
	{"Show me the exercises.", "lift_try"}
})
page("lift_try", "Pass the guide's words through the northern receiver, or check both survey cases against the ledger. Kes will take your choice after a successful trial.")
page("lift_pending", "Try the witness exercise on the northern receiver or inspect the two survey cases beside it. Come back after one complete trial.")
page("lift_words", "We can rehearse with the witness. Or try both survey cases before we commit.", {
	{"Lead Pass the Word.", "lift_pick_word"}, {"I'll come back.", "later"}
})
page("lift_tags", "We can rehearse with the work tags. Or try the witness exercise before we commit.", {
	{"Lead Follow the Work Tag.", "lift_pick_tag"}, {"I'll come back.", "later"}
})
page("lift_either", "Both trials passed. Which one shall we repeat on our own before the exam?", {
	{"Lead Pass the Word.", "lift_pick_word"}, {"Lead Follow the Work Tag.", "lift_pick_tag"}
})
page("lift_pick_word", "I'll keep the witness on the line. Next weekend, take the northern receiver for Dena's exam.")
page("lift_pick_tag", "I'll check who signed each tag out. Next weekend, take the northern receiver for Dena's exam.")
page("lift_sign", "I spent a night looking at the same branch. Nobody thought to ask whether I wanted to see anything else. Your pilot did. I'll sign. Who goes in the last box?", {
	{"Ilo or me. Whoever is awake.", "lift_personal"}, {"The duty ranger's call sign.", "lift_certify"}
})
page("lift_personal", "Turn the sheet over. Neither of you is on next week's roster. Who picks up when the shift changes?", {
	{"The duty ranger's call sign.", "lift_certify"}
})
page("lift_certify", "That's a qualified watch. Take this sheet down to Ilo at Nayli. Tell her to buy those tickets.")
page("lift_leave", "Two seats together on the Steps. I haven't told Father yet. Are you ready to take the ground radio for the first watch?", {
	{"Go. I'll take the duty circuit.", "lift_depart"}, {"Give me a minute.", "later"}
})
page("lift_depart", "The receiver's beside the pavilion. The ranger has the duty sheet. For once, you haven't got my number.")
page("lift_radio", "The relief watch is on duty. Use the pavilion receiver to follow the call.")
page("lift_home", "Two used tickets. Father wrote the winning time on his. Mine has a ring from a cup of tea.", {
	{"Who won?", "lift_missed"}
})
page("lift_missed", "I missed it.", {{"They called you?", "lift_finish"}})
page("lift_finish", "No. Father was telling me something.")
page("lift_full", "Miri's keeping your cup safe. Make a little room in your pack and come back.")
page("lift_after", "Next year? We've put in for two seats together.", {
	{"[Leave the Kettle On] Do you still need me?", "rescue_guide"},
	{"I'll see you later.", "later"}
})
page("lift_after_len", "There's my first watch slip. Look, they even paid for the trip back to put the gear away.")

page("rescue_guide", "On the lift? No. Can you be two hundred meters west of it with a good pair of eyes? Try the receiver here or at the northern post. Pick a briefing, then open the receiver again to take the call. File your report out there. We'll get them home.")
page("rescue_round", "Six lines in the duty log. Bring someone home on each one and come see me. The walking club's putting something together.")
page("rescue_full", "The club saved a field stove for you. Make a little room in your pack and come back. I'll keep it here.")
page("rescue_stove", "We put the kettle on when the first crew went out. By the time they got back, somebody else was out. Here, take this field stove. The walking club thinks you've earned a hot cup wherever you stop.")
page("rescue_thanks", "How's the stove? The club's still arguing about whose turn it is to bring the tea.")
page("lift_after_kes", "The ranger ordered the launch on the first exchange. I wrote down the time anyway.")
page("lift_after_visitor", "Would you like to hear my first useful message? 'The lamps are side by side. The guide will stay on the line until she sees the lift.'")
page("lift_after_dena", "Two columns in the ledger now. People here, freight there. The case got back half an hour before its owner.")
page("lift_after_miri", "I bought two cups. One for the set and one for you. The vase is back in the window.", {
	{"[Leave the Kettle On] How's the watch doing?", "rescue_stove"},
	{"I'll see you later.", "later"}
})
page("lift_help", "How is the watch getting on?", {
	{"Mark my next stop.", "lift_mark"}, {"I'd like to leave the course.", "lift_confirm"}, {"I'll carry on.", "later"}
})
page("lift_mark", "I've marked your next stop.")
page("lift_confirm", "That clears your training sheet. You'll need to recruit the crew again. Your race decision stands.", {
	{"Withdraw from training.", "lift_withdraw"}, {"Keep my place.", "later"}
})
page("lift_withdraw", "Come by if you want another go.")

-- Cala can be handling a race motion and an advance at the same time.
page("claims_business", "The boat on my account slip or the boat on your race chart?", {
	{"[With the City's Compliments] The three advances.", "claims_advance"},
	{"Talk about the Silver Sea race.", "claims_race"}
})
page("claims_race", "Where were we?")
page("claims_advance", "Half in advance.", {
	{"Pay the three losses in full again.", "claims_again"},
	{"Repay you and settle each outstanding half.", "claims_restore"},
	{"Pay the balances and close your file.", "claims_gift"}
})
page("claims_again", "They'd have half too much and I'd still be out of pocket.")
page("claims_gift", "Do I get a vote on my donation?")
page("claims_restore", "Exactly. My own hands have their wages. Until the reserve's restored I can't book the next excursion. Take my packet to Della in the ticket room at the spaceport.")

addConversationTemplate("chandrila_outside_boat", story)
