local template = ConvoTemplate:new {
	initialScreen = "", templateType = "Lua", luaClassHandler = "IsbHourHandler", screens = {}
}
local function line(id, text, replies)
	template:addScreen(ConvoScreen:new {
		id = id, leftDialog = "", customDialogText = text,
		stopConversation = replies and "false" or "true", options = replies or {}
	})
end

line("restricted", "You'll have to excuse me. I'm rather occupied.")
line("welcome", "I was beginning to wonder if my correspondence had gone astray.", {
	{"Reporting as requested, Captain. Here is your summons.", "report"},
	{"I'll return shortly.", "later"},
})
line("report", "I have read your file. Rather a considerable amount of it concerns your ability to resolve difficulties through the application of overwhelming force.", {
	{"Is that a problem, Captain?", "suitability"},
	{"What have you got for me?", "terms"},
	{"This will have to wait.", "later"},
})
line("suitability", "That depends entirely upon whether you consider it your only qualification. I have an hour missing from a freight manifest. I'd be interested to see what you propose to do about it.", {
	{"Under whose authority would I be working?", "terms"},
})
line("terms", "Mine. A field commission as a lieutenant of the Imperial Security Bureau. Your military standing remains precisely as it was. There is a uniform and an identification cylinder for you here.", {
	{"I accept the commission.", "commission"}, {"I need time to consider it.", "later"},
})
line("later", "Very well. You know where to find me.")
line("full", "You will need room for five articles of issue. Make space in your inventory and report back to me.")
line("retry", "Stores has held up part of your issue. Speak to me again to collect the remaining articles.")
line("commission", "Welcome to Investigations, Lieutenant. The Kestrel arrived at Berth Twelve at 05:47. Customs released the berth at six. At 06:38 a tug pilot photographed the ship still alongside. An hour has gone missing. I should very much like it back.", {
	{"Where do I begin?", "brief"},
})
line("brief", "Corporal, put the caf down. The Lieutenant will need yesterday's manifests.", {
	{"Yes, Captain.", "orders"},
})
line("orders", "Speak to Corporal Meero here in Sector Briefing. She has the file.")
line("working", "If you require the file, see Corporal Meero. If you have a conclusion, I should like to know what supports it.")
line("caf", "Lieutenant. Your caf. Oh, forgive me. You're here for the manifests.", {
	{"I understand you've found a discrepancy.", "discrepancy"},
	{"Take me through the file, Corporal.", "file"},
})
line("discrepancy", "Several. I wasn't given the opportunity to elaborate. The clerk has initialled both copies. One of them has a hole in it where the departure time should be.", {
	{"Where can I compare them?", "file"},
})
line("file", "The registry terminal in Records. Then the tug image in Analysis, next door. I've arranged clearance to examine the feed in the Control Center upstairs. Watch the man with the cap.")
line("desk", "Records, Analysis, then the Control Center. The footage came from the port. I kept the copy they sent us, including the faults.")
line("customs", "The Kestrel? We signed for forty-six drums. We opened every sixth one and checked every seal. You're welcome to count them again.", {
	{"You released an occupied berth. Why?", "clerk"},
	{"Who took the photograph?", "clearance"},
})
line("clerk", "I released the freight at six. Traffic copied that time into the berth ledger. They wanted the morning clearances in before the shift report.", {
	{"I need the name of the tug pilot.", "clearance"},
})
line("clearance", "Nera Dall, Tug Nineteen. She filed a claim for an hour's idle time. They turned her down. Try the bar in the Jubilee Room, west of here.")
line("tug", "Another white coat. If the port thinks I'm paying for that extra hour on the coupling, it can have the tug back.", {
	{"Your image shows the Kestrel. What kept you there?", "steps"},
	{"What would prove you were still alongside?", "coupling"},
})
line("steps", "A passenger bridge. You can't pull a ship away while that's attached. Funny thing for a lighter hauling drums. I saw somebody in a grey work coat go up the steps.", {
	{"Where does the bridge record its passengers?", "coupling"},
})
line("coupling", "Service register at Berth Twelve, down by the south courier berth. Those steps count every pair of feet. That's how they bill for cleaning. If they believe that machine, they owe me an hour.")
line("debrief", "Well, Lieutenant? What did the Kestrel take away from this planet?", {
	{"Contraband. Customs only opened every sixth drum.", "cargo"},
	{"Six passengers. The bridge recorded six boardings and no returns.", "proof"},
	{"The inspector falsified the recording.", "accuse"},
})
line("cargo", "An excellent description of an opportunity. You haven't established that anyone took it. What can you prove?", {
	{"Let's return to the evidence.", "debrief"},
})
line("accuse", "You've established that the recording was altered. You have yet to establish by whom. What passed across that bridge?", {
	{"Let's return to the evidence.", "debrief"},
})
line("proof", "Six. And each receipt carries the same employer code. LiMerge Power. Who first drew your attention to the recording?", {
	{"Corporal Meero did, sir. She had already isolated the repetition.", "credit"},
	{"I reviewed the recording myself, sir.", "alone"},
})
line("credit", "Meero? The Corporal who brings the caf? Extraordinary. Leave the file. I shall have her pull the LiMerge personnel registers.")
line("alone", "Then I shall look forward to the same attention to detail when the LiMerge personnel registers arrive. Leave the file.")

line("thanks", "The Captain asked me to bring my notes. He has never asked me for those before. Thank you, Lieutenant.")
line("noted", "I've filed your report, Lieutenant. I retained my original annotations, of course.")

-- Act I, Persons No Longer Employed.
line("closed", "Ah, Lieutenant. The personnel registers have arrived. A most satisfactory account of six people who could not possibly have been aboard the Kestrel.", {
	{"What does LiMerge say happened to them?", "returns"},
	{"I'll come back for the file, sir.", "later"},
})
line("returns", "Four are dead. One is serving a sentence. The sixth has been drawing an Imperial pension for three years. All six were senior technical specialists.", {
	{"You think the port used their names?", "names"},
	{"I'll start with the release index in the Works.", "takeCase"},
	{"I need a moment before I take the case.", "later"},
})
line("names", "If I wanted six names I should take the first six in the directory. Why go to the trouble of finding six engineers? Establish who went looking for them.", {
	{"I'll take the case.", "takeCase"},
})
line("takeCase", "Shift Dispatch, in the Foundry. Compare the bridge receipts against the LiMerge release index. And Lieutenant, do try to come back with someone who remembers meeting the deceased.")
line("pursue", "Whoever booked that passage had access to a very particular list. Find me a copy of the terms they offered.")
line("freightDesk", "Six tool cases? I signed for the lot. If you've come about the missing spanner, I put it down as wear.", {
	{"Which of the six came to collect?", "cases"},
	{"The signatures are all yours, Ralo.", "receipts"},
})
line("receipts", "One signature saves six men half a shift standing here. Saved me the trouble of explaining why a dead man wanted his tools, too.", {
	{"Which dead man?", "cases"},
})
line("cases", "Teral Voss. I'd know those hands anywhere. He taught me to splice a feed by touch. Kehl and Dena came in later. Each thought they were the only one going.", {
	{"Who could have put that crew together?", "freightLead"},
})
line("freightLead", "Mara Vennick used to keep the call sheets. She's in the tenants' common room at LiMerge Residential Tower. Don't tell her I signed for the cases.")
line("personnelDesk", "Forty years I spent putting names in boxes. When the mill shut, they gave me a box for my things. What would you like to know?", {
	{"What do these six names mean to you?", "crew"},
	{"Who bought the LiMerge files?", "files"},
})
line("crew", "The old relief rota. Those six could bring a district back up after a blackout. The man who made that list used to keep a spare copy in his boot.", {
	{"Where do I find him?", "files"},
})
line("files", "Orlan Dask. According to the office he died two years ago. I made out the certificate. Last week somebody sent it back to me with a correction in his handwriting.", {
	{"Who carried it back?", "personnelLead"},
})
line("personnelLead", "Vesk Dorrin. A Copper Jack. He buys records by the kilo and sells them by the name. He does his business in the Last Shift cantina.")
line("sale", "You people usually buy in bulk. Whose name would you like?", {
	{"Orlan Dask. I have his death certificate.", "certificate"},
	{"The Copper Jacks are selling Imperial records?", "trade"},
})
line("trade", "Company paper. The Empire threw it away. If you'd like to dispute ownership, I'll have to show you my receipts.", {
	{"Start with the one for Orlan Dask.", "certificate"},
})
line("certificate", "Dask paid for a correction. They had him down as dying on shift. His wife would've been entitled to compensation, so the company changed it to the day before.", {
	{"You can explain that to the widow, or tell me where he lives.", "saleLead"},
})
line("saleLead", "Old Company Housing. Take the condemned gallery entrance. He's in the flat off the gallery, the one they insist is vacant. Tell him he still owes me for the ink.")
line("deadMan", "If that's another form about the accident, put it under the door. I find it easier to deal with the company if we maintain the fiction.", {
	{"Vennick says you wrote the relief rota.", "offer"},
	{"Why stay dead?", "widow"},
})
line("widow", "My wife gets a room and a heating allowance. If I walk into Personnel tomorrow, they'll want two years of both back by the end of the week.", {
	{"Did someone offer to get you out?", "offer"},
})
line("offer", "Offworld work. Quarters ready. Separate passage for our families. No forwarding address for the census office. I said no. My wife can't travel. The other six were approached one at a time.", {
	{"How do you know they received the same offer?", "copies"},
})
line("copies", "Voss brought his round. Same spelling mistake in 'dependents'. I kept the lower half. The Jacks took the rest when they cleared my locker. That's the half with the seal.", {
	{"Where do they take the paper?", "daskLead"},
})
line("daskLead", "Receiver Offices in Breaker's Yard. Rear ledger room, lot seventeen. Touch that register and they'll send a collector and a salvage droid to wipe it. Get them off it, then pull the copy. Leave my wife out of your report.")
line("lateShift", "I put your copy on top, Lieutenant. The Captain said I was to be given a desk for this. They haven't found one, so I've borrowed his.", {
	{"Your shift ended hours ago. What have you got?", "histories"},
})
line("carbonCopy", "Your copy, Lieutenant. I've numbered the pages this time. If any of my notes find their way into a report, you'll know precisely which ones.", {
	{"You're still here, Corporal?", "histories"},
})
line("histories", "The employment histories of all six passengers. Separate departments, separate retirement dates. But when the power failed, all six reported to the same switching station.", {
	{"Did the Captain request this?", "requested"},
})
line("requested", "No, Lieutenant.", {{"Then why did you do it?", "ought"}})
line("ought", "Because someone ought to have.", {{"Compare the seal on this agreement with your files.", "compareFiles"}})
line("compareFiles", "Civil Supply. The Republic dissolved that department five years ago. Look at the clearing stamp below it. Coronet accepted the warrant on the morning they sailed. The Captain ought to see this.")
line("seeCaptain", "The agreement and the service histories are together in your file. Captain Partagaz is waiting.")
line("warrant", "A retired engineer, a partial agreement and a great many irregularities. What, precisely, is still in operation?", {
	{"LiMerge Power. The six were its employees.", "oldEmployer"},
	{"A Republic warrant still clears through Coronet.", "finding"},
	{"An organized rebellion recruited a technical cell.", "overreach"},
})
line("oldEmployer", "Once. My first employer was a school. I doubt the headmaster had a hand in my present appointment.", {{"Let me put that more accurately.", "warrant"}})
line("overreach", "An ambitious conclusion. We have a passage agreement. Find the organization first. We can consider its politics when we know who pays the rent.", {{"The clearing stamp, then.", "finding"}})
line("finding", "Exactly. Someone has persuaded an Imperial office to honour the signature of a department abolished five years ago. Your source in Company Rows, Lieutenant. Shall I enter his name?", {
	{"Orlan Dask, retired engineer. Put him on the record.", "nameWitness"},
	{"File him as a confidential source. The stamp stands on its own.", "sealWitness"},
})
line("nameWitness", "Dask. Very well. Have the Corporal cross-reference his file. As for Coronet, I should like to know who is settling those accounts.")
line("sealWitness", "You assume responsibility for his reliability, then. Very well. We shall begin with the clearing office in Coronet.")
line("coronetPending", "Coronet has replied, Lieutenant. They assure me that the account is in excellent standing. I had asked them why it existed.", {
	{"Perhaps I should ask in person.", "takeContinuity"},
	{"I need a little time first.", "later"},
})
line("takeContinuity", "Neris Pell signed the advice. You'll find her in the Capitol in Coronet, on Corellia. Take warrant 71-C. Ask her a question she can answer. Who paid for the six seats?")
line("tracePayments", "If you have trouble with the name of a department, follow its expenses. Someone will have kept a receipt.")
line("crossIndex", "Six names, Lieutenant. I've started a second drawer.")

-- A Matter of Continuity
line("clearanceDesk", "If it's a correction to a sailing time, you'll need Port Customs. If it's a refund, I'm afraid you've missed the sailing.", {
	{"Six fares on the Kestrel. Who paid?", "paidBy"},
})
line("paidBy", "Ossik Contracts, out of Dearic. I clear a batch for them every morning. There was a hold once, when the seals changed. It lasted until lunch.", {
	{"The Republic department that issued this warrant was dissolved.", "stillValid"},
})
line("stillValid", "Yes. I sent the form for cancellation to the issuing department. You can imagine how much luck I had getting it signed.", {
	{"Show me the last settlement you cleared.", "inspectSettlement"},
})
line("inspectSettlement", "Use the clearing terminal beside me. First fare's a man called Voss. His children went on a different ship. That's why there are two entries.")

line("emptyShift", "If you're after work you'll have to leave a name. We haven't taken anyone on in three years.", {
	{"You're paying for a mill fitter. I'd like to see him.", "fitter"},
})
line("fitter", "You'll have a job. The mill went for scrap. They left me the bell. Every shift I get a sheet of hours, all zeroes, and a list of things to buy.", {
	{"What did you buy for fitter eighty-three?", "cot"},
})
line("cot", "A cot. Then a longer cot. The girl had grown since they measured her. Somewhere there's a little girl sleeping with her feet inside the bed because I put a mill fitter on nights.", {
	{"Who sends the purchasing instructions?", "inspectBooks"},
})
line("inspectBooks", "A circular from Theed. Ilyne Var at the palace keeps the old copies. Take the duplicate from my day book here. Leave the top sheet. I'll need it at the end of the shift.")

line("palaceArchive", "Civil Supply? Third cabinet from the window. When they took away our Republic seal, they left the cabinet. It wouldn't fit through the door.", {
	{"Why did a wartime office buy beds for a mill that no longer exists?", "separateSailings"},
})
line("separateSailings", "We lost three power crews in one evacuation. After that we sent the engineers ahead. The families followed on whatever would fly. By then the crews often had different employers.", {
	{"How did a child find her father?", "inspectCharter"},
})
line("inspectCharter", "We gave her a number small enough to write inside a shoe. It's on every copy. Look at the return attached to the circular on my terminal. That one came in this morning.")

line("listedSource", "Lieutenant. Your requisition on Orlan Dask was quite in order. The others arrived under the same commission. Our messenger brought them to a corporal.", {
	{"What others, Lieutenant Talvik?", "hearComplaint"},
})
line("sealedSource", "Lieutenant. I left your confidential source sealed, as instructed. I should like to know why a corporal is collecting restricted files under your commission.", {
	{"Which corporal, Lieutenant Talvik?", "hearComplaint"},
})
line("hearComplaint", "Meero. She entered your service number on the requisitions and her own name on the receipts. Admirably legible. If she had your authority, I'll need it in writing. She's back in Sector Briefing.")
line("nameGiven", "Lieutenant. You put my name in the report about the tug. I thought you might like to see what else I could do.", {
	{"You put mine on a restricted requisition.", "authority"},
})
line("nameTaken", "Your comparison is ready, Lieutenant. I've left the space for the analyst's name blank this time.", {
	{"You had no difficulty filling in my service number.", "authority"},
})
line("authority", "My request sat in the tray for nine days. Yours came back before the caf was ready. I signed for every file myself. If I return them now, we'll have to start again tomorrow.", {
	{"Return them. I'm entering a reprimand for using my commission.", "rebukeMeero"},
	{"Give me the requisitions. I'll sign for what you've already drawn.", "signRequests"},
	{"Keep going, Corporal. This conversation stays between us.", "betweenUs"},
})
line("rebukeMeero", "Yes, Lieutenant. I'll attach the reprimand to my copy. Your three civil records are on the register in Records. You can finish the comparison there.")
line("signRequests", "If you'll date it today, please. There. Now it says exactly when you gave permission. I've queued the comparison on the register in Records.")
line("betweenUs", "Understood. Talvik will get his receipts. I'll keep my own account of our conversation. The comparison is waiting at the register in Records.")
line("stoodDown", "The files went back with the messenger. I retained your instructions.")
line("onFile", "Talvik has the signed originals. I have the carbons.")
line("offRecord", "No, Lieutenant. I haven't told Talvik what you said.")
line("receipt", "I've filed your written authority with the requisitions. The register is here beside me.")
line("noReceipt", "Your commission remains on the requests. I have no signed authorization to attach. The register is here beside me.")

