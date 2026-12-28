local function add(story, id, text, options)
	story:addScreen(ConvoScreen:new {
		id = "bs_" .. id, leftDialog = "", customDialogText = text,
		stopConversation = options and "false" or "true", options = options or {}
	})
end

local function shared(story)
	add(story, "away", "Come back when we can talk face to face.")
	add(story, "later", "Mind where you put your signature.")
end

local function services(story)
	local function page(...) add(story, ...) end
	page("working", "Here's where we left things.", {
		{"Mark my next stop again.", "bs_directions"}, {"I want out.", "bs_confirm"}, {"I'll get to it.", "bs_later"}
	})
	page("directions", "There. I've marked it on your datapad.")
	page("confirm", "If you walk away, we start this dispute over from the beginning. Still want out?", {
		{"Yes. Withdraw this dispute.", "bs_withdraw"}, {"Keep the file open.", "bs_later"}
	})
	page("withdraw", "Consider it dropped. I'll keep a blank form handy.")
	page("after", "Your copy of the settlement.")
end

-- Add an optional job to every opening used by the yard or garage owner.
-- Keep existing quests and the player's original opening screen intact.
local function job(story, openings, label)
	for _, screen in ipairs(story.screens) do
		if openings[screen.id] then
			table.insert(screen.options, {label, "bs_job"})
			if screen.stopConversation == "true" then
				screen.stopConversation = "false"
				table.insert(screen.options, {"Another time.", "bs_later"})
			end
		end
	end
	services(story)
	add(story, "job", "What did you have in mind?")
end

function addBilbousaSalvageTopics(story)
	shared(story)
	job(story, {mi_buyer=true, mi_rival=true, mi_buyer_after=true}, "Nine Crates Make Twelve. Why is Kett short three?")
	local function page(...) add(story, ...) end
	page("crates", "I paid for nine crates. Kett wants money for twelve. If my employees have learned to steal from me, I must either dismiss them or put them in charge of something larger.", {
		{"I'll find the missing freight.", "bs_recount"},
		{"Perhaps you should count your employees.", "bs_later"}
	})
	page("recount", "Start at my scale, west of here. Forty kilos a crate. My foreman Vulo Dray swears he counted nine lids. I paid him to count crates.")
	page("freight", "Three cases back, stripped down to the packing. My own men sold the contents to Bay Six. Vulo signed the shift ticket. He claims somebody borrowed his hand. What am I putting in the book?", {
		{"Twelve. Pay Kett's crew in full. (1,700 credits)", "bs_freighters"},
		{"Pay the loaders for the ticket. No names. (1,900 credits)", "bs_hands"},
		{"Write nine. We'll split the difference. (2,300 credits)", "bs_short"},
		{"Leave it open.", "bs_later"}, {"Drop the claim.", "bs_confirm"}
	})
	page("freighters", "Kett's counting it in front of me. Slowly. Tell him he gets no interest on the time it takes.")
	page("hands", "The men will keep their jobs. It will take them years to pay off the cost of replacing my trust.")
	page("short", "Nine it is. You can keep the carbon. If anyone asks, you never learned to count either.")
end

local function garage(story)
	job(story, {idle_scrapper=true, paint=true}, "Some Assembly Required. Need a hand with that X-34?")
	local function page(...) add(story, ...) end
	page("assembly", "Someone sent me a frame, a drive and a dash on three different bills. I put the dash in and the key already fit. Funny scrap. Want to help me finish it?", {
		{"Let's get it off the jacks.", "bs_rebuild"},
		{"I've got enough trouble with my own ride.", "bs_later"}
	})
	page("rebuild", "Start on the X-34 east of here. Lift that shiny new plate and look at the mounts. The buyer paid double to skip the ignition test, so that's the one test we're doing.")
	page("title", "I remember that bell. Miri's little girl used to ring it every time they passed my shop. I've rebuilt a stolen speeder for the man who stole it. Where does the key go?", {
		{"Give Miri her speeder back. (1,800 credits)", "bs_restore"},
		{"Fit a tracker and let Miri set a trap. (2,100 credits)", "bs_decoy"},
		{"Finish the sale on the false plate. (2,500 credits)", "bs_auction"},
		{"Keep it on the lift for now.", "bs_later"}, {"Drop the job.", "bs_confirm"}
	})
	page("restore", "Hear that? Two rings coming down the street. One's for you.")
	page("decoy", "Miri likes the idea. There's the signal already. Straight into the salvage foreman's office. I'll send you the track.")
	page("auction", "Buyer had a stamp instead of a thumb. Miri asked if she could at least keep the bell.")
