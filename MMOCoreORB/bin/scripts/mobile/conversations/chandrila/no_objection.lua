-- No Objection Recorded. The live tally and the six personal outcomes are
-- filled on cloned screens. Never change a shared delegate's conversation.
local story = ConvoTemplate:new {
	initialScreen = "away", templateType = "Lua", luaClassHandler = "ChandrilaFloorHandler", screens = {}
}

local function page(id, text, choices)
	story:addScreen(ConvoScreen:new {
		id = id, leftDialog = "", customDialogText = text,
		stopConversation = choices and "false" or "true", options = choices or {}
	})
end

page("away", "We can go over it when things quiet down.")
page("later", "I'll keep your place.")
page("idle_meda", "I only came to borrow a rake. They gave me a committee.")
page("idle_jann", "One whistle for hiring, two for the first load. Hear a third and somebody's dropped a crate.")
page("idle_bessa", "People keep telling me how to catch the first shuttle. I fly it.")
page("idle_nim", "Tem says an impression should be fair. Which is a terrible thing to do to a good impression.")
page("idle_leth", "Please put the question on one side of the card. Last week I called on a very surprised laundry.")
page("idle_viro", "We have a channel for every service. Which service did you want?")
page("help", "Your copy of the minutes.", {
	{"Mark my next stop.", "mark"}, {"Withdraw my appeal...", "withdraw"}, {"Later.", "later"}
})
page("sealed", "Your signed order.", {{"Mark my next stop.", "mark"}, {"Later.", "later"}})
page("mark", "I've marked it on your datapad.")
page("withdraw", "That gives up your place on the floor and clears your notes. You can begin again with Meda.", {
	{"Withdraw from No Objection Recorded.", "leave"}, {"Keep my place.", "later"}
})
page("leave", "I'll tell Meda. She'll be by the garden if you reconsider.")
page("done", "The minutes have been entered.")

page("start", "Hear that comic? 'At nine I called for objections from the first shuttle. Hearing none, I thanked the first shuttle for its support.'", {
	{"[No Objection Recorded] Does the chair actually sound like that?", "compare"},
	{"I have a shuttle to catch.", "later"}
})
page("compare", "No. She sounds rather like me. Give me a moment to get my spectacles. Here, my minutes. 'At nine I called for objections from the first shuttle. Hearing none, I thanked the first shuttle for its support.' What's wrong with that?", {
	{"The comic changed your words.", "words"}, {"You got the hour wrong.", "time"},
	{"Silence doesn't tell you how they voted.", "pond"}
})
page("words", "Word for word. Even the little cough after 'support'.", {{"Let me see both copies.", "compare"}})
page("time", "Nine sharp. I've never been late to a meeting in my life. My daughter has a theory about that.", {{"Read it once more.", "compare"}})
page("pond", "Do you favor a third levy on ornamental ponds?", {
	{"I haven't said anything.", "take"}, {"I see where this is going.", "take"}
})
page("take", "Excellent. That's two of us. My daughter flies the first shuttle. She says she objected, and she's stopped coming to supper. Take my copy to Bessa Rul by Cala in the Capitol lobby. Find out what I missed.")

