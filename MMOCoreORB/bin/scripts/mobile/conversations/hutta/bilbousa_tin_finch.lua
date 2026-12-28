local story = ConvoTemplate:new {
	initialScreen = "away", templateType = "Lua", luaClassHandler = "TinFinchHandler", screens = {}
}

local function page(id, text, options)
	story:addScreen(ConvoScreen:new {
		id = id, leftDialog = "", customDialogText = text,
		stopConversation = options and "false" or "true", options = options or {}
	})
end

page("away", "Come back when we can talk.")
page("later", "Keep it quiet.")
page("working", "Where did we leave off?", {
	{"Mark my next stop again.", "directions"},
	{"I want out.", "confirm"},
	{"I'll get back to it.", "later"}
})
page("directions", "There. And keep your copy of the file somewhere dry.")
page("confirm", "I'll tear up your copy. You'll have to start the investigation over.", {
	{"Close my case and discard my progress.", "withdraw"}, {"Keep my case open.", "later"}
})
page("withdraw", "There never was a case.")
page("full", "Keep the file. I'll need room in your pack for the black chit when we settle up.")

-- 1. A Missing Tug
page("offer", "If you're here to pay the landing fee on the Tin Finch, you're late. If you're here to collect the reward for finding her, you're early.", {
	{"What went missing?", "missing"}, {"I like being early. I'll look for her.", "sign"}, {"Neither.", "later"}
})
page("missing", "A harbor tug. Berth six. Full refinery payroll aboard. Zelbo's billing the captain for every hour the berth stands empty. The captain's still tied to the bollard.", {
	{"I'll take the case.", "sign"}, {"I'd better untie him.", "later"}
})
page("sign", "Find Teb at the cargo stacks, just northeast of here. He bought a tow cable minutes after the theft. Charged it to the ship he'd stolen.")
page("teb", "I told the captain we should've taken a smaller safe. He said we only had the one. Then Rissa fired up the tug.", {
	{"You stole a whole ship for one safe?", "deck"}, {"Who paid for the cable?", "bill"}
})
page("deck", "Bolts the size of my arm. Skye took one look and said she'd sooner cut the deck out from under it. Sensible woman, our gunner.", {
	{"Let me see the receipt.", "bill"}
})
page("bill", "Bay Six paid. We took her in for a new name and a little paint. Ask the scrapper what she used on the underside.")

-- 2. A Fresh Coat of Paint
page("paint", "Third person today asking about that paint job. The first two had Guild badges. What have you got?", {
	{"Your receipt for Teb's tow cable.", "undercoat"},
	{"A question. Did you paint over the transponder too?", "signal"}
})
page("undercoat", "Read the back. I wrote down what I found under the keel. A yellow sun with seven points. The paint was older than the hull number.", {
	{"Who else saw it?", "primer"}
})
page("signal", "I told them the tug would still broadcast her name. The pilot asked if I had a quieter shade of blue.", {
	{"What was under the old paint?", "primer"}
})
page("primer", "Skye traced a seven-pointed sun off the keel. Said it matched the captain's advance. Try the south booth in the cantina. She drinks Ruby Bliels on Taro's tab.")

-- 3. One Drink Too Many
page("booth", "If you're the new gunner, congratulations. If you're buying, sit down.", {
	{"Another Ruby Bliel on Captain Taro.", "round"},
	{"I know about the sun on the keel.", "sun"}
})
page("round", "Make it two. Taro took a black chit up front to steal the wages. You know the odd part? Whoever paid wanted the safe dumped in the river. Full.", {
	{"So who wanted the tug?", "keys"}
})
page("sun", "Same stamp on Taro's black advance chit. Somebody paid us to put a week's wages at the bottom of the river. We took the boat instead.", {
	{"Where did the chit go?", "keys"}
})
page("keys", "I put the chit in the tow console. Jora Tann at the Guild has a warrant for us. Ask her when it was issued. And do me a kindness. Leave my name out of it.")