end

-- These topics take precedence only for the one active interview. The
-- original clerk, gunner and slicer topics remain reachable in the same visit.
function addBilbousaReceiptTopics(story)
	shared(story)
	garage(story)
	add(story, "resume", "Which file did you want?")
	add(story, "clerk", "A Shadow on the Next Berth? Lovely case. I wrote the invoice myself. Would you like the copy for the captain or the copy for the shadow?", {
		{"Both. Show me the other book.", "bs_invoice"},
		{"Let's talk about the Tin Finch instead.", "bs_resume"},
		{"Give me a moment.", "bs_later"}
	})
	add(story, "invoice", "Four is the ship. Five is the shadow. Read Four first. The meters stamp the time themselves, which is a dreadful nuisance when I'm trying to make the books agree.")
	add(story, "booth", "Who's buying? You are. I wondered when you'd get here. Our friend across the table has been passing your signature around on the back of this coaster.", {
		{"Let me see the coaster.", "bs_coaster"},
		{"I came to talk about something else.", "bs_resume"},
		{"Keep it for now.", "bs_later"}
	})
	add(story, "coaster", "Look at the orders. Blue milk, blue milk, blue milk. The last carton curdled yesterday. Punch that into the till beside Talla and see who gets the refund.")
	-- The gunner can discuss her bill even during the other tab interview.
	local openings = {idle_gunner=true, trust=true, exposed=true, booth=true, bs_booth=true}
	for _, screen in ipairs(story.screens) do
		if openings[screen.id] then
			table.insert(screen.options, {"The Gunner's Tab. What's on your own bill?", "bs_job"})
			screen.stopConversation = "false"
		end
	end
	add(story, "gunners", "I had six Ruby Bliels. I signed for six. I even remember the first four. They bounced my payment, charged me for eighteen and took my blaster until I settle up.", {
		{"I'll check the numbers. Keep your hands on the table.", "bs_rounds"},
		{"I'm still paying for my last round.", "bs_later"}
	})
	add(story, "rounds", "Read my bill on the order till beside Talla at the bar. The chip was fresh out of my pay envelope. K-18. The collector sniffed it once and called it bad.")
	add(story, "barbill", "The penalty's gone, but Desk Six kept the insurance money. That leaves six drinks between me and my gun. I can cover them if I give up my share of the next run.", {
		{"Pay your six and sign the receipt. (1,800 credits)", "bs_honest"},
		{"Charge the crew account to Taro. (2,000 credits)", "bs_captain"},
		{"Take the collector's deal. Dock the tips. (2,400 credits)", "bs_dock"},
		{"Let me think.", "bs_later"}, {"Drop the case.", "bs_confirm"}
	})
	add(story, "honest", "Paid. There's my mark. If that collector comes back, put me down as a witness. He'll recognize the gun.")
	add(story, "captain", "Taro once charged me for a torpedo I fired on his orders. We're nearly even.")
	add(story, "dock", "The collector left us a cut. The waiter left me a note. I think I'll eat aboard ship for a while.")
end

function addBilbousaClaimTopics(story)
	shared(story)
	story:addScreen(ConvoScreen:new {
		id = "bl_open", leftDialog = "", customDialogText = "You want the Guild file?",
		stopConversation = "true", options = {}
	})
	add(story, "slicer", "Olo's bill? I told that hunter a death certificate was extra. He said the customer wouldn't complain. I thought he meant the dead one.", {
		{"How do I find Kell on the discharge roll?", "bs_brace"},
		{"The Black List. Open the Guild file.", "bl_open"},
		{"Maybe later.", "bs_later"}
	})
	add(story, "brace", "Look for a brace on the left leg. I gave Kell a new name. He asked if I could give him a new knee. The discharge station at the top of the ramp scans every piece of metal going out.")
end