page("pilot", "Mother sent you? At 08:58 I pressed the call stud at Nayli hard enough to leave a circle in my glove. 'We object. Please hold the question.' An operator acknowledged. We landed here at 09:20.", {
	{"The port offered you a live line. Why object?", "clause"}
})
page("clause", "I wanted one clause struck. The Imperial port office would index speakers by flight. I'd like to ask why my landing moved without having the question filed against every trip I make.", {
	{"Who took your call?", "trace"}
})
page("trace", "Viro Senn has the port copy. Look across this lobby. He's the one taking notes on the clerk who's taking notes on us.")
page("slip", "Viro Senn, port contracts. Our circuit will save everyone a walk. Here, a sample routing receipt. Your pilot is on it.", {
	{"Read the receiving desk and take the slip.", "receipt"}
})
page("receipt", "08:58. Nayli flight desk to Hanna Port Operations. 'We object. Please hold the question.' Acknowledged. Now ask Leth Aro here for the floor book. You see how useful a searchable receipt can be?")
page("book", "08:58 - Port Operations acknowledges. 09:03 - I close objections after checking the gallery and registered floor stations. 09:20 - the shuttle lands. What belongs in the minutes?", {
	{"Bessa called too late.", "late"}, {"You erased the objection.", "erased"},
	{"Attach the port slip. The wrong desk heard her.", "attach"}
})
page("late", "Twenty past was the landing. Listen to the acknowledgment. Two minutes to nine.", {{"Check both records.", "book"}})
page("erased", "See the stamps? The port's wing and the chamber's arch. Which operator could I hear?", {{"Put the copies side by side.", "book"}})
page("attach", "Correction. 'Objection received at Port Operations and unheard in the chamber.' The unsigned agreement comes back for review. Meda has yielded the chair to me. Three delegates will settle the rule for our next three hearings.", {
	{"What can an outside witness do?", "draft"}
})
page("draft", "You can submit the order of business. They agreed to follow it to keep the chair out of it. Viro's draft puts Bessa first, as a courtesy. Get all three instructions. Bessa here, Jann by the starport and Meda at the garden, in any order.")

page("can_bessa", "At ten I could stand here in person. Suppose you refuse. Take this call stud. You're the chair. Tell me 'The matter has been referred.' I ask, 'To whom?' What do you do?", {
	{"Play a recorded answer and disconnect.", "retry_bessa"},
	{"Hand your question to the ward reader.", "retry_bessa"},
	{"Hold the stud. You can ask me yourself.", "back_bessa"}
})
page("retry_bessa", "Now I'm arguing with a dead light. Try the stud with me again.", {{"Try again.", "can_bessa"}})
page("back_bessa", "There. If I can't have ten, give me the port circuit. I can still ask the next question. Mother would decide when I've had an answer. Ten, Circuit, Reader.")
page("can_jann", "At nine my crew can ask from the docks on the port circuit. At ten this brass tally has to be on the hiring board. If we lose the line, where will you put my tally?", {
	{"Attend the ten o'clock hearing.", "retry_jann"},
	{"Sign on. Send the ward reader your card.", "back_jann"}
})
page("retry_jann", "Whistle blows. See that name below mine? She's got my berth. Try placing the tally again.", {{"Try again.", "can_jann"}})
page("back_jann", "My name stays up. The reader can take my question in while I'm signing on. Circuit, Reader, Ten.")
page("can_meda", "Give me a ward seal and I'll read for the whole neighborhood. Failing that, which of these papers will still tie Bessa's question to her flight after the passenger list expires?", {
	{"Hand her the travel manifest.", "retry_meda"}, {"Hand her the speaker index.", "back_meda"}
})
page("retry_meda", "That one expires. Try again with the extra page the port proposes to keep.", {{"Try again.", "can_meda"}})
page("back_meda", "A second copy of her name, her question and her flight. I'd rather wait an hour than give the port that. Reader, Ten, Circuit.")

local function cards(prefix)
	return {
		{"Ten against Reader. Keep Circuit last.", prefix .. "circuit"},
		{"Reader against Circuit. Keep Ten last.", prefix .. "ten"},
		{"Circuit against Ten. Keep Reader last.", prefix .. "reader"}
	}
end
page("rehearse", "Pick the last card.", cards("try_"))
for _, id in ipairs({"circuit", "ten", "reader"}) do
	page("try_" .. id, "Nim calls the votes.")
	page("again_" .. id, "Practice votes.")
	page("pick_" .. id, "Leth reads the draft.")
end
local function results(ready)
	local options = {{"Change the order. Use the same instructions.", "rehearse"}}
	if ready then table.insert(options, {"Turn Viro's draft over.", "copy"}) end
	for _, role in ipairs({"bessa", "jann", "meda"}) do
		table.insert(options, {"Read " .. role:gsub("^%l", string.upper) .. "'s part.", "why_" .. role})
	end
	return options