line("scope", "Six missing engineers. You appear to have brought me a considerable quantity of relatives. What am I looking at?", {
	{"A contractor drawing hundreds of fictitious salaries.", "falsePayroll"},
	{"A list of seven hundred and ninety-nine fugitives.", "falseCount"},
	{"A wartime evacuation service still moving entire households.", "continuityReport"},
})
line("falsePayroll", "How much did the fitter draw in wages? Quite. The expense was real. The job was fictitious.", {{"Let me try that again.", "scope"}})
line("falseCount", "The younger child required a longer cot. I'm reluctant to attribute a political motive to the growth of her legs.", {{"What we can establish is this.", "scope"}})
line("continuityReport", "Three hundred and twelve specialists. Four hundred and eighty-seven dependents. And the Empire has been paying to put them up. I'd like a word with whoever is still submitting those returns from an abandoned facility on Talus.")
-- The Unaccounted
line("talusPending", "Our surveyor has found his plans. He was paid by the room. Annex Three, just east of Dearic. One room, no occupants. A most unenterprising man.", {
	{"Who signed the lodging returns?", "signature"},
	{"I'll come back for the plans.", "later"},
})
line("signature", "Edrin Vale. Administrator, Civil Supply. His office sent a remarkably courteous reply to our inquiry. They included instructions for getting there from the starport.", {
	{"He's expecting us?", "expected"},
})
line("expected", "He's expecting a delivery of blankets. You are to take Vale into custody and secure the original movement records. Lieutenant Senn will receive them outside. Bring me his receipt.", {
	{"I'll take the assignment.", "acceptAnnex"},
	{"I need time to prepare.", "later"},
})
line("acceptAnnex", "The entrance faces west, beyond Dearic's east wall. Follow the passage down to Intake. Compare the survey with the duty terminal. The old security detail may still be on the premises.")
line("annexOrders", "I require the administrator, the original files and a signed receipt for both. Senn has his own instructions concerning the residents.")

line("watchOfficer", "That's far enough. Sergeant Lerr, Republic Judicial Department. You can have a good laugh at the title once we've settled who's coming through that door.", {
	{"The Republic is gone, Sergeant.", "oldWatch"},
	{"I read the watch orders. I'll sign for the families together.", "guarantee"},
	{"Stand aside. I'll take this floor by force if I have to.", "pressWatch"},
})
line("oldWatch", "They sent us a discharge for every officer on this watch. They never sent anyone to relieve us. I still have thirty-four people on the other side of that door.", {
	{"I'll put my name to the household rule. Keep the children with their families.", "guarantee"},
	{"Then this is the end of your watch. Clear the floor.", "pressWatch"},
})
line("guarantee", "Sign here. All right, watch, let the officer pass. Otta Kel has the rooming list. Go west past me, then turn north into the barracks. I suggest you tell her what you've just signed.")
line("pressWatch", "Watch, hold the registry! Get everyone back into quarters!")
line("watchRetry", "The duty line went dead. Give me a moment and speak to me again.")
line("watchYield", "Enough. I'll stand down. Go west past me, then north through the barracks door. Otta Kel is inside. You can count them yourself.")
line("keptTogether", "Jessa sent your undertaking through. I had to read it twice. You've signed where the second parent usually signs.", {
	{"Where is Administrator Vale?", "lastBed"},
})
line("heardWatch", "I heard the commotion out there. I've got twenty people hiding under beds and the rest of them pretending to sleep.", {
	{"I need to speak to Administrator Vale.", "lastBed"},
})
line("lastBed", "He's making up the last two beds. They told him at breakfast the transport wouldn't be here until tomorrow. He said he'd spent enough of his life being wrong about when people would arrive.", {
	{"Do you have a family here under folio B-417?", "forwarded"},
})
line("forwarded", "All I have is a receipt for a longer cot. We pass them on when a family leaves. You're the third person to come looking for that one.", {
	{"Tell me where I can find him.", "findVale"},
})
line("findVale", "Head south out of the barracks. Go straight across the registry and up the short ramp. His office is through the door. If he asks whether we've eaten, tell him yes.")

line("administrator", "You haven't brought the blankets. Would you mind leaving the door open? There's a woman coming to see me about a missing case.", {
	{"Edrin Vale, I have orders to take you into custody.", "ordersForVale"},
})
line("ordersForVale", "I see. Then please sit down. When I stand up too quickly I have to sit down again, and we'll both feel rather foolish.", {
	{"Your authority expired five years ago. Why did you carry on?", "fiveWinters"},
	{"Who gave you the names?", "referrals"},
})
line("fiveWinters", "The first morning after they closed us, a man came in with two boys and a stamped travel order. I sent them home. That evening one of the boys came back alone. I opened the office again.", {
	{"How did you decide whom to move?", "referrals"},
})
line("referrals", "We'd get a card. A trade, a household, a last day to travel. Sometimes all we had was the afternoon. I thought if I could get them out in time they'd be safe.", {
	{"Safe from whom?", "safeFrom"},
})
line("safeFrom", "I imagine that question is considerably easier to ask from your side of the desk. Are you taking the people in the next room as well?", {
	{"They're being transferred to Imperial care. You're under arrest.", "detainVale"},
})
line("detainVale", "Then you'll need my seal. Go north down the ramp from my office. The Central Records terminal is on your right, about eight meters past the foot of the ramp. Take the original cards. Leave Otta the rooming list. She has two more coming tonight.")
line("inCustody", "I've given your officer my name. Will someone see that the two late arrivals get a meal?")
line("standby", "I'll wait outside. The Captain wants the original seal intact. Bring me the central records when you've secured Vale.")
line("transferPledge", "Sergeant Lerr sent me a copy of your guarantee. I can carry the household numbers across to the transport manifest. You'll have to countersign.", {
	{"Countersigned. Take custody of Vale and the sealed roll. Keep each household together.", "transferVale"},
})
line("transferOrder", "My people have the barracks. Thirty-four present, two due. The transport manifest is ready for your signature.", {
	{"Take custody of Vale, the residents and the sealed records.", "transferVale"},
})
line("transferVale", "One prisoner, one sealed register, thirty-four residents in Imperial care. I've left two officers for the late arrivals. Here's your receipt. Give it to Captain Partagaz in Sector Briefing.")

line("bench", "That bench came from the mill. I was the one who bolted it down the first time.")
line("secondPortion", "They've put me down for two suppers. I told them he'd be late. I didn't tell them he wasn't coming.")
line("plate", "We keep two plates warm. Sometimes it's the only way they know we were expecting them.")
line("packed", "Everything with string round it goes on the next transport. The others haven't decided yet.")

line("accounting", "Senn's receipt. Thank you. Did you establish that Vale was selling passage?", {
	{"He was paid for hundreds of people. That's enough.", "expenseAgain"},
	{"No. He still believed he was getting those people out of danger.", "fear"},
})
line("expenseAgain", "Ossik was paid. The carrier was paid. I find no payment to Vale. Let's keep the man and his accounts separate.", {{"What we know about Vale, then.", "accounting"}})
line("fear", "From what, I wonder. A family can arrive at a public office in considerable distress. It's a little more unusual for the office to know when to expect them.", {
	{"Every referral gave him a last day to travel. The sender's name was cut away.", "annexReport"},
})
line("annexReport", "A deadline. How very useful. Leave the cards with Corporal Meero. She has spent the morning asking for a larger table. I believe the request can now be justified.")
-- An Unfortunate Coincidence
line("datesPending", "Corporal Meero asked for a second table. I informed her that the first was quite large enough. She replied that the first was for the people who left.", {
	{"Who's on the second table?", "emptyTable"},
	{"I'll come back when she's finished.", "later"},
})
line("emptyTable", "At present, a cup of caf. She wants the Bureau's appointments for the same period. I'd like you to find out what she expects to put opposite those names.", {
	{"I'll speak to her.", "takeDates"},
	{"I need a moment.", "later"},
})
line("takeDates", "She's here in Sector Briefing. Please ask her to put the cup somewhere else. Those are our only originals.")
line("datesWorking", "If the comparison fails, bring me that result as well. A good many hours are wasted here rediscovering things that don't work.")

line("sortingCards", "Could you ask the Captain about the other table? I think he believes I want it for myself.")
line("datesReturned", "Before you ask, Lieutenant, I returned every restricted file. I've worked from the cards you brought back. The next request will have to be yours.", {
	{"What am I requesting?", "sortingOrders"},
})
line("datesSigned", "I brought your written authority. It covers the earlier requisitions. I checked the wording twice before deciding to wait for you.", {
	{"What do you need this time?", "sortingOrders"},
})
line("datesPrivate", "I've kept our conversation to myself. I could have had the docket here an hour ago. This time I'd like you to see it before anyone knows what we're looking for.", {
	{"Show me what you've got.", "sortingOrders"},
})
line("sortingOrders", "The tickets are a mess if you sort them by destination. Put them in order of departure and you get little runs of empty days. Then three families leave in an afternoon.", {
	{"Isn't that when the freighter came in?", "threeShips"},
})
line("threeShips", "Three ships. Three different ports. I used to type up the lists of people who failed to appear for loyalty inquiries. I remember one of the names. I had to type it four times.", {
	{"I'll pull the appointment book.", "collectDocket"},
})
line("collectDocket", "Operations, on the main concourse. Use the Loyalty Inquiry Docket. Take the corrections as well. They usually throw those away.")
line("testChange", "The comparison terminal is in Analysis, across the concourse. One appointment was brought forward. If the booking stayed put, I owe the Captain his table back.")
line("correctedTicket", "Nine days. They brought the inquiry forward nine days, and the very next morning Vale brought the journey forward nine days. When did they print the notice?", {
	{"The day after the family left.", "wholeRoll"},
})
line("wholeRoll", "I ran the whole roll while you were in Analysis. Three hundred and twelve households. Every one was down for a loyalty inquiry. All seven hundred and ninety-nine people were covered, right down to the children.", {
	{"How long between the journey and the inquiry?", "leadTime"},
})
line("leadTime", "Sometimes days. Sometimes an hour. There was a man on the list whose door they knocked on while he was still getting his luggage off the tram at the other end.", {
	{"Leave both copies on the table. I'll report to the Captain.", "datesConfirmed"},
})
line("datesConfirmed", "One more thing, Lieutenant. Vale knew when to move them. We still don't know who told him.")
line("datesAcknowledged", "The Captain asked how I'd sorted them. He waited for the answer. I don't think he's ever done that before.")
line("datesCarbon", "I've filed your report, Lieutenant. I've kept the sheet with my calculations. I expect there'll be questions about the arithmetic.")

line("datesBrief", "An unfortunate coincidence. A household goes away and, shortly afterwards, an officer arrives to ask after its loyalties. What would you have me do with that?", {
	{"Charge Vale with stealing the inquiry lists.", "noThief"},
	{"The travel order changed when a confidential appointment changed.", "moveBoth"},
	{"Perhaps the families saw the public notices and left.", "printedLate"},
})
line("noThief", "You have established that Vale had a date. How he came by it is the question I am paying you to answer.", {{"There is something we can prove.", "datesBrief"}})
line("printedLate", "By all means. Find me a way of reading tomorrow's notices and you may have my office.", {{"The correction slip settles that.", "datesBrief"}})
line("moveBoth", "The family was gone before we printed the notice. Someone knew what this Bureau intended to do while we were still deciding who would do it. Who first put the two sets of dates together?", {
	{"Corporal Meero saw the pattern. I checked the amended booking.", "creditDates"},
	{"I made the comparison. The Corporal put the cards in order.", "claimDates"},
})
line("creditDates", "Corporal Meero. I'll see that her name appears on the finding. Your own contribution, I gather, was to take her seriously. I find that sufficiently rare to warrant recognition.", {
	{"What happens to the case?", "newCommission"},
})
line("claimDates", "Your comparison, then. I'll have the Corporal initial each sheet she prepared. It saves a great deal of embarrassment later if one knows precisely whose work one is reading.", {
	{"What happens to the case?", "newCommission"},
})
line("newCommission", "The case goes upstairs. So do you. I'm extending your field commission to Senior Lieutenant in the Bureau. Major Cerys Vaul will take the originals. One instruction before you go.", {
	{"Yes, Captain?", "leaveHerOut"},
})
line("leaveHerOut", "Keep Corporal Meero out of the next inquiry. She's already handled a remarkable quantity of material. I should prefer, for once, to know something before she does.", {
	{"Understood. I'll deliver the file to Major Vaul myself.", "acceptPromotion"},
	{"I'll collect the file shortly.", "later"},
})
line("acceptPromotion", "Take the Command ramp at the west end of the main concourse. Follow the upper gallery east to the Sector Director's Office. The Major is expecting you, Senior Lieutenant.")
line("fileTransferred", "Major Vaul has your file. From now on I should like you to be quite precise about which of us asked you a question.")

line("vaulSigned", "Senior Lieutenant. The report credits Corporal Meero. The attached correction bears your initials. A useful distinction. Did anyone else handle the originals?", {
	{"Captain Partagaz reviewed the finding. He sent me up alone.", "vaulPause"},
})
line("vaulUnsigned", "Senior Lieutenant. I see you made the comparison. How fortunate that the Corporal kept her working sheet. Did anyone else handle the originals?", {
	{"Captain Partagaz reviewed the finding. He sent me up alone.", "vaulPause"},
})
line("vaulPause", "When I was with Judicial, we used to begin with the last person to sign for an exhibit.", {
	{"Here's the sealed file and the chain of custody.", "deliverCards"},
})
line("deliverCards", "Thank you. That makes me the last person to sign. Now, if you'll sit down, we'll begin with the one before me.")
-- Act II. Keep the separate interviews short. Vaul needs the Lieutenant's own account first.
line("fiveFolders", "Five folders, Senior Lieutenant. Before we discuss any of them, I'd like your account of how this inquiry began.", {
	{"Partagaz had three recommendations for me. He wanted an outsider.", "myOrders"},
	{"A tug pilot lost an hour's pay. She kept a photograph.", "firstComplaint"},
	{"I need a moment to review my notes.", "later"},
})
line("myOrders", "Yes, I've read the recommendations. Two of them use the same unfortunate spelling of 'discretion'. What would have happened if you hadn't come?", {
	{"Nera Dall would still be trying to collect an hour's pay.", "firstComplaint"},
})
line("firstComplaint", "A woman goes to the expense of having a picture printed to recover one hour's pay. I'd have begun there too. Who did you allow to see the evidence?", {
	{"My captain and his corporal. Talvik handled the requisitions.", "ownAccount"},
})
line("ownAccount", "And now I've allowed you to see mine. When I was with Judicial we let a man finish his story before we supplied him with a better one. You'll extend that courtesy to all five.", {
	{"Am I to interview my own commanding officer?", "allFive"},
	{"I'll read the dossiers and take their statements.", "openReview"},
})
line("allFive", "I put his folder on the bottom. I was curious to see how long it would take you to ask.", {
	{"I'll speak to all five.", "openReview"},
})
line("openReview", "Use the Internal Affairs reading station here in my office. Read all five before you go downstairs. Ask each of them about household A-082. Keep the folders here.")
line("finishReading", "You're still carrying a reading pass. You should finish upstairs before we talk.")
line("reviewInProgress", "Your index shows whose statements are in. Talvik and Marr are in Records. Ordis is in Operations. You'll find the other two exactly where you left them.")
line("checkCirculation", "Take the booking instruction to Analysis. Put it beside the first circulation stamp. I can wait.")

line("arrears", "If this concerns the second demand on my salary, the first has been settled. They insist on sending both together.", {
	{"I was going to ask about household A-082.", "secondDemand"},
	{"Who holds the third?", "gamingDebt"},
})
line("gamingDebt", "That establishment has a very loose understanding of the word 'credit'. I take it you've been upstairs.", {
	{"Who could print a copy of A-082?", "secondDemand"},
})
line("secondDemand", "I could. The first one jammed. I signed for the spoiled sheet, called the engineer and stood there while he took it out in strips.", {
	{"When did you call him?", "talvikStatement"},
})
line("talvikStatement", "Day five, nine twenty-two. Check his invoice. He charged a full hour for eleven minutes.")

line("oldColleague", "Vale used to send me a card every year. This year there was a card for my wife as well. Will she need to come in?", {
	{"Tell me about the evacuation.", "evacuationCard"},
	{"What did your staff see on the fourth?", "blankBoard"},
})
line("evacuationCard", "We left on the last barge. Halfway across, a boy asked him where we were going. Edrin said he'd find out as soon as we got there. I married the boy's sister.", {
	{"When did A-082 appear on your duty board?", "blankBoard"},
})
line("blankBoard", "On the fourth I had two officers held in reserve. The board showed their numbers and a blank square. They spent the afternoon trying to trade it away.", {
	{"When did the square acquire an address?", "ordisStatement"},
})
line("ordisStatement", "The morning of the fifth, after Records released the list. I remember the argument over who'd have to tell them.")