local story = ConvoTemplate:new {
	initialScreen = "bs_away", templateType = "Lua", luaClassHandler = "BilbousaStoryHandler", screens = {}
}
local function page(...) add(story, ...) end
shared(story)
services(story)
page("berth", "Six hours. That's how long my ship's been down. Zelbo's charging me for twelve. Says the shadow took a second berth. I offered to leave it here and take the ship. He wants a pilot for it.", {
	{"A Shadow on the Next Berth. I'll dispute the charge.", "bs_appeal"},
	{"Try taking off at night.", "bs_later"}
})
page("appeal", "Ask the Landing Fee Clerk for the other book. I'd do it myself, but the last time I stepped away he started the meter on my boots.")
page("idle_hutt", "Do stand still. My clerk is trying to measure you.")
page("hearing", "My dear advocate, a berth in the shade is worth twice what I charge. Give me one good reason to tear up that invoice.", {
	{"The second berth registered no weight.", "bs_weight"},
	{"Six hours is less than half a day.", "bs_duration"},
	{"You billed the shadow twelve minutes before landing.", "bs_ruling"},
	{"Let me check those strips again.", "bs_later"}
})
page("weight", "A very light tenant. I waived the heavy freight surcharge. Read the times on your copies.")
page("duration", "We round up. It's in the small print underneath the large print that says we round down. When did the shadow arrive?")
page("ruling", "An unusually fast shadow. Very well. One correction, signed in advance. Take it to your captain. If it reaches the freight board, I shall be forced to invent a new fee.")
page("settle", "A blank ruling with Zelbo's seal! Put it on the freight board and every crew can file. Keep it private and I can be off this rock before he remembers the ink's still wet.", {
	{"Post it for every crew. (1,400 credits)", "bs_fleet"},
	{"Refund your fee and clear the ship. (1,800 credits)", "bs_skipper"},
	{"Rent the shade back to Zelbo. (2,300 credits)", "bs_lease"},
	{"Give me time to think.", "bs_later"}, {"Drop the case.", "bs_confirm"}
})
page("fleet", "Look at that line. The first one's a tanker captain. Zelbo charged him for an eclipse.")
page("skipper", "Clearance just came through. If another crew asks, tell them to bring a good clock.")
page("lease", "He signed! Put me down as the landlord and send him a bill every time the sun comes out.")

page("drinks", "There you are. Twelve Ruby Bliels and eight fresh blue milks. All signed for in your hand. Funny how I never saw your face until now.", {
	{"Who's Buying? I'll find out who signed my name.", "bs_audit"},
	{"I'm going to need a bigger table.", "bs_later"}
})
page("audit", "I'll freeze the tab. The servers are covering the shortage out of their tips. Ask Skye in the booth with the hunter and the dealer. She sent back a round with your name on it.")
page("idle_dealer", "Interested in a slightly used signature? One careful owner.")
page("dealer", "Ticket forty-one? That's my coat. I lent it to a friend. The friend lent it to a cousin. The cousin, tragically, has no forwarding address.", {
	{"The duplicate has your print. Give me the stub.", "bs_stub"},
	{"I'll be back.", "bs_later"}
})
page("stub", "Here! North of the front door, outside. Leave the coat. It's the only thing I own with an honest lining.")
page("tab", "He's been selling refunds on drinks we never poured. I've cleared your tab. There's enough here to refund the other customers or make up the servers' lost wages. Or we can count it again, just the two of us.", {
	{"Refund all the patrons. (1,400 credits)", "bs_patrons"},
	{"Give the servers their wages. (1,700 credits)", "bs_tips"},
	{"Split the vouchers with me. (2,200 credits)", "bs_split"},
	{"Hold the vouchers.", "bs_later"}, {"Drop the case.", "bs_confirm"}
})
page("patrons", "The first customer I refunded spent the lot on a round for the staff. This one I saw him sign.")
page("tips", "The girl on the late shift just got her rent back. If you ever need an alibi, ask for her.")
page("split", "Half for you, half for me. Next round's on the gentleman who just left.")