end
page("tested", "First rehearsal.", results(false))
page("ready", "Another order.", results(true))
page("why_bessa", "Bessa's instructions.")
page("why_jann", "Jann's instructions.")
page("why_meda", "Meda's instructions.")
page("copy", "On the back, in Viro's hand. 'Happy to surrender my place at the head of the queue.' I cut that line from the act. Nobody would believe it. Ask him about it at the Capitol.")
page("practice", "One more run before you sign? Your order at the Capitol stays as you left it.", cards("again_"))

page("viro", "The lady asked to be heard first.", {
	{"Did you tell her she'd lose?", "told"}
})
page("told", "I assumed her mother had taught her. You know what the last place is worth now. The sponsors have left their offers with Leth. She'll show you every one.")
page("order", "Choose the last place. I'll read both projected majorities. Change anything until you sign. Nim will still run a rehearsal.", cards("pick_"))
page("offer", "The proposed order.", {
	{"Publish all three forecasts.", "public"}, {"Ask for the written concession.", "deal"},
	{"Compare a different order.", "order"}
})
page("public", "Read back the forecasts.")
page("deal", "Read back the rider.")
page("confirm", "Check the final copy.", {
	{"Give Leth the signed order. This is final.", "sign"}, {"Change the terms.", "offer"},
	{"Change the order.", "order"}, {"Keep the draft unsigned for now.", "later"}
})
page("sign", "The chamber votes.", {{"Open the record of the first morning.", "morning"}})
page("morning", "The first question.", {{"Put the petition beside the landing order.", "answer"}})
page("answer", "Petition from the garden committee, signed by Meda Tir. 'We request a dawn freight berth.' Port allocation. 'Grant request. Move first passenger service to 09:20.'", {
	{"Why did Meda sign?", "flowers"}, {"Who chose the slot?", "slot"}, {"Did Bessa know?", "knew"}
})
page("flowers", "A season's cut flowers spoiled on the apron. Meda took the growers' case to the port. Take both papers to the garden. Bessa's on the line.")
page("slot", "Port Operations assigned the berth. The petition never mentions a passenger flight. Take both copies to Meda at the garden.")
page("knew", "Bessa witnessed her mother's signature. There's no witness on the allocation. Ask them at the garden. Meda has her on the line.")
page("home", "Both papers, please.", {{"Put them where Bessa can see.", "family"}})
page("family", "Meda: I signed for the flowers. / Bessa: I know. I brought you the pen. / Meda: You'll be home for supper? / Bessa: What time?", {
	{"I have a suggestion.", "joke"}
})
page("joke", "Nim's closing line.", {{"Accept the rehearsal microphone.", "award"}})
page("full", "Make some room in your pack. I'll keep the microphone here.")
page("award", "The Chair Recognizes You. A perfectly good microphone, as long as you remember to press the stud.")

-- The Ship in the Waiting Room shares Jann and the Capitol desk with the
-- first hearing. Only the new screens use this prefix.
local function berth(id, line, options)
	for _, option in ipairs(options or {}) do option[2] = "berth_" .. option[2] end
	page("berth_" .. id, line, options)
end