line("nextOfKin", "If you want the card for A-082, put your hand there, please. The drawer rolls shut.", {
	{"Your sister was on a resettlement roll.", "sistersAddress"},
	{"What do you receive when a household moves?", "newAddress"},
})
line("sistersAddress", "My sister, her husband and a little girl. For eight months they sent the child's ration to a mill that had been pulled down. I declared the relationship when I corrected it.", {
	{"And when another family moves?", "newAddress"},
})
line("newAddress", "A forwarding slip, if I'm lucky. Sometimes all I get is a letter from a child asking why we've stopped paying for his shoes.", {
	{"Have you ever received a list of loyalty appointments?", "marrStatement"},
})
line("marrStatement", "In thirty-seven years? Never. You can let go of the drawer now. Thank you.")

line("slipsSigned", "You signed the requisitions after delivery. I kept the sheet with both dates, as we agreed.", {
	{"Keep it. When did you first draw A-082?", "signedSlips"},
})
line("slipsPrivate", "You said our conversation was private. Does that still hold?", {
	{"I want the date you collected the files. That's all.", "signedSlips"},
})
line("slipsReturned", "I returned the files with your reprimand. If you'd like me to fetch them again I'll need a signature.", {
	{"Leave them there. Tell me when you signed for them.", "signedSlips"},
})
line("signedSlips", "The first delivery was the morning after you left for Coronet. By then the family had already gone. Has Major Vaul asked you to put that in writing?", {
	{"Why do you think it's Vaul?", "emptyCup"},
	{"I'll take your receipt. Keep your own copy.", "meeroStatement"},
})
line("emptyCup", "She takes her caf cold. This morning she asked for two cups, one hot. You came down carrying the hot one.", {
	{"Just the receipt, Corporal.", "meeroStatement"},
})
line("meeroStatement", "There's your copy. Would you mind initialling mine? People have begun asking me to remember the precise wording of things.")

line("mySignature", "Lieutenant, everyone in this building is under suspicion. It is, after all, the purpose of the building.", {
	{"You initiated several of these inquiries. Why A-082?", "reserveDay"},
	{"Did you tell Vale when your officers would call?", "askProperly"},
})
line("askProperly", "No. There. You now have a denial from a man professionally acquainted with the value of denials. Shall we try again?", {
	{"Which of your two signatures put the ninth on the calendar?", "reserveDay"},
})
line("reserveDay", "The first requested a visit. I left the date open. On the morning of the fifth I took the next visit from the district rota. The ninth. I wrote it in the margin.", {
	{"What time did you make that entry?", "captainStatement"},
})
line("captainStatement", "Eight ten. I had it back for approval at nine fifteen. If anyone knew on the fourth, I should very much like to meet them.")

line("reportAccess", "I have five statements and a repair invoice. Which of these people gave Vale a copy of the approved list in time to make his booking?", {
	{"Ordis. They trusted each other long before the Bureau existed.", "ordisFinding"},
	{"Partagaz. His signature put the visit on the calendar.", "captainFinding"},
	{"None of them. Vale named the ninth before the Captain proposed it.", "earlierWarning"},
})
line("ordisFinding", "A man keeps in touch with a family he helped evacuate. It might explain why he'd make a call. What could he have told Vale on the fourth?", {
	{"Let me go back to the times.", "reportAccess"},
})
line("captainFinding", "Yes. At eight ten the following morning. Are you prepared to put the word 'following' in your report?", {
	{"I'd better give you the sequence.", "reportAccess"},
})
line("earlierWarning", "Then we can stop looking for a stolen copy. Someone could anticipate a decision before the officer making it had picked up his pen. One other matter. Whose commission appears on the Corporal's receipts?", {
	{"Mine. I'll answer for my instructions.", "sixthFolder"},
})
line("sixthFolder", "Good. When you came in, you saw five folders on the desk. You didn't ask which one I was writing in.", {
	{"File my statement with the others.", "closeReview"},
	{"I want to check the record again.", "later"},
})
line("closeReview", "I've put your statement in your own file. The Corporal will give hers downstairs, in Custody. You may find it helpful to remember precisely what you told her.", {
	{"Someone else should take her statement. I'm in it.", "myInterest"},
	{"What am I to put to her?", "readCharge"},
	{"I'll return when I'm ready.", "later"},
})
line("myInterest", "I did consider sending someone else. Then I'd have two accounts of a conversation and neither of you would have to hear the other give it.", {
	{"What am I to put to her?", "readCharge"},
})
line("readCharge", "Twelve restricted files. Your commission. Her signature. Ask her how that came about. If she corrects you, leave the correction on the recording.", {
	{"I'll take the interview.", "takeInterview"},
	{"I'd like to check my statement first.", "later"},
})
line("takeInterview", "East ramp off the main concourse. Through Intake, last interrogation room on the east end. Use the recorder to call her in. Leave the chair facing the door for her.")
line("interviewPending", "You'll find the recorder in the far eastern interrogation room, through Custody Intake. You may recall her there. I want the whole exchange, including your questions.")

line("recorderOn", "Is that running?", {
	{"It is. You used my commission to open twelve restricted files.", "fourteen"},
	{"Would you prefer I switch it off?", "keepItRunning"},
})
line("keepItRunning", "No, Senior Lieutenant. I'd like to be quite certain that what I say next is on it.", {
	{"You opened twelve restricted files under my service number.", "fourteen"},
})
line("fourteen", "Fourteen.", {
	{"I've got twelve requisitions here.", "badIndex"},
	{"You understand what you're admitting?", "admission"},
})
line("admission", "Yes. If I agreed to twelve, I'd also be admitting that I let two restricted files leave the office without a receipt. I didn't.", {
	{"Then show me where the other two went.", "badIndex"},
})
line("badIndex", "One went into ferry refunds. The other was put away with appeals against rent increases. Both were in the original delivery. The clerk indexed them by the first sheet inside each cover.", {
	{"Who gave you permission to open that delivery?", "showInstructions"},
})
-- The conversation handler substitutes the officer's actual instructions at this link.
line("showInstructions", "I brought my copy.")
line("datedSignature", "You did. Here's your signature. Before you turn it over, that's the date you signed. On the back is the date I took delivery. I asked you to put the right date on it.", {
	{"So you opened them before I signed.", "latePermission"},
	{"Put the receipts beside the index.", "examineReceipts"},
})
line("latePermission", "Yes. You were willing to put your name to what I'd done. I didn't think it necessary to make you lie about when you'd done it.", {
	{"Show me the two receipts the clerk missed.", "examineReceipts"},
})
line("privateInstruction", "In writing? Nobody. You told me to keep going. You also told me the conversation was private. I wrote down both instructions as soon as you left.", {
	{"That rather defeats the purpose of a private conversation.", "privateCopy"},
	{"Put your notes on the record with the receipts.", "examineReceipts"},
})
line("privateCopy", "I haven't shown it to anyone else. Would you like the recorder to reflect that you're asking me to change it?", {
	{"Leave it exactly as it is. Show me the receipts.", "examineReceipts"},
})
line("returnedBundle", "I had no permission. You reprimanded me and I returned the bundle with the messenger. He counted fourteen back into the bag. His thumbprint is still on the seal.", {
	{"Then how are you able to quote from those files?", "keptWrappers"},
	{"Let me see the return slips.", "examineReceipts"},
})
line("keptWrappers", "I can quote from the outside of them. Records wanted the contents back. The return envelopes belonged to us.", {
	{"Put the receipts beside the index.", "examineReceipts"},
})
line("ownNotes", "I signed for the delivery myself. I've brought my notes and the clerk's return slips. Please attach them both.", {
	{"Let me see the receipts.", "examineReceipts"},
})
line("examineReceipts", "I've put the two missing receipts on the recorder. Try covering up the names of the offices. That's what I did.")

line("twoCredits", "Twice now you've asked them to put my name on a finding. I had hoped the third occasion might be under slightly different circumstances.", {
	{"Why keep fourteen empty envelopes?", "wrongSide"},
})
line("lastCredit", "You gave me the credit for the dates. It occurred to me afterwards that you'd want to know how I found them.", {
	{"What did you see on the envelopes?", "wrongSide"},
})
line("firstCredit", "You put my name on the tug report. You left it off the dates. Which way would you like me to initial these?", {
	{"In your own name. Why did you save the envelopes?", "wrongSide"},
})
line("noCredits", "Before I explain, would you read my name into the record? It didn't appear on either of the findings.", {
	{"Corporal Dedra Meero, Junior Investigator. Explain the envelopes.", "wrongSide"},
})
line("wrongSide", "The envelopes came back inside out. The Bureau uses them twice. Whoever turned them didn't quite scrape off the old stamps. H-17, then R-6. Same order on every one.", {
	{"You've found fourteen copies of a filing instruction.", "halfAnEnvelope"},
	{"How do you know the stamps came first?", "underTheGum"},
})
line("halfAnEnvelope", "One envelope went to a woman who wanted six credits back for a crossing she never made. Another to a man whose landlord had charged him for an extra room. Why give them both the filing instructions for a loyalty inquiry?", {
	{"Which came first, the stamps or the inquiry?", "underTheGum"},
})
line("underTheGum", "The inquiry label went over the stamps. You can still see the bottom of the six through the gum. Somebody was putting those people in the same category before we had a reason to ask after them.", {
	{"Can you tell me who?", "unknownDesk"},
	{"I'll file both receipts. Is there anything else?", "sealInterview"},
})
line("unknownDesk", "No. I asked which office bought the envelopes. They sent me the name of the firm that makes them.", {
	{"I'll attach your comparison and seal the recording.", "sealInterview"},
})
line("sealInterview", "One thing, Senior Lieutenant. On the copy for my file, please leave in the part where you said twelve.")

line("custodyReport", "I listened twice. Once to what she said, and once to what you asked her. Did Corporal Meero warn Vale?", {
	{"She had restricted files. That establishes opportunity.", "timingObjection"},
	{"She was trying to help us. I trust her.", "trustObjection"},
	{"Vale had booked the berths before she took delivery.", "chronologyFirst"},
})
line("timingObjection", "A remarkable opportunity to tell a man something he'd already acted upon. Shall I play the dates back to you?", {
	{"Let me put that more precisely.", "custodyReport"},
})
line("trustObjection", "That's a very considerable confidence to place in someone who kept a verbatim record of your instructions. Give me something I can put in a finding.", {
	{"We have the delivery receipts.", "custodyReport"},
})
line("chronologyFirst", "Agreed. And these two classifications?", {
	{"They recur before the notices, even in unrelated files. We still lack the originating office.", "separateFindings"},
})
line("separateFindings", "I'll enter both findings. Now I'm asking about her conduct in using your service number. What do you recommend?", {
	{"Clear her of misconduct.", "reviewClear"},
	{"Issue a formal reprimand.", "reviewWarning"},
	{"Refer her for disciplinary proceedings.", "reviewDiscipline"},
	{"I need time to consider it.", "later"},
})
line("reviewClear", "No further action. You'll accept responsibility for the work done under your commission. Shall I enter that?", {
	{"Sign the recommendation to clear her.", "clearCorporal"},
	{"Let me reconsider.", "separateFindings"},
})
line("reviewWarning", "A formal reprimand on her service record. She retains her duties and her present rank. Shall I enter that?", {
	{"Sign the formal reprimand.", "warnCorporal"},
	{"Let me reconsider.", "separateFindings"},
})
line("reviewDiscipline", "A disciplinary review. They'll call for your instructions as well as her receipts. Shall I forward both?", {
	{"Sign the referral for disciplinary proceedings.", "referCorporal"},
	{"Let me reconsider.", "separateFindings"},
})
line("clearCorporal", "Cleared, on your authority. The next time someone sends that girl for caf, have them send their files with her. I should like to know what else we've missed.", {
	{"What became of the third demand on Talvik's salary?", "thirdDemand"},
	{"I'll return shortly.", "later"},
})
line("warnCorporal", "Reprimand entered. I've asked for her comparison to be circulated to my investigators. They'll be interested to see what a corporal found on the back of an envelope.", {
	{"What became of the third demand on Talvik's salary?", "thirdDemand"},
	{"I'll return shortly.", "later"},
})
line("referCorporal", "Referred. I'll be appearing before the board myself. Someone will have to explain why a corporal can account for fourteen files and my entire Records section can only find twelve.", {
	{"What became of the third demand on Talvik's salary?", "thirdDemand"},
	{"I'll return shortly.", "later"},
})
line("interviewFiled", "The interview is sealed. Your recommendation is on file.", {
	{"What became of the third demand on Talvik's salary?", "thirdDemand"},
	{"I'll return shortly.", "later"},
})

-- 09. The Cost of Living
line("thirdDemand", "It came back. This time we opened it. I asked Pay what he'd have left if we honoured all three. Six credits a month. Yet he takes a drink at the Jubilee Room every evening and tips rather well.", {
	{"You think he sold Vale the date.", "askPrice"},
	{"I'll see where he goes after his drink.", "takeLiving"},
	{"Give me a little time.", "later"},
})
line("askPrice", "I think I know where Talvik gets his salary. I'd like to know where he gets his living.", {
	{"I'll start at the Jubilee Room.", "takeLiving"},
	{"I'll come back for the assignment.", "later"},
})
line("takeLiving", "Beli Tor keeps the evening accounts at the Jubilee Room in the Spaceport District. Ask her for a seat with a view of the door. Leave your white tunic at home if you can bear it.")
line("debtPending", "If you find a payment, get me the other side of it. I want to know precisely what was bought.")
line("lastTram", "Seat by the door? A lieutenant usually has it. Pays me to tell him when the last tram leaves for the Entertainment District.", {
	{"He can't read a timetable?", "tramStory"},
	{"I'll wait here for him.", "watchBar"},
})
line("tramStory", "He can. Some nights he wants me to tell him he's missed it. Then he sits here a while and goes home.", {
	{"Let's see what he does tonight.", "watchBar"},
})
line("delayedGuest", "Haven't seen him yet. Ask me again in a minute.")
line("watchBar", "There. By the end of the bar. He's put a blue counter on the wood. That means he's going.")
line("emptyGlass", "He left his drink again. That's three nights running.")
line("oneDrink", "Oh. It's you. If you've brought me another of those envelopes I'd be obliged if you'd let me finish this first.", {
	{"You left something on the bar. Blue thirty-six.", "blueCounter"},
})
line("blueCounter", "Keep your voice down. It gets me up to the private tables at the Outlander Club. Darin Esk says he'll settle my account tonight. I can still make the tram. Excuse me.")
line("upstairsOnly", "The lieutenant was just here. We took back his counter and had him shown out. You can have the chair if you're playing.", {
	{"How much did he win?", "noWager"},
})
line("noWager", "He hasn't put down a chip in eight nights. He came in to see how much he owed. He seemed quite pleased with the figure.", {
	{"Show me the closing entry for Blue 36.", "pullMarker"},
})
line("pullMarker", "Face the sports screens and go right, past the table. House Markers is in the corner by the floor light. Pick the entry that balances his account. It prints you a copy with the signature. The house closed his account when we sold the balance.")
line("payingGuest", "I pay the inn for the entire year. That buys me fresh linen, breakfast and a certain discretion on the stairs. Which of those have you come to discuss?", {
	{"Your signature on Blue 36. What did Talvik deliver?", "dryPaper"},
})
line("dryPaper", "A sheet of numbers. He folded the first one into quarters. My buyer objected. The next two came flat in a very nice envelope from the Bureau.", {
	{"I want the buyer's name.", "seeBook"},
	{"Why would he trust you with his name?", "ownDebt"},
})
line("ownDebt", "Because I bought his marker. He'd spent a year paying the interest and hadn't touched the principal. I offered to take three hundred and fifty off the principal that very day.", {
	{"Let's see what you got for it.", "seeBook"},
})
line("seeBook", "My household accounts are on the terminal beside the wardrobe, near the kitchen. Copy the instalments. If you go down to collect, give the reader the number on the marker. Brask will come out to see you himself.")
line("onDuty", "I'm expecting an important delivery. Would you mind coming back?")
line("backAtWork", "If this is about the other evening, I'd prefer we didn't discuss it in front of the staff.", {
	{"Lot fifty-one. A lighter called the Lark. Your seal.", "justNumbers"},
})
line("justNumbers", "She was in arrears on her berth. The port would have published her name the following morning anyway. All I sold them was a day.", {
	{"They charged her to get her own ship back. Did Vale buy a day too?", "confrontSeal"},
})
line("confrontSeal", "Vale? No. Look at the sheets. I sent the auction numbers, the owners and the berth charges. That's all they ever asked for. Did she get it back?")
line("priceOfSheet", "The owner of the Lark has made a complaint. Port Authority sent it to Records. Talvik initialled it this morning. What do I put in my report to the captain?", {
	{"Three sales to the Cutters. Nothing tying them to Vale's warning.", "debtFinding"},
	{"Let me read the sheets again.", "later"},
})
line("debtFinding", "Then the warning stays on my desk. As for Talvik, I can have him taken into custody now, or keep him here to answer questions about the other buyers. Your recommendation goes on the order.", {
	{"Read me the arrest order.", "readArrest"},
	{"What would further inquiry involve?", "readInquiry"},
	{"I'll decide later.", "later"},
})
line("readArrest", "Arrest Lieutenant Renn Talvik for the sale of restricted Port Authority records. Attach the three sheets and the owner's complaint. Nothing about Vale.", {
	{"Sign the arrest recommendation.", "arrestTalvik"},
	{"Let me reconsider.", "debtFinding"},
})
line("readInquiry", "Suspend his access and turn him over to me. We'll go through the names in Venn's book together. He's going to be here for some time.", {
	{"Sign the referral to Internal Affairs.", "reviewTalvik"},
	{"Let me reconsider.", "debtFinding"},
})
line("arrestTalvik", "Signed. Custody will collect him at his desk. I'll have someone else acknowledge the woman's complaint.", {
	{"That still leaves Vale. What about the stamps Meero found?", "greyPencil"},
	{"I'll come back for the next file.", "later"},
})
line("reviewTalvik", "Signed. I've sent for him. There are eleven more markers in that book, and I recognize two of the signatures.", {
	{"That still leaves Vale. What about the stamps Meero found?", "greyPencil"},
	{"I'll come back for the next file.", "later"},
})
line("awaitEscort", "They've asked me to wait here. Would you tell whoever takes over that the appeals are in the bottom drawer?")
line("withVaul", "Major Vaul wants me to bring my receipts. I seem to have kept rather a lot of them.")