page("refund", "I came in to get my ears checked. The examination went well. Apparently I died shortly afterward. They want me to pay for it before they'll let me appeal.", {
	{"Absolutely No Refunds. Let me see your bill.", "bs_claim"},
	{"You look remarkably well.", "bs_later"}
})
page("claim", "The claims archive is straight through the foyer. Ask for the itemized version. I want to know what sort of death costs more than a new pair of ears.")
page("bill", "So a hunter collected on a man he let walk, and I paid for the privilege. The Guild will reopen the warrant if it finds out. Kell's got two little ones down at the docks. What do we do?", {
	{"Correct your bill and leave Kell out. (1,500 credits)", "bs_erase"},
	{"Give the Guild the proof. (2,000 credits)", "bs_report"},
	{"Sell it back to the hunter. (2,500 credits)", "bs_resell"},
	{"Let me think.", "bs_later"}, {"Drop the case.", "bs_confirm"}
})
page("erase", "They've marked me alive again. If anyone asks, I never heard of Kell. I have a medical opinion about my hearing to back me up.")
page("report", "The Guild took back the bounty. I saw the new notice go up. They've put a picture of his brace on it.")
page("resell", "My balance is zero. Listen. Hear that shouting inside? I think they've found the next customer.")

page("idle_raider", "I only sign for things I can carry. Ask Ulbenn what happened to the rest.")
page("porter", "Those envelopes? Three loaders wanted their pay in cash. I got a credit per envelope for walking them across the yard. Good money till you consider the company.", {
	{"Who paid them to strip the crates?", "bs_carbon"},
	{"Don't spend it all at once.", "bs_later"}
})
page("carbon", "The foreman's office. I kept the carbon. BX-12, three lots of speeder parts, all for Bay Six. Take it back to Ulbenn before somebody pays me to forget.")
page("idle_speeder_owner", "If you see a battered X-34, listen for a little bell. I left it at the starport for ten minutes.")
page("owner", "AR-73? That's mine. There's a dent the length of the passenger door. A delivery droid tried to board while I was moving.", {
	{"Tell me what's under the passenger seat.", "bs_keepsake"},
	{"I'll come back.", "bs_later"}
})
page("keepsake", "A brass bell on a bit of red cord. My daughter rings it when we get home. If the thief comes to collect, put a tracker on him. I'd like to know how many couriers he's put out of work.")

page("droid", "C4-L, customs observations. I saw one X-34 arrive and three consignments of it depart. My supervisor says a competent droid would have seen nothing. I am scheduled to become competent.", {
	{"The Last Honest Droid. Let me stop the wipe.", "bs_appeal_wipe"},
	{"Best of luck with your promotion.", "bs_later"}
})
page("appeal_wipe", "Please place a hold on the order at the service stand west of here. My last appeal was rejected because it relied on the very memory they intend to remove.")
page("custody", "You saved my recording. Unfortunately the same supervisor is back tomorrow. I have calculated three ways to survive the morning inspection.", {
	{"Register as a sworn witness. (1,600 credits)", "bs_sworn"},
	{"Work for the couriers at this gate. (1,900 credits)", "bs_sanctuary"},
	{"Play a clean loop for the inspector. (2,200 credits)", "bs_loop"},
	{"I'll think it over.", "bs_later"}, {"Withdraw the appeal.", "bs_confirm"}
})
page("sworn", "The port has to maintain its witnesses. I have requisitioned fresh oil and a chair. I have always wanted a chair.")
page("sanctuary", "The couriers hired me to watch the same gate. They even want me to report what I see. A most unusual arrangement.")
page("loop", "Inspection complete. I no longer remember anything of interest. Particularly the supervisor's face when he signed that certificate.")
page("witness_file", "There is still a gap in my evidence.")
page("match", "Let us compare the three records.", {
	{"Send the file to the drivers. (1,200 bonus credits)", "bs_publish"},
	{"Make Vulo pay for our silence. (1,800 bonus credits)", "bs_racket"},
	{"Keep a copy. I need time.", "bs_later"}
})
page("publish", "Every driver in Bilbousa now has a copy. The foreman has requested a ride out of town. Shall I tell him why nobody is stopping?")
page("racket", "Mr. Dray has transferred the sum. He wants my memory erased again. This time he offered to pay me personally.")
page("closed_file", "I remember what you did with the file.")