-- 4. Two Warrants, One Tug
page("warrant", "My warrant says recover the tug intact. Kessk's says burn it with the crew aboard. Same client. I need a witness before the Guild will open the seals.", {
	{"Compare the filing times first.", "times"}
})
page("times", "Both were filed an hour before the theft. Give me your source's name and I can flag the kill order. Or sign in your own name and keep her out of the book.", {
	{"I'll sign. Keep Skye off the record.", "seal"},
	{"Name Skye and flag the kill order.", "name"},
	{"Give me time to think.", "later"}
})
page("seal", "Your name goes on the petition. I'll send a runner after Kessk. Show those copies to the warrant forger beside me.")
page("name", "Skye goes on the record. The kill order is flagged. I'll warn Venn to watch the cantina. Take these copies to the forger beside me.")
page("sealed", "Bold of you to sign that. Whoever paid for these will see your name. Hold the two seals up to the light.", {
	{"The seventh point is missing on both.", "match"}
})
page("named", "Skye? Her name's on a witness list already. They add a price to those lists after dark. Hold the two seals up to the light.", {
	{"The seventh point is missing on both.", "match"}
})
page("match", "It's folded under the seal. There's a tow beacon there. Follow it west into the reeds. Read the hull before you touch the console. Rissa likes to leave a decoy running.")

-- 6. The Other Payroll
page("compare", "That's my foreman's seal on the first roll. I know every name. Here's Pell, here's Ree. They took the night shift because it paid double.", {
	{"Check the second roll. Same workers, same hours.", "ledger"}
})
page("ledger", "Kavru billed for them as replacement labor two days before the theft. Gorru filed a claim on my mill that morning. They needed us to miss payroll. They even picked the day.", {
	{"The tow log lists an exempt freight route.", "freight"},
	{"I'll put both rolls on file.", "file"}
})
page("freight", "M-77 signed for the loads. Ree drove the first one. She knows the road, and Nima stitched every turn into a hem. Tell them to keep it hidden.", {
	{"I'll keep a copy of that route.", "file"}
})
page("file", "That black chit is the one thing the buyer couldn't write off. Keep it. The landing fee clerk can issue a release on the tug, the wages and both books. You decide who gets it.")

-- 7. Dead Men Collect No Bounties
page("decision", "One release, five interested parties. Choose a recipient. Nothing changes hands until you deliver it. Bring it back here if you change your mind.", {
	{"The Pirate's Share. Give Taro the sale rights.", "route_pirates"},
	{"The Guild's Due. Turn in Taro and Rissa.", "route_guild"},
	{"An Honest Day's Pay. Return the wages.", "route_workers"},
	{"A Hutt's Best Friend. Take the hotel's bid.", "route_hutt"},
	{"Finders Keepers. Cash it out myself.", "route_self"}
})
page("route_pirates", "Teb can sell the ledger and get the crew out on the next tide. The mill gets nothing.")
page("route_guild", "Jora can take the pirates alive. The Guild holds the money as evidence until the case closes.")
page("route_workers", "Give Seli the release. The wages go straight to the refinery workers before Gorru can attach them.")
page("route_hutt", "The hotel bookmaker bids for a silent partner. The buyer gets both books and control of the payroll.")
page("route_self", "Gorru's accounts slicer will cash the bearer order for you. Don't expect a welcome at the mill.")
page("issued", "Still carrying that release? I can mark the handoff again, or void the paper before anyone cashes it.", {
	{"Mark the handoff.", "directions"}, {"Void this release and let me choose again.", "reconsider"}, {"Keep it as is.", "later"}
})
page("reconsider", "Voided. Speak to me again when you know who to trust.")