-- 10. A Civil Service
line("greyPencil", "I sent one of those envelopes down to Registry. They sent it straight back. Apparently H-17 is a form they stopped using twenty years ago. Somebody in Dependent Benefits still orders a gross every quarter.", {
	{"Marr told me she'd never seen an appointment list.", "narrowAnswer"},
	{"I'll take the envelope to Marr.", "takeCivil"},
	{"I'll come back for it.", "later"},
})
line("narrowAnswer", "I read your interview. You asked a very precise question. She gave you an equally precise answer.", {
	{"This time I'll ask what she does see.", "takeCivil"},
})
line("takeCivil", "Start with the grey pencil mark next to the household number. Bring me the copy that left her desk. If you can establish that she warned Vale, take her into custody.")
line("civilPending", "A stamp tells us where the paper's been. I want to know who read it.")
line("stickyDrawer", "Would you put your hand there again, please? They sent a man to fix it. Now both drawers roll shut.", {
	{"What does this grey mark mean, Archivist?", "widowsCard"},
})
line("widowsCard", "When I started here it meant a man had died. You drew a little line beside his name so the next clerk knew to pay his children. We kept the line very small. His widow could see the card from where you're standing.", {
	{"When did that change?", "livingMan"},
})
line("livingMan", "A tram conductor came in to claim for a broken wrist. I pulled his card and there it was. I remember looking at his good hand. He was holding his little boy's hand in it.", {
	{"Did you pay him?", "counterClosed"},
	{"What did the instructions say?", "openGreyCards"},
})
line("counterClosed", "I told him to come back after the district visit. He sent the boy. They'd given the child a letter to say he could collect. He was six.", {
	{"Show me what came across your desk.", "openGreyCards"},
})
line("openGreyCards", "H-17 holds the money until the next district visit. R-6 sends a copy back to the office that pays it. You can read the grey cards at the Dependent Benefits terminal here in Records. I'll leave the drawer open.")
line("postRoom", "You'll want District Returns in Operations. They keep the acknowledgements. I used to go across for them myself.")
line("copyInHand", "You found the extra copies. Edrin always signed for them. I did ask him once if he thought that was wise.", {
	{"How did you know the ninth before Captain Partagaz did?", "rotaAnswer"},
})
line("rotaAnswer", "I knew when the money would start again. The district clerk puts the next visit on the hold. Your captain picks the next visit off the same rota. After a while I could tell a family how many breakfasts they'd need.", {
	{"And when the visit moved from the twenty-eighth to the nineteenth?", "nineBreakfasts"},
})
line("nineBreakfasts", "I sent the correction that afternoon. Edrin changed their tickets the next day. I used to ask him if the children could still be reached at home. He knew the answer I wanted.", {
	{"Why Vale?", "someoneAnswered"},
	{"State for the record who received those warnings.", "nameRecipient"},
})
line("someoneAnswered", "I sent eleven offices a change of address for my sister's little girl. Edrin was the only one who asked where she'd been getting her meals for eight months.", {
	{"For the record, who did you warn?", "nameRecipient"},
})
line("nameRecipient", "I warned Edrin Vale. I sent him the dates myself. May I finish this one first? The girl who wrote about her shoes has sent me a drawing of her foot. I only have to put my seal here.", {
	{"Stamp it. Then you're under arrest, Archivist Marr.", "finishPayment"},
	{"Hands off the seal. Helda Marr, you're under arrest.", "sealDrawer"},
	{"Give me a moment.", "later"},
})
line("finishPayment", "There. It'll go out with the afternoon warrants. My coat's on the peg. I'll go with the escort. You can let go of the drawer now.")
line("sealDrawer", "Of course. My coat's on the peg. Please put the drawing back with the application before you seal the drawer. They'll need the size. I'm ready.")
line("marrInCustody", "The counter is closed. Enquiries concerning Archivist Marr have been referred to Custody.")
line("needReceipt", "The escort has reported in. Countersign the transfer register at Custody Intake, then bring me my copy.")
line("lastWarrant", "One more warrant cleared on Marr's seal between her admission and her arrest. A pair of shoes. I take it you were standing there.", {
	{"I was. I'll account for it in my report.", "civilReport"},
})
line("heldWarrant", "The clerk who took over wants to know what to do with a drawing of a child's foot. I told him it was evidence. He asked me what it was evidence of.", {
	{"It's attached to an unpaid claim. Include it with my report.", "civilReport"},
})
line("civilReport", "Now, the question that's occupied this office since you came back from Talus. How did a clerk get hold of our appointments before we made them?", {
	{"She read the approved list in Records.", "lateList"},
	{"Talvik sold her the dates along with the impound sheets.", "wrongSale"},
	{"She saw the benefit holds. Both offices used the same district rota.", "fileWarning"},
	{"I'd like to check the papers again.", "later"},
})
line("lateList", "Vale had already bought the tickets. I have your own report here to that effect.", {
	{"Let me put it another way.", "civilReport"},
})
line("wrongSale", "We have the three sheets he sold. Find me a single appointment on any of them.", {
	{"Let me put it another way.", "civilReport"},
})
line("fileWarning", "Thirty-seven years at that counter. We asked her to find out which children would be left without a living. She worked out what we meant to do to their parents. I'll send your findings to Partagaz. Vale and Marr remain in our custody.", {
	{"Is someone disputing custody, Major?", "navalDemand"},
	{"I'll let you finish your report.", "later"},
})

-- 11. A Question of Jurisdiction
line("navalDemand", "A lieutenant from Naval Intelligence is downstairs with a removal order for Vale and Marr. He brought two escorts and a transport. He appears to have made every arrangement except asking us.", {
	{"Whose signature is on the order?", "emptyLine"},
	{"I'll go down to Intake.", "takeJurisdiction"},
	{"I'll come back for the order.", "later"},
})
line("emptyLine", "His director's. Very impressive. There's a second line under it for mine. I'd like to have a word with the man who left it blank.", {
	{"What do you need from me?", "takeJurisdiction"},
})
line("takeJurisdiction", "Check the Naval Requisition against both custody receipts at Intake. Senn put half the annex on a single sheet. Acknowledge delivery to Lieutenant Neris. If he leaves with so much as a coat, you'll be explaining it to me.")
line("awaitRequisition", "Have Neris give you his copy as well. I'd like to see what he's written on the back.")
line("reconcileFirst", "That's the requisition by the wall. You'll need both entries before you can sign.")
line("navalCourier", "Lieutenant. When did each of them last send a message?", {
	{"You haven't even asked me to identify them.", "secondQuestion"},
	{"Is that on the form?", "noBox"},
})
line("noBox", "No. I was told to put the times on the back. There's room below the transport number.", {
	{"Who wants those times?", "secondQuestion"},
})
line("secondQuestion", "The colonel. To the minute, if you can manage it. Now if you'll just sign the lower line, I can get them both aboard before the change of watch.", {
	{"The lower line releases them. I'll sign for delivery of the order only.", "holdRelease"},
	{"I want to read this again.", "later"},
})
line("holdRelease", "Very well. Here's the carbon. I'll tell my pilot to shut down. If Major Vaul asks, I haven't taken the coat either.")
line("bothCopies", "Two names on the front. Two empty spaces on the back. What did he want in them?", {
	{"The times of their last outgoing messages. His colonel wants them.", "navalColonel"},
})
line("navalColonel", "Our colonel. Wullf Yularen. He came up with the Navy. He's sitting in Liaison at the other end of our own concourse, negotiating on their behalf.", {
	{"Do you want me to refuse him in person?", "limitsOfOffice"},
	{"I'll take him your reply.", "meetColonel"},
})
line("limitsOfOffice", "I can refuse a lieutenant on a landing. With a colonel I prefer to discover what he actually wants.", {
	{"How far can I go?", "meetColonel"},
})
line("meetColonel", "Vale and Marr stay here. You may offer interviews if the Bureau has a witness in the room or receives a full transcript under both seals. Take the carbon to Colonel Yularen in Liaison, east of Operations.")
line("colonelWaiting", "Senior Lieutenant. I gather my transport has become a permanent feature of your landing platform. Did you bring the carbon?", {
	{"Here it is, Colonel. Major Vaul won't release either prisoner.", "returnCarbon"},
})
line("returnCarbon", "Quite right. I should have been very disappointed if she had. Tell me, when Lieutenant Neris saw you, what was the first thing he asked for?", {
	{"My signature on the release.", "lowerLine"},
	{"Confirmation that both prisoners were here.", "twoSeats"},
	{"The last time each prisoner sent a message.", "lastContact"},
})
line("lowerLine", "He got as far as your signature eventually. Before he turned the paper over, what did he ask you?", {
	{"Let me think back.", "returnCarbon"},
})
line("twoSeats", "He'd already reserved two seats. There was something else he couldn't learn from the intake register.", {
	{"Let me think back.", "returnCarbon"},
})
line("lastContact", "Precisely. A man writes to you every fourth day for a year. On the fifth day of his silence, what do you do? You change your address. I'd like to speak to both prisoners here, today. What will the major accept?", {
	{"An ISB officer sits in on both interviews.", "observerOffer"},
	{"Private interviews, with a full transcript under both seals.", "transcriptOffer"},
	{"I need to consult my instructions.", "later"},
})
line("observerOffer", "Your officer may hear every word and stop the interview. Of course, there are things a man will never tell a room with three people in it. Is that your condition?", {
	{"Yes. Enter the Bureau observer in the minute.", "requireObserver"},
	{"Let's consider the other arrangement.", "lastContact"},
})
line("transcriptOffer", "Privacy now, a verbatim copy for both offices afterwards. The major will have every answer. She'll have to wait until tomorrow to learn which questions I left out. Shall we agree?", {
	{"Yes. Enter the sealed transcript in the minute.", "requireTranscript"},
	{"Let me reconsider.", "lastContact"},
})
line("requireObserver", "Agreed. A Bureau witness at both interviews. I've withdrawn the removal request. Countersign the Joint Minute by the door and come back to me.")
line("requireTranscript", "Agreed. Both seals before I leave the building. I've withdrawn the removal request. Countersign the Joint Minute by the door and come back to me.")
line("vaulObserver", "I have my copy. I'll choose the witness myself. The colonel is still waiting for you.")
line("vaulTranscript", "I have my copy. I'll have the recording clerk stay on duty. You'd better get back to the colonel.")
line("standDown", "The pilot's delighted. He lives here.")
line("signedObserver", "Major Vaul has already volunteered to sit in. I thought she might. We have a few minutes before she gets here.", {
	{"You expected her to refuse the transfer. Why send for me?", "twoSources"},
})
line("signedTranscript", "The recording clerk would like me to spell my surname. After all these years. We have a few minutes while he finds a second seal.", {
	{"You expected her to refuse the transfer. Why send for me?", "twoSources"},
})
line("twoSources", "I understand you've arrested two of my most useful sources of information. Do sit down.", {
	{"How long have you known about Vale, Colonel?", "twentyThreeMonths"},
	{"I'll be back shortly, Colonel.", "later"},
})

-- Act III. A Prior Arrangement
line("twentyThreeMonths", "Twenty-three months. The first time we saw a dead engineer draw a travel allowance, we sent a man to arrest him. Our man came back with a list of six factories bidding for his services.", {
	{"And you let Vale carry on.", "priceOfVacancy"},
	{"Did Vale know who was reading his mail?", "unwittingSource"},
})
line("unwittingSource", "He thought we were auditing his housing accounts. We were. You'd be astonished at the people who write to a man with a spare bed.", {
	{"Who wrote to him?", "priceOfVacancy"},
})
line("priceOfVacancy", "Men who built ships for the Separatists. Republic officers looking for work for their crews. People who need a meeting room and prefer to pay the rent in somebody else's name. We'd spent a great deal of money trying to find them. They came to Vale.", {
	{"Then why let the Bureau arrest him?", "emptyChair"},
	{"You want a count of the people we've lost.", "takeArrangement"},
})
line("emptyChair", "I didn't know you were going to. You'll recall the considerable trouble you took to keep your inquiry within this building. Under the circumstances, a sensible precaution.", {
	{"What do you need from me?", "takeArrangement"},
})
line("takeArrangement", "While I speak to our two guests, get the seizure inventory from Custody. Then obtain the Bureau's account of the interviews under the terms you signed. Compare the exhibits with our source list in the Control Center. Tell me who stopped writing, and when.")
line("findWitness", "Major Vaul sat beside me. She took her own notes. You'll find her upstairs in the Sector Director's Office.")
line("findTranscript", "Neris has your transcript at Intake, under both seals. He made me spell my name twice.")
line("checkTraffic", "The Navy kept the names. Your people kept the things they sent. Use the two consoles just inside the Control Center and give Partagaz the courtesy of seeing your findings.")
line("askCaptain", "Have you shown the captain what the arrests cost us? I should like to hear his answer.")

line("vaulInRoom", "I used the chair you secured for me. Yularen spent the first ten minutes asking Vale how many people could sleep in a foundry.", {
	{"Exhibit seventeen. Two beds per shift.", "thirdBed"},
})
line("thirdBed", "Quite. Then he asked about a third bed. Vale said there was one, but the fellow who slept in it had a job already. For the first time in the interview, the colonel put his pen down.", {
	{"What was the third man doing there?", "witnessNote"},
})
line("witnessNote", "Taking orders for the castings. Our copy says 'two beds' because that's how many Vale had to fill. The Navy wanted the name of the buyer. Take my notes to the Naval Source List in the Control Center, just west of here.")
line("underTwoSeals", "Your copy, Senior Lieutenant. Two seals, every word accounted for. Page nineteen has a correction in the prisoner's own hand.", {
	{"Read me the exchange, Lieutenant.", "pageNineteen"},
})
line("pageNineteen", "Yularen asks, 'How many children needed shoes?' Marr says, 'Eleven.' He asks why there are twelve pairs on the return. The clerk typed 'one spare'. Marr crossed it out.", {
	{"What did she put in its place?", "certifiedCopy"},
})
line("certifiedCopy", "'One pair of boots for the man who opens the hall.' She gave his size as well. That's where the interview ends. Your source list is upstairs in the Control Center, on the left as you enter.")

line("captainsAccount", "The colonel's sent me a bill, has he? Two correspondents lost. I imagine he would have preferred us to leave the register where we found it.", {
	{"Twenty-three months, Captain. The Navy knew.", "noCirculation"},
	{"What would you have done with that information?", "openWarrant"},
})
line("noCirculation", "Then for twenty-three months they had the opportunity to put a hold on that case. Even a blank sheet with a naval seal would have brought me to a halt.", {
	{"Would you have waited?", "openWarrant"},
})
line("openWarrant", "We found thirty-four people in a building the owner said was empty. Two more were due that night. If I waited, and the building was empty in the morning, whose signature would you expect to find on the order?", {
	{"Yours, Captain.", "fileBothCosts"},
})
line("fileBothCosts", "Precisely. Put the two lost contacts in your report. Put the thirty-four people in it as well. I signed for the inquiry. I'll sign for the consequences.")
line("captainProceed", "The colonel sent me your assessment. I see you've put your name beside mine.")
line("captainDelay", "I see you'd have waited one more return. A defensible position. You might consider who would have told us when it came.")