berth("ready", "The Good Morning? Try Jann Tovel on the spaceport approach. He's got two landing claims in front of him.")
berth("idle", "Looking for the Good Morning? Four people are sitting in her at arrivals. Ask Meda Tir at the Guild Garden about the first shuttle, then see Jann by the spaceport.")
berth("later", "I'll keep your place.")
berth("start", "Two captains have brought me the same landing number. Look up the ship for me, would you?", {
	{"[The Ship in the Waiting Room] The Good Morning. Where is she?", "papers"},
	{"What happened after the first hearing?", "minutes"}, {"Another time.", "later"}
})
berth("minutes", "The first morning.")
berth("papers", "Last time I saw her, four people were sitting in her at arrivals. Waiting for their luggage. Bessa wants her 08:20 landing back. Oran Liss says he bought it. Her passenger notice and his renewal bill both say Morning Service 6.", {
	{"Check for a duplicated stamp.", "stamp"}, {"Compare the dates.", "dates"},
	{"Who paid when the ship broke up?", "salvage"}
})
berth("stamp", "The chamber's arch on one, the port's wing on the other. Both genuine.", {{"Let me look again.", "papers"}})
berth("dates", "The bill gets renewed every year. The notice gets posted every morning. They've both been current for years.", {{"Let me look again.", "papers"}})
berth("salvage", "Ask Della Orro in the ticket room. Both captains want you to settle this before the Imperial registry freezes the berth for the season. They remember who found Bessa's objection.")
berth("ticket", "My friend wants to know how to recognize my aunt. Easy. She'll ask you how you voted.", {
	{"Did your aunt sail on the Good Morning?", "purser"}
})
berth("purser", "Aunt Talla was the purser. She got four seats in lieu of her last month's wages. They're in arrivals.", {
	{"And she gave them to the port?", "rent"}
})
berth("rent", "Goodness, no. She charges rent. Look for the lady with the ticket book.")
berth("seat", "Six on every seat back. Before I show you my books, how did you vote?", {
	{"Tell her how the hearing went.", "honest"}, {"The delegates voted. I chose the order.", "delegates"},
	{"I'd like to see the rent receipt.", "receipt"}
})
berth("vote", "The port rents four passenger fittings from Service 6. I still sell the return tickets. Yesterday's counterfoil has four corners missing.", {
	{"Who kept the morning service?", "investigate"}
})
berth("investigate", "Ask Captain Oran Liss in the bar what he bought. Get Jann to call Bessa for the winter timetable. I'll keep the book open.")
berth("bill", "Oran Liss. You can call me the flower boat. We bought the line and every debt it had. What on this bill makes us the keeper of the service?", {
	{"Four seats paid out in wages.", "wages"}, {"The operating certificate for Service 6.", "took_bill"}
})
berth("wages", "That's Talla's last month. Best deal anyone got on this page. Try the line above it.", {{"Let me look again.", "bill"}})
berth("took_bill", "Aye. The certificate, the wages, the whole lot. We paid every renewal. A wilted stem earns exactly what a flower still in the ground earns.")
berth("log", "Bessa on the line. The Good Morning carried people and flowers from Nayli. After she broke up, we flew at dawn. The growers came in later. What would you show the clerk?", {
	{"A printed summer schedule.", "summer"}, {"An unbroken winter departure log.", "took_log"}
})
berth("summer", "I can print a schedule for a ship that never leaves the ground. See the little squares in the winter column?", {{"Let me look again.", "log"}})
berth("took_log", "Every square is a landing. We flew through a winter when nothing bloomed. Ask Talla what the little squares on the other side mean.")
berth("fold", "First call at Hanna belongs to the keeper of the morning service. That's as far as either captain has read.", {
	{"Fold the ticket along the perforation.", "charter"}
})
berth("charter", "'On the first return, four places for the night list at the posted fare.' You keep asking who was first off my ship. I kept the other door. Take it to Leth at the Capitol.")

local evidence = {
	ten_public = {"The agenda names the clerk who chose the exhibits. At ten Jann's at work. His chair holds a blank pay slip.",
		"Ask Leth for the back of the wage sheet.", "Count his absence as consent."},
	ten_deal = {"The pilots paid for a relief worker. Jann has one hour here on wages. He lays down two shift lists.",
		"Count the people leaving work first.", "Count those hiring on."},
	circuit_public = {"Viro finds the indexed call under Bessa's flight. The record shows a full ship coming into Hanna.",
		"Get the return leg. Read only the fare totals.", "Read the arriving passengers' names."},
	circuit_deal = {"Viro tries the flight number. No speaker index, as agreed. Somebody at Nayli is rustling a piece of paper.",
		"Keep the line open. Match the till marks.", "Have Viro restore the index."},
	reader_public = {"Meda finishes the question about arrivals. She's already reaching for the next card. Only the reader can interrupt.",
		"Show Meda both orders, side by side.", "Have Bessa interrupt."},
	reader_deal = {"Meda reads Bessa's card. There is a second question in tiny writing on the back.",
		"Invoke the right to an unedited follow-up.", "Ask Meda to summarize the rest."}
}
for key, row in pairs(evidence) do
	local yes, no = {row[2], "prove"}, {row[3], "miss"}
	local reverse = key == "ten_public" or key == "circuit_deal" or key == "reader_public"
	berth(key, row[1], reverse and {no, yes} or {yes, no})