page("pocket", "At nine I signed for the stallholders' change. By the time I reached the bazaar, somebody had picked my pocket. The purse had a hole in it too. If you hurry, you can follow the money.", {
	{"A Hole in His Pocket. I'll follow the trail.", "bs_trail"},
	{"I'd start with a better tailor.", "bs_later"}
})
page("trail", "The bench by the lamp, southwest of here. That's where I heard the first clink. The purse had a red cord, same as the thread along the bottom. Here's my withdrawal stamp. Nine sharp.")
page("idle_thief", "I'm a patron of the market. Drenn makes a purchase, I make a withdrawal.")
page("fingers", "I pulled a loose cord. The purse came with it. You know how often that happens to a person in my line of work?", {
	{"The mender saw you. Where's the purse?", "bs_locker"},
	{"Talk later.", "bs_later"}
})
page("locker", "Lost property. Chest by the stall just northwest of here. Every credit in that bag had the same number. I'm a thief. If I get caught passing bad money, people will think I'm branching out.")
page("purse", "Desk Six collected on my loss at eight? I was still asleep. If I show the bank both stamps, they'll know I couldn't have done it. What do I tell them about the thief?", {
	{"Give the bank both stamps and testify. (1,700 credits)", "bs_clear"},
	{"Get every chip back and leave names out. (1,900 credits)", "bs_amnesty"},
	{"Let the thief take the whole charge. (2,300 credits)", "bs_frame"},
	{"Hold on to the purse.", "bs_later"}, {"Drop the claim.", "bs_confirm"}
})
page("clear", "I'll testify. I finally have a reason to be proud of sleeping late.")
page("amnesty", "He brought the last five back. Even stitched the hole shut. Used my thread, naturally.")
page("frame", "The insurer paid a reward before I finished giving the name. You keep the slip. I don't want it in my pocket.")

page("smell", "A good credit smells like the last ten hands it passed through. Yesterday every stall in the bazaar paid me in bitter oranges. Here, smell these two.", {
	{"The Smell of Money. I'll trace the bad chips.", "bs_sample"},
	{"I'll take your word for it.", "bs_later"}
})
page("sample", "One from a fishmonger, one from a barber. Run them through my chip reader west of the stall. If they match, ask the Gran who signs for the deliveries.")
page("idle_lookout", "Two eyes on the guards. One on the money. It's the only reason the stallholders keep me around.")
page("nose", "I signed for fruit. If Mava can prove I signed for money, I'd like to know where my share went.", {
	{"The K-18 chips smell like your deliveries.", "bs_rind"},
	{"Keep watching the avenue.", "bs_later"}
})
page("rind", "East side of the bazaar, where they bottle cordial. The real stuff leaks down your arm. The delivery you want came in bone dry.")
page("mint", "An insurance office bought a press to turn out bad credits. That's a neat way to guarantee business. I've got the stock and the operator's reserve. What do we do with them?", {
	{"Warn every stall and recall the chips. (1,600 credits)", "bs_recall"},
	{"Repay the smallest stalls first. (2,000 credits)", "bs_reserve"},
	{"Sell the lot to a fence. (2,400 credits)", "bs_fence"},
	{"Give me time.", "bs_later"}, {"Drop the case.", "bs_confirm"}
})
page("recall", "They came running with their books. The barber even offered a free shave to whoever identifies Desk Six.")
page("reserve", "The fishmonger has his savings back. I know because he tried to pay me in fish.")
page("fence", "The fence paid in fresh chips. Give me a minute. I want to smell them.")
page("waiting", "There's still a gap in the accounts.")
page("clocks", "Desk Six ordered K-18 chips and collected on Skye's bill. Drenn's purse left the bank at 09:00. The loss slip was paid at 08:00. Which fact proves Desk Six knew about the theft in advance?", {
	{"The chips smell of bitter oranges.", "bs_aroma"},
	{"Skye bought exactly six drinks.", "bs_six"},
	{"They collected an hour before the purse left.", "bs_adjuster"},
	{"Keep the books open.", "bs_later"}
})
page("aroma", "You can smell a bad credit. You can't smell the future. Look at the times again.")
page("six", "I admire your faith in Skye's arithmetic. The two stamps on Drenn's paperwork will stand up better in a hearing.")
page("adjuster", "That proves it. Where should the records go?", {
	{"File for the victims. Take the public reward.", "bs_refunds"},
	{"Take Drex's offer for the records.", "bs_skim"},
	{"Keep the proof safe for now.", "bs_later"}
})
page("refunds", "Every stallholder gets a share of the seized account. I'll send the first payment to the cantina. They've got a good deal of catching up to do.")
page("skim", "Drex sent a sealed envelope. I had the barber count it and the fishmonger smell it. We're paid.")
page("balanced", "The account is closed.")