line("countLosses", "Well, Senior Lieutenant. Which names do I strike from tomorrow's circulation?", {
	{"Salk and Leth. Both names came out of the annex.", "stillWriting"},
	{"All three. We have both prisoners.", "stillWriting"},
	{"Salk went silent with Vale. Pryn kept writing until we took Marr.", "twoReturns"},
})
line("stillWriting", "Somebody on Corellia has just acknowledged another pay list. I'm reluctant to tell him he's gone missing.", {
	{"Let me go over that again.", "countLosses"},
})
line("twoReturns", "The foundry told us who was buying up capacity. The relief office told us who could fill a hall on three hours' notice. Two enquiries we shall have to begin again. Why do we still hear from the paymaster?", {
	{"Leth has a second address. Someone on Corellia is still signing.", "explainSilence"},
	{"I want to examine the pay book again.", "later"},
})
line("explainSilence", "Indeed. Now a question for your own report. Assume you had my list on your desk the night before you went to Talus. Would you have made those arrests?", {
	{"Yes. The Bureau had a duty to account for the people at the annex.", "reviewProceed"},
	{"I'd have asked for one more return before moving in.", "reviewDelay"},
	{"I'd like a moment before I sign.", "later"},
})
line("reviewProceed", "Even knowing what it cost us? Partagaz has signed his own statement. You may take a different view.", {
	{"Sign the assessment. I stand by the arrests.", "standByCase"},
	{"Let me reconsider.", "explainSilence"},
})
line("reviewDelay", "One more return might have given us a buyer. It might also have given Vale time to move every family in the building. Are you prepared to put that in writing?", {
	{"Sign the assessment. I would have requested a delay.", "seekDelay"},
	{"Let me reconsider.", "explainSilence"},
})
line("standByCase", "Then we have two officers willing to sign for the same decision. A luxury. Let's see what we can salvage. The other signature in Leth's book belongs to a retired Republic officer on Corellia. Commander Davin Correll.", {
	{"What did the commander sign for?", "arrestedMan"},
	{"I'll return shortly, Colonel.", "later"},
})
line("seekDelay", "I once asked for one more return. It arrived eleven years later. Keep your copy. The other signature in Leth's book belongs to an old colleague on Corellia. Commander Davin Correll.", {
	{"Eleven years. What finally brought it in?", "extraReturn"},
	{"I'll return shortly, Colonel.", "later"},
})

-- Act III. The Old Republic
line("arrestedMan", "That's what I should like you to find out. You went to Talus and came back with a man. On this occasion I'd prefer you came back with his explanation.", {
	{"Where do I start?", "oldMess"},
})
line("extraReturn", "It came with an invitation to the man's retirement dinner. I went. Correll was there, as it happens.", {
	{"How do I get him to talk to me?", "oldMess"},
})
line("oldMess", "Begin with his paymaster. We disbanded a good many ships' companies at the end of the war. We appear to have overlooked the officers' mess.", {
	{"I'll follow the second copy to Corellia.", "takeRepublic"},
	{"I need to make arrangements first.", "later"},
})
line("takeRepublic", "Tovan Leth still pays out at Coronet Starport, in the entrance foyer. Follow his duplicate through to Correll. Find out what Vale asked those officers to do for the six passengers on the Kestrel.")
line("followBook", "Follow the receipts, Senior Lieutenant. When you've accounted for the last credit of passage money, ask Correll what he thought he'd paid for.")

line("noForwarding", "If it's back pay, I need your ship, your division and the name you were using when we owed it to you.", {
	{"Book forty-two. Vale's copy stopped coming. Yours didn't.", "messDues"},
})
line("messDues", "Vale found people who needed a berth. We found the fare. I sent him a copy so he'd know whom to expect. The other went to the man who made up the difference.", {
	{"Commander Correll paid out of his own pocket?", "dinnerMoney"},
	{"Show me the other return.", "openPayBook"},
})
line("dinnerMoney", "All of us did. We used to meet once a month for dinner. One night the commander put the price of a child's passage beside the bill. We haven't eaten together since.", {
	{"I'd like to see the account.", "openPayBook"},
})
line("openPayBook", "Pay Book Forty-Two, here beside me. Take the duplicate. You'll want the officer who drew the money at the Capitol. She kept every receipt, right down to the bedding.")

line("passageClerk", "I remember that folio. The little one could sleep anywhere. The older boy had both feet through the end of his cot.", {
	{"You were the one who kept B-417 open.", "lastBerth"},
	{"Were you working for Vale?", "formerWatch"},
})
line("formerWatch", "I was a lieutenant on a hospital ship. Vale would send me a list. Sometimes I knew a name on it. More often I knew someone who'd served with them.", {
	{"When did you consider a family delivered?", "lastBerth"},
})
line("lastBerth", "The commander had a rule. No one signs off on a berth until the passenger can sleep in it. I made them send me a receipt for the longer cot.", {
	{"May I take the schedule to him?", "releaseSchedule"},
})
line("releaseSchedule", "It's on the Passenger Relief terminal beside me. The times all come from the receiving station. You'll find Correll in the cafe off the Coronet Hotel lobby. Let him finish his meal.")

line("whiteCoat", "You've cleared three tables just walking in here. There was a time when an officer in white meant the steward had finally found a clean jacket.", {
	{"I'm here about a passage account, Commander.", "oldAdmiral"},
	{"I can come back.", "later"},
})
line("spareChair", "Take the chair if you need it. I'm saving the other one. A friend of mine said he'd join me as soon as he could afford dinner again.", {
	{"Paymaster Leth sends his regards. I'm with the Bureau.", "oldAdmiral"},
	{"I'll leave you to your meal.", "later"},
})
line("oldAdmiral", "The Admiral sent you, did he?", {
	{"Colonel Yularen.", "rankHeKnew"},
	{"He wants to know what you did for Vale.", "sixSingle"},
})
line("rankHeKnew", "I know what they call him now. I was on the receiving end of rather a lot of signals signed Admiral. Let me see what you've got.", {
	{"Your schedule. Six passengers aboard the Kestrel.", "sixSingle"},
})
line("sixSingle", "Yes, that's mine. Six single passages. I wouldn't put the children on that lighter. Vale agreed to bring the families through separately. Rys sent the receipts here.", {
	{"Where did you send the six to work?", "wrongOffice"},
})
line("wrongOffice", "Work? I had a choice of ships and a list of people. The last thing I did for B-417 was pay for a longer cot. Come to think of it, they sent me two slips for that.", {
	{"Let's see the second slip.", "lendKey"},
})
line("lendKey", "I'll release box forty-two to you. Use Guest Correspondence in the hotel lobby. The thin sheet was stuck to the back of the receipt. Bring it here when you've separated them.")

line("thinCopy", "Turn it over. See the mark where the clerk pressed down? Same household. Same desk. Fourteen minutes after we closed the account.", {
	{"You sent Voss to Lok.", "noSailing"},
	{"Your schedule paid for passage. This is a work order.", "toolCharge"},
})
line("noSailing", "Show me the ship. Show me a fare. All you've got is the address of a stores office. Read it again.", {
	{"The charge is for tools. There's no onward sailing.", "toolCharge"},
})
line("toolCharge", "I can swear I never issued that order. I can't tell you who did. If I sign the copy, your people will have my name on a piece of paper that puts a man to work on Lok.", {
	{"Sign only for the point at which your authority ended.", "correllSigns"},
	{"Keep your pen. I'll certify the comparison myself.", "officerSigns"},
	{"Give me a moment.", "later"},
})
line("correllSigns", "There. 'Passage closed, 17:32.' I put the time above my name. See that the Admiral gets the whole sheet.")
line("officerSigns", "Then put your name where mine would go. The Admiral used to say you could always tell which officer had read a report. His was the signature on the last page.")

line("signedCarbon", "Seventeen thirty-two. In Correll's own hand. It's the first time I've seen him put the hour above his signature. What was he afraid I'd miss?", {
	{"The second order came after the family was accounted for.", "outsideOrders"},
	{"Correll booked Voss through to Lok.", "insufficientFare"},
})
line("ownStatement", "Your signature on the comparison. Correll's on the passage account. I take it you've given some thought to the distinction.", {
	{"I can show where his authority ended and another office took over.", "outsideOrders"},
	{"He's given us the engineer's present location.", "insufficientFare"},
})
line("insufficientFare", "Has he? If I order a uniform from Coruscant I hardly expect the tailor to know where I am wearing it.", {
	{"We have a stores address. The work order came after the account closed.", "outsideOrders"},
})
line("outsideOrders", "Vale found the people. The old mess moved them. Somebody waited until the families were settled, then gave the engineers their assignments. What can you put on a map?", {
	{"Industrial Stores on Lok. We can trace the orders from there.", "fileRepublic"},
	{"Let me check my copy first.", "later"},
})
line("fileRepublic", "Lok. Leave the carbon with me, Senior Lieutenant. And if you're still in touch with the paymaster, tell him there's an outstanding subscription in the name of W. Yularen. He'll know the amount.", {
	{"And the address on the work order, Colonel?", "tarnisLease"},
	{"I'll leave you to it, Colonel.", "later"},
})

-- Act III. Obsolete Equipment
line("tarnisLease", "Industrial Stores, Lok. I asked the garrison to find it. They sent me an inventory of scrap metal and a very good aerial photograph of their own roof.", {
	{"The works are inside the outpost?", "underGuard"},
	{"I'll take the original order to Lok.", "takeEquipment"},
})
line("underGuard", "The Empire took over the surface buildings. Somebody closed the works beneath them by weighing the equipment, entering the value and drawing a line under it. One little detail troubles me.", {
	{"Which detail?", "cartage"},
})
line("cartage", "Forty tonnes of obsolete equipment. No cartage. If you should happen to find any of it, I should like to know what it does.", {
	{"I'll inspect the works and recover the service records.", "takeEquipment"},
	{"I'll come back for the order.", "later"},
})
line("takeEquipment", "Take L-9 to the bunker on the south side of the Imperial Outpost on Lok. Look for a broken dish and a tall aerial. At the foot of the ramp, read the receiving plate. The garrison's responsibility ends at the door.")

line("liveBench", "You can take the roll back. I sent for a line tester and they sent me a set of tools with a man's household number on them.", {
	{"What did you expect to find on the line?", "windingVoice"},
	{"You used to work for the Trade Federation.", "blueLetters"},
})
line("blueLetters", "Still do, as far as my pension's concerned. We voted to leave the Republic. I don't recall a second vote to come back.", {
	{"Who has you working on a condemned plant?", "windingVoice"},
})
line("windingVoice", "My daughter used to sit under the bench while I worked. One day I let her make the test copy. She's grown now. Last night I heard her laughing through a coil I hadn't even connected.", {
	{"Show me where you heard it.", "nameBench"},
})
line("nameBench", "Bench Six. Go north to the end of this hall and down the ramp. It's the middle console on the test floor. If you hear her, leave the copy where it is.")

line("nightCurrent", "I've already had one inspection this year. The lieutenant counted the chairs. He was very thorough.", {
	{"The standby plant has been running for five years, Sill.", "chairsAndMen"},
	{"How long have you known Rella Vossek?", "sillRecalls"},
})
line("sillRecalls", "Long enough to remember when she brought a child to work. We all did. A Separatist nursery was rather low on the Federation's list of priorities.", {
	{"I heard the recording. Who pays to keep that circuit open?", "chairsAndMen"},
})
line("chairsAndMen", "Six chairs. Six retainers. A different employer on each. Each sends the exact same amount, down to the fraction of a credit we pay the girl.", {
	{"The girl on the recording?", "halfCredit"},
})
line("halfCredit", "Half a credit every time we accept a new station. It was a joke between her mother and me. Then somebody in Accounts started paying it.", {
	{"I want the service docket for those payments.", "recallDocket"},
})
line("recallDocket", "The switchboard out on the floor. Call up the contractor's docket. The men who look after that board draw a good deal more than half a credit. They come when it's opened.")

line("correllTime", "Commander Correll went to some trouble to establish the minute his responsibility ended. Have you found out what began fourteen minutes later?", {
	{"Someone started paying specialists to maintain voice repeaters.", "costOfVoice"},
	{"The order puts all six passengers on Lok.", "sixChairs"},
})
line("missingBill", "You signed the comparison on Corellia. Would you be prepared to put your name to a finding about those six retainers?", {
	{"I can account for the equipment the specialists were hired to service.", "costOfVoice"},
	{"Six retainers. We've located the passengers.", "sixChairs"},
})
line("sixChairs", "I see. And if a seventh chair were delivered tomorrow, would you issue a warrant for it?", {
	{"We have service returns. We still need to find the people.", "costOfVoice"},
})
line("costOfVoice", "Lok. Talus. Corellia. A single voice made the entire journey. Tell me, Senior Lieutenant, who sent the bill?", {
	{"Nobody at an Imperial exchange. They have a network of their own.", "fileEquipment"},
	{"It could still be three workshops testing the same copy.", "sameLaugh"},
	{"I'd like to check the returns again.", "later"},
})
line("sameLaugh", "The clerk on Corellia logged a fault introduced on Talus. By the time the copy reached Lok again the child was laughing twice.", {
	{"The return travelled between stations on a private circuit.", "fileEquipment"},
})
line("fileEquipment", "There are people in this building who will hear the word 'Separatist' and want the place pulled apart by breakfast. I should prefer to have six conversations first. Bring me the passenger list.", {
	{"All we have are six bridge receipts and a release index.", "sixReceipts"},
	{"I'll bring it when it's ready.", "later"},
})
line("sixReceipts", "Quite. Corporal Meero put the tool allowances beside your service returns. Six men and women have been collecting for wear on their own tools. Very modest sums. In person.", {
	{"Where have they been signing?", "sixCounters"},
	{"I'll take their statements.", "takeSix"},
})
line("sixCounters", "Two in Coronet. Two at Tarnis. Two in Dearic. The chief engineer has countersigned every claim. I'd be interested to hear what the others have to say before he tells us what they meant.", {
	{"What am I asking them?", "sixTerms"},
	{"I'll start with the others.", "takeSix"},
	{"Give me a moment.", "later"},
})
line("sixTerms", "Ask each of them what they agreed to do when they accepted passage. Then ask what they were doing yesterday. Allow for the possibility of six different answers.", {
	{"I'll take the statements separately.", "takeSix"},
})
line("takeSix", "Kehl and Sey in Coronet. Nall and Dena at Tarnis on Lok. Isk at the Civilian Guild Hall in Dearic. Take them in any order. Then speak to Chief Systems Engineer Teral Voss at the guild hall.")
line("askChief", "Voss signed for the whole shift. Take the discrepancy up with him in Dearic. Bring me something I can put beside his word.")

line("kehlGrid", "If you're waiting for the little lights to go green, you'll be here all afternoon. I disconnected them.", {
	{"Eli Kehl. Grid control. LiMerge reports you dead.", "kehlLights"},
	{"What did Vale offer you to board the Kestrel?", "kehlOffer"},
})
line("kehlLights", "My mother sat through the service. I sent her the fare and she spent it on a better seat. We speak on the third of every month.", {
	{"By Imperial exchange?", "kehlOffer"},
})
line("kehlOffer", "Vale offered me a berth and a grid job. The woman from Appointments found me afterwards. Asked if I could get a call offworld without leaving a charge on a household bill.", {
	{"And you could?", "kehlHeard"},
	{"I'll come back.", "later"},
})
line("kehlHeard", "I built the first bypass on my day off. Yesterday I added twelve more households. You want to tell my mother I'm dead again, you'll have to do it in person.")

line("seyPension", "Oh, good. I've been trying to get somebody from the government to sit down with me for three years.", {
	{"Your pension, Mistress Sey?", "seyCup"},
})
line("seyCup", "They pay it to a woman on Coruscant. I'd like to know what she did to earn it. I spent thirty-one years crawling into heat exchangers.", {
	{"What work did you take when you left on the Kestrel?", "seyWork"},
})
line("seyWork", "Hotel laundry. I was promised a boiler and I've got one. Yesterday I went down to find out why it draws full current every time the night clerk says good evening.", {
	{"There was a repeater on the same supply.", "seyHeard"},
	{"Go on.", "seyVent"},
})
line("seyVent", "Somebody fitted a little black box inside the air return. K-28. Appointments sends a man round to change it.", {
	{"Did you know what it carried?", "seyHeard"},
})
line("seyHeard", "Voices? Is that what it does? I put in a claim for the extra current. Do you suppose that's why they sent you?")

line("nallBunk", "You can sit there. He won't be back till second watch. Mind the stitching.", {
	{"Rul Nall. What brought you to Tarnis?", "nallRoute"},
})
line("nallRoute", "A routing job. I thought I'd be bringing power back to the quarters. First watch I followed a cable down to an exchange that wasn't on my plan.", {
	{"Why did you stay?", "nallStay"},
	{"Who gave you the plan?", "nallMap"},
})
line("nallMap", "Appointments. The same people who sent the cable. Vale gave me a blanket and a key. He couldn't have found this room with both hands.", {
	{"Once you'd traced the cable, you could have left.", "nallStay"},
})
line("nallStay", "I pulled it. Every bunk along here went quiet. Twelve people sitting up in the dark, holding a receiver to an ear.", {
	{"What did you do?", "nallHeard"},
})
line("nallHeard", "Put it back. Yesterday I ran a second feed so nobody can do that again by mistake. The stitching under your hand's my daughter's. She sends me a piece every year.")