end
berth("proof", "Four deductions.", {{"Take the counterfoil to the night porter.", "porter"}})
berth("porter", "Kesh Varo is in spaceport arrivals. His crew finishes tomorrow morning. Both applications only count what comes into Hanna.")
berth("stubs", "Nobody's asked me for these in years. Four corners, one for each of us. Mind the tear in that last one.", {
	{"Fit them to yesterday's counterfoil.", "fares"}
})
berth("fares", "Perfect fit. They took the money out of yesterday's wages. The ships arrive at 08:20 and 09:20. Both turn around in twenty minutes. Which offer do I take?", {
	{"09:40. Next scheduled passenger return.", "late"},
	{"08:40. Posted fare, credit all four deductions.", "accept"},
	{"08:40. Four places with an express supplement.", "premium"}
})
berth("late", "A ship's already left at 08:40. Read me that word before 'return' again.", {{"Let me look again.", "fares"}})
berth("premium", "Here's your invoice. Here's my pay slip. Which of these would you like me to pay again?", {{"Let me look again.", "fares"}})
berth("accept", "Both captains signed. Whoever lands first takes us home. Four fixed seats, no need to give up a bay on the way in. Jann's got the berth board outside.")

berth("board", "Jann's berth board.", {
	{"Put the other captain first.", "switch"}, {"Exchange a passenger group for a flower rack.", "people"},
	{"Undo the exchange.", "clear"}, {"What does the delay cost?", "cost"}, {"How do the bays work?", "explain"}
})
berth("explain", "Two fixed bays and one convertible bay apiece. Four people fit in the space of a rack. Trade one for one, or leave both ships whole. Try each captain first and one exchange. You can undo it.", {{"Return to the board.", "board"}})
berth("people", "Which group of four moves to Oran's ship? The corresponding rack will fly with Bessa. This replaces any earlier trade.", {
	{"Harbor riggers", "group_1"}, {"Guild candidates", "group_2"}, {"Wedding quartet", "group_3"}, {"Cancel.", "board"}
})
berth("racks", "Which rack moves to Bessa's ship?", {
	{"Smallholders' whites", "rack_4"}, {"Guild buttonholes", "rack_5"}, {"Wedding garlands", "rack_6"}, {"Cancel.", "board"}
})
berth("cost", "Three late arrivals. Name one cost for the record.", {{"Change the manifest.", "board"}})
berth("loss", "Jann's note.", {{"Send this proposal to Leth.", "file"}, {"Read the other losses.", "cost"}, {"Revise the board.", "board"}})
berth("file", "The proposal's at the Capitol. Talk to Leth. Ask each captain to make the other's case before you sign. Della can tell you about the two wedding bookings.")
berth("case", "Leth reads the draft.", {
	{"Find for Bessa on continuous service.", "continuity"}, {"Find for Oran on paid succession.", "succession"},
	{"Bessa, make Oran's case.", "for_oran"}, {"Oran, make Bessa's case.", "for_bessa"}, {"Return it to Jann for revision.", "redraw"}
})
berth("for_oran", "Bessa: When our purser went home with four seats instead of a wage, we waved goodbye. Oran's lot made good every other payslip. We didn't.", {{"Back to the finding.", "case"}})
berth("for_bessa", "Oran: Dead of winter, I had one crate and no reason to launch. She took my mother to Hanna every morning. Didn't once ask if the crate was going too.", {{"Back to the finding.", "case"}})
berth("redraw", "I'll hold the docket open. Go back to Jann on the spaceport approach and bring me a new manifest.")
berth("order", "Terms for the season.", {
	{"Bind these loads and read the entire order.", "confirm"}, {"Reconsider the finding.", "case"}, {"Change the loads with Jann.", "redraw"}
})
berth("confirm", "The seasonal order.", {
	{"Check the terms.", "order"}, {"Sign for the season. This is final.", "sign"}, {"Go back to the finding.", "case"},
	{"Send it back to Jann.", "redraw"}, {"Keep it unsigned.", "later"}
})
berth("sign", "Signed by both captains.")
berth("petition", "Della connects the late list.", {{"Read the signed order.", "copy"}})
berth("record", "The first question.", {
	{"Hear somebody else.", "petition"}, {"Give this party the first petition. Final.", "send"}
})
berth("send", "Leth has the petition. Check the 08:40 departure slip with Aunt Talla in arrivals.")
berth("slip", "The night crew hands over four corners. The slip says 08:40 to Nayli. Whose signature should I see?", {
	{"Bessa Rul", "check_bessa"}, {"Oran Liss", "check_oran"}, {"Read the signed order.", "copy"}
})
berth("galley", "Four corners back in the book. Four people home. The clerk finally closed the Good Morning's entry. Window or aisle?", {
	{"I thought all four places were taken.", "chair"}
})
berth("chair", "They are. This is the one I kept in the galley. / Della: She's going to charge you rent. / Talla: Only if you put it in a public building.", {
	{"Accept Seat Five from the Good Morning.", "award"}
})
berth("full", "The chair's yours. Make some room and come back for it.")
berth("award", "That's five seats accounted for. Close the door on your way out.")
berth("help", "The open docket.", {{"Mark my next stop.", "mark"}, {"Withdraw from the berth hearing...", "withdraw"}, {"Later.", "later"}})
berth("sealed", "The signed docket.", {{"Read back the order.", "copy"}, {"Mark my next stop.", "mark"}, {"Later.", "later"}})
berth("mark", "It's on your datapad.")
berth("withdraw", "That clears this claim and your draft. The first hearing stands. Begin again with Jann if you change your mind.", {
	{"Withdraw from The Ship in the Waiting Room.", "leave"}, {"Keep my place.", "later"}
})
berth("leave", "Jann will keep the two original claims.")
berth("done", "The second hearing is closed.", {{"Read the signed order.", "copy"}, {"Who has the next question?", "next"}, {"Later.", "later"}})
berth("copy", "The signed order.")
berth("next", "The first petition.")
for _, id in ipairs({"honest", "delegates", "receipt", "prove", "miss", "switch", "clear", "continuity", "succession",
		"check_bessa", "check_oran", "group_1", "group_2", "group_3", "rack_4", "rack_5", "rack_6"}) do
	berth(id, "A moment, please.")