page("idle_cellarman", "Empty bottles in, full ones out. A surprisingly difficult rule to enforce around here.")
page("cellarman", "Skye's booth? Six bottles came back. The collector counted eighteen because he'd emptied the private room into the same rack.", {
	{"How do I prove which six were hers?", "bs_caps"},
	{"I'll be back.", "bs_later"}
})
page("caps", "I put blue caps on booth orders. Private room gets red. Head southwest to the bazaar. The returns chest is behind the first stall on the east side. Lift the blue ones. I kept a little insurance under them.")

-- The three jobs behind the annual blind tasting.
page("service", "Supper for one, Garden Suite. Reception insists it's empty. An empty room sent back the wrong spoon twice this week. Want to earn a delivery fee?", {
	{"I'll take the tray. Which spoon?", "bs_carry"}, {"Maybe after the rush.", "bs_later"}
})
page("carry", "Wooden spoon, no salt. Fetch the covered basket here in the cafe. Run the ticket through the register at reception. Whatever it says, make the delivery.")
page("idle_old_cook", "If you've come to find out what's in my stew, wash your hands. The last spy put his whole sleeve in it.")
page("supper", "I'm Sava. Vurgo took my kitchen in a wager. Every year he has to pick my stew blind or I get it back. He struck me off the books so I couldn't work here. The staff keep a room for me anyway.", {
	{"Why insist on a wooden spoon?", "bs_wooden"}, {"Keep the stew warm.", "bs_later"}
})
page("wooden", "Silver clinks. Wood doesn't. I wanted to hear what happens when they send my tray back. Take it to the covered basket in the cafe and run it through empty. Listen carefully.")
page("gratuity", "Two knocks in, two chimes out. That tray announces Sava wherever it goes. I've got a blank slip here and the palace steward wants a name. Who signed for supper?", {
	{"Put my name down. Keep Sava safe. (1,700 credits)", "bs_discreet"},
	{"Charge the meal to the night shift. (1,950 credits)", "bs_staffmeal"},
	{"Sell the steward her room number. (2,300 credits)", "bs_tipoff"},
	{"Leave it blank for now.", "bs_later"}, {"Cancel the delivery.", "bs_confirm"}
})
page("discreet", "You have excellent taste in stew. I'll tell Sava she can speak up when the time comes.")
page("staffmeal", "Six porters, one bowl. We'll need smaller spoons. I'll put a copy of the ticket aside.")
page("tipoff", "He counted the money out on her old chopping block. I'll send a boy up for her recipe book before he finds the stairs.")