line("denaSeal", "See that red mark across the housing? That's mine. If anybody opens it I'm obliged to put another there.", {
	{"Did you agree to seal K-28 sets when you boarded the Kestrel?", "denaTrade"},
})
line("denaTrade", "I agreed to inspect pressure vessels. Appointments wanted my containment stamp on a sealed repeater. A port inspector sees that stamp, he has to send for a specialist to open it.", {
	{"Did you stamp the shipment?", "denaRefusal"},
})
line("denaRefusal", "I sent the whole lot back. They paid me anyway. Yesterday a crate came in with my mark on it.", {
	{"How can you tell it was copied?", "denaHeard"},
})
line("denaHeard", "Look for the nick in the rim. I dropped the die the morning we sailed, after I stamped my travel papers. Every seal I've made since has a nick. The one on that crate is a perfect circle.")

line("iskCustody", "You took your time. Am I to finish my shift or do I go back now?", {
	{"Back where, Vika?", "iskSentence"},
})
line("iskSentence", "LiMerge says I'm in custody. I was, until a clerk put a form through the grille. Load balancing. One crossing on the Kestrel and the balance of my sentence served at a mill.", {
	{"Did Vale sign the release?", "iskBargain"},
	{"Has the mill been keeping you busy?", "iskBalance"},
})
line("iskBargain", "He signed for my passage. Appointments signed for my hours. The morning they met me here I made them put the last day of my sentence in writing.", {
	{"What did they have you doing yesterday?", "iskBalance"},
})
line("iskBalance", "Six paid retainers on three exchanges. The load never divides evenly. Yesterday they asked me to find room for a seventh.", {
	{"A seventh engineer?", "iskHeard"},
})
line("iskHeard", "A seventh wage. No hours. I sent it back to Voss. He asked me to keep the envelope.")

line("vossWaiting", "I sign their claims. They'll give you my version if I'm standing beside them. Speak to the other five first.")
line("vossHands", "Would you mind holding that end? A little higher. There. You can let go now.", {
	{"Tebb Ralo said you could splice a feed by touch.", "vossSplice"},
	{"I matched your names to six Kestrel receipts.", "vossTerms"},
})
line("vossSplice", "Did he? He could do it quicker. He used to slow down when I brought the children round.", {
	{"They got the longer cot, then.", "vossCot"},
})
line("vossCot", "For eleven nights. Then the little one decided she'd sooner sleep on the floor with her brother. Eleven nights. All that correspondence.", {
	{"What did you promise Vale in exchange?", "vossTerms"},
})
line("vossTerms", "I'd put the municipal grid back in order. He promised quarters and separate passage for the children. I signed a second paper here at seventeen forty-six. I agreed to build a private exchange and picked the shift myself.", {
	{"Kehl volunteered. Dena refused. Who picked the six of you?", "vossCrew"},
	{"Did Vale know what the second paper said?", "vossTrial"},
})
line("vossCrew", "I sent in five names. I thought the others had been asked. Pava brought me the crate with her stamp on it and I went straight to Vale.", {
	{"What did he do?", "vossTrial"},
})
line("vossTrial", "Asked for a blank household folio and my pen. Next morning he showed me a job offer for a man who'd never drawn breath.", {
	{"Show me both halves.", "inspectTrial"},
	{"I need a moment.", "later"},
})
line("inspectTrial", "Placement Returns, east side of this hall. Compare my B-417 with Vale's test, B-418. There's a reason Isk kept that envelope. Bring the return back here.")
line("emptyPost", "You've seen what came back. I was with him when he opened it. We sat there listening to the children in the next room having an argument about a spoon.", {
	{"Who was reading his folios?", "vossOffice"},
	{"Why didn't he close the office?", "vossQueue"},
})
line("vossOffice", "We called them Appointments. Different paper, different courier. They could issue work against any family Vale moved. They even sent a wage for one he made up.", {
	{"Once he knew, why keep sending names?", "vossQueue"},
})
line("vossQueue", "He took the plates out of the printer. Then a woman arrived with a little boy and an order to vacate by midday. Behind her, another family. He had hundreds still on his books.", {
	{"What happened to the plates?", "vossPlates"},
})
line("vossPlates", "I put them back. He printed the woman's ticket. You can have my statement if you leave that part in.", {
	{"I'll include it. And your part in building the circuit.", "keepReturn"},
})
line("keepReturn", "Good. Put my name on the part I did. Let the others speak for themselves. The paying office stamped the back of the envelope. Your colonel might make something of it.")

line("daskOnFile", "Your first witness, Orlan Dask, declined passage. His name has found its way into three separate indices since you gave it to us. What shall I enter against the six who went?", {
	{"May I give you their answers separately?", "sixAccounts"},
	{"Six willing recruits.", "sixRecruits"},
})
line("daskInConfidence", "Your first source remains confidential. I still have his statement here. His wife couldn't travel. What sort of choice did the other six have?", {
	{"Six answers, Colonel.", "sixAccounts"},
	{"They all drew pay. They volunteered.", "sixRecruits"},
})
line("sixRecruits", "Then we should have seven volunteers. I see the seventh has been paid in full. Did you manage to speak to him?", {
	{"B-418 was Vale's test. The others made different choices.", "sixAccounts"},
})
line("sixAccounts", "Let us hear them.", {
	{"Kehl volunteered. Sey never knew. Nall stayed once he understood.", "otherThree"},
})
line("otherThree", "And the three whose names are on the second sheet?", {
	{"Dena refused. Isk bargained for a release date. Voss chose the crew.", "valeComplicity"},
})
line("valeComplicity", "A second office took its pick of the people Vale moved. When he found out, he supplied it with more. Why?", {
	{"Closing Civil Supply would have stranded the families still waiting.", "circulateSix"},
	{"Vale controlled both offices.", "seventhWage"},
})
line("seventhWage", "He went to the trouble of inventing an engineer to discover what his own office was doing? Try that again.", {
	{"He kept the office open for the families. Appointments kept reading.", "circulateSix"},
})
line("circulateSix", "I want the paying office traced. Accounts will need a working copy. Our signed originals stay here. How much do you propose to circulate?", {
	{"Send the six names with their individual statements.", "fileNames"},
	{"Use folio numbers. Keep their names here under seal.", "fileFolios"},
	{"Let me consider that.", "later"},
})
line("fileNames", "Very well. Six named copies to Accounts. Instruct them to trace the seventh wage first. I should like to know who has been paying a man who doesn't exist.", {
	{"What came back from Accounts?", "paidNames"},
	{"I'll return shortly.", "later"},
})
line("fileFolios", "Folio numbers, then. I'll hold the key myself. Let Accounts begin with B-418. Our seventh engineer has one considerable advantage as a witness. Nobody can get to him before we do.", {
	{"What came back from Accounts?", "paidFolios"},
	{"I'll return shortly.", "later"},
})

line("paidNames", "Accounts has begun by opening six personal files. The seventh man, being of no fixed abode, has escaped their attention. Kindly put that right.", {
	{"I'll take B-418 to Accounts.", "takeState"},
	{"What am I looking for?", "wageStamp"},
	{"I'll return shortly.", "later"},
})
line("paidFolios", "Accounts has returned your schedule. Apparently it is impossible to establish the identity of a number. I sent it back with instructions to establish the identity of the payer.", {
	{"They can manage that without the names?", "wageStamp"},
	{"I'll follow the seventh wage.", "takeState"},
	{"I'll return shortly.", "later"},
})
line("wageStamp", "Someone paid an imaginary man a perfectly real wage. We have his envelope. Had he existed we should probably have had the devil of a time persuading him to keep it.", {
	{"I'll start with the paid stamp.", "takeState"},
})
line("takeState", "Mira Tevan is with the analysts at the west end of the main concourse. Follow the stamp on B-418 back to the account that settled it. Bring me the signed portion.")

line("sixEnquiries", "One dead man has written in already. He wants to know if the enquiry affects his mother's travel allowance. Your six names made quite a morning for us.", {
	{"Leave the personal files with me. What cleared against B-418?", "blottingSheet"},
	{"Who wrote in?", "kehlLetter"},
})
line("kehlLetter", "Eli Kehl. He signed the letter, 'The late E. Kehl.' I've been asked whether to file it under L.", {
	{"File it under K. Show me the envelope.", "blottingSheet"},
})
line("sealedSchedule", "The Colonel has the names under seal. My supervisor sent me to ask for the key. I sent him. We've had a very productive hour since then.", {
	{"What did you find without it?", "blottingSheet"},
})
line("blottingSheet", "They paid all seven at once. Somebody stamped the top envelope hard enough to mark the bottom one. Hold it edge on. Can you see the little four?", {
	{"The beginning of a clearing number?", "liftStamp"},
	{"I'll come back.", "later"},
})
line("liftStamp", "Paid Instruments, against the west wall here in Analysis. Put the envelope in face down. The last time I put it in face up I got a rather good impression of my own thumb.")

line("committeeVisitors", "Name, constituency, and the name of the member expecting you. If the member has forgotten the appointment, give me the time and I'll see what can be done.", {
	{"Clearing 43. I'm here about draft 608.", "visitorBook"},
	{"Imperial Security Bureau. Whom do I see about an account?", "committeeCourtesy"},
})
line("committeeCourtesy", "We had a gentleman from the Bureau in yesterday. He signed in as a florist. I've had two complaints about the flowers.", {
	{"You may put me down as an auditor. Draft 608.", "visitorBook"},
})
line("visitorBook", "Industrial Resettlement. Through those doors into the circular passage, turn right and take the first office on the outside wall. The grants book is on the west side of the room.", {
	{"Is there a copy I can take away?", "seeDayBook"},
})
line("seeDayBook", "Read the Grants Day Book in the first office east of here. If you want a certified copy, ask Ossa Vane in there. She'll insist you've read the book first.")

line("tornCorner", "Before you ask, I tore it off. I've been tearing them off for twenty-eight years. They promoted me twice for doing it correctly.", {
	{"The sponsor's name is gone.", "twoHalves"},
	{"Why are there eighty credits missing?", "carriage"},
})
line("twoHalves", "The committee sees what a family needs. The subscriber sees what a family costs. My predecessor let a member see both. The member paid his cousins' rents for a year.", {
	{"The book says twelve hundred. I can account for eleven twenty.", "carriage"},
})
line("carriage", "Eighty for carriage. One locked dispatch case from the subscriber to Civil Supply. An absurd price. I know because the porter walked it across the square and asked me for directions.", {
	{"Did he take a list of appointments back with him?", "porterReceipt"},
	{"Which copy carries the subscriber's signature?", "pullStub"},
})
line("porterReceipt", "A receipt for one case. I watched him fold it into his cap. If you want to know what he carried on another occasion, you'll have to find the porter.", {
	{"I need the signed part of this draft.", "pullStub"},
})
line("pullStub", "Counterfoils, on the east side of this office. Balance the draft against the paid lines and the case charge. The machine will release my certified copy.")

line("senateReturn", "Do close the door. Our committee clerk has just telephoned to ask whether the Bureau intends to send anyone to the debate. Whose signature did you find?", {
	{"Senator Arven Veylor. His constituency account paid for the seventh wage.", "publicMan"},
	{"Veylor signed the order to build the private exchange.", "signedPart"},
})
line("signedPart", "Had he been obliging enough to sign that, we should be having this conversation in a considerably larger office. What did he sign?", {
	{"A grant for displaced industrial households. It funded the batch.", "publicMan"},
})
line("publicMan", "Veylor. A prosperous constituency, an excellent attendance record. When the government asks for another appropriation he generally asks why we didn't ask for more.", {
	{"Shall I have him brought in?", "emptySeat"},
	{"There are seven payments and only six people.", "seventhSeat"},
})
line("seventhSeat", "Indeed. If the Senator expected a seventh family to arrive, I'd be interested to know who told him it had. How do you propose to put the question?", {
	{"Privately, before the next sitting.", "emptySeat"},
})
line("emptySeat", "The Emperor still finds the Senate useful. Arrest a senator in public and by the next division every member will have found a reason to look at the empty seat. There will be no arrest.", {
	{"What goes upstairs?", "coverSheet"},
})
line("coverSheet", "The draft, the seven lines and your assessment. I can give the Directorate the source of the money. What else would you put your name to?", {
	{"Certify the funding alone. We haven't established what Veylor knew.", "fundingMinute"},
	{"Request a private interview about the seventh payment.", "interviewMinute"},
	{"I want to check my wording.", "later"},
})
line("fundingMinute", "A useful distinction. Keep it in the first paragraph. One more thing. The Bureau has confirmed your field commission as Captain. I took the liberty of holding the notice until you'd written that paragraph.", {
	{"Sign the finding and accept the commission.", "limitFinding"},
	{"Let me reconsider the recommendation.", "coverSheet"},
})
line("interviewMinute", "I'll forward the request under seal. Nobody is to approach him without leave. You'll need standing to put a question to a senator. The Bureau has confirmed your field commission as Captain.", {
	{"Sign the request and accept the commission.", "seekInterview"},
	{"Let me reconsider the recommendation.", "coverSheet"},
})
line("limitFinding", "I've sent the finding to the Directorate, Captain. Take the west ramp up to Command. Adjutant Sennor has your receipt opposite the Deputy Director's door. Read what they call the file.")
line("seekInterview", "Your request has gone to the Directorate with the evidence, Captain. Take the west ramp up to Command. See Adjutant Sennor opposite the Deputy Director's door. Pay attention to the heading on the receipt.")

line("limitedEntry", "Captain. Colonel Yularen's submission. Funding established, authority for individual payments undetermined. Would you sign for the gallery pass?", {
	{"Read me the heading first.", "registryHeading"},
})
line("heldRequest", "Captain. Your request for an interview is held pending review. The Directorate has authorized you to attend the sitting from the public gallery. Sign here.", {
	{"Under what heading?", "registryHeading"},
})
line("registryHeading", "Conduct of Senator Arven Veylor. Industrial Resettlement. Is something wrong, Captain?", {
	{"The Colonel submitted a payment inquiry.", "earlierHeading"},
	{"Acknowledge the receipt and take the gallery pass.", "signRegistry"},
})
line("earlierHeading", "That's what it says on the covering sheet, yes. The jacket came down from upstairs this morning. We only had to put the papers in it.", {
	{"Acknowledge the receipt and take the gallery pass.", "signRegistry"},
})
line("signRegistry", "Your name is on the visitors' roll for the Imperial Senate. Public gallery, Captain. The pass carries no authority to enter a delegation pod.", {
	{"Take the instructions for the public gallery.", "takeSenator"},
	{"I'll attend later.", "later"},
})
line("galleryOrder", "They've given our inquiry a rather different heading. Attend the debate from the public gallery, Captain. Take your own notes.", {
	{"I'll take the gallery assignment.", "takeSenator"},
	{"I'll return later.", "later"},
})