end
for i = 1, 6 do
	berth("note_" .. i, "Jann notes the loss.")
	berth("call_" .. i, "Della opens the line.")
end

-- With the City's Compliments. The three eligible slips and the parties
-- with the largest bill are added only to the individual player's screen.
local function claim(id, text, options)
	for _, pair in ipairs(options or {}) do pair[2] = "claims_" .. pair[2] end
	page("claims_" .. id, text, options)
end

claim("later", "I'll keep your place.")
claim("start", "The third hearing.", {
	{"[With the City's Compliments] Call my first witness.", "petition"},
	{"Read back the berth order.", "old"}, {"Who did I put first?", "next"}, {"Later.", "later"}
})
claim("old", "The signed landing order.")
claim("next", "The first petition.")
claim("recover", "The copies disagree.", {
	{"Compare the signed flight order and the clerk's copies.", "compare"}, {"Leave the file open.", "later"}
})
claim("compare", "The clerk's comparison.", {
	{"Use this verified copy for the hearing.", "adopt"}, {"Keep the file open.", "later"}
})
claim("missing", "I can't reconcile the signed copies. I'll hold the case here. The first two hearings stand. Ask me to check again once the earlier record is restored.")
claim("petition", "The first question.", {
	{"Read both statements before you close the list.", "both"},
	{"I gave them the floor. I didn't promise a larger award.", "explain"}
})
claim("ten_public", "Ten - published order. Jann is at the hiring whistle. The published agenda names the clerk who copied only the face of his pay packet.", {
	{"Call for Jann in the gallery.", "miss"},
	{"Ask the named clerk for the envelope.", "prove"}
})
claim("ten_deal", "Ten - paid relief. Jann's relief worker has signed on. You have one paid hour with him. He is holding an unopened duplicate.", {
	{"Ask him to pass up the packet.", "prove"},
	{"Use the hour to read out every name.", "miss"}
})
claim("circuit_public", "Circuit - published order. Viro has indexed the call against Bessa's flight. The file includes the other passengers' names.", {
	{"Show only the payment stub on the line.", "prove"},
	{"Read the whole passenger file into the minutes.", "miss"}
})
claim("circuit_deal", "Circuit - no index. Viro tries the flight number. The search field is empty, as agreed. The Nayli cashier is still on the line.", {
	{"Ask Viro to rebuild the index.", "miss"},
	{"Match the two torn halves by the till mark.", "prove"}
})
claim("reader_public", "Reader - published order. Meda is putting down the first card. She alone may ask another question. The seal and payment mark use different inks.", {
	{"Ask the petitioner to interrupt.", "miss"},
	{"Put the two marks under Meda's spectacles.", "prove"}
})
claim("reader_deal", "Reader - written follow-up. Meda reads the front of the card. Bessa has written 'Whose account got smaller?' on the back.", {
	{"Invoke the guarantee of an unedited follow-up.", "prove"},
	{"Let the clerk summarize the reverse.", "miss"}
})
claim("proof", "The original payment slip.", {{"Take the slip to Viro's desk lamp.", "carry"}})
claim("carry", "Look across the Capitol lobby. Viro's is the desk with the light still on.")
claim("light", "Viro holds the slip against his lamp. 'With the compliments of Hanna City.' The seal is still wet. Under it, a small boat beside a debit dated yesterday. The city opened its relief account this morning. Which mark paid the advance?", {
	{"The city seal.", "seal_wrong"}, {"The boat beside the debit.", "boat"}
})
claim("boat", "That's Cala Nor's excursion line. The city authorized the greeting. Ask Cala beside Bessa who authorized the payment.")