page("pirates", "Taro's got a buyer for the second book and a berth for you if you ever need one. We take the payroll. You get a cut. Seli won't see a credit.", {
	{"Sign it over to the crew. This is final.", "finish_pirates"}, {"I'll hold on to it.", "later"}
})
page("guild", "I'll take Taro and Rissa alive. The payroll stays in evidence. If the Guild asks who crossed out the word 'dead', point them at me.", {
	{"Give Jora the warrants and the release. This is final.", "finish_guild"}, {"Wait.", "later"}
})
page("workers", "With that order I can pay every shift tonight. Gorru can send his men to count the empty envelopes.", {
	{"Return the wages and both books to Seli. This is final.", "finish_workers"}, {"Wait.", "later"}
})
page("hutt", "My employer will buy the payroll, both books and your discretion. He'd prefer you think of it as a lucky afternoon at the races.", {
	{"Accept the silent partner's bid. This is final.", "finish_hutt"}, {"No deal yet.", "later"}
})
page("self", "Sign here and the wages are yours, less my fee. You can keep the little black chit. I won't have that thing on my books.", {
	{"Cash the payroll in my name. This is final.", "finish_self"}, {"I'll think it over.", "later"}
})
page("finish_pirates", "Rissa's got the engines warm. Skye left you the chit. Says the next time you see that sun, look for the man who owns the sky.")
page("finish_guild", "Two live prisoners and a dead warrant. Someone just put a price on Kessk and Venn. Keep that chit where the Guild can't get at it.")
page("finish_workers", "Hear that? First shift's singing again. A florist came by this morning with condolences for the loss of the mill. Paid in advance. From the hotel.")
page("finish_hutt", "Your winnings. My employer asks that you keep the chit. He likes to know where his investments end up.")
page("finish_self", "Transfer cleared. Here's your chit. Funny thing. That account just paid for a funeral. No name on it yet.")

-- Personal follow-ups and a durable lead, even if the souvenir is lost.
page("trust", "I checked the Guild register. You signed for me. I'll keep this booth for us. Bring me something else with that sun on it and we'll talk about who paid Taro.")
page("exposed", "You gave them my name. I've got a price on my head and two hunters outside. Next time, you sit with your back to the door.")
page("paid", "Pell spent his first pay on a hot meal. Ordered a second plate for someone still on shift.")
page("unpaid", "I had to look every worker in the eye and tell them where the money went. Your turn next.")
page("held", "The Guild calls it evidence. My workers call it supper.")
page("gone", "Taro sent a postcard. Just a picture of an empty berth. Rissa wrote 'Paid in full' on the back.")
page("puck", "Kessk brought me a puck with his own face on it this morning. We're checking every warrant in the building.")
page("flowers", "An envelope came down from the suite. Two words inside. 'Send flowers.' I hope that mill has room for them.")
page("charged", "Your name came up in another transfer. I turned the screen off before I saw who authorized it.")
page("lead", "My copy of the file is still here.", {{"Read the black chit and case notes.", "record"}, {"Close the book.", "later"}})
page("record", "The file is sealed.")
page("idle_rigger", "If the captain asks, I was here all night. If Rissa asks, I was fixing the port drive.")
page("idle_scrapper", "If the paint's still wet, the owner's still looking.")
page("idle_gunner", "If you're looking for Taro, try the starport. If he sent you, try another table.")
page("idle_hunter", "I collect warrants. The landing fee clerk at the starport collects complaints about missing ships.")
page("idle_spotter", "Hold that seal up to the light. See the mistake? I charge extra for that.")
page("idle_debtor", "I can pay you when the tug gets in. That's what I told the last three people.")
page("idle_oddsman", "Seven to one on the red skiff. Someone upstairs just put down a fortune against it.")
page("idle_fixer", "If you've lost a receipt, I can find it. If you need a different receipt, that costs extra.")

if addBilbousaBankTopics then addBilbousaBankTopics(story) end
if addBilbousaWarrantTopics then addBilbousaWarrantTopics(story) end
if addBilbousaCurtainTopics then addBilbousaCurtainTopics(story) end
if addBilbousaHouseTopics then addBilbousaHouseTopics(story, false) end
if addBilbousaReceiptTopics then addBilbousaReceiptTopics(story) end
if addBilbousaSpiceDesk then addBilbousaSpiceDesk(story) end
addConversationTemplate("bilbousa_tin_finch", story)