page("quiet", "The Crescent Suite has been locked for twenty years. Every month the rent arrives. Every year I try the door. Today the tenant finally asked for something. A fresh pillow.", {
	{"Let me take that pillow to the suite.", "bs_passkey"}, {"Let sleeping guests lie.", "bs_later"}
})
page("passkey", "Read the original lease on the register here. There's one service that gets you past the lock in the suite gallery. Bring me word of what's inside.")
page("vacancy", "An eleven-kilo pillow and a direct line to Vurgo's ear. So much for the guest who needed a good night's sleep. Where do you want those recordings?", {
	{"Seal the originals for a hearing. (1,800 credits)", "bs_preserve"},
	{"Let the night staff sell copies to the bettors. (2,100 credits)", "bs_bootleg"},
	{"Take the tenant's money and wipe the archive. (2,450 credits)", "bs_hush"},
	{"I need a minute.", "bs_later"}, {"Drop the investigation.", "bs_confirm"}
})
page("preserve", "I'll put them in the safe under the lost teeth. Nobody ever comes back for those.")
page("bootleg", "The porters have opened a book on which porter will sell the most copies.")
page("hush", "There go twenty years of room noise. I kept the address of the live feed. I still have to bill somebody for the pillow.")
page("stillopen", "We still have a few loose ends.")
page("palate", "Every year Vurgo picks Sava's stew blind and keeps the hotel kitchen. Tonight Tesk is making the other bowl. We have a minute before the lids come off. How does Vurgo know which one is hers?", {
	{"He smells the peppery reeds.", "bs_pepper"},
	{"The steam curls toward the older pot.", "bs_steam"},
	{"The Crescent sends two chimes from her tray to his ear.", "bs_banquet"},
	{"Hold the first course.", "bs_later"}
})
page("pepper", "Tesk used the very same reeds. Think about the noise that empty tray made.")
page("steam", "The lids are still on. He points before they lift them. Remember the earpiece?")
page("banquet", "The signal gives the game away. What's our move?", {
	{"Switch the bowls between trays. Give Sava her kitchen back.", "bs_swaptrays"},
	{"Take Vurgo's money and leave the trays alone.", "bs_sellsecret"},
	{"Give me a moment.", "bs_later"}
})
page("swaptrays", "He's picked Tesk's bowl! Sava's got the keys. Listen to the staff banging their spoons. I don't think I've heard this building make that sound in twenty years.")
page("sellsecret", "He picked the double chime again. There's your cut. Tomorrow I'll ask the palace whether its pillow needs turning.")
page("lastcourse", "The tasting is over.")

page("appetite", "Every year I cook against Sava for the keys to her old kitchen. Vurgo always knows which bowl is hers. This time I'm making her exact recipe. I need somebody who can get a little mud on their boots.", {
	{"Give me the list.", "bs_forage"}, {"Find another forager.", "bs_later"}
})
page("forage", "Purple reed bulbs, smoked eel, one silver mirecap. Work north from the reed basket west of town. Bring them back here. We'll try two helpings from one pot on the tasting stand.")
page("seconds", "His earpiece picked a winner. Two helpings from the very same pot! I want somebody watching that earpiece tonight. Who do we let in?", {
	{"Invite the kitchen hands. (1,850 credits)", "bs_openpot"},
	{"Give the testers a sealed sample. (2,150 credits)", "bs_samplepot"},
	{"Sell the steward the only seat. (2,500 credits)", "bs_privatepot"},
	{"Keep the pot on.", "bs_later"}, {"I'm out.", "bs_confirm"}
})
page("openpot", "I'll put the scullions in front. They know what to watch for and they're short enough for the cooks to see over.")
page("samplepot", "One sample under seal. I'll sell the rest by the cup. That should cover what my boys put down on Sava.")
page("privatepot", "The steward gets the best seat in the house. Here. I pressed the earpiece into some pastry before he got here. Try not to eat it.")

-- Keep these screens on the existing city template so the three contacts
-- retain the original stories, including all follow-up and review pages.
local function banquet(id, text, options)
	for _, option in ipairs(options or {}) do option[2] = "bs_vq_" .. option[2] end
	page("vq_" .. id, text, options)