-- Act IV. The Honorable Senator.
line("passIssued", "You signed for the gallery pass, Captain. The visitors' roll is at the south end of the chamber. I have no further instructions from the Directorate.")
line("onRoll", "Captain, I have a pass here for you. Industrial Resettlement. Shall I mark you present?", {
	{"Yes. Here is my pass.", "takeSenator"},
	{"I'll come back.", "later"},
})
line("takeSenator", "Imperial Senate, south entrance. Straight through the concourse to the public gallery. Present your pass to Nell Oris on the left as you enter the chamber. She's on duty between sittings.")
line("passHeld", "Oh, it's you. We had a second chair brought up to the Senator's office. Then somebody rang down and told us to take it away again.", {
	{"My interview is still on hold. I'll sit here.", "galleryTerms"},
})
line("passFunding", "Visitors' book, Captain. I've put you down for Industrial Resettlement. Somebody had written 'Veylor' in the space for the name of the bill.", {
	{"You were right to change it.", "galleryTerms"},
})
line("galleryTerms", "They'll divide the question. Listen for the bit about the fare home. My son took one of those contracts. We had to sell his speeder to get him back.", {
	{"What happened to him?", "usherSon"},
	{"Sign the roll and take a place in the gallery.", "enterGallery"},
})
line("usherSon", "He's in lifts now. When he heard they were going to debate it he asked me to come in on my day off. He wants to know if we can get our money back.", {
	{"Sign the roll and take a place in the gallery.", "enterGallery"},
})
line("enterGallery", "The terminal across from me carries the floor and the last sitting. Take the extract with you. Eda Renn is just outside in the south concourse, on the east side. She handles these claims for Senator Veylor.")
line("floorVoice", "I can hear them from here when the doors open. Has anyone said who pays for the return yet?", {
	{"Kuat undertook to pay. How many claims do you get?", "rennReturns"},
})
line("oldVoice", "That's the gallery copy. My desk is three doors away and I still have to read it to find out what they said. The acoustics in here are dreadful.", {
	{"I came about the return fares. How many claims do you get?", "rennReturns"},
})
line("rennReturns", "Enough that we had a stamp made. Our foundries in the Mid Rim are hiring again. The Senator wants every family that left during the war to have the fare to come home.", {
	{"And he votes to send them away again.", "rennVote"},
	{"Show me the claims against draft 608.", "rennDraft"},
})
line("rennVote", "He votes for every new yard the Emperor asks for. We make the decking. You can hear the mill from my mother's kitchen. She can tell you how a vote went before I can.", {
	{"And the seven retainers on draft 608?", "rennDraft"},
})
line("rennDraft", "Seven names on the outward list. I can give you that. As for who stayed, ask Tor Bel. He sat through three days of evidence on a piece of blue flimsi.", {
	{"Where will I find him?", "findHearing"},
})
line("findHearing", "Senate Committee Building. Go in through the south lobby, turn left at the circular passage. First office on the outside wall. Tell Bel you want the evidence of the passage clerk.")
line("blueCorner", "Renn sent you? She once made me spend a whole morning looking for the corner of a document. It had been torn off quite deliberately.", {
	{"What was the corner for?", "belFare"},
})
line("belFare", "It got a woman home. A fitter, two children. She'd been offered quarters in a single men's hostel. The yard wanted the names of both children before they'd admit there was a problem.", {
	{"Did the committee strike her off the list?", "belList"},
	{"I want the passage clerk's testimony.", "pullHearing"},
})
line("belList", "I asked that very question. She said I could strike off a passenger if I could persuade the ship to go back in time and leave her on the quay.", {
	{"Release the minutes to the Bureau.", "pullHearing"},
})
line("pullHearing", "Hearing forty-three. Proceedings on the east side of this office. Then look at Acts on the north wall. Read both divisions before you put your name to anything.")
line("galleryReminder", "Follow the gallery record through to the committee minutes. When you come back I want to know what a worker could do if the job at the other end had changed.")
line("divisionReport", "Captain. Imagine I've accepted a passage to Corellia to inspect pressure vessels. On arrival I'm asked to certify a sealed repeater. May I refuse?", {
	{"Yes. Kuat agreed to cover the journey home.", "denaDistinction"},
	{"You've drawn the retainer. The yard can insist.", "dividedQuestion"},
})
line("dividedQuestion", "Then what was the point of the second vote? They sent the compulsory schedule back to committee. Try it again, Captain. I'm standing on the quay.", {
	{"You may decline and claim passage home.", "denaDistinction"},
})
line("denaDistinction", "Precisely. Dena refused. They paid her anyway. And somewhere in circulation there's a perfect impression of a die she damaged on the morning she sailed.", {
	{"Someone needed her name more than her services.", "seventhReturn"},
})
line("seventhReturn", "Quite. Now consider our seventh engineer. No such person ever boarded the transport. Suppose the household received a claim for his return fare. Who came to collect it?", {
	{"Start with the warrants. Look for a receipt against B-418.", "warrantMinute"},
	{"Start with the household clerk. Ask who presented the claims.", "clerkMinute"},
	{"Give me a moment to consider it.", "later"},
})
line("warrantMinute", "The register first, then. Once you request it, the household will know exactly which payment interests us.", {
	{"File the request for the original warrants.", "traceWarrants"},
	{"Let me reconsider.", "seventhReturn"},
})
line("clerkMinute", "A clerk may tell us who came to the door. By the time we get to the register there may be considerably less in it.", {
	{"Recommend a discreet approach to the clerk.", "traceClerk"},
	{"Let me reconsider.", "seventhReturn"},
})
line("traceWarrants", "I'll have the original warrants called in. Keep your white uniform handy, Captain. Apparently the Senator's household has a vacancy on its guest list.", {
	{"Where can I examine the warrants?", "takeHousehold"},
	{"I'll return when I'm ready.", "later"},
})
line("traceClerk", "I'll arrange an introduction to the clerk. Have your white uniform pressed, Captain. The Senator's household is giving a reception.", {
	{"How do I approach the clerk?", "takeHousehold"},
	{"I'll return when I'm ready.", "later"},
})