claim("files", "Three payment slips.", {{"I'll come back.", "later"}})
claim("slip", "Which document belongs on this claim?", {{"Leave this slip open. Check another.", "files"}})
claim("total", "The three claims.", {
	{"Check the wedding bookings.", "wedding"}, {"And the guild?", "guild"},
	{"Take the packet to Jann.", "packet"}
})
claim("packet", "Jann Tovel's outside on the spaceport approach. Someone's sent him a remarkably tidy bill.")
claim("seller", "Who sold this booking?", {
	{"Bessa's passenger cooperative.", "pilot"}, {"Oran's freight desk.", "grower"}
})
claim("trace", "Check the transfer.", {{"Both ships kept their original loads.", "whole"}})
claim("garden_note", "My foreman says the last person to touch a crate pays for the dent. We've had a crate on the quay since spring. Ask Meda at the Guild Garden what the public offer costs.")
claim("garden", "See this drawing? A covered queue at arrivals. See the account number? The same one on the port's offer. If we pay from here, those people wait in the rain.", {
	{"Would you still ask for the freight berth?", "ask"}, {"Take the estimate to Leth.", "estimate"}
})
claim("estimate", "Take it to Leth at the Capitol. The port and both lines have agreed to honor her finding. Make sure she reads the last line.")

local function seals()
	return {
		{"City - the port moved the timetable.", "city"},
		{"First call - the early carrier benefits.", "priority"},
		{"Booking - each seller made a promise.", "booking"},
		{"Remind me what each account funds.", "funds"}
	}