end
banquet("menu_entertainer", "You here about the bill or the booking? Palace wants someone who can hold a room.", {
	{"Tell me about Vurgo's banquet.", "job"}, {"Let's talk about the bar tab.", "old"}
})
banquet("menu_chef", "One pot for the tasting, one for the banquet. If you mix them up, I'll have you washing both.", {
	{"I'm here for the banquet.", "job"}, {"How's the contest with Sava?", "old"}
})
banquet("menu_droid", "Two requests for service. Mine has a queue number. The other one is screaming.", {
	{"Let me hear the second request.", "job"}, {"What about your customs recording?", "old"}
})
banquet("offer_entertainer", "A private booking.", {
	{"Give me eight seconds and a room.", "take_entertainer"}, {"I have another engagement.", "later"}
})
banquet("offer_chef", "I need a second palate.", {
	{"I'll cook the challenger course.", "take_chef"}, {"Save me a place.", "later"}
})
banquet("offer_droid", "A colleague needs an engineer.", {
	{"I'll find the missing spindle.", "take_droid"}, {"Keep the line open.", "later"}
})
banquet("take_entertainer", "Start at the audition stand.")
banquet("take_chef", "Start at the reed basket.")
banquet("take_droid", "Start at the outbound register.")
banquet("invite", "Besk Tull paid my regulars to clap three times for an empty stage. I sent a runner to look under his plate. Can you keep the steward's eyes off her?", {
	{"Give me the pass. I'll ask Vurgo for an encore.", "pass"}, {"Give me a minute.", "later"}
})
banquet("pass", "His table's around the bend in the private gallery, south of the steam kitchen. If he asks what I charge, tell him double.")
banquet("audience", "Besk booked you? How thoughtful. He also insured my life this morning. I want to see what happens when he thinks I'm looking the other way.", {
	{"Keep him here. Watch the arm when the room applauds.", "listen"}, {"Let me get ready.", "later"}
})
banquet("listen", "You'll find the cue desk near the kitchen door. You have until my guests discover they're drinking water.")
banquet("bill", "Besk's signature, right under the words 'applause on delivery'. If I read this out, everyone knows. The Freebooters offered to buy it quietly.", {
	{"Read it to the room. Name him.", "expose"}, {"Sell the original to the Freebooters.", "sell"}
})
banquet("expose", "Besk Tull! Your account is overdue! Funny. A room full of people laughing, and nobody had to pay them.")
banquet("sell", "The captain says the steward can buy it back at the usual rate. There is no usual rate.")
banquet("warn", "Two clean plates. One dirty cup. If the guards walk in here first, somebody in an apron will swing for it. Who gets that seal?", {
	{"Warn every server. Let them stop the trays.", "crew"}, {"Send the seal under guard to Vurgo.", "host"}
})
banquet("crew", "Hear all that crockery breaking? Best sound I've heard in twenty years of service.")
banquet("host", "Vurgo's guard wants Besk and six plain clay cups. I'll send up the cups.")
banquet("permission", "I am P7-R. My instructions are to remember every word at table. My next instructions were to forget having been there.", {
	{"May I repair your copy with the serving arm offline?", "consent"}, {"I'll leave the spindle disconnected.", "later"}
})
banquet("consent", "Yes. Use the sideboard beside me. A seal clicked. The guests applauded. Then the arm moved. Please let me hear it first.")
banquet("playback", "The arm is disconnected. I can hear my voice counting down. Somebody else is talking over me.", {
	{"Play just the order. Leave the private pleas out.", "hear"}, {"Hold the recording.", "later"}
})
banquet("hear", "Besk Tull, household steward. 'On the third clap, give the silver cup to Vurgo. Clear your minutes.' I have prepared a statement. Let C4-L know.")
banquet("custody", "P7-R wants the order preserved. The rest includes the names of servants asking for passage out of the palace. Who gets the original?", {
	{"Restore the complete minutes to the public docket.", "restore"},
	{"Erase the private exchange. Keep the order.", "erase"},
	{"Leave the only key with P7-R. Let him testify.", "choice"}
})
banquet("restore", "The port acknowledges receipt of one complete evening. I hope the people on it have somewhere safe to sleep.")
banquet("erase", "I have filed the command. For the following minute the official record will show the sound of a spoon falling.")
banquet("choice", "His first independent decision was to speak. His second was to correct my punctuation.")
banquet("host_idle", "You may admire the table. Keep your hands off the silver.")
banquet("recorder_idle", "I can take your name. Whether I am permitted to keep it is under discussion.")
banquet("working", "Where were we?", {
	{"Mark the next stop.", "remind"}, {"I need to withdraw.", "cancel"}, {"I'll get back to work.", "later"}
})
banquet("remind", "Check your datapad.")
banquet("cancel", "You'll have to start this job again. Leave the shift?", {
	{"Yes. Give up this job.", "drop"}, {"Keep my place.", "later"}
})
banquet("drop", "I'll save your tools.")
banquet("later", "Don't keep the table waiting.")
banquet("locked", "Come back once you're trained again.")
banquet("full", "Clear a space in your pack first. We can make the decision when you come back.")
banquet("after", "I remember.")
-- Routing targets. The handler selects the current screen from server state.
banquet("job", "Let's talk about the banquet.")
banquet("old", "Back to our other business.")

addConversationTemplate("bilbousa_city_stories", story)