-- Act IV. The Senator's Household.
line("takeHousehold", "Very well, Captain.")
line("orderServed", "Your order reached the Committee Building at first bell. They rang twice to ask which volume we wanted. Second office on the right as you follow the circular passage from the south lobby. Read Returns before you speak to Lysa Fen.")
line("quietIntro", "Lysa Fen expects someone with a complaint about a berth. Go in through the Committee Building's south lobby. Follow the circular passage to the right, second office on the outer wall. Leave the register alone until she speaks to you.")
line("houseReminder", "The Directorate wants Veylor brought in. Before I lend them my signature, I'd like to see his. Find the instruction he gave his household and the payment the bank actually made.")
line("underSeal", "I've been instructed to let you read the register before answering any questions. Returns, over there. You can smell the binding from here.")
line("fenWaiting", "A true copy. I witnessed the signature myself. You can put that in your report.", {
	{"How long have you been copying records onto used flimsi?", "fenScrape"},
	{"Where can I find the carrier who punched D-7?", "fenGuest"},
})
line("fenScrape", "Since first bell. They gave me a scraper and asked me to make a clean copy. I asked for a clean sheet. Apparently there's an economy order in force.", {
	{"You left a blue corner in the binding.", "fenGuest"},
})
line("fenGuest", "I missed it. I'd be grateful if you remembered that. Ithra Dane owns the line. She's at the household reception at the Galaxies Opera House.", {
	{"Put me on the list.", "sealReturns"},
})
line("sealReturns", "You're on it already. Soren Avel has been asking what an ISB captain drinks. Take the air taxi up from the Entertainment District. Service dress, please.")
line("fenAlone", "You wanted a berth home? Try the morning sailing. The cabins rattle but they take children.", {
	{"Colonel Yularen said you could find a passenger who never sailed.", "fenCarbon"},
})
line("fenCarbon", "Lower your voice. A messenger brought me the blue corner. He knew which drawer I kept the stamp in. He didn't know you have to press twice to get through to the bottom sheet.", {
	{"Where is that sheet?", "liftBlotter"},
})
line("liftBlotter", "Under the blotter at Returns. Leave it there when you're finished. Ithra Dane owns the line. I've put you down as my guest at the Opera House reception. Ask Soren Avel for my spare place.")
line("dressRequired", "Service dress, please, Captain. White Bureau tunic, uniform trousers and boots. You may leave your cap with me. We observe species exemptions. If the Bureau cannot fit you, present your identification cylinder.")
line("expectedCaptain", "Captain! The household sent your description over with the order for the books. I thought there'd be several of you.", {
	{"One will suffice. Where is Ithra Dane?", "admitCaptain"},
})
line("extraPlace", "Fen's spare place, yes. She said someone from the passage office. Oh. I see. Shall I have them take your name off the seating plan?", {
	{"Leave it. Point out Ithra Dane.", "admitCaptain"},
})
line("admitCaptain", "Up the stairs, on the left. She's telling Carran the story about the customs inspector. You'll want to hear the end of it.")
line("unfinishedToast", "...so the inspector says, 'Madam, if that's your husband, why is he listed as...' Oh.", {
	{"Please. Finish the story.", "toastSilence"},
	{"Do you recognize the punch on this corner?", "danePunch"},
})
line("toastSilence", "I'm afraid I've forgotten how it ends.", {
	{"I only need a moment. What does D-7 mean?", "danePunch"},
})
line("danePunch", "That was my father's punch. We keep it at the counter for children. They like to stamp their own tickets. We retired it when the line went over to electronic warrants.", {
	{"Then a D-7 corner wouldn't get me aboard.", "hearDane"},
})
line("hearDane", "It might get you a smile from the purser. Excuse me, Captain. Mr. Carran has been trying to get your attention since you came up the stairs.")
line("tooHelpful", "Captain, I can save you a journey. The Senator signed for all seven. I can give you the date, the hour and the name of the girl who took the blue corner to the bank.", {
	{"I haven't mentioned a blue corner.", "preparedGuest"},
	{"You saw him sign?", "guestWitness"},
})
line("preparedGuest", "Well, one hears things in a receiving line. I'd have come straight to your office if I'd known which entrance to use.", {
	{"How close were you to the desk?", "guestWitness"},
})
line("guestWitness", "I was in the gallery. Through the door I could see his hand. His steward brought the book out afterwards. Meral Dorr. Would you like her address? I wrote it down for you.", {
	{"Take the folded card.", "hearCarran"},
})
line("hearCarran", "Dewback Inn, Collective Commerce District. Suite 207. The Senator's kept it all year for eleven years. If you happen to mention my assistance, it's Carran with two r's.")
line("openDrawer", "I took the book out when your order arrived. It's been on that stand all afternoon. Is the Senator to be arrested here?", {
	{"I want to see what he signed.", "houseDrawing"},
})
line("closedDrawer", "A visitor for the Senator? He's away. Mr. Carran left a card for you. How curious. He left it yesterday.", {
	{"Keep the card. May I see the private book for draft 608?", "houseDrawing"},
})
line("houseDrawing", "Mind the drawing. He keeps it on that page because the little girl got the number of chimneys right. Her father used to clean them.", {
	{"Did you see the list of seven when he signed?", "looseEnclosure"},
})
line("looseEnclosure", "I held the book flat while he wrote. There was only the drawing. A messenger came for a copy the next morning. He brought a list folded small enough to fit in his cuff.", {
	{"Let me copy the instruction exactly as he wrote it.", "releaseBook"},
})
line("releaseBook", "The private book is by the windows. Leave the drawing where you found it. If you need the bank's copy, Jan Sorel handles settlements at the south steps of the Spaceport bank.")
line("fareOrWage", "A claim for passage? The carrier's counter is across the forecourt.", {
	{"Would the carrier honor a child's ticket punched D-7?", "sorelDebit"},
})
line("sorelDebit", "We never asked them to. Someone brought that slip here as authority to collect an outstanding retainer. The bank paid once. If we had paid twice, Captain, someone would have asked about it.", {
	{"Show me the posting against B-418.", "callClearing"},
})
line("callClearing", "Clearing Copies. Just beside me. You'll have to reconcile the entry before I can certify it. Take particular care with the date the payee schedule arrived.")
line("missingEntry", "Your order produced a certified register with a hole scraped in it. Did they have time to do the same at the bank?", {
	{"The bank kept its own copy. Vale's account received the seventh wage.", "twoDates"},
})
line("unsignedCarbon", "Fen kept the carbon. An unsigned return warrant, collected by a messenger. Did the bank pay for a journey?", {
	{"It paid Vale's account a retainer. The corner served as a receipt.", "twoDates"},
})
line("twoDates", "The Directorate has prepared an order for the arrest of Senator Arven Veylor. There's a space for my signature. Tell me what goes in the space marked 'grounds'.", {
	{"He personally selected Vale as a payee.", "whichDate"},
	{"He signed a household grant. The payee schedule came the following day.", "separateSheets"},
})
line("whichDate", "Show me Vale's name above the Senator's signature. Take your time. I've been looking for it since you came in.", {
	{"It's on the bank schedule. That arrived a day later.", "separateSheets"},
})
line("separateSheets", "Yes. Someone has been kind enough to put the two sheets together for us. The staple goes straight through the date. Now, how would you like your report to travel?", {
	{"Send the financial abstract with both dated copies.", "abstractMinute"},
	{"Put my objection to an arrest on the first page.", "protestMinute"},
	{"I need a moment.", "later"},
})
line("abstractMinute", "They'll read the total. If we're fortunate, someone will turn the page.", {
	{"File the abstract and both exhibits.", "sendAbstract"},
	{"Let me reconsider.", "separateSheets"},
})
line("protestMinute", "Your objection will be indexed under your own name. It may have a considerably longer life than the Senator's file.", {
	{"Sign the objection and attach the exhibits.", "appendProtest"},
	{"Let me reconsider.", "separateSheets"},
})
line("sendAbstract", "Both exhibits enclosed. I've taken the staple out. The arrest order can stay here until someone supplies the missing instruction.")
line("appendProtest", "I'll countersign it. There. Now they'll have to open two files. Leave the arrest order on my desk, Captain.")
-- 19. An Independent Assessment
line("nightCleared", "The last time we spoke in private there was a recorder on the table. You cleared me. I thought I'd better tell you what I did next.", {
	{"You've been reading the returns.", "trayReturns"},
})
line("nightReprimand", "I've complied with the reprimand, Captain. I haven't opened a restricted file since. I can show you the register.", {
	{"Then what am I doing here after hours?", "trayReturns"},
})
line("nightDiscipline", "I read your recommendation. I nearly sent this to someone else. Then I remembered what happened to the last fourteen copies I sent through channels.", {
	{"What have you kept, Corporal?", "trayReturns"},
})
line("trayReturns", "They took me off the case on Benduday. I'm still expected to take a tray upstairs twice a day and bring down the empties. Cups, folders, envelopes. They turn the envelopes inside out to use them again.", {
	{"You kept the ones marked R-6.", "sixStacks"},
	{"Someone's coming. Later.", "later"},
})
line("sixStacks", "One was addressed to Veylor. A clerk had written a little message about a mill. I thought it rather sweet until I saw the number. B-418. Captain, who wrote home for the man Vale made up?", {
	{"Show me exactly what came back.", "openReturns"},
})
line("openReturns", "My carbon is under the relief book at Night Returns. Read both sides. Then collect the Directorate copy upstairs and put the two through the reader in Analysis. I'll be here.")
line("ashBinding", "They took a knife to the register after your order. They missed a scrap of blue paper in the binding. Did they miss anything upstairs?", {
	{"Twenty-four minutes. They closed the case before our report arrived.", "earlyClosing"},
})
line("ashCarbon", "Fen risked her post to show you an empty signature box. Someone wrote the Senator a very affectionate letter on behalf of that empty box.", {
	{"And closed the case twenty-four minutes before our report arrived.", "earlyClosing"},
})
line("earlyClosing", "I went back through the Field Section expenses. A district clerk refused to surrender his register. They put his whole office on a transport. Veylor paid for the fare. He thinks he paid to get people home.", {
	{"Why the detail about the mill?", "childsQuestion"},
	{"Who sent the closing instruction?", "upstairsSlip"},
})
line("childsQuestion", "His question went out with a copy of the child's drawing. Whoever answered counted the chimneys. He asked after the seventh family and they gave him a child to worry about.", {
	{"Who here knew what to leave out?", "upstairsSlip"},
})
line("upstairsSlip", "The internal dispatch came down in the Command lift. Someone up there wants an arrest before anyone asks why an Imperial administrator is paying Appointments to drag people out of their homes.", {
	{"I'll take your assessment to Colonel Yularen.", "takeAssessment"},
	{"Let me read those copies again.", "later"},
})
line("takeAssessment", "One thing, Captain. If the Colonel asks who made the comparison, please tell him I did. It would be nice to have my name on something besides the tray.")
line("knownHand", "Corporal Meero again. I remember her name from your earlier work. Has anyone thought to tell her she's been relieved of this inquiry?", {
	{"She knows, sir. She brought us the missing instruction.", "holdWarrant"},
})
line("unknownHand", "An independent assessment. Quite a title for a sheet without a name. Whose work am I reading, Captain?", {
	{"Corporal Dedra Meero's. She brought us the missing instruction.", "holdWarrant"},
})
line("holdWarrant", "Veylor paid for resettlement. Placements bought a collection detail. And someone in this building decided precisely how much of that I was to see. The warrant stays unsigned. What shall I put in the author field?", {
	{"She asked for the credit. Enter her name.", "previewName"},
	{"Seal the source. I'll sign for the comparison.", "previewSeal"},
	{"Leave it open a moment.", "later"},
})
line("previewName", "Her first independent assessment. It will go into her service record. So will the date she made it, several days after her removal from the case.", {
	{"File under Corporal Dedra Meero.", "nameAnalyst"},
	{"Let me reconsider.", "holdWarrant"},
})
line("previewSeal", "Her name stays in my safe. Your signature will explain how a field officer came by an internal dispatch before it was entered in the register.", {
	{"Seal her name and enter mine.", "sealAnalyst"},
	{"Let me reconsider.", "holdWarrant"},
})
line("nameAnalyst", "Meero, D. Author. Send her my compliments and tell her to keep her working copies. I want to know whose office sent that lift down.", {
	{"I'll trace the 08:10 instruction through the Command lift.", "takeUpstairs"},
	{"I'll return before going upstairs.", "later"},
})
line("sealAnalyst", "Filed under your authority. I'll tell the Corporal myself. I want the dispatch book for that lift, Captain. Starting at the top.", {
	{"I'll trace the 08:10 instruction through the Command lift.", "takeUpstairs"},
	{"I'll return before going upstairs.", "later"},
})
-- 20. The Man Upstairs
line("takeUpstairs", "Take the west ramp. The lift book is on the gallery wall just past the landing. Start at 08:10. Find out who put that order in the tray.")
line("upstairsReminder", "Bring me the officer who gave the order, Captain. A room number won't do.")
line("findDownTray", "Down tray, Captain? The book is a little farther west along this wall. I'll need the collection time.")
line("registeredCorporal", "Corporal Meero signed this? She was off the list by then. I know because I typed the order myself.", {
	{"And now you can type the time I asked for the drawer receipt. 07:56.", "twoOnDuty"},
	{"I'll come back.", "later"},
})
line("registeredCaptain", "Your signature, Captain. How did you get the wording of a Command dispatch before this office entered it?", {
	{"The lift has two ends, Adjutant. I read the copy that came out downstairs.", "twoOnDuty"},
	{"Keep my place.", "later"},
})
line("twoOnDuty", "Two officers, yes. Either could have put the envelope in the tray. Only one could have taken the seal out of the drawer.", {
	{"Where do you keep the issue slip?", "receiptOtherEnd"},
})
line("receiptOtherEnd", "We used to keep both halves in the drawer. A deputy director suggested that rather defeated the purpose of a receipt. Now the other half goes to Traffic Watch.", {
	{"Which circuit?", "followSeal"},
})
line("followSeal", "Service Circuit. Through the double doors in the middle of the gallery, down the west side of Control. Look for the time the seal came out, Captain. Seven fifty-six.")
line("partagazAuthored", "Meero's assessment arrived in my tray. Personnel was kind enough to send me her removal order with it. I gather you have something else for me to read.", {
	{"Your initials beside Grey Window. Why did you keep the exercise number?", "glassExercise"},
})
line("partagazSealed", "I have your assessment. You've acquired a fondness for numbering the backs of things. I know one other person in this building who does that.", {
	{"Then you'll appreciate what I found on the back of the issue slip.", "glassExercise"},
})
line("glassExercise", "Grey Window. They gave me an hour to imagine Coruscant couldn't answer the rest of the galaxy. I spent it writing down every order that would have to wait. Kest sent my paper back. He'd put a line through every item.", {
	{"How many orders did he think could wait?", "noBacklog"},
	{"You knew him before he came here?", "oldIntelligence"},
})
line("oldIntelligence", "Republic Intelligence. He brought over a cabinet, a junior clerk and five years' worth of blank exercise forms. We've just used the last one.", {
	{"What did he put on your paper?", "noBacklog"},
})
line("noBacklog", "Nothing. All my orders had gone through. I thought he'd cheated. It didn't occur to me to ask whose authority the districts had accepted in place of ours.", {
	{"Let me see what the districts sent back.", "openExercise"},
	{"I'll return when I've read the receipt again.", "later"},
})
line("openExercise", "Assembly Briefing, next door to the west. Grey Window is on the west wall. Put the returns in order, then take them upstairs. First office past the ramp. You've walked by it often enough.")
line("kestByName", "Corporal Meero. Do you know how many people read her assessment this morning? Nine. Eight of them wanted to know why she was still working. I wanted to know what she'd found.", {
	{"She found the order you sent downstairs at 08:10.", "kestSigned"},
	{"I should look at the returns again.", "later"},
})
line("kestByHand", "I have your assessment, Captain. Registry would like to know how you came by that dispatch. I told them to ask you. You've saved them a walk.", {
	{"You issued the order. I read it at the receiving end of the lift.", "kestSigned"},
	{"I need the original in front of me.", "later"},
})
line("kestSigned", "I sent it. An inquiry into a senator's accounts ends when the senator resigns. An inquiry into Appointments ends when a great many people stop coming in to work.", {
	{"You let him think a child had written home.", "sixChimneys"},
	{"What happens to those people when Coruscant stops answering?", "secondMorning"},
})
line("sixChimneys", "He asked after the family. The reply went out under my authority. I could tell you I didn't compose it. I doubt that would improve either of our mornings.", {
	{"Show me what you bought with his money.", "secondMorning"},
})
line("secondMorning", "On the first morning without orders the district prefect sends a message to Coruscant. On the second he has a platform full of people and a train whose driver won't take his signature. What would you give him?", {
	{"A signature the driver knows. You tested it in Dearic.", "deskDrawers"},
	{"The Republic had procedures for that.", "deadForms"},
})
line("deadForms", "It did. Shall I show you the circular abolishing them? I kept the first copy. There were forty thousand addresses on the distribution list.", {
	{"And you kept the addresses.", "deskDrawers"},
})
line("deskDrawers", "I spent my last day in Republic Intelligence emptying desks. Courts, district pay offices, succession lists. Five years later the Emperor is still emptying them. When he goes, who will have the right to open one?", {
	{"So you kept the civil service on a second roll.", "differentFutures"},
	{"You're expecting to restore the Republic.", "votesCounted"},
})
line("votesCounted", "If I put that to a vote this morning, Captain, I'd lose.", {
	{"What would they vote for?", "differentFutures"},
})
line("differentFutures", "My clerk on Corellia wants the Senate back. The officer who accepted her warrants would prefer Corellia never took another order from here. The driver wants his wages. They all got the same train away.", {
	{"And the men your Field Section brought in under guard?", "costOfConsent"},
	{"Who gets to give the first order when the Emperor is gone?", "claimToRule"},
	{"Let me think about that.", "later"},
})
line("costOfConsent", "Two fitters. They knew what the circuit was for and declined the work. I had them brought in. Venn and Sula. I remember their names.", {
	{"I'll enter that admission alongside the standing debit.", "pressPrice"},
	{"There's another question.", "differentFutures"},
})
line("claimToRule", "Someone has to call the districts together. Until they choose a successor I hold the authority to convene them. It was a temporary arrangement.", {
	{"Five years is a long time to hold a temporary appointment. I'll record it.", "pressSuccession"},
	{"There's another question.", "differentFutures"},
})
line("pressPrice", "Enter both names, then. They earned that much. Tell Colonel Yularen I signed the dispatch. You'll find him in Liaison.")
line("pressSuccession", "Do. For accuracy, the appointment predates the Empire by eleven hours. Tell Colonel Yularen I signed the dispatch. You'll find him in Liaison.")
line("priceReturn", "He remembered the fitters? Good. A man can make a very fine speech about the future when nobody in the room has to go home under guard.", {
	{"Kest admitted ordering their removal. He also signed the instruction to close on Veylor.", "twoCommands"},
})
line("successionReturn", "Eleven hours. A Republic appointment, then. Did he happen to say who, in the last five years, has had the power to dismiss him?", {
	{"No, sir. He did acknowledge the 08:10 order and his authority to convene the districts.", "twoCommands"},
})
line("twoCommands", "His people can pay a district, move its staff and have an officer recognize the order. We should be very careful which of those people we describe as willing participants.", {
	{"Lodge the dispatch and the exercise returns under my commission.", "lodgeReturn"},
	{"I want to read the returns once more.", "later"},
})
line("lodgeReturn", "Received. Curious. Registry has just asked me to confirm the number on your cylinder. Keep it with you, Captain. And if anyone asks, you were here at my invitation.", {
	{"I'll check the number at the entrance.", "takeLeave"},
	{"I'll report to Registry later.", "later"},
})
-- 21. Administrative Leave
line("takeLeave", "The cylinder return is on the west wall of the entrance checkpoint. Read the whole notice before you acknowledge it. Especially the line that says who is to collect you.")
line("collectRelief", "You'll want your effects slip. Outside Sector Briefing, on the concourse. You can still get that far.")
line("witnessWarrant", "Ensign Vell, Naval Intelligence. Lieutenant Neris asked whether you'd like a Bureau observer when I take your statement. He seemed to think you'd appreciate the question.", {
	{"I insisted on one for Vale and Marr. Where is mine?", "absentWitness"},
	{"I haven't agreed to give a statement.", "receiptOnly"},
})
line("absentWitness", "I rang Sector Briefing. Someone picked up, listened to me for a moment and put the receiver down. So we shall have to do without a statement.", {
	{"What am I signing, then?", "receiptOnly"},
})
line("sealedWarrant", "Ensign Vell, Naval Intelligence. Lieutenant Neris sent me two seals and enough paper for a full transcript. He says you were very particular about that last time.", {
	{"And this time I'm the prisoner.", "receiptOnly"},
	{"What is the charge?", "chargesRead"},
})
line("chargesRead", "There isn't one on my copy. Just your number, the time of service and a space for the name of the officer receiving you.", {
	{"Who signed for me?", "receiptOnly"},
})
line("receiptOnly", "Colonel Yularen has accepted custody. I've been ordered to take the half of this receipt with your name on it to the Opera House. You've been ordered to take the other half.", {
	{"Do you generally let your prisoners travel separately?", "provostWalk"},
	{"Acknowledge the transfer to Naval Intelligence.", "signCustody"},
	{"Leave the receipt on the desk for a moment.", "later"},
})
line("provostWalk", "You're the first one I've had who used to outrank me. I did ask the Colonel. He said you'd make a point of arriving first.", {
	{"Sign for my half.", "signCustody"},
})
line("signCustody", "You're under arrest. Please be punctual. Soren Avel is just inside the Galaxies Opera House, on the right as you enter. Ask for the house programme.")
line("guestWithoutRank", "Captain! I've got the order for your place right here. Oh. They've struck out the rank. Am I still supposed to say it?", {
	{"Soren, I'd be grateful if you didn't.", "halfAdmission"},
})
line("fenPlace", "I thought it was you. Last time it was Mistress Fen's spare invitation. Tonight the house has paid for your place twice.", {
	{"I only need the one.", "halfAdmission"},
})
line("halfAdmission", "One seat, two names. One in the house book and a very poor imitation of the same name in the book of persons I mustn't admit. May I see your ticket?", {
	{"I have half a custody receipt.", "wrongBook"},
	{"Give me a moment.", "later"},
})
line("wrongBook", "Yes, that's the one. A young ensign brought the other half. I put it in the programme. We have a drawer for things people can't be seen handing to each other.", {
	{"Where can I collect it?", "askProgramme"},
})
line("askProgramme", "The programme desk is across the foyer, to the left of the entrance. Then up the stairs and all the way round the lake. The Colonel asked me to say he's sorry about the view.")
line("boxFitters", "Venn and Sula. Both on the original roll as volunteers. Both collected under guard. Now I have a third volunteer whose attendance I arranged myself.", {
	{"You signed for me. Am I free to go?", "stillHeld"},
	{"I need to check the receipt again.", "later"},
})
line("boxConvenor", "Eleven hours before the Empire. I spent most of those eleven hours waiting for someone to tell me which uniform to wear. Kest found time to arrange a succession.", {
	{"And you found time to have me arrested.", "stillHeld"},
	{"I should let you watch the performance.", "later"},
})
line("stillHeld", "The warrant was already on its way. I signed the receiving line while it was blank. If I release you, the next man gets a turn. For the moment you're in my custody.", {
	{"What happened to Partagaz and Meero?", "twoCups"},
	{"Why meet here?", "betterSeats"},
})
line("betterSeats", "See the gentleman across the water trying to decide whether I'm looking at him? He's been at it for ten minutes. If we were in my office he'd have a transcript by now.", {
	{"Sector Briefing was closed. Where are they?", "twoCups"},
})
line("twoCups", "Partagaz was relieved before he could finish writing your reference. He sent it anyway. The Corporal emptied her own desk. She left a claim for the return of one chipped cup.", {
	{"You're smiling, Colonel.", "cupClaim"},
})
line("cupClaim", "She put the original stores number on the claim. A crockery service for eleven hundred people. Judicial officers, court clerks, delegates. Last delivery address, a freight interchange on Lower City Level 1312.", {
	{"That's a great many people for an interchange.", "placeBelow"},
	{"Why would she look up a cup?", "storesNumber"},
})
line("storesNumber", "The Bureau inherited the cups. Three ministries have since denied ever owning them. She wanted to know who still paid for replacements.", {
	{"Appointments.", "placeBelow"},
})
line("placeBelow", "Kest's office still pays the account. The freight manifest lists the interchange as a transfer point. The Republic Continuity Center is underneath it. Built in the High Republic. It disappeared from the civic rolls over a century ago. Five years ago, someone started ordering cups.", {
	{"What authority do I have to go down there?", "prisonerOrders"},
})
line("prisonerOrders", "Mine. You remain under arrest. Naval Intelligence will record your movements as an examination of the site in the company of a material witness. You may take an Imperial detail. Eight of you at most. What would you like me to secure first?", {
	{"The original register. We need to know who was expected.", "rollPreview"},
	{"The people named in it. Some of them had no choice.", "peoplePreview"},
	{"Let me consider it.", "later"},
})
line("rollPreview", "I'll put a records officer on the receiving desk. An entry in that register establishes a place was reserved. It tells us nothing about whether the occupant ever arrived.", {
	{"Give the register priority. Accept the Naval order.", "secureRoll"},
	{"Let me reconsider.", "prisonerOrders"},
})
line("peoplePreview", "I'll have Neris receive the witnesses separately. You will still need the original register. Otherwise I shall have no way of telling who is missing.", {
	{"Give witnesses priority. Accept the Naval order.", "securePeople"},
	{"Let me reconsider.", "prisonerOrders"},
})
line("secureRoll", "Records will be standing by. Your authority extends to the Continuity Center below Level 1312. Keep the receipt. It's the only document you possess at present that obliges someone to come and find you.")
line("securePeople", "Neris will receive them. You're authorized to continue below Level 1312 under Naval Intelligence. And do try to come back. I've signed for you personally.")
-- A Satisfactory Outcome
line("sealedReceipt","There you are, Captain. Before I break the seal, would you mind reading the time on that wall? I'm to enter it twice.",{{"I'll countersign. Here are Kest's originals.","deliverOriginals"}})
line("deliverOriginals","Custody discharged. Your cylinder works again. The Director has asked for you personally. West ramp, through Traffic Watch. I'd read the public statement on the way up.")
line("finalSummonsCaptain","Captain Partagaz is expecting you in Sector Briefing, Supervisor.")
line("directorClosed","You have your posting, Supervisor. I'll expect your reports through the Captain.")
line("receiptFiled","Your receipt is in order. The rest of the file is closed to me.")
line("valeAlone","[Vale has folded the corner of his blanket over a number embroidered in the cloth. He keeps smoothing it flat.]")
line("attendDirector","The Director is expecting you upstairs. Take the west ramp through Traffic Watch.")
line("findingRoll","Yularen tells me you went for the register first. Look at the column beside the names. Every appointment carries a second date. What did you make of it?",{{"The day that officer was to assume the same duties under Kest.","readFinding"}})
line("findingPeople","You asked Yularen to secure the witnesses first. One asked if we could guarantee her position. Which position did she mean?",{{"The one Kest offered her when the Republic reconvened.","readFinding"}})
line("readFinding","Enter the finding under seal.")
local offer={{"I accept the appointment.","acceptSupervision"},{"Give me a moment to put my affairs in order.","issueDeferred"}}
line("findingClerk","The clerk remembers the order to keep the beds ready and put the names away. We'll take her testimony in private. In public, we're investigating the reconstruction accounts. I am appointing you a Supervisor of the Imperial Security Bureau. Your military grade is unaffected.",offer)
line("findingSupported","Two Judicial escort stamps on the seating returns. Thank you for catching those. I doubt those two volunteered. Our public finding concerns reconstruction funds. The other finding stays in this room. I am appointing you a Supervisor of the Imperial Security Bureau. Your military grade is unaffected.",offer)
line("findingAlone","The register will have to stand on its own. It will do. Outside this office, you uncovered a fraud against reconstruction funds. Inside it, you have earned appointment as a Supervisor of the Imperial Security Bureau. Your military grade is unaffected.",offer)
line("issueDeferred","Of course. Speak to me here when you're ready.")
line("issueSpace","Quartermaster needs room for the rest of your issue. Come back to me when you have it.")
line("issueRetry","Registry has held the balance of your issue. Speak to me again and we'll pick up where we left off.")
line("acceptSupervision","Your permanent cylinder, uniform, commendation and copy of the file. Treasury has deposited 250,000 credits. Captain Partagaz asked for five minutes of your time in Sector Briefing. I suggest you allow him ten.")
line("vaulReturns","Vale and Marr are still in custody. Each has requested a copy of the other's statement. I have acknowledged both requests.")
line("navalSeal","The Senate has accepted Veylor's resignation. It was delivered by messenger. No, Captain, I don't know where he is.")
line("captainReturns","My office was returned to me this morning. Even the ring on the desk where I left my cup. We'll speak downstairs.")
line("firstCopy","Your copy, Supervisor. I put your name next to mine this time.")
line("numberedCopy","Copy two, Supervisor. I've kept the first.")
line("congratulationsSupervisor","Congratulations, Supervisor. [He looks down at three thin files.] A customs discrepancy. An employment irregularity. A handful of misplaced civilians. I could have dismissed any one of them before lunch.",{{"Together they brought down a deputy director.","askMethod"}})
line("askMethod","I think we've been going about our business entirely the wrong way. [Corporal Meero arrives with two cups of caf.] Just put them down there, please, Corporal.",{{"[Move the files out of her way.]","requestReturns"}})
line("requestReturns","I want every sector to forward its unresolved incidents. Commercial losses, equipment failures, unexplained absences. Anything dismissed for lack of evidence.\n\nMeero: How far back, sir?",{{"[Wait.]","yearToDate"}})
line("yearToDate","The beginning of the year will suffice.\n\nMeero: I've already done that, sir.\n\n[For once, Partagaz looks up.] Have you indeed?\n\nMeero: I have the reports here, if you'd care to see them.",{{"[Leave them to it.]","readTogether"}})
line("readTogether","Yes. I think I would.")
line("readingReturns","[The cups have gone cold. Neither of them has noticed.]")
line("personalReturn","I have the summary. What did you see when you put the two originals side by side?",{{"[Present the two returns and your finding.]","reportPersonally"}})
line("reportPersonally","There it is. Send both to me together in future, please. I'll take responsibility for the referral.")

addConversationTemplate("isb_missing_hour", template)