end
claim("seals", "First seal.", seals())
local second = seals()
table.insert(second, {"Lift both seals.", "seals"})
claim("second", "Second seal.", second)
claim("amounts", "The provisional account.", {
	{"Read each charge.", "split"}, {"Lift both seals.", "seals"}
})
claim("objection", "The largest charge.", {{"Try another finding.", "seals"}})
claim("clause", "Viro reads the last line.", {
	{"Set a rate for the season.", "rate"}, {"Settle this morning only.", "review"},
	{"Read the figures again.", "amounts"}, {"Try another finding.", "seals"}
})
claim("future", "The next loss.", {
	{"Try the other wording.", "clause"}, {"Read the final copy aloud.", "confirm"}, {"Change the finding.", "seals"}
})
claim("confirm", "The final copy.", {
	{"Change the clause.", "clause"}, {"Change the seals.", "seals"},
	{"Sign the final copy. This is binding.", "sign"}, {"Leave it unsigned.", "later"}
})
claim("signed", "The opening petitioner has the last word.", {
	{"Hear the petitioner's reply.", "reply"}, {"Read the signed amounts.", "bill"}
})
claim("reply", "The third sitting is closed.", {{"Take the thank-you note to Nim.", "note"}})
claim("note", "That's the last of the three. I've struck the temporary rule from the next agenda. Nim's at the Guild Theater with my copy of the note.")
claim("theater", "They lent me Viro's lamp. Now I can see the jokes he wrote on the back of my script. Spectacles on. 'At nine I called for objections from the first shuttle.'", {
	{"Wait for the rest.", "joke"}, {"What was your old closing line?", "old_joke"}
})
claim("joke", "A voice from the seats.", {{"You missed your line.", "lamp"}})
claim("lamp", "I was fairly sure somebody would. I gave Viro his lamp back. Would you like the one we made for the stage?", {
	{"Accept the Clerk's Lamp.", "award"}
})
claim("full", "The lamp is yours. Make some room and come back to the theater.")
claim("award", "Try holding the next thank-you note up to it.")
claim("help", "The third hearing.", {
	{"Mark my next stop.", "mark"}, {"Withdraw my draft...", "withdraw"}, {"Later.", "later"}
})
claim("withdraw", "I'll clear your claims notes. The signed landing order and your petitioner stay on file.", {
	{"Withdraw from With the City's Compliments.", "leave"}, {"Keep my place.", "later"}
})
claim("leave", "The earlier orders stand. Ask Leth to open the third hearing again when you're ready.")
claim("sealed", "Your signed copy.", {{"Read the signed amounts.", "bill"}, {"Mark my next stop.", "mark"}, {"Later.", "later"}})
claim("mark", "It's on your datapad.")
claim("done", "The account is settled.", {
	{"Read the final finding.", "bill"}, {"Read the earlier berth order.", "old"},
	{"Who opened the hearing?", "next"}, {"Later.", "later"}
})
claim("bill", "The signed account.")
for _, id in ipairs({"adopt", "both", "explain", "prove", "miss", "seal_wrong", "right", "wrong", "wedding", "guild",
		"pilot", "grower", "whole", "ask", "city", "priority", "booking", "funds", "split", "rate", "review",
		"sign", "old_joke", "guest1", "guest2", "guest3"}) do
	claim(id, "One moment, please.")
end
for n = 1, 6 do
	claim("take" .. n, "Della opens the line.")
	claim("moved" .. n, "Jann checks the original stamp.")
end

-- In the Order Received. The handler supplies case-specific options on
-- private clones, including the six open tickets and their receipt links.
local function desk(id)
	page("desk_" .. id, "Della checks the ticket.", {{"I'll come back.", "desk_later"}})
end
for _, id in ipairs({"start", "queue", "log", "terms", "rule", "object", "favor", "file", "withdraw", "plant"}) do
	desk(id)
end
for i = 1, 6 do
	for _, prefix in ipairs({"brief", "read", "visit"}) do desk(prefix .. i) end
	for _, prefix in ipairs({"take", "file"}) do page("desk_" .. prefix .. i, "One moment.") end
end
for _, id in ipairs({"mark", "resume", "rate", "review", "trap", "favor1", "favor2", "revise", "collect", "lead"}) do
	page("desk_" .. id, "One moment.")
end
page("desk_hold", "These copies don't agree. Ask Leth to check the signed finding in the Capitol. I'll keep your place.")
page("desk_later", "Your number stays on the sheet.")
page("desk_taken", "I've marked your witness.")
page("desk_proof", "Take the evidence to Della in the ticket room.")
page("desk_leave", "Back in the tray. Your previous receipts stand.")
page("desk_filed", "Filed. Here's your copy.")
page("desk_full", "I'll keep the cutting in the window. Come back when you have room for it.")
page("desk_collected", "Mind the leaves on the way out. They like the light.")

addConversationTemplate("chandrila_no_objection", story)
